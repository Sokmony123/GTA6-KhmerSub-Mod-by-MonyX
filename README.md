# Gta 6 KhmerSub - Mod by MonyX

**Version 1.0 Beta** · English subtitle overlay in Khmer for GTA VI

This is a personal fan-made mod project by MonyX. It draws Khmer translations over the game's English subtitle text because the tested game font does not render Khmer glyphs correctly.

## Compatibility

- **Tested:** GTA VI Xbox build running on PC, build 1.0.2.1, with **VODKA Launcher** and ViceHook 0.21.0.
- **Other launchers and game builds:** not tested; compatibility is unknown.
- This is an unofficial community project and is not affiliated with Rockstar Games, VODKA Launcher, or ViceHook.

## What is included

- `mod/KhmerSubs/main.lua` — subtitle and objective overlay, missing-line catcher, and display settings.
- `mod/KhmerSubs/manifest.ini` and `settings.txt` — ViceHook mod metadata and default settings.
- `mod/KhmerSubs/KantumruyPro.ttf` — Khmer-capable font, distributed with its OFL notice.
- `tools/build-local-data.ps1` — makes small TSV files from a local translation-memory CSV.

**The repository does not include game archives, extracted game text, translation tables, or MonyX's translation memory.** The Lua mod needs local `khmer_1.tsv`, `khmer_2.tsv`, and later files containing `English<TAB>Khmer` pairs to display translated lines. The build tool creates those from a CSV you already have permission to use.

The mod source is licensed under the MIT License in `LICENSE`. The font remains under its included SIL Open Font License notice.

## Install

1. Install ViceHook using its own instructions. This project does not redistribute ViceHook files.
2. Copy the contents of `mod/KhmerSubs/` into `Vodka Launcher\mods\scripts\KhmerSubs\`.
3. Build or provide your own `khmer_*.tsv` files and place them in that same folder.
4. Start the game through VODKA Launcher and turn subtitles on in the game settings.

The mod displays a `KhmerSubs ready: N Khmer lines` message after loading. `PAGE UP` toggles the overlay. The `END` key toggles the missing-line catcher. See the source comments and the project handover for detailed development notes.

## Build local translation data

The CSV must have `english_text`, `khmer_translation`, and `status` columns. Only rows with `status` set to `done` and non-empty English and Khmer are included. Output is written to `local-build/`, not to the game or launcher folders.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build-local-data.ps1 -Memory .\my-private-translation-memory.csv
```

Review the generated TSV files before copying them into the mod folder. Do not commit private translation memory or generated game text to this repository.

## Known limits

- The overlay covers English subtitles; it does not replace the game's native subtitle font.
- HUD objective text is supported where a matching Khmer translation exists. Help prompts such as “Press E to…” are not exposed by the current ViceHook Lua API.
- The mod reads subtitle data from game memory. A game update can change the address and require a compatibility update.
- Untranslated lines remain English and can be captured locally for later translation.
- This beta has not been tested with other launchers, other game versions, or every display resolution.

## Version

**v1.0-beta** is the first public beta of the mod code and overlay. Translation tables are intentionally kept out of the public release.
