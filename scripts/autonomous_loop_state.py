#!/usr/bin/env python3
"""Validate and update the durable TIGER CITY autonomous-loop checkpoint.

This helper intentionally performs no network operations and never marks a
workflow successful unless its terminal conclusion is explicitly success.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

CHECKPOINT = Path(__file__).resolve().parents[1] / "AUTONOMOUS_CHECKPOINT.json"
TERMINAL = {"success", "failure", "cancelled", "timed_out", "action_required"}


def load_checkpoint(path: Path = CHECKPOINT) -> dict[str, Any]:
    data = json.loads(path.read_text(encoding="utf-8"))
    if data.get("schema_version") != 1:
        raise ValueError("Unsupported checkpoint schema_version")
    if not data.get("branch") or not data.get("next_milestone"):
        raise ValueError("Checkpoint is missing branch or next_milestone")
    return data


def apply_result(data: dict[str, Any], run_id: int, sha: str,
                 conclusion: str, attempt: int) -> dict[str, Any]:
    if conclusion not in TERMINAL:
        raise ValueError("Only terminal workflow conclusions can be recorded")
    if run_id <= 0 or not sha or attempt <= 0:
        raise ValueError("run_id, sha and attempt must be valid")
    updated = dict(data)
    updated["last_verification_run_id"] = run_id
    updated["last_verification_sha"] = sha
    updated["last_verification_conclusion"] = conclusion
    updated["last_run_attempt"] = attempt
    updated["pending_run_ids"] = [
        item for item in data.get("pending_run_ids", []) if item != run_id
    ]
    if conclusion == "success":
        updated["status"] = "ready_for_development"
    else:
        updated["status"] = "verification_blocked"
    return updated


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--run-id", type=int, required=True)
    parser.add_argument("--sha", required=True)
    parser.add_argument("--conclusion", choices=sorted(TERMINAL), required=True)
    parser.add_argument("--attempt", type=int, default=1)
    parser.add_argument("--checkpoint", type=Path, default=CHECKPOINT)
    args = parser.parse_args()
    data = load_checkpoint(args.checkpoint)
    updated = apply_result(data, args.run_id, args.sha, args.conclusion, args.attempt)
    args.checkpoint.write_text(json.dumps(updated, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(updated, indent=2))


if __name__ == "__main__":
    main()
