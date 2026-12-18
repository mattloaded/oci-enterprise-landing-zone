import tempfile
import unittest
from pathlib import Path

from scripts.onboarding.resolve_application_request import resolve_request


class TestResolveApplicationRequest(unittest.TestCase):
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

    def test_resolves_matching_request(self):
        expected = self.write_manifest("issue-6.yaml", "GH-6")

        result = resolve_request("GH-6", self.requests_dir)

        self.assertEqual(result, expected)

    def test_missing_request_is_rejected(self):
        self.write_manifest("issue-6.yaml", "GH-6")

        with self.assertRaises(FileNotFoundError):
            resolve_request("GH-99", self.requests_dir)

    def test_duplicate_request_id_is_rejected(self):
        self.write_manifest("issue-6.yaml", "GH-6")
        self.write_manifest("issue-7.yaml", "GH-6")

        with self.assertRaisesRegex(ValueError, "duplicated"):
            resolve_request("GH-6", self.requests_dir)

    def test_invalid_request_id_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "GH-"):
            resolve_request("issue-6", self.requests_dir)

    def test_malformed_manifest_fails_closed(self):
        (self.requests_dir / "broken.yaml").write_text(
            "metadata: [invalid",
            encoding="utf-8",
        )

        with self.assertRaisesRegex(ValueError, "Unable to parse"):
            resolve_request("GH-6", self.requests_dir)


if __name__ == "__main__":
    unittest.main()