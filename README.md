# PS2VI

Starts a PS2 emulator from the TV console in Vodka (or Larp). Press **X** on your controller in the JoyStation menu of your TV. The emulator opens on its game list full screen, you pick a game, and you play. Hold **LB + RB + L3 + R3** to stop: the emulator saves its state, closes, and the game gets the pad and the focus back.

The folder holds the TV mod, which draws the console page and starts the launcher when you press **X** on your controller, and the helper files that start the emulator. On the first TV page, **X** on your controller starts the program named in `TV-App.txt` instead of that minigame, and the pad goes to that program while it runs.

The TV mod is from **bbc-mods** (GPL-3.0-or-later). See [CREDITS.md](CREDITS.md).

## What you need

- Vodka or Larp
- PCSX2 from <https://pcsx2.net/downloads/>
- Your own BIOS file
- Your own legally owned game files

This project ships no games and no BIOS files.

## Install

1. Copy this folder into your game folder, so you have `D:\Vodka\PS2VI\` or `D:\Larp\PS2VI\`.
2. Close the game.
3. Double-click `Setup.cmd`.
4. Pick the folder that holds `pcsx2-qt.exe`.
5. Pick the folder that holds your games.

The setup points every file at those two folders, and copies the TV mod into the game folder. Run it again if you move the emulator.

Once everything is set up, open Jason's JoyStation. When his 3 games menu loads, press **X** on your controller to open your PS2.

When you are ready to exit the emulator, press and hold **LB + RB + L3 + R3**. This autosaves, turns off the PS2 and gets you back to the big game.

Full steps, including the cover art, are in [PS2-Emulator-Instructions.md](PS2-Emulator-Instructions.md).

## Files

| File | What it does |
| --- | --- |
| `Setup.cmd` | Starts the setup |
| `Setup-PCSX2.ps1` | Asks for the emulator folder and the games folder, then points every file at them |
| `GTA3-On-TV.cmd` | Starts PCSX2 on its game list and keeps it full screen on top of the game |
| `Emulator-Window.ps1` | Removes the window border and fills the screen |
| `Watch-Pad.ps1` | Reads the pad, holds the game's controller, closes the emulator on the stop combo, closes the console windows |
| `TV-App.txt` | Names the program that **X** on your controller starts on the first TV page |
| `TV-App-Window.txt` | Sets where that program window goes on your screen |
| `PS2-Emulator-Instructions.md` | The player guide |
| `modfiles\` | The TV mod from bbc-mods: `xinput1_4.dll`, `bbc_mods.dll`, `mods\custom_radio.dll` |
| `PS2VI-tv-mod.patch` | The TV changes on top of bbc-mods, as a source patch |
| `CREDITS.md` | Credit and licence notes |
| `LICENSE-GPL-3.0.txt` | The licence of the bbc-mods files |

## Notes

- Use only games and BIOS files that you own.
- The mod looks for this folder as `PS2VI` in the game folder. The old folder name `custom-radios` still works.
- Copying the TV mod replaces `xinput1_4.dll` and `bbc_mods.dll` in the game folder, as bbc-mods does. Keep a copy of the ones you have now if you use other mods.
- Tested on Windows 11 with PCSX2 2.8.2 and an Xbox layout pad.
