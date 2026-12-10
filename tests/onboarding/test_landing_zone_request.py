#!/usr/bin/env python3

import json
import sys
import unittest
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
SCRIPTS_DIR = ROOT / "scripts"
sys.path.insert(0, str(SCRIPTS_DIR))

from validate_landing_zone_request import validate_request


SCHEMA_PATH = ROOT / "schemas" / "landing-zone-request.schema.json"
POSITIVE_DIR = ROOT / "tests" / "onboarding" / "positive"
NEGATIVE_DIR = ROOT / "tests" / "onboarding" / "negative"


def load_request(path):
    with path.open(encoding="utf-8") as file:
        return yaml.safe_load(file)


def load_schema():
    with SCHEMA_PATH.open(encoding="utf-8") as file:
        return json.load(file)


class TestLandingZoneRequest(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.schema = load_schema()

    def assert_fixture_fails(self, filename, expected_error):
        request = load_request(NEGATIVE_DIR / filename)
        errors = validate_request(request, self.schema)
        self.assertTrue(errors, f"{filename} was expected to fail validation but passed.")
        self.assertTrue(
            any(expected_error in error for error in errors),
            f"{filename} failed, but expected error was not found: {expected_error}\n"
            f"Actual errors: {errors}",
        )

    def test_positive_request_passes(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")
        errors = validate_request(request, self.schema)
        self.assertEqual(errors, [], f"Positive request should pass validation: {errors}")

    def test_duplicate_compartment_is_rejected(self):
        self.assert_fixture_fails("duplicate-compartment.yaml", "Duplicate compartment names")

    def test_overlapping_vcn_is_rejected(self):
        self.assert_fixture_fails("overlapping-vcn.yaml", "Application VCN overlap")

    def test_subnet_outside_vcn_is_rejected(self):
        self.assert_fixture_fails("subnet-outside-vcn.yaml", "is not contained within VCN")

    def test_invalid_quota_is_rejected(self):
        self.assert_fixture_fails("invalid-quota.yaml", "Quota name is not approved")

    def test_legacy_nested_compartment_is_rejected(self):
        self.assert_fixture_fails("legacy-nested-compartment.yaml", "nested compartments found")

    def test_application_environment_compartment_mismatch_is_rejected(self):
        self.assert_fixture_fails(
            "application-compartment-mismatch.yaml",
            "must target ocipoc-nonprod-cmp",
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
