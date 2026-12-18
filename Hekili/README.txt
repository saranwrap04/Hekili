HEKILI for WoW 3.3.5a - version 3.3.5-1.3.1
Your next ability, on screen, for every class. Backport by Saranwrap.

I am not the original author of this addon. Hekili is made by Hekili and its contributors
(https://github.com/Hekili/hekili). This is a backport of its Wrath of the Lich King
Classic version to the 3.3.5a client (AzerothCore servers such as ChromieCraft).
Report problems with this version at https://github.com/saranwrap04/Hekili/issues


INSTALL
  1. Close the game.
  2. Copy the "Hekili" folder into <WoW folder>\Interface\AddOns\ and keep its name:
     the addon loads from it.
  3. Start the game.

  UPDATING
    Close the game and DELETE THE OLD "Hekili" FOLDER COMPLETELY, then copy in the new
    one. Also delete any "Hekili-main" folder from an older download, so only one copy
    is installed. Copying over the old folder can keep old files, and the game only
    loads new files after a full restart, not after /reload.

  Do not install another version of Hekili (retail or Classic) at the same time.


WHAT IT DOES
  - Shows the next abilities to use for your class and talents, updated as you fight.
  - Picks the priority from your talents (the tree with the most points).
  - Big cooldowns in their own display, interrupts when your target casts.
  - Shows the key each ability is bound to on your action bars.
  - AOE recommendations as soon as you hit several enemies.
  - Works out of the box: no setup needed.

  Death Knight  Blood, Frost (two versions), Unholy
  Druid         Balance, Feral DPS, Feral Tank
  Hunter        Beast Mastery, Marksmanship, Survival
  Mage          Arcane, Fire, Frost
  Paladin       Holy, Protection, Retribution (two versions)
  Priest        Shadow
  Rogue         Assassination, Combat
  Shaman        Elemental / Restoration DPS, Enhancement
  Warlock       Affliction, Demonology, Destruction
  Warrior       Arms, Fury, Protection


THE DISPLAYS
  Primary      your rotation: the next ability (large icon) and the two after.
               Middle of the screen, above the player cast bar.
  Cooldowns    big cooldowns (Fire Elemental Totem, Bloodlust, Icy Veins...). Left of Primary.
  AOE          the multi-target priority, in the Dual and Reactive display modes.
               Right of Primary.
  Interrupts / Defensives   only when set to show separately in Toggles.

  Each icon shows its keybind (1, S2 = Shift-2, CF = Ctrl-F...). Default action
  bars and the common bar addons are read, macros included. Messages such as "Cooldowns ON" appear
  at the top of the screen.

  MOVING THEM
    /hek move (out of combat), then left-click and drag a box. Right-click a box to open
    its settings. /hek lock when done: positions are saved.


TOGGLES
  Cooldowns     on, in their own display   Alt-Shift-R
  Interrupts    on                         Alt-Shift-I
  Defensives    off                        Alt-Shift-T
  Potions       off
  Display mode  automatic                  Alt-Shift-N
  Pause                                    Alt-Shift-P
  Change them in /hek > Toggles, with the keys, or from the minimap button (left-click).


SETTINGS
  /hek, a right-click on the minimap button, or Escape > Interface > AddOns > Hekili.
  - General: Hide Out of Combat (the displays only show in combat, while moving them
    and while the settings are open). Also in the minimap button menu (left-click).
  - Displays: size, icons, position, keybind text, border, captions, visibility.
  - Your class: rotation (or pick it by talents), rotation options, enemy counting.
  - Priorities: the rotations themselves (copy, edit, import, export). For advanced users.
  - Abilities / Gear and Items: turn one off, boss fights only, enemy count limits, its
    toggle (Cooldowns...), its keybind text.
  - Profiles: per character or shared, and per talent group (dual spec).


COMMANDS
  /hek                  open the settings (/hekili works too)
  /hek move, /hek lock  unlock the displays to move them, lock them again
  /hek enable, disable  turn the addon on or off
  /hek set              your class options and toggles (e.g. /hek set cooldowns on)
  /hek priority         show or change the rotation
  /hek profile          show or change the active profile


NOTES FOR 3.3.5
  - Enemies are counted from the combat log (enemies you hit, or that hit you, in the last
    few seconds): nameplates cannot be read by addons on 3.3.5.
  - Haste is your haste rating plus the common haste buffs.
  - Boss fights are detected from the boss frames.
  - Shaman weapon imbues are read from the weapon tooltip (English client).
  - Shaman options (/hek > Shaman, or the minimap button menu): Chain Lightning on one
    enemy (on), Thunderstorm (off), Fire Nova (on) and Magma Totem (on). Without its glyph,
    Thunderstorm knocks enemies back. Unchecking Magma Totem stops it from being recommended.
  - Retail-only options (covenants, nameplate detection, SpellFlash, spell glows) are hidden.
  - Updated built-in priorities replace the old ones at login (a message tells you which).
    If you edited a built-in priority directly, make a copy of it first: copies are kept.

  Settings are saved in WTF\Account\<ACCOUNT>\SavedVariables\Hekili.lua


CHANGES IN 3.3.5-1.3.1
  - Faster for mana users: a change in mana no longer starts an update every time.
    In a raid a caster's mana changes many times a second (regeneration, Replenishment,
    Judgement of Wisdom, Water Shield), which kept the addon updating at its highest
    rate for the whole fight. Mana now starts an update when it is under 20% or has
    moved by 5% since the last one; casts, auras and the regular updates still read it.
  - For even less CPU: /hek > your class > Performance > Limit Update Rate.


CHANGES IN 3.3.5-1.3.0
  - Settings: check marks, drop-down text and buttons now show with UI skins
    and without; every check box, drop-down and slider was checked.
  - New: Hide Out of Combat, in /hek > General and in the minimap button menu.
  - Faster: less work per frame and per combat log event, nothing is computed while
    the displays are hidden.
  - Removed code for spells, items and events that do not exist in 3.3.5.
  - Priorities updated: Mage (all), Warlock (all), Rogue (both), Hunter (all), Arms,
    Protection Warrior, Protection Paladin, Frost and Unholy Death Knight, Enhancement.
  - Fixed: Lua errors with Shadow Priest, Retribution and Protection Warrior, Death Knight
    runes, Marksmanship never picked from talents, Viper management off by default.


LINKS
  This version   https://github.com/saranwrap04/Hekili
  Issues         https://github.com/saranwrap04/Hekili/issues
  WotLK sims     https://wowlegacysims.github.io/sims/wotlk/all/

CREDITS
  Hekili and the Hekili contributors: the addon, its engine and all class priorities.
  Libraries: Ace3, LibStub, CallbackHandler, LibSharedMedia, LibDBIcon, LibDataBroker,
  LibDualSpec, LibRangeCheck, LibSpellRange, LibCustomGlow, LibCompress, LibDeflate,
  LibTranslit, LibChatAnims (3.3.5 versions).
