#!/usr/bin/env python3
"""Audit one-to-one GLB model assignments for every building catalogue entry.

This intentionally does not count procedural preview geometry or identity markers as
building models. A model is valid only when its explicit GLB path exists in the repo.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "scripts/building_catalog.gd"
MAIN = ROOT / "scripts/main.gd"
OUT = ROOT / "reports/building_catalog"
OUT.mkdir(parents=True, exist_ok=True)

catalog_text = CATALOG.read_text(encoding="utf-8")
main_text = MAIN.read_text(encoding="utf-8")

entries = re.findall(r'\{"kind":"([^"]+)","name":"([^"]+)","category":"([^"]+)"', catalog_text)
if not entries:
    raise SystemExit("Could not parse building catalogue entries")

def dictionary_block(start: str, end: str) -> str:
    begin = main_text.find(start)
    if begin < 0:
        return ""
    finish = main_text.find(end, begin)
    return main_text[begin:finish if finish >= 0 else len(main_text)]

acquired_block = dictionary_block("const ACQUIRED_CATALOGUE_MODELS := {", "\n}")
legacy_block = dictionary_block("var assets := {", "\n\t}")
acquired = dict(re.findall(r'"([^"]+)"\s*:\s*"([^"]+)"', acquired_block))
legacy = dict(re.findall(r'"([^"]+)"\s*:\s*"([^"]+)"', legacy_block))

rows = []
path_owners: dict[str, list[str]] = {}
for kind, name, category in entries:
    if kind in acquired:
        model_path = acquired[kind].replace("res://", "")
        source = "acquired_glb"
    elif kind in legacy:
        model_path = "assets/models/real_city/" + legacy[kind] + ".glb"
        source = "real_city_glb"
    else:
        model_path = ""
        source = "no_explicit_model"
    exists = bool(model_path) and (ROOT / model_path).is_file()
    if exists:
        path_owners.setdefault(model_path, []).append(kind)
    rows.append({
        "kind": kind, "name": name, "category": category,
        "model_path": model_path or None, "source": source,
        "file_exists": exists,
    })

duplicates = {path: kinds for path, kinds in path_owners.items() if len(kinds) > 1}
for row in rows:
    if row["model_path"] in duplicates:
        row["source"] = "shared_model_not_unique"

unique = sum(1 for row in rows if row["file_exists"] and row["source"] != "shared_model_not_unique")
missing = [row for row in rows if not row["file_exists"] or row["source"] == "shared_model_not_unique"]
report = {
    "catalogue_entries": len(rows),
    "unique_existing_glb_models": unique,
    "missing_or_shared_models": len(missing),
    "duplicate_model_paths": duplicates,
    "entries": rows,
}
(OUT / "unique_model_manifest.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
with (OUT / "missing_building_models.txt").open("w", encoding="utf-8") as handle:
    handle.write("BUILDINGS WITHOUT THEIR OWN EXISTING GLB MODEL\n")
    handle.write(f"Total: {len(missing)} / {len(rows)}\n\n")
    for row in missing:
        reason = "SHARED MODEL" if row["source"] == "shared_model_not_unique" else "MISSING MODEL"
        handle.write(f'{reason}\t{row["kind"]}\t{row["name"]}\t{row["model_path"] or "-"}\n')

print(f"BUILDING_MODEL_AUDIT_TOTAL={len(rows)}")
print(f"BUILDING_MODEL_AUDIT_UNIQUE={unique}")
print(f"BUILDING_MODEL_AUDIT_MISSING_OR_SHARED={len(missing)}")
print(f"BUILDING_MODEL_AUDIT_DUPLICATE_PATHS={len(duplicates)}")
print(f"BUILDING_MODEL_AUDIT_REPORT={OUT / 'unique_model_manifest.json'}")
if len(rows) != 76:
    raise SystemExit(f"Expected 76 catalogue entries, found {len(rows)}")
