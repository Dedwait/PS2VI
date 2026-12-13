# Finds pcsx2-qt.exe and points every file of this mod at it.
#
# Double-click Setup.cmd, or run:
#   Setup-PCSX2.ps1
#   Setup-PCSX2.ps1 -Pcsx2Folder D:\PCSX2 -RomsFolder D:\PCSX2\Roms
param(
    [string]$Pcsx2Folder,
    [string]$RomsFolder
)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

function Ask-Folder([string]$title, [string]$start) {
    try {
        Add-Type -AssemblyName System.Windows.Forms | Out-Null
        $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
        $dialog.Description = $title
        $dialog.ShowNewFolderButton = $true
        if ($start -and (Test-Path -LiteralPath $start)) { $dialog.SelectedPath = $start }
        if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            return $dialog.SelectedPath
        }
    } catch {
        return $null
    }
    return $null
}

function Find-Exe([string]$folder) {
    if (-not $folder) { return $null }
    $direct = Join-Path $folder 'pcsx2-qt.exe'
    if (Test-Path -LiteralPath $direct) { return $direct }
    $found = Get-ChildItem -LiteralPath $folder -Filter 'pcsx2-qt.exe' -Recurse -Depth 2 -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($found) { return $found.FullName }
    return $null
}

# 1. Where is the emulator?
$exe = $null
while (-not $exe) {
    if (-not $Pcsx2Folder) {
        Write-Host "Pick the folder that holds pcsx2-qt.exe."
        $Pcsx2Folder = Ask-Folder 'Pick the folder that holds pcsx2-qt.exe' 'C:\Program Files\PCSX2'
    }
    if (-not $Pcsx2Folder) {
        $Pcsx2Folder = Read-Host 'Type the full path of the folder that holds pcsx2-qt.exe'
    }
    $exe = Find-Exe $Pcsx2Folder
    if (-not $exe) {
        Write-Host "There is no pcsx2-qt.exe in $Pcsx2Folder. Try again."
        $Pcsx2Folder = $null
    }
}
$pcsx2Folder = Split-Path -Parent $exe
Write-Host "Emulator: $exe"

# 2. Where are the games?
if (-not $RomsFolder) {
    $default = Join-Path $pcsx2Folder 'Roms'
    Write-Host "Pick the folder that holds your games. Press Cancel to use $default."
    $RomsFolder = Ask-Folder 'Pick the folder that holds your games' $default
    if (-not $RomsFolder) { $RomsFolder = $default }
}
if (-not (Test-Path -LiteralPath $RomsFolder)) {
    New-Item -ItemType Directory -Path $RomsFolder -Force | Out-Null
    Write-Host "Made the folder $RomsFolder. Put your games in it."
}
Write-Host "Games:    $RomsFolder"

# 3. Point the launcher at the emulator.
$cmdPath = Join-Path $here 'GTA3-On-TV.cmd'
$cmdText = [System.IO.File]::ReadAllText($cmdPath)
$cmdText = [regex]::Replace($cmdText, '(?m)^set "PCSX2=.*"$', { param($m) 'set "PCSX2=' + $exe + '"' })
[System.IO.File]::WriteAllText($cmdPath, $cmdText, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Updated GTA3-On-TV.cmd"

# 4. Point the watcher at the emulator log.
$watchPath = Join-Path $here 'Watch-Pad.ps1'
$logPath = Join-Path $pcsx2Folder 'logs\emulog.txt'
$watchText = [System.IO.File]::ReadAllText($watchPath)
$watchText = [regex]::Replace($watchText, "(?m)^(\s*\[string\]\`$LogPath = ').*(')", { param($m) $m.Groups[1].Value + $logPath + $m.Groups[2].Value })
[System.IO.File]::WriteAllText($watchPath, $watchText, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Updated Watch-Pad.ps1"

# 5. Tell the emulator where the games are. It must be closed for this.
$running = Get-Process -Name 'pcsx2-qt' -ErrorAction SilentlyContinue
$candidates = @(
    (Join-Path $pcsx2Folder 'inis\PCSX2.ini'),
    (Join-Path $env:APPDATA 'PCSX2\inis\PCSX2.ini'),
    (Join-Path $env:USERPROFILE 'Documents\PCSX2\inis\PCSX2.ini')
)
$ini = $candidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $ini) {
    Write-Host "No PCSX2.ini found. In PCSX2, open Settings > Game List and add $RomsFolder yourself."
} elseif ($running) {
    Write-Host "Close PCSX2, then run this setup again to set the game folder in its settings."
} else {
    $iniText = [System.IO.File]::ReadAllText($ini)
    if ($iniText -match '(?m)^RecursivePaths = ') {
        $iniText = [regex]::Replace($iniText, '(?m)^RecursivePaths = .*$', { param($m) 'RecursivePaths = ' + $RomsFolder })
    } elseif ($iniText -match '(?m)^\[GameList\]') {
        $iniText = [regex]::Replace($iniText, '(?m)^\[GameList\]$', { param($m) "[GameList]`r`nRecursivePaths = " + $RomsFolder })
    } else {
        $iniText = $iniText + "`r`n[GameList]`r`nRecursivePaths = " + $RomsFolder + "`r`n"
    }
    [System.IO.File]::WriteAllText($ini, $iniText, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "Updated $ini so the game list scans $RomsFolder"
}

# 6. Copy the TV mod into the game folder (the folder above this one).
$gameFolder = Split-Path -Parent $here
$modFiles = Join-Path $here 'modfiles'
$gameExe = @('vodka.exe', 'larp.exe') |
    ForEach-Object { Join-Path $gameFolder $_ } |
    Where-Object { Test-Path -LiteralPath $_ } |
    Select-Object -First 1
if (-not (Test-Path -LiteralPath $modFiles)) {
    Write-Host "No modfiles folder found; the TV mod is not installed."
} elseif (-not $gameExe) {
    Write-Host "Put the PS2VI folder in your game folder, then run this setup again to install the TV mod."
} elseif (Get-Process -Name 'vodka', 'vodka-launcher', 'larp' -ErrorAction SilentlyContinue) {
    Write-Host "Close the game, then run this setup again to install the TV mod."
} else {
    Copy-Item -LiteralPath (Join-Path $modFiles 'xinput1_4.dll') -Destination $gameFolder -Force
    Copy-Item -LiteralPath (Join-Path $modFiles 'bbc_mods.dll') -Destination $gameFolder -Force
    $modsFolder = Join-Path $gameFolder 'mods'
    if (-not (Test-Path -LiteralPath $modsFolder)) { New-Item -ItemType Directory -Path $modsFolder -Force | Out-Null }
    Copy-Item -LiteralPath (Join-Path $modFiles 'mods\custom_radio.dll') -Destination $modsFolder -Force
    Write-Host "Copied the TV mod into $gameFolder"
}

Write-Host ""
Write-Host "Done. Next:"
Write-Host "1. Press X on your controller on the TV page to start the emulator, and give PCSX2 your own BIOS file when it asks."
Write-Host "2. In PCSX2, open Settings > Game List and press Scan, so your games show up."
Write-Host "3. Get covers: Tools > Cover Downloader."
