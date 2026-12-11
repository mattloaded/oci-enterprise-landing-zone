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


    def test_missing_environment_root_is_rejected(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")
        request["spec"]["compartments"]["hierarchy"] = [
            compartment
            for compartment in request["spec"]["compartments"]["hierarchy"]
            if compartment["name"] != "prod-cmp"
        ]

        errors = validate_request(request, self.schema)
        self.assertTrue(
            errors,
            "Request missing the prod-cmp root should fail validation.",
        )
        self.assertTrue(
            any("too short" in error for error in errors),
            f"Expected missing-root schema error. Actual errors: {errors}",
        )


    def test_duplicate_compartment_is_rejected(self):
        self.assert_fixture_fails("duplicate-compartment.yaml", "Duplicate compartment names")

    def test_overlapping_vcn_is_rejected(self):
        self.assert_fixture_fails("overlapping-vcn.yaml", "Application VCN overlap")

    def test_subnet_outside_vcn_is_rejected(self):
        self.assert_fixture_fails("subnet-outside-vcn.yaml", "is not contained within VCN")

    def test_invalid_quota_is_rejected(self):
        self.assert_fixture_fails("invalid-quota.yaml", "Quota name is not approved")

    def test_legacy_nested_compartment_is_rejected(self):
        self.assert_fixture_fails(
            "legacy-nested-compartment.yaml",
            "Additional properties are not allowed",
        )

    def test_application_environment_compartment_mismatch_is_rejected(self):
        self.assert_fixture_fails(
            "application-compartment-mismatch.yaml",
            "belongs to dev-cmp",
        )

    def test_application_compartment_cannot_be_shared(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        # Make App-Test reference the same child compartment as App-Dev.
        request["spec"]["networking"]["applications"][1]["compartment_name"] = (
            "app-dev-cmp"
        )

        errors = validate_request(request, self.schema)

        self.assertTrue(
            any("assigned to more than one application" in error for error in errors),
            f"Expected shared application compartment to be rejected: {errors}",
        )

    def test_unused_application_compartment_is_rejected(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        # Declare a valid Prod child compartment without assigning it to an application.
        request["spec"]["compartments"]["hierarchy"][3]["children"] = [
            {
                "name": "orphan-prod-cmp",
                "description": "Unassigned production application compartment",
            }
        ]

        errors = validate_request(request, self.schema)

        self.assertTrue(
            any("not assigned to any application" in error for error in errors),
            f"Expected unused application compartment to be rejected: {errors}",
        )


    def test_application_cannot_reference_root_compartment(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        request["spec"]["networking"]["applications"][0]["compartment_name"] = "dev-cmp"

        errors = validate_request(request, self.schema)

        self.assertTrue(
            errors,
            "Application referencing a root compartment should fail validation.",
        )
        self.assertTrue(
            any("does not match" in error for error in errors),
            f"Expected schema rejection of root compartment name. Actual errors: {errors}",
        )


    def test_application_environment_suffix_mismatch_is_rejected(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        request["spec"]["compartments"]["hierarchy"][1]["children"][0]["name"] = "app-test-cmp"
        request["spec"]["networking"]["applications"][0]["compartment_name"] = "app-test-cmp"

        errors = validate_request(request, self.schema)

        self.assertTrue(
            any("environment suffix" in error for error in errors),
            f"Expected environment suffix mismatch to be rejected. Actual errors: {errors}",
        )


    def test_quota_cannot_reference_undeclared_compartment(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        request["spec"]["governance"]["compute_quotas"] = [
            {
                "compartment": "payments-dev-cmp",
                "quota_name": "standard-e2-micro-core-count",
                "value": 2,
            }
        ]

        errors = validate_request(request, self.schema)

        self.assertTrue(
            any("unknown compartment" in error for error in errors),
            f"Expected undeclared quota compartment to be rejected. Actual errors: {errors}",
        )


    def test_duplicate_application_name_is_rejected(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        second_application = request["spec"]["networking"]["applications"][1]
        second_application["name"] = request["spec"]["networking"]["applications"][0]["name"]

        errors = validate_request(request, self.schema)

        self.assertTrue(
            any("Duplicate application name" in error for error in errors),
            f"Expected duplicate application name to be rejected. Actual errors: {errors}",
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
