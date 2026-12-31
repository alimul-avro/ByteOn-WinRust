param(
    [switch]$RemoveSettings,
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA "ByteOn-WinRust")
)

$ErrorActionPreference = "Stop"

Write-Host "Stopping topbar / rs-launcher..."
Stop-Process -Name topbar, rs-launcher -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500

if (Test-Path $InstallDir) {
    Remove-Item $InstallDir -Recurse -Force
    Write-Host "Removed $InstallDir"
}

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

$Desktop = [Environment]::GetFolderPath("Desktop")
$StartMenu = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\ByteOn-WinRust"
$Startup = [Environment]::GetFolderPath("Startup")
foreach ($p in @(
    (Join-Path $Desktop "ByteOn-WinRust.lnk"),
    (Join-Path $Desktop "ByteOnStats Settings.lnk"),
    (Join-Path $Startup "ByteOn-WinRust.lnk"),
    (Join-Path $Startup "ByteOn-WinRust Topbar.lnk"),
    (Join-Path $Startup "ByteOn-WinRust Launcher.lnk")
)) {
    if (Test-Path $p) {
        Remove-Item $p -Force
        Write-Host "Removed shortcut $p"
    }
}
if (Test-Path $StartMenu) {
    Remove-Item $StartMenu -Recurse -Force
    Write-Host "Removed Start Menu folder $StartMenu"
}

Write-Host "ByteOn-WinRust uninstalled cleanly."
