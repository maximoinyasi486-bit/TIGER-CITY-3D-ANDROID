#!/usr/bin/env python3
"""Fail CI when literal Godot res:// resource paths point to missing files."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
SCAN_SUFFIXES = {".gd", ".tscn", ".tres", ".godot", ".cfg", ".gdshader"}
RESOURCE_RE = re.compile(r"""res://([^"'\s)]+)""")
checked = set()
missing = []

for source in sorted(ROOT.rglob("*")):
    if not source.is_file() or source.suffix.lower() not in SCAN_SUFFIXES:
        continue
    if any(part in {".git", ".godot", "build"} for part in source.relative_to(ROOT).parts):
        continue
    try:
        text = source.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError):
        continue
    for match in RESOURCE_RE.finditer(text):
        relative = match.group(1).rstrip(",;]")
        # Dynamic path fragments cannot be validated statically.
        if "$" in relative or "{" in relative or "}" in relative or "%" in relative:
            continue
        checked.add(relative)
        target = ROOT / relative
        if not target.is_file() and not target.is_dir():
            missing.append((source.relative_to(ROOT), relative))

print(f"Checked {len(checked)} unique literal res:// resource paths.")
if missing:
    for source, resource in sorted(set(missing)):
        print(f"ERROR: {source}: missing res://{resource}", file=sys.stderr)
    raise SystemExit(1)
print("Resource path validation passed.")
