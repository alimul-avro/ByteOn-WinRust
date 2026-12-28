# Goal

## The goal

Ship ByteOn's core system stats — **CPU, memory and battery** — as a **WinRust mod**, so WinRust users can see them on the **taskbar** and in the **Dynamic Island**, and install the mod from the **WinRust mod store** in one click.

## Links

| What | Where |
| --- | --- |
| This repository | <https://github.com/alimul-avro/ByteOn-WinRust> |
| Release v1.0.0 | <https://github.com/alimul-avro/ByteOn-WinRust/releases/tag/v1.0.0> |
| WinRust mod store pull request | <https://github.com/HuhDept/WinRust/pull/4361> |
| WinRust Dynamic Island pull request | <https://github.com/HuhDept/WinRust/pull/4362> |

## Why this goal

- ByteOn-RS is a full desktop app. A WinRust mod reaches every WinRust user without a separate install.
- WinRust mods are sandboxed `.rhai` scripts. They can show drawn widget pills on the taskbar, but upstream WinRust has no way for a mod to show in the Dynamic Island.
- The goal covers both halves: the mod (this repo) and the small WinRust change that brings mod widgets to the island.

## Success criteria

| # | Criterion | Status |
| --- | --- | --- |
| 1 | `mods/byteon-stats.rhai` loads in WinRust's real mod engine (`rs-launcher --check`) | Met |
| 2 | Three drawn taskbar pills: CPU with history graph, RAM with ring, battery with low mark | Met |
| 3 | Search command `ByteOn: stats` and `on battery` low warning | Met |
| 4 | Settings the user can edit from the store: `warning_percent`, `battery_low`, `cpu_graph` | Met |
| 5 | Mod submitted to the WinRust mod store by pull request, with an `index.txt` line | Met — [PR #4361](https://github.com/HuhDept/WinRust/pull/4361) open, moderator review pending |
| 6 | WinRust companion pull request: the open Dynamic Island shows mod widgets | Met — [PR #4362](https://github.com/HuhDept/WinRust/pull/4362) open, maintainer review pending |
| 7 | Island patch builds and passes its island tests (`cargo check -p topbar`, `cargo test -p topbar island`) | Met — `cargo check -p topbar` passed; `cargo test -p topbar island` passed: 21 tests, including `the_open_island_grows_for_the_mods_widgets` (built with one job and test debug info off on the 4 GB machine) |
| 8 | Static checks and CI in this repo (`scripts/check_mod.py`) | Met |
| 9 | Docs: goal, 100 steps, README, changelog | Met |
| 10 | Release v1.0.0 with the mod file as an asset | Met |

## Not in this goal

- No GPU, disk or network readings in the mod: the WinRust mod language exposes only `cpu()`, `ram()` and `battery()`, and a mod cannot start a program or read files. WinRust's own GPU / VRAM / network widgets and the island stats line cover those.
- No WinRust core rewrite: the island patch touches only the `topbar` plugin, keeps every existing state unchanged when no mod has widgets, and adds one unit test.
- No change to ByteOn-RS itself.

## What stays open

Steps that need other people or a live WinRust shell:

- WinRust CI run on both pull requests.
- Moderator review and signing (`verified.txt`), after which the store shows **✓ Checked by a moderator**.
- Maintainer review of the Dynamic Island patch.
- A live look on a desktop with WinRust installed: the bar pills and the open island were not seen on screen here.

The full list with status is in [`IMPLEMENTATION_STEPS.md`](IMPLEMENTATION_STEPS.md).
