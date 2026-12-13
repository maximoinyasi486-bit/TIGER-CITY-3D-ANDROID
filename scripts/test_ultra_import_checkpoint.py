#!/usr/bin/env python3
"""Deterministic smoke test for ultra_import_checkpoint.py resume semantics."""
from __future__ import annotations

import json
import tempfile
from argparse import Namespace
from pathlib import Path

import ultra_import_checkpoint as checkpoint


def run() -> None:
    with tempfile.TemporaryDirectory(prefix="ultra-import-test-") as directory:
        root = Path(directory)
        (root / "assets").mkdir()
        (root / "assets" / "validated.png").write_bytes(b"validated")
        (root / "assets" / "pending.png").write_bytes(b"pending")
        (root / "assets" / "failed.png").write_bytes(b"failed")
        manifest = root / "manifest.json"
        state = root / "checkpoint.json"
        first = Namespace(
            root=root, checkpoint=state, manifest=manifest,
            godot_version="4.4.1", validator_version="ultra-import-v1",
            github_output=None,
        )
        checkpoint.prepare(first)
        data = json.loads(state.read_text())
        entries = data["entries"]
        validated_fp = entries["assets/validated.png"]["fingerprint"]
        entries["assets/validated.png"].update({
            "status": "validated", "validator_version": "ultra-import-v1",
            "dependency_fingerprint": entries["assets/validated.png"]["dependency_fingerprint"],
        })
        entries["assets/failed.png"]["status"] = "failed"
        entries["assets/failed.png"]["error"] = "simulated interruption"
        checkpoint.atomic_json(state, data)
        checkpoint.prepare(first)
        resumed = json.loads(state.read_text())
        assert resumed["entries"]["assets/validated.png"]["status"] == "validated"
        assert resumed["entries"]["assets/validated.png"]["fingerprint"] == validated_fp
        assert resumed["entries"]["assets/pending.png"]["status"] == "pending"
        assert resumed["entries"]["assets/failed.png"]["status"] == "pending"
        assert resumed["summary"]["skipped_verified"] == 1
        assert resumed["summary"]["pending"] == 2
        print("ULTRA_IMPORT_RESUME_TEST=PASS skipped=1 resumed=2")


if __name__ == "__main__":
    run()
