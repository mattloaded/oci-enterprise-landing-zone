
#!/usr/bin/env python3

import argparse
import ipaddress
import json
import re
import sys
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[1]

DEFAULT_SCHEMA = ROOT / "schemas" / "landing-zone-request.schema.json"
DEFAULT_REQUEST = ROOT / "config" / "onboarding" / "poc-landing-zone.yaml"

TARGET_COMPARTMENTS = {
    "poc-cmp",
    "dev-cmp",
    "nonprod-cmp",
    "prod-cmp",
}

ENVIRONMENT_COMPARTMENTS = {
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


def collect_compartments(compartments, parent=None, depth=0):
    result = []

    for compartment in compartments:
        result.append({
            "name": compartment["name"],
            "parent": parent,
            "depth": depth,
        })

        result.extend(
            collect_compartments(
                compartment.get("children", []),
                compartment["name"],
                depth + 1,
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

    root_names = {item["name"] for item in hierarchy}

    if root_names != TARGET_COMPARTMENTS:
        missing = sorted(TARGET_COMPARTMENTS - root_names)
        unexpected = sorted(root_names - TARGET_COMPARTMENTS)

        if missing:
            errors.append(
                f"Target hierarchy is missing root compartments: {', '.join(missing)}."
            )

        if unexpected:
            errors.append(
                f"Unexpected root compartments in target hierarchy: {', '.join(unexpected)}."
            )

    unsupported = [
        item["name"]
        for item in compartments
        if item["depth"] > 1
    ]

    if unsupported:
        errors.append(
            "Application compartments cannot contain further nested compartments; "
            f"unsupported nesting found: {', '.join(unsupported)}."
        )

    parent_by_name = {
        item["name"]: item["parent"]
        for item in compartments
    }

    compartment_names = {
        item["name"]
        for item in compartments
    }

    application_compartments = {
        item["name"]
        for item in compartments
        if item["depth"] == 1
    }

    return (
        errors,
        compartment_names,
        parent_by_name,
        application_compartments,
    )


def parse_network(value, label, errors):
    try:
        return ipaddress.ip_network(value, strict=True)
    except ValueError as exc:
        errors.append(f"{label}: invalid CIDR '{value}': {exc}")
        return None


def validate_networking(
    request,
    compartment_names,
    parent_by_name,
    application_compartments,
):
    errors = []

    networking = request["spec"]["networking"]
    applications = networking["applications"]

    app_networks = []
    app_names = set()
    assigned_compartments = set()

    for app in applications:
        name = app["name"]
        normalized_name = name.lower()

        if normalized_name in app_names:
            errors.append(f"Duplicate application name: {name}")

        app_names.add(normalized_name)

        environment = app["environment"]
        expected_parent = ENVIRONMENT_COMPARTMENTS[environment]
        expected_suffix = ENVIRONMENT_SUFFIXES[environment]
        actual_compartment = app["compartment_name"]

        if actual_compartment not in compartment_names:
            errors.append(
                f"{name} references unknown target compartment: {actual_compartment}."
            )
        else:
            actual_parent = parent_by_name[actual_compartment]

            if actual_compartment not in application_compartments:
                errors.append(
                    f"{name} must reference an application child compartment, "
                    f"not root compartment {actual_compartment}."
                )

            elif actual_parent != expected_parent:
                errors.append(
                    f"{name} environment {environment} must reference a child "
                    f"of {expected_parent}, but {actual_compartment} belongs "
                    f"to {actual_parent}."
                )

            if actual_compartment in assigned_compartments:
                errors.append(
                    f"Application compartment {actual_compartment} is assigned "
                    "to more than one application."
                )

            assigned_compartments.add(actual_compartment)

            if not actual_compartment.endswith(f"-{expected_suffix}-cmp"):
                errors.append(
                    f"{name} compartment {actual_compartment} must use the "
                    f"environment suffix '-{expected_suffix}-cmp'."
                )

        vcn = parse_network(app["vcn_cidr"], f"{name} VCN", errors)

        if vcn is None:
            continue


        app_networks.append((name, vcn))

        subnet_config = app["subnets"]
        requested_count = subnet_config["requested_count"]
        definitions = subnet_config["definitions"]

        if len(definitions) > requested_count:
            errors.append(
                f"{name} defines {len(definitions)} subnets, "
                f"which exceeds the requested count of {requested_count}."
            )

        subnet_names = set()
        subnet_networks = []

        for index, definition in enumerate(definitions, start=1):
            subnet_name = definition.get("name")
            cidr = definition.get("cidr")

            display_name = subnet_name or f"unnamed subnet #{index}"

            if subnet_name:
                normalized_subnet_name = subnet_name.lower()

                if normalized_subnet_name in subnet_names:
                    errors.append(
                        f"{name} has duplicate subnet name: {subnet_name}."
                    )

                subnet_names.add(normalized_subnet_name)

            if not cidr:
                continue

            subnet = parse_network(
                cidr,
                f"{name} {display_name} subnet",
                errors,
            )

            if subnet is None:
                continue

            if subnet.version != vcn.version or not subnet.subnet_of(vcn):
                errors.append(
                    f"{name} {display_name} subnet {subnet} "
                    f"is not contained within VCN {vcn}."
                )

            subnet_networks.append((display_name, subnet))

        for index, (name_a, subnet_a) in enumerate(subnet_networks):
            for name_b, subnet_b in subnet_networks[index + 1:]:
                if subnet_a.overlaps(subnet_b):
                    errors.append(
                        f"{name} subnet overlap: {name_a} {subnet_a} "
                        f"and {name_b} {subnet_b}."
                    )


    for index, (name_a, network_a) in enumerate(app_networks):
        for name_b, network_b in app_networks[index + 1:]:
            if network_a.overlaps(network_b):
                errors.append(
                    f"Application VCN overlap: {name_a} {network_a} "
                    f"and {name_b} {network_b}."
                )

    unused_compartments = application_compartments - assigned_compartments

    if unused_compartments:
        errors.append(
            "Application compartments not assigned to any application: "
            f"{', '.join(sorted(unused_compartments))}."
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
                f"Quota references an unknown compartment: {compartment}."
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

    if errors:
        return errors

    (
        compartment_errors,
        compartment_names,
        parent_by_name,
        application_compartments,
    ) = validate_compartments(request)

    errors.extend(compartment_errors)

    errors.extend(
        validate_networking(
            request,
            compartment_names,
            parent_by_name,
            application_compartments,
        )
    )

    errors.extend(
        validate_governance(request, compartment_names)
    )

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

        if args.schema.suffix in (".yaml", ".yml"):
            schema = load_yaml(args.schema)
        else:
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
    print(f"Applications: {len(request['spec']['networking']['applications'])}")
    print("Compartment hierarchy and governance references: valid")

    return 0


if __name__ == "__main__":
    sys.exit(main())
