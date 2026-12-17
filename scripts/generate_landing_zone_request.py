
#!/usr/bin/env python3

import argparse
import ipaddress
import json
import re
import sys
from pathlib import Path

import yaml

try:
    from .validate_landing_zone_request import validate_request
except ImportError:
    from validate_landing_zone_request import validate_request


ROOT = Path(__file__).resolve().parents[1]

DEFAULTS_FILE = ROOT / "config" / "onboarding" / "platform-defaults.yaml"
SCHEMA_FILE = ROOT / "schemas" / "landing-zone-request.schema.json"
OUTPUT_DIR = ROOT / "config" / "onboarding" / "requests"

FIELD_LABELS = {
    "application_name": "Application identifier",
    "application_description": "Application description",
    "application_owner": "Application owner / team",
    "technical_contact": "Technical contact email",
    "environment": "Target environment",
    "vcn_cidr": "Application VCN CIDR",
    "requested_subnet_count": "Number of application subnets required",
    "subnet_definitions": "Optional subnet names and CIDRs",
    "acknowledgements": "Request acknowledgements",
}

ENVIRONMENT_SUFFIXES = {
    "POC": "poc",
    "Dev": "dev",
    "NonProd": "test",
    "Prod": "prod",
}

ENVIRONMENT_ROOTS = {
    "POC": "poc",
    "Dev": "dev",
    "NonProd": "nonprod",
    "Prod": "prod",
}


class RequestError(ValueError):
    pass


def parse_issue_body(body):
    """Extract GitHub Issue Form values using their Markdown headings."""
    fields = {}
    current_heading = None
    current_lines = []

    def save():
        if current_heading:
            fields[current_heading] = "\n".join(current_lines).strip()

    for line in body.splitlines():
        if line.startswith("### "):
            save()
            current_heading = line[4:].strip()
            current_lines = []
        elif current_heading:
            current_lines.append(line)

    save()

    result = {}

    for key, label in FIELD_LABELS.items():
        value = fields.get(label, "").strip()

        if key == "subnet_definitions":
            result[key] = value
        elif key == "acknowledgements":
            result[key] = value
        elif not value:
            raise RequestError(f"Missing required Issue Form field: {label}")

        else:
            result[key] = value

    return result


def parse_subnet_definitions(value):
    if not value or value.strip().lower() in {
        "_no response_",
        "no response",
        "none",
        "n/a",
    }:
        return []
    """Parse one subnet per line; name and CIDR may be supplied independently."""
    definitions = []

    for line_number, raw_line in enumerate(value.splitlines(), start=1):
        line = raw_line.strip()

        if not line:
            continue

        definition = {}

        for part in line.split(","):
            part = part.strip()

            name_match = re.fullmatch(r"name:\s*(.+)", part, re.IGNORECASE)
            cidr_match = re.fullmatch(r"cidr:\s*(.+)", part, re.IGNORECASE)

            if name_match:
                if "name" in definition:
                    raise RequestError(
                        f"Subnet line {line_number}: duplicate name field."
                    )
                definition["name"] = name_match.group(1).strip()

            elif cidr_match:
                if "cidr" in definition:
                    raise RequestError(
                        f"Subnet line {line_number}: duplicate CIDR field."
                    )
                definition["cidr"] = cidr_match.group(1).strip()

            else:
                raise RequestError(
                    f"Subnet line {line_number}: unsupported format: {part}"
                )

        if not definition:
            raise RequestError(
                f"Subnet line {line_number}: provide a name or CIDR."
            )

        if "name" in definition:
            if not re.fullmatch(r"[a-z][a-z0-9-]{1,29}", definition["name"]):
                raise RequestError(
                    f"Subnet line {line_number}: invalid subnet name "
                    f"'{definition['name']}'."
                )

        if "cidr" in definition:
            try:
                ipaddress.ip_network(definition["cidr"], strict=True)
            except ValueError as exc:
                raise RequestError(
                    f"Subnet line {line_number}: invalid CIDR: {exc}"
                ) from exc

        definitions.append(definition)

    return definitions


def validate_acknowledgements(value):
    required = [
        "Any subnet CIDRs I have supplied have been reviewed",
        "I confirm that the application owner is aware",
        "I understand that submitting this request does not automatically",
    ]

    checked = [
        line.strip()
        for line in value.splitlines()
        if re.match(r"^\s*-\s*\[[xX]\]", line)
    ]

    for phrase in required:
        if not any(phrase in line for line in checked):
            raise RequestError(
                f"Required acknowledgement was not confirmed: {phrase}"
            )


