# Two stages:
# 1. The Big Picture game list is copied into the TV picture, so you pick a game on the TV screen.
# 2. As soon as a game boots, the copy stops and the game window goes borderless and full screen on
#    top of the game.
# LB + RB + L3 + R3 closes the emulator and saves its state; the console windows then close and the
# game gets the focus and the pad back.
#
#   Watch-Pad.ps1
#   Watch-Pad.ps1 -ProcessName pcsx2-qt -HoldMs 250 -WaitSeconds 60
param(
    [string]$ProcessName = 'pcsx2-qt',
    [string]$GameProcess = 'vodka',
    [string]$Marker = '',
    [string]$LogPath = 'D:\PCSX2\logs\emulog.txt',
    [string]$Copier = 'tv-capture',
    [int]$HoldMs = 150,
    [int]$WaitSeconds = 60
)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Marker) { $Marker = Join-Path $here 'tv-overlay.on' }

Add-Type @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public class TvOverlay {
    public delegate bool EnumProc(IntPtr h, IntPtr p);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr p);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] public static extern IntPtr GetWindowLongPtr(IntPtr h, int index);
    [DllImport("user32.dll")] public static extern IntPtr SetWindowLongPtr(IntPtr h, int index, IntPtr value);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern int GetSystemMetrics(int index);
    [StructLayout(LayoutKind.Sequential)] public struct Rect { public int L, T, R, B; }
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);

    [StructLayout(LayoutKind.Sequential)]
    public struct Gamepad {
        public ushort buttons;
        public byte leftTrigger;
        public byte rightTrigger;
        public short leftX;
        public short leftY;
        public short rightX;
        public short rightY;
    }
    [StructLayout(LayoutKind.Sequential)]
    public struct State {
        public uint packet;
        public Gamepad gamepad;
    }
    [DllImport("xinput1_4.dll")] public static extern uint XInputGetState(uint index, out State state);

    public static int Buttons() {
        for (uint i = 0; i < 4; i++) {
            State state;
            if (XInputGetState(i, out state) == 0) {
                return state.gamepad.buttons;
            }
        }
        return -1;
    }

    /// Strips the frame from every visible window of the process and fills the screen with it.
    /// Returns how many windows were changed.
    public static int Fit(uint pid) {
        int screenWidth = GetSystemMetrics(0);
        int screenHeight = GetSystemMetrics(1);
        int changed = 0;
        EnumWindows((h, p) => {
            uint owner;
            GetWindowThreadProcessId(h, out owner);
            if (owner != pid || !IsWindowVisible(h)) { return true; }
            Rect r;
            GetWindowRect(h, out r);
            // Skip small helper windows such as tooltips.
            if ((r.R - r.L) < 200 || (r.B - r.T) < 150) { return true; }
            long style = GetWindowLongPtr(h, -16).ToInt64();
            long bare = style & ~(0x00C00000L | 0x00040000L | 0x00020000L | 0x00010000L | 0x00080000L);
            if (bare != style) {
                SetWindowLongPtr(h, -16, new IntPtr(bare));
            }
            bool wrongPlace = r.L != 0 || r.T != 0 || (r.R - r.L) != screenWidth || (r.B - r.T) != screenHeight;
            if (wrongPlace || bare != style) {
                SetWindowPos(h, new IntPtr(-1), 0, 0, screenWidth, screenHeight, 0x0020 | 0x0040);
                changed++;
            }
            return true;
        }, IntPtr.Zero);
        return changed;
    }
}
"@

$leftShoulder = 0x0100
$rightShoulder = 0x0200
$leftThumb = 0x0040
$rightThumb = 0x0080
$combo = $leftShoulder -bor $rightShoulder -bor $leftThumb -bor $rightThumb

# Closes every console window left by this launcher, including the one this script runs in.
function Close-LauncherConsoles {
    $left = Get-CimInstance Win32_Process -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Name -eq 'cmd.exe' -and $_.CommandLine -match 'GTA3-On-TV|Watch-Pad|Emulator-Window'
        }
    foreach ($one in $left) {
        Stop-Process -Id $one.ProcessId -Force -ErrorAction SilentlyContinue
    }
}

function Find-Window([string]$name) {
    $p = Get-Process -Name $name -ErrorAction SilentlyContinue |
        Where-Object { $_.MainWindowHandle -ne 0 } |
        Select-Object -First 1
    return $p
}

