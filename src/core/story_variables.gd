class_name StoryVariables
extends RefCounted
## Pure data helpers for the story variables shared by Dialogic and GameState
## (CLAUDE.md table, GDD section 5). No Dialogic access here.

## name -> default value.
const VARIABLES: Dictionary = {
	"current_day": 1,
	"trust_central": 0,
	"signal_attunement": 0,
	"tape_clues_found": 0,
	"math_key_fragments": 0,
	"albatros_contact": 0,
	"escape_arranged": false,
	"nowak_fate_known": false,
	"kept_logbook": false,
}


## Returns the value converted to the default's type, or null when incompatible.
static func coerce(value: Variant, default_value: Variant) -> Variant:
	if typeof(value) not in [TYPE_INT, TYPE_BOOL, TYPE_FLOAT]:
		return null
	if typeof(default_value) == TYPE_BOOL:
		return bool(value)
	return int(value)