def generate_request(issue_number, fields, defaults):
    app_name = fields["application_name"].strip()
    environment = fields["environment"].strip()

    if not re.fullmatch(r"[a-z][a-z0-9-]{1,49}", app_name):
        raise RequestError(
            "Application identifier must be lowercase, start with a letter, "
            "and contain only letters, numbers, and hyphens (2–50 characters)."
        )

    if environment not in ENVIRONMENT_SUFFIXES:
        raise RequestError(f"Unsupported environment: {environment}")

    try:
        vcn = ipaddress.ip_network(fields["vcn_cidr"].strip(), strict=True)
    except ValueError as exc:
        raise RequestError(f"Invalid application VCN CIDR: {exc}") from exc

    if vcn.version != 4:
        raise RequestError("Only IPv4 VCN CIDRs are currently supported.")

    try:
        requested_count = int(fields["requested_subnet_count"].strip())
    except ValueError as exc:
        raise RequestError("Requested subnet count must be an integer.") from exc

    maximum = defaults["onboarding"]["maximum_subnets_per_application"]

    if not 1 <= requested_count <= maximum:
        raise RequestError(
            f"Requested subnet count must be between 1 and {maximum}."
        )

    definitions = parse_subnet_definitions(fields["subnet_definitions"])

    if len(definitions) > requested_count:
        raise RequestError(
            "Number of supplied subnet definitions exceeds requested subnet count."
        )

    validate_acknowledgements(fields["acknowledgements"])

    suffix = ENVIRONMENT_SUFFIXES[environment]
    compartment_name = f"{app_name}-{suffix}-cmp"
    root_key = ENVIRONMENT_ROOTS[environment]

    roots = []

    for root in defaults["compartments"]["roots"]:
        root_entry = {
            "name": root["name"],
            "description": root["description"],
            "tags": {"Environment": root["environment"]},
            "children": [],
        }

        if root["key"] == root_key:
            root_entry["children"].append({
                "name": compartment_name,
                "description": f"Application {app_name} workload compartment",
                "tags": {
                    "Application": app_name,
                    "Environment": environment,
                },
            })

        roots.append(root_entry)

    hub_defaults = defaults["networking"]["hub"]

    return {
        "apiVersion": "landingzone.oci/v1alpha1",
        "kind": "LandingZoneRequest",
        "metadata": {
            "name": f"onboard-{issue_number}",
            "request_id": f"GH-{issue_number}",
            "owner": fields["application_owner"].strip(),
            "description": fields["application_description"].strip(),
        },
        "spec": {
            "tenancy": {
                "region": defaults["tenancy"]["region"],
                "service_label": defaults["tenancy"]["service_label"],
            },
            "compartments": {
                "hierarchy": roots,
            },
            "networking": {
                "hub": {
                    "mode": hub_defaults["mode"],
                    "name": hub_defaults["name"],
                    "existing": dict(hub_defaults["existing"]),
                },
                "applications": [{
                    "name": app_name,
                    "environment": environment,
                    "compartment_name": compartment_name,
                    "vcn_cidr": str(vcn),
                    "subnets": {
                        "requested_count": requested_count,
                        "definitions": definitions,
                    },
                }],
            },
            "identity": {
                "profile": defaults["identity"]["profile"],
            },
            "governance": {
                "profile": defaults["governance"]["profile"],
                "compute_quotas": defaults["governance"]["compute_quotas"],
                "cloud_guard": {
                    "enabled": defaults["governance"]["cloud_guard"]["enabled"],
                },
            },
        },
    }


def main():
    parser = argparse.ArgumentParser(
        description="Generate an OCI Landing Zone request from a GitHub Issue Form body."
    )
    parser.add_argument("--issue-number", required=True, type=int)
    parser.add_argument("--issue-body-file", required=True, type=Path)
    parser.add_argument("--defaults", type=Path, default=DEFAULTS_FILE)
    parser.add_argument("--schema", type=Path, default=SCHEMA_FILE)
    parser.add_argument("--output", type=Path)

    args = parser.parse_args()

    try:
        if args.issue_number < 1:
            raise RequestError("Issue number must be positive.")

        body = args.issue_body_file.read_text(encoding="utf-8")
        defaults = yaml.safe_load(args.defaults.read_text(encoding="utf-8"))
        schema = json.loads(args.schema.read_text(encoding="utf-8"))

        fields = parse_issue_body(body)
        request = generate_request(args.issue_number, fields, defaults)

        errors = validate_request(request, schema)

        if errors:
            raise RequestError(
                "Generated request failed validation:\n- " + "\n- ".join(errors)
            )

        output = args.output or (
            OUTPUT_DIR
            / f"issue-{args.issue_number}-{request['spec']['networking']['applications'][0]['name']}-{request['spec']['networking']['applications'][0]['environment'].lower()}.yaml"
        )

        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_text(
            yaml.safe_dump(
                request,
                sort_keys=False,
                allow_unicode=True,
                default_flow_style=False,
            ),
            encoding="utf-8",
        )

        print("Landing Zone request generation: PASSED")
        print(f"Issue: #{args.issue_number}")
        print(f"Application: {request['spec']['networking']['applications'][0]['name']}")
        print(f"Environment: {request['spec']['networking']['applications'][0]['environment']}")
        print(f"Compartment: {request['spec']['networking']['applications'][0]['compartment_name']}")
        print(f"Output: {output}")

    except (OSError, yaml.YAMLError, json.JSONDecodeError, RequestError) as exc:
        print(f"Landing Zone request generation: FAILED")
        print(f"  {exc}")
        return 1

    return 0


if __name__ == "__main__":
    sys.exit(main())
