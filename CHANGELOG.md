# Changelog

## v2.4.2 — 2026-12-31

### Fixed

- **Fixed unclickable Update badge in ByteOnStats Settings (`WM_NCHITTEST`)**: `UPDATE_BADGE_R` sits inside the title bar (`y < TITLE_H`), so Windows was treating clicks on `vX.Y.Z → vA.B.C Update ↗` as title-bar drags (`HTCAPTION`) instead of button clicks (`HTCLIENT`). Clicking the Update badge now immediately triggers the updater.

## v2.4.1 — 2026-12-31

### Fixed & Added

- **One-click Update button fixed** in **ByteOnStats Settings**: clicking `vX.Y.Z → vA.B.C Update ↗` now refreshes `Update.ps1` directly from `alimul-avro/ByteOn-WinRust`, shows `Updating…` immediately, and runs cleanly on every PC (even without a local repo checkout).
- **Fixed UAC restart hang** in `scripts/install_standalone.ps1`: restarts `topbar` via Task Scheduler / detached launch so `rs-launcher.exe` always restarts immediately after an in-place `C:\Program Files\` upgrade.
- **Standalone Mod Store integration**: installing or updating **ByteOn Stats** from the WinRust Mod Store now pulls directly from `alimul-avro/ByteOn-WinRust` and displays a live blue Update button (`↻`) on the ByteOn Stats card whenever a newer release is available.
- **Manual release publisher** (`scripts/push_release.ps1`): push a new release (`.\scripts\push_release.ps1 -Version X.Y.Z -Message "..."`) so every PC receives the update in both the Mod Store and ByteOnStats Settings.
- **Updater diagnostics**: `scripts/update.ps1` logs every step to `%LOCALAPPDATA%\ByteOn-WinRust\update.log` and keeps the window open on interactive errors instead of closing silently.

## v2.4.0 — 2026-12-31

### Added

- **Automatic background updater** (`auto_update`, enabled by default in **ByteOnStats Settings**): `rs-launcher` checks GitHub on startup (15s after launch) and every 4 hours with zero API rate limits.
  - On per-user standalone installs (`%LOCALAPPDATA%\ByteOn-WinRust`), automatically downloads the verified latest release ZIP, checks SHA-256, updates `topbar.exe`, `rs-launcher.exe`, and `byteon-stats.rhai` with zero UAC prompts, and animates `"Updated ByteOn to vX.Y.Z"` in the Dynamic Island.
  - On system-wide `C:\Program Files\` installs, automatically updates `byteon-stats.rhai` silently without interrupting you with UAC popups and shows the update badge in **ByteOnStats Settings**.
- `scripts/install_standalone.ps1` now installs `Update.ps1` and `Update.bat` directly into `%LOCALAPPDATA%\ByteOn-WinRust\` so automatic updates work out of the box on every PC.

## v2.3.1 — 2026-12-31

### Added

- **Version & Live Update Status in ByteOnStats Settings**: shows the current installed version (`v2.3.1`) right in the Settings header bar, checks GitHub in the background for newer releases (`Up to date` or `v2.3.1 → vX.Y.Z Update ↗`), and lets you click the badge to re-check or launch the verified updater.

## v2.3.0 — 2026-12-31

### Added

- **MacBook-style animated Dynamic Island alerts** (no popup windows): all ByteOn battery, charger plug/unplug, low/critical battery, charge-limit, sustained high CPU/GPU, and fast-download notifications now animate smoothly inside WinRust's Dynamic Island pill with spring physics, semantic Apple-style colors, and a live capsule progress bar (`%LOCALAPPDATA%\WinRust\island-alert.txt` bridge between `rs-launcher` and `topbar`).
- **Automated Windows x64 release bundles** (`.github/workflows/release.yml`): every `v*` release now automatically builds and attaches `ByteOn-WinRust-vX.Y.Z-win-x64.zip` with `SHA256SUMS.txt` so users running `Update.bat` / `scripts/update.ps1` automatically receive both updated binaries and mod scripts.

### Improved

- **Rate-limit-proof auto-updater** (`scripts/update.ps1`): falls back to direct GitHub release redirect resolution when the unauthenticated GitHub API rate-limits shared IPs, and verifies ZIP SHA-256 checksums before installing.
- **Crisper Dynamic Island alert text** (`mods/byteon-stats.rhai`): shortened charger, battery, CPU, and GPU alert copy to fit cleanly inside the animated Dynamic Island pill.

## v2.2.0 — 2026-12-31

### Added

- **Charging connected & disconnected notifications** (`charge_notify`, enabled by default): instant toast notification whenever AC power is plugged in (`Charger connected — XX% (charging)`) or unplugged (`Charger disconnected — XX% (ETA ...)`), with zero false alerts on startup and zero overhead on desktops without a battery.
- **One-click verified updater** (`scripts/update.ps1`, bundled as `Update.ps1` / `Update.bat` in release ZIPs): downloads the latest GitHub Release, verifies SHA-256 checksums against `SHA256SUMS.txt`, validates with `rs-launcher --check`, and updates cleanly while preserving `byteon-stats.ini`.

### Improved

- **AV-friendly standalone installer** (`scripts/install_standalone.ps1`): removed hidden PowerShell (`-WindowStyle Hidden -ExecutionPolicy Bypass`) persistence and `explorer.exe` proxy launch in favor of direct shortcuts and a transparent `Start-ByteOn.cmd`.
- **In-place upgrade detection**: automatically detects existing system-wide WinRust installs in `C:\Program Files\` and upgrades them cleanly with `.v091.bak` backups + SHA-256 verification + live post-install health check.

## Unreleased (v2.0.0) — 2026-12-30

### Added

- **GPU, VRAM, Internet Speed & Charging** in `mods/byteon-stats.rhai` (powered by new cached off-thread `gpu()`, `vram()`, `net_down()`, `net_up()`, `charging()` APIs under `permissions: system`).
- **Dynamic usage-based colours & 7 palettes** (`traffic`, `cyber`, `ocean`, `pastel`, `sunset`, `mono`, `custom`) plus 6 custom `#RRGGBB` hex slots and configurable `low_threshold` / `mid_threshold` / `warning_percent` / `net_high_mbps`.
- **Full per-stat customization**: `show_cpu`, `show_ram`, `show_gpu`, `show_vram`, `show_net`, `show_battery`, `view_mode` (`compact`, `icons`, `full`), `compact_labels`, per-stat visual styles (`graph`, `meter`, `ring`, `battery`, `text`), `net_unit` (`auto`, `MB/s`, `Mb/s`, `KB/s`), and `// @setting` metadata for WinRust's native Mod Settings GUI.
- **Scoped `search q` block** (`byteon` / `stats`) with copyable live stat summary and `ms-settings:powersleep` shortcut.
- **Companion WinRust enhancements**: backward-compatible standalone `cRRGGBB` / `c-` colour tokens in `winrust-common::mods::parts` & `topbar/widgets/draw.rs`, minimized & expanded Dynamic Island + taskbar visibility controls (`Opt::NoBarModWidgets`, `Opt::NoIslandModCompact`, `Opt::NoIslandModExpanded`), **Global UI font** picker (`ui-font.txt`) + separate **Taskbar font size** (`Opt::FontPct`) and **Dynamic Island font size** (`Opt::IslandFontPct`) controls, taskbar right-click **Mod settings** menu entry, instant live `Save & Apply` reload on `.ini` changes, and lightweight native Win32 Mod Settings dialog (`mod_settings_win.rs`).
- Added `scripts/check_live.ps1`, `scripts/install_winrust_dev.ps1`, and expanded `scripts/test_check_mod.py` to 14 unit tests.

