#!/usr/bin/env python3
"""Replace the FUNC_BINARY_SOURCE env var in the bundle CSV with a CI artifacts URL."""

from __future__ import annotations

import argparse
import re
from pathlib import Path


FUNC_BINARY_SOURCE_ENTRY = re.compile(
    r"(?P<prefix>-\s+name:\s*FUNC_BINARY_SOURCE\s*\n\s+value:\s*)(?P<url>[^\s'\"]+)"
)

def replace_func_binary_source(csv: str, url: str) -> tuple[str, int]:
    """Replace the FUNC_BINARY_SOURCE value, preserving YAML formatting."""
    replacements = 0

    def replace(match: re.Match[str]) -> str:
        nonlocal replacements
        replacements += 1
        return f"{match.group('prefix')}{url}"

    return FUNC_BINARY_SOURCE_ENTRY.sub(replace, csv), replacements


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Replace the FUNC_BINARY_SOURCE URL in an operator bundle CSV."
    )
    parser.add_argument(
        "--url",
        required=True,
        help="New FUNC_BINARY_SOURCE URL",
    )
    parser.add_argument(
        "--csv",
        type=Path,
        default=Path("bundle/manifests/serverless-functions.clusterserviceversion.yaml"),
        help="Bundle CSV to update",
    )
    args = parser.parse_args()

    if not args.url:
        parser.error("--url must not be empty")

    if not FUNC_BINARY_SOURCE_ENTRY.search(args.csv.read_text(encoding="utf-8")):
        raise SystemExit(f"error: no FUNC_BINARY_SOURCE env var found in {args.csv}")

    original = args.csv.read_text(encoding="utf-8")
    updated, replacements = replace_func_binary_source(original, args.url)
    args.csv.write_text(updated, encoding="utf-8")
    print(f"replaced {replacements} FUNC_BINARY_SOURCE reference(s) in {args.csv} with {args.url}")


if __name__ == "__main__":
    main()
