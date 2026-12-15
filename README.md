# Hekili (3.3.5a backport)

Your next ability, on screen, for every class. **World of Warcraft 3.3.5a** (ChromieCraft / AzerothCore).

**Version 3.3.5-1.3.0** - backport by Saranwrap

> I am not the original author of this addon. Hekili is made by Hekili and its contributors ([github.com/Hekili/hekili](https://github.com/Hekili/hekili)). This is a backport of its Wrath of the Lich King Classic version to the 3.3.5a client.

## Features

- Shows the next abilities to use for your class and talents, updated as you fight
- Picks the priority from your talents
- Big cooldowns in their own display, interrupts when your target casts
- Shows the key each ability is bound to on your action bars
- AOE recommendations as soon as you hit several enemies
- Works out of the box, no setup needed
- Hide Out of Combat: one check box in `/hek` > General, or in the minimap button menu
- All 10 classes:

| Class | Specializations |
| --- | --- |
| Death Knight | Blood, Frost (two versions), Unholy |
| Druid | Balance, Feral DPS, Feral Tank |
| Hunter | Beast Mastery, Marksmanship, Survival |
| Mage | Arcane, Fire, Frost |
| Paladin | Holy, Protection, Retribution (two versions) |
| Priest | Shadow |
| Rogue | Assassination, Combat |
| Shaman | Elemental / Restoration DPS, Enhancement |
| Warlock | Affliction, Demonology, Destruction |
| Warrior | Arms, Fury, Protection |

## Install

1. Close the game.
2. Copy the `Hekili` folder into `Interface\AddOns` and keep its name.
3. Start the game.

**Updating:** close the game, delete the old `Hekili` folder completely (and any `Hekili-main` folder from an older download), then copy in the new one. The game only loads new files after a full restart, not after `/reload`.

Do not install another version of Hekili (retail or Classic) at the same time.

## Displays

| Display | What it shows |
| --- | --- |
| Primary | Your rotation: the next ability (large icon) and the two after |
| Cooldowns | Big cooldowns, left of Primary |
| AOE | The multi-target priority (Dual and Reactive display modes), right of Primary |
| Interrupts / Defensives | Only when set to show separately in Toggles |

Each icon shows its keybind. Move the displays with `/hek move`, lock them with `/hek lock`.

## Toggles

| Toggle | Default | Key |
| --- | --- | --- |
| Cooldowns | on, own display | Alt-Shift-R |
| Interrupts | on | Alt-Shift-I |
| Defensives | off | Alt-Shift-T |
| Display mode | automatic | Alt-Shift-N |
| Pause | | Alt-Shift-P |

## Commands

| Command | What it does |
| --- | --- |
| `/hek` (`/hekili`) | Open the settings |
| `/hek move`, `/hek lock` | Unlock the displays to move them, lock them again |
| `/hek enable`, `/hek disable` | Turn the addon on or off |
| `/hek set` | Your class options and toggles (e.g. `/hek set cooldowns on`) |
| `/hek priority` | Show or change the rotation |
| `/hek profile` | Show or change the active profile |

## Notes for 3.3.5

- Enemies are counted from the combat log (enemies you hit, or that hit you, in the last few seconds): nameplates cannot be read by addons on 3.3.5.
- Haste is your haste rating plus the common haste buffs.
- Boss fights are detected from the boss frames.
- Shaman weapon imbues are read from the weapon tooltip (English client).
- Shaman options: Chain Lightning on one enemy, Thunderstorm, Fire Nova and Magma Totem.
- Retail-only options (covenants, nameplate detection, SpellFlash, spell glows) are hidden.
- Updated built-in priorities replace the old ones at login. If you edited a built-in priority directly, make a copy of it first: copies are kept.
- SavedVariables: `HekiliDB`.

## Changes in 3.3.5-1.3.0

- Settings: check marks, drop-down text and buttons now show with UI skins and without
- New: **Hide Out of Combat**, in `/hek` > General and in the minimap button menu
- Faster: less work per frame and per combat log event, nothing is computed while the displays are hidden
- Removed code for spells, items and events that do not exist in 3.3.5
- Priorities updated: Mage (all), Warlock (all), Rogue (both), Hunter (all), Arms, Protection Warrior, Protection Paladin, Frost and Unholy Death Knight, Enhancement
- Fixed: Lua errors with Shadow Priest, Retribution and Protection Warrior, Death Knight runes, Marksmanship never picked from talents, Viper management off by default

## Issues

Report problems with this version at [github.com/saranwrap04/Hekili/issues](https://github.com/saranwrap04/Hekili/issues).

## Credits

- Hekili and the Hekili contributors: the addon, its engine and all class priorities.
- Libraries: Ace3, LibStub, CallbackHandler, LibSharedMedia, LibDBIcon, LibDataBroker, LibDualSpec, LibRangeCheck, LibSpellRange, LibCustomGlow, LibCompress, LibDeflate, LibTranslit, LibChatAnims (3.3.5 versions).
- Backport: Saranwrap - [github.com/saranwrap04](https://github.com/saranwrap04)
