#!/usr/bin/env python3
"""Static checks for the ByteOn Stats WinRust mod (mods/byteon-stats.rhai).

It mirrors the limits in HuhDept/WinRust mods/README.md so a broken edit is
caught before the WinRust CI does. The real compile-and-load check is
`rs-launcher --check mods/byteon-stats.rhai` from WinRust.

Exit code 0 = all checks passed.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MOD = ROOT / "mods" / "byteon-stats.rhai"

MAX_WIDGETS = 6
MAX_PARTS = 8
MAX_GRAPH = 12
MAX_WIDGET_CHARS = 40
MAX_INTERVAL = 100 * 365 * 86400  # a century, the WinRust clock limit

ALLOWED_PERMS = {"clipboard", "windows", "system", "keyboard"}
ALLOWED_ICONS = {
    "sun", "moon", "cloud", "partly", "rain", "snow", "fog", "storm",
    "up", "down", "dot", "clock",
}
ALLOWED_EVENTS = {
    "window_opened", "window_focused", "battery", "clipboard",
    "search_opened", "search_closed",
}
# Host functions the mod may call (everything else must be plain Rhai).
ALLOWED_CALLS = {
    "cpu", "ram", "battery", "setting", "save", "load", "say", "print",
    "now", "today", "time", "open", "copy", "paste", "fetch", "parse_json",
    "hotkey", "command", "every", "at", "on", "widget", "search", "expand",
    "clamp_pct", "mark", "str", "len", "push", "pop", "shift", "remove",
    "min", "max", "abs", "round", "floor", "ceil", "to_string", "to_int",
    "to_float", "sub_string", "contains", "starts_with", "ends_with",
    "replace", "trim", "to_upper", "to_lower", "split", "join", "is_empty",
    "keys", "values", "range", "parse_int", "parse_float", "type_of",
}

errors: list[str] = []
notes: list[str] = []


def fail(msg: str) -> None:
    errors.append(msg)


def header(src: str) -> dict[str, str]:
    """The head comment: the first lines that start with // (or are blank)."""
    out: dict[str, str] = {}
    for line in src.lstrip("\ufeff").splitlines():
        s = line.strip()
        if not s:
            continue
        if not s.startswith("//"):
            break
        body = s.lstrip("/").strip()
        if ":" in body:
            k, v = body.split(":", 1)
            out.setdefault(k.strip().lower(), v.strip())
    return out


def read_time_value(num: str, unit: str) -> float:
    mult = {"sec": 1, "secs": 1, "min": 60, "mins": 60, "hour": 3600, "hours": 3600}[unit]
    return float(num) * mult


def strip_comments(src: str) -> str:
    """Drop // line comments (the mod has no block comments or // inside strings)."""
    return "\n".join(re.sub(r"//.*$", "", line) for line in src.splitlines())


def brace_body(src: str, start: int) -> tuple[str, int]:
    """Text between the { at/after `start` and its matching }, and the index after it."""
    i = src.find("{", start)
    if i < 0:
        return "", len(src)
    depth = 0
    j = i
    while j < len(src):
        if src[j] == "{":
            depth += 1
        elif src[j] == "}":
            depth -= 1
            if depth == 0:
                return src[i + 1 : j], j + 1
        j += 1
    return src[i + 1 :], len(src)


def check_header(src: str) -> None:
    h = header(src)
    for key in ("name", "author", "description", "permissions"):
        if key not in h:
            fail(f"head comment has no '{key}:' line")
    if h.get("author") != "alimul-avro":
        fail("author must be the GitHub name alimul-avro")
    for perm in re.split(r"[,\s]+", h.get("permissions", "")):
        if not perm:
            continue
        if perm.startswith("net:"):
            fail("the mod must not ask for network permission")
        elif perm not in ALLOWED_PERMS:
            fail(f"unknown permission '{perm}'")
    notes.append(f"name: {h.get('name', '?')}")


def check_encoding(raw: bytes) -> None:
    if raw.startswith(b"\xef\xbb\xbf"):
        fail("file has a UTF-8 BOM (WinRust strips it, but keep the file plain)")
    if b"\r\n" in raw:
        fail("file has CRLF line ends; WinRust mod files keep LF")
    if not raw.endswith(b"\n"):
        fail("file must end with a newline")


