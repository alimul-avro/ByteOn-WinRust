#!/usr/bin/env python3
"""Static checks for the ByteOn Stats WinRust mod (mods/byteon-stats.rhai).

It mirrors the limits in HuhDept/WinRust mods/README.md so a broken edit is
caught before WinRust CI does. The real compile-and-load check is:
    rs-launcher --check mods/byteon-stats.rhai

Exit code 0 = all checks passed.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_MOD = ROOT / "mods" / "byteon-stats.rhai"

MAX_WIDGETS = 10
MAX_PARTS = 8
MAX_GRAPH = 12
MAX_WIDGET_CHARS = 40
MAX_INTERVAL = 100 * 365 * 86400  # a century, the WinRust clock limit
MAX_LINE_LEN = 160

ALLOWED_PERMS = {"clipboard", "windows", "system", "keyboard"}
ALLOWED_ICONS = {
    "sun", "moon", "cloud", "partly", "rain", "snow", "fog", "storm",
    "up", "down", "dot", "clock",
}
ALLOWED_EVENTS = {
    "window_opened", "window_focused", "battery", "clipboard",
    "search_opened", "search_closed",
}
ALLOWED_PART_KEYS = {"draw", "graph", "meter", "ring", "battery", "icon", "text", "charging", "color", "show"}

# Host functions gated by each permission (from HuhDept/WinRust mods/README.md + v2.0/v3.0 system metrics).
PERM_CALLS: dict[str, set[str]] = {
    "system": {
        "cpu", "ram", "battery", "gpu", "vram", "net_down", "net_up", "charging",
        "ram_used_mb", "ram_total_mb", "vram_used_mb", "vram_total_mb",
        "gpu_name", "net_total_rx", "net_total_tx", "uptime_secs",
        "disk_busy", "gpu_temp", "cpu_temp", "cpu_power_mw", "gpu_power_mw",
        "mobo_temp", "mobo_power_mw", "sys_temp", "sys_power_mw",
        "battery_eta_mins", "net_adapter", "net_link_speed_mbps",
        "play_pause", "next_track", "previous_track",
        "volume_up", "volume_down", "mute",
    },
    "clipboard": {"copy", "paste"},
    "windows": {"windows", "active"},
    "keyboard": {"keys", "type"},
    "net": {"fetch", "parse_json"},
}

# Core host functions, block keywords, and safe Rhai built-ins (no permission needed).
CORE_CALLS = {
    "setting", "save", "load", "say", "print",
    "now", "today", "time", "open", "theme_dark",
    "hotkey", "command", "every", "at", "on", "widget", "search", "expand",
    "str", "len", "push", "pop", "shift", "remove",
    "min", "max", "abs", "round", "floor", "ceil", "to_string", "to_int",
    "to_float", "sub_string", "contains", "starts_with", "ends_with",
    "replace", "trim", "to_upper", "to_lower", "split", "join", "is_empty",
    "keys", "values", "range", "parse_int", "parse_float", "type_of",
}

EVENT_PERMS: dict[str, str] = {
    "window_opened": "windows",
    "window_focused": "windows",
    "battery": "system",
    "clipboard": "clipboard",
}


class Checker:
    def __init__(self, expected_author: str | None = "alimul-avro", allow_net: bool = False) -> None:
        self.expected_author = expected_author
        self.allow_net = allow_net
        self.errors: list[str] = []
        self.notes: list[str] = []
        self.perms: set[str] = set()
        self.has_net = False

    def fail(self, msg: str) -> None:
        self.errors.append(msg)


def mask_comments_and_strings(src: str, mask_strings: bool = False) -> str:
    """Replace // comments (and optionally string interiors) with spaces, keeping line layout."""
    out = list(src)
    i = 0
    n = len(src)
    while i < n:
        c = src[i]
        # Line comment
        if c == "/" and i + 1 < n and src[i + 1] == "/":
            while i < n and src[i] != "\n":
                out[i] = " "
                i += 1
            continue
        # Double-quoted or backtick string
        if c in ('"', "`"):
            quote = c
            i += 1
            while i < n:
                ch = src[i]
                if ch == "\\" and i + 1 < n:
                    if mask_strings:
                        out[i] = " "
                        if src[i + 1] != "\n":
                            out[i + 1] = " "
                    i += 2
                    continue
                if quote == "`" and ch == "$" and i + 1 < n and src[i + 1] == "{":
                    # Inside template interpolation, keep code unmasked until matching }
                    i += 2
                    depth = 1
                    while i < n and depth > 0:
                        if src[i] == "{":
                            depth += 1
                        elif src[i] == "}":
                            depth -= 1
                            if depth == 0:
                                i += 1
                                break
                        elif src[i] == "/" and i + 1 < n and src[i + 1] == "/":
                            while i < n and src[i] != "\n":
                                out[i] = " "
                                i += 1
                            continue
                        i += 1
                    continue
                if ch == quote:
                    i += 1
                    break
                if mask_strings and ch != "\n":
                    out[i] = " "
                i += 1
            continue
        i += 1
    return "".join(out)


