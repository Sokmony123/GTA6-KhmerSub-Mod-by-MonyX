# Changelog

## v5.5.1 - Works with car and bike mods (newer mod tool)

- Installer and uninstaller popups are plain Windows popups again, English only (like V5.4.4).
- The first popup lists the supported launchers; Darner is not supported.
- Mod tool updated to vicerpf 0.17.1 (was 0.7.0): it can rebuild car and bike add-on mods made with newer vicerpf. Tested in the game with the Multivia bike on Larp More Better; on the Vodka setup only the install and uninstall were tested.
- The Khmer translation is unchanged from V5.5.

## v5.5 - More natural Khmer + 3 more launchers

- Changed or improved 28,585 Khmer lines after a targeted contextual review covering meaning, natural Khmer, relationship pronouns, slang and translation errors.
- 8 scene texts now show the right meaning.
- The installer and updater now recognise Vodka Continued, Amer and Suspect (Classic engine). Darner is not supported.
- Installer popups in Khmer (then English), in a slightly bigger Khmer font.
- New 'KhmerSub Uninstall.bat' in the launcher's mods folder; it works without the ZIP.
- Only one install at a time; a stopped install or uninstall is detected on the next run and repaired when it is safe; the finished archives are checked before "Installed!".

## v5.4.4 - Dialogue corrections

- Revised 620 Khmer lines, including character dialogue, forms of address, jokes and slang.

## v5.4.3 — More natural Khmer dialogue

- Updated 1,230 Khmer entries since V5.4.2.
- Refined how couples, friends and strangers address each other, including Jason and Lucia. When the listener is unclear, more lines leave out the pronoun.
- Improved slang, jokes, flirting and nightclub dialogue. Installation and updates work the same way as before.

## v5.4.2 — 2026-12-27 — More natural Khmer dialogue

- Revised 6,969 Khmer entries since V5.4.1, including Jason and Lucia’s use of បង / អូន and how characters address strangers.
- Adjusted profanity and reactions to fit the scene, including surprise, panic, pain and frustration.
- Updated the installer and uninstaller version labels. The existing updater still works the same way.

## v5.4.1 — 2026-12-26: Natural "wild" lines

- The "wild" lines sound natural now (210 Khmer lines, words only). The installer and updater work the same as in V5.4.

## v5.4 — 2026-12-25: Safer words when we're not sure who is talking

- 13,691 Khmer lines fixed since V5.3.2, words only.
- The blunt "yeah" (អើ) is softer when normal people talk.
- More Jason and Lucia lines cleaned up. We still can't confirm every one of their lines, so some may still be wrong.
- When we can't tell who is speaking or listening, "you" is left out or made polite, so nobody sounds rude by accident.
- The installer and updater work the same as in V5.3.2.

## v5.3.2 — 2026-12-25: The right words for who is talking to whom

- 13,515 Khmer lines fixed since V5.3, words only.
- Jason and Lucia now call each other បង / អូន in talk, calls and texts, in the lines where we know they are talking to each other.
- More Jason and Lucia lines fixed in prison visits, car races and arguments.
- Friends, Uncle Brian, Lori, Mia and other known pairs use the right words for who is speaking to whom.
- Many short lines said by several people no longer say "I" or "you".
- The installer and updater work the same as in V5.3.

## v5.3 — 2026-12-25: More of the game in Khmer

- 965 more texts in Khmer that were still in English: the arcade games (lighthouse, zombie, sci-fi shooter, hunting), spoken lines, songs, help and mission texts, vehicle and weapon descriptions, shop and item names.
- 101 lines fixed in the lighthouse arcade game.
- Still in English on purpose: the settings menu, music names, some signs and short vehicle names.
- The installer and updater work the same as in V5.2.1.
- Tested only with GTA VI Xbox build 1.0.2.1 on PC: played with Larp More Better 0.8.1; on Vodka Launcher 0.9.2 the installer and updater were tested.

## v5.2.1 — 2026-12-25: More natural "you"

