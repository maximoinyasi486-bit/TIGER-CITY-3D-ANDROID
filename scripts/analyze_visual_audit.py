#!/usr/bin/env python3
"""Deterministic screenshot integrity and regional-variation diagnostics.

This is computer-vision-style image QA, not semantic AI: it cannot identify
objects, judge city design, or infer a confirmed GDScript root cause.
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
GRID_COLUMNS = 4
GRID_ROWS = 3


def image_metrics(image: Image.Image) -> dict:
    sample = image.resize((min(160, image.width), min(90, image.height)))
    colors = Counter(sample.getdata())
    stat = ImageStat.Stat(sample)
    entropy = []
    for channel in sample.split():
        hist = channel.histogram()
        total = sum(hist)
        entropy.append(round(-sum((n / total) * math.log2(n / total)
                                  for n in hist if n), 3))
    return {
        "sample_unique_colors": len(colors),
        "channel_stddev": [round(v, 3) for v in stat.stddev],
        "channel_entropy_bits": entropy,
        "dominant_color_fraction": round(colors.most_common(1)[0][1] / sum(colors.values()), 4),
    }


def regional_metrics(image: Image.Image) -> list[dict]:
    """Return coarse normalized regions to help a reviewer localize anomalies."""
    width, height = image.size
    regions = []
    for row in range(GRID_ROWS):
        for column in range(GRID_COLUMNS):
            left = round(column * width / GRID_COLUMNS)
            top = round(row * height / GRID_ROWS)
            right = round((column + 1) * width / GRID_COLUMNS)
            bottom = round((row + 1) * height / GRID_ROWS)
            crop = image.crop((left, top, right, bottom)).resize((40, 30))
            stat = ImageStat.Stat(crop)
            colors = len(set(crop.getdata()))
            regions.append({
                "id": f"r{row + 1}c{column + 1}",
                "bounds_normalized": [
                    round(left / width, 3), round(top / height, 3),
                    round(right / width, 3), round(bottom / height, 3)
                ],
                "unique_colors": colors,
                "channel_stddev": [round(value, 2) for value in stat.stddev],
                "mean_luminance": round(sum(stat.mean) / 3, 2),
            })
    return regions


def analyze(image_path: Path) -> dict:
    findings: list[dict[str, str]] = []
    metrics: dict[str, object] = {"image": str(image_path)}
    if not image_path.is_file():
        findings.append({"severity": "critical", "code": "SCREENSHOT_MISSING",
                         "cause": "Godot capture step did not produce the expected PNG.",
                         "next_action": "Inspect Godot visual_audit_capture.gd and the capture job logs."})
    else:
        try:
            with Image.open(image_path) as source:
                image = source.convert("RGB")
                width, height = image.size
                metrics.update({"width": width, "height": height, "format": source.format})
                if width < 640 or height < 360:
                    findings.append({"severity": "error", "code": "SCREENSHOT_TOO_SMALL",
                                     "cause": f"Capture is only {width}x{height}.",
                                     "next_action": "Check viewport size and rendering initialization."})
                metrics.update(image_metrics(image))
                metrics["regional_grid"] = regional_metrics(image)
                if metrics["sample_unique_colors"] < 24 or max(metrics["channel_stddev"]) < 3.0:
                    findings.append({"severity": "critical", "code": "SCENE_BLANK_OR_UNRENDERED",
                                     "cause": "Screenshot has extremely low color diversity/variation; scene may be blank, camera may miss the city, or rendering may not have completed.",
                                     "next_action": "Inspect camera transform/current camera, scene instantiation, visibility and render-frame waits in visual_audit_capture.gd."})
                elif metrics["dominant_color_fraction"] > 0.92:
                    findings.append({"severity": "warning", "code": "SCENE_MOSTLY_FLAT",
                                     "cause": "More than 92% of sampled pixels share one color; the city may be mostly off-screen or obscured.",
                                     "next_action": "Review the screenshot and check camera framing, world geometry, visibility and UI overlays."})
                if min(metrics["channel_entropy_bits"]) < 1.0:
                    findings.append({"severity": "warning", "code": "LOW_IMAGE_ENTROPY",
                                     "cause": "At least one color channel contains very little visual information.",
                                     "next_action": "Inspect lighting, materials, render settings and screenshot visually."})
        except Exception as exc:
            findings.append({"severity": "critical", "code": "SCREENSHOT_UNREADABLE",
                             "cause": f"PNG could not be decoded: {exc}",
                             "next_action": "Inspect screenshot artifact integrity and Godot save_png result."})

    return {
        "schema_version": 2,
        "status": "pass" if not any(f["severity"] in {"critical", "error"} for f in findings) else "fail",
        "scope": "image-integrity-render-sanity-and-coarse-regional-metrics; not semantic AI visual review",
        "metrics": metrics,
        "findings": findings,
    }


def main() -> int:
    report = analyze(IMAGE)
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    REPORT.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))
    return 1 if report["status"] == "fail" else 0


if __name__ == "__main__":
    raise SystemExit(main())
