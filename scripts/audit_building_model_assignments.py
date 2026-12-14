#!/usr/bin/env python3
from __future__ import annotations

import hashlib
import json
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "scripts/building_catalog.gd"
MAIN = ROOT / "scripts/main.gd"
OUT = ROOT / "reports/building_catalog"
OUT.mkdir(parents=True, exist_ok=True)

catalog_text = CATALOG.read_text(encoding="utf-8")
main_text = MAIN.read_text(encoding="utf-8")

entries = re.findall(
    r'\{"kind":"([^"]+)","name":"([^"]+)","category":"([^"]+)"',
    catalog_text
)
if not entries:
    raise SystemExit("Catalogue parsing failed")

def extract_dict(source, marker):
    pos = source.find(marker)
    if pos < 0:
        return ""
    start = source.find("{", pos)
    if start < 0:
        return ""
    depth = 0
    quoted = False
    escaped = False
    for i in range(start, len(source)):
        c = source[i]
        if quoted:
            if escaped:
                escaped = False
            elif c == "\\":
                escaped = True
            elif c == '"':
                quoted = False
        elif c == '"':
            quoted = True
        elif c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return source[start:i + 1]
    raise SystemExit("Unclosed dictionary: " + marker)

def pairs(block):
    return dict(re.findall(r'"([^"]+)"\s*:\s*"([^"]+)"', block))

acquired = pairs(extract_dict(
    main_text, "const ACQUIRED_CATALOGUE_MODELS :="
))
legacy = pairs(extract_dict(main_text, "var assets :="))

rows = []
hash_owners = defaultdict(list)
path_owners = defaultdict(list)

for kind, name, category in entries:
    acquired_path = acquired.get(kind, "").replace("res://", "", 1)
    legacy_path = (
        "assets/models/real_city/" + legacy[kind] + ".glb"
        if kind in legacy else ""
    )

    # Match runtime fallback: use acquired if it exists, otherwise legacy.
    if acquired_path and (ROOT / acquired_path).is_file():
        model_path = acquired_path
        source = "acquired_glb"
    elif legacy_path and (ROOT / legacy_path).is_file():
        model_path = legacy_path
        source = "real_city_glb"
    elif acquired_path:
        model_path = acquired_path
        source = "missing_acquired_glb"
    elif legacy_path:
        model_path = legacy_path
        source = "missing_legacy_glb"
    else:
        model_path = ""
        source = "no_explicit_model"

    file_path = ROOT / model_path if model_path else None
    exists = bool(file_path and file_path.is_file())
    digest = None

    if exists:
        h = hashlib.sha256()
        with file_path.open("rb") as f:
            for chunk in iter(lambda: f.read(1024 * 1024), b""):
                h.update(chunk)
        digest = h.hexdigest()
        hash_owners[digest].append(kind)
        path_owners[model_path].append(kind)

    rows.append({
        "kind": kind,
        "name": name,
        "category": category,
        "model_path": model_path or None,
        "source": source,
        "file_exists": exists,
        "sha256": digest,
    })

duplicate_hashes = {
    digest: kinds for digest, kinds in hash_owners.items()
    if len(kinds) > 1
}
duplicate_paths = {
    path: kinds for path, kinds in path_owners.items()
    if len(kinds) > 1
}

for row in rows:
    if row["sha256"] in duplicate_hashes:
        row["source"] = "shared_model_content"

missing = [
    row for row in rows
    if not row["file_exists"] or row["source"] == "shared_model_content"
]

report = {
    "catalogue_entries": len(rows),
    "unique_existing_glb_models": len(rows) - len(missing),
    "missing_or_shared_models": len(missing),
    "duplicate_sha256_groups": duplicate_hashes,
    "duplicate_model_paths": duplicate_paths,
    "entries": rows,
}

manifest = OUT / "unique_model_manifest.audit.json"
missing_file = OUT / "missing_building_models.audit.txt"

manifest.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

with missing_file.open("w", encoding="utf-8") as f:
    f.write(f"Missing/shared models: {len(missing)} / {len(rows)}\n\n")
    for row in missing:
        f.write(
            f'{row["source"]}\t{row["kind"]}\t'
            f'{row["name"]}\t{row["model_path"] or "-"}\n'
        )

print(f"BUILDING_MODEL_AUDIT_TOTAL={len(rows)}")
print(f"BUILDING_MODEL_AUDIT_UNIQUE={len(rows) - len(missing)}")
print(f"BUILDING_MODEL_AUDIT_MISSING_OR_SHARED={len(missing)}")
print(f"BUILDING_MODEL_AUDIT_DUPLICATE_SHA256_GROUPS={len(duplicate_hashes)}")
print(f"BUILDING_MODEL_AUDIT_REPORT={manifest}")
for row in missing:
    print(
        "BUILDING_MODEL_AUDIT_ISSUE="
        + str(row["source"]) + "\\t"
        + str(row["kind"]) + "\\t"
        + str(row["name"]) + "\\t"
        + str(row["model_path"] or "-")
    )

if len(rows) != 77:
    raise SystemExit(f"Expected 77 catalogue entries, found {len(rows)}")
if missing:
    raise SystemExit(f"Found {len(missing)} missing/shared assignments")
