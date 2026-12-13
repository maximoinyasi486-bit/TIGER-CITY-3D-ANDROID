import tempfile
import unittest
from pathlib import Path

from PIL import Image

from scripts.analyze_visual_audit import analyze_image


class VisualAuditAnalyzerTests(unittest.TestCase):
    def test_accepts_detailed_render(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "render.png"
            image = Image.new("RGB", (640, 360))
            pixels = image.load()
            for y in range(360):
                for x in range(640):
                    pixels[x, y] = ((x * 7) % 256, (y * 5) % 256, ((x + y) * 3) % 256)
            image.save(path)
            report = analyze_image(path)
            self.assertEqual(report["status"], "passed")
            self.assertEqual(report["width"], 640)
            self.assertGreaterEqual(report["varied_samples"], 20)

    def test_rejects_uniform_image(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "blank.png"
            Image.new("RGB", (640, 360), "black").save(path)
            with self.assertRaisesRegex(ValueError, "blank or uniform"):
                analyze_image(path)

    def test_rejects_too_small_image(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "small.png"
            Image.new("RGB", (100, 80), "white").save(path)
            with self.assertRaisesRegex(ValueError, "too small"):
                analyze_image(path)


if __name__ == "__main__":
    unittest.main()
