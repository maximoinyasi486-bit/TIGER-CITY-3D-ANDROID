#!/usr/bin/env python3
"""Prepare and summarize an incremental Godot asset import checkpoint.

The Godot editor remains the single writer of .godot/imported. This script only
fingerprints source inputs and atomically records validation state so retries can
skip unchanged, already-validated assets.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import tempfile
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ASSET_SUFFIXES = {
    ".glb", ".gltf", ".tscn", ".tres", ".jpg", ".jpeg", ".png", ".webp",
    ".svg", ".ogg", ".wav", ".mp3",
}
VALIDATED = "validated"


def now() -> str:
    return datetime.now(timezone.utc).isoformat()


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def atomic_json(path: Path, data: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temp_name = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            json.dump(data, handle, indent=2, ensure_ascii=False, sort_keys=True)
            handle.write("\n")
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(temp_name, path)
    finally:
        if os.path.exists(temp_name):
            os.unlink(temp_name)


def read_json(path: Path, default: dict[str, Any]) -> dict[str, Any]:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (FileNotFoundError, json.JSONDecodeError):
        return default


def inventory(root: Path) -> list[dict[str, Any]]:
    result: list[dict[str, Any]] = []
    fingerprints: dict[str, str] = {}
    for path in sorted(root.joinpath("assets").rglob("*")):
        if not path.is_file() or path.suffix.lower() not in ASSET_SUFFIXES:
            continue
        relative = path.relative_to(root).as_posix()
        item = {
            "id": relative,
            "godot_path": f"res://{relative}",
            "kind": path.suffix.lower().lstrip("."),
            "bytes": path.stat().st_size,
            "fingerprint": sha256(path),
            "dependency_paths": [],
        }
        result.append(item)
        fingerprints[relative] = item["fingerprint"]
    for item in result:
        path = root / item["id"]
        if item["kind"] not in {"gltf", "tscn", "tres"}:
            item["dependency_fingerprint"] = hashlib.sha256(b"").hexdigest()
            continue
        try:
            text = path.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            text = ""
        references = re.findall(r'''res://([^\s"')]+)''', text)
        references += re.findall(r'''"(?:uri|path)"\s*:\s*"([^"]+)"''', text)
        dependencies = sorted({ref for ref in references if ref in fingerprints and ref != item["id"]})
        item["dependency_paths"] = dependencies
        dependency_bytes = "\n".join(f"{ref}:{fingerprints[ref]}" for ref in dependencies).encode()
        item["dependency_fingerprint"] = hashlib.sha256(dependency_bytes).hexdigest()
    return result


def prepare(args: argparse.Namespace) -> int:
    root = args.root.resolve()
    checkpoint_path = args.checkpoint.resolve()
    manifest_path = args.manifest.resolve()
    previous = read_json(checkpoint_path, {})
    previous_entries = previous.get("entries", {}) if isinstance(previous, dict) else {}
    assets = inventory(root)
    entries: dict[str, dict[str, Any]] = {}
    pending = 0
    skipped = 0
    for asset in assets:
        old = previous_entries.get(asset["id"], {})
        unchanged = (
            old.get("fingerprint") == asset["fingerprint"]
            and old.get("dependency_fingerprint") == asset.get("dependency_fingerprint")
            and old.get("status") == VALIDATED
            and old.get("validator_version") == args.validator_version
        )
        if unchanged:
            entry = {**asset, **old, "status": VALIDATED, "last_seen": now()}
            skipped += 1
        else:
            entry = {
                **asset,
                "status": "pending",
                "stage": "inventory",
                "attempts": old.get("attempts", 0),
                "error": old.get("error", ""),
                "error_excerpt": old.get("error_excerpt", ""),
            }
            pending += 1
        entries[asset["id"]] = entry

    manifest = {
        "schema_version": 1,
        "generated_at": now(),
        "root": str(root),
        "validator_version": args.validator_version,
        "asset_count": len(assets),
        "assets": assets,
    }
    checkpoint = {
        "schema_version": 1,
        "generated_at": previous.get("generated_at", now()),
        "updated_at": now(),
        "godot_version": args.godot_version,
        "validator_version": args.validator_version,
        "entries": entries,
        "summary": {
            "total": len(entries),
            "pending": pending,
            "validated": skipped,
            "failed": sum(1 for e in entries.values() if e.get("status") == "failed"),
            "skipped_verified": skipped,
        },
    }
    atomic_json(manifest_path, manifest)
    atomic_json(checkpoint_path, checkpoint)
    needs_import = pending > 0
    print(f"ULTRA_IMPORT_ASSETS={len(entries)}")
    print(f"ULTRA_IMPORT_SKIPPED_VALIDATED={skipped}")
    print(f"ULTRA_IMPORT_PENDING={pending}")
    print(f"ULTRA_IMPORT_NEEDS_GODOT={'true' if needs_import else 'false'}")
    if args.github_output:
        with args.github_output.open("a", encoding="utf-8") as handle:
            handle.write(f"needs_import={'true' if needs_import else 'false'}\n")
            handle.write(f"asset_count={len(entries)}\n")
            handle.write(f"skipped_validated={skipped}\n")
            handle.write(f"pending={pending}\n")
    return 0


def summary(args: argparse.Namespace) -> int:
    data = read_json(args.checkpoint, {})
    entries = data.get("entries", {})
    counts: dict[str, int] = {}
    for entry in entries.values():
        status = entry.get("status", "unknown")
        counts[status] = counts.get(status, 0) + 1
    output = {"updated_at": data.get("updated_at"), "total": len(entries), "statuses": counts}
    print(json.dumps(output, indent=2, sort_keys=True))
    # This command is diagnostic and runs under `if: always()` in CI. Pending or\n    # failed assets must be reported in the summary, but must not mask the\n    # original failing validation step with a second, misleading failure.\n    return 0\n

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("command", choices=("prepare", "summary"))
    parser.add_argument("--root", type=Path, default=Path("."))
    parser.add_argument("--checkpoint", type=Path, default=Path(".godot/ultra-import-checkpoint.json"))
    parser.add_argument("--manifest", type=Path, default=Path(".godot/ultra-import-manifest.json"))
    parser.add_argument("--godot-version", default="4.4.1")
    parser.add_argument("--validator-version", default="ultra-import-v1")
    parser.add_argument("--github-output", type=Path)
    args = parser.parse_args()
    return prepare(args) if args.command == "prepare" else summary(args)


if __name__ == "__main__":
    raise SystemExit(main())
