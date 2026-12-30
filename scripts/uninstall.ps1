param(
    [switch]$RemoveSettings
)

$ErrorActionPreference = "Stop"
$ModsDir = Join-Path $env:APPDATA "WinRust\mods"
$ModFile = Join-Path $ModsDir "byteon-stats.rhai"
if (Test-Path $ModFile) {
    Remove-Item $ModFile -Force
    Write-Host "Removed $ModFile"
}
if ($RemoveSettings) {
    $Ini = Join-Path $ModsDir "settings\byteon-stats.ini"
    if (Test-Path $Ini) {
        Remove-Item $Ini -Force
        Write-Host "Removed $Ini"
    }
}
Write-Host "Done."
