import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts.onboarding.detect_changed_application_request import detect_request


VALID_BASE = "a" * 40
VALID_HEAD = "b" * 40


class TestDetectChangedApplicationRequest(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.requests_dir = Path(self.temp_dir.name)

    def tearDown(self):
        self.temp_dir.cleanup()

    def write_manifest(self, filename, request_id):
        path = self.requests_dir / filename
        path.write_text(
            f"metadata:\n  request_id: {request_id}\n",
            encoding="utf-8",
        )
        return path

    def run_detection(self, changed_paths):
        completed = subprocess.CompletedProcess(
            args=["git", "diff"],
            returncode=0,
            stdout="\n".join(changed_paths),
            stderr="",
        )

        with patch(
            "scripts.onboarding.detect_changed_application_request.subprocess.run",
            return_value=completed,
        ):
            return detect_request(VALID_BASE, VALID_HEAD, self.requests_dir)

    def test_single_changed_manifest_is_resolved(self):
        manifest = self.write_manifest("issue-6.yaml", "GH-6")

        with patch(
            "scripts.onboarding.detect_changed_application_request.ROOT",
            self.requests_dir.parent,
        ):
            with patch(
                "scripts.onboarding.detect_changed_application_request.REQUESTS_RELATIVE_DIR",
                Path(self.requests_dir.name),
            ):
                result = self.run_detection(
                    [f"{self.requests_dir.name}/issue-6.yaml"]
                )

        self.assertEqual(result, "GH-6")

    def test_multiple_changed_manifests_are_rejected(self):
        self.write_manifest("issue-6.yaml", "GH-6")
        self.write_manifest("issue-7.yaml", "GH-7")

        with self.assertRaisesRegex(ValueError, "exactly one"):
            self.run_detection([
                f"{self.requests_dir.name}/issue-6.yaml",
                f"{self.requests_dir.name}/issue-7.yaml",
            ])

    def test_no_changed_manifest_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "exactly one"):
            self.run_detection([])

    def test_invalid_commit_sha_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "40-character"):
            detect_request("invalid", VALID_HEAD, self.requests_dir)

    def test_changed_manifest_with_duplicate_request_id_is_rejected(self):
        self.write_manifest("issue-6.yaml", "GH-6")
        self.write_manifest("issue-7.yaml", "GH-6")

        with patch(
            "scripts.onboarding.detect_changed_application_request.ROOT",
            self.requests_dir.parent,
        ):
            with patch(
                "scripts.onboarding.detect_changed_application_request.REQUESTS_RELATIVE_DIR",
                Path(self.requests_dir.name),
            ):
                with self.assertRaisesRegex(ValueError, "duplicated"):
                    self.run_detection([
                        f"{self.requests_dir.name}/issue-6.yaml"
                    ])


if __name__ == "__main__":
    unittest.main()