"""Regression tests for deterministic screenshot diagnostics."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from PIL import Image

SCRIPT = Path(__file__).with_name("analyze_visual_audit.py")


class VisualAuditTests(unittest.TestCase):
    def run_analyzer(self, image_path, report_path):
        result = subprocess.run(
            [sys.executable, str(SCRIPT), str(image_path), str(report_path)],
            capture_output=True, text=True, check=False,
        )
        report = json.loads(report_path.read_text(encoding="utf-8"))
        return result.returncode, report

    def test_missing_capture_fails_with_actionable_code(self):
        with tempfile.TemporaryDirectory() as directory:
            image = Path(directory) / "missing.png"
            report = Path(directory) / "report.json"
            code, data = self.run_analyzer(image, report)
            self.assertEqual(code, 1)
            self.assertEqual(data["findings"][0]["code"], "SCREENSHOT_MISSING")

    def test_uniform_capture_fails_as_blank(self):
        with tempfile.TemporaryDirectory() as directory:
            image = Path(directory) / "blank.png"
            report = Path(directory) / "report.json"
            Image.new("RGB", (800, 450), (20, 20, 20)).save(image)
            code, data = self.run_analyzer(image, report)
            self.assertEqual(code, 1)
            self.assertIn("SCENE_BLANK_OR_UNRENDERED", [f["code"] for f in data["findings"]])

    def test_diverse_capture_passes_and_has_twelve_regions(self):
        with tempfile.TemporaryDirectory() as directory:
            image = Path(directory) / "varied.png"
            report = Path(directory) / "report.json"
            picture = Image.new("RGB", (800, 450))
            pixels = picture.load()
            for y in range(450):
                for x in range(800):
                    pixels[x, y] = (x % 256, y % 256, (x * 3 + y * 5) % 256)
            picture.save(image)
            code, data = self.run_analyzer(image, report)
            self.assertEqual(code, 0, data["findings"])
            regions = data["metrics"]["regional_grid"]
            self.assertEqual(len(regions), 12)
            self.assertEqual(regions[0]["id"], "r1c1")
            self.assertEqual(regions[-1]["id"], "r3c4")

    def test_small_image_is_flagged(self):
        with tempfile.TemporaryDirectory() as directory:
            image = Path(directory) / "small.png"
            report = Path(directory) / "report.json"
            Image.new("RGB", (320, 200), (0, 0, 0)).save(image)
            _, data = self.run_analyzer(image, report)
            self.assertIn("SCREENSHOT_TOO_SMALL", [f["code"] for f in data["findings"]])

    def test_malformed_capture_fails_cleanly(self):
        with tempfile.TemporaryDirectory() as directory:
            image = Path(directory) / "broken.png"
            report = Path(directory) / "report.json"
            image.write_text("not a png", encoding="utf-8")
            code, data = self.run_analyzer(image, report)
            self.assertEqual(code, 1)
            self.assertEqual(data["findings"][0]["code"], "SCREENSHOT_UNREADABLE")


if __name__ == "__main__":
    unittest.main()
