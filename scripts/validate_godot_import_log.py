#!/usr/bin/env python3
"""Reject Godot import errors while narrowly recognizing its known shutdown diagnostic."""

from __future__ import annotations

import sys
from pathlib import Path


SHUTDOWN_FINALIZE_ERROR = (
    "ERROR: This function (finalize) can only be called from the render thread."
)
UNRESOLVED_RESOURCE_PREFIXES = (
    "Resource file not found:",
    "Can't open file from path",
    "WARNING: FBX: Image index",
)


def validate_log_text(text: str) -> list[str]:
    """Return diagnostics that should fail CI for a completed renderer-backed import.

    Godot 4.4.1 can emit exactly two copies of SHUTDOWN_FINALIZE_ERROR while
    tearing down the renderer even when the import succeeds. Allow that exact
    pair only at the end of the log. All other ERROR and unresolved-resource
    diagnostics remain fatal.
    """
    lines = text.splitlines()
    finalizer_positions = [
        index for index, raw_line in enumerate(lines)
        if raw_line.rstrip() == SHUTDOWN_FINALIZE_ERROR
    ]
    issues: list[str] = []

    if len(finalizer_positions) not in (0, 2):
        issues.append(
            "Expected either no renderer-finalize shutdown diagnostics or exactly "
            f"two; found {len(finalizer_positions)}."
        )
    elif finalizer_positions:
        last_nonblank = max(
            (index for index, line in enumerate(lines) if line.strip()),
            default=finalizer_positions[-1],
        )
        if any(last_nonblank - index > 10 for index in finalizer_positions):
            issues.append(
                "Renderer-finalize diagnostic pair was not confined to the "
                "last 11 log lines; refusing to treat it as shutdown noise."
            )

    for index, raw_line in enumerate(lines, start=1):
        line = raw_line.rstrip()
        if line == SHUTDOWN_FINALIZE_ERROR:
            continue
        if line.startswith("ERROR:") or line.startswith(UNRESOLVED_RESOURCE_PREFIXES):
            issues.append(f"line {index}: {line}")

    return issues


def main() -> int:
    if len(sys.argv) != 2:
        print(f"Usage: {Path(sys.argv[0]).name} <godot-import-log>", file=sys.stderr)
        return 2

    log_path = Path(sys.argv[1])
    try:
        text = log_path.read_text(encoding="utf-8", errors="replace")
    except OSError as exc:
        print(f"Cannot read Godot import log {log_path}: {exc}", file=sys.stderr)
        return 2

    issues = validate_log_text(text)
    if issues:
        print("Godot import log validation failed:", file=sys.stderr)
        for issue in issues:
            print(f"- {issue}", file=sys.stderr)
        return 1

    print("Godot import log validation passed; no unresolved resource errors found.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
