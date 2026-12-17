#!/usr/bin/env python3

import json
import sys
import unittest
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
SCRIPTS_DIR = ROOT / "scripts"
sys.path.insert(0, str(SCRIPTS_DIR))

from scripts.validate_landing_zone_request import validate_request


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

    def test_empty_subnet_definitions_are_allowed(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        request["spec"]["networking"]["applications"][0]["subnets"]["definitions"] = []

        errors = validate_request(request, self.schema)

        self.assertEqual(
            errors,
            [],
            f"Empty subnet definitions should be allowed: {errors}",
        )


    def test_partial_subnet_definitions_are_allowed(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        app = request["spec"]["networking"]["applications"][0]
        app["subnets"]["requested_count"] = 3
        app["subnets"]["definitions"] = [
            {"name": "frontend"},
            {"cidr": "10.20.16.0/20"},
        ]

        errors = validate_request(request, self.schema)

        self.assertEqual(
            errors,
            [],
            f"Partial subnet definitions should be allowed: {errors}",
        )


    def test_subnet_definitions_exceeding_requested_count_are_rejected(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        app = request["spec"]["networking"]["applications"][0]
        app["subnets"]["requested_count"] = 2

        errors = validate_request(request, self.schema)

        self.assertTrue(
            any("exceeds the requested count" in error for error in errors),
            f"Expected excessive subnet definitions to be rejected: {errors}",
        )


    def test_duplicate_subnet_names_are_rejected(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        app = request["spec"]["networking"]["applications"][0]
        app["subnets"]["definitions"][1]["name"] = (
            app["subnets"]["definitions"][0]["name"]
        )

        errors = validate_request(request, self.schema)

        self.assertTrue(
            any("duplicate subnet name" in error.lower() for error in errors),
            f"Expected duplicate subnet names to be rejected: {errors}",
        )


    def test_overlapping_subnet_cidrs_are_rejected(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        app = request["spec"]["networking"]["applications"][0]
        app["subnets"]["definitions"][1]["cidr"] = "10.20.0.0/20"

        errors = validate_request(request, self.schema)

        self.assertTrue(
            any("subnet overlap" in error.lower() for error in errors),
            f"Expected overlapping subnet CIDRs to be rejected: {errors}",
        )


    def test_subnet_cidr_outside_vcn_is_rejected(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        app = request["spec"]["networking"]["applications"][0]
        app["subnets"]["definitions"][0]["cidr"] = "10.40.0.0/20"

        errors = validate_request(request, self.schema)

        self.assertTrue(
            any("is not contained within VCN" in error for error in errors),
            f"Expected subnet CIDR outside VCN to be rejected: {errors}",
        )


    def test_subnet_definition_without_name_or_cidr_is_rejected(self):
        request = load_request(POSITIVE_DIR / "poc-landing-zone.yaml")

        app = request["spec"]["networking"]["applications"][0]
        app["subnets"]["definitions"][0] = {}

        errors = validate_request(request, self.schema)

        self.assertTrue(
            errors,
            "A subnet definition without a name or CIDR should fail validation.",
        )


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
