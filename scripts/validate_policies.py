#!/usr/bin/env python3

import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1]
POLICIES = ROOT / "policies"

APP_SCOPES = {
    "app_dev": {
        "metadata_compartment": "APP-DEV-CMP",
        "statement_compartment": "ocipoc-app-dev-cmp",
        "group_prefix": "ocipoc-app-dev-",
    },
    "app_test": {
        "metadata_compartment": "APP-TEST-CMP",
        "statement_compartment": "ocipoc-app-test-cmp",
        "group_prefix": "ocipoc-app-test-",
    },
}

NETWORK_COMPARTMENT = "ocipoc-network-cmp"

STATEMENT_PATTERN = re.compile(
    r"^Allow group (\S+) to (manage|use|read) (\S+) "
    r"in compartment (\S+)$",
    re.IGNORECASE,
)


def load_yaml(path):
    with path.open(encoding="utf-8") as file:
        return yaml.safe_load(file)


def validate_fixture(test_path, allowed, restricted, scopes):
    fixture = load_yaml(test_path)
    policy = fixture["policy"]
    errors = []

    application = policy["application"]
    role = policy["role"]
    category = policy["category"]

    if category == "application":
        scope = APP_SCOPES.get(application)

        if not scope:
            errors.append(("invalid_application", "Unknown application." ))
            return errors

        if policy["compartment"] != scope["metadata_compartment"]:
            errors.append((
                "deny_cross_application_compartment_scope",
                "Policy metadata targets the wrong application compartment.",
            ))

        expected_compartment = scope["statement_compartment"]
        expected_group_prefix = scope["group_prefix"]

    elif category == "application_network":
        expected_compartment = NETWORK_COMPARTMENT
        expected_group_prefix = APP_SCOPES.get(
            application, {}
        ).get("group_prefix", "")

        if role != "developer":
            errors.append((
                "deny_network_role",
                "Only the developer role may receive shared network access.",
            ))

        if policy["compartment"] != "NETWORK-CMP":
            errors.append((
                "deny_network_scope",
                "Shared network policy must target NETWORK-CMP.",
            ))

    else:
        errors.append(("unsupported_category", f"Unsupported category: {category}"))
        return errors

    allowed_entries = allowed.get("allowed_permissions", [])
    restricted_entries = restricted.get("restricted_statements", [])

    for statement in policy.get("statements", []):
        normalized = statement.lower()

        for restriction in restricted_entries:
            for pattern in restriction.get("patterns", []):
                if pattern.lower() in normalized:
                    errors.append((
                        restriction["name"],
                        f"Restricted statement pattern found: {pattern}",
                    ))

        match = STATEMENT_PATTERN.match(statement.strip())

        if not match:
            errors.append((
                "invalid_statement_format",
                f"Unsupported OCI policy statement: {statement}",
            ))
            continue

        group, verb, resource_type, compartment = match.groups()


        role_group_names = {
            "developer": "developer",
            "operator": "operator",
            "read_only": "readonly",
        }

        role_suffix = role_group_names.get(role)

        if not role_suffix:
            errors.append((
                "invalid_role",
                f"Unsupported application role: {role}.",
            ))
        else:
            expected_group = f"{expected_group_prefix}{role_suffix}-group"

            if group != expected_group:
                errors.append((
                    "deny_invalid_role_group",
                    f"Expected group {expected_group}, received {group}.",
                ))


        if compartment.lower() != expected_compartment.lower():
            errors.append((
                "deny_cross_application_compartment_scope",
                f"Unexpected compartment target: {compartment}.",
            ))

        permission_scope = (
            "network_compartment"
            if category == "application_network"
            else "application_compartment"
        )

        permitted = any(
            entry.get("role") == role
            and entry.get("verb") == verb.lower()
            and entry.get("resource_type") == resource_type.lower()
            and entry.get("scope") == permission_scope
            and (
                permission_scope != "network_compartment"
                or entry.get("shared_access") is True
            )
            for entry in allowed_entries
        )

        if not permitted:
            errors.append((
                "permission_not_allowlisted",
                f"{role} cannot {verb} {resource_type} in {permission_scope}.",
            ))

    return errors


def main():
    allowed = load_yaml(POLICIES / "rules/allowed-permissions.yaml")
    restricted = load_yaml(POLICIES / "rules/restricted-statements.yaml")
    scopes = load_yaml(POLICIES / "rules/policy-scope-rules.yaml")

    test_files = sorted(
        list((POLICIES / "tests/positive").glob("*.yaml"))
        + list((POLICIES / "tests/negative").glob("*.yaml"))
    )

    if not test_files:
        print("ERROR: No policy test fixtures found.")
        return 1

    failures = 0

    for test_path in test_files:
        fixture = load_yaml(test_path)
        expected = fixture["expected_result"].lower()

        errors = validate_fixture(test_path, allowed, restricted, scopes)
        passed = not errors

        if expected == "pass":
            test_passed = passed
        elif expected == "fail":
            expected_rule = fixture.get("expected_failure", {}).get("rule")
            test_passed = (
                not passed
                and expected_rule
                and any(rule == expected_rule for rule, _ in errors)
            )
        else:
            test_passed = False

        status = "PASS" if test_passed else "FAIL"
        print(f"[{status}] {fixture['test_name']}")

        for _, message in errors:
            print(f"  - {message}")

        if not test_passed:
            failures += 1

    print(f"\nPolicy tests: {len(test_files) - failures} passed, {failures} failed.")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
