# Credits and licences

## bbc-mods

The files in `modfiles` come from **bbc-mods** by its authors:

- Project: <https://github.com/fxceless/bbc-mods>
- Licence: GNU General Public License, version 3 or later. The full text is in `LICENSE-GPL-3.0.txt`.

| File | What it is |
| --- | --- |
| `modfiles\xinput1_4.dll` | The loader. It forwards the pad calls and loads the mod below. |
| `modfiles\bbc_mods.dll` | The mod loader. It loads the DLLs in `mods`. |
| `modfiles\mods\custom_radio.dll` | The custom radio mod, with the TV changes that start this launcher |

The TV changes are a small patch on top of bbc-mods. The patch is in `PS2VI-tv-mod.patch`. To build the same DLL, get bbc-mods at the link above, apply the patch to `mods/custom-radio/src`, and run `cargo build --release --manifest-path mods/custom-radio/Cargo.toml`.

Source for this build: the bbc-mods project, plus `PS2VI-tv-mod.patch` in this folder. If you need it another way, open an issue on this project and I will send the changed sources.

Nothing else in bbc-mods is needed or included.

## The rest of PS2VI

The scripts and the guide in this folder are free to use and change. They call PCSX2, which has its own licence (LGPL-3.0) and is not included. Get PCSX2 from <https://pcsx2.net/downloads/>.