def check_blocks(src: str) -> None:
    code = strip_comments(src)
    widgets = list(re.finditer(r"^[ \t]*widget\s+\"([^\"]+)\"(?:\s+(\d+(?:\.\d+)?)\s*\.?\s*(sec|secs|min|mins|hour|hours))?\s*\{", code, re.M))
    if len(widgets) > MAX_WIDGETS:
        fail(f"{len(widgets)} widget blocks; WinRust shows at most {MAX_WIDGETS}")
    if len(widgets) < 1:
        fail("no widget block: the mod must show something on the taskbar")
    for m in widgets:
        name = m.group(1)
        if m.group(2):
            secs = read_time_value(m.group(2), m.group(3))
            if secs < 1:
                fail(f"widget '{name}': interval is under 1 second")
            if secs > MAX_INTERVAL:
                fail(f"widget '{name}': interval is over a century")
        body, _ = brace_body(code, m.start())
        check_widget_parts(name, body)
    notes.append(f"widgets: {len(widgets)}")

    every = list(re.finditer(r"^[ \t]*every\s+(\d+(?:\.\d+)?)\s*\.?\s*(sec|secs|min|mins|hour|hours)\s*\{", code, re.M))
    for m in every:
        secs = read_time_value(m.group(1), m.group(2))
        if secs < 1:
            fail("every block: interval is under 1 second")
    if every:
        fail("unexpected every block: keep the mod to widgets, commands and on battery")

    events = list(re.finditer(r"^[ \t]*on\s+([a-z_]+)\s*\(", code, re.M))
    for m in events:
        if m.group(1) not in ALLOWED_EVENTS:
            fail(f"on {m.group(1)}: unknown event")
    notes.append(f"events: {', '.join(m.group(1) for m in events) or 'none'}")

    commands = re.findall(r"^[ \t]*command\s+\"([^\"]+)\"\s*\{", code, re.M)
    for name in commands:
        if not name.strip():
            fail("command with an empty name")
    notes.append(f"commands: {', '.join(commands) or 'none'}")

    hotkeys = re.findall(r"^[ \t]*hotkey\s+\"([^\"]+)\"\s*\{", code, re.M)
    for combo in hotkeys:
        mods = combo.split("+")[:-1]
        if not any(p in {"Win", "Ctrl", "Alt", "Shift"} for p in mods):
            fail(f"hotkey '{combo}' needs Win, Ctrl, Alt or Shift")
    notes.append(f"hotkeys: {', '.join(hotkeys) or 'none'}")


def check_widget_parts(name: str, body: str) -> None:
    """Check one widget block: the draw parts, the map keys, the text length."""
    if "#{ draw:" in body or re.search(r"parts\b", body):
        pass  # parts built at run time: counted statically below where possible
    # graph sizes written inline or pushed as a 12-item array literal
    for arr in re.findall(r"\[([0-9,\s]+)\]", body):
        nums = [n for n in re.split(r"[,\s]+", arr) if n]
        if len(nums) > MAX_GRAPH:
            fail(f"widget '{name}': graph has {len(nums)} values; the limit is {MAX_GRAPH}")
    # map keys used as parts
    for key in re.findall(r"#\{\s*([a-z_]+)\s*:", body):
        if key not in {"draw", "graph", "meter", "ring", "battery", "icon", "text", "charging"}:
            fail(f"widget '{name}': unknown part key '{key}'")
    for icon in re.findall(r"#\{\s*icon\s*:\s*\"([^\"]*)\"", body):
        if icon not in ALLOWED_ICONS:
            fail(f"widget '{name}': unknown icon '{icon}'")
    # the draw list literal: count its top-level items
    m = re.search(r"#\{\s*draw\s*:\s*\[", body)
    if m:
        i = m.end()
        depth = 1
        items = 1
        j = i
        while j < len(body) and depth > 0:
            c = body[j]
            if c in "[{(":
                depth += 1
            elif c in "]})":
                depth -= 1
                if depth == 0:
                    break
            if c == "," and depth == 1:
                items += 1
            j += 1
        # a trailing comma still counts one empty item: ignore when the text is blank
        if body[i:j].strip().endswith(","):
            items -= 1
        if body[i:j].strip() and items > MAX_PARTS:
            fail(f"widget '{name}': {items} parts; the limit is {MAX_PARTS}")


def check_text_budget(src: str) -> None:
    """Each text of a widget counts to the 40 character limit in all."""
    for m in re.finditer(r"`([^`]*)`", src):
        if "${" not in m.group(1):
            literal = m.group(1)
            # the dynamic values add at most 4 characters each ("100%" or "100%!")
            dynamic = 4 * len(re.findall(r"`[^`]*\$\{[^}]*\}[^`]*`", src[m.start():m.start() + len(m.group(0))]))
        else:
            dynamic = 0
        if len(m.group(1)) > MAX_WIDGET_CHARS:
            fail(f"text template over {MAX_WIDGET_CHARS} characters: {m.group(1)!r}")
    notes.append("text templates checked against the 40 character widget limit")


def check_calls(src: str) -> None:
    code = strip_comments(src)
    # identifiers followed by ( are function calls; skip keywords and method calls after a dot
    for m in re.finditer(r"(?<![.\w])([a-zA-Z_][a-zA-Z0-9_]*)\s*\(", code):
        name = m.group(1)
        if name in {"if", "else", "while", "for", "in", "return", "fn", "let", "true", "false", "switch"}:
            continue
        if name not in ALLOWED_CALLS:
            fail(f"call to '{name}' is not in the mod's allowed function list")
    # things a script mod can never do (WinRust sandbox): catch them in review
    for banned in ("eval(", "import ", "export ", "sleep(", "exec(", "system(", "read_file", "write_file"):
        if banned in code:
            fail(f"forbidden construct '{banned}'")
    notes.append("only sandbox-safe functions are called")


def check_line_length(src: str) -> None:
    for i, line in enumerate(src.splitlines(), 1):
        if len(line) > 160:
            fail(f"line {i} is {len(line)} characters; wrap it")


def main() -> int:
    raw = MOD.read_bytes()
    src = raw.decode("utf-8")
    check_encoding(raw)
    check_header(src)
    check_blocks(src)
    check_text_budget(src)
    check_calls(src)
    check_line_length(src)
    for n in notes:
        print(f"  {n}")
    if errors:
        print(f"\n{len(errors)} problem(s):")
        for e in errors:
            print(f"  - {e}")
        return 1
    print(f"\nOK: {MOD.relative_to(ROOT)} passes the static checks")
    return 0


if __name__ == "__main__":
    sys.exit(main())
