import unittest

from validate_godot_import_log import SHUTDOWN_FINALIZE_ERROR, validate_log_text


class GodotImportLogTests(unittest.TestCase):
    def test_clean_log_passes(self):
        self.assertEqual(validate_log_text("Godot Engine v4.4.1\nImport completed\n"), [])

    def test_exact_finalize_pair_at_shutdown_is_allowed(self):
        log = "\n".join(
            [
                "Godot Engine v4.4.1",
                "Import completed",
                SHUTDOWN_FINALIZE_ERROR,
                "   at: finalize (servers/rendering/rendering_device.cpp:7094)",
                SHUTDOWN_FINALIZE_ERROR,
                "   at: finalize (servers/rendering/rendering_device.cpp:7094)",
            ]
        )
        self.assertEqual(validate_log_text(log), [])

    def test_actual_dummy_renderer_texture_error_is_fatal(self):
        log = "Godot Engine v4.4.1\nERROR: Parameter \"t\" is null.\n"
        self.assertTrue(any("Parameter \"t\" is null" in issue for issue in validate_log_text(log)))

    def test_unexpected_error_is_not_hidden_alongside_finalize_pair(self):
        log = "\n".join(
            [
                "Import completed",
                'ERROR: Parameter "t" is null.',
                SHUTDOWN_FINALIZE_ERROR,
                "at: finalize",
                SHUTDOWN_FINALIZE_ERROR,
                "at: finalize",
            ]
        )
        self.assertTrue(any('ERROR: Parameter "t" is null.' in issue for issue in validate_log_text(log)))

    def test_single_finalize_message_at_shutdown_is_allowed(self):
        log = "Import completed\n" + SHUTDOWN_FINALIZE_ERROR + "\n   at: finalize"
        self.assertEqual(validate_log_text(log), [])

    def test_more_than_two_finalize_messages_are_fatal(self):
        log = "\n".join([SHUTDOWN_FINALIZE_ERROR] * 3)
        self.assertTrue(any("at most two" in issue for issue in validate_log_text(log)))

    def test_finalize_pair_outside_shutdown_tail_is_fatal(self):
        log = "\n".join(
            [SHUTDOWN_FINALIZE_ERROR, SHUTDOWN_FINALIZE_ERROR]
            + [f"importing resource {index}" for index in range(12)]
        )
        self.assertTrue(any("last 11 log lines" in issue for issue in validate_log_text(log)))

    def test_unresolved_resource_and_fbxs_are_fatal(self):
        for line in (
            "Resource file not found: res://missing.png",
            "Can't open file from path: res://missing.glb",
            "WARNING: FBX: Image index is invalid",
        ):
            with self.subTest(line=line):
                self.assertTrue(validate_log_text(line))


if __name__ == "__main__":
    unittest.main()
