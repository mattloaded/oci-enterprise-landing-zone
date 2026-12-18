#!/usr/bin/env python3
"""Resolve one onboarding manifest by its immutable request ID."""

import argparse
import sys
from pathlib import Path

import yaml


ROOT = Path(__file__).resolve().parents[2]
DEFAULT_REQUESTS_DIR = ROOT / "config" / "onboarding" / "requests"


def resolve_request(request_id: str, requests_dir: Path) -> Path:
    if not request_id or not request_id.startswith("GH-"):
        raise ValueError("Request ID must use the GH-<issue-number> format.")

    if not request_id[3:].isdigit():
        raise ValueError("Request ID must use the GH-<issue-number> format.")

    if not requests_dir.is_dir():
        raise FileNotFoundError(f"Requests directory does not exist: {requests_dir}")

    matches = []

    for manifest_path in sorted(requests_dir.glob("*.yaml")):
        try:
            with manifest_path.open("r", encoding="utf-8") as file:
                manifest = yaml.safe_load(file)
        except yaml.YAMLError as exc:
            raise ValueError(
                f"Unable to parse onboarding manifest {manifest_path}: {exc}"
            ) from exc

        if not isinstance(manifest, dict):
            raise ValueError(f"Manifest must contain a YAML mapping: {manifest_path}")

        metadata = manifest.get("metadata")
        if not isinstance(metadata, dict):
            raise ValueError(f"Manifest metadata is missing or invalid: {manifest_path}")

        if metadata.get("request_id") == request_id:
            matches.append(manifest_path)

    if not matches:
        raise FileNotFoundError(
            f"No onboarding manifest found for request ID {request_id}."
        )

    if len(matches) > 1:
        paths = ", ".join(str(path) for path in matches)
        raise ValueError(
            f"Request ID {request_id} is duplicated across manifests: {paths}"
        )

    return matches[0]


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Resolve an onboarding manifest by request ID."
    )
    parser.add_argument("--request-id", required=True)
    parser.add_argument(
        "--requests-dir",
        type=Path,
        default=DEFAULT_REQUESTS_DIR,
    )
    args = parser.parse_args()

    try:
        manifest_path = resolve_request(args.request_id, args.requests_dir)
    except (FileNotFoundError, ValueError) as exc:
        print(f"Request resolution failed: {exc}", file=sys.stderr)
        return 1

    print(manifest_path.resolve())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())