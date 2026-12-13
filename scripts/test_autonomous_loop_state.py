import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

MODULE_PATH = Path(__file__).with_name("autonomous_loop_state.py")
SPEC = importlib.util.spec_from_file_location("autonomous_loop_state", MODULE_PATH)
MODULE = importlib.util.module_from_spec(SPEC)
assert SPEC.loader is not None
SPEC.loader.exec_module(MODULE)


class AutonomousLoopStateTests(unittest.TestCase):
    def setUp(self):
        self.base = {
            "schema_version": 1,
            "branch": "autonomous/production-roadmap",
            "status": "verification_pending",
            "last_verification_run_id": 10,
            "pending_run_ids": [10, 11],
            "next_milestone": "save-integrity-regression-tests",
        }

    def test_success_unblocks_and_removes_completed_run(self):
        result = MODULE.apply_result(self.base, 10, "abc123", "success", 1)
        self.assertEqual(result["status"], "ready_for_development")
        self.assertEqual(result["pending_run_ids"], [11])
        self.assertEqual(result["last_verification_sha"], "abc123")

    def test_failure_blocks_and_preserves_other_pending_runs(self):
        result = MODULE.apply_result(self.base, 10, "abc123", "failure", 2)
        self.assertEqual(result["status"], "verification_blocked")
        self.assertEqual(result["pending_run_ids"], [11])

    def test_nonterminal_result_is_rejected(self):
        with self.assertRaises(ValueError):
            MODULE.apply_result(self.base, 10, "abc123", "in_progress", 1)

    def test_checkpoint_schema_is_validated(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "checkpoint.json"
            path.write_text(json.dumps({"schema_version": 9}), encoding="utf-8")
            with self.assertRaises(ValueError):
                MODULE.load_checkpoint(path)


if __name__ == "__main__":
    unittest.main()
