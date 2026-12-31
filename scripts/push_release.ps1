<#
.SYNOPSIS
    Manually publishes a new ByteOn-WinRust release so every PC receives the update
    in both the WinRust Mod Store and ByteOnStats Settings.
.EXAMPLE
    .\scripts\push_release.ps1 -Version 2.4.2 -Message "Add new telemetry tweaks"
#>
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^\d+\.\d+\.\d+$')]
    [string]$Version,
    [string]$Message = "Release v$Version",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$ModFile = Join-Path $RepoRoot "mods\byteon-stats.rhai"
$Tag = "v$Version"

Write-Host "Preparing ByteOn-WinRust $Tag..."

# 1. Update // version: header in mods/byteon-stats.rhai (preserving LF without BOM)
$raw = [System.IO.File]::ReadAllText($ModFile) -replace "`r`n", "`n"
$em = [char]0x2014
$updated = [regex]::Replace($raw, '(?m)^// version: .*$', "// version: $Version")
$updated = [regex]::Replace($updated, "(?m)^// ByteOn Stats v\d+\.\d+\.\d+ $em", "// ByteOn Stats v$Version $em")
[System.IO.File]::WriteAllText($ModFile, $updated, (New-Object System.Text.UTF8Encoding($false)))

# 2. Validate with installed rs-launcher.exe if present
$Launcher = @("C:\Program Files\rs-search\rs-launcher.exe", (Join-Path $env:LOCALAPPDATA "ByteOn-WinRust\bin\rs-launcher.exe")) |
    Where-Object { Test-Path $_ } | Select-Object -First 1
if ($Launcher) {
    $out = (& $Launcher --check $ModFile 2>&1 | Out-String)
    Write-Host $out.Trim()
    if ($LASTEXITCODE -ne 0) { throw "rs-launcher --check failed!" }
}

if ($DryRun) {
    Write-Host "DryRun complete - no git commit/tag/push performed."
    return
}

# 3. Commit, tag, and push (triggers GitHub Actions to build standalone ZIP + Release)
git -C $RepoRoot add -A
git -C $RepoRoot commit -m "release($Tag): $Message"
git -C $RepoRoot tag -a $Tag -m "ByteOn-WinRust ${Tag}: $Message"
git -C $RepoRoot push origin main $Tag

Write-Host ""
Write-Host "Pushed $Tag to GitHub!"
Write-Host "GitHub Actions is now building ByteOn-WinRust-$Tag-win-x64.zip and publishing the release."
Write-Host "Once Actions finishes (~3-5 min), all PCs will see $Tag in both the Mod Store and ByteOnStats Settings."
