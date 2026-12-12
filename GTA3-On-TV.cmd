@echo off
rem Stage 1: the emulator opens on its game list, borderless and filling the screen on top of the
rem          game, so you pick a game there.
rem Stage 2: the game you pick fills the screen in the same window.
rem LB + RB + L3 + R3 closes the emulator and saves its state, then everything closes by itself.
setlocal
cd /d "%~dp0"

set "PCSX2=D:\PCSX2\pcsx2-qt.exe"

if not exist "%PCSX2%" goto :nopcsx2

tasklist /nh /fi "imagename eq pcsx2-qt.exe" 2>nul | find /i "pcsx2-qt" >nul
if errorlevel 1 (
    echo Starting the emulator on its game list...
    rem The screen runs at 300 percent, which makes the Big Picture text huge. 2 is a TV-sized UI.
    set "QT_SCALE_FACTOR=2"
    start "PCSX2" "%PCSX2%" -bigpicture
) else (
    echo The emulator is already open; its window is used as it is.
)

rem The game list fills the screen on top of the game.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Emulator-Window.ps1" -Overlay

echo.
echo The game list is on the screen. Pick a game, or stop with LB + RB + L3 + R3.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Watch-Pad.ps1"

del "%~dp0tv-overlay.on" >nul 2>&1
exit /b 0

:nopcsx2
echo The emulator was not found at "%PCSX2%".
timeout /t 4 >nul
exit /b 1
