# 100 implementation steps

Goal: ship ByteOn's CPU, memory and battery stats as a WinRust mod on the taskbar and in the Dynamic Island, and put it in the WinRust mod store. See [`GOAL.md`](GOAL.md).

Legend: `[x]` done in this repo or in a pull request; `[ ]` open — it needs a WinRust maintainer, a moderator or a live desktop with WinRust.

## Phase 1 — Research (1–10)

1. [x] Read the WinRust mod guide (`HuhDept/WinRust/mods/README.md`) end to end.
2. [x] List the mod blocks WinRust offers: `hotkey`, `command`, `every`, `at`, `on`, `widget`, `search`, `expand`.
3. [x] List the system data a script mod can read: `cpu()`, `ram()`, `battery()` behind the `system` permission.
4. [x] Confirm the sandbox: no programs, no files, no network, no admin, no other code imports.
5. [x] Read the drawn widget parts: `graph`, `meter`, `ring`, `battery`, `icon`, `text`.
6. [x] Record the widget limits: 6 widgets, 40 characters of text in all, 8 parts, 12 graph values.
7. [x] Trace how mod widgets reach the taskbar: rs-launcher writes `%LOCALAPPDATA%\WinRust\widgets.txt`; `topbar` reads it in `plugins/topbar/src/widgets.rs`.
8. [x] Check how the Dynamic Island gets content: the built-in `island_stats()` line (CPU, RAM, network) with the `IslandStats` setting.
9. [x] Confirm that upstream WinRust does not show mod widgets in the Dynamic Island.
10. [x] Pick the mod's stats: CPU with history graph, RAM with ring, battery with low mark.

## Phase 2 — Goal and repository (11–20)

11. [x] Write the goal and success criteria in `docs/GOAL.md`.
12. [x] Pick the repository name: `ByteOn-WinRust`.
13. [x] Create the folders `mods/`, `docs/`, `scripts/`, `.github/workflows/`.
14. [x] Add the MIT `LICENSE`.
15. [x] Add `.gitignore` and `.gitattributes` (LF line ends for `.rhai`).
16. [x] Write `README.md`: features, install, settings, Dynamic Island notes.
17. [x] Write `CHANGELOG.md` for v1.0.0.
18. [x] Create the GitHub repository `alimul-avro/ByteOn-WinRust`.
19. [x] Push `main` to GitHub.
20. [x] Create release v1.0.0 with the mod file attached.

## Phase 3 — The mod (21–40)

21. [x] Write the head comment: `name`, `author`, `description`, `permissions: system`.
22. [x] Add the settings `warning_percent`, `battery_low` and `cpu_graph`.
23. [x] Add the `clamp_pct` helper for a 0–100 range.
24. [x] Add the `mark` helper and pass the threshold as an argument (a Rhai `fn` cannot read outer variables).
25. [x] Add the 12-sample CPU history array.
26. [x] ByteOn CPU widget: shift the history and push the new CPU percent on each run.
27. [x] ByteOn CPU widget: add the graph part only when `cpu_graph` is true.
28. [x] ByteOn CPU widget: text `CPU {percent}%` plus `!` at or above the warning percent.
29. [x] ByteOn RAM widget: ring part plus `RAM {percent}%` text and `!` mark.
30. [x] ByteOn Battery widget: return an empty text when `battery()` is `-1` (no battery), so the pill hides.
31. [x] ByteOn Battery widget: battery part plus percent text.
32. [x] ByteOn Battery widget: `LOW` mark at or below `battery_low`.
33. [x] Add the search command `ByteOn: stats` with `say(title, text)`.
34. [x] Add the `on battery(level)` event handler.
35. [x] Warn once per drop below the low mark with `load` / `save` key `low_said`.
36. [x] Reset `low_said` when the battery rises above the mark.
37. [x] Run the mod through WinRust's own checker `rs-launcher --check`.
38. [x] Fix the first engine error: `unknown variable warn` inside `mark` (Rhai functions have their own scope).
39. [x] Call the widgets twice each in the real WinRust engine and check that the CPU history moves.
40. [x] Confirm the encoded parts: `Graph` + `Text`, `Ring` + `Text`, `Battery` + `Text`, and the command output.

## Phase 4 — Checks and CI (41–50)

41. [x] Write `scripts/check_mod.py` with a header check (`name`, `author`, `description`, `permissions`).
42. [x] Check that `author` is `alimul-avro` and that the only permission is `system` (no network).
43. [x] Check the file encoding: UTF-8 without BOM, LF line ends, final newline.
44. [x] Check the block list: widget count, widget and `every` intervals (at least 1 s, at most a century).
45. [x] Check widget parts: part keys, icon names, graph length, inline `draw` part count.
46. [x] Check text templates against the 40 character widget limit.
47. [x] Check calls against the sandbox-safe function list.
48. [x] Check line length (160 characters) and unknown events / empty command names.
49. [x] Fix the time-unit pattern for WinRust's `2.sec` syntax (number, dot, unit).
50. [x] Add `.github/workflows/ci.yml` that runs `python scripts/check_mod.py`.

## Phase 5 — Documentation (51–58)

51. [x] README: what the mod does.
52. [x] README: install from the WinRust mod store.
53. [x] README: manual install and the `--check` command with its expected output.
54. [x] README: settings table.
55. [x] README: Dynamic Island section (built-in stats line and the patch).
56. [x] README: verification scope and honest limits.
57. [x] CHANGELOG v1.0.0 entries.
58. [x] Record the 100 steps in this file with their status.

