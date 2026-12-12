# Puts the emulator window where the TV picture goes.
#
#   Emulator-Window.ps1                  small window behind the game, for the copier
#   Emulator-Window.ps1 -Overlay         borderless, on top, filling the screen, with the focus
#   Emulator-Window.ps1 -Overlay -Width 1024 -Height 576 -X 100 -Y 60
#                                        borderless and on top, but a window of that size at that place
#   Emulator-Window.ps1 -ProcessName pcsx2-qt -FocusProcess vodka -Width 640 -Height 360
param(
    [string]$ProcessName = 'pcsx2-qt',
    [string]$FocusProcess = 'vodka',
    [int]$Width = 640,
    [int]$Height = 360,
    [int]$X = 0,
    [int]$Y = 0,
    # Borderless and on top of the game, so no picture has to be copied.
    [switch]$Overlay
)

$ErrorActionPreference = 'Stop'

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class OuterWindow {
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern IntPtr GetWindowLongPtr(IntPtr h, int index);
    [DllImport("user32.dll")] public static extern IntPtr SetWindowLongPtr(IntPtr h, int index, IntPtr value);
    [DllImport("user32.dll")] public static extern int GetSystemMetrics(int index);
}
"@

$SWP_NOACTIVATE = 0x0010
$SWP_SHOWWINDOW = 0x0040
$SWP_FRAMECHANGED = 0x0020
$HWND_BOTTOM = [IntPtr]1
$HWND_TOPMOST = [IntPtr](-1)
$SW_RESTORE = 9
$GWL_STYLE = -16

$WS_CAPTION = 0x00C00000
$WS_THICKFRAME = 0x00040000
$WS_MINIMIZEBOX = 0x00020000
$WS_MAXIMIZEBOX = 0x00010000
$WS_SYSMENU = 0x00080000

function Find-Window([string]$name) {
    for ($i = 0; $i -lt 40; $i++) {
        $p = Get-Process -Name $name -ErrorAction SilentlyContinue |
            Where-Object { $_.MainWindowHandle -ne 0 } |
            Select-Object -First 1
        if ($p) { return $p }
        Start-Sleep -Milliseconds 500
    }
    return $null
}

$emu = Find-Window $ProcessName
if (-not $emu) {
    Write-Host "no $ProcessName window found"
    exit 0
}
$handle = $emu.MainWindowHandle

if ($Overlay) {
    # No title bar and no edge, filling the screen, kept above the game and given the focus.
    $style = [OuterWindow]::GetWindowLongPtr($handle, $GWL_STYLE).ToInt64()
    $bare = $style -band (-bnot ($WS_CAPTION -bor $WS_THICKFRAME -bor $WS_MINIMIZEBOX -bor $WS_MAXIMIZEBOX -bor $WS_SYSMENU))
    [void][OuterWindow]::SetWindowLongPtr($handle, $GWL_STYLE, [IntPtr]$bare)
    [void][OuterWindow]::ShowWindow($handle, $SW_RESTORE)
    # No size given: fill the screen. Otherwise a borderless window of that size at that place.
    if ($Width -le 0 -or $Height -le 0) {
        $Width = [OuterWindow]::GetSystemMetrics(0)
        $Height = [OuterWindow]::GetSystemMetrics(1)
        $X = 0
        $Y = 0
    }
    [void][OuterWindow]::SetWindowPos(
        $handle, $HWND_TOPMOST, $X, $Y, $Width, $Height,
        ($SWP_SHOWWINDOW -bor $SWP_FRAMECHANGED)
    )
    [void][OuterWindow]::SetForegroundWindow($handle)
    Write-Host ("emulator window is borderless on top at {0},{1} {2}x{3}" -f $X, $Y, $Width, $Height)
    exit 0
}

[void][OuterWindow]::ShowWindow($handle, $SW_RESTORE)
[void][OuterWindow]::SetWindowPos(
    $handle, $HWND_BOTTOM, 0, 0, $Width, $Height,
    ($SWP_NOACTIVATE -bor $SWP_SHOWWINDOW)
)
Write-Host ("emulator window set to {0}x{1} and sent behind the game" -f $Width, $Height)

$game = Get-Process -Name $FocusProcess -ErrorAction SilentlyContinue |
    Where-Object { $_.MainWindowHandle -ne 0 } |
    Select-Object -First 1
if ($game) {
    [void][OuterWindow]::SetForegroundWindow($game.MainWindowHandle)
    Write-Host "focus given back to the game"
}
