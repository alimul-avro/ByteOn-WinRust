param(
    [ValidateSet("", "gamer", "minimal", "laptop")]
    [string]$Preset = "",
    [switch]$Autostart,
    [switch]$Backup,
    [switch]$NoLaunch,
    [switch]$SkipHashCheck,
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA "ByteOn-WinRust")
)

$ErrorActionPreference = "Stop"
$BundleRoot = $PSScriptRoot
$BinSrc = Join-Path $BundleRoot "bin"
$TopbarSrc = Join-Path $BinSrc "topbar.exe"
$LauncherSrc = Join-Path $BinSrc "rs-launcher.exe"
$ModSrc = Join-Path $BundleRoot "mods\byteon-stats.rhai"
$SumsPath = Join-Path $BundleRoot "SHA256SUMS.txt"

if (-not (Test-Path $TopbarSrc)) { throw "Missing $TopbarSrc (run from an extracted ByteOn-WinRust release bundle)." }
if (-not (Test-Path $LauncherSrc)) { throw "Missing $LauncherSrc (run from an extracted ByteOn-WinRust release bundle)." }
if (-not (Test-Path $ModSrc)) { throw "Missing $ModSrc." }

# 1. Verify SHA-256 integrity against SHA256SUMS.txt before touching anything
if ((-not $SkipHashCheck) -and (Test-Path $SumsPath)) {
    Write-Host "Verifying bundle SHA-256 checksums..."
    $expected = @{}
    foreach ($line in (Get-Content $SumsPath)) {
        if ($line -match '^([0-9a-fA-F]{64})\s+(.+)$') {
            $expected[$Matches[2].Trim()] = $Matches[1].ToLowerInvariant()
        }
    }
    foreach ($rel in @("bin/topbar.exe", "bin/rs-launcher.exe", "mods/byteon-stats.rhai")) {
        if ($expected.ContainsKey($rel)) {
            $full = Join-Path $BundleRoot ($rel.Replace('/', '\'))
            $actual = (Get-FileHash $full -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($actual -ne $expected[$rel]) {
                throw "SHA-256 mismatch for $rel! Expected $($expected[$rel]), got $actual. Aborting install."
            }
        }
    }
    Write-Host "Checksums verified."
}

# Remove Mark-of-the-Web (Zone.Identifier) on extracted bundle files if present
Get-ChildItem $BundleRoot -File -Recurse -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue

# 2. Check if stock WinRust is already installed in C:\Program Files\
$SysTopbar = "C:\Program Files\topbar\topbar.exe"
$SysLauncher = "C:\Program Files\rs-search\rs-launcher.exe"
$HasSystemWinRust = (Test-Path $SysTopbar) -and (Test-Path $SysLauncher)

$BinDst = Join-Path $InstallDir "bin"
$TopbarDst = Join-Path $BinDst "topbar.exe"
$LauncherDst = Join-Path $BinDst "rs-launcher.exe"
$ModsDir = Join-Path $env:APPDATA "WinRust\mods"
$SettingsDir = Join-Path $ModsDir "settings"
$LogsDir = Join-Path $ModsDir "logs"

New-Item -ItemType Directory -Force -Path $BinDst, $ModsDir, $SettingsDir, $LogsDir | Out-Null

# 3. Install mod & clear stale error log
$ModDst = Join-Path $ModsDir "byteon-stats.rhai"
if ($Backup -and (Test-Path $ModDst)) {
    Copy-Item $ModDst "$ModDst.bak" -Force
    Write-Host "Backed up existing mod to $ModDst.bak"
}
Copy-Item $ModSrc $ModDst -Force
Write-Host "Installed mod to $ModDst"

$ModLog = Join-Path $LogsDir "byteon-stats.log"
if (Test-Path $ModLog) { Clear-Content $ModLog -ErrorAction SilentlyContinue }

# Verify mod syntax/sandbox using the bundled rs-launcher.exe (pipe to Out-String so PS waits for GUI-subsystem exit)
$checkOut = (& $LauncherSrc --check $ModDst 2>&1 | Out-String)
if ($LASTEXITCODE -ne 0) {
    throw "Mod check failed for $ModDst (exit code $LASTEXITCODE): $checkOut"
}

# Copy presets and updater for reference / automatic background updates
$PresetsSrc = Join-Path $BundleRoot "presets"
if (Test-Path $PresetsSrc) {
    $PresetsDst = Join-Path $InstallDir "presets"
    New-Item -ItemType Directory -Force -Path $PresetsDst | Out-Null
    Copy-Item (Join-Path $PresetsSrc "*.ini") $PresetsDst -Force
}
foreach ($u in @("Update.ps1", "Update.bat")) {
    $uSrc = Join-Path $BundleRoot $u
    if (Test-Path $uSrc) { Copy-Item $uSrc (Join-Path $InstallDir $u) -Force }
}

if ($Preset -ne "") {
    $PSrc = Join-Path $BundleRoot "presets\$Preset.ini"
    $PDst = Join-Path $SettingsDir "byteon-stats.ini"
    if (-not (Test-Path $PSrc)) { throw "Preset not found: $PSrc" }
    if ($Backup -and (Test-Path $PDst)) { Copy-Item $PDst "$PDst.bak" -Force }
    Copy-Item $PSrc $PDst -Force
    Write-Host "Applied preset '$Preset' to $PDst"
}

# 4. Stop existing processes (detect if elevated system WinRust is running)
Write-Host "Stopping any running topbar / rs-launcher..."
Stop-Process -Name topbar, rs-launcher -Force -ErrorAction SilentlyContinue
for ($i = 0; $i -lt 10; $i++) {
    if (-not (Get-Process -Name topbar, rs-launcher -ErrorAction SilentlyContinue)) { break }
    Start-Sleep -Milliseconds 300
}

$StillRunning = Get-Process -Name topbar, rs-launcher -ErrorAction SilentlyContinue
if ($HasSystemWinRust -or $StillRunning) {
    Write-Host ""
    Write-Host "Detected an existing system-wide WinRust installation in C:\Program Files\."
    Write-Host "Upgrading C:\Program Files\topbar\topbar.exe and C:\Program Files\rs-search\rs-launcher.exe in place (with .v091.bak backups)..."

    $UpgradeScript = Join-Path $env:TEMP "byteon_upgrade_system_winrust.ps1"
    $UpgradeBody = @"
`$ErrorActionPreference = 'Stop'
Stop-Process -Name topbar, rs-launcher -Force -ErrorAction SilentlyContinue
for (`$i = 0; `$i -lt 15; `$i++) {
    if (-not (Get-Process -Name topbar, rs-launcher -ErrorAction SilentlyContinue)) { break }
    Start-Sleep -Milliseconds 300
}
function Replace-Bin([string]`$Src, [string]`$Dst, [string]`$Bak) {
    if ((-not (Test-Path `$Bak)) -and (Test-Path `$Dst)) { Copy-Item `$Dst `$Bak -Force }
    `$prev = "`$Dst.prev"
    if (Test-Path `$prev) { Remove-Item `$prev -Force -ErrorAction SilentlyContinue }
    if (Test-Path `$Dst) { Move-Item `$Dst `$prev -Force }
    Copy-Item `$Src `$Dst -Force
    if ((Get-Item `$Src).Length -ne (Get-Item `$Dst).Length) { throw "Size mismatch for `$Dst" }
    if (Test-Path `$prev) { Remove-Item `$prev -Force -ErrorAction SilentlyContinue }
}
Replace-Bin '$TopbarSrc' '$SysTopbar' 'C:\Program Files\topbar\topbar.v091.bak'
Replace-Bin '$LauncherSrc' '$SysLauncher' 'C:\Program Files\rs-search\rs-launcher.v091.bak'
if (-not `$('$NoLaunch' -eq 'True')) {
    if (Get-ScheduledTask -TaskName 'topbar' -ErrorAction SilentlyContinue) {
        Start-ScheduledTask -TaskName 'topbar'
    } else {
        Start-Process -FilePath 'cmd.exe' -ArgumentList '/c start "" /D "C:\Program Files\topbar" "C:\Program Files\topbar\topbar.exe"' -WindowStyle Hidden
    }
}
"@
    [System.IO.File]::WriteAllText($UpgradeScript, ($UpgradeBody -replace "`r`n", "`n"), (New-Object System.Text.UTF8Encoding($false)))
    Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$UpgradeScript`"" -Wait
    Remove-Item $UpgradeScript -Force -ErrorAction SilentlyContinue

    if (-not $NoLaunch) {
        Start-Sleep -Milliseconds 700
        # Start rs-launcher directly as current non-elevated user (required for mods to load)
        Start-Process -FilePath $SysLauncher -WorkingDirectory "C:\Program Files\rs-search"
    }
    $ActiveTopbar = $SysTopbar
    $ActiveLauncher = $SysLauncher
} else {
    # Standalone per-user install (no admin required)
    Copy-Item $TopbarSrc $TopbarDst -Force
    Copy-Item $LauncherSrc $LauncherDst -Force
    Write-Host "Installed binaries to $BinDst"

    # Clean, transparent .cmd launcher (avoids hidden PowerShell / ExecutionPolicy Bypass flags that trigger AV heuristics)
    $StartCmd = Join-Path $InstallDir "Start-ByteOn.cmd"
    $StartBody = "@echo off`r`nstart `"`" /D `"%~dp0bin`" `"%~dp0bin\topbar.exe`"`r`ntimeout /t 1 /nobreak >nul`r`nstart `"`" /D `"%~dp0bin`" `"%~dp0bin\rs-launcher.exe`"`r`n"
    [System.IO.File]::WriteAllText($StartCmd, $StartBody, (New-Object System.Text.UTF8Encoding($false)))

    # Remove legacy Start-ByteOn.ps1 if upgrading from an older standalone bundle
    $LegacyPs1 = Join-Path $InstallDir "Start-ByteOn.ps1"
    if (Test-Path $LegacyPs1) { Remove-Item $LegacyPs1 -Force -ErrorAction SilentlyContinue }

    $Wsh = New-Object -ComObject WScript.Shell
    $Desktop = [Environment]::GetFolderPath("Desktop")
    $StartMenu = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\ByteOn-WinRust"
    New-Item -ItemType Directory -Force -Path $StartMenu | Out-Null

    function New-Shortcut {
        param([string]$Path, [string]$Target, [string]$Arguments, [string]$WorkDir, [string]$Desc, [int]$WindowStyle = 1)
        $sc = $Wsh.CreateShortcut($Path)
        $sc.TargetPath = $Target
        if ($Arguments) { $sc.Arguments = $Arguments }
        $sc.WorkingDirectory = $WorkDir
        $sc.Description = $Desc
        $sc.WindowStyle = $WindowStyle
        $sc.Save()
    }

    New-Shortcut -Path (Join-Path $Desktop "ByteOn-WinRust.lnk") -Target $StartCmd -Arguments "" -WorkDir $InstallDir -Desc "Start ByteOn-WinRust taskbar and stats" -WindowStyle 7
    New-Shortcut -Path (Join-Path $Desktop "ByteOnStats Settings.lnk") -Target $LauncherDst -Arguments "--mod-settings byteon-stats.rhai" -WorkDir $BinDst -Desc "Open ByteOnStats Settings"
    New-Shortcut -Path (Join-Path $StartMenu "ByteOn-WinRust.lnk") -Target $StartCmd -Arguments "" -WorkDir $InstallDir -Desc "Start ByteOn-WinRust taskbar and stats" -WindowStyle 7
    New-Shortcut -Path (Join-Path $StartMenu "ByteOnStats Settings.lnk") -Target $LauncherDst -Arguments "--mod-settings byteon-stats.rhai" -WorkDir $BinDst -Desc "Open ByteOnStats Settings"

    if ($Autostart) {
        $StartupDir = [Environment]::GetFolderPath("Startup")
        # Remove legacy hidden-PowerShell Startup shortcut if present
        $LegacyStartup = Join-Path $StartupDir "ByteOn-WinRust.lnk"
        if (Test-Path $LegacyStartup) { Remove-Item $LegacyStartup -Force -ErrorAction SilentlyContinue }
        # Direct .exe shortcuts in Startup (cleanest, zero script-host indirection)
        New-Shortcut -Path (Join-Path $StartupDir "ByteOn-WinRust Topbar.lnk") -Target $TopbarDst -Arguments "" -WorkDir $BinDst -Desc "Start ByteOn-WinRust taskbar at logon"
        New-Shortcut -Path (Join-Path $StartupDir "ByteOn-WinRust Launcher.lnk") -Target $LauncherDst -Arguments "" -WorkDir $BinDst -Desc "Start ByteOn-WinRust stats launcher at logon"
        Write-Host "Enabled autostart at Windows sign-in."
    }

    if (-not $NoLaunch) {
        Write-Host "Starting ByteOn-WinRust..."
        Start-Process -FilePath $TopbarDst -WorkingDirectory $BinDst
        Start-Sleep -Milliseconds 700
        Start-Process -FilePath $LauncherDst -WorkingDirectory $BinDst
    }
    $ActiveTopbar = $TopbarDst
    $ActiveLauncher = $LauncherDst
}

# 5. Live post-install verification
if (-not $NoLaunch) {
    Start-Sleep -Seconds 3
    $procs = Get-Process -Name topbar, rs-launcher -ErrorAction SilentlyContinue | Select-Object ProcessName, Id
    $procs | Format-Table -AutoSize
    $logSize = if (Test-Path $ModLog) { (Get-Item $ModLog).Length } else { 0 }
    if ($logSize -gt 0) {
        Write-Warning "Mod log is non-empty ($logSize bytes). Check: $ModLog"
    } else {
        Write-Host "Health check passed: 0 runtime errors in byteon-stats.log."
    }
}

Write-Host ""
Write-Host "ByteOn-WinRust installed successfully!"
Write-Host "Active binaries: $ActiveTopbar | $ActiveLauncher"
Write-Host "Right-click the taskbar -> 'ByteOnStats Settings' to customize."
