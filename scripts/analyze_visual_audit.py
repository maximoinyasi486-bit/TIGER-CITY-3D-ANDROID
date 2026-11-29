#!/usr/bin/env python3
"""Validate that the Godot visual-audit screenshot is a real, non-blank render."""
import json
import sys
from pathlib import Path

from PIL import Image, ImageStat


def analyze_image(image_path):
    path = Path(image_path)
    with Image.open(path) as source:
        image = source.convert("RGB")
        width, height = image.size
        if width < 320 or height < 180:
            raise ValueError(f"Screenshot is too small: {width}x{height}")
        stats = ImageStat.Stat(image)
        variance = sum(stats.var) / 3.0
        sample = image.resize((32, 18)).getdata()
        varied_samples = len({tuple(pixel) for pixel in sample})
        if variance < 8.0:
            raise ValueError(f"Screenshot appears blank or uniform (variance={variance:.2f})")
        if varied_samples < 20:
            raise ValueError(f"Screenshot has insufficient visual detail ({varied_samples} samples)")
        return {
            "image": str(path),
            "width": width,
            "height": height,
            "mean_channel_variance": round(variance, 2),
            "varied_samples": varied_samples,
            "status": "passed",
        }


def main(argv=None):
    args = sys.argv[1:] if argv is None else argv
    if len(args) != 2:
        print("Usage: analyze_visual_audit.py INPUT_IMAGE OUTPUT_JSON", file=sys.stderr)
        return 2
    try:
        report = analyze_image(args[0])
        Path(args[1]).write_text(json.dumps(report, indent=2) + "\\n", encoding="utf-8")
    except Exception as exc:
        print(f"Visual audit failed: {exc}", file=sys.stderr)
        return 1
    print(f"VISUAL_AUDIT_ANALYSIS status=passed size={report['width']}x{report['height']} varied_samples={report['varied_samples']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
