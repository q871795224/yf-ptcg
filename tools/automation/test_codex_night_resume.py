import asyncio
from datetime import datetime
import json
from pathlib import Path
import tempfile
import unittest

from codex_night_resume import RpcError, decision, inspect_and_continue


class FakeRpc:
    def __init__(self, cwd, status="idle", quota=True, fail_send=False, yolo_applied=False):
        self.cwd, self.status, self.quota, self.fail_send = cwd, status, quota, fail_send
        self.yolo_applied = yolo_applied
        self.calls = []

    async def call(self, method, params):
        self.calls.append((method, params))
        if method == "thread/read":
            return {"thread": {"cwd": self.cwd, "status": {"type": self.status}, "model": "original"}}
        if method in ("thread/queue/list", "thread/list", "thread/turns/list"):
            return {"data": []}
        if method == "account/rateLimits/read":
            return {"ordinaryUsageAllowed": self.quota}
        if method == "thread/resume":
            return {
                "thread": {"status": {"type": "idle"}},
                "approvalPolicy": "never" if self.yolo_applied else "on-request",
                "sandbox": {"type": "dangerFullAccess" if self.yolo_applied else "workspaceWrite"},
            }
        if method == "turn/start":
            if self.fail_send == "reject":
                raise RpcError("quota changed before send")
            if self.fail_send:
                raise TimeoutError("response lost")
            return {"turn": {"id": "new-turn"}}
        raise AssertionError(method)


class SchedulerTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.root = Path(self.directory.name)
        (self.root / "prompt.txt").write_text("continue original work")
        self.config = {"runId": "test", "threadId": "original-thread", "cwd": str(self.root),
                       "promptFile": str(self.root / "prompt.txt"), "maxTurns": 36,
                       "intervalSeconds": 600, "startAt": "2026-12-02T04:00:00+08:00",
                       "endAt": "2026-12-02T10:00:00+08:00"}
        self.at_four = datetime.fromisoformat(self.config["startAt"]).timestamp()

    def inspect(self, rpc, state=None, dry_run=False):
        return asyncio.run(inspect_and_continue(
            rpc, self.config, state if state is not None else {}, self.root / "state.json", dry_run))

    def test_starts_at_four_and_expires_at_ten(self):
        self.assertEqual(decision(self.config, {}, {}, self.at_four - 1), "before_start")
        self.assertEqual(decision(self.config, {}, {}, self.at_four), "check")
        self.assertEqual(decision(self.config, {}, {}, self.at_four + 6 * 3600), "expired")

    def test_partial_progress_cannot_stop_followups(self):
        partial = {"runId": "test", "status": "complete", "remaining": ["B rules"], "evidence": ["test passed"]}
        self.assertEqual(decision(self.config, {}, partial, self.at_four), "check")
        partial["remaining"] = []
        self.assertEqual(decision(self.config, {}, partial, self.at_four), "complete")

    def test_busy_and_quota_exhausted_never_send_or_resume(self):
        for status, quota, expected in [("active", True, "busy"), ("idle", False, "quota_wait")]:
            with self.subTest(expected=expected):
                rpc = FakeRpc(str(self.root), status=status, quota=quota)
                self.assertEqual(self.inspect(rpc)["action"], expected)
                self.assertFalse(any(m in ("thread/resume", "turn/start") for m, _ in rpc.calls))

    def test_preserves_thread_model_and_permissions(self):
        rpc = FakeRpc(str(self.root))
        self.assertEqual(self.inspect(rpc)["action"], "started")
        start = next(p for m, p in rpc.calls if m == "turn/start")
        self.assertEqual(start["threadId"], "original-thread")
        self.assertEqual(start["input"][0]["text"], "continue original work")
        self.assertNotIn("model", start)
        self.assertNotIn("approvalPolicy", start)
        self.assertNotIn("sandboxPolicy", start)
        resume = next(p for m, p in rpc.calls if m == "thread/resume")
        self.assertNotIn("approvalPolicy", resume)
        self.assertNotIn("sandbox", resume)

    def test_new_yolo_session_sends_only_after_effective_permissions_are_verified(self):
        self.config["newSessionYolo"] = True
        denied = FakeRpc(str(self.root))
        with self.assertRaisesRegex(RuntimeError, "did not apply YOLO"):
            self.inspect(denied)
        self.assertFalse(any(m == "turn/start" for m, _ in denied.calls))
        self.assertFalse((self.root / "state.json").exists())

        allowed = FakeRpc(str(self.root), yolo_applied=True)
        self.assertEqual(self.inspect(allowed)["action"], "started")
        resume = next(p for m, p in allowed.calls if m == "thread/resume")
        self.assertEqual(resume["approvalPolicy"], "never")
        self.assertEqual(resume["sandbox"], "danger-full-access")

    def test_dry_run_does_not_send_or_write(self):
        rpc = FakeRpc(str(self.root))
        self.assertEqual(self.inspect(rpc, dry_run=True)["action"], "would_continue")
        self.assertFalse((self.root / "state.json").exists())
        self.assertFalse(any(m in ("thread/resume", "turn/start") for m, _ in rpc.calls))

    def test_unknown_send_result_is_not_retried(self):
        rpc = FakeRpc(str(self.root), fail_send=True)
        state = {}
        with self.assertRaises(TimeoutError):
            self.inspect(rpc, state)
        saved = json.loads((self.root / "state.json").read_text())
        self.assertIn("pending", saved)
        next_rpc = FakeRpc(str(self.root))
        self.assertEqual(self.inspect(next_rpc, saved)["action"], "uncertain")
        self.assertFalse(any(m == "turn/start" for m, _ in next_rpc.calls))

    def test_ten_minute_interval(self):
        state = {"lastAttemptAt": self.at_four, "turnCount": 1}
        self.assertEqual(decision(self.config, state, {}, self.at_four + 599), "too_soon")
        self.assertEqual(decision(self.config, state, {}, self.at_four + 600), "check")

    def test_explicit_server_rejection_allows_later_retry(self):
        state = {}
        with self.assertRaises(RpcError):
            self.inspect(FakeRpc(str(self.root), fail_send="reject"), state)
        self.assertNotIn("pending", json.loads((self.root / "state.json").read_text()))


if __name__ == "__main__":
    unittest.main()