# True once the emulator log shows that a game booted.
function Test-GameBooted {
    if (-not (Test-Path -LiteralPath $LogPath)) { return $false }
    $size = (Get-Item -LiteralPath $LogPath).Length
    if ($size -le $script:logStart) { return $false }
    $new = ''
    try {
        $stream = [System.IO.File]::Open($LogPath, 'Open', 'Read', 'ReadWrite')
        try {
            [void]$stream.Seek($script:logStart, 'Begin')
            $reader = New-Object System.IO.StreamReader($stream)
            $new = $reader.ReadToEnd()
        } finally {
            $stream.Close()
        }
    } catch {
        return $false
    }
    return ($new -match 'Loading GS|BIOS Found|UpdateVSyncRate|VMManager')
}

# Stops the picture copier, so the TV stops showing the emulator.
function Stop-Copier {
    Get-Process -Name $Copier -ErrorAction SilentlyContinue | ForEach-Object {
        Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
    }
}

# Wait for the emulator to come up.
$deadline = (Get-Date).AddSeconds($WaitSeconds)
$emulator = $null
while (-not $emulator) {
    if ((Get-Date) -gt $deadline) {
        Write-Host "the emulator did not start"
        exit 1
    }
    $emulator = Find-Window $ProcessName
    if (-not $emulator) { Start-Sleep -Milliseconds 250 }
}
$emulatorId = $emulator.Id

# Tell the mod that the emulator is up, so it holds the game's controller.
New-Item -ItemType File -Path $Marker -Force | Out-Null
$script:logStart = 0
if (Test-Path -LiteralPath $LogPath) {
    $script:logStart = (Get-Item -LiteralPath $LogPath).Length
}
# The game list fills the screen from the start, and the game you pick keeps that window.
[void][TvOverlay]::Fit([uint32]$emulatorId)
Write-Host "the game list is on the screen; pick a game, or stop with LB + RB + L3 + R3"

$heldSince = $null
$lastFit = Get-Date
$lastTouch = Get-Date
$overlay = $true

while ($true) {
    $running = Get-Process -Id $emulatorId -ErrorAction SilentlyContinue
    if (-not $running) {
        Write-Host "the emulator closed"
        break
    }

    $buttons = [TvOverlay]::Buttons()
    if ($buttons -ge 0 -and (($buttons -band $combo) -eq $combo)) {
        if ($null -eq $heldSince) {
            $heldSince = Get-Date
        } elseif (((Get-Date) - $heldSince).TotalMilliseconds -ge $HoldMs) {
            Write-Host "LB + RB + L3 + R3 held: closing the emulator"
            [void]$running.CloseMainWindow()
            if (-not $running.WaitForExit(10000)) {
                $running | Stop-Process -Force
            }
            break
        }
    } else {
        $heldSince = $null
    }

    if (-not $overlay) {
        # Stage 1: the game list is copied into the TV. When a game boots, stop the copy and take
        # the whole screen with the game window instead.
        if (Test-GameBooted) {
            Stop-Copier
            [void][TvOverlay]::Fit([uint32]$emulatorId)
            $overlay = $true
            Write-Host "a game started: the emulator is full screen on top of the game"
        }
    } elseif (((Get-Date) - $lastFit).TotalMilliseconds -ge 1000) {
        # A game window can appear a moment after boot: keep every window fitted.
        [void][TvOverlay]::Fit([uint32]$emulatorId)
        $lastFit = Get-Date
    }

    if (((Get-Date) - $lastTouch).TotalSeconds -ge 2) {
        if (Test-Path -LiteralPath $Marker) {
            (Get-Item -LiteralPath $Marker).LastWriteTime = Get-Date
        } else {
            New-Item -ItemType File -Path $Marker -Force | Out-Null
        }
        $lastTouch = Get-Date
    }

    Start-Sleep -Milliseconds 50
}

# The copy must not run into the next session.
Stop-Copier
Remove-Item -LiteralPath $Marker -Force -ErrorAction SilentlyContinue

# Give the focus back to the game.
$game = Find-Window $GameProcess
if (-not $game) { $game = Find-Window 'vodka-launcher' }
if ($game) {
    [void][TvOverlay]::ShowWindow($game.MainWindowHandle, 9)
    [void][TvOverlay]::SetForegroundWindow($game.MainWindowHandle)
    Write-Host "the game has the controller and the focus again"
} else {
    Write-Host "the game has the controller again"
}

# Close the console window of the launcher, so nothing is left on the screen.
Close-LauncherConsoles
