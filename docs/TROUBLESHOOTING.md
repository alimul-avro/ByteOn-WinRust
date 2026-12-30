# Troubleshooting

## Taskbar shows old `Mod settings` text or toggles don't apply
`topbar.exe` runs from `C:\Program Files\topbar\topbar.exe`. After a rebuild:
1. Open **ByteOnStats Settings** (via the Mod Store gear icon or taskbar right-click).
2. Click **`Install Update`** at the top row (this runs `scripts/install_winrust_dev.ps1` with a standard Windows UAC prompt).
3. Or run manually in **Terminal (Admin)**:
   ```powershell
   powershell -ExecutionPolicy Bypass -File D:\Projects\ByteOn-WinRust\scripts\install_winrust_dev.ps1
   ```
   Pass `-Revert` to restore stock WinRust binaries.

## Pills are missing completely
`rs-launcher.exe` MUST run **without** Administrator elevation (`load_mods` skips mods when elevated). Relaunch it normally or via `explorer.exe`.

## VRAM shows `0%` on a hybrid laptop
On Optimus/hybrid laptops, WinRust prefers the dedicated GPU (NVIDIA/AMD). When the dGPU is idle/sleeping, `0%` is accurate.

## Check mod runtime errors
Inspect `%APPDATA%\WinRust\mods\logs\byteon-stats.log`. Healthy runs keep this file at `0` bytes.

## Reset all settings
Click **`Reset`** in the **ByteOnStats Settings** footer, or delete `%APPDATA%\WinRust\mods\settings\byteon-stats.ini`.
