<!-- header:start (made from .github/website/card.json, so edit it there) -->
<p align="center"><a href="https://alimul-avro.github.io/projects/byteon-winrust/"><img src=".github/website/banner.png" width="100%" alt="ByteOn-WinRust: Live hardware readings inside the WinRust shell."></a></p>

<h1 align="center"><img src="https://raw.githubusercontent.com/alimul-avro/ByteOn/HEAD/branding/png/byteon-icon-128.png" height="44" align="top" alt=""> ByteOn-WinRust</h1>

<p align="center"><strong>Live hardware readings inside the WinRust shell.</strong><br>Eight live hardware readouts for the WinRust taskbar and Dynamic Island, in 29 colour palettes.</p>

<p align="center">
  <a href="https://github.com/alimul-avro/ByteOn-WinRust/releases/latest"><img src="https://img.shields.io/github/v/release/alimul-avro/ByteOn-WinRust?style=flat-square&label=version&color=7a3fd0" alt="Latest version"></a>
  <img src="https://img.shields.io/badge/Windows-14132b?style=flat-square" alt="Windows">
  <img src="https://img.shields.io/badge/Rhai-14132b?style=flat-square" alt="Rhai">
  <img src="https://img.shields.io/badge/Rust-14132b?style=flat-square" alt="Rust">
</p>

<p align="center">
  <a href="https://alimul-avro.github.io/projects/byteon-winrust/"><img src="https://img.shields.io/badge/Take%20the%20tour-7a3fd0?style=for-the-badge" alt="Take the tour"></a>
  <a href="https://github.com/alimul-avro/ByteOn-WinRust/releases/latest"><img src="https://img.shields.io/badge/Download%20for%20Windows-14132b?style=for-the-badge&logo=windows11&logoColor=white" alt="Download for Windows"></a>
  <a href="https://github.com/HuhDept/WinRust/pull/4361"><img src="https://img.shields.io/badge/WinRust%20mod%20store-14132b?style=for-the-badge" alt="WinRust mod store"></a>
</p>

<p align="center"><sub><b>8</b> readouts &nbsp;·&nbsp; <b>29</b> palettes &nbsp;·&nbsp; <b>16</b> tests &nbsp;·&nbsp; <b>Merged</b> in the mod store</sub></p>
<!-- header:end -->

