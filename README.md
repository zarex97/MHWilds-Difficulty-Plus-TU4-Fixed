# Monster Difficulty Plus TU4 (BETA v2): fixed files

An updated copy of [Monster Difficulty Plus - Updated for TU4 (Beta)](https://www.nexusmods.com/monsterhunterwilds/mods/566) by **RexZakel**. It repairs the Yian Kut-Ku and Blangonga files after Monster Hunter Wilds' August 2026 update. NexusMod auto-guard gave a false positive for the files and they haven't answered me. So I am uploading this to GitHub. https://www.nexusmods.com/monsterhunterwilds/mods/5285

I tried contacting RexZakel, but got no answer fromPlease support the [original mod page](https://www.nexusmods.com/monsterhunterwilds/mods/566).

## What changed

Only these two files differ from version 1.42 of the mod (Latest version from **RexZakel**):

- `natives/STM/GameDesign/Enemy/Em0008/00/Data/Em0008_00_Param_Legendary.user.3` (Yian Kut-Ku)
- `natives/STM/GameDesign/Enemy/Em0022/00/Data/Em0022_00_Param_Legendary.user.3` (Blangonga)


## Install

1. Install [REFramework](https://www.nexusmods.com/monsterhunterwilds/mods/93).
2. Launch the game, open the REFramework menu, and check **Enable Loose File Loader** in the LooseFileLoader section.
3. Close the game.
4. Download the zip from [Releases](../../releases/latest) and extract its `natives` folder into the game's base directory.

To uninstall, delete the `Enemy` folder inside `natives`.

## REFramework menu version

`reframework/autorun/difficulty_plus.lua` and `reframework/autorun/difficulty_plus/data.lua` apply the mod from a script instead of the `natives` files, with one checkbox per change in the REFramework menu (Script Generated UI > Difficulty Plus). Settings are saved in `reframework/data/difficulty_plus.json`.

- Covers Rex's 1.42 tempered speed, health and wound values, plus the enrage, exhaustion and Guardian energy values from Rex's 1.3, which 1.4 dropped. Values Capcom changed since are left at the game's.
- Only the "enraged monsters hit harder" box raises damage.
- Use it instead of the `natives` folder, not with it, or switching health and tempered speed off has no effect.
- Not ported: Zoh Shia base health 9000 to 8000 from Rex's 1.3. 1.42 dropped it, and its Rathalos parts file is the game's own.

## Status

All players in a multiplayer session should use the same version of the mod. See the [original mod page](https://www.nexusmods.com/monsterhunterwilds/mods/566) for details.
## Shout outs
Given that this is just a fix of a previous mod, basically all credits goes towards RexZakel!
Rex, if you would like me to take down this mod please just say it!
## Possible updates on the future
I am thinking of adding customized sliders so you can adjust values as you see fit. I am also thinking of making monsters a bit faster, more powerful and tougher based on hp%, that should also help escalate difficulty. 
