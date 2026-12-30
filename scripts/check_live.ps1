<#
.SYNOPSIS
    Live verification helper for ByteOn-WinRust on a Windows PC with WinRust installed.
.DESCRIPTION
    1. Runs scripts/check_mod.py and unit tests.
    2. Runs WinRust's rs-launcher.exe --check on mods/byteon-stats.rhai.
    3. Compares repo mods/byteon-stats.rhai with %APPDATA%\WinRust\mods\byteon-stats.rhai.
    4. Checks %APPDATA%\WinRust\mods\logs\byteon-stats.log for runtime errors.
    5. Samples %LOCALAPPDATA%\WinRust\widgets.txt twice (3 s apart) to confirm live updates.
#>
param(
    [switch]$Sync,
    [switch]$CheckColors
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$RepoMod = Join-Path $RepoRoot "mods\byteon-stats.rhai"
$InstalledMod = Join-Path $env:APPDATA "WinRust\mods\byteon-stats.rhai"
$ModLog = Join-Path $env:APPDATA "WinRust\mods\logs\byteon-stats.log"
$WidgetsFile = Join-Path $env:LOCALAPPDATA "WinRust\widgets.txt"
$Launcher = "C:\Program Files\rs-search\rs-launcher.exe"

Write-Host "=== 1. Static checks & unit tests ==="
python (Join-Path $RepoRoot "scripts\check_mod.py")
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
python -m unittest discover -s (Join-Path $RepoRoot "scripts") -p "test_*.py" -v
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if ($Sync) {
    Write-Host "`n=== Syncing repo mod to $InstalledMod ==="
    New-Item -ItemType Directory -Force -Path (Split-Path $InstalledMod) | Out-Null
    Copy-Item -Path $RepoMod -Destination $InstalledMod -Force
}

Write-Host "`n=== 2. WinRust rs-launcher --check ==="
if (Test-Path $Launcher) {
    & $Launcher --check $RepoMod | Out-Host
} else {
    Write-Warning "rs-launcher.exe not found at $Launcher"
}

Write-Host "`n=== 3. Repo vs installed mod ==="
if (Test-Path $InstalledMod) {
    $a = [System.IO.File]::ReadAllBytes($RepoMod)
    $b = [System.IO.File]::ReadAllBytes($InstalledMod)
    $same = ($a.Length -eq $b.Length) -and (-not (Compare-Object $a $b))
    Write-Host "Installed: $InstalledMod (matches repo: $same)"
} else {
    Write-Warning "Mod is not installed at $InstalledMod (pass -Sync to copy)"
}

Write-Host "`n=== 4. Runtime log check ==="
if (Test-Path $ModLog) {
    $len = (Get-Item $ModLog).Length
    Write-Host "Log size: $len bytes"
    if ($len -gt 0) {
        Get-Content $ModLog -Tail 20 | Out-Host
    }
} else {
    Write-Host "Log file not created yet (clean)."
}

Write-Host "`n=== 5. Live widgets.txt check (0s and 3s) ==="
if (Test-Path $WidgetsFile) {
    $t0 = Get-Content $WidgetsFile -Raw
    Write-Host "t=0s:`n$t0"
    Start-Sleep -Seconds 3
    $t3 = Get-Content $WidgetsFile -Raw
    Write-Host "t=3s:`n$t3"
    Write-Host "Changed across 3s: $($t0 -ne $t3)"
    $hasColor = $t3.Contains(([char]1) + "c")
    Write-Host "Coloured drawn tokens present: $hasColor"
    if ($CheckColors -and -not $hasColor) {
        Write-Error "Expected coloured drawn tokens (\x01c) in live widgets.txt"
        exit 1
    }
} else {
    Write-Warning "widgets.txt not found at $WidgetsFile"
    if ($CheckColors) { exit 1 }
}
