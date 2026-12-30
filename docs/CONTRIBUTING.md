# Contributing

## Rules
- Keep **LF** line endings (no CRLF, no UTF-8 BOM) across all files. Run `python scripts/check_repo_hygiene.py`.
- Run `python scripts/check_mod.py` and `python -m unittest discover -s scripts -p "test_*.py" -v` before opening a PR.
- Keep `mods/byteon-stats.rhai` strictly scoped to `permissions: system` (no `net:`, no filesystem writes).
- For upstream `HuhDept/WinRust` PRs, do **not** include AI/Claude credits in commits or PR descriptions (`no-claude-credit` CI check).

## Rhai 1.27 quick notes
- `fn` cannot capture top-level `let` variables; pass values as parameters.
- `s.trim()` mutates `s` in place and returns `()`.
- Use `s.sub_string(0, n)` instead of `starts_with`.
