import copy
import json
import unittest
from pathlib import Path

from scripts.onboarding.generate_application_compartment_inputs import (
    InputGenerationError,
    generate_inputs,
)
from scripts.validate_landing_zone_request import validate_request

ROOT = Path(__file__).resolve().parents[2]

REQUEST_FILE = (
    ROOT
    / "config"
    / "onboarding"
    / "requests"
    / "issue-6-onboarding-smoke-test-2-dev.yaml"
)

SCHEMA_FILE = ROOT / "schemas" / "landing-zone-request.schema.json"

ENVIRONMENTS = {
    "POC": ("poc-cmp", "poc"),
    "Dev": ("dev-cmp", "dev"),
    "NonProd": ("nonprod-cmp", "test"),
    "Prod": ("prod-cmp", "prod"),
}

ENVIRONMENT_IDS = {
    "poc": "ocid1.compartment.oc1..poc",
    "dev": "ocid1.compartment.oc1..dev",
    "nonprod": "ocid1.compartment.oc1..nonprod",
    "prod": "ocid1.compartment.oc1..prod",
}


class TestApplicationCompartmentInputs(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        import yaml

        with REQUEST_FILE.open(encoding="utf-8") as file:
            cls.base_request = yaml.safe_load(file)

        with SCHEMA_FILE.open(encoding="utf-8") as file:
            cls.schema = json.load(file)

    def make_request(self, environment):
        request = copy.deepcopy(self.base_request)

        root_name, suffix = ENVIRONMENTS[environment]

        application = request["spec"]["networking"]["applications"][0]
        application["name"] = "sample"
        compartment_name = f"sample-{suffix}-cmp"
        application["environment"] = environment
        application["compartment_name"] = compartment_name

        hierarchy = request["spec"]["compartments"]["hierarchy"]

        for root in hierarchy:
            root["children"] = []

        matching_root = next(
            root for root in hierarchy
            if root["name"] == root_name
        )

        matching_root["children"] = [{
            "name": compartment_name,
            "description": f"Application sample workload compartment ({environment})",
            "tags": {
                "Application": "sample",
                "Environment": environment,
            },
        }]

        return request

    def test_all_four_environment_roots_are_supported(self):
        for environment, (root_name, suffix) in ENVIRONMENTS.items():
            with self.subTest(environment=environment):
                request = self.make_request(environment)

                inputs = generate_inputs(
                    request,
                    ENVIRONMENT_IDS,
                    self.schema,
                )

                self.assertEqual(inputs["environment"], environment)
                self.assertEqual(inputs["compartment_name"], f"sample-{suffix}-cmp",)
                self.assertEqual(
                    inputs["environment_compartment_ids"],
                    ENVIRONMENT_IDS,
                )

    def test_multiple_applications_are_rejected(self):
        request = self.make_request("Dev")
        second_application = copy.deepcopy(
            request["spec"]["networking"]["applications"][0]
        )
        second_application["name"] = "another-app"
        second_application["compartment_name"] = "another-app-dev-cmp"
        request["spec"]["networking"]["applications"].append(
            second_application
        )

        with self.assertRaises(InputGenerationError):
            generate_inputs(request, ENVIRONMENT_IDS, self.schema)

    def test_application_under_wrong_environment_root_is_rejected(self):
        request = self.make_request("Dev")

        hierarchy = request["spec"]["compartments"]["hierarchy"]
        dev_root = next(root for root in hierarchy if root["name"] == "dev-cmp")
        nonprod_root = next(
            root for root in hierarchy if root["name"] == "nonprod-cmp"
        )

        nonprod_root["children"] = dev_root["children"]
        dev_root["children"] = []

        with self.assertRaises(InputGenerationError):
            generate_inputs(request, ENVIRONMENT_IDS, self.schema)

    def test_invalid_request_id_is_rejected(self):
        request = self.make_request("Dev")
        request["metadata"]["request_id"] = "manual-request"

        with self.assertRaises(InputGenerationError):
            generate_inputs(request, ENVIRONMENT_IDS, self.schema)

    def test_missing_environment_compartment_id_is_rejected(self):
        request = self.make_request("Dev")
        incomplete_ids = {
            key: value
            for key, value in ENVIRONMENT_IDS.items()
            if key != "prod"
        }

        with self.assertRaises(InputGenerationError):
            generate_inputs(request, incomplete_ids, self.schema)


if __name__ == "__main__":
    unittest.main()
