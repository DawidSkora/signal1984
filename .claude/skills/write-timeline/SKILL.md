---
name: write-timeline
description: Conventions for writing Dialogic 2 timelines (.dtl) for Signal 1984 - file location, IDs, characters, choices, variable changes, line length. Use whenever creating or editing dialogue.
---
# /write-timeline <timeline_id>

## Location and IDs
- `dialogic/timelines/<timeline_id>.dtl`. The IDs come from GDD §8 (`day01_radio`, `ending_cog`, ...). The file name equals the ID.
- Characters in `dialogic/characters/`: `dispatcher.dch` (Dispatcher 4), `nowak.dch`, `brekke.dch`, `echo.dch`, `marek.dch` (the player's choices and thoughts).

## Text syntax (Dialogic 2)
```
[signal arg="radio_static_burst"]
brekke: Korsør-7, Korsør-7, this is Albatros. You hear me, new man?
- Loud and clear, Captain.
	brekke: Good, good. Henryk, he never answer so fast.
- Who's Henryk?
	brekke: Your... how you say... predecessor.
set {albatros_contact} += 1
if {trust_central} >= 2:
	dispatcher: Your cooperation is noted, K-4.
else:
	dispatcher: Proceed with the procedure.
```
- Choices are lines starting with `- `, and their consequences are tab-indented below them.
- Variables are changed only with `set {var} += n`, `= true` and similar, using variables from the CLAUDE.md table. Every change must match GDD §5.1.
- Conditions: `if {var} >= n:` / `elif` / `else:`.
- Use the `[signal arg="..."]` event for cues the game reacts to (audio stingers, light flicker). Document new signal args in the timeline's header comment (`# ...`).

## Writing rules
- English, voice-actable, at most ~90 characters per line (VR terminal readability). Split long speeches.
- Voices: see GDD §3 and the narrative-designer agent's rules.
- Each line maps to one VO file: `vo_<character>_<timeline_id>_<nn>.ogg` (audio-designer naming).
- After writing, run the continuity-checker.
