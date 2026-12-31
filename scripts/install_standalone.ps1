param(
    [ValidateSet("", "gamer", "minimal", "laptop")]
    [string]$Preset = "",
    [switch]$Autostart,
    [switch]$Backup,
    [switch]$NoLaunch,
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA "ByteOn-WinRust")
)

$ErrorActionPreference = "Stop"
$BundleRoot = $PSScriptRoot
$BinSrc = Join-Path $BundleRoot "bin"
$TopbarSrc = Join-Path $BinSrc "topbar.exe"
$LauncherSrc = Join-Path $BinSrc "rs-launcher.exe"
$ModSrc = Join-Path $BundleRoot "mods\byteon-stats.rhai"

if (-not (Test-Path $TopbarSrc)) { throw "Missing $TopbarSrc (run from an extracted ByteOn-WinRust release bundle)." }
if (-not (Test-Path $LauncherSrc)) { throw "Missing $LauncherSrc (run from an extracted ByteOn-WinRust release bundle)." }
if (-not (Test-Path $ModSrc)) { throw "Missing $ModSrc." }

$BinDst = Join-Path $InstallDir "bin"
$TopbarDst = Join-Path $BinDst "topbar.exe"
$LauncherDst = Join-Path $BinDst "rs-launcher.exe"
$ModsDir = Join-Path $env:APPDATA "WinRust\mods"
$SettingsDir = Join-Path $ModsDir "settings"

Write-Host "Stopping any running topbar / rs-launcher..."
Stop-Process -Name topbar, rs-launcher -Force -ErrorAction SilentlyContinue
for ($i = 0; $i -lt 10; $i++) {
    if (-not (Get-Process -Name topbar, rs-launcher -ErrorAction SilentlyContinue)) { break }
    Start-Sleep -Milliseconds 300
}

New-Item -ItemType Directory -Force -Path $BinDst, $ModsDir, $SettingsDir | Out-Null

# Copy standalone binaries
Copy-Item $TopbarSrc $TopbarDst -Force
Copy-Item $LauncherSrc $LauncherDst -Force
Write-Host "Installed binaries to $BinDst"

# Copy mod (with optional backup)
$ModDst = Join-Path $ModsDir "byteon-stats.rhai"
if ($Backup -and (Test-Path $ModDst)) {
    Copy-Item $ModDst "$ModDst.bak" -Force
    Write-Host "Backed up existing mod to $ModDst.bak"
}
Copy-Item $ModSrc $ModDst -Force
Write-Host "Installed mod to $ModDst"

# Copy presets for reference
$PresetsSrc = Join-Path $BundleRoot "presets"
if (Test-Path $PresetsSrc) {
    $PresetsDst = Join-Path $InstallDir "presets"
    New-Item -ItemType Directory -Force -Path $PresetsDst | Out-Null
    Copy-Item (Join-Path $PresetsSrc "*.ini") $PresetsDst -Force
}

if ($Preset -ne "") {
    $PSrc = Join-Path $BundleRoot "presets\$Preset.ini"
    $PDst = Join-Path $SettingsDir "byteon-stats.ini"
    if (-not (Test-Path $PSrc)) { throw "Preset not found: $PSrc" }
    if ($Backup -and (Test-Path $PDst)) { Copy-Item $PDst "$PDst.bak" -Force }
    Copy-Item $PSrc $PDst -Force
    Write-Host "Applied preset '$Preset' to $PDst"
}

# Create Desktop & Start Menu shortcuts (per-user, no admin required)
$Wsh = New-Object -ComObject WScript.Shell
$Desktop = [Environment]::GetFolderPath("Desktop")
$StartMenu = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\ByteOn-WinRust"
New-Item -ItemType Directory -Force -Path $StartMenu | Out-Null

function New-Shortcut {
    param([string]$Path, [string]$Target, [string]$Arguments, [string]$WorkDir, [string]$Desc)
    $sc = $Wsh.CreateShortcut($Path)
    $sc.TargetPath = $Target
    if ($Arguments) { $sc.Arguments = $Arguments }
    $sc.WorkingDirectory = $WorkDir
    $sc.Description = $Desc
    $sc.Save()
}

# Helper launcher script so one shortcut starts both topbar and rs-launcher cleanly
$StartScript = Join-Path $InstallDir "Start-ByteOn.ps1"
$StartBody = @"
Start-Process -FilePath '$TopbarDst'
Start-Sleep -Milliseconds 700
explorer.exe '$LauncherDst'
"@
[System.IO.File]::WriteAllText($StartScript, ($StartBody -replace "`r`n", "`n"), (New-Object System.Text.UTF8Encoding($false)))

$PsExe = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$LaunchArgs = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$StartScript`""

New-Shortcut -Path (Join-Path $Desktop "ByteOn-WinRust.lnk") -Target $PsExe -Arguments $LaunchArgs -WorkDir $InstallDir -Desc "Start ByteOn-WinRust taskbar and stats"
New-Shortcut -Path (Join-Path $Desktop "ByteOnStats Settings.lnk") -Target $LauncherDst -Arguments "--mod-settings byteon-stats.rhai" -WorkDir $BinDst -Desc "Open ByteOnStats Settings"
New-Shortcut -Path (Join-Path $StartMenu "ByteOn-WinRust.lnk") -Target $PsExe -Arguments $LaunchArgs -WorkDir $InstallDir -Desc "Start ByteOn-WinRust taskbar and stats"
New-Shortcut -Path (Join-Path $StartMenu "ByteOnStats Settings.lnk") -Target $LauncherDst -Arguments "--mod-settings byteon-stats.rhai" -WorkDir $BinDst -Desc "Open ByteOnStats Settings"

if ($Autostart) {
    $StartupDir = [Environment]::GetFolderPath("Startup")
    New-Shortcut -Path (Join-Path $StartupDir "ByteOn-WinRust.lnk") -Target $PsExe -Arguments $LaunchArgs -WorkDir $InstallDir -Desc "Start ByteOn-WinRust at logon"
    Write-Host "Enabled autostart at Windows sign-in."
}

if (-not $NoLaunch) {
    Write-Host "Starting ByteOn-WinRust..."
    Start-Process -FilePath $TopbarDst
    Start-Sleep -Milliseconds 700
    explorer.exe $LauncherDst
    Start-Sleep -Seconds 2
    Get-Process -Name topbar, rs-launcher -ErrorAction SilentlyContinue | Select-Object ProcessName, Id | Format-Table -AutoSize
}

Write-Host ""
Write-Host "ByteOn-WinRust installed successfully!"
Write-Host "Right-click the taskbar -> 'ByteOnStats Settings' (or use the Desktop shortcut) to customize."