This is the **WinRust mod** edition of [ByteOn-RS](https://github.com/alimul-avro/ByteOn-RS) and [ByteOn](https://github.com/alimul-avro/ByteOn). Everything is lightweight, off-thread sampled, sandboxed in Rhai (`permissions: system`), and customizable through WinRust's native **ByteOnStats-Settings** dialog or `byteon-stats.ini` — with zero background daemon overhead.

> **Zero-dependency standalone install:** Download **`ByteOn-WinRust-v2.2.0-win-x64.zip`** from [Releases](https://github.com/alimul-avro/ByteOn-WinRust/releases/latest), extract it, and double-click **`Install.bat`** — no Rust, Python, Git, or pre-installed WinRust required. See the full **[Independent Install Guide (`INSTALL.md`)](INSTALL.md)**.

| Resource | Link |
| --- | --- |
| **Independent Install Guide** | [`INSTALL.md`](INSTALL.md) (standalone ZIP, zero dependencies) |
| Mod source (`v2.0+`) | [`mods/byteon-stats.rhai`](mods/byteon-stats.rhai) |
| Ready-to-use presets | [`presets/gamer.ini`](presets/gamer.ini) · [`presets/laptop.ini`](presets/laptop.ini) · [`presets/minimal.ini`](presets/minimal.ini) |
| Install / pack / uninstall helpers | [`scripts/install_standalone.ps1`](scripts/install_standalone.ps1) · [`scripts/package_release.ps1`](scripts/package_release.ps1) · [`scripts/install.ps1`](scripts/install.ps1) · [`scripts/uninstall.ps1`](scripts/uninstall.ps1) |
| Interactive palette gallery | [`docs/palette-preview.html`](docs/palette-preview.html) · [`docs/palettes.svg`](docs/palettes.svg) |
| Troubleshooting &amp; security | [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md) · [`docs/SECURITY.md`](docs/SECURITY.md) · [`docs/CONTRIBUTING.md`](docs/CONTRIBUTING.md) |
| Goal &amp; handoff | [`docs/GOAL.md`](docs/GOAL.md) · [`NEXT_AGENT_README.md`](NEXT_AGENT_README.md) |
| Upstream WinRust mod store | [HuhDept/WinRust/mods](https://github.com/HuhDept/WinRust/tree/main/mods) ([Mod guide](https://github.com/HuhDept/WinRust/blob/main/mods/README.md)) |

---

<!-- tour:start (made from .github/website/tour.json and the release notes, so edit it there) -->
## Meet ByteOn-WinRust

This mod draws ByteOn’s readings directly on WinRust’s taskbar and in its Dynamic Island.

<table>
<tr>
<td width="33%" valign="top"><strong>Eight readouts</strong><br />CPU, RAM, GPU, VRAM, motherboard, system, network and battery.</td>
<td width="33%" valign="top"><strong>Heat and power</strong><br />Temperature and watts where the PC reports them.</td>
<td width="33%" valign="top"><strong>Where you want it</strong><br />Taskbar, small island and open island, set for each readout.</td>
</tr>
<tr>
<td width="33%" valign="top"><strong>Warns you in time</strong><br />Battery, heat and power alerts.</td>
<td width="33%" valign="top"><strong>Easy on laptops</strong><br />An eco mode that saves battery.</td>
<td width="33%" valign="top"><strong>Ready to use</strong><br />Three presets and 29 colour palettes.</td>
</tr>
</table>

## Guided tour

**[Take the interactive tour](https://alimul-avro.github.io/projects/byteon-winrust/)**, or see the steps here.

*Pictures: colour palettes.*

<table>
<tr>
<td width="50%" valign="top">
<a href="https://alimul-avro.github.io/projects/byteon-winrust/"><img src=".github/website/tour/1.webp" width="100%" alt="ByteOn-WinRust: Colours that follow the load" /></a>
<p><strong>Colours that follow the load.</strong> Readings move from green to red as your PC works harder.<br />
<strong>29 palettes.</strong> From traffic lights to Tokyo Night, including one that is safe for colour-blind users.</p>
</td>
<td width="50%"></td>
</tr>
</table>

**Five search commands.** Type these in WinRust’s search box.

```text
ByteOn: stats           all sensors, peaks and limits
ByteOn: copy markdown   copy a report
ByteOn: presets         gamer, laptop or minimal
ByteOn: reset net       clear network totals
ByteOn: reset peaks     clear the highest values
```
<!-- tour:end -->

## What it does (v2.0+)

- **8 selectable hardware pills** (individually toggleable; disabled pills do zero sensor polling):
  - **ByteOn CPU**: live 12-sample history graph (or ring/meter/text) + `%` + optional temperature (`°C`/`°F`), power (`W`), trend arrow (`↗`/`→`/`↘`), and `!` warning.
  - **ByteOn RAM**: ring gauge (or graph/meter/text) + `%` + `!` warning.
  - **ByteOn GPU**: live 12-sample GPU graph (or ring/meter/text) + `%` + optional temperature, power (`W`), idle auto-hide (`gpu_idle_hide`), and `!` warning.
  - **ByteOn VRAM**: ring gauge (or graph/meter/text) + `%` + independent `vram_warn_percent` threshold.
  - **ByteOn Motherboard**: motherboard telemetry pill with optional temperature (`show_mobo_temp`) and power (`show_mobo_power`).
  - **ByteOn System**: whole-system telemetry pill with optional aggregate temperature (`show_sys_temp`) and total power (`show_sys_power`).
  - **ByteOn Net**: live internet download/upload speed (`↓` / `↑`) in `auto`, `MB/s`, `Mb/s`, or `KB/s`, optional download graph (`net_graph`), idle auto-hide (`net_hide_idle`), and peak speed alert (`net_peak_alert_mbps`).
  - **ByteOn Battery**: battery gauge with charging bolt + `%` + `LOW` mark; hides automatically on desktops without a battery.
- **Dynamic usage-based colours &amp; 29 palettes**:
  - Shapes and labels shift smoothly (`color_smooth`) with live usage (green → yellow → orange → red for load; reversed for battery; speed-scaled for network traffic).
  - **29 palettes** built in: `traffic`, `cyber`, `ocean`, `pastel`, `sunset`, `nord`, `dracula`, `catppuccin`, `solarized`, `high_contrast`, `heat`, `colorblind`, `emerald`, `crimson`, `gruvbox`, `tokyo_night`, `rose_pine`, `monokai`, `one_dark`, `everforest`, `aura`, `synthwave`, `kanagawa`, `nightfox`, `ayu`, `horizon`, `material`, `mono`, and `custom` (6 hex slots + `custom_palette_csv`), plus per-stat fixed tint overrides (`cpu_tint`, `ram_tint`, `gpu_tint`, `vram_tint`).
- **Taskbar + Dynamic Island (minimized &amp; expanded) + Per-Widget Placement**:
  - Choose `view_mode` (`compact`, `icons`, or `full`) and route each of the 8 pills independently via `*_place` (`all`, `bar`, `mini`, `open`, `bar+mini`, `bar+open`, `island`).
  - Toggle **Show on Taskbar**, **Show in Dynamic Island (idle)**, and **Show in Dynamic Island (expanded)** right inside Mod Settings.
- **Lightweight native Mod Settings interface**:
  - Right-click the WinRust taskbar and pick **ByteOnStats-Settings** (or click the gear icon on **ByteOn Stats** in the WinRust Mod Store) to open the native Win32 dialog: placement toggles, global UI font, separate taskbar &amp; Dynamic Island font sizes, stat switches, palette preview dots, style/unit cyclers, numeric steppers, hex colour swatches, **Save &amp; Apply** with instant live reload, **Open INI**, and a direct **GitHub** link.
- **5 Search commands + scoped search**:
  - `ByteOn: stats` — live snapshot of all sensors, session peaks, active palette, and thresholds.
  - `ByteOn: copy markdown` — copies a formatted Markdown telemetry report to the clipboard.
  - `ByteOn: presets` — quick access to bundled preset profiles (`gamer`, `laptop`, `minimal`).
  - `ByteOn: reset net` / `ByteOn: reset peaks` — resets in-memory session network totals or peak highs.
  - Scoped `search q` (`byteon` or `stats`) — returns a one-click copyable summary row and a quick link to Windows Power &amp; battery settings.
- **Smart alerts &amp; laptop Eco mode**:
  - Instant **charger connected &amp; disconnected** notifications (`charge_notify`, with live `%` and battery ETA when unplugged).
  - Low (`battery_low`) and critical (`battery_critical`) battery alerts with 2% hysteresis to prevent jitter spam, plus optional `charge_limit_alert` and `eco_on_battery` mode.
  - Sustained high-load alerts (`sustained_warn_sec`), high temperature (`temp_warn_c`), and high power (`power_warn_w`) warnings.

---

## Color Palettes (29 total)

![ByteOn Stats Color Palettes](docs/palettes.svg)

---

## Quick Install &amp; Presets

### Option 1 — Standalone Release Bundle (Recommended — Zero Dependencies)

Download **`ByteOn-WinRust-v2.2.0-win-x64.zip`** from [GitHub Releases](https://github.com/alimul-avro/ByteOn-WinRust/releases/latest), extract it, and double-click **`Install.bat`** (no Rust, Python, Git, or Admin rights required).  
Already installed on a PC? Update to the latest release in one command (SHA-256 verified, keeps your settings):
```powershell
irm https://github.com/alimul-avro/ByteOn-WinRust/releases/latest/download/update.ps1 | iex
```
Full walkthrough: **[`INSTALL.md`](INSTALL.md)**.

### Option 2 — WinRust Mod Store (Existing WinRust Users)

Open WinRust search (`Alt+Space`), type `mods`, search for **ByteOn Stats**, and click **Install**.

### Option 3 — Local PowerShell install (Mod-Only)

```powershell
# Install mods/byteon-stats.rhai into %APPDATA%\WinRust\mods
.\scripts\install.ps1

# Optional: apply a preset (gamer, laptop, or minimal)
Copy-Item .\presets\gamer.ini "$env:APPDATA\WinRust\mods\settings\byteon-stats.ini"

# Uninstall cleanly
.\scripts\uninstall.ps1
```

| Preset | Designed for |
| --- | --- |
| [`presets/gamer.ini`](presets/gamer.ini) | CPU/GPU/VRAM load, temps, watts &amp; high-contrast live graphs |
| [`presets/laptop.ini`](presets/laptop.ini) | Compact battery-aware telemetry with Eco mode &amp; charge/low alerts |
| [`presets/minimal.ini`](presets/minimal.ini) | Ultra-clean taskbar icons with minimal width |

---

## Comparison

| Feature | ByteOn-WinRust | ByteOn-RS | WinRust built-in |
| --- | --- | --- | --- |
| Taskbar &amp; Dynamic Island (idle + open) | Yes | No | Partial |
| Dynamic RGB gradient colors (29 palettes) | Yes | Yes | No |
| Native `ByteOnStats-Settings` GUI | Yes | Separate app | Basic |
| 8 pills (CPU/RAM/GPU/VRAM/Mobo/Sys/Net/Bat) + °C/W | Yes | Yes | Partial |
| 5 search commands &amp; INI presets | Yes | No | No |
| Zero background process overhead | Yes (Rhai mod) | Standalone | Yes |

---

## Settings Reference

Open the WinRust Mod Store (`mods` in `Alt+Space`) and click the gear icon on **ByteOn Stats**, or edit `%APPDATA%\WinRust\mods\settings\byteon-stats.ini`:

| Group | Key(s) | Default / Options |
| --- | --- | --- |
| **Visibility &amp; Fonts** | `Show on Taskbar`, `Dynamic Island (idle/expanded)`, `Global UI font`, `Taskbar / Island font size (%)` | Independent WinRust topbar switches, font picker (`ui-font.txt`), `70–180%` font scaling |
| **Hardware Pills** | `show_cpu`, `show_ram`, `show_gpu`, `show_vram`, `show_mobo`, `show_sys`, `show_net`, `show_battery` | Toggle each pill independently (disabled pills do zero polling) |
| **Temps &amp; Power** | `show_{cpu,gpu,mobo,sys}_{temp,power}`, `temp_unit` (`C`/`F`) | Inline temperature and wattage telemetry |
| **Surface Routing** | `{cpu,ram,gpu,vram,mobo,sys,net,battery}_place` | `all`, `bar`, `mini`, `open`, `bar+mini`, `bar+open`, `island` |
| **Layout &amp; Styles** | `view_mode` (`compact`/`icons`/`full`), `compact_labels`, `{cpu,ram,gpu,vram}_style`, `battery_style`, `trend_window` | `graph`, `meter`, `ring`, `battery`, `text`; trend arrows (`2–6`) |
| **Palettes &amp; Tints** | `palette` (29 themes), `color_smooth`, `custom_palette_csv`, `color_{low,mid,high,crit,net,charge}`, `{cpu,ram,gpu,vram}_tint` | Smooth RGB interpolation or per-stat fixed `#RRGGBB` overrides |
| **Network** | `net_unit` (`auto`/`MB/s`/`Mb/s`/`KB/s`), `net_min_unit`, `net_hide_idle`, `net_show_zero`, `net_graph`, `net_high_mbps` | Full network speed formatting, graph &amp; idle hiding |
| **Alerts &amp; Eco** | `low_threshold`, `mid_threshold`, `warning_percent`, `gpu_warn_percent`, `vram_warn_percent`, `sustained_warn_sec`, `temp_warn_c`, `power_warn_w`, `battery_low`, `battery_critical`, `charge_limit_alert`, `battery_alert`, `charge_notify`, `net_peak_alert_mbps`, `eco_on_battery`, `gpu_idle_hide` | Configurable thresholds, charger plug/unplug alerts, hysteresis &amp; battery eco mode |

---

## Companion WinRust Changes (v2.0 PR)

To bring GPU, VRAM, internet speed, dynamic per-part colours, minimized Dynamic Island mod pills, and the native Mod Settings UI to every WinRust mod:

- `common/src/mods/parts.rs` &amp; `common/src/mods.rs`: backward-compatible `Styled` part colours (`cRRGGBB...` wire prefix + `parse_color`).
- `plugins/rust-search/src/script/{host,engine,widget}.rs` &amp; `script_host.rs`: off-thread cached `gpu()`, `vram()`, `net_down()`, `net_up()`, `charging()` under `permissions: system`, plus per-part and pill-level `color` support.
- `plugins/rust-search/src/mod_settings_win.rs` &amp; `store_win/wnd.rs`: lightweight native Win32 Mod Settings dialog parsing `// @setting` metadata + `.ini` values with instant `Save & Apply`.
- `plugins/topbar/src/widgets.rs`, `widgets/draw.rs`, `bar_state.rs`, `settings/{rows_extra,reset}.rs`, `island/{mod,layout,tick,feed,draw}.rs`: coloured drawn widget rendering + minimized (`Compact`) Dynamic Island mod widget display + "Show mod widgets in minimized island" toggle.

---

## Repository Layout

```text
INSTALL.md                          independent zero-dependency install guide
mods/byteon-stats.rhai              the WinRust mod (v2.0+, 8 pills, 29 palettes)
presets/{gamer,laptop,minimal}.ini  ready-to-use configuration presets
scripts/install_standalone.ps1      standalone per-user installer (bundled as Install.ps1)
scripts/uninstall_standalone.ps1    standalone uninstaller (bundled as Uninstall.ps1)
scripts/package_release.ps1         builds shareable ByteOn-WinRust-v*-win-x64.zip
scripts/install.ps1                 mod-only install into %APPDATA%\WinRust\mods
scripts/uninstall.ps1               mod-only removal helper
scripts/check_mod.py                static checks (header, permissions, limits, sandbox-safe calls)
scripts/test_check_mod.py           unit tests for scripts/check_mod.py (16 tests)
scripts/check_links.py              verifies all relative Markdown links resolve
scripts/check_repo_hygiene.py       verifies LF line endings and no UTF-8 BOM
scripts/check_live.ps1              local Windows smoke-check helper
scripts/generate_palette_card.py    generates docs/palettes.svg
docs/palettes.svg                   29-palette visual swatch card
docs/palette-preview.html           interactive browser palette previewer
docs/{TROUBLESHOOTING,SECURITY,CONTRIBUTING}.md
docs/GOAL.md                        v2.0 goal, success criteria and status
docs/IMPROVEMENT_PLAN_*.md          phased 100-improvement roadmaps
.github/workflows/{ci,release}.yml  CI checks and automated release workflow
CHANGELOG.md                        release notes
```

## License

MIT. See [LICENSE](LICENSE). The mod file is contributed to WinRust under its MIT OR Apache-2.0 license.
