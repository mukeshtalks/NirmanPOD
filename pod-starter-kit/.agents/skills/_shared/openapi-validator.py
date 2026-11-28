#!/usr/bin/env python3
"""Validates docs/pod/CONTEXT_CAPSULE.md token/word budget and docs/pod/API_CONTRACT.yaml."""

import pathlib
import sys


def main() -> int:
    capsule = pathlib.Path("docs/pod/CONTEXT_CAPSULE.md")
    contract = pathlib.Path("docs/pod/API_CONTRACT.yaml")

    if not capsule.exists() or not contract.exists():
        print(
            "ERROR: Missing docs/pod/CONTEXT_CAPSULE.md or docs/pod/API_CONTRACT.yaml",
            file=sys.stderr,
        )
        return 1

    capsule_text = capsule.read_text(encoding="utf-8").strip()
    contract_text = contract.read_text(encoding="utf-8").strip()

    if not capsule_text or not contract_text:
        print("ERROR: CONTEXT_CAPSULE.md or API_CONTRACT.yaml is empty.", file=sys.stderr)
        return 1

    words = len(capsule_text.split())
    if words > 450:
        print(
            f"WARNING: CONTEXT_CAPSULE.md is {words} words (~{int(words * 1.3)} tokens). Trim to <=450 words.",
            file=sys.stderr,
        )
        return 2

    if "openapi:" not in contract_text or "paths:" not in contract_text:
        print(
            "ERROR: API_CONTRACT.yaml must be a valid OpenAPI 3.x spec with 'openapi:' and 'paths:'.",
            file=sys.stderr,
        )
        return 3

    print(f"OK: Context capsule ({words} words) and API contract verified.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