## v1.1.0 (local hardening) — 2026-12-30

### Changed

- `mods/byteon-stats.rhai`:
  - Added `safe_pct` and `safe_bool` helpers so malformed `byteon-stats.ini` values fall back to defaults cleanly and percentages are clamped to `0–100`.
  - Added 2% hysteresis (`low_reset`) and negative-level guard to `on battery(level)` to avoid jitter spam around `battery_low`.
  - Tracked in-memory `peak_cpu` and `peak_ram` session highs and included active thresholds in `ByteOn: stats`.
- `scripts/check_mod.py`:
  - Fixed inverted `check_text_budget` logic and added combined draw-list text budget checks.
  - Added string- and interpolation-aware comment/brace masking, permission-to-call/event enforcement, automatic user `fn` discovery, duplicate name detection, graph variable length checks, `at`/`expand`/`search` checks, and SHA-256 summary output.
  - Added CLI arguments (`[path]`, `--any-author`, `--allow-net`).
- Added `scripts/test_check_mod.py` (11 unit tests) and wired it into `.github/workflows/ci.yml`.
- Added [`docs/IMPROVEMENT_PLAN_100.md`](docs/IMPROVEMENT_PLAN_100.md) (100-item roadmap) and updated docs with verified WinRust v0.9.1 live runtime evidence (`widgets.txt` active, `byteon-stats.log` 0 bytes).

## Published in WinRust v0.9.1 — 2026-12-29

- The mod store pull request [HuhDept/WinRust#4361](https://github.com/HuhDept/WinRust/pull/4361) is merged. **ByteOn Stats** is in the WinRust mod store (`mods/index.txt`).
- The Dynamic Island pull request [HuhDept/WinRust#4362](https://github.com/HuhDept/WinRust/pull/4362) is merged and ships in **WinRust v0.9.1**: mod widgets show in the open Dynamic Island.
- Moderator signing is still open, so the store card shows **Not checked**.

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
