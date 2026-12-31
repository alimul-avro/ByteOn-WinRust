<#
.SYNOPSIS
    Safely updates ByteOn-WinRust on any Windows PC from the latest GitHub Release.
.DESCRIPTION
    Downloads the latest release metadata from alimul-avro/ByteOn-WinRust, verifies
    SHA-256 checksums against SHA256SUMS.txt, and updates byteon-stats.rhai (plus
    standalone binaries if a newer release ZIP is available) while keeping your
    existing byteon-stats.ini settings intact.
.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\update.ps1
#>
param(
    [string]$Repo = "alimul-avro/ByteOn-WinRust",
    [switch]$ModOnly,
    [switch]$Force,
    [switch]$Silent
)

function Send-IslandUpdateNotice([string]$Msg, [string]$Icon = "charging", [string]$Accent = "34C759") {
    try {
        $dir = Join-Path $env:LOCALAPPDATA "WinRust"
        if (Test-Path $dir) {
            $seq = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
            [System.IO.File]::WriteAllText((Join-Path $dir "island-alert.txt"), "$seq`t$Icon`t$Accent`t-1`t3800`t$Msg`n", (New-Object System.Text.UTF8Encoding($false)))
        }
    } catch {}
}

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$InstallBase = Join-Path $env:LOCALAPPDATA "ByteOn-WinRust"
New-Item -ItemType Directory -Force -Path $InstallBase | Out-Null
$LogFile = Join-Path $InstallBase "update.log"
try { Start-Transcript -Path $LogFile -Force | Out-Null } catch {}

$TempDir = Join-Path $env:TEMP ("byteon-update-" + [guid]::NewGuid().ToString("N").Substring(0, 8))

