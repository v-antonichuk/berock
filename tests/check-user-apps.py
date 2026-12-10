#!/usr/bin/env python3
"""Reject user Applications that escape AppProject `apps` (ADR 0008)."""
import fnmatch
import pathlib
import sys

import yaml

ALLOWED_NS = ("bedrock-apps", "app-*")
errors = []
for path in sorted(pathlib.Path("k8s/apps/user").glob("*.yaml")):
    for doc in yaml.safe_load_all(path.read_text()):
        if not doc:
            continue
        spec = doc.get("spec", {})
        ns = spec.get("destination", {}).get("namespace", "")
        checks = {
            "kind must be Application": doc.get("kind") == "Application",
            "metadata.namespace must be bedrock-system":
                doc.get("metadata", {}).get("namespace") == "bedrock-system",
            "spec.project must be apps": spec.get("project") == "apps",
            "destination namespace must be bedrock-apps or app-*":
                any(fnmatch.fnmatch(ns, p) for p in ALLOWED_NS),
        }
        errors += [f"{path}: {msg}" for msg, ok in checks.items() if not ok]
print("\n".join(errors) or "user apps: ok")
sys.exit(1 if errors else 0)
