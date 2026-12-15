#!/usr/bin/env python3
"""Deterministic source-model inventory and structural/reference audit.

This deliberately does not infer semantic correctness or runtime manifestation.
Those require model inspection and Godot/gameplay evidence.
"""
from __future__ import annotations

import hashlib
import json
import struct
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BASELINE = ROOT / "assets/asset_mapping/ASSET_INVENTORY_BASELINE.json"
OUT = ROOT / "reports/asset_mapping/ASSET_INVENTORY_AUDIT.json"
SUMMARY = ROOT / "reports/asset_mapping/ASSET_INVENTORY_AUDIT.md"
MODEL_EXTS = {".glb", ".gltf", ".fbx", ".obj", ".dae", ".blend", ".3ds", ".stl", ".ply", ".usd", ".usdz", ".abc"}
TEXT_EXTS = {".gd", ".tscn", ".tres", ".res", ".json", ".cfg", ".godot", ".cs", ".gdshader", ".shader", ".import"}
SKIP_PARTS = {".git", ".godot", "__pycache__", ".venv", "venv"}

def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()

def inspect_structure(path: Path) -> dict:
    ext = path.suffix.lower()
    result = {"structural_status": "NOT_CHECKED", "structural_notes": []}
    try:
        if ext == ".glb":
            data = path.open("rb")
            header = data.read(12)
            data.close()
            if len(header) != 12:
                raise ValueError("GLB header shorter than 12 bytes")
            magic, version, declared_length = struct.unpack("<4sII", header)
            if magic != b"glTF":
                raise ValueError("invalid GLB magic")
            if version != 2:
                raise ValueError(f"unsupported GLB container version {version}")
            if declared_length != path.stat().st_size:
                raise ValueError(f"declared GLB length {declared_length} != file size {path.stat().st_size}")
            result.update(structural_status="PASS", glb_version=version)
        elif ext == ".gltf":
            doc = json.loads(path.read_text(encoding="utf-8"))
            if not isinstance(doc, dict) or "asset" not in doc:
                raise ValueError("glTF JSON missing asset metadata")
            missing = []
            for item in doc.get("buffers", []):
                uri = item.get("uri")
                if uri and not uri.startswith("data:") and not (path.parent / uri).exists():
                    missing.append(uri)
            for item in doc.get("images", []):
                uri = item.get("uri")
                if uri and not uri.startswith("data:") and not (path.parent / uri).exists():
                    missing.append(uri)
            if missing:
                raise ValueError("missing external dependencies: " + ", ".join(missing))
            result.update(structural_status="PASS", gltf_version=doc.get("asset", {}).get("version"))
        else:
            result["structural_status"] = "NOT_VERIFIED"
            result["structural_notes"].append("Format-specific parser/import validation required.")
    except Exception as exc:
        result["structural_status"] = "FAIL"
        result["structural_notes"].append(str(exc))
    return result

