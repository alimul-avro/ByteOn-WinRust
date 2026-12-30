# Next agent README — ByteOn-WinRust

Handoff notes for the next agent. Read this first. It tells you what is done, what is left, and how to work here.

## The project in one minute

This repo holds **ByteOn Stats**, a WinRust mod in the Rhai script language. The mod shows CPU, memory and battery on the WinRust taskbar and in the Dynamic Island.

- Repo: <https://github.com/alimul-avro/ByteOn-WinRust>
- Release v1.0.0: <https://github.com/alimul-avro/ByteOn-WinRust/releases/tag/v1.0.0> (asset `byteon-stats.rhai`)
- Goal and success criteria: [`docs/GOAL.md`](docs/GOAL.md)
- 100 implementation steps: [`docs/IMPLEMENTATION_STEPS.md`](docs/IMPLEMENTATION_STEPS.md)
- User guide: [`README.md`](README.md)

The mod is a sister project of ByteOn-RS (`D:\Projects\GH2`, v0.3.0). Do not change ByteOn-RS for this project.

## What is done

- The mod file `mods/byteon-stats.rhai` is complete and checked:
  - 3 drawn pills: `ByteOn CPU` (history graph + percent), `ByteOn RAM` (ring + percent), `ByteOn Battery` (gauge + percent, hidden when `battery() = -1`).
  - Command `ByteOn: stats` and `on battery` low warning.
  - Settings: `warning_percent` (85), `battery_low` (15), `cpu_graph` (true).
