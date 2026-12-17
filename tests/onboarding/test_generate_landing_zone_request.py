import copy
import json
import unittest
from pathlib import Path

import yaml

from scripts.generate_landing_zone_request import (
    RequestError,
    generate_request,
    parse_issue_body,
    parse_subnet_definitions,
)

from scripts.validate_landing_zone_request import validate_request

ROOT = Path(__file__).resolve().parents[2]
FIXTURES = ROOT / "tests" / "onboarding" / "fixtures"
DEFAULTS_FILE = ROOT / "config" / "onboarding" / "platform-defaults.yaml"
SCHEMA_FILE = ROOT / "schemas" / "landing-zone-request.schema.json"


class TestLandingZoneRequestGenerator(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.defaults = yaml.safe_load(
            DEFAULTS_FILE.read_text(encoding="utf-8")
        )
        cls.schema = json.loads(
            SCHEMA_FILE.read_text(encoding="utf-8")
        )

    def load_fields(self, issue_number):
        body = (FIXTURES / f"issue-{issue_number}.md").read_text(
            encoding="utf-8"
        )
        return parse_issue_body(body)

    def generate_and_validate(self, issue_number):
        fields = self.load_fields(issue_number)
        request = generate_request(
            issue_number,
            fields,
            self.defaults,
        )
        errors = validate_request(request, self.schema)
        self.assertEqual(errors, [], "\n".join(errors))
        return request

    def test_fully_specified_subnets_generate_successfully(self):
        request = self.generate_and_validate(123)
        application = request["spec"]["networking"]["applications"][0]

        self.assertEqual(application["name"], "payments")
        self.assertEqual(application["environment"], "Dev")
        self.assertEqual(application["compartment_name"], "payments-dev-cmp")
        self.assertEqual(application["subnets"]["requested_count"], 3)
        self.assertEqual(
            len(application["subnets"]["definitions"]),
            3,
        )

    def test_empty_subnet_definitions_generate_successfully(self):
        request = self.generate_and_validate(124)
        application = request["spec"]["networking"]["applications"][0]

        self.assertEqual(application["name"], "inventory")
        self.assertEqual(application["compartment_name"], "inventory-test-cmp")
        self.assertEqual(application["subnets"]["requested_count"], 3)
        self.assertEqual(application["subnets"]["definitions"], [])

    def test_partial_subnet_definitions_are_preserved(self):
        request = self.generate_and_validate(125)
        definitions = (
            request["spec"]["networking"]["applications"][0]
            ["subnets"]["definitions"]
        )

        self.assertEqual(
            definitions,
            [
                {"name": "frontend", "cidr": "10.60.0.0/20"},
                {"name": "backend"},
                {"cidr": "10.60.16.0/20"},
            ],
        )

    def test_all_four_environment_roots_are_generated(self):
        request = self.generate_and_validate(123)

        roots = request["spec"]["compartments"]["hierarchy"]
        self.assertEqual(
            [root["name"] for root in roots],
            ["poc-cmp", "dev-cmp", "nonprod-cmp", "prod-cmp"],
        )

    def test_missing_required_issue_field_is_rejected(self):
        body = (
            FIXTURES / "issue-123.md"
        ).read_text(encoding="utf-8")

        body = body.replace(
            "### Application owner / team\n\npayments-team\n",
            "",
        )

        with self.assertRaisesRegex(RequestError, "Missing required"):
            parse_issue_body(body)

    def test_missing_acknowledgement_is_rejected(self):
        fields = self.load_fields(123)
        fields["acknowledgements"] = (
            "- [X] Any subnet CIDRs I have supplied have been reviewed."
        )

        with self.assertRaisesRegex(
            RequestError,
            "Required acknowledgement was not confirmed",
        ):
            generate_request(123, fields, self.defaults)

    def test_invalid_application_identifier_is_rejected(self):
        fields = self.load_fields(123)
        fields["application_name"] = "Payments-App"

        with self.assertRaisesRegex(
            RequestError,
            "Application identifier",
        ):
            generate_request(123, fields, self.defaults)

    def test_unsupported_environment_is_rejected(self):
        fields = self.load_fields(123)
        fields["environment"] = "Staging"

        with self.assertRaisesRegex(
            RequestError,
            "Unsupported environment",
        ):
            generate_request(123, fields, self.defaults)

    def test_invalid_vcn_cidr_is_rejected(self):
        fields = self.load_fields(123)
        fields["vcn_cidr"] = "10.40.0.999/16"

        with self.assertRaisesRegex(
            RequestError,
            "Invalid application VCN CIDR",
        ):
            generate_request(123, fields, self.defaults)

    def test_requested_subnet_count_above_platform_limit_is_rejected(self):
        fields = self.load_fields(123)
        fields["requested_subnet_count"] = "17"

        with self.assertRaisesRegex(
            RequestError,
            "Requested subnet count must be between",
        ):
            generate_request(123, fields, self.defaults)

    def test_more_definitions_than_requested_are_rejected(self):
        fields = self.load_fields(123)
        fields["requested_subnet_count"] = "2"

        with self.assertRaisesRegex(
            RequestError,
            "exceeds requested subnet count",
        ):
            generate_request(123, fields, self.defaults)

    def test_invalid_subnet_definition_format_is_rejected(self):
        with self.assertRaisesRegex(
            RequestError,
            "unsupported format",
        ):
            parse_subnet_definitions("frontend: 10.40.0.0/20")

    def test_invalid_subnet_cidr_is_rejected(self):
        with self.assertRaisesRegex(
            RequestError,
            "invalid CIDR",
        ):
            parse_subnet_definitions("name: frontend, cidr: invalid-cidr")

    def test_duplicate_subnet_field_is_rejected(self):
        with self.assertRaisesRegex(
            RequestError,
            "duplicate name field",
        ):
            parse_subnet_definitions(
                "name: frontend, name: backend"
            )


if __name__ == "__main__":
    unittest.main()
