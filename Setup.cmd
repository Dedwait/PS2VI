@echo off
rem Runs the setup that finds pcsx2-qt.exe and points this mod at it.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup-PCSX2.ps1"
pause
