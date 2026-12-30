#!/usr/bin/env python3
"""Unit tests for scripts/check_mod.py."""
from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_mod  # noqa: E402

VALID_HEADER = """// name: Test Mod
// author: alimul-avro
// description: test mod
// permissions: system
"""


def write_temp_mod(content: bytes) -> Path:
    tmp = tempfile.NamedTemporaryFile(suffix=".rhai", delete=False)
    tmp.write(content)
    tmp.close()
    return Path(tmp.name)


class CheckModTests(unittest.TestCase):
    def _check_text(self, text: str, **kwargs) -> check_mod.Checker:
        p = write_temp_mod(text.encode("utf-8"))
        try:
            return check_mod.check_file(p, **kwargs)
        finally:
            p.unlink(missing_ok=True)

    def test_repo_mod_passes(self) -> None:
        chk = check_mod.check_file(check_mod.DEFAULT_MOD)
        self.assertEqual(chk.errors, [], f"unexpected errors: {chk.errors}")

    def test_rejects_crlf_and_missing_newline(self) -> None:
        src = (VALID_HEADER + 'widget "W" 5.sec { "ok" }').replace("\n", "\r\n")
        chk = self._check_text(src)
        self.assertTrue(any("CRLF" in e for e in chk.errors))
        self.assertTrue(any("newline" in e for e in chk.errors))

    def test_rejects_bom(self) -> None:
        raw = b"\xef\xbb\xbf" + (VALID_HEADER + 'widget "W" 5.sec { "ok" }\n').encode("utf-8")
        p = write_temp_mod(raw)
        try:
            chk = check_mod.check_file(p)
        finally:
            p.unlink(missing_ok=True)
        self.assertTrue(any("BOM" in e for e in chk.errors))

    def test_rejects_net_permission(self) -> None:
        src = """// name: Net
// author: alimul-avro
// description: test
// permissions: net:example.com
widget "W" 5.sec { "ok" }
"""
        chk = self._check_text(src)
        self.assertTrue(any("network permission" in e for e in chk.errors))

    def test_enforces_permission_for_calls_and_events(self) -> None:
        src = VALID_HEADER + """
widget "W" 5.sec {
    let x = paste();
    x
}
on clipboard(t) {
    print(t);
}
"""
        chk = self._check_text(src)
        self.assertTrue(any("paste()" in e and "clipboard" in e for e in chk.errors))
        self.assertTrue(any("on clipboard" in e and "clipboard" in e for e in chk.errors))

    def test_allows_user_defined_functions_automatically(self) -> None:
        src = VALID_HEADER + """
fn custom_fmt(v) { `${v}%` }
widget "W" 5.sec { custom_fmt(cpu()) }
"""
        chk = self._check_text(src)
        self.assertEqual(chk.errors, [], f"unexpected errors: {chk.errors}")

    def test_comment_masking_preserves_urls_and_ignores_braces_in_strings(self) -> None:
        src = VALID_HEADER + """
widget "W" 5.sec {
    let s = "http://example.com {not a brace}";
    if s.contains("http") { "ok" } else { "no" }
}
"""
        chk = self._check_text(src)
        self.assertEqual(chk.errors, [], f"unexpected errors: {chk.errors}")

    def test_catches_graph_variable_over_limit(self) -> None:
        src = VALID_HEADER + """
let hist = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13];
widget "W" 5.sec { #{ draw: [ #{ graph: hist }, "ok" ] } }
"""
        chk = self._check_text(src)
        self.assertTrue(any("13 values" in e for e in chk.errors))

    def test_catches_widget_text_budget_overflow(self) -> None:
        src = VALID_HEADER + """
widget "Long" 5.sec {
    #{ draw: [ "1234567890123456789012345", "12345678901234567890" ] }
}
"""
        chk = self._check_text(src)
        self.assertTrue(any("combined text" in e for e in chk.errors))

    def test_catches_too_many_draw_parts_and_bad_icon(self) -> None:
        src = VALID_HEADER + """
widget "Many" 5.sec {
    #{ draw: [ #{ icon: "bogus" }, "1", "2", "3", "4", "5", "6", "7", "8" ] }
}
"""
        chk = self._check_text(src)
        self.assertTrue(any("unknown icon" in e for e in chk.errors))
        self.assertTrue(any("9 parts" in e for e in chk.errors))

    def test_catches_duplicate_widget_and_command_names(self) -> None:
        src = VALID_HEADER + """
widget "Dup" 5.sec { "a" }
widget "Dup" 5.sec { "b" }
command "Run" { say("1"); }
command "Run" { say("2"); }
"""
        chk = self._check_text(src)
        self.assertTrue(any("duplicate widget" in e for e in chk.errors))
        self.assertTrue(any("duplicate command" in e for e in chk.errors))

    def test_allows_v2_system_metrics_and_colored_draw_parts(self) -> None:
        src = VALID_HEADER + """
widget "Full" 2.sec {
    let g = gpu();
    let v = vram();
    let d = net_down();
    let u = net_up();
    let chg = charging();
    #{ draw: [ #{ ring: g, color: "#30D158" }, #{ battery: v, charging: chg }, `${d}/${u}` ], color: "#FFD60A" }
}
"""
        chk = self._check_text(src)
        self.assertEqual(chk.errors, [], f"unexpected errors: {chk.errors}")

    def test_enforces_system_permission_for_gpu_vram_net_charging(self) -> None:
        src = """// name: NoSys
// author: alimul-avro
// description: missing system perm
// permissions: clipboard
widget "Bad" 2.sec { `${gpu()} ${vram()} ${net_down()} ${net_up()} ${charging()}` }
"""
        chk = self._check_text(src)
        for fn in ("gpu()", "vram()", "net_down()", "net_up()", "charging()"):
            self.assertTrue(any(fn in e and "system" in e for e in chk.errors), f"missing error for {fn}: {chk.errors}")

    def test_validates_setting_schema_comments(self) -> None:
        src = VALID_HEADER + """
// @setting palette | Palette | enum |
// @setting orphan  | Orphan  | bool |
let p = setting("palette", "traffic");
widget "W" 5.sec { p }
"""
        chk = self._check_text(src)
        self.assertTrue(any("enum needs comma-separated" in e for e in chk.errors))
        self.assertTrue(any("orphan" in e for e in chk.errors))


    def test_json_output_mode(self) -> None:
        import io, json
        from contextlib import redirect_stdout
        buf = io.StringIO()
        with redirect_stdout(buf):
            rc = check_mod.main(["--json"])
        self.assertEqual(rc, 0)
        payload = json.loads(buf.getvalue())
        self.assertTrue(payload["ok"])
        self.assertEqual(len(payload["sha256"]), 64)
        self.assertEqual(payload["errors"], [])

    def test_rejects_invalid_hex_color_default_and_duplicate_setting(self) -> None:
        bad = (
            "// name: Hex Bad\n"
            "// author: alimul-avro\n"
            "// description: test\n"
            "// permissions: system\n"
            "// @setting color_low | Low | color |\n"
            "// @setting color_low | Dup | color |\n"
            'let c = setting("color_low", "#12345");\n'
            'widget "W" 5.sec { `CPU ${cpu()}%` }\n'
        )
        chk = self._check_text(bad)
        self.assertTrue(any("duplicate @setting" in e for e in chk.errors), chk.errors)
        self.assertTrue(any("invalid hex color" in e for e in chk.errors), chk.errors)


if __name__ == "__main__":
    unittest.main()
