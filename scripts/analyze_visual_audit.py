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
    if len(args) < 2:
        print("Usage: analyze_visual_audit.py INPUT_IMAGE [MORE_IMAGES...] OUTPUT_JSON", file=sys.stderr)
        return 2
    image_paths, output_path = args[:-1], args[-1]
    try:
        images = [analyze_image(image_path) for image_path in image_paths]
        report = {"status": "passed", "image_count": len(images), "images": images}
        Path(output_path).write_text(json.dumps(report, indent=2) + "\\n", encoding="utf-8")
    except Exception as exc:
        print(f"Visual audit failed: {exc}", file=sys.stderr)
        return 1
    for image_report in images:
        print(
            "VISUAL_AUDIT_ANALYSIS status=passed "
            f"image={image_report['image']} "
            f"size={image_report['width']}x{image_report['height']} "
            f"varied_samples={image_report['varied_samples']}"
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