- Mod store PR [HuhDept/WinRust#4361](https://github.com/HuhDept/WinRust/pull/4361) is **merged** (commit `e3b27e2`, 2026-12-29). `byteon-stats.rhai` is in `HuhDept/WinRust` `mods/index.txt`.
- Dynamic Island PR [HuhDept/WinRust#4362](https://github.com/HuhDept/WinRust/pull/4362) is **merged** (commit `78cceab`, 2026-12-29). It adds one mod-widget row to the open island (no player playing). It ships in **WinRust v0.9.1** (release notes: "mod widgets in the island").
- CI in this repo runs `python scripts/check_mod.py` and passes.

## What is left (open steps)

| Step | What | Why it is open |
| --- | --- | --- |
| 78 | Look at the island row live on a desktop | Mod is live on WinRust v0.9.1 (`widgets.txt` updating), visual screenshot of open island still pending |
| 90 | Moderator signs the mod (`mods/verified.txt`) | Needs a WinRust moderator. ByteOn Stats is not in `verified.txt` yet (3 verified entries total), so the store card shows **Not checked** |
| 99 | Install the mod from the WinRust store | File is installed and running in `%APPDATA%\WinRust\mods`; store-UI click test still optional |
| 100 | Check the ByteOn pills in the open Dynamic Island on a real desktop | Same as step 78 |

These steps need a person or a desktop. Do not fake them. Do not edit `verified.txt` in `HuhDept/WinRust`: only moderators sign mods.

Optional follow-ups, only if the user asks:

- Add a screenshot to the README after a live run.
- Help with a new mod store or island PR if a review asks for a change.
- Open a new mod store PR if `mods/index.txt` or `mods/byteon-stats.rhai` in `HuhDept/WinRust` is changed by someone else in a way that breaks the mod.

## How the mod works (short)

- The WinRust mod language gives a mod only `cpu()`, `ram()` and `battery()` (permission `system`). GPU, disk and network are not available to mods. Do not try to read files or start programs: the sandbox blocks it.
- Pills use drawn widgets: `#{ draw: [ ... ] }`. Shapes: `graph`, `ring`, `battery`, `text`.
- Widget refresh: CPU 2 s, RAM 5 s, Battery 30 s.
- Keep LF line ends in the `.rhai` file and in files under `mods/` in WinRust. `.gitattributes` enforces LF here. CRLF breaks WinRust's `repo_scripts_load` test.
- WinRust rejects AI credit in PR descriptions and commits. Their CI check `no-claude-credit` blocks "Claude" credits. Commits here use the Freebuff footer, which is allowed.

## Current PC facts (Windows, `D:\Projects\ByteOn-WinRust`, verified 2026-12-30)

- **WinRust v0.9.1** is installed (`C:\Program Files\WinRust\version.txt` = `v0.9.1`, `plugins-build.txt` = `stable:v0.9.1`).
- Binaries: `C:\Program Files\rs-search\rs-launcher.exe`, `C:\Program Files\topbar\topbar.exe`.
- User mods live in `%APPDATA%\WinRust\mods`. `byteon-stats.rhai` is installed there and actively loaded.
- **Live check confirmed:** `%LOCALAPPDATA%\WinRust\widgets.txt` updates live every 2 s (graph shifts, `CPU 93%!` warning triggered live, RAM ring and Battery gauge updating), and `%APPDATA%\WinRust\mods\logs\byteon-stats.log` is `0` bytes.
- `rs-launcher.exe --check <file>` runs WinRust's real mod checker:
  ```powershell
  & "C:\Program Files\rs-search\rs-launcher.exe" --check "D:\Projects\ByteOn-WinRust\mods\byteon-stats.rhai"
  ```
- Upstream `HuhDept/WinRust` `mods/index.txt` contains `byteon-stats.rhai`; `mods/verified.txt` does **not** yet (3 entries total).
- Upstream `HuhDept/WinRust` still holds v1.0.0 of `mods/byteon-stats.rhai`; local repo now holds v1.1 hardening edits (safe settings, hysteresis, session peaks).
- `git`, `gh`, `cargo`, and `rustc` are not on PATH in this environment; `python` (`C:\Python315\python.exe`) is available.

## Build and check environment

- Machine has 4 GB RAM. Builds are slow.
- For Rust in WinRust, use:
  ```bash
  RUSTUP_TOOLCHAIN=stable-x86_64-pc-windows-gnu CARGO_PROFILE_TEST_DEBUG=0 CARGO_PROFILE_TEST_INCREMENTAL=false cargo test -p topbar island -j 1
  ```
- `run_terminal_command` with `SYNC` stops around 295 s. Poll long builds in steps.
- For the mod only, `python scripts/check_mod.py` is fast and enough for text edits.
- Git Bash converts `/switch` style arguments to Windows paths. Use `MSYS2_ARG_CONV_EXCL='*'` or a `.ps1` file for PowerShell with quotes.
- Write long PowerShell or Python scripts to a file and run the file, not through a one-line `-c`.
- Temp files go in the system temp folder, not in the repo. Delete them when done.
- An old fork clone at `C:\Users\shcloud\AppData\Local\Temp\wr-src` was used to test the island patch. It may not exist any more. Re-clone `alimul-avro/WinRust` if you need it.

## Git and GitHub

- `gh` is logged in as `alimul-avro`. Local git identity: `alimul-avro <alimul-avro@users.noreply.github.com>`.
- No push rights on `HuhDept/WinRust`. To change upstream, fork, push a branch, and open a pull request. Do not merge other people's work and do not force-push upstream.
- Commit messages here end with the Freebuff footer (see `git log`).
- ByteOn-WinRust `main` is clean and pushed. Commit `c2de818` recorded the merge status.

## File map

```text
mods/byteon-stats.rhai         the WinRust mod (v1.1 hardening in local repo)
scripts/check_mod.py           static checks (header, permissions, limits, sandbox-safe calls)
scripts/test_check_mod.py      unit tests for check_mod.py
docs/GOAL.md                   goal, 12 success criteria, open points
docs/IMPLEMENTATION_STEPS.md   steps 1-101 with status
docs/IMPROVEMENT_PLAN_100.md   prioritized 100-improvement implementation plan
README.md                      user guide
CHANGELOG.md                   release notes
NEXT_AGENT_README.md           this file
.github/workflows/ci.yml       runs check_mod.py and unit tests on push and pull request
```

## First actions for the next agent

1. Run `gh pr view 4361 --repo HuhDept/WinRust --json state` and the same for `4362`. Confirm both stay merged.
2. Read `docs/GOAL.md` and the open steps in `docs/IMPLEMENTATION_STEPS.md`.
3. Ask the user to update WinRust to v0.9.1 and start it with normal rights, then open the search card (Alt+Space) once. Then steps 78, 99 and 100 can be checked by eye.
4. If the mod file changes, run `python scripts/check_mod.py` and `rs-launcher.exe --check`, then update the copy in `%APPDATA%\WinRust\mods`.