def strip_comments(src: str) -> str:
    """Drop // line comments without corrupting // inside string literals."""
    return mask_comments_and_strings(src, mask_strings=False)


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


def brace_body(src: str, start: int) -> tuple[str, int]:
    """Text between the { at/after `start` and its matching }, ignoring strings/comments."""
    masked = mask_comments_and_strings(src, mask_strings=True)
    i = masked.find("{", start)
    if i < 0:
        return "", len(src)
    depth = 0
    j = i
    while j < len(masked):
        if masked[j] == "{":
            depth += 1
        elif masked[j] == "}":
            depth -= 1
            if depth == 0:
                return src[i + 1 : j], j + 1
        j += 1
    return src[i + 1 :], len(src)


def check_encoding(raw: bytes, chk: Checker) -> None:
    if raw.startswith(b"\xef\xbb\xbf"):
        chk.fail("file has a UTF-8 BOM (WinRust strips it, but keep the file plain)")
    if b"\r\n" in raw:
        chk.fail("file has CRLF line ends; WinRust mod files keep LF")
    if b"\r" in raw:
        chk.fail("file has bare CR line ends; WinRust mod files keep LF")
    if not raw.endswith(b"\n"):
        chk.fail("file must end with a newline")


def check_header(src: str, chk: Checker) -> None:
    h = header(src)
    for key in ("name", "author", "description", "permissions"):
        if key not in h or not h[key]:
            chk.fail(f"head comment has no '{key}:' line")
    if chk.expected_author is not None and h.get("author") != chk.expected_author:
        chk.fail(f"author must be the GitHub name {chk.expected_author}")
    for perm in re.split(r"[,\s]+", h.get("permissions", "")):
        if not perm:
            continue
        if perm.startswith("net:"):
            if not chk.allow_net:
                chk.fail("the mod must not ask for network permission")
            else:
                chk.has_net = True
        elif perm in ALLOWED_PERMS:
            chk.perms.add(perm)
        else:
            chk.fail(f"unknown permission '{perm}'")
    chk.notes.append(f"name: {h.get('name', '?')}")
    chk.notes.append(f"permissions: {', '.join(sorted(chk.perms)) or 'none'}")


def collect_array_lengths(code: str) -> dict[str, int]:
    """Find top-level `let name = [..];` numeric array literal lengths."""
    lengths: dict[str, int] = {}
    for m in re.finditer(r"^[ \t]*let\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*=\s*\[([^\]]*)\]\s*;", code, re.M):
        items = [x.strip() for x in m.group(2).split(",") if x.strip()]
        lengths[m.group(1)] = len(items)
    return lengths


def collect_user_fns(code: str) -> set[str]:
    return set(re.findall(r"^[ \t]*fn\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\(", code, re.M))


def estimate_template_len(tmpl: str) -> int:
    """Upper-bound character length of a backtick template string inside a widget.

    Each ${...} interpolation is budgeted at 4 chars (e.g. '100', '100%', 'LOW')
    unless it's a known helper line, so budget overflows are caught statically.
    """
    parts = re.split(r"\$\{[^}]*\}", tmpl)
    num_exprs = len(parts) - 1
    return sum(len(p) for p in parts) + num_exprs * 4


