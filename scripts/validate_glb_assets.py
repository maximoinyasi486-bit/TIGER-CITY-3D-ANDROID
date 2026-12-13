#!/usr/bin/env python3
"""Validate GLB container structure and require an explicit licence disposition per asset."""
from __future__ import annotations
import argparse
import fnmatch
import json
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "assets/model_licenses/ASSET_PROVENANCE_MANIFEST.json"

def read_glb(path: Path) -> dict:
    data = path.read_bytes()
    if len(data) < 20:
        raise ValueError("file is shorter than a GLB header and JSON chunk")
    magic, version, declared_length = struct.unpack_from("<4sII", data, 0)
    if magic != b"glTF":
        raise ValueError("missing glTF binary magic")
    if version != 2:
        raise ValueError(f"unsupported GLB version {version}; expected 2")
    if declared_length != len(data):
        raise ValueError(f"header length {declared_length} does not match file length {len(data)}")
    chunk_length, chunk_type = struct.unpack_from("<I4s", data, 12)
    if chunk_type != b"JSON":
        raise ValueError("first GLB chunk is not JSON")
    if chunk_length < 2 or 20 + chunk_length > len(data):
        raise ValueError("invalid JSON chunk length")
    document = json.loads(data[20:20 + chunk_length].decode("utf-8").rstrip(" \t\r\n\0"))
    if not isinstance(document, dict) or "asset" not in document:
        raise ValueError("GLB JSON has no asset declaration")
    if str(document["asset"].get("version", "")) != "2.0":
        raise ValueError("glTF asset version is not 2.0")
    return document

def match_rule(relative: str, rules: list[dict]) -> dict | None:
    for rule in rules:
        pattern = rule["pattern"]
        if fnmatch.fnmatchcase(relative, pattern):
            return rule
    return None

def audit(root: Path = ROOT) -> tuple[list[dict], list[str]]:
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    rules = manifest.get("license_rules", [])
    report: list[dict] = []
    errors: list[str] = []
    for path in sorted((root / "assets/models").rglob("*.glb")):
        relative = path.relative_to(root).as_posix()
        rule = match_rule(relative, rules)
        item = {"file": relative, "bytes": path.stat().st_size}
        if rule is None:
            errors.append(f"{relative}: no licence rule in provenance manifest")
            item["licence_status"] = "untracked"
        else:
            item.update({key: rule.get(key, "") for key in ("status", "spdx", "source", "record", "notes")})
            item["licence_status"] = rule["status"]
            record = rule.get("record", "")
            if record and not (root / record).is_file():
                errors.append(f"{relative}: referenced licence record is missing: {record}")
        try:
            document = read_glb(path)
            item["nodes"] = len(document.get("nodes", []))
            item["meshes"] = len(document.get("meshes", []))
            item["materials"] = len(document.get("materials", []))
            item["textures"] = len(document.get("textures", []))
            item["images"] = len(document.get("images", []))
            item["primitives"] = sum(len(mesh.get("primitives", [])) for mesh in document.get("meshes", []))
            for image in document.get("images", []):
                uri = image.get("uri")
                if uri and not uri.startswith("data:") and not (path.parent / uri).resolve().is_file():
                    errors.append(f"{relative}: referenced image is missing: {uri}")
            for buffer in document.get("buffers", []):
                uri = buffer.get("uri")
                if uri and not uri.startswith("data:") and not (path.parent / uri).resolve().is_file():
                    errors.append(f"{relative}: referenced buffer is missing: {uri}")
            if item["meshes"] == 0:
                errors.append(f"{relative}: no meshes found")
        except Exception as exc:
            errors.append(f"{relative}: {exc}")
            item["glb_status"] = "invalid"
        else:
            item["glb_status"] = "valid"
        report.append(item)
    return report, errors

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--report", type=Path, help="write JSON audit report")
    parser.add_argument("--strict-licences", action="store_true", help="fail if any asset is review_required")
    args = parser.parse_args()
    report, errors = audit()
    review = [item for item in report if item.get("licence_status") == "review_required"]
    payload = {"asset_count": len(report), "valid_glb_count": sum(x.get("glb_status") == "valid" for x in report),
               "review_required_count": len(review), "errors": errors, "assets": report}
    rendered = json.dumps(payload, indent=2)
    if args.report:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(rendered + "\n", encoding="utf-8")
    print(rendered)
    if errors:
        return 1
    if args.strict_licences and review:
        print(f"ERROR: {len(review)} GLB assets still require file-level licence review.", file=sys.stderr)
        return 2
    if review:
        print(f"WARNING: {len(review)} GLB assets are explicitly flagged for licence review.", file=sys.stderr)
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
