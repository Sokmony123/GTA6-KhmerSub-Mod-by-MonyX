# Gta 6 KhmerSub - Mod by MonyX

**Version 1.1 Beta** · English subtitle overlay in Khmer for GTA VI

This is a free, open-source fan-made mod by MonyX. It draws Khmer translations over the game's English subtitle text because the tested game font does not render Khmer glyphs correctly.

## Why I made it

This project is inspired by [Noobie GMK](https://www.noobiegmksite.com), whose GTA VI work motivated me. I made this early version for my brother, who has trouble understanding English mission text. I did not want him to have to wait for a future PC release to follow the missions, so I started building a Khmer subtitle overlay for him. Thank you, Noobie GMK, for the inspiration.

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

The mod source is licensed under the MIT License in `LICENSE`, so others can use, modify, and share the source under that license. The font remains under its included SIL Open Font License notice. The install ZIP and source are free to download.

## Translation status and limits

- **Main worksheet:** 150,009 of 323,915 rows translated (**46.31%**), checked 2026-12-20.
- **Minigame worksheet:** 95 of 1,769 rows translated (**5.37%**), checked 2026-12-20.
- **Mission dialogue import:** completed through chunk 1201; chunk 1201 contains 300/300 imported lines. All 133 chunks in this import are complete. This does not mean the full game text corpus is finished.
- **Local game data:** the current install reports 185,663 Khmer lines across eight TSV files. Translation tables remain private and are not included in this public release.
- **Review status:** the latest import reports zero rows flagged for review.
- **Translation model:** this beta was translated with Gemini's free-tier model. It is a community test version, not a professionally reviewed translation.
- **Language quality:** much of the dialogue uses Khmer slang and casual speech. The meaning is generally understandable, but some slang, tone, pronouns, jokes, and phrasing may be awkward or inaccurate. Corrections and better Khmer translations are welcome.
- **Future work:** a voice mod is a possible later project; it is not included in v1.1 Beta.

## Choose how to use the project

### Option 1: Install the mod files (translation TSVs required)

Download `KhmerSubs-v1.1.0-beta.1.zip` from the v1.1 Beta release assets. Extract it and copy the included `KhmerSubs` folder into `Vodka Launcher\mods\scripts\`. Install ViceHook separately using its own instructions; this project does not redistribute ViceHook files.

The public ZIP contains the Lua mod, settings, and font, but no translation tables. You must add `khmer_*.tsv` files to `Vodka Launcher\mods\scripts\KhmerSubs\` before Khmer translations appear. Without those files, the mod has no English-to-Khmer line mappings to display. The font is already included; it is not a substitute for the TSV files.

### Option 2: Download and modify the source

Download the repository source ZIP from the release or clone this repository. The editable project is under `mod/KhmerSubs/`; `tools/build-local-data.ps1` builds local TSV files from your private translation memory. The mod source is MIT licensed; the font has its own SIL Open Font License notice. Review the file licenses before redistributing a modified package.

After either option, start the game through VODKA Launcher and enable subtitles in the game settings.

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

**v1.1.0-beta.1** is the second public beta. The release provides two free choices: a ready-to-install mod ZIP and the editable open-source code. Translation tables and private translation memory are intentionally kept out of both downloads.
