# PlayStation 2 on the TV

This mod starts a PlayStation 2 emulator from the TV console. You press **X** on the third TV page, pick a game from the emulator's game list, and play it full screen. Hold **LB + RB + L3 + R3** to stop.

You need the emulator, a BIOS file and your own game files. The mod does not supply games.

## 1. Download the emulator

1. Open <https://pcsx2.net/downloads/>.
2. Download the Windows version of PCSX2.
3. Install it, for example to `D:\PCSX2`.

Keep the folder in mind. The setup asks for it in step 2.

## 2. Run the setup

1. Open the folder `PS2VI` in your game folder.
2. Double-click `Setup.cmd`.
3. In the window that opens, pick the folder that holds `pcsx2-qt.exe`. Press **Cancel** to type the path instead.
4. Pick the folder that holds your games. Press **Cancel** to use `Roms` inside the emulator folder. The setup makes that folder for you.

The setup also copies the TV mod into your game folder, so the X press works.

The setup writes the emulator path into these files:

| File | Change |
| --- | --- |
| `GTA3-On-TV.cmd` | Starts the emulator from the folder you picked |
| `Watch-Pad.ps1` | Reads the emulator log from that folder |
| `PCSX2.ini` | Scans your games folder |

Run `Setup.cmd` again if you move the emulator to another folder.

## 3. Add your games and a BIOS file

1. Put your own legally owned PlayStation 2 games in the games folder from step 2 (`.iso`, `.bin` or `.chd`).
2. Use your own BIOS file, copied from your own PlayStation 2 console.
3. Put the `.bin` file in the `bios` folder inside the emulator folder.
4. Open PCSX2. In **Settings > BIOS**, pick that file.

## 4. Set the emulator up from inside the game

Start the emulator the way a player does, so you change the same settings the TV uses.

1. Start Vodka (or Larp).
2. Drive to the TV, open the console, go to the third page.
3. Press **X**. The emulator opens on its game list, full screen and on top of the game.
4. In PCSX2, open **Settings > Game List** and press **Scan**. Your games appear.
5. Change what you need: graphics renderer, controller, memory card, sound.
6. Hold **LB + RB + L3 + R3** to close the emulator and go back to the game.

The mod sets these options for you. Leave them as they are:

- Start full screen
- Default to the game list
- Save the state when the emulator closes
- Do not ask to confirm when closing
- Hide the main window while a game runs

## 5. Get cover art

1. Open PCSX2 (from the TV page, or on its own).
2. Open **Tools > Cover Downloader**.
3. Paste this address for the 3D covers:

   ```
   https://raw.githubusercontent.com/xlenore/ps2-covers/main/covers/3d/${serial}.png
   ```

4. Tick **Use Serial File Names**.
5. Press **Start**. Wait until it finishes.

PCSX2 finds each game by its serial number and saves the picture in its `covers` folder. The game list shows the new art at once.

For flat covers, use this address instead:

```
https://raw.githubusercontent.com/xlenore/ps2-covers/main/covers/default/${serial}.jpg
```

## 6. Play

1. Press **X** on the TV page.
2. Pick a game with the pad.
3. Play.
4. Hold **LB + RB + L3 + R3** to stop. The emulator saves its state and closes, the game gets the pad back, and you return to Vodka.

Next time you start the same game, PCSX2 can load the saved state, so you continue where you stopped.

## Files

| File | What it does |
| --- | --- |
| `Setup.cmd` | Starts the setup |
| `Setup-PCSX2.ps1` | Asks for the emulator folder and the games folder, then points every file at them |
| `GTA3-On-TV.cmd` | Starts PCSX2 on its game list and keeps it full screen on top of the game |
| `Emulator-Window.ps1` | Removes the window border and fills the screen |
| `Watch-Pad.ps1` | Reads the pad, holds the game's controller, closes the emulator on the stop combo, closes the console windows |
| `PS2-Emulator-Instructions.md` | This file |

## Notes

- Use only games and BIOS files that you own.
- A cover that is missing in the collection stays empty. You can add your own picture to the `covers` folder as `<serial>.png`.
