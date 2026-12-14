import unittest

from validate_godot_android_export_log import validate_log_text


BASE_SUCCESS = "\n".join(
    [
        "Godot Engine v4.4.1.stable.official",
        "Verifies",
        "Successfully completed signing build.",
        "export: end",
    ]
)


class GodotAndroidExportLogTests(unittest.TestCase):
    def test_clean_signed_export_passes(self):
        self.assertEqual(validate_log_text(BASE_SUCCESS), [])

    def test_exact_duplicate_texture_shutdown_pair_after_export_is_allowed(self):
        log = "\n".join(
            [
                "Verifies",
                "Successfully completed signing build.",
                "export: end",
                "XR: Clearing primary interface",
                "ERROR: Texture with GL ID of 1103: leaked 349524 bytes.",
                "ERROR: Texture with GL ID of 1104: leaked 349524 bytes.",
                "Orphan StringName: Node (static: 5, total: 6)",
                "ERROR: Texture with GL ID of 1103: leaked 349524 bytes.",
                "ERROR: Texture with GL ID of 1104: leaked 349524 bytes.",
            ]
        )
        self.assertEqual(validate_log_text(log), [])

    def test_single_shutdown_texture_diagnostic_is_allowed(self):
        log = BASE_SUCCESS + "\nERROR: Texture with GL ID of 12: leaked 128 bytes."
        self.assertEqual(validate_log_text(log), [])

    def test_unexpected_error_is_fatal_even_after_export(self):
        log = BASE_SUCCESS + "\nERROR: No project icon specified."
        self.assertTrue(any("No project icon specified" in issue for issue in validate_log_text(log)))

    def test_texture_leak_before_export_end_is_fatal(self):
        log = "\n".join(
            [
                "Verifies",
                "ERROR: Texture with GL ID of 12: leaked 128 bytes.",
                "Successfully completed signing build.",
                "export: end",
            ]
        )
        self.assertTrue(any("before export completion" in issue for issue in validate_log_text(log)))

    def test_too_many_or_inconsistent_shutdown_leaks_are_fatal(self):
        log = "\n".join(
            [
                "Verifies",
                "Successfully completed signing build.",
                "export: end",
                "ERROR: Texture with GL ID of 12: leaked 128 bytes.",
                "ERROR: Texture with GL ID of 12: leaked 129 bytes.",
                "ERROR: Texture with GL ID of 12: leaked 130 bytes.",
                "ERROR: Texture with GL ID of 12: leaked 131 bytes.",
                "ERROR: Texture with GL ID of 12: leaked 132 bytes.",
            ]
        )
        issues = validate_log_text(log)
        self.assertTrue(any("inconsistent" in issue for issue in issues))
        self.assertTrue(any("Unexpected number" in issue for issue in issues))

    def test_missing_apk_signature_verification_marker_is_fatal(self):
        log = "Godot Engine\nSuccessfully completed signing build.\nexport: end\n"
        self.assertTrue(any("verification marker" in issue for issue in validate_log_text(log)))

    def test_resource_and_fbx_diagnostics_remain_fatal(self):
        for line in (
            "Resource file not found: res://missing.png",
            "Can't open file from path: res://missing.glb",
            "WARNING: FBX: Image index is invalid",
        ):
            with self.subTest(line=line):
                self.assertTrue(validate_log_text(BASE_SUCCESS + "\n" + line))


if __name__ == "__main__":
    unittest.main()
