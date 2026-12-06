#!/usr/bin/env python3
"""Prepare or install one overnight run in a new Personal Codex session."""

import argparse
import asyncio
from datetime import datetime, timedelta
import json
import os
from pathlib import Path
import plistlib
import re
import subprocess
import sys

REPO = Path(__file__).resolve().parents[4]
RUNNER = REPO / "tools/automation/codex_night_resume.py"
sys.path.insert(0, str(RUNNER.parent))

from codex_night_resume import YOLO_SESSION, inspect_and_continue, personal_rpc, verify_yolo


def local_minute(value):
    value = datetime.fromisoformat(value)
    if (value.utcoffset() is None or value.second or value.microsecond
            or value.astimezone().utcoffset() != value.utcoffset()):
        raise argparse.ArgumentTypeError("Use the Mac's local offset and a whole minute")
    return value


def calendar(value):
    return dict(Month=value.month, Day=value.day, Hour=value.hour, Minute=value.minute)


async def prepare(args, config):
    state_dir = Path(config["stateDir"])
    async with personal_rpc(config["socket"]) as rpc:
        limits = await rpc.call("account/rateLimits/read", {})
        reset_at = ((limits.get("rateLimits") or {}).get("primary") or {}).get("resetsAt")
        print(json.dumps({
            "ordinaryUsageAllowed": limits.get("ordinaryUsageAllowed"),
            "fiveHourResetLocal": datetime.fromtimestamp(reset_at).astimezone().isoformat() if reset_at else None,
        }), flush=True)
        if args.check:
            return

        state_dir.mkdir(mode=0o700, parents=True)
        prompt = args.prompt.read_text(encoding="utf-8").rstrip()
        prompt += (
            f"\n\n本次续跑编号为 {args.run_id}。每轮保存已验证成果、剩余事项和下一步。"
            f"在 {state_dir / 'completion.json'} 写 JSON，含 runId、status、remaining 和 evidence。"
            "还有可做的事时写 continue，做完时写 complete 并清空 remaining，"
            "剩余事项全部卡在人工确认时写 blocked。下轮先回读断点。\n"
        )
        Path(config["promptFile"]).write_text(prompt, encoding="utf-8")
        result = await rpc.call("thread/start", {
            "cwd": str(REPO),
            "ephemeral": False,
            **({"model": args.model} if args.model else {}),
            **YOLO_SESSION,
        })
        thread_id = result["thread"]["id"]
        print(json.dumps({"threadId": thread_id}), flush=True)
        verify_yolo(result)
        config["threadId"] = thread_id
        await rpc.call("thread/name/set", {"threadId": thread_id, "name": args.title})
        (state_dir / "config.json").write_text(json.dumps(config, indent=2) + "\n", encoding="utf-8")
        readiness = await inspect_and_continue(rpc, config, {}, state_dir / "state.json", dry_run=True)
        print(json.dumps({"preflight": readiness, "approvalPolicy": "never", "sandbox": "danger-full-access"}))


def install_jobs(config, times, keep_awake):
    state_dir = Path(config["stateDir"])
    launch_agents = Path.home() / "Library/LaunchAgents"
    label = "io.yifei.ptcg." + config["runId"]
    domain = f"gui/{os.getuid()}"
    args = [sys.executable, str(RUNNER), "--config", str(state_dir / "config.json")]
    timer = {"ProgramArguments": args, "StartCalendarInterval": [calendar(t) for t in times]}
    jobs = [(label, timer)]
    if keep_awake:
        jobs.append((label + ".awake", {"ProgramArguments": [*args, "--keep-awake"], "RunAtLoad": True}))

    launch_agents.mkdir(exist_ok=True)
    loaded = []
    written = []
    try:
        for name, settings in jobs:
            plist = launch_agents / (name + ".plist")
            with plist.open("xb") as file:
                written.append(plist)
                plistlib.dump({
                    "Label": name,
                    "WorkingDirectory": str(REPO),
                    "StandardOutPath": str(state_dir / (name + ".stdout.log")),
                    "StandardErrorPath": str(state_dir / (name + ".stderr.log")),
                    **settings,
                }, file)
        for name, _ in jobs:
            plist = launch_agents / (name + ".plist")
            subprocess.run(["launchctl", "bootstrap", domain, str(plist)], check=True)
            loaded.append(plist)
            subprocess.run(["launchctl", "print", f"{domain}/{name}"], check=True, stdout=subprocess.DEVNULL)
    except (OSError, subprocess.CalledProcessError):
        (state_dir / "STOP").touch()
        for plist in reversed(loaded):
            subprocess.run(["launchctl", "bootout", domain, str(plist)], check=False)
        for plist in written:
            plist.unlink()
        raise
    print(json.dumps({"jobs": [name for name, _ in jobs], "stateDir": str(state_dir)}))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true", help="Only validate inputs and read Personal quota")
    mode.add_argument("--install", action="store_true", help="Create the authorized new YOLO session and schedule it")
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--title", required=True)
    parser.add_argument("--prompt", required=True, type=Path)
    parser.add_argument("--start", required=True, type=local_minute)
    parser.add_argument("--end", required=True, type=local_minute)
    parser.add_argument("--model")
    parser.add_argument("--keep-awake", action="store_true")
    args = parser.parse_args()

    if sys.platform != "darwin":
        parser.error("This scheduler requires macOS launchd")
    if not re.fullmatch(r"[a-z0-9][a-z0-9-]{0,47}", args.run_id):
        parser.error("--run-id must use up to 48 lowercase letters, digits and hyphens")
    if args.start <= datetime.now().astimezone() or not timedelta(0) < args.end - args.start <= timedelta(days=1):
        parser.error("Choose a future start and an end within 24 hours of it")
    if not args.title.strip() or not args.prompt.is_file() or not args.prompt.read_text(encoding="utf-8").strip():
        parser.error("Provide a title and a nonempty prompt file")
    state_dir = REPO / ".local/automation" / args.run_id
    if state_dir.exists():
        parser.error(f"Run already exists. Inspect {state_dir} before retrying")

    times = []
    tick = args.start
    while tick < args.end:
        times.append(tick)
        tick = datetime.fromtimestamp(tick.timestamp() + 600).astimezone()
    config = {
        "runId": args.run_id,
        "cwd": str(REPO),
        "socket": str(Path.home() / ".codex-personal/app-server-control/app-server-control.sock"),
        "startAt": args.start.isoformat(),
        "endAt": args.end.isoformat(),
        "intervalSeconds": 590,
        "maxTurns": len(times),
        "promptFile": str(state_dir / "prompt.txt"),
        "stateDir": str(state_dir),
        "newSessionYolo": True,
    }
    asyncio.run(prepare(args, config))
    if args.install:
        install_jobs(config, [*times, args.end], args.keep_awake)


if __name__ == "__main__":
    main()
