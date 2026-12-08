#!/usr/bin/env python3
"""Fetch the MIT Godot-SQLite v4.5 binaries built for Godot 4.4.1.

The 70 MB upstream binary package is intentionally fetched during CI/bootstrap
rather than committed as opaque binaries. The script verifies required platform
libraries exist before installing the addon into res://addons/godot-sqlite.
"""
from __future__ import annotations

import shutil
import tempfile
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "addons" / "godot-sqlite"
URL = "https://github.com/2shady4u/godot-sqlite/releases/download/v4.5/demo.zip"


def main() -> int:
    with tempfile.TemporaryDirectory(prefix="tiger-city-sqlite-") as tmp:
        archive = Path(tmp) / "godot-sqlite-bin.zip"
        extracted = Path(tmp) / "extracted"
        extracted.mkdir()
        request = urllib.request.Request(URL, headers={"User-Agent": "TIGER-CITY-3D-build"})
        with urllib.request.urlopen(request, timeout=180) as response, archive.open("wb") as output:
            shutil.copyfileobj(response, output)
        with zipfile.ZipFile(archive) as bundle:
            bad_member = bundle.testzip()
            if bad_member:
                raise RuntimeError(f"Corrupt SQLite addon archive member: {bad_member}")
            root = extracted.resolve()
            for member in bundle.infolist():
                target = (extracted / member.filename).resolve()
                if not target.is_relative_to(root):
                    raise RuntimeError(f"Unsafe path in SQLite addon archive: {member.filename}")
            bundle.extractall(extracted)

        manifests = list(extracted.rglob("gdsqlite.gdextension"))
        if len(manifests) != 1:
            raise RuntimeError(f"Expected exactly one gdsqlite.gdextension, found {len(manifests)}")
        addon_source = manifests[0].parent
        manifest_text = manifests[0].read_text(encoding="utf-8")
        if "android.release.arm64" not in manifest_text:
            raise RuntimeError("Pinned SQLite addon manifest does not declare Android arm64 support")
        if "linux.debug.x86_64" not in manifest_text:
            raise RuntimeError("Pinned SQLite addon manifest does not declare Linux x86_64 support")
        required_libraries = [
            "bin/libgdsqlite.android.template_debug.arm64.so",
            "bin/libgdsqlite.android.template_release.arm64.so",
            "bin/libgdsqlite.linux.template_debug.x86_64.so",
        ]
        missing = [name for name in required_libraries if not (addon_source / name).is_file()]
        if missing:
            raise RuntimeError("SQLite addon archive is missing required native libraries: " + ", ".join(missing))

        if DEST.exists():
            shutil.rmtree(DEST)
        DEST.parent.mkdir(parents=True, exist_ok=True)
        shutil.copytree(addon_source, DEST)
        if not (DEST / "gdsqlite.gdextension").is_file():
            raise RuntimeError("SQLite addon installation is incomplete")
        print(f"Installed Godot-SQLite v4.5 into {DEST.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
