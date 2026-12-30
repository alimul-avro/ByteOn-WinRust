param(
    [switch]$Backup,
    [ValidateSet("", "gamer", "minimal", "laptop")]
    [string]$Preset = ""
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$ModsDir = Join-Path $env:APPDATA "WinRust\mods"
$SettingsDir = Join-Path $ModsDir "settings"
New-Item -ItemType Directory -Force -Path $ModsDir, $SettingsDir | Out-Null

$Src = Join-Path $RepoRoot "mods\byteon-stats.rhai"
$Dst = Join-Path $ModsDir "byteon-stats.rhai"
if ($Backup -and (Test-Path $Dst)) {
    Copy-Item $Dst "$Dst.bak" -Force
    Write-Host "Backed up existing mod to $Dst.bak"
}
Copy-Item $Src $Dst -Force
Write-Host "Installed byteon-stats.rhai to $Dst"

if ($Preset -ne "") {
    $PSrc = Join-Path $RepoRoot "presets\$Preset.ini"
    $PDst = Join-Path $SettingsDir "byteon-stats.ini"
    if ($Backup -and (Test-Path $PDst)) {
        Copy-Item $PDst "$PDst.bak" -Force
    }
    Copy-Item $PSrc $PDst -Force
    Write-Host "Applied preset '$Preset' to $PDst"
}