try {
    $ApiUrl = "https://api.github.com/repos/$Repo/releases/latest"
    Write-Host "Checking latest release from $Repo..."
    $Tag = $null
    $Assets = @{}

    try {
        $Release = Invoke-RestMethod -Uri $ApiUrl -Headers @{ "User-Agent" = "ByteOn-WinRust-Updater" } -TimeoutSec 20
        $Tag = $Release.tag_name
        foreach ($a in $Release.assets) {
            $Assets[$a.name] = $a.browser_download_url
        }
    } catch {
        # Fallback when GitHub API rate-limits shared IPs: resolve latest tag via releases/latest redirect
        Write-Host "GitHub API unavailable ($($_.Exception.Message)); resolving latest release via web redirect..."
        $req = [System.Net.HttpWebRequest]::Create("https://github.com/$Repo/releases/latest")
        $req.UserAgent = "ByteOn-WinRust-Updater"
        $req.AllowAutoRedirect = $false
        $req.Timeout = 20000
        $resp = $req.GetResponse()
        try {
            $loc = $resp.Headers["Location"]
            if ($loc -match '/releases/tag/([^/?#]+)$') {
                $Tag = $Matches[1]
            }
        } finally {
            $resp.Close()
        }
        if (-not $Tag) { throw "Could not resolve latest release tag for $Repo." }
        $Base = "https://github.com/$Repo/releases/download/$Tag"
        $Ver = $Tag.TrimStart('v')
        $ZipName = "ByteOn-WinRust-v$Ver-win-x64.zip"
        $Assets["SHA256SUMS.txt"] = "$Base/SHA256SUMS.txt"
        $Assets["byteon-stats.rhai"] = "$Base/byteon-stats.rhai"
        $Assets[$ZipName] = "$Base/$ZipName"
    }
    Write-Host "Latest release: $Tag"

    New-Item -ItemType Directory -Force -Path $TempDir | Out-Null

    # Fetch SHA256SUMS.txt when present
    $ExpectedHashes = @{}
    if ($Assets.ContainsKey("SHA256SUMS.txt")) {
        $SumsFile = Join-Path $TempDir "SHA256SUMS.txt"
        try {
            Invoke-WebRequest -Uri $Assets["SHA256SUMS.txt"] -OutFile $SumsFile -UseBasicParsing
            foreach ($line in (Get-Content $SumsFile)) {
                if ($line -match '^([0-9a-fA-F]{64})\s+(.+)$') {
                    $name = Split-Path -Leaf ($Matches[2].Trim())
                    $ExpectedHashes[$name] = $Matches[1].ToLowerInvariant()
                }
            }
        } catch {
            Write-Host "Note: SHA256SUMS.txt not found on release $Tag."
        }
    }

    # 1. If a standalone ZIP asset exists and -ModOnly is not set, run full verified bundle update
    $ZipName = $Assets.Keys | Where-Object { $_ -match '^ByteOn-WinRust-v.*-win-x64\.zip$' } | Select-Object -First 1
    if ((-not $ModOnly) -and $ZipName) {
        $ZipPath = Join-Path $TempDir $ZipName
        $ZipDownloaded = $false
        try {
            Write-Host "Downloading $ZipName..."
            Invoke-WebRequest -Uri $Assets[$ZipName] -OutFile $ZipPath -UseBasicParsing
            $ZipDownloaded = $true
        } catch {
            Write-Host "No standalone ZIP asset on $Tag; falling back to mod-only update."
        }
        if ($ZipDownloaded) {
            if ($ExpectedHashes.ContainsKey($ZipName)) {
                $ActualZipHash = (Get-FileHash $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
                if ($ActualZipHash -ne $ExpectedHashes[$ZipName]) {
                    throw "SHA-256 mismatch for $ZipName! Expected $($ExpectedHashes[$ZipName]), got $ActualZipHash."
                }
                Write-Host "SHA-256 verified: $ActualZipHash"
            }
            $ExtractDir = Join-Path $TempDir "bundle"
            Expand-Archive -Path $ZipPath -DestinationPath $ExtractDir -Force
            $Installer = Join-Path $ExtractDir "Install.ps1"
            if (-not (Test-Path $Installer)) { throw "Bundle missing Install.ps1" }
            Write-Host "Running verified bundle installer ($Tag)..."
            & $Installer
            Send-IslandUpdateNotice "Updated ByteOn to $Tag"
            return
        }
    }

    # 2. Otherwise update byteon-stats.rhai directly (live-reloaded by WinRust immediately)
    if (-not $Assets.ContainsKey("byteon-stats.rhai")) {
        throw "Release $Tag does not contain byteon-stats.rhai."
    }

    $ModTmp = Join-Path $TempDir "byteon-stats.rhai"
    Write-Host "Downloading byteon-stats.rhai ($Tag)..."
    Invoke-WebRequest -Uri $Assets["byteon-stats.rhai"] -OutFile $ModTmp -UseBasicParsing
    $ActualHash = (Get-FileHash $ModTmp -Algorithm SHA256).Hash.ToLowerInvariant()

    if ($ExpectedHashes.ContainsKey("byteon-stats.rhai")) {
        if ($ActualHash -ne $ExpectedHashes["byteon-stats.rhai"]) {
            throw "SHA-256 mismatch for byteon-stats.rhai! Expected $($ExpectedHashes['byteon-stats.rhai']), got $ActualHash."
        }
        Write-Host "SHA-256 verified: $ActualHash"
    }

    $ModsDir = Join-Path $env:APPDATA "WinRust\mods"
    $ModDst = Join-Path $ModsDir "byteon-stats.rhai"
    New-Item -ItemType Directory -Force -Path $ModsDir | Out-Null

    if ((-not $Force) -and (Test-Path $ModDst)) {
        $CurrentHash = (Get-FileHash $ModDst -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($CurrentHash -eq $ActualHash) {
            Write-Host "Already up to date ($Tag, SHA-256 $ActualHash)."
            Send-IslandUpdateNotice "ByteOn is up to date ($Tag)"
            return
        }
    }

    # Validate with installed rs-launcher.exe before replacing
    $Launcher = @("C:\Program Files\rs-search\rs-launcher.exe", (Join-Path $env:LOCALAPPDATA "ByteOn-WinRust\bin\rs-launcher.exe")) |
        Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($Launcher) {
        $checkOut = (& $Launcher --check $ModTmp 2>&1 | Out-String)
        if ($LASTEXITCODE -ne 0) {
            throw "rs-launcher --check failed for downloaded byteon-stats.rhai: $checkOut"
        }
    }

    Copy-Item $ModTmp $ModDst -Force
    $ModLog = Join-Path $ModsDir "logs\byteon-stats.log"
    if (Test-Path $ModLog) { Clear-Content $ModLog -ErrorAction SilentlyContinue }

    Write-Host ""
    Write-Host "Updated ByteOn-WinRust mod to $Tag at $ModDst"
    Write-Host "Your existing byteon-stats.ini settings were preserved. WinRust reloads the mod automatically."
    Send-IslandUpdateNotice "Updated ByteOn to $Tag"
} catch {
    Write-Host ""
    Write-Host ("ERROR: " + $_.Exception.Message) -ForegroundColor Red
    Write-Host "Full log saved to: $LogFile"
    Send-IslandUpdateNotice "ByteOn update failed (see update.log)" "warn" "FF453A"
    if (-not $Silent) {
        try { Read-Host "Press Enter to close" | Out-Null } catch {}
    }
    throw
} finally {
    Remove-Item $TempDir -Recurse -Force -ErrorAction SilentlyContinue
    try { Stop-Transcript | Out-Null } catch {}
}
