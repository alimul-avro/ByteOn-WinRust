<#
.SYNOPSIS
    Installs (or reverts) locally built WinRust v2.0 topbar.exe & rs-launcher.exe with automatic backup and verification.
.DESCRIPTION
    Run in an Administrator PowerShell (or via UAC):
        .\scripts\install_winrust_dev.ps1
    To revert to the original v0.9.1 binaries:
        .\scripts\install_winrust_dev.ps1 -Revert
#>
param(
    [switch]$Revert,
    [string]$WinRustRepo = "D:\Projects\WinRust"
)

$ErrorActionPreference = "Stop"
$LogFile = Join-Path $env:TEMP "winrust_install_dev.log"
Start-Transcript -Path $LogFile -Force | Out-Null

function Replace-Binary {
    param([string]$Src, [string]$Dst, [string]$Bak)
    if (-not (Test-Path $Src)) { throw "Source binary not found: $Src" }
    if ($Bak -and (-not (Test-Path $Bak)) -and (Test-Path $Dst)) {
        Copy-Item $Dst $Bak -Force
        Write-Host "Backed up $Bak"
    }
    $prev = "$Dst.prev"
    if (Test-Path $prev) { Remove-Item $prev -Force -ErrorAction SilentlyContinue }
    if (Test-Path $Dst) {
        try {
            Move-Item $Dst $prev -Force
        } catch {
            Write-Host "Move failed ($($_.Exception.Message)), retrying after short wait..."
            Start-Sleep -Seconds 1
            Move-Item $Dst $prev -Force
        }
    }
    Copy-Item $Src $Dst -Force
    $srcLen = (Get-Item $Src).Length
    $dstLen = (Get-Item $Dst).Length
    if ($srcLen -ne $dstLen) {
        throw "Size mismatch for $Dst (expected $srcLen, got $dstLen)"
    }
    Write-Host "Verified $Dst ($dstLen bytes)"
    if (Test-Path $prev) { Remove-Item $prev -Force -ErrorAction SilentlyContinue }
}

try {
    $TopbarDst   = "C:\Program Files\topbar\topbar.exe"
    $TopbarBak   = "C:\Program Files\topbar\topbar.v091.bak"
    $LauncherDst = "C:\Program Files\rs-search\rs-launcher.exe"
    $LauncherBak = "C:\Program Files\rs-search\rs-launcher.v091.bak"

    $TopbarSrc   = Join-Path $WinRustRepo "target\debug\topbar.exe"
    $LauncherSrc = Join-Path $WinRustRepo "plugins\rust-search\target\debug\rs-launcher.exe"

    Write-Host "Stopping topbar and rs-launcher..."
    Stop-Process -Name topbar, rs-launcher -Force -ErrorAction SilentlyContinue
    for ($i = 0; $i -lt 10; $i++) {
        if (-not (Get-Process -Name topbar, rs-launcher -ErrorAction SilentlyContinue)) { break }
        Start-Sleep -Milliseconds 300
    }

    if ($Revert) {
        if (Test-Path $TopbarBak)   { Replace-Binary -Src $TopbarBak -Dst $TopbarDst -Bak "" }
        if (Test-Path $LauncherBak) { Replace-Binary -Src $LauncherBak -Dst $LauncherDst -Bak "" }
    } else {
        Replace-Binary -Src $TopbarSrc -Dst $TopbarDst -Bak $TopbarBak
        Replace-Binary -Src $LauncherSrc -Dst $LauncherDst -Bak $LauncherBak
    }

    Write-Host "Starting topbar..."
    Start-Process -FilePath $TopbarDst
    Start-Sleep -Seconds 1
    Write-Host "Starting rs-launcher with normal rights via explorer.exe..."
    explorer.exe $LauncherDst
    Start-Sleep -Seconds 2
    Get-Process -Name topbar, rs-launcher -ErrorAction SilentlyContinue | Select-Object ProcessName, Id, StartTime | Format-Table -AutoSize
    Write-Host "SUCCESS!"
} finally {
    Stop-Transcript | Out-Null
}
