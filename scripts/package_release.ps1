<#
.SYNOPSIS
    Builds a self-contained, zero-dependency ByteOn-WinRust Windows x64 release ZIP.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\scripts\package_release.ps1 -Version 2.1.0 -WinRustRepo D:\Projects\WinRust
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Version,
    [string]$WinRustRepo = "D:\Projects\WinRust",
    [string]$OutDir = "",
    [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
if ($OutDir -eq "") {
    $OutDir = Join-Path $RepoRoot "dist"
}

$TopbarExe = Join-Path $WinRustRepo "target\release\topbar.exe"
$LauncherExe = Join-Path $WinRustRepo "plugins\rust-search\target\release\rs-launcher.exe"

if (-not $SkipBuild) {
    Write-Host "Building release topbar.exe..."
    cargo build --release --manifest-path (Join-Path $WinRustRepo "plugins\topbar\Cargo.toml")
    if ($LASTEXITCODE -ne 0) { throw "topbar release build failed" }

    Write-Host "Building release rs-launcher.exe..."
    cargo build --release --manifest-path (Join-Path $WinRustRepo "plugins\rust-search\Cargo.toml") --bin rs-launcher
    if ($LASTEXITCODE -ne 0) { throw "rs-launcher release build failed" }
}

foreach ($f in @($TopbarExe, $LauncherExe)) {
    if (-not (Test-Path $f)) { throw "Required release binary missing: $f" }
}

$StageName = "ByteOn-WinRust-v$Version-win-x64"
$Stage = Join-Path $OutDir $StageName
$ZipPath = Join-Path $OutDir "$StageName.zip"

if (Test-Path $Stage) { Remove-Item $Stage -Recurse -Force }
if (Test-Path $ZipPath) { Remove-Item $ZipPath -Force }
New-Item -ItemType Directory -Force -Path "$Stage\bin", "$Stage\mods", "$Stage\presets", "$Stage\docs" | Out-Null

Copy-Item $TopbarExe "$Stage\bin\topbar.exe" -Force
Copy-Item $LauncherExe "$Stage\bin\rs-launcher.exe" -Force
Copy-Item (Join-Path $RepoRoot "mods\byteon-stats.rhai") "$Stage\mods\byteon-stats.rhai" -Force
Copy-Item (Join-Path $RepoRoot "presets\*.ini") "$Stage\presets\" -Force
foreach ($doc in @("palettes.svg", "palette-preview.html", "TROUBLESHOOTING.md", "SECURITY.md")) {
    $src = Join-Path $RepoRoot "docs\$doc"
    if (Test-Path $src) { Copy-Item $src "$Stage\docs\$doc" -Force }
}
foreach ($rootFile in @("INSTALL.md", "README.md", "LICENSE")) {
    $src = Join-Path $RepoRoot $rootFile
    if (Test-Path $src) { Copy-Item $src "$Stage\$rootFile" -Force }
}

Copy-Item (Join-Path $RepoRoot "scripts\install_standalone.ps1") "$Stage\Install.ps1" -Force
Copy-Item (Join-Path $RepoRoot "scripts\uninstall_standalone.ps1") "$Stage\Uninstall.ps1" -Force
Copy-Item (Join-Path $RepoRoot "scripts\update.ps1") "$Stage\Update.ps1" -Force

$InstallBat = "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0Install.ps1`" %*`r`npause`r`n"
$UninstallBat = "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0Uninstall.ps1`" %*`r`npause`r`n"
$UpdateBat = "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0Update.ps1`" %*`r`npause`r`n"
[System.IO.File]::WriteAllText("$Stage\Install.bat", $InstallBat, (New-Object System.Text.UTF8Encoding($false)))
[System.IO.File]::WriteAllText("$Stage\Uninstall.bat", $UninstallBat, (New-Object System.Text.UTF8Encoding($false)))
[System.IO.File]::WriteAllText("$Stage\Update.bat", $UpdateBat, (New-Object System.Text.UTF8Encoding($false)))

# Generate SHA256SUMS.txt for all files inside the bundle
$sums = Get-ChildItem $Stage -File -Recurse | Sort-Object FullName | ForEach-Object {
    $h = (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    $rel = $_.FullName.Substring($Stage.Length + 1).Replace('\', '/')
    "$h  $rel"
}
[System.IO.File]::WriteAllText("$Stage\SHA256SUMS.txt", (($sums -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))

Compress-Archive -Path "$Stage\*" -DestinationPath $ZipPath -CompressionLevel Optimal
$zipHash = (Get-FileHash $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
$zipSizeMb = [math]::Round((Get-Item $ZipPath).Length / 1MB, 2)
Write-Host ""
Write-Host "Packaged: $ZipPath ($zipSizeMb MB)"
Write-Host "SHA-256 : $zipHash"
