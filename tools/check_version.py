#!/usr/bin/env python3
"""Check that app/VERSION (shown on the page) matches the top version in CHANGELOG.md.

  ## [v1.9.0] - Unreleased   ->  app/VERSION must be 1.9.0-dev
  ## [v1.9.0] - 2026-12-20   ->  app/VERSION must be 1.9.0
"""
import re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
line = next((l for l in (ROOT / "CHANGELOG.md").read_text(encoding="utf-8").splitlines()
             if re.match(r"^## \[v\d+\.\d+\.\d+\]", l)), "")
m = re.match(r"^## \[v(\d+\.\d+\.\d+)\]\s*-\s*(.*)$", line)
if not m:
    sys.exit("No version heading found in CHANGELOG.md")
want = m.group(1) + ("-dev" if "unreleased" in m.group(2).lower() else "")
have = (ROOT / "app" / "VERSION").read_text(encoding="utf-8").strip()
if have != want:
    sys.exit(f"app/VERSION is {have!r} but CHANGELOG.md's top heading ({line.strip()}) needs {want!r}. "
             f"Set app/VERSION to {want}.")
print(f"Version OK: {have}")
