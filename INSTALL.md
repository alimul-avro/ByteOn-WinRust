# Independent Install Guide — ByteOn-WinRust

Run **ByteOn-WinRust** on **any Windows 10/11 (x64) PC** with **zero dependencies** — no Rust, no Python, no Git, no pre-installed WinRust, and no Administrator rights required.

---

## Option 1: Standalone Release Bundle (Recommended — Zero Dependencies)

1. **Download the latest release ZIP** from GitHub Releases:
   `https://github.com/alimul-avro/ByteOn-WinRust/releases/latest`
   Download **`ByteOn-WinRust-v2.2.0-win-x64.zip`**.
2. **Extract the ZIP** to any folder (for example, `Downloads\ByteOn-WinRust`).
3. **Run the installer**:
   - **Double-click `Install.bat`**, *or*
   - Run in PowerShell:
     ```powershell
     powershell -ExecutionPolicy Bypass -File .\Install.ps1
     ```
   - Optional flags:
     ```powershell
     # Apply a preset immediately (gamer, laptop, or minimal)
     powershell -ExecutionPolicy Bypass -File .\Install.ps1 -Preset gamer

     # Start ByteOn-WinRust automatically when you sign in to Windows
     powershell -ExecutionPolicy Bypass -File .\Install.ps1 -Autostart

     # Back up any existing byteon-stats.rhai / byteon-stats.ini first
     powershell -ExecutionPolicy Bypass -File .\Install.ps1 -Backup
     ```
4. **Done!** The installer:
   - Installs `topbar.exe` and `rs-launcher.exe` to `%LOCALAPPDATA%\ByteOn-WinRust\bin\` (per-user, no UAC prompt needed).
   - Installs `byteon-stats.rhai` to `%APPDATA%\WinRust\mods\`.
   - Creates **ByteOn-WinRust** and **ByteOnStats Settings** shortcuts on your Desktop and Start Menu.
   - Starts both processes immediately.

### Verify checksums (optional)

```powershell
Get-Content .\SHA256SUMS.txt
Get-FileHash .\bin\topbar.exe, .\bin\rs-launcher.exe, .\mods\byteon-stats.rhai -Algorithm SHA256
```

### If Windows SmartScreen appears

Because the release binaries are unsigned open-source builds, Windows may display *"Windows protected your PC"* on first run. Click **More info → Run anyway** (only if downloaded from the official GitHub Releases page above and hashes match `SHA256SUMS.txt`).

### If a fresh PC reports `VCRUNTIME140.dll was not found`

Most Windows 10/11 PCs already include it. On a brand-new minimal Windows install, install Microsoft's official [Visual C++ Redistributable (x64)](https://aka.ms/vs/17/release/vc_redist.x64.exe) once.

---

## Option 2: Mod-Only Install (If You Already Have WinRust Installed)

1. Open WinRust search (`Alt+Space`), type `mods`, search for **ByteOn Stats**, and click **Install** — *or*
2. Run:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
   ```
   *(Optionally pass `-Preset gamer`, `-Preset laptop`, or `-Preset minimal`.)*

> **Note:** Older stock WinRust builds do not include the extended GPU/VRAM/Temp/Power telemetry APIs or `ByteOnStats Settings`. Use **Option 1** above for the full experience.

---

## Option 3: Build from Source (Developers)

1. Install Rust (`https://rustup.rs`) and clone both repositories:
   ```powershell
   git clone https://github.com/alimul-avro/ByteOn-WinRust.git
   git clone -b byteon-v2-stats-colors-island https://github.com/alimul-avro/WinRust.git
   ```
2. Build release binaries:
   ```powershell
   cargo build --release --manifest-path .\WinRust\plugins\topbar\Cargo.toml
   cargo build --release --manifest-path .\WinRust\plugins\rust-search\Cargo.toml --bin rs-launcher
   ```
3. Package the shareable ZIP:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\ByteOn-WinRust\scripts\package_release.ps1 -Version 2.2.0 -WinRustRepo .\WinRust
   ```

---

## Updating Existing PCs

On any PC that already has ByteOn-WinRust installed, double-click **`Update.bat`** from the bundle or run:

```powershell
irm https://github.com/alimul-avro/ByteOn-WinRust/releases/latest/download/update.ps1 | iex
```

The updater downloads the latest GitHub Release, verifies `SHA256SUMS.txt`, validates the mod with `rs-launcher --check`, updates in place, and keeps your `byteon-stats.ini` settings intact.

---

## Quick Start After Installing

- **Open Settings:** Right-click the WinRust taskbar → **`ByteOnStats Settings`**, or double-click the **ByteOnStats Settings** Desktop shortcut.
- **Customize everything live:**
  - Toggle **CPU, RAM, GPU, VRAM, Motherboard, Whole System, Internet Speed, Battery**, plus individual **temperature** and **power** switches.
  - Route each pill independently to the **Taskbar**, **Dynamic Island (idle)**, or **Dynamic Island (expanded)**.
  - Pick any of the **29 color palettes**, toggle **smooth RGB gradients**, or customize exact hex colors.
  - Change the **Global UI font**, **Taskbar font size (%)**, and **Dynamic Island font size (%)**.
- **Search commands (`Alt+Space`):**
  - `ByteOn: stats` — full live readout (GB RAM/VRAM, GPU name, temps, watts, disk, NIC, uptime)
  - `ByteOn: copy markdown` — copies a Markdown telemetry table
  - `ByteOn: presets` — lists built-in presets
  - `ByteOn: reset net` / `ByteOn: reset peaks` — clears session network or peak highs
- **Optional — Full Temperature Sensors on Laptops:**
  - Power draw (W) works out of the box via Windows RAPL Energy Meter counters.
  - If your laptop's BIOS/ACPI hides CPU/Motherboard temperature zones from Windows, run **HWiNFO64** with *Shared Memory Support* enabled — ByteOn-WinRust automatically reads live CPU, GPU, Motherboard, VRM, and System temperatures from it (read-only, no extra config needed).

---

## Uninstall

- **Double-click `Uninstall.bat`**, *or*
- Run in PowerShell:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\Uninstall.ps1
  ```
  Pass `-RemoveSettings` to also delete `%APPDATA%\WinRust\mods\settings\byteon-stats.ini`.
  If an older installation existed in `C:\Program Files\topbar`, it is left untouched.

---

## Troubleshooting

- **Taskbar or pills not visible:** Run the **ByteOn-WinRust** Desktop shortcut, then open **ByteOnStats Settings** and confirm **Show on Taskbar** is turned ON.
- **Runtime log check:** Check `%LOCALAPPDATA%\WinRust\mods\byteon-stats.log` (should be empty / `0 bytes`).
- More help: [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md).
