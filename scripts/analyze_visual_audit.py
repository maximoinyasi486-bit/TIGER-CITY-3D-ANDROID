#!/usr/bin/env python3
"""Deterministic screenshot sanity checks for TIGER CITY 3D visual-audit captures.

This detects capture/rendering failures, not semantic visual defects such as floating
buildings. Those require a vision-capable coding agent to inspect the PNG and scene.
"""
from __future__ import annotations

import json
import math
import sys
from collections import Counter
from pathlib import Path

from PIL import Image, ImageStat

IMAGE = Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp/tiger-city-visual-audit.png")
REPORT = Path(sys.argv[2] if len(sys.argv) > 2 else "/tmp/tiger-city-visual-audit-report.json")


def main() -> int:
    findings: list[dict[str, str]] = []
    metrics: dict[str, object] = {"image": str(IMAGE)}
    if not IMAGE.is_file():
        findings.append({"severity": "critical", "code": "SCREENSHOT_MISSING",
                         "cause": "Godot capture step did not produce the expected PNG.",
                         "next_action": "Inspect Godot visual_audit_capture.gd and the capture job logs."})
    else:
        try:
            with Image.open(IMAGE) as source:
                image = source.convert("RGB")
                width, height = image.size
                metrics.update({"width": width, "height": height, "format": source.format})
                if width < 640 or height < 360:
                    findings.append({"severity": "error", "code": "SCREENSHOT_TOO_SMALL",
                                     "cause": f"Capture is only {width}x{height}.",
                                     "next_action": "Check viewport size and rendering initialization."})
                sample = image.resize((min(160, width), min(90, height)))
                colors = Counter(sample.getdata())
                stat = ImageStat.Stat(sample)
                channel_stddev = [round(v, 3) for v in stat.stddev]
                entropy = []
                for channel in sample.split():
                    hist = channel.histogram()
                    total = sum(hist)
                    entropy.append(round(-sum((n / total) * math.log2(n / total)
                                               for n in hist if n), 3))
                dominant_fraction = colors.most_common(1)[0][1] / sum(colors.values())
                metrics.update({"sample_unique_colors": len(colors),
                                "channel_stddev": channel_stddev,
                                "channel_entropy_bits": entropy,
                                "dominant_color_fraction": round(dominant_fraction, 4)})
                if len(colors) < 24 or max(channel_stddev) < 3.0:
                    findings.append({"severity": "critical", "code": "SCENE_BLANK_OR_UNRENDERED",
                                     "cause": "Screenshot has extremely low color diversity/variation; scene may be blank, camera may miss the city, or rendering may not have completed.",
                                     "next_action": "Inspect camera transform/current camera, scene instantiation, visibility and render-frame waits in visual_audit_capture.gd."})
                elif dominant_fraction > 0.92:
                    findings.append({"severity": "warning", "code": "SCENE_MOSTLY_FLAT",
                                     "cause": "More than 92% of sampled pixels share one color; the city may be mostly off-screen or obscured.",
                                     "next_action": "Review the screenshot and check camera framing, world geometry, visibility and UI overlays."})
                if min(entropy) < 1.0:
                    findings.append({"severity": "warning", "code": "LOW_IMAGE_ENTROPY",
                                     "cause": "At least one color channel contains very little visual information.",
                                     "next_action": "Inspect lighting, materials, render settings and screenshot visually."})
        except Exception as exc:  # produce a useful report for malformed images
            findings.append({"severity": "critical", "code": "SCREENSHOT_UNREADABLE",
                             "cause": f"PNG could not be decoded: {exc}",
                             "next_action": "Inspect screenshot artifact integrity and Godot save_png result."})

    report = {"schema_version": 1, "status": "pass" if not any(
        f["severity"] in {"critical", "error"} for f in findings) else "fail",
        "scope": "image-integrity-and-render-sanity; not semantic AI visual review",
        "metrics": metrics, "findings": findings}
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    REPORT.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))
    return 1 if report["status"] == "fail" else 0


if __name__ == "__main__":
    raise SystemExit(main())
