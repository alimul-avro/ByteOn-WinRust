# Goal

## Current goal — v2.0 (Full Stats, Dynamic Color Palettes, Custom Settings UI & Minimized Dynamic Island)

Upgrade **ByteOn-WinRust** and companion **WinRust** (`HuhDept/WinRust`) so users get a lightweight, deeply customizable hardware monitor across the **taskbar**, **expanded Dynamic Island**, and **minimized Dynamic Island**:

1. **Full hardware coverage in WinRust mods (`permissions: system`)**:
   - **CPU**, **RAM**, **GPU**, **VRAM**, **Internet Speed (`↓`/`↑`)**, and **Battery** (plus charging state).
   - Lightweight cached background samplers in `plugins/rust-search` (`gpu()`, `vram()`, `net_down()`, `net_up()`, `charging()`) so UI threads never block.
2. **Dynamic usage-based colors + custom palettes**:
   - Optional per-part `color` support in WinRust's drawn widget protocol (`common/src/mods/parts.rs`, `plugins/rust-search/src/script/widget.rs`, `plugins/topbar/src/widgets/draw.rs`), 100% backward-compatible with `widgets.txt`.
   - Automatic color transitions based on stat usage (e.g., green → yellow → orange → red for load; reversed for battery; speed-scaled for network).
   - Multiple built-in curated palettes (`traffic`, `cyber`, `ocean`, `pastel`, `sunset`, `mono`, `custom`) plus custom hex overrides (`#RRGGBB`) for every tier.
3. **Everything customizable in a lightweight settings interface**:
   - Every stat individually toggleable (`show_cpu`, `show_ram`, `show_gpu`, `show_vram`, `show_net`, `show_battery`), customizable style per stat (`graph`, `ring`, `meter`, `text`), customizable network unit (`auto`, `MB/s`, `Mb/s`, `KB/s`), compact labels, custom thresholds, palette/hex colors, and alert toggles.
   - Lightweight native Win32 **Mod Settings UI** in WinRust (`rs-launcher` gear button + `ByteOn: settings` fallback) for interactive editing of any `.rhai` mod's settings (checkboxes, dropdowns/cyclers, numeric/hex inputs, live color swatches, Save & Reload, and Open INI) with zero heavy runtime overhead.
   - WinRust Settings toggle for **mod widgets in the minimized Dynamic Island**.
4. **Selected stats visible in Taskbar AND Dynamic Island minimized mode**:
   - Taskbar shows all user-selected ByteOn pills (up to 6).
   - Expanded Dynamic Island shows selected pills in its mod row.
   - **Minimized (`Compact`) Dynamic Island** widens cleanly to render the user's selected colored ByteOn pills right beside the clock.
5. **Verified live on this PC, then published**:
   - Build & run unit tests (`cargo test` across `winrust-common`, `topbar`, `rust-search`, plus `scripts/check_mod.py` and `scripts/test_check_mod.py`).
   - Test live on this Windows PC (taskbar, minimized island, expanded island, color palette switching, GPU/VRAM/network readings, settings UI, zero-error log).
   - Push to `alimul-avro/ByteOn-WinRust` and open clean pull request(s) to `HuhDept/WinRust` (LF line ends, no AI credit).
   - Deliver the next 100-improvement roadmap (`docs/IMPROVEMENT_PLAN_NEXT_100.md`).

## Links

| What | Where |
| --- | --- |
| This repository | <https://github.com/alimul-avro/ByteOn-WinRust> |
| Release v1.0.0 | <https://github.com/alimul-avro/ByteOn-WinRust/releases/tag/v1.0.0> |
| WinRust mod store PR (v1.0, merged) | <https://github.com/HuhDept/WinRust/pull/4361> |
| WinRust Dynamic Island PR (v0.9.1, merged) | <https://github.com/HuhDept/WinRust/pull/4362> |

## v2.0 Success criteria

| # | Criterion | Status |
| --- | --- | --- |
| 1 | `gpu()`, `vram()`, `net_down()`, `net_up()`, `charging()` exposed in WinRust `plugins/rust-search` (`permissions: system`) with cached non-blocking samplers and unit tests | Met |
| 2 | Backward-compatible per-part `color` (`#RRGGBB`) in `winrust-common::mods::parts`, `rust-search/script/widget.rs`, and `topbar/widgets/draw.rs` with unit tests | Met |
| 3 | Minimized (`Compact`) Dynamic Island renders selected colored mod widgets beside the clock, with layout & unit tests | Met |
| 4 | Lightweight native Win32 Mod Settings interface for `.rhai` mods + taskbar right-click **Mod settings** + independent Taskbar / Dynamic Island (idle & expanded) Show/Hide controls + instant live reload | Met |
| 5 | `mods/byteon-stats.rhai` v2.0: selectable CPU, RAM, GPU, VRAM, Net, Battery; `view_mode` (`compact`/`icons`/`full`), custom styles, thresholds, units, 7 color palettes + custom hex; zero polling of hidden stats | Met |
| 6 | `scripts/check_mod.py` + `scripts/test_check_mod.py` updated for v2.0 functions (`gpu`, `vram`, `net_down`, `net_up`, `charging`) and part `color` checks | Met |
| 7 | Live end-to-end verification on this PC (built `rs-launcher.exe` + `topbar.exe`, live `widgets.txt`, instant `Save & Apply` reload, zero-error `byteon-stats.log`, DPI-aware visual check) | Met |
| 8 | Pushed to `alimul-avro/ByteOn-WinRust` and PR opened on `HuhDept/WinRust` (ready; awaiting `gh auth login`) | Pending |
| 9 | Next 100-improvement roadmap authored in `docs/IMPROVEMENT_PLAN_NEXT_100.md` | Met |

## Completed v1.0 / v1.1 milestones

- v1.0.0 released and merged into `HuhDept/WinRust` ([PR #4361](https://github.com/HuhDept/WinRust/pull/4361) & [PR #4362](https://github.com/HuhDept/WinRust/pull/4362), shipped in **WinRust v0.9.1**).
- v1.1.0 hardening (`safe_pct`, `safe_bool`, 2% battery hysteresis, session peaks, fixed `scripts/check_mod.py` + 11 unit tests) verified live on WinRust v0.9.1.
- Full prior step history is in [`IMPLEMENTATION_STEPS.md`](IMPLEMENTATION_STEPS.md) and [`IMPROVEMENT_PLAN_100.md`](IMPROVEMENT_PLAN_100.md).
