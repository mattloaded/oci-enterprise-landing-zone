#!/usr/bin/env python3
"""Identify the single onboarding manifest changed between two commits."""

import argparse
import re
import subprocess
import sys
from pathlib import Path

import yaml

try:
    from .resolve_application_request import resolve_request
except ImportError:
    from resolve_application_request import resolve_request


ROOT = Path(__file__).resolve().parents[2]
REQUESTS_RELATIVE_DIR = Path("config/onboarding/requests")
DEFAULT_REQUESTS_DIR = ROOT / REQUESTS_RELATIVE_DIR
SHA_PATTERN = re.compile(r"^[0-9a-f]{40}$")


def detect_request(base_sha: str, head_sha: str, requests_dir: Path) -> str:
    if not SHA_PATTERN.fullmatch(base_sha) or not SHA_PATTERN.fullmatch(head_sha):
        raise ValueError("Base and head must be full 40-character commit SHAs.")

    try:
        result = subprocess.run(
            [
                "git",
                "diff",
                "--name-only",
                "--diff-filter=ACMRD",
                base_sha,
                head_sha,
                "--",
                REQUESTS_RELATIVE_DIR.as_posix(),
            ],
            cwd=ROOT,
            check=True,
            capture_output=True,
            text=True,
        )
    except subprocess.CalledProcessError as exc:
        raise RuntimeError(f"Unable to inspect commit changes: {exc.stderr}") from exc

    changed_paths = [
        line.strip()
        for line in result.stdout.splitlines()
        # if line.strip().endswith((".yaml", ".yml"))
        if line.strip().endswith(".yaml")
    ]

    if len(changed_paths) != 1:
        raise ValueError(
            "Expected exactly one changed onboarding YAML manifest; "
            f"found {len(changed_paths)}."
        )

    changed_path = (ROOT / changed_paths[0]).resolve()

    if not changed_path.is_relative_to(requests_dir.resolve()):
        raise ValueError("Changed manifest is outside the onboarding requests directory.")

    if not changed_path.is_file():
        raise FileNotFoundError(f"Changed manifest does not exist: {changed_path}")

    try:
        with changed_path.open("r", encoding="utf-8") as file:
            manifest = yaml.safe_load(file)
    except yaml.YAMLError as exc:
        raise ValueError(f"Changed manifest contains invalid YAML: {exc}") from exc

    if not isinstance(manifest, dict):
        raise ValueError("Changed manifest must contain a YAML mapping.")

    metadata = manifest.get("metadata")
    if not isinstance(metadata, dict):
        raise ValueError("Changed manifest metadata is missing or invalid.")

    request_id = metadata.get("request_id")
    if not isinstance(request_id, str):
        raise ValueError("Changed manifest must declare a string request_id.")

    resolved_path = resolve_request(request_id, requests_dir)

    if resolved_path.resolve() != changed_path:
        raise ValueError(
            f"Request ID {request_id} resolves to a different manifest."
        )

    return request_id


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Detect the single onboarding request changed by a commit."
    )
    parser.add_argument("--base-sha", required=True)
    parser.add_argument("--head-sha", required=True)
    parser.add_argument("--requests-dir", type=Path, default=DEFAULT_REQUESTS_DIR)
    args = parser.parse_args()

    try:
        request_id = detect_request(
            args.base_sha,
            args.head_sha,
            args.requests_dir,
        )
    except (ValueError, RuntimeError, FileNotFoundError) as exc:
        print(f"Manifest detection failed: {exc}", file=sys.stderr)
        return 1

    print(request_id)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())