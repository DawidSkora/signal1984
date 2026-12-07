class_name DayConfig
extends Resource
## Data definition of a single in-game day/chapter. One .tres per day in data/days/.
## DayManager reads these; NO day-specific logic is allowed in scripts.

@export var day_index: int = 0
@export var title: String = ""

@export_group("Dialogic")
## Timeline played when the day starts (optional, e.g. a wake-up monologue).
@export var intro_timeline_id: String = ""
## Timeline played as a radio transmission once the tuner locks on the target.
@export var radio_timeline_id: String = ""

@export_group("Radio")
@export_range(88.0, 108.0, 0.1, "suffix:MHz") var target_frequency_mhz: float = 98.0
@export_range(0.05, 2.0, 0.05, "suffix:MHz") var frequency_tolerance_mhz: float = 0.3

@export_group("Progression")
## IDs that must be reported via GameEvents.interaction_completed before the day ends.
## See naming convention in game_events.gd (radio_tuned, tape:<id>, transmission:<id>).
@export var required_interactions: Array[StringName] = []
## If true, DayManager immediately starts the next day after completion.
@export var auto_advance: bool = false


func has_radio_target() -> bool:
	return not radio_timeline_id.is_empty()


func is_on_target(frequency_mhz: float) -> bool:
	return absf(frequency_mhz - target_frequency_mhz) <= frequency_tolerance_mhz
