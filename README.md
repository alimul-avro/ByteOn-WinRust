# ByteOn-WinRust

ByteOn system stats as a **WinRust mod**: CPU, memory and battery on the WinRust taskbar and in the Dynamic Island.

This is the WinRust mod edition of [ByteOn-RS](https://github.com/alimul-avro/ByteOn-RS). It brings the core hardware readings of ByteOn (CPU, memory, battery) into the WinRust shell as one small script mod.

| | |
| --- | --- |
| Mod file | [`mods/byteon-stats.rhai`](mods/byteon-stats.rhai) |
| WinRust mod guide | <https://github.com/HuhDept/WinRust/blob/main/mods/README.md> |
| Upstream mod store | <https://github.com/HuhDept/WinRust/tree/main/mods> |
| Goal and status | [`docs/GOAL.md`](docs/GOAL.md) |
| 100 implementation steps | [`docs/IMPLEMENTATION_STEPS.md`](docs/IMPLEMENTATION_STEPS.md) |
| Handoff notes for the next agent | [`NEXT_AGENT_README.md`](NEXT_AGENT_README.md) |

## What it does

- **ByteOn CPU** pill: a live CPU history graph (12 samples) and the CPU percent. A `!` mark shows at or above the warning percent.
- **ByteOn RAM** pill: a ring gauge and the memory percent. A `!` mark shows at or above the warning percent.
- **ByteOn Battery** pill: a battery gauge and the percent. `LOW` shows at or below the low percent. The pill hides itself on a computer without a battery.
- **Search command** `ByteOn: stats`: type `ByteOn` in the WinRust search card and pick the row. A message box shows CPU, memory and battery.
- **Low battery warning** (`on battery`): one message box when the battery drops to the low mark. It resets when the battery charges above the mark.

All pills are drawn widgets (`#{ draw: [...] }`), so WinRust paints them in the taskbar's theme colours. No images and no custom drawing are needed.

## Install from the WinRust mod store (recommended)

1. Open WinRust Start. **Mod store** is pinned at the top. You can also type `mods` in the search card (Alt+Space).
2. Find **ByteOn Stats** in the list.
3. Click **Install** and confirm. The store shows the mod's description, author and the `system` permission before installing.
4. Installed mods live in `%APPDATA%\WinRust\mods\`. Open the search card once after installing.

Store status: **ByteOn Stats** is published in the WinRust mod store ([pull request #4361](https://github.com/HuhDept/WinRust/pull/4361) merged on 2026-12-29, `byteon-stats.rhai` in `mods/index.txt`). It is not signed by a moderator yet (`verified.txt`), so the store card shows **Not checked**. The mod can still be installed.

## Install by hand

1. Download [`mods/byteon-stats.rhai`](mods/byteon-stats.rhai).
2. Copy it into `%APPDATA%\WinRust\mods\byteon-stats.rhai`.
3. Open the search card (Alt+Space). WinRust loads the mod.

Check the file with WinRust's own checker from a terminal:

```powershell
& "C:\Program Files\rs-search\rs-launcher.exe" --check byteon-stats.rhai
```

Expected output:

```text
OK: ByteOn Stats
  hotkeys 0, commands 1, every 0, at 0, on 1, widgets 3, search 0, expand 0
  permission: system: CPU, memory, battery, volume and media
```

## Settings

The mod store's gear button opens the mod's settings file. Change a value and open the search card again.

| Key | Default | Meaning |
| --- | --- | --- |
| `warning_percent` | `85` | Show `!` on the CPU and RAM pills at or above this percent (0–100). |
| `battery_low` | `15` | Show `LOW` on the battery pill and send the low warning at or below this percent (0–100). |
| `cpu_graph` | `true` | Draw the CPU history graph in the CPU pill. `false` makes the pill narrower. |

## Dynamic Island

Upstream WinRust shows mod `widget` blocks on the taskbar only. The Dynamic Island has its own built-in stats line: turn on **Show the processor, memory and network** on the island settings page to show CPU, RAM and network speeds in the clock pill.

To show the ByteOn pills in the Dynamic Island too, this project includes a small patch for WinRust's `topbar`:

- The open Dynamic Island (no player playing) gets one extra row under its buttons.
- The row shows the mods' widget pills in the island's own colours: drawn parts keep their graph, ring and battery shapes; plain text widgets show as text.
- Pills are added left to right until the row is full. Without mod widgets the island is exactly as before.
- File list: `plugins/topbar/src/widgets.rs`, `plugins/topbar/src/widgets/draw.rs`, `plugins/topbar/src/island/layout.rs`, `plugins/topbar/src/island/tick.rs`, `plugins/topbar/src/island/feed.rs`, `plugins/topbar/src/island/draw.rs`.

The patch is merged into `HuhDept/WinRust` ([pull request #4362](https://github.com/HuhDept/WinRust/pull/4362), merged 2026-12-29) and ships in **WinRust v0.9.1**. Update WinRust to v0.9.1 or later to see the mod pills in the island.

## Repository layout

```text
mods/byteon-stats.rhai        the WinRust mod
scripts/check_mod.py          static checks (header, limits, sandbox-safe calls)
docs/GOAL.md                  goal, success criteria and status
docs/IMPLEMENTATION_STEPS.md  the 100 implementation steps and their status
NEXT_AGENT_README.md          handoff notes for the next agent
.github/workflows/ci.yml      runs scripts/check_mod.py on every push and pull request
CHANGELOG.md                  release notes
```

## Verification

Checks that ran on the build machine (Windows, Rust 1.101 GNU toolchain, WinRust commit `2f1f3cf`):

- `rs-launcher --check mods/byteon-stats.rhai` (WinRust's own mod loader): **OK**. 1 command, 1 event, 3 widgets, `system` permission.
- WinRust test `script::tests::repo_scripts_load` with the mod in `mods/`: **passed**.
- A temporary WinRust engine test called the three widgets twice each with the fake host (CPU 42, RAM 61, battery 80) and decoded the output:
  - ByteOn CPU: `Graph([0,…,0,42])` + `CPU 42%`, then `Graph([0,…,42,42])` + `CPU 42%` (history shifts each run).
  - ByteOn RAM: `Ring(61)` + `RAM 61%`.
  - ByteOn Battery: `Battery(80, false)` + `80%`.
  - Command row: `say ByteOn Stats: CPU 42%…Memory 61%…Battery 80%`.
- `python scripts/check_mod.py`: **OK**.
- WinRust `topbar`: `cargo check -p topbar` **passed** and `cargo test -p topbar island` **passed** with the Dynamic Island patch: 21 island tests, including the new `the_open_island_grows_for_the_mods_widgets`. The test build needed one job and test debug info off on the 4 GB build machine.
- Installed on a PC with WinRust v0.9.0: `byteon-stats.rhai` was copied into `%APPDATA%\WinRust\mods`, and the installed `C:\Program Files\rs-search\rs-launcher.exe --check` says **OK: ByteOn Stats** — 3 widgets, 1 command, 1 `on battery`, permission `system`.

Not checked:

- The bar pills were not seen on screen on that PC. WinRust (`rs-launcher`, `topbar`, `rust-explorer`) runs elevated there, and WinRust skips all mods in an elevated launcher by design (`proc::elevated()` check in `load_mods`), so the mod did not load. The Remote Desktop screen was disconnected as well, so no screenshot was possible. Run WinRust v0.9.1 with normal rights to see the pills and the island row.
- The low battery warning and the `battery() = -1` (no battery) path were not run against real hardware.

## License

MIT. See [LICENSE](LICENSE). The mod file is meant to be contributed to WinRust under its MIT OR Apache-2.0 license.
