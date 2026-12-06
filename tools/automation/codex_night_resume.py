#!/usr/bin/env python3
"""Check one explicitly configured Personal Codex thread, then continue if idle.

Uses the local App Server API through aiohttp; never reads account databases or
credentials. A launchd timer runs this short-lived checker every ten minutes.
"""
import argparse
import asyncio
from contextlib import asynccontextmanager
from datetime import datetime
import fcntl
import json
import os
from pathlib import Path
import subprocess
import time
import uuid

import aiohttp

YOLO_SESSION = {"approvalPolicy": "never", "sandbox": "danger-full-access"}


def verify_yolo(result):
    if (result.get("approvalPolicy") != "never"
            or (result.get("sandbox") or {}).get("type") != "dangerFullAccess"):
        raise RuntimeError("Personal daemon did not apply YOLO permissions; no turn sent")


def read_json(path, default=None):
    return json.loads(path.read_text()) if path.exists() else default


def save_json(path, value):
    temporary = path.with_suffix(".tmp")
    temporary.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")
    temporary.replace(path)


def decision(config, state, completion, now):
    if state.get("stopped"):
        return state["stopped"]
    if now >= datetime.fromisoformat(config["endAt"]).timestamp():
        return "expired"
    if now < datetime.fromisoformat(config["startAt"]).timestamp():
        return "before_start"
    if completion and completion.get("runId") == config["runId"]:
        if completion.get("status") == "blocked":
            return "blocked"
        if (completion.get("status") == "complete"
                and completion.get("remaining") == [] and completion.get("evidence")):
            return "complete"
    if state.get("turnCount", 0) >= config["maxTurns"]:
        return "turn_limit"
    if state.get("pending"):
        return "uncertain"
    if now - state.get("lastAttemptAt", 0) < config["intervalSeconds"]:
        return "too_soon"
    return "check"


class RpcError(RuntimeError):
    """An explicit server rejection, rather than an unknown transport outcome."""


class Rpc:
    def __init__(self, ws):
        self.ws = ws
        self.sequence = 0

    async def call(self, method, params):
        self.sequence += 1
        request_id = self.sequence
        await self.ws.send_json({"id": request_id, "method": method, "params": params})
        deadline = time.monotonic() + 40
        while True:
            message = await self.ws.receive_json(timeout=max(0.1, deadline - time.monotonic()))
            if message.get("id") == request_id:
                if "error" in message:
                    raise RpcError(json.dumps(message["error"], ensure_ascii=False))
                return message["result"]
            # This checker does not answer approvals or tool requests.
            if message.get("method") and "id" in message:
                await self.ws.send_json({"id": message["id"], "error": {
                    "code": -32601, "message": "Night scheduler cannot approve or execute client tools"}})


async def recent_turns(rpc, thread_id):
    result = await rpc.call("thread/turns/list", {
        "threadId": thread_id, "limit": 5, "itemsView": "full", "sortDirection": "desc"})
    return result["data"]