def check_widget_parts(name: str, body: str, array_lengths: dict[str, int], chk: Checker) -> None:
    """Check one widget block: draw parts, map keys, graph size, icons, and text budget."""
    code = strip_comments(body)

    # Inline numeric array literals inside graph parts
    for arr in re.findall(r"#\{\s*graph\s*:\s*\[([^\]]*)\]", code):
        nums = [n.strip() for n in arr.split(",") if n.strip()]
        if len(nums) > MAX_GRAPH:
            chk.fail(f"widget '{name}': graph has {len(nums)} values; the limit is {MAX_GRAPH}")

    # Variable-referenced graph arrays
    for var in re.findall(r"#\{\s*graph\s*:\s*([a-zA-Z_][a-zA-Z0-9_]*)\s*[,}]", code):
        if var in array_lengths and array_lengths[var] > MAX_GRAPH:
            chk.fail(
                f"widget '{name}': graph variable '{var}' has {array_lengths[var]} values; "
                f"the limit is {MAX_GRAPH}"
            )

    # Map keys used as parts
    for key in re.findall(r"#\{\s*([a-z_]+)\s*:", code):
        if key not in ALLOWED_PART_KEYS:
            chk.fail(f"widget '{name}': unknown part key '{key}'")

    # Icon validation
    for icon in re.findall(r"#\{\s*icon\s*:\s*\"([^\"]*)\"", code):
        if icon not in ALLOWED_ICONS:
            chk.fail(f"widget '{name}': unknown icon '{icon}'")

    # Inline draw list literal count
    m = re.search(r"#\{\s*draw\s*:\s*\[", code)
    if m:
        i = m.end()
        depth = 1
        items = 1
        j = i
        while j < len(code) and depth > 0:
            c = code[j]
            if c in "[{(":
                depth += 1
            elif c in "]})":
                depth -= 1
                if depth == 0:
                    break
            if c == "," and depth == 1:
                items += 1
            j += 1
        if code[i:j].strip().endswith(","):
            items -= 1
        if code[i:j].strip() and items > MAX_PARTS:
            chk.fail(f"widget '{name}': {items} parts; the limit is {MAX_PARTS}")

    # Dynamic parts.push(...) upper bound
    push_count = len(re.findall(r"\bparts\.push\s*\(", code))
    if push_count > MAX_PARTS:
        chk.fail(f"widget '{name}': {push_count} parts.push() calls; the limit is {MAX_PARTS}")

    # Text budget inside this widget (backtick templates + quoted strings assigned to draw/text)
    max_single_tmpl = 0
    for tm in re.finditer(r"`([^`]*)`", code):
        est = estimate_template_len(tm.group(1))
        if est > max_single_tmpl:
            max_single_tmpl = est
        if est > MAX_WIDGET_CHARS:
            chk.fail(
                f"widget '{name}': text template {tm.group(1)!r} may exceed "
                f"{MAX_WIDGET_CHARS} chars (estimated {est})"
            )

    # Check draw list literal text items combined length
    if m:
        draw_slice = code[m.end() : j]
        combined = 0
        for sm in re.finditer(r"`([^`]*)`|\"([^\"]*)\"", draw_slice):
            if sm.group(1) is not None:
                combined += estimate_template_len(sm.group(1))
            elif sm.group(2) is not None:
                # Ignore icon names inside #{ icon: "..." }
                prefix = draw_slice[: sm.start()].rstrip()
                if not re.search(r"icon\s*:\s*$", prefix):
                    combined += len(sm.group(2))
        if combined > MAX_WIDGET_CHARS:
            chk.fail(
                f"widget '{name}': combined text in draw list may exceed "
                f"{MAX_WIDGET_CHARS} chars (estimated {combined})"
            )


