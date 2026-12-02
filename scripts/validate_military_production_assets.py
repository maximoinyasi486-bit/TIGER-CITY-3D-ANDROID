#!/usr/bin/env python3
"""Validate acquired military production GLBs against the asset intake manifest.

Missing production files are reported as pending acquisition, not silently treated
as validated. Existing files must pass all technical checks.
"""
from __future__ import annotations

import json
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "assets/models/military/ASSET_INTAKE_MANIFEST.json"


def read_glb(path: Path) -> dict:
    data = path.read_bytes()
    if len(data) < 20:
        raise ValueError("truncated GLB")
    magic, version, length = struct.unpack_from("<4sII", data, 0)
    if magic != b"glTF" or version != 2 or length != len(data):
        raise ValueError("invalid GLB 2.0 header or declared length")
    chunk_length, chunk_type = struct.unpack_from("<II", data, 12)
    if chunk_type != 0x4E4F534A or 20 + chunk_length > len(data):
        raise ValueError("missing glTF JSON chunk")
    return json.loads(data[20:20 + chunk_length].decode("utf-8").rstrip(" \\t\\r\\n\\0"))


def validate_entry(entry: dict, document: dict, path: Path) -> list[str]:
    errors: list[str] = []
    label = entry["catalog_id"]
    materials = document.get("materials", [])
    if not materials:
        errors.append(f"{label}: no materials")
    for index, material in enumerate(materials):
        pbr = material.get("pbrMetallicRoughness", {})
        for key in ("baseColorTexture", "metallicRoughnessTexture"):
            if key not in pbr:
                errors.append(f"{label}: material {index} missing {key}")
        if "normalTexture" not in material:
            errors.append(f"{label}: material {index} missing normalTexture")
    if not document.get("meshes"):
        errors.append(f"{label}: no meshes")
    # LODs must be represented using the glTF MSFT_lod extension or explicit
    # extras.lod_level markers on nodes; filename suffixes alone are insufficient.
    extensions = document.get("extensionsUsed", [])
    has_msft_lod = "MSFT_lod" in extensions and any(
        "MSFT_lod" in node.get("extensions", {}) for node in document.get("nodes", [])
    )
    lod_levels = {
        str(node.get("extras", {}).get("lod_level", "")).upper()
        for node in document.get("nodes", [])
        if isinstance(node.get("extras"), dict)
    }
    has_explicit_lods = {"LOD0", "LOD1", "LOD2"}.issubset(lod_levels)
    if not (has_msft_lod or has_explicit_lods):
        errors.append(f"{label}: missing LOD0/LOD1/LOD2 (MSFT_lod or node extras required)")
    if entry["kind"] == "vehicle":
        category = entry.get("category", "")
        if category in ("infantry", "special_forces"):
            if not document.get("skins"):
                errors.append(f"{label}: humanoid model missing glTF skin/skeleton")
            if not document.get("animations"):
                errors.append(f"{label}: humanoid model missing animation clips")
        elif not document.get("animations"):
            errors.append(f"{label}: vehicle model missing animation clips for moving components")
    return errors


def main() -> int:
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    errors: list[str] = []
    pending: list[str] = []
    checked = 0
    ids: set[str] = set()
    paths: set[str] = set()
    for entry in manifest.get("entries", []):
        item_id = entry.get("catalog_id", "")
        path_string = entry.get("production_glb", "")
        if not item_id or item_id in ids:
            errors.append(f"missing or duplicate catalogue ID: {item_id}")
            continue
        if not path_string or path_string in paths:
            errors.append(f"{item_id}: missing or duplicate production GLB path: {path_string}")
            continue
        ids.add(item_id)
        paths.add(path_string)
        if entry.get("status") != "not_acquired" and entry.get("license_status") != "verified":
            errors.append(f"{item_id}: asset cannot be approved without verified license provenance")
        path = ROOT / path_string.removeprefix("res://")
        if not path.is_file():
            pending.append(item_id)
            continue
        try:
            document = read_glb(path)
            errors.extend(validate_entry(entry, document, path))
            checked += 1
        except (OSError, ValueError, UnicodeDecodeError, struct.error, json.JSONDecodeError) as exc:
            errors.append(f"{item_id} ({path}): {exc}")
    if errors:
        print("\\n".join(errors))
        return 1
    print(f"Military production asset gate: {checked} imported assets passed structural/PBR/LOD checks.")
    print(f"Pending acquisition: {len(pending)} of {len(ids)} catalogue assets.")
    if pending:
        print("Pending IDs: " + ", ".join(pending))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