## Phase 6 — Dynamic Island support in WinRust (59–78)

59. [x] Clone the WinRust fork `alimul-avro/WinRust` into the build machine.
60. [x] Check that `cargo check -p topbar` works before the change (GNU toolchain).
61. [x] Read the island layout: `EXPANDED_IDLE` 288×82, `dims()`, `buttons()`, the date line at the bottom.
62. [x] Add `widgets::has_mod_lines()` and `widgets::mod_lines()`.
63. [x] Add `widgets::island_line_width()` and `widgets::island_paint()`.
64. [x] Refactor `widgets/draw.rs` `pill()` into `pill_colors(..., ink)` so the island can pass its own light text colour.
65. [x] Thread `ink` through graph, meter, ring, battery and icon painting.
66. [x] Add `MOD_ROW` (34.0 px after review) and a `mods` flag to `island::layout::dims()`.
67. [x] Pass `has_mod_lines()` from `island::tick::step()`.
68. [x] Pass `has_mod_lines()` from `island::feed::update()` (initial window size).
69. [x] Draw the mod widget row in `island::draw::render()` in the open, no-player state, guarded by `has_controls(h)`.
70. [x] Draw the row in the island's own colours (`badge = wash(0.1)`, `ink = white`).
71. [x] Stop adding pills when the row has no room left (minimum 30 logical px).
72. [x] Keep button and date hit boxes consistent: `buttons()` uses the real state height, so no extra offset is needed.
73. [x] Add the unit test `the_open_island_grows_for_the_mods_widgets`, later expanded to check the row rect against every button.
74. [x] `cargo check -p topbar` passes with the patch.
75. [x] `cargo test -p topbar island` passes with the patch: 21 island tests, including `the_open_island_grows_for_the_mods_widgets` (one build job, test debug info off, 4 GB machine); re-run and passed after the review fix `1f39da55`.
76. [x] No change when no mod has widgets: `mods = false` keeps `EXPANDED_IDLE` exactly.
77. [x] WinRust maintainer reviews and merges the Dynamic Island patch (merged: `78cceab`, 2026-12-29).
78. [ ] Look at the island row live on a desktop with WinRust.

## Phase 7 — WinRust mod store submission (79–90)

79. [x] Fork `HuhDept/WinRust` to `alimul-avro/WinRust`.
80. [x] Sync the fork `main` with upstream `main`.
81. [x] Create the branch `mods/byteon-stats`.
82. [x] Add `mods/byteon-stats.rhai` (LF line ends).
83. [x] Add the catalog line to `mods/index.txt` (`file | Name | What it does | author`).
84. [x] Run WinRust's `script::tests::repo_scripts_load` test with the mod in `mods/`.
85. [x] Run `rs-launcher --check` on the mod.
86. [x] Commit in WinRust's style, without AI credit (their contributing rule).
87. [x] Push the branch to the fork.
88. [x] Open the pull request to `HuhDept/WinRust` (mod store).
89. [x] WinRust CI checks pass on the pull request (`build` and `no-claude-credit`; the mod store PR is approved by a moderator).
90. [ ] A moderator reviews and signs the mod (`verified.txt`), so the store shows **✓ Checked by a moderator**.

## Phase 8 — Dynamic Island pull request (91–95)

91. [x] Create the branch `island-mod-widgets` from upstream `main`.
92. [x] Commit only the `topbar` change (no mod file, no temporary test).
93. [x] Push the branch to the fork.
94. [x] Open the second pull request to `HuhDept/WinRust` (Dynamic Island mod widgets).
95. [x] WinRust maintainer reviews (review points fixed in `1f39da55`) and merges the island pull request (merged: `78cceab`, 2026-12-29; shipped in WinRust v0.9.1).

## Phase 10 — After the merge (101+)

101. [x] The mod store pull request #4361 is merged into `HuhDept/WinRust` (`e3b27e2`, 2026-12-29); `byteon-stats.rhai` is in `mods/index.txt`.
102. [x] Confirmed WinRust v0.9.1 is installed and running `byteon-stats.rhai` live on this PC (`%LOCALAPPDATA%\WinRust\widgets.txt` updates every 2 s, `CPU 93%!` triggered live, `byteon-stats.log` is 0 bytes).
103. [x] Hardened `mods/byteon-stats.rhai` (v1.1): `safe_pct`/`safe_bool`, 2% `on battery` hysteresis, negative-level guard, in-memory `peak_cpu`/`peak_ram`, thresholds in `ByteOn: stats`.
104. [x] Fixed and expanded `scripts/check_mod.py` (fixed text-budget bug, string-aware masking, permission enforcement, auto user-fn discovery, SHA-256) and added `scripts/test_check_mod.py` (11 unit tests) to CI.
105. [x] Authored 100-improvement roadmap in `docs/IMPROVEMENT_PLAN_100.md`.

## Phase 9 — Release and check (96–100)

96. [x] Create release v1.0.0 with `byteon-stats.rhai` attached.
97. [x] Put the pull request links and the status in `docs/GOAL.md` and `README.md`.
98. [x] Push the final docs.
99. [ ] Install the mod from the WinRust store (the mod is published; needs a normal-rights WinRust v0.9.1 session).
100. [ ] Check the ByteOn pills in the open Dynamic Island on a real desktop once the island pull request is merged.
