#!/usr/bin/env python3
"""Validate Godot Android export logs without masking real export failures."""

from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path


TEXTURE_LEAK = re.compile(r"^ERROR: Texture with GL ID of (\d+): leaked (\d+) bytes\.$")
UNRESOLVED_RESOURCE_PREFIXES = (
    "Resource file not found:",
    "Can't open file from path",
    "WARNING: FBX: Image index",
)
MAX_SHUTDOWN_TEXTURE_IDS = 2
MAX_SHUTDOWN_TEXTURE_DIAGNOSTICS = 4
MAX_SHUTDOWN_TAIL_LINES = 20


def validate_log_text(text: str) -> list[str]:
    """Return actionable export diagnostics, allowing only confirmed shutdown noise.

    Godot 4.4.1 can emit two OpenGL texture-leak diagnostics twice during
    renderer teardown after it has printed successful APK signing and
    verification. Only that exact post-export signature is tolerated. Any other
    ERROR, unresolved resource, FBX warning, misplaced leak line, or unexpected
    leak count remains fatal.
    """
    lines = text.splitlines()
    nonblank_positions = [index for index, line in enumerate(lines) if line.strip()]
    last_nonblank = max(nonblank_positions, default=-1)
    verify_positions = [index for index, line in enumerate(lines) if line.strip() == "Verifies"]
    signed_positions = [
        index for index, line in enumerate(lines)
        if line.strip() == "Successfully completed signing build."
    ]
    export_end_positions = [index for index, line in enumerate(lines) if line.strip() == "export: end"]
    issues: list[str] = []

    if not verify_positions:
        issues.append("APK signature verification marker 'Verifies' is missing.")
    if not signed_positions:
        issues.append("Successful APK signing marker is missing.")
    if not export_end_positions:
        issues.append("Godot export completion marker 'export: end' is missing.")

    export_end = export_end_positions[-1] if export_end_positions else -1
    signed = signed_positions[-1] if signed_positions else -1
    verified = verify_positions[-1] if verify_positions else -1
    if verified >= 0 and signed >= 0 and export_end >= 0 and not (verified < signed < export_end):
        issues.append("APK verify/sign/export completion markers are not in the expected order.")

    leak_records: list[tuple[int, str, str]] = []
    for index, raw_line in enumerate(lines):
        line = raw_line.rstrip()
        match = TEXTURE_LEAK.fullmatch(line)
        if match:
            leak_records.append((index, match.group(1), match.group(2)))
            continue
        if line.startswith("ERROR:") or line.startswith(UNRESOLVED_RESOURCE_PREFIXES):
            issues.append(f"line {index + 1}: {line}")

    if leak_records:
        if export_end < 0 or any(index <= export_end for index, _, _ in leak_records):
            issues.append("OpenGL texture-leak diagnostic appeared before export completion.")
        if any(last_nonblank - index > MAX_SHUTDOWN_TAIL_LINES for index, _, _ in leak_records):
            issues.append("OpenGL texture-leak diagnostic was not confined to the shutdown tail.")
        if len(leak_records) > MAX_SHUTDOWN_TEXTURE_DIAGNOSTICS:
            issues.append(
                "Unexpected number of shutdown texture-leak diagnostics: "
                f"{len(leak_records)} (maximum {MAX_SHUTDOWN_TEXTURE_DIAGNOSTICS})."
            )

        by_texture: dict[str, list[str]] = {}
        for _, texture_id, byte_count in leak_records:
            by_texture.setdefault(texture_id, []).append(byte_count)
        if len(by_texture) > MAX_SHUTDOWN_TEXTURE_IDS:
            issues.append(
                "Unexpected number of leaked OpenGL texture IDs: "
                f"{len(by_texture)} (maximum {MAX_SHUTDOWN_TEXTURE_IDS})."
            )
        if any(len(counts) > 2 or len(set(counts)) != 1 for counts in by_texture.values()):
            issues.append("Repeated shutdown texture-leak diagnostics are inconsistent.")

    return issues


def main() -> int:
    if len(sys.argv) != 2:
        print(f"Usage: {Path(sys.argv[0]).name} <godot-android-export-log>", file=sys.stderr)
        return 2

    log_path = Path(sys.argv[1])
    try:
        text = log_path.read_text(encoding="utf-8", errors="replace")
    except OSError as exc:
        print(f"Cannot read Godot Android export log {log_path}: {exc}", file=sys.stderr)
        return 2

    issues = validate_log_text(text)
    if issues:
        print("Godot Android export log validation failed:", file=sys.stderr)
        for issue in issues:
            print(f"- {issue}", file=sys.stderr)
        return 1

    print("Godot Android export log validation passed; APK was signed and verified.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
