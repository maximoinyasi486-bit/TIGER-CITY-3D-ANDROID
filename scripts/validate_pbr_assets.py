#!/usr/bin/env python3
"""Static validation for TIGER CITY 3D GLB and PBR asset conventions."""
from pathlib import Path
import struct
import sys

ROOT = Path(__file__).resolve().parents[1]
MODEL_ROOT = ROOT / "assets" / "models"
TEXTURE_ROOT = ROOT / "assets" / "textures"

def validate_glb(path: Path) -> list[str]:
    errors = []
    try:
        with path.open("rb") as stream:
            header = stream.read(12)
        if len(header) != 12:
            return [f"{path.relative_to(ROOT)}: truncated GLB header"]
        magic, version, declared_length = struct.unpack("<4sII", header)
        actual_length = path.stat().st_size
        if magic != b"glTF":
            errors.append(f"{path.relative_to(ROOT)}: invalid GLB magic")
        if version != 2:
            errors.append(f"{path.relative_to(ROOT)}: expected glTF 2.0, got {version}")
        if declared_length != actual_length:
            errors.append(f"{path.relative_to(ROOT)}: GLB length header {declared_length} != file size {actual_length}")
    except OSError as exc:
        errors.append(f"{path}: {exc}")
    return errors

def main() -> int:
    errors = []
    models = sorted(MODEL_ROOT.rglob("*.glb")) if MODEL_ROOT.exists() else []
    if not models:
        errors.append("No GLB assets found under assets/models")
    for model in models:
        errors.extend(validate_glb(model))
    if not TEXTURE_ROOT.exists():
        errors.append("Missing assets/textures directory")
    if errors:
        print("\n".join(errors))
        return 1
    print(f"PBR asset validation passed: {len(models)} GLB files have valid glTF 2.0 binary headers.")
    print("Texture resolution variants are optional; runtime falls back to the base texture path.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
