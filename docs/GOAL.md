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
| 5 | Mod submitted to the WinRust mod store by pull request, with an `index.txt` line | Met — [PR #4361](https://github.com/HuhDept/WinRust/pull/4361) approved by a moderator, CI passed, waiting for the merge |
| 6 | WinRust companion pull request: the open Dynamic Island shows mod widgets | Met — [PR #4362](https://github.com/HuhDept/WinRust/pull/4362) open, review points fixed in `1f39da55` |
| 7 | Island patch builds and passes its island tests (`cargo check -p topbar`, `cargo test -p topbar island`) | Met — `cargo check -p topbar` passed; `cargo test -p topbar island` passed on `1f39da55`: 21 tests, including the expanded `the_open_island_grows_for_the_mods_widgets` (one job, test debug info off, 4 GB machine) |
| 8 | Static checks and CI in this repo (`scripts/check_mod.py`) | Met |
| 9 | Docs: goal, 100 steps, README, changelog | Met |
| 10 | Release v1.0.0 with the mod file as an asset | Met |
| 11 | Installed WinRust on a PC accepts the mod (`rs-launcher --check`) | Met — WinRust v0.9.0: OK, 3 widgets. On-screen look blocked: WinRust runs elevated there and skips mods in an elevated launcher |

## Not in this goal

- No GPU, disk or network readings in the mod: the WinRust mod language exposes only `cpu()`, `ram()` and `battery()`, and a mod cannot start a program or read files. WinRust's own GPU / VRAM / network widgets and the island stats line cover those.
- No WinRust core rewrite: the island patch touches only the `topbar` plugin, keeps every existing state unchanged when no mod has widgets, and adds one unit test.
- No change to ByteOn-RS itself.

## What stays open

Steps that need other people or a live WinRust shell:

- Merge of the mod store pull request #4361 (approved, CI passed) and of the island pull request #4362 (review points fixed, waiting for re-review).
- Moderator signing (`verified.txt`), after which the store shows **✓ Checked by a moderator**.
- A live look at the bar pills: the test PC runs WinRust elevated, and WinRust does not load mods in an elevated launcher. Start WinRust with normal rights to see them.
- A live look at the island row: it needs the merged island patch and a normal-rights WinRust session.

The full list with status is in [`IMPLEMENTATION_STEPS.md`](IMPLEMENTATION_STEPS.md).
