# Security

- **Minimal permissions**: `mods/byteon-stats.rhai` requests only `permissions: system` (read-only CPU, RAM, GPU, VRAM, network rate, and battery status).
- **Zero network / shell / file access**: the mod never makes HTTP requests, spawns processes, or touches arbitrary user files.
- **Settings isolation**: user preferences are stored solely in `%APPDATA%\WinRust\mods\settings\byteon-stats.ini`.
- **Integrity**: verify builds with `python scripts/check_mod.py --json` (emits SHA-256) and WinRust moderator signing (`mods/verified.txt`).
- **Reporting**: open a private GitHub security advisory or issue on [ByteOn-WinRust](https://github.com/alimul-avro/ByteOn-WinRust).
