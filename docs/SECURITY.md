# Security

- **Minimal permissions**: `mods/byteon-stats.rhai` requests only `permissions: system` (read-only CPU, RAM, GPU, VRAM, network rate, and battery status).
- **Zero network / shell / file access**: the mod never makes HTTP requests, spawns processes, or touches arbitrary user files.
- **Settings isolation**: user preferences are stored solely in `%APPDATA%\WinRust\mods\settings\byteon-stats.ini`.
- **Integrity verification**: every standalone release includes `SHA256SUMS.txt`, and `Install.ps1` verifies `bin/topbar.exe`, `bin/rs-launcher.exe`, and `mods/byteon-stats.rhai` against `SHA256SUMS.txt` before installing. You can also verify the mod locally with `python scripts/check_mod.py --json`.
- **Clean, AV-friendly installer**: `Install.ps1` never creates hidden PowerShell (`-WindowStyle Hidden -ExecutionPolicy Bypass`) persistence shortcuts or `explorer.exe` proxy launchers; `-Autostart` creates direct shortcuts to `topbar.exe` and `rs-launcher.exe`.
- **Unsigned binaries & SmartScreen / Defender false positives**:
  - ByteOn-WinRust standalone bundles only ship `topbar.exe`, `rs-launcher.exe`, and `byteon-stats.rhai` (they do **not** ship `rs-shell.exe` / `rs-overlay`).
  - Because open-source release binaries are currently unsigned, Windows SmartScreen or Defender heuristics may occasionally warn on first run. Always verify `SHA256SUMS.txt` first, and for maintainers releasing new builds:
    1. Submit new release binaries (`topbar.exe`, `rs-launcher.exe`) once to Microsoft Security Intelligence (`https://www.microsoft.com/en-us/wdsi/filesubmission`) as false positives so Microsoft whitelists the exact SHA-256 globally across Windows PCs.
    2. For permanent zero-warning installs on every PC, sign release binaries with Authenticode (e.g., [SignPath.io](https://signpath.io) free open-source code signing or Microsoft Trusted Signing).
- **Reporting**: open a private GitHub security advisory or issue on [ByteOn-WinRust](https://github.com/alimul-avro/ByteOn-WinRust).
