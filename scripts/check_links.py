#!/usr/bin/env python3
"""Validate relative Markdown links in tracked documentation files."""

from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
LINK_RE = re.compile(r"\[[^\]]+\]\(([^)]+)\)")


def main() -> int:
    files = [ROOT / "README.md", ROOT / "CHANGELOG.md"]
    for doc in sorted((ROOT / "docs").glob("*.md")):
        if not doc.name.startswith("IMPROVEMENT_PLAN_"):
            files.append(doc)
    broken: list[str] = []
    for f in files:
        if not f.is_file():
            continue
        text = f.read_text(encoding="utf-8")
        for m in LINK_RE.finditer(text):
            target = m.group(1).strip().split("#")[0]
            if not target or target.startswith(("http://", "https://", "mailto:", "file://")):
                continue
            resolved = (f.parent / target).resolve()
            if not resolved.exists():
                # Skip links referencing gitignored local plan files
                if "IMPROVEMENT_PLAN_" in target:
                    continue
                broken.append(f"{f.relative_to(ROOT)} -> {target}")
    if broken:
        print(f"BROKEN LINKS ({len(broken)}):")
        for b in broken:
            print(f"  - {b}")
        return 1
    print("OK: all relative Markdown links resolve")
    return 0


if __name__ == "__main__":
    sys.exit(main())
