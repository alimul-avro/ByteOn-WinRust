# Changelog

## v1.0.0 — 2026-12-28

First release of ByteOn-WinRust.

### Added

- WinRust mod `mods/byteon-stats.rhai`:
  - `ByteOn CPU` pill: 12-sample CPU history graph and CPU percent, `!` mark at or above `warning_percent`.
  - `ByteOn RAM` pill: ring gauge and memory percent, `!` mark at or above `warning_percent`.
  - `ByteOn Battery` pill: battery gauge and percent, `LOW` mark at or below `battery_low`; hidden without a battery.
  - Search command `ByteOn: stats` with a CPU / memory / battery summary.
  - `on battery` low battery warning once per drop below the mark.
  - Settings: `warning_percent`, `battery_low`, `cpu_graph`.
- Static check script `scripts/check_mod.py` and GitHub Actions CI.
- WinRust `topbar` patch for showing mod widgets in the open Dynamic Island (separate pull request), with a unit test.
- Docs: goal and status, 100 implementation steps, README, this changelog.
