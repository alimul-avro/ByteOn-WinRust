#!/usr/bin/env python3
"""Verify text files in ByteOn-WinRust use UTF-8 without BOM and LF line endings."""

from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent.parent
CHECK_EXTS = {".rhai", ".py", ".md", ".yml", ".yaml", ".ini", ".txt"}


def main() -> int:
    errors: list[str] = []
    for path in sorted(ROOT.rglob("*")):
        if not path.is_file() or ".git" in path.parts or path.suffix.lower() not in CHECK_EXTS:
            continue
        raw = path.read_bytes()
        rel = path.relative_to(ROOT)
        if raw.startswith(b"\xef\xbb\xbf"):
            errors.append(f"{rel}: starts with UTF-8 BOM")
        if b"\r\n" in raw:
            errors.append(f"{rel}: contains CRLF line endings")
    if errors:
        print(f"HYGIENE FAIL ({len(errors)}):")
        for e in errors:
            print(f"  - {e}")
        return 1
    print("OK: all text files use LF endings without UTF-8 BOM")
    return 0


if __name__ == "__main__":
    sys.exit(main())