async def inspect_and_continue(rpc, config, state, state_path, dry_run=False):
    thread_id = config["threadId"]
    thread = (await rpc.call("thread/read", {"threadId": thread_id, "includeTurns": False}))["thread"]
    if Path(thread["cwd"]).resolve() != Path(config["cwd"]).resolve():
        raise RuntimeError("Target thread cwd changed; refusing to send")
    if state.get("pending"):
        pending = state["pending"]
        turns = await recent_turns(rpc, thread_id)
        match = next((turn for turn in turns if any(
            item.get("type") == "userMessage" and item.get("clientId") == pending["clientId"]
            for item in turn.get("items", []))), None)
        if match:
            if dry_run:
                return {"action": "would_reconcile", "turnId": match["id"]}
            state["turnCount"] = state.get("turnCount", 0) + 1
            state["lastTurnId"] = match["id"]
            state.pop("pending")
            save_json(state_path, state)
            return {"action": "reconciled", "turnId": match["id"]}
        return {"action": "uncertain", "reason": "Previous send not confirmed; no automatic resend"}
    if thread["status"]["type"] == "active":
        return {"action": "busy"}
    others = await rpc.call("thread/list", {"cwd": config["cwd"], "limit": 100})
    if others.get("nextCursor"):
        return {"action": "workspace_busy", "reason": "Workspace thread list is incomplete"}
    if any(t["id"] != thread_id and t.get("status", {}).get("type") == "active"
           for t in others["data"]):
        return {"action": "workspace_busy"}
    queue = await rpc.call("thread/queue/list", {"threadId": thread_id, "limit": 1})
    if queue.get("data"):
        return {"action": "queued_input", "reason": "Existing user input takes precedence"}
    limits = await rpc.call("account/rateLimits/read", {})
    if limits.get("ordinaryUsageAllowed") is False:
        return {"action": "quota_wait", "resetAt": (limits.get("rateLimits") or {}).get("primary", {}).get("resetsAt")}
    if dry_run:
        return {"action": "would_continue", "threadId": thread_id, "model": thread.get("model")}
    resume = {"threadId": thread_id, "excludeTurns": True}
    if config.get("newSessionYolo"):
        resume.update(YOLO_SESSION)
    resumed = await rpc.call("thread/resume", resume)
    if config.get("newSessionYolo"):
        verify_yolo(resumed)
    if resumed["thread"]["status"]["type"] == "active":
        return {"action": "busy"}
    text = Path(config["promptFile"]).read_text()
    client_id = str(uuid.uuid4())
    state["pending"] = {"clientId": client_id, "createdAt": time.time()}
    state["lastAttemptAt"] = time.time()
    save_json(state_path, state)  # Record before send; timeouts must never cause a blind resend.
    try:
        result = await rpc.call("turn/start", {
            "threadId": thread_id, "clientUserMessageId": client_id,
            "input": [{"type": "text", "text": text, "text_elements": []}]})
    except RpcError:
        state.pop("pending")
        save_json(state_path, state)
        raise
    state.pop("pending")
    state["turnCount"] = state.get("turnCount", 0) + 1
    state["lastTurnId"] = result["turn"]["id"]
    save_json(state_path, state)
    return {"action": "started", "turnId": result["turn"]["id"], "turnCount": state["turnCount"]}


@asynccontextmanager
async def personal_rpc(socket):
    connector = aiohttp.UnixConnector(path=socket)
    async with aiohttp.ClientSession(connector=connector) as session:
        async with session.ws_connect("http://localhost/", max_msg_size=32 * 1024 * 1024) as ws:
            rpc = Rpc(ws)
            initialized = await rpc.call("initialize", {
                "clientInfo": {"name": "ptcg_night_scheduler", "version": "1.0"},
                "capabilities": {"experimentalApi": True}})
            if Path(initialized["codexHome"]).resolve() != Path.home().joinpath(".codex-personal").resolve():
                raise RuntimeError("Unexpected Codex account data directory")
            await ws.send_json({"method": "initialized"})
            yield rpc


async def run(config, dry_run=False):
    root = Path(config["stateDir"])
    state_path = root / "state.json"
    state = read_json(state_path, {})
    completion = read_json(root / "completion.json", {})
    action = decision(config, state, completion, time.time())
    if (root / "STOP").exists():
        action = "manual_stop"
    if action not in ("check", "uncertain") and not dry_run:
        if action in ("complete", "blocked", "expired", "turn_limit", "manual_stop"):
            state["stopped"] = action
            save_json(state_path, state)
        return {"action": action}
    async with personal_rpc(config["socket"]) as rpc:
        return await inspect_and_continue(rpc, config, state, state_path, dry_run)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, required=True)
    parser.add_argument("--dry-run", action="store_true", help="Read-only account and target checks; never sends or resumes")
    parser.add_argument("--keep-awake", action="store_true", help="Prevent idle system sleep until this run stops or expires; allow display sleep")
    args = parser.parse_args()
    config = read_json(args.config)
    root = Path(config["stateDir"])
    root.mkdir(parents=True, exist_ok=True)
    if args.keep_awake:
        deadline = datetime.fromisoformat(config["endAt"]).timestamp()
        if time.time() >= deadline:
            return
        with (root / "awake.lock").open("a") as awake_lock:
            try:
                fcntl.flock(awake_lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                return
            awake = subprocess.Popen(["/usr/bin/caffeinate", "-i", "-w", str(os.getpid())])
            try:
                while time.time() < deadline:
                    if (root / "STOP").exists() or read_json(root / "state.json", {}).get("stopped"):
                        break
                    time.sleep(min(30, max(0, deadline - time.time())))
            finally:
                awake.terminate()
                awake.wait(timeout=5)
        return
    with (root / "lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return
        try:
            result = asyncio.run(run(config, args.dry_run))
        except Exception as error:
            result = {"action": "error", "message": str(error)[:1500]}
        result["observedAt"] = datetime.now().astimezone().isoformat()
        print(json.dumps(result, ensure_ascii=False), flush=True)
        if not args.dry_run:
            with (root / "checks.jsonl").open("a") as log:
                log.write(json.dumps(result, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()
