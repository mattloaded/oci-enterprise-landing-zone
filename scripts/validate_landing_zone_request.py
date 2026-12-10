#!/usr/bin/env python3

import argparse
import ipaddress
import sys
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[1]

DEFAULT_SCHEMA = ROOT / "schemas" / "landing-zone-request.schema.json"
DEFAULT_REQUEST = ROOT / "config" / "onboarding" / "poc-landing-zone.yaml"

# POC-approved Compute quota names.
ALLOWED_QUOTAS = {
    "standard-e2-micro-core-count",
}


def load_yaml(path):
    with path.open(encoding="utf-8") as file:
        return yaml.safe_load(file)


def validate_schema(request, schema):
    validator = Draft202012Validator(schema)
    errors = []

    for error in sorted(validator.iter_errors(request), key=lambda e: list(e.path)):
        location = ".".join(str(part) for part in error.absolute_path)
        location = location or "<root>"
        errors.append(f"{location}: {error.message}")

    return errors


def collect_compartments(compartments, parent=None):
    result = []
    for compartment in compartments:
        result.append({
            "name": compartment["name"],
            "parent": parent,
        })
        result.extend(
            collect_compartments(
                compartment.get("children", []),
                compartment["name"],
            )
        )
    return result


def validate_compartments(request):
    errors = []
    hierarchy = request["spec"]["compartments"]["hierarchy"]
    compartments = collect_compartments(hierarchy)

    names = [item["name"].lower() for item in compartments]

    if len(names) != len(set(names)):
        errors.append("Duplicate compartment names found in hierarchy.")

    return errors, {item["name"] for item in compartments}


def parse_network(value, label, errors):
    try:
        return ipaddress.ip_network(value, strict=True)
    except ValueError as exc:
        errors.append(f"{label}: invalid CIDR '{value}': {exc}")
        return None


def validate_networking(request):
    errors = []
    networking = request["spec"]["networking"]
    applications = networking["applications"]

    app_networks = []
    app_names = set()

    for app in applications:
        name = app["name"]

        if name.lower() in app_names:
            errors.append(f"Duplicate application name: {name}")
        app_names.add(name.lower())

        vcn = parse_network(
            app["vcn_cidr"],
            f"{name} VCN",
            errors,
        )

        if vcn is None:
            continue

        app_networks.append((name, vcn))

        subnet_networks = []

        for tier, cidr in app["subnets"].items():
            subnet = parse_network(
                cidr,
                f"{name} {tier} subnet",
                errors,
            )

            if subnet is None:
                continue

            if subnet.version != vcn.version or not subnet.subnet_of(vcn):
                errors.append(
                    f"{name} {tier} subnet {subnet} is not contained "
                    f"within VCN {vcn}."
                )

            subnet_networks.append((tier, subnet))

        for index, (tier_a, subnet_a) in enumerate(subnet_networks):
            for tier_b, subnet_b in subnet_networks[index + 1:]:
                if subnet_a.overlaps(subnet_b):
                    errors.append(
                        f"{name} subnet overlap: {tier_a} {subnet_a} "
                        f"and {tier_b} {subnet_b}."
                    )

    for index, (name_a, network_a) in enumerate(app_networks):
        for name_b, network_b in app_networks[index + 1:]:
            if network_a.overlaps(network_b):
                errors.append(
                    f"Application VCN overlap: {name_a} {network_a} "
                    f"and {name_b} {network_b}."
                )

    return errors


def validate_governance(request, compartment_names):
    errors = []
    governance = request["spec"]["governance"]

    for quota in governance["compute_quotas"]:
        compartment = quota["compartment"]
        quota_name = quota["quota_name"]

        if compartment not in compartment_names:
            errors.append(
                f"Quota references unknown compartment: {compartment}."
            )

        if quota_name not in ALLOWED_QUOTAS:
            errors.append(
                f"Quota name is not approved for this POC: {quota_name}."
            )

        if quota["value"] < 1:
            errors.append(
                f"Quota value must be positive for {compartment}."
            )

    return errors


def validate_request(request, schema):
    errors = validate_schema(request, schema)

    # Semantic checks require the expected structure.
    if errors:
        return errors

    compartment_errors, compartment_names = validate_compartments(request)
    errors.extend(compartment_errors)

    errors.extend(validate_networking(request))
    errors.extend(validate_governance(request, compartment_names))

    return errors


def main():
    parser = argparse.ArgumentParser(
        description="Validate an OCI Landing Zone onboarding request."
    )
    parser.add_argument(
        "--request",
        type=Path,
        default=DEFAULT_REQUEST,
        help="Path to the onboarding YAML request.",
    )
    parser.add_argument(
        "--schema",
        type=Path,
        default=DEFAULT_SCHEMA,
        help="Path to the JSON schema.",
    )
    args = parser.parse_args()

    try:
        request = load_yaml(args.request)
        schema = load_yaml(args.schema) if args.schema.suffix in (".yaml", ".yml") else None

        if schema is None:
            import json
            with args.schema.open(encoding="utf-8") as file:
                schema = json.load(file)

        if not isinstance(request, dict):
            print("FAIL: Request YAML must contain a mapping/object.")
            return 1

        errors = validate_request(request, schema)

    except FileNotFoundError as exc:
        print(f"FAIL: File not found: {exc.filename}")
        return 1
    except yaml.YAMLError as exc:
        print(f"FAIL: Invalid YAML: {exc}")
        return 1
    except Exception as exc:
        print(f"FAIL: Validation could not run: {exc}")
        return 1

    if errors:
        print("Landing Zone request validation: FAILED")
        for error in errors:
            print(f"  - {error}")
        return 1

    print("Landing Zone request validation: PASSED")
    print(f"Request: {request['metadata']['name']}")
    print(f"Region: {request['spec']['tenancy']['region']}")
    print(f"Hub mode: {request['spec']['networking']['hub']['mode']}")
    print(
        "Applications: "
        f"{len(request['spec']['networking']['applications'])}"
    )
    print("Compartment hierarchy and governance references: valid")
    return 0


if __name__ == "__main__":
    sys.exit(main())