def main() -> int:
    baseline = json.loads(BASELINE.read_text(encoding="utf-8"))
    tracked_candidates = []
    for p in ROOT.rglob("*"):
        if not p.is_file() or p.suffix.lower() not in MODEL_EXTS:
            continue
        rel = p.relative_to(ROOT)
        if any(part in SKIP_PARTS for part in rel.parts):
            continue
        tracked_candidates.append(p)
    tracked_candidates.sort(key=lambda p: p.as_posix())

    # Scan text sources for literal model path or basename references. A hit is
    # only a trace candidate, not proof that the referenced model is loaded.
    text_files = []
    for p in ROOT.rglob("*"):
        if p.is_file() and p.suffix.lower() in TEXT_EXTS:
            rel = p.relative_to(ROOT)
            if not any(part in SKIP_PARTS for part in rel.parts) and rel.as_posix() != "assets/asset_mapping/ASSET_INVENTORY_BASELINE.json":
                text_files.append(p)
    text_cache = []
    for p in text_files:
        try:
            text_cache.append((p.relative_to(ROOT).as_posix(), p.read_text(encoding="utf-8", errors="ignore")))
        except OSError:
            pass

    by_hash = defaultdict(list)
    entries = []
    baseline_by_path = {x["path"]: x for x in baseline.get("assets", [])}
    for p in tracked_candidates:
        rel = p.relative_to(ROOT).as_posix()
        digest = sha256(p)
        by_hash[digest].append(rel)
        base = baseline_by_path.get(rel, {})
        refs = []
        basename = p.name
        for source, content in text_cache:
            if source == rel:
                continue
            if rel in content or basename in content:
                refs.append(source)
        structural = inspect_structure(p)
        entries.append({
            "asset_id": base.get("asset_id") or "asset-" + digest[:12],
            "path": rel,
            "format": p.suffix.lower().lstrip("."),
            "size_bytes": p.stat().st_size,
            "sha256": digest,
            "git_blob_sha_from_baseline": base.get("git_blob_sha"),
            "structural": structural,
            "reference_candidates": refs,
            "semantic_assignment": "NOT_VERIFIED",
            "catalogue_target": None,
            "scene_targets": [],
            "gameplay_targets": [],
            "manifestations": {
                "catalogue_thumbnail": "NOT_VERIFIED",
                "preview_3d": "NOT_VERIFIED",
                "scene_runtime": "NOT_VERIFIED",
                "gameplay": "NOT_VERIFIED"
            },
            "status": "NOT_VERIFIED",
            "evidence": []
        })

    missing_from_checkout = sorted(set(baseline_by_path) - {x["path"] for x in entries})
    new_since_baseline = sorted({x["path"] for x in entries} - set(baseline_by_path))
    duplicate_groups = [sorted(v) for v in by_hash.values() if len(v) > 1]
    structural_counts = defaultdict(int)
    format_counts = defaultdict(int)
    for item in entries:
        structural_counts[item["structural"]["structural_status"]] += 1
        format_counts[item["format"]] += 1

    report = {
        "schema_version": "1.0.0",
        "base_commit": baseline.get("base_commit"),
        "inventory_method": "Working-tree scan of supported source model extensions; import caches excluded.",
        "counts": {
            "total_source_models": len(entries),
            "by_format": dict(sorted(format_counts.items())),
            "structural_status": dict(sorted(structural_counts.items())),
            "semantic_verified": 0,
            "not_verified": len(entries),
            "duplicate_sha256_groups": len(duplicate_groups),
            "missing_from_checkout": len(missing_from_checkout),
            "new_since_baseline": len(new_since_baseline)
        },
        "duplicate_sha256_groups": duplicate_groups,
        "missing_from_checkout": missing_from_checkout,
        "new_since_baseline": new_since_baseline,
        "assets": entries
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    lines = [
        "# Repository-wide 3D Asset Inventory Audit", "",
        f"- Source model files discovered: **{len(entries)}**",
        f"- Structural checks: **{dict(structural_counts)}**",
        f"- SHA-256 duplicate groups: **{len(duplicate_groups)}**",
        f"- Missing from baseline: **{len(missing_from_checkout)}**",
        f"- New since baseline: **{len(new_since_baseline)}**",
        "- Semantic assignment and runtime manifestations: **NOT_VERIFIED** until reviewed and tested.", "",
        "## Duplicate SHA-256 groups"
    ]
    if duplicate_groups:
        for group in duplicate_groups:
            lines.append("- " + " | ".join(f"`{x}`" for x in group))
    else:
        lines.append("- None")
    lines += ["", "## Interpretation", "",
              "Reference candidates are literal text matches only; they do not prove scene loading or runtime manifestation.",
              "Structural PASS does not prove correct model identity, materials, scale, orientation, semantic suitability, or gameplay behavior.",
              "All semantic and manifestation states remain NOT_VERIFIED until separate evidence is attached."]
    SUMMARY.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"ASSET_INVENTORY_TOTAL={len(entries)}")
    print(f"ASSET_STRUCTURAL_COUNTS={dict(structural_counts)}")
    print(f"ASSET_SHA256_DUPLICATE_GROUPS={len(duplicate_groups)}")
    print(f"ASSET_MISSING_FROM_BASELINE={len(missing_from_checkout)}")
    print(f"ASSET_NEW_SINCE_BASELINE={len(new_since_baseline)}")
    return 1 if missing_from_checkout or new_since_baseline or structural_counts.get("FAIL", 0) else 0

if __name__ == "__main__":
    raise SystemExit(main())
