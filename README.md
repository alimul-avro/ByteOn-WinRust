# ByteOn-WinRust

Customizable coloured **CPU, RAM, GPU, VRAM, internet speed, and battery** stats as a **WinRust mod** — on the **taskbar**, the **expanded Dynamic Island**, and the **minimized Dynamic Island**.

This is the WinRust mod edition of [ByteOn-RS](https://github.com/alimul-avro/ByteOn-RS). Everything is lightweight, off-thread sampled, and customizable through WinRust's native Mod Settings interface or `byteon-stats.ini`.

| | |
| --- | --- |
| Mod file | [`mods/byteon-stats.rhai`](mods/byteon-stats.rhai) |
| WinRust mod guide | <https://github.com/HuhDept/WinRust/blob/main/mods/README.md> |
| Upstream mod store | <https://github.com/HuhDept/WinRust/tree/main/mods> |
| Goal and status | [`docs/GOAL.md`](docs/GOAL.md) |
| 100 implementation steps (v1.0) | [`docs/IMPLEMENTATION_STEPS.md`](docs/IMPLEMENTATION_STEPS.md) |
| 100-improvement roadmap (v1.x) | [`docs/IMPROVEMENT_PLAN_100.md`](docs/IMPROVEMENT_PLAN_100.md) |
| Next 100 improvements (v2.0+) | [`docs/IMPROVEMENT_PLAN_NEXT_100.md`](docs/IMPROVEMENT_PLAN_NEXT_100.md) |
| Handoff notes | [`NEXT_AGENT_README.md`](NEXT_AGENT_README.md) |

## What it does (v2.0)

- **6 selectable hardware pills** (individually toggleable; disabled stats do zero sensor polling):
  - **ByteOn CPU**: live 12-sample history graph (or ring/meter/text) + `%` + `!` warning.
  - **ByteOn RAM**: ring gauge (or graph/meter/text) + `%` + `!` warning.
  - **ByteOn GPU**: live 12-sample GPU graph (or ring/meter/text) + `%` + `!` warning.
  - **ByteOn VRAM**: ring gauge (or graph/meter/text) + `%` + `!` warning.
  - **ByteOn Net**: live internet download/upload speed (`↓` / `↑`) in `auto`, `MB/s`, `Mb/s`, or `KB/s`.
  - **ByteOn Battery**: battery gauge with charging bolt + `%` + `LOW` mark; hides automatically on desktops without a battery.
- **Dynamic usage-based colours & custom palettes**:
  - Shapes and labels automatically shift colour with live usage (e.g. green → yellow → orange → red for load; reversed for battery; speed-scaled for internet traffic).
  - 7 built-in palettes selectable in settings: `traffic`, `cyber`, `ocean`, `pastel`, `sunset`, `mono` (theme monochrome), and `custom` (6 custom `#RRGGBB` hex slots).
- **Taskbar + Dynamic Island (minimized & expanded) + Show/Hide controls**:
  - Choose `view_mode` (`compact`, `icons`, or `full`) to keep taskbar pills tight and uncluttered.
  - Independently toggle **Show on Taskbar**, **Show in Dynamic Island (idle)**, and **Show in Dynamic Island (expanded)** right inside Mod Settings (or WinRust Settings).
- **Lightweight native Mod Settings interface**:
  - Right-click the WinRust taskbar and pick **ByteOnStats-Settings** (or click the gear icon on **ByteOn Stats** in the WinRust Mod Store) to open the native Win32 settings dialog: placement toggles, global UI font, separate taskbar & Dynamic Island font sizes, stat switches, compact view mode, palette preview dots, style/unit cyclers, numeric steppers, hex colour swatches, **Save & Apply** with instant live reload, **Open INI**, and a direct **GitHub** link (`github.com/alimul-avro/ByteOn-WinRust`).
- **Search card integration**:
  - Command `ByteOn: stats`: shows all 6 live readings, in-memory session peaks, active palette, and thresholds.
  - Scoped `search q` (`byteon` or `stats`): returns a one-click copyable summary row and a quick link to Windows Power & battery settings.
- **Smart low battery warning** (`on battery`): notifies once while discharging below `battery_low`, with 2% hysteresis to prevent jitter spam and automatic reset while charging.

## Color Palettes (29 total)

![ByteOn Stats Color Palettes](docs/palettes.svg)

## Comparison

| Feature | ByteOn-WinRust | ByteOn-RS | WinRust built-in |
| --- | --- | --- | --- |
| Taskbar & Dynamic Island (idle + open) | Yes | No | Partial |
| Dynamic RGB gradient colors (29 palettes) | Yes | Yes | No |
| Native `ByteOnStats Settings` GUI | Yes | Separate app | Basic |
| CPU / RAM / GPU / VRAM / Net / Battery | Yes | Yes | No net colors |
| Zero background process overhead | Yes (Rhai mod) | Standalone | Yes |

## Settings

Open the WinRust Mod Store (`mods` in Alt+Space) and click the gear icon on **ByteOn Stats**, or edit `%APPDATA%\WinRust\mods\settings\byteon-stats.ini`:

| Key | Default | Options / Meaning |
| --- | --- | --- |
| `Show on Taskbar` / `Dynamic Island (idle)` / `Dynamic Island (expanded)` | `On` | Independent visibility switches at the top of the native Mod Settings dialog (`topbar` bar/island options). |
| `Global UI font` | `Default` | Native Windows font picker (`%ProgramData%\WinRust\ui-font.txt`); right-click resets to Default across taskbar, Dynamic Island, and WinRust UI. |
| `Taskbar font size (%)` / `Dynamic Island font size (%)` | `100` | Independent text scale (`70–180%`) for Taskbar (`topbar-font-percent.txt`) and Dynamic Island (`topbar-island-font-percent.txt`). |
| `show_cpu` / `show_ram` / `show_gpu` / `show_vram` / `show_net` / `show_battery` | `true` | Toggle each pill on or off independently. |
| `view_mode` | `compact` | `compact` (tiny badge + `%`), `icons` (ultra-tight icon + `%`), `full` (graph/ring/meter + full label). |
| `compact_labels` | `true` | Short labels (`C 42%`, `R 54%`, `G 18%`, `V 32%`) ideal for compact taskbar & minimized Dynamic Island. |
| `palette` | `traffic` | `traffic`, `cyber`, `ocean`, `pastel`, `sunset`, `mono`, `custom`. |
| `cpu_style` / `ram_style` / `gpu_style` / `vram_style` | `graph` / `ring` | `graph`, `meter`, `ring`, `text`. |
| `battery_style` | `battery` | `battery`, `ring`, `meter`, `text`. |
| `net_unit` | `auto` | `auto`, `MB/s`, `Mb/s`, `KB/s`. |
| `low_threshold` / `mid_threshold` / `warning_percent` | `50` / `75` / `85` | Colour transition and `!` warning thresholds (`0–100`). |
| `battery_low` / `battery_alert` | `15` / `true` | Low battery threshold (`0–100`) and popup toggle. |
| `net_high_mbps` | `50` | Speed (`Mb/s`) treated as high traffic for colour shifting. |
| `color_low` / `color_mid` / `color_high` / `color_crit` / `color_net` / `color_charge` | hex | Custom `#RRGGBB` colours used when `palette = custom`. |

## Companion WinRust changes (v2.0 PR)

To bring GPU, VRAM, internet speed, dynamic per-part colours, minimized Dynamic Island mod pills, and the native Mod Settings UI to every WinRust mod:

- `common/src/mods/parts.rs` & `common/src/mods.rs`: backward-compatible `Styled` part colours (`cRRGGBB...` wire prefix + `parse_color`).
- `plugins/rust-search/src/script/{host,engine,widget}.rs` & `script_host.rs`: off-thread cached `gpu()`, `vram()`, `net_down()`, `net_up()`, `charging()` under `permissions: system`, plus per-part and pill-level `color` support.
- `plugins/rust-search/src/mod_settings_win.rs` & `store_win/wnd.rs`: lightweight native Win32 Mod Settings dialog parsing `// @setting` metadata + `.ini` values with instant `Save & Apply`.
- `plugins/topbar/src/widgets.rs`, `widgets/draw.rs`, `bar_state.rs`, `settings/{rows_extra,reset}.rs`, `island/{mod,layout,tick,feed,draw}.rs`: coloured drawn widget rendering + minimized (`Compact`) Dynamic Island mod widget display + "Show mod widgets in minimized island" toggle.

## Repository layout

```text
mods/byteon-stats.rhai            the WinRust mod (v2.0)
scripts/check_mod.py              static checks (header, permissions, limits, sandbox-safe calls)
scripts/test_check_mod.py         unit tests for scripts/check_mod.py
scripts/check_live.ps1            local Windows smoke-check helper
docs/GOAL.md                      v2.0 goal, success criteria and status
docs/IMPLEMENTATION_STEPS.md      v1.0 implementation steps (1–105)
docs/IMPROVEMENT_PLAN_100.md      v1.x 100-improvement roadmap
docs/IMPROVEMENT_PLAN_NEXT_100.md v2.0+ next 100-improvement roadmap
NEXT_AGENT_README.md              handoff notes
.github/workflows/ci.yml          runs check_mod.py and unit tests on push and pull request
CHANGELOG.md                      release notes
```

## License

MIT. See [LICENSE](LICENSE). The mod file is contributed to WinRust under its MIT OR Apache-2.0 license.
