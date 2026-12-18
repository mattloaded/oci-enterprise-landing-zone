#!/usr/bin/env python3

import argparse
import json
import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
SCHEMA_FILE = ROOT / "schemas" / "landing-zone-request.schema.json"

sys.path.insert(0, str(ROOT / "scripts"))

from validate_landing_zone_request import validate_request


ENVIRONMENT_ROOTS = {
    "POC": "poc-cmp",
    "Dev": "dev-cmp",
    "NonProd": "nonprod-cmp",
    "Prod": "prod-cmp",
}

ENVIRONMENT_SUFFIXES = {
    "POC": "poc",
    "Dev": "dev",
    "NonProd": "test",
    "Prod": "prod",
}


class InputGenerationError(ValueError):
    pass


def load_yaml(path):
    with path.open(encoding="utf-8") as file:
        return yaml.safe_load(file)


def load_json(path):
    with path.open(encoding="utf-8") as file:
        return json.load(file)


def generate_inputs(request, environment_compartment_ids, schema):
    """Generate OpenTofu inputs from one validated onboarding request."""

    errors = validate_request(request, schema)

    if errors:
        raise InputGenerationError(
            "Onboarding request validation failed:\n- "
            + "\n- ".join(errors)
        )

    metadata = request["metadata"]
    applications = request["spec"]["networking"]["applications"]

    if len(applications) != 1:
        raise InputGenerationError(
            "Application compartment provisioning requires exactly one application per request."
        )

    request_id = metadata["request_id"]

    if not re.fullmatch(r"GH-[0-9]+", request_id):
        raise InputGenerationError(
            "request_id must use the immutable GH-<issue-number> format."
        )

    application = applications[0]
    application_name = application["name"]
    environment = application["environment"]
    compartment_name = application["compartment_name"]

    expected_root = ENVIRONMENT_ROOTS[environment]
    expected_suffix = ENVIRONMENT_SUFFIXES[environment]

    expected_name = f"{application_name.lower()}-{expected_suffix}-cmp"

    if compartment_name != expected_name:
        raise InputGenerationError(
            f"Application compartment must be named {expected_name}."
        )

    hierarchy = request["spec"]["compartments"]["hierarchy"]

    matching_roots = [
        root for root in hierarchy
        if root["name"] == expected_root
    ]

    if len(matching_roots) != 1:
        raise InputGenerationError(
            f"Expected exactly one environment root: {expected_root}."
        )

    matching_children = [
        child
        for child in matching_roots[0].get("children", [])
        if child["name"] == compartment_name
    ]

    if len(matching_children) != 1:
        raise InputGenerationError(
            f"Expected exactly one matching application compartment "
            f"under {expected_root}."
        )

    required_keys = {"poc", "dev", "nonprod", "prod"}

    if not isinstance(environment_compartment_ids, dict):
        raise InputGenerationError(
            "Environment compartment IDs must be a JSON object."
        )

    if set(environment_compartment_ids) != required_keys:
        raise InputGenerationError(
            "Environment compartment IDs must contain exactly "
            "poc, dev, nonprod, and prod."
        )

    for key, ocid in environment_compartment_ids.items():
        if not isinstance(ocid, str) or not ocid.strip():
            raise InputGenerationError(
                f"Environment compartment OCID for {key} is empty or invalid."
            )

    parent_key = {
        "POC": "poc",
        "Dev": "dev",
        "NonProd": "nonprod",
        "Prod": "prod",
    }[environment]

    return {
        "request_id": request_id,
        "application_name": application_name,
        "compartment_name": compartment_name,
        "compartment_description": matching_children[0]["description"],
        "environment": environment,
        "environment_compartment_ids": environment_compartment_ids,
    }


def main():
    parser = argparse.ArgumentParser(
        description="Generate application compartment OpenTofu inputs."
    )

    parser.add_argument("--request", required=True, type=Path)
    parser.add_argument(
        "--environment-compartment-ids",
        required=True,
        type=Path,
        help="JSON output from the 15-compartments compartment_ids output.",
    )
    parser.add_argument("--schema", type=Path, default=SCHEMA_FILE)
    parser.add_argument("--output", required=True, type=Path)

    args = parser.parse_args()

    try:
        request = load_yaml(args.request)
        environment_ids = load_json(args.environment_compartment_ids)
        schema = load_json(args.schema)

        inputs = generate_inputs(request, environment_ids, schema)

        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(
            json.dumps(inputs, indent=2) + "\n",
            encoding="utf-8",
        )

        print("Application compartment input generation: PASSED")
        print(f"Request: {inputs['request_id']}")
        print(f"Application: {inputs['application_name']}")
        print(f"Environment: {inputs['environment']}")
        print(f"Compartment: {inputs['compartment_name']}")
        print(f"Output: {args.output}")

    except (
        OSError,
        yaml.YAMLError,
        json.JSONDecodeError,
        InputGenerationError,
    ) as exc:
        print("Application compartment input generation: FAILED")
        print(f"  {exc}")
        return 1

    return 0


if __name__ == "__main__":
    sys.exit(main())