- 23,545 Khmer lines fixed since V5.2.
- Polite and neutral speakers no longer say ឯង for "you": it is left out when the meaning is clear, or it becomes អ្នក. ឯង stays for kids, jokes and trash-talk; insults and threats keep អញ / ហ្អែង.
- New wording for lines like "You crossed the line" and an angry "Excuse me?".
- The installer and updater work the same as in V5.2.
- Tested only with GTA VI Xbox build 1.0.2.1 on PC: played with Larp More Better 0.8.1; on Vodka Launcher 0.9.2 the installer and updater were tested.

## v5.2 — 2026-12-25: Politer, more correct Khmer

- 14,840 Khmer lines fixed since V5.1 (checked and approved by MonyX).
- Big clean-up of អញ / ហ្អែង in lines where the person should speak politely.
- Wrong meanings fixed, mostly in social posts.
- Launchers: Larp More Better is now recommended; Vodka Launcher 0.9.2 is still supported. The installer and updater work the same as in V5.1.
- Tested only with GTA VI Xbox build 1.0.2.1 on PC, with Larp More Better 0.8.1 and Vodka Launcher.

## v5.1 — 2026-12-25: Larp More Better support + natural "sorry"

- New: works with **Larp More Better** as well as Vodka Launcher. The installer finds which launcher you picked. On Larp More Better, Clean Launch must be OFF. Tested in the game on one PC only (Larp More Better 0.8.1, GTA VI Xbox build 1.0.2.1).
- Larp More Better gets a fixed mod loader (`files\vicerpf_lmb\vicerpf_mods.dll`, unofficial: loader v0.2.6 + DarthPotato's fix, MIT, with its LICENSE and THIRD_PARTY_NOTICES.md). If an official loader is there, it is replaced and a backup is kept; an unknown loader is only replaced after you say yes. Vodka Launcher keeps the official loader.
- 2,348 lines where "sorry" was written as an English sound are now natural Khmer (សុំទោស, សូមអភ័យទោស, សោកស្ដាយ, យ៉ាប់មែន... by meaning).
- Installer: if the picked folder holds more than one launcher, it lists them and asks you to choose one; the uninstall popup now says "Remove the Khmer from…".
- Installer and updater: now ask for 25 GB free for updates too (before, an update asked for only about 5 GB, but the new archives are written before the old ones are deleted).
- `KhmerSub Update.bat` works on Larp More Better too, and an install made with an older version on a Larp More Better folder is moved to the Larp setup on update.
- Thanks to DarthPotato (loader fix), Ethan Aldrich / 0x000NULL (vicerpf and the mod loader), FrosttysBots (VicePeds) and Tsuda Kageyu (MinHook).

## v5.0.1 — 2026-12-25: Urgent pronoun fix

- Urgent: fixes words that were used for the wrong person (បង / អូន mixed up, or mixed with ហ្អែង).
- 13,489 Khmer lines fixed since V5.0 (15 hotfix batches, each checked and approved by MonyX).
- Sound notes in dialogue (like [laughs]) are now in Khmer.
- Tested only with GTA VI Xbox build 1.0.2.1 on PC with Vodka Launcher.

## v5.0 — 2026-12-24: Full review finished

- The full review is finished: all 1,618 review files reviewed. 43,496 Khmer lines improved since V4.5.1.
- Every change was checked before import (game codes, broken text, pronoun flips); risky lines were read by hand.
- Pronouns: crew / hustler to the boss = ខ្ញុំ / បង; police and guards never អញ / ហ្អែង; everyday "please" = ជួយ…ផង / …ទៅ.
- Weapon menu words: Magazine = បង់គ្រាប់, stock = ស្វាយកាំភ្លើង, Health = ឈាម, Equip = បំពាក់, Attachments = គ្រឿងបំពាក់, and more.
- Hidden invisible characters and ។ removed from game text.
- Tested only with GTA VI Xbox build 1.0.2.1 on PC with Vodka Launcher.

## v4.5.1 — 2026-12-23: Gun names, car names and weapon stats

- Gun and car names fixed: 51 gun names (like Girardi ES9) and 655 vehicle names showed random Khmer text from other lines, because the game's Italian files point them at a missing text page. They now show their real names.
- Car model names stay English (Dodo, Mallard, Intruder...); car descriptions stay Khmer.
- Weapon stats fixed: Damage = កម្លាំងបាញ់, Accuracy = បាញ់ចំ, Handling = ការបញ្ជា, Range = ចម្ងាយបាញ់.
- Golf clubs: ដំបងវាយកូនហ្គោល, ដំបងហ្គោល Driver / Iron / Wedge.
- Tested only with GTA VI Xbox build 1.0.2.1 on PC with Vodka Launcher.

## v4.5 — 2026-12-23: Swear words and car menus

- 10,050 lines improved since V4.4.
- "Damn" now fits the moment: អូហូ (impressed), អូយ (sympathy), យី / ហ៊ើយ (annoyed), ជុយ (teasing), ចុយម្រាយ only for real anger.
- Old swear words (ចុយម៉ែ, ចង្រៃយ៍, ចោលម្សៀត) replaced with today's slang.
- Insults cleaned up: dickhead = អាថោកទាប, son of a bitch = អាកូនឆ្កែ, dick = ក្ត.
- Car and motorbike menu words fixed (rims = យ៉ាន់, headlights, performance, handling, respray and more).
- "live", country music and country club (ក្លឹបហ្គោល) fixed.
- Phone spelling fixed (ទូរសព្ទ).
- 338 of 1,533 review files reviewed so far. The translation is still not 100% perfect.
- Tested only with GTA VI Xbox build 1.0.2.1 on PC with Vodka Launcher.

## v4.4 — 2026-12-23: Review update

- 6,613 lines improved since V4.3.2: gang / street talk 1,625, story / mission dialogue 1,338, civilians 685, mission objectives 664, social media / phone 659, mixed UI / descriptions / posts 538, story cutscenes 414, police / dispatch 405, UI / items / names 182, minigames 103.
- Gemini reviewed the translation again and Claude checked every line Gemini changed. Test on 24 random files (7,200 lines): Gemini changed 1,046 lines and was right 95% of the time; Claude found 53 wrong lines and fixed all of them.
- 269 of 1,533 review files (about 18%) are reviewed so far; the rest are still in progress. The translation is still not 100% perfect.
- "Bitch": to a man = អាញី, to a woman = មីឆ្កែ / មីចង្រៃ, gender unknown = អាឆ្កែ.
- Installer and updater popups now always open in front of the black window (before, "Installed!" could hide behind it and the window looked stuck).
- Tested only with GTA VI Xbox build 1.0.2.1 on PC with Vodka Launcher.
- Larp More Better launcher: planned, but not possible yet. The mod loader can't attach to the game under Larp More Better (a known problem other modders have too). We'll update when a fixed loader is out; use Vodka Launcher for now.

## v4.3.2 — 2026-12-22: Rule check fixes

- 83 lines fixed after a rule check of the translation (pronouns and word choices checked against our style rules).
- Everything else is the same as V4.3.1.

## v4.3.1 — 2026-12-22: Lover and police lines

- 985 lines fixed, mostly dialogue.
- Lovers (including Jason ↔ Lucia) now use បង / អូន the whole line, also in phone texts and social media posts; no more អញ / ឯង or ខ្ញុំ mixed in (299 lines).
- Police, prison guard and prisoner lines sound more natural (155 lines).
- More dialogue fixed from the line-by-line review.

## v4.3 — 2026-12-22: Big dialogue update

- About 9,200 lines improved, mostly dialogue.
- More natural swear words and insults.
- More natural ឯង / ហ្អែង between characters.
- Wrong meanings fixed in many story lines.
- More dialogue updates will come in later versions.
- The installer is the same as V4.2.1 (English, easier folders, progress, KhmerSub Update.bat, Telegram), with a better time-left estimate and a clearer free-space message.

## v4.2.1 — 2026-12-22: Easier install + one-click updates

- **The installer is English only** (messages and windows), so it is easy for everyone to read.
- **Easier folders:** pick the main folder (for example `C:\Games\Grand Theft Auto VI` or `C:\Games\Vodka Launcher`) and it finds the `game` and `mods` folders inside (it never searches anywhere else).
- **Shows progress:** percent done, the current step and the time left, so you know it is not stuck.
- **KhmerSub Update.bat** is added to your Vodka Launcher `mods` folder. Double-click it to check for a newer version; it asks first, then downloads and installs it with the same folders.
- **Telegram group:** [t.me/MonyXMod](https://t.me/MonyXMod) opens after installing, and a short reminder appears on the start-up health warning screen in Khmer mode. Report wrong translations and suggest better Khmer words there.
- The rest of the Khmer text is the same as V4.2.
## v4.2 — 2026-12-22: Story dialogue fixes

- Corrected story lines that had a wrong meaning or sounded unnatural.
- Replaced old swear words in these lines with natural Khmer street slang.
- More natural ឯង / ហ្អែង between characters.
- This is a small update. A bigger dialogue update is coming in V4.3.
- Only story dialogue changed; menus, fonts and the installer work the same as V4.1. Tested only with GTA VI Xbox build 1.0.2.1 on PC with Vodka Launcher.

## v4.1 — 2026-12-22: tips, map popups, weapons and buttons

- **Loading-screen tips:** all 101 rewritten by hand in easy, natural Khmer. Common game words stay English (Stats, Focus, Loadout, Tag, App). Tips always say អ្នក to the player.
- **Map mission popups:** 223 rewritten ("your place" → ផ្ទះអ្នក). Fixed typos (គាង → នាង) and wrong words (Wyman is a car mechanic, not a plane mechanic).
- **Weapon descriptions:** 135 rewritten. Sniper, Shotgun, SMG, Revolver, Suppressor and Camo stay English. Shorter phrases so text isn't cut off on the weapon wheel.
- **Button prompts:** ចុច (press), ចុចជាប់ (hold), លែង (release), ចុចញាប់ៗ (tap repeatedly). Help text uses អ្នក.
- **Mixed pronouns:** about 50 more lines that mixed អ្នក with អញ/ឯង now use one style.
- **Clearer space warning:** the download is only about 30 MB, but you need about 25 GB free (the mod system rebuilds about 20 GB of game archives in the `mods` folder). Uninstalling gives the space back.
- Still about 98.6% of the game text in Khmer. Tested only with GTA VI Xbox build 1.0.2.1 on PC with Vodka Launcher.

## v4.0 — 2026-12-22: GTAVI KhmerSub by MonyX (Fan-Made), big improvement

- **New name:** GTAVI KhmerSub by MonyX (Fan-Made).
- **Lovers:** a man says បង and calls his partner អូន (she does the reverse), and couples no longer say អញ/ហ្អែង to each other outside real fights. About 1,600 adult and intimate lines were fixed.
- **Character pronoun table:** about 630 lines. Jason and Lucia say បង/អូន; Brian is ពូ, Lori is មីង; older or important people are លោក/អ្នកស្រី.
- **Strangers and elders:** about 500 lines changed to polite ខ្ញុំ/អ្នក/លោក/អ្នកស្រី. People switch to អញ/ហ្អែង only when angry or fighting. Friends keep អញ/ឯង.
- **Mixed lines fixed:** about 440 lines that mixed polite and rough pronouns now use one style.
- **Swear words and rough words, all changed:**
  - The filler swear ម៉ែវា is removed from all 30,492 lines that had it.
  - New exclamations: ចុយម្រាយ! (Fuck!/Damn!), ងាប់ហើយ! (Oh shit!), ចុយយក្ស! (Holy shit!), បោះចោលទៅ! (Fuck this!), ឡូយមែន! (Hell yeah!), អត់ដាច់ខាត! (Hell no!), យី! (dang).
  - Questions: ស្អី / អ្នកណាគេ in place of "what the fuck / who the hell".
  - "Fuck you" → អាចុយម្រាយ!/មីចុយម្រាយ! by target, or ទៅងាប់ទៅ! (about 2,800 lines). ម៉ែហ្អែង appears only for real "your mom" lines.
  - Insults by target gender: អាថោកទាប/មីថោកទាប (asshole), អាសំរាម (bastard), អាញី (bitch said to a man).
- Still about 98.6% of the game text in Khmer. Tested only with GTA VI Xbox build 1.0.2.1 on PC with Vodka Launcher.
- Known issue: the game text doesn't say who is talking to whom, so a few pronouns or genders can still be wrong. Please report them with a screenshot.

## v3.0 — 2026-12-22 (first public download of the native Khmer translation)

- **Khmer is its own choice in the language list** ("Khmer", shown as ភាសាខ្មែរ in Khmer mode). It takes the Italian slot.
- **English stays the default, and Polish and the other languages are back to normal.** V2's "English = Khmer, Polski = English" setup is gone. Only Italian is unavailable while Khmer is installed.
- **Fixed broken letters in titles, tabs and button labels.** The game writes those in CAPITALS, which turned some Khmer syllables into others (ការ → កាយ, ប → ម) or dropped vowels. Every Khmer syllable now uses a code with no capital form.
- The Settings menu stays **English** in Khmer mode. "Settings" is **ការកំណត់** in the pause menu and the phone.
- The phone's Space button says **ចុចចូល**.
- Word fixes, for example ប្រព័ន្ធ and អ្នកតំបន់.
- **The installer no longer searches your PC.** You choose the GTA VI `game` folder and the Vodka Launcher `mods` folder yourself, with clear Khmer and English steps. Uninstall works the same way.
- Still nothing extra to install: no Python. About 98.6% of the game text is Khmer. Tested only with GTA VI Xbox build 1.0.2.1 on PC with Vodka Launcher.
- Known issues are unchanged: បង/អូន by gender, manners toward elders, lovers sometimes saying អញ/ហ្អែង/ឯង, some adult-language lines.

## v2.0 — 2026-12-22 (never released as a download, replaced by v3.0)

- **New approach:** Khmer is now built into the game's own text and fonts. No overlay box, no ViceHook needed.
- **English setting = Khmer**, **Polski setting = English text**. Voices stay English.
- About **98.8%** of the game text in Khmer: menus, phone, messages, emails, items, mission objectives and story subtitles.
- **One-click install** (`Install Khmer.bat`) and uninstall (`Uninstall Khmer.bat`). Nothing extra to install: it uses Windows PowerShell and the bundled vicerpf 0.7.0 (MIT).
- The installer reads the player's **own** game files. The download contains **no game files and no game text**, only our Khmer translation and patches.
- Needs about **25 GB free** (the mod system rebuilds about 20 GB of archives in Vodka Launcher's `mods` folder). The game folder is never changed.
- Tested only with GTA VI Xbox build 1.0.2.1 on PC with Vodka Launcher.
- Known issues: បង/អូន by gender, manners toward elders, lovers sometimes saying អញ/ហ្អែង/ឯង, some adult-language lines not smooth yet. Fixes are coming.
- Translation made with help from AI tools (Gemini free tier) and checked by MonyX. Inspired by Noobie GMK.
- V1 (KhmerSubs box overlay) is no longer updated; its files stay in the repository for history.
## v1.1.0-beta.1 — 2026-12-20

- Published an updated free install package and source release. The Lua overlay logic is unchanged from v1.0-beta; the manifest version and project progress notes are updated.
- Mission dialogue imports are complete through chunk 1201. Chunk 1201 has 300/300 lines; all 133 chunks in the latest import are complete.
- Main worksheet: 150,009 of 323,915 rows translated (46.31%). Minigame worksheet: 95 of 1,769 rows translated (5.37%).
- Latest import reported 0 review flags. The local game install reports 185,663 Khmer lines across eight TSV files.
- Translation data remains private and is not included in either download.
- Free-tier Gemini translation; slang, tone, and phrasing may need review. Inspired by Noobie GMK. A voice mod remains a possible future project, not part of this release.

## v1.0-beta — 2026-12-20

- First public beta source package for the Khmer subtitle overlay.
- Includes subtitle and objective overlay code, a missing-line catcher, settings, and the Kantumruy Pro font with its OFL notice.
- Tested with VODKA Launcher and ViceHook 0.21.0 on the PC-running Xbox build 1.0.2.1.
- Translation tables and extracted game text are not included.
- Free ready-to-install ZIP and free MIT-licensed source are available from the GitHub release.
- Translation uses Gemini's free-tier model for this beta; slang and tone may be awkward or inaccurate and still need community review.
- Progress snapshot (2026-12-20): 96,902 of 268,035 unique English lines have completed Khmer entries (36.2%).
- Inspired by Noobie GMK. A possible voice-mod project is planned for later and is not part of this release.
