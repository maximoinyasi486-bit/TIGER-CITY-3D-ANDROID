#!/usr/bin/env python3
"""Validate GLB 2.0 integrity and PBR material payloads for TIGER CITY 3D."""
from pathlib import Path
import json
import struct
import sys

ROOT = Path(__file__).resolve().parents[1]
MODEL_ROOT = ROOT / "assets" / "models"
TEXTURE_ROOT = ROOT / "assets" / "textures"
MILITARY_ROOT = MODEL_ROOT / "military"


def validate_glb(path: Path) -> list[str]:
    errors = []
    try:
        data = path.read_bytes()
        if len(data) < 20:
            return [f"{path.relative_to(ROOT)}: truncated GLB"]
        magic, version, declared_length = struct.unpack_from("<4sII", data, 0)
        if magic != b"glTF":
            errors.append(f"{path.relative_to(ROOT)}: invalid GLB magic")
        if version != 2:
            errors.append(f"{path.relative_to(ROOT)}: expected glTF 2.0, got {version}")
        if declared_length != len(data):
            errors.append(f"{path.relative_to(ROOT)}: GLB length header {declared_length} != file size {len(data)}")
        if path.is_relative_to(MILITARY_ROOT):
            json_length, json_type = struct.unpack_from("<II", data, 12)
            if json_type != 0x4E4F534A or 20 + json_length > len(data):
                return errors + [f"{path.relative_to(ROOT)}: missing or invalid glTF JSON chunk"]
            document = json.loads(data[20:20 + json_length].decode("utf-8").rstrip(" \\t\\r\\n\\0"))
            materials = document.get("materials", [])
            if not materials:
                errors.append(f"{path.relative_to(ROOT)}: military GLB has no materials")
            for index, material in enumerate(materials):
                pbr = material.get("pbrMetallicRoughness")
                if not isinstance(pbr, dict):
                    errors.append(f"{path.relative_to(ROOT)}: material {index} has no PBR metallic-roughness block")
                    continue
                base = pbr.get("baseColorFactor")
                if not isinstance(base, list) or len(base) != 4:
                    errors.append(f"{path.relative_to(ROOT)}: material {index} has invalid baseColorFactor")
                if not isinstance(pbr.get("metallicFactor"), (int, float)):
                    errors.append(f"{path.relative_to(ROOT)}: material {index} has no metallicFactor")
                if not isinstance(pbr.get("roughnessFactor"), (int, float)):
                    errors.append(f"{path.relative_to(ROOT)}: material {index} has no roughnessFactor")
            if not document.get("meshes") or not any(mesh.get("primitives") for mesh in document.get("meshes", [])):
                errors.append(f"{path.relative_to(ROOT)}: military GLB has no mesh primitives")
    except (OSError, ValueError, UnicodeDecodeError, struct.error) as exc:
        errors.append(f"{path}: {exc}")
    return errors


def main() -> int:
    errors = []
    models = sorted(MODEL_ROOT.rglob("*.glb")) if MODEL_ROOT.exists() else []
    if not models:
        errors.append("No GLB assets found under assets/models")
    for model in models:
        errors.extend(validate_glb(model))
    military_models = sorted(MILITARY_ROOT.glob("*.glb")) if MILITARY_ROOT.exists() else []
    if len(military_models) < 16:
        errors.append(f"Expected at least 16 distinct military GLB files, found {len(military_models)}")
    if not TEXTURE_ROOT.exists():
        errors.append("Missing assets/textures directory")
    if errors:
        print("\\n".join(errors))
        return 1
    print(f"PBR asset validation passed: {len(models)} GLB files have valid glTF 2.0 binary headers.")
    print(f"Military PBR validation passed: {len(military_models)} original GLBs contain mesh primitives and metallic-roughness materials.")
    print("Separate high-resolution ORM texture maps remain an art-pipeline task.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
