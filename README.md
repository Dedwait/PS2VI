# PS2VI

Starts a PlayStation 2 emulator from the TV console in Vodka (or Larp). You press **X** on the third TV page, the emulator opens on its game list full screen, you pick a game, and you play. Hold **LB + RB + L3 + R3** to stop: the emulator saves its state, closes, and the game gets the pad and the focus back.

This folder is the TV side of the setup. It needs the TV mod that draws the Pictures page and starts the launcher when you press X.

## What you need

- The TV mod that runs the console in Vodka or Larp
- PCSX2 from <https://pcsx2.net/downloads/>
- Your own BIOS file
- Your own legally owned game files

This project ships no games and no BIOS files.

## Install

1. Copy this folder into your game folder, so you have `<game folder>\PS2VI\`.
2. Double-click `Setup.cmd`.
3. Pick the folder that holds `pcsx2-qt.exe`.
4. Pick the folder that holds your games.

The setup points every file at those two folders. Run it again if you move the emulator.

Full steps, including the cover art, are in [PS2-Emulator-Instructions.md](PS2-Emulator-Instructions.md).

## Files

| File | What it does |
| --- | --- |
| `Setup.cmd` | Starts the setup |
| `Setup-PCSX2.ps1` | Asks for the emulator folder and the games folder, then points every file at them |
| `GTA3-On-TV.cmd` | Starts PCSX2 on its game list and keeps it full screen on top of the game |
| `Emulator-Window.ps1` | Removes the window border and fills the screen |
| `Watch-Pad.ps1` | Reads the pad, holds the game's controller, closes the emulator on the stop combo, closes the console windows |
| `PS2-Emulator-Instructions.md` | The player guide |

## Notes

- Use only games and BIOS files that you own.
- The mod looks for this folder as `PS2VI` in the game folder. The old folder name `custom-radios` still works.
- Tested on Windows 11 with PCSX2 2.8.2 and an Xbox layout pad.