def check_blocks(src: str, chk: Checker) -> None:
    code = strip_comments(src)
    array_lengths = collect_array_lengths(code)

    widget_re = re.compile(
        r"^[ \t]*widget\s+\"([^\"]+)\"(?:\s+(\d+(?:\.\d+)?)\s*\.?\s*(sec|secs|min|mins|hour|hours))?\s*\{",
        re.M,
    )
    widgets = list(widget_re.finditer(code))
    if len(widgets) > MAX_WIDGETS:
        chk.fail(f"{len(widgets)} widget blocks; WinRust shows at most {MAX_WIDGETS}")
    if len(widgets) < 1:
        chk.fail("no widget block: the mod must show something on the taskbar")

    seen_widgets: set[str] = set()
    for m in widgets:
        name = m.group(1)
        if name in seen_widgets:
            chk.fail(f"duplicate widget name '{name}'")
        seen_widgets.add(name)
        if not name.strip():
            chk.fail("widget with an empty name")
        if m.group(2):
            secs = read_time_value(m.group(2), m.group(3))
            if secs < 1:
                chk.fail(f"widget '{name}': interval is under 1 second")
            if secs > MAX_INTERVAL:
                chk.fail(f"widget '{name}': interval is over a century")
        body, _ = brace_body(src, m.start())
        check_widget_parts(name, body, array_lengths, chk)
    chk.notes.append(f"widgets: {len(widgets)}")

    every = list(
        re.finditer(
            r"^[ \t]*every\s+(\d+(?:\.\d+)?)\s*\.?\s*(sec|secs|min|mins|hour|hours)\s*\{",
            code,
            re.M,
        )
    )
    for m in every:
        secs = read_time_value(m.group(1), m.group(2))
        if secs < 1:
            chk.fail("every block: interval is under 1 second")
        if secs > MAX_INTERVAL:
            chk.fail("every block: interval is over a century")
    if every:
        chk.fail("unexpected every block: keep the mod to widgets, commands and on battery")

    for m in re.finditer(r"^[ \t]*at\s+\"([^\"]*)\"\s*\{", code, re.M):
        if not re.fullmatch(r"(?:[01]\d|2[0-3]):[0-5]\d", m.group(1)):
            chk.fail(f"at '{m.group(1)}': expected 24-hour HH:MM")

    events = list(re.finditer(r"^[ \t]*on\s+([a-z_]+)\s*(?:\([^)]*\))?\s*\{", code, re.M))
    for m in events:
        ev = m.group(1)
        if ev not in ALLOWED_EVENTS:
            chk.fail(f"on {ev}: unknown event")
        elif ev in EVENT_PERMS and EVENT_PERMS[ev] not in chk.perms:
            chk.fail(f"on {ev}: requires '{EVENT_PERMS[ev]}' permission")
    chk.notes.append(f"events: {', '.join(m.group(1) for m in events) or 'none'}")

    commands = re.findall(r"^[ \t]*command\s+\"([^\"]*)\"\s*\{", code, re.M)
    seen_cmds: set[str] = set()
    for name in commands:
        if not name.strip():
            chk.fail("command with an empty name")
        if name in seen_cmds:
            chk.fail(f"duplicate command name '{name}'")
        seen_cmds.add(name)
    chk.notes.append(f"commands: {', '.join(commands) or 'none'}")

    hotkeys = re.findall(r"^[ \t]*hotkey\s+\"([^\"]+)\"\s*\{", code, re.M)
    for combo in hotkeys:
        mods = combo.split("+")[:-1]
        if not any(p in {"Win", "Ctrl", "Alt", "Shift"} for p in mods):
            chk.fail(f"hotkey '{combo}' needs Win, Ctrl, Alt or Shift")
    chk.notes.append(f"hotkeys: {', '.join(hotkeys) or 'none'}")

    expands = re.findall(r"^[ \t]*expand\s+\"([^\"]*)\"\s*\{", code, re.M)
    for trigger in expands:
        if not trigger:
            chk.fail("expand with an empty trigger")
        if "keyboard" not in chk.perms:
            chk.fail(f"expand '{trigger}': requires 'keyboard' permission")
    if expands:
        chk.notes.append(f"expands: {', '.join(expands)}")

    searches = re.findall(r"^[ \t]*search\s+[a-zA-Z_][a-zA-Z0-9_]*\s*\{", code, re.M)
    if searches:
        chk.notes.append(f"search blocks: {len(searches)}")


def check_calls(src: str, chk: Checker) -> None:
    code = mask_comments_and_strings(src, mask_strings=True)
    user_fns = collect_user_fns(code)
    keywords = {"if", "else", "while", "for", "in", "return", "fn", "let", "true", "false", "switch"}

    # Build permission-aware allowlist
    permitted = set(CORE_CALLS) | user_fns
    for perm in chk.perms:
        permitted |= PERM_CALLS.get(perm, set())
    if chk.has_net:
        permitted |= PERM_CALLS["net"]

    call_to_perm: dict[str, str] = {}
    for perm, fns in PERM_CALLS.items():
        for fn in fns:
            call_to_perm[fn] = perm

    for m in re.finditer(r"(?<![.\w])([a-zA-Z_][a-zA-Z0-9_]*)\s*\(", code):
        name = m.group(1)
        if name in keywords:
            continue
        if name in permitted:
            continue
        if name in call_to_perm:
            chk.fail(f"call to '{name}()' requires permission '{call_to_perm[name]}'")
        else:
            chk.fail(f"call to '{name}' is not in the mod's allowed function list")

    # Things a script mod can never do (WinRust sandbox)
    for banned in ("eval(", "import ", "export ", "sleep(", "exec(", "system(", "read_file", "write_file"):
        if banned in code:
            chk.fail(f"forbidden construct '{banned}'")
    chk.notes.append(
        f"only sandbox-safe functions are called (user fns: {', '.join(sorted(user_fns)) or 'none'})"
    )


def check_settings_schema(src: str, chk: Checker) -> None:
    """Validate optional `// @setting key | label | kind | options` metadata lines."""
    seen: set[str] = set()
    used_keys = set(re.findall(r'\bsetting\s*\(\s*"([^"]+)"', strip_comments(src)))
    for i, line in enumerate(src.splitlines(), 1):
        s = line.strip()
        if not s.startswith("//"):
            continue
        body = s.lstrip("/").strip()
        if not body.startswith("@setting "):
            continue
        parts = [p.strip() for p in body[len("@setting ") :].split("|")]
        if len(parts) < 3 or not parts[0]:
            chk.fail(f"line {i}: @setting requires 'key | label | kind | [options]'")
            continue
        key, _label, kind = parts[0], parts[1], parts[2].lower()
        opts = parts[3] if len(parts) > 3 else ""
        if key in seen:
            chk.fail(f"line {i}: duplicate @setting '{key}'")
        seen.add(key)
        if kind not in {"bool", "enum", "int", "color", "text"}:
            chk.fail(f"line {i}: @setting '{key}' has unknown kind '{kind}'")
        elif kind == "enum" and not [o.strip() for o in opts.split(",") if o.strip()]:
            chk.fail(f"line {i}: @setting '{key}' enum needs comma-separated options")
        elif kind == "int" and opts and not re.fullmatch(r"-?\d+\.\.-?\d+", opts):
            chk.fail(f"line {i}: @setting '{key}' int range '{opts}' must be 'lo..hi'")
        if used_keys and key not in used_keys:
            chk.fail(f"line {i}: @setting '{key}' is not read by any setting(\"{key}\", ...) call")

    # Validate default hex color literals inside setting("color_...", "#...")
    for m in re.finditer(r'\bsetting\s*\(\s*"((?:color_|[a-z]+_tint)[^"]*)"\s*,\s*"([^"]*)"', strip_comments(src)):
        key, val = m.group(1), m.group(2).strip()
        if val and not re.fullmatch(r"#[0-9A-Fa-f]{6}", val):
            chk.fail(f"setting '{key}': invalid hex color default '{val}' (expected #RRGGBB)")


def check_line_length(src: str, chk: Checker) -> None:
    for i, line in enumerate(src.splitlines(), 1):
        limit = 400 if line.lstrip().startswith("// @setting ") else MAX_LINE_LEN
        if len(line) > limit:
            chk.fail(f"line {i} is {len(line)} characters; wrap it (max {limit})")


def check_file(
    path: Path,
    expected_author: str | None = "alimul-avro",
    allow_net: bool = False,
) -> Checker:
    raw = path.read_bytes()
    chk = Checker(expected_author=expected_author, allow_net=allow_net)
    try:
        src = raw.decode("utf-8")
    except UnicodeDecodeError as exc:
        chk.fail(f"file is not valid UTF-8: {exc}")
        return chk

    check_encoding(raw, chk)
    check_header(src, chk)
    check_blocks(src, chk)
    check_calls(src, chk)
    check_settings_schema(src, chk)
    check_line_length(src, chk)

    sha = hashlib.sha256(raw).hexdigest()
    chk.notes.append(f"size: {len(raw)} bytes, {len(src.splitlines())} lines, sha256: {sha[:16]}...")
    return chk


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Static checker for ByteOn Stats WinRust mod.")
    parser.add_argument("path", nargs="?", type=Path, default=DEFAULT_MOD, help="Path to .rhai mod file")
    parser.add_argument("--any-author", action="store_true", help="Do not enforce author == alimul-avro")
    parser.add_argument("--allow-net", action="store_true", help="Allow net: permissions")
    parser.add_argument("--json", action="store_true", help="Emit JSON report for CI")
    args = parser.parse_args(argv)

    target: Path = args.path
    if not target.is_file():
        if args.json:
            print(json.dumps({"ok": False, "path": str(target), "errors": ["file not found"], "notes": []}))
        else:
            print(f"ERROR: file not found: {target}")
        return 2

    chk = check_file(
        target,
        expected_author=None if args.any_author else "alimul-avro",
        allow_net=args.allow_net,
    )
    if args.json:
        sha = hashlib.sha256(target.read_bytes()).hexdigest()
        print(json.dumps({
            "ok": not chk.errors,
            "path": str(target),
            "sha256": sha,
            "notes": chk.notes,
            "errors": chk.errors,
        }, indent=2))
        return 1 if chk.errors else 0
    for n in chk.notes:
        print(f"  {n}")
    if chk.errors:
        print(f"\n{len(chk.errors)} problem(s):")
        for e in chk.errors:
            print(f"  - {e}")
        return 1
    try:
        display = target.resolve().relative_to(ROOT)
    except ValueError:
        display = target
    print(f"\nOK: {display} passes the static checks")
    return 0


if __name__ == "__main__":
    sys.exit(main())
