class_name LogbookProp
extends Node
## The physical logbook: disappears once Central received it (Dialogic signal
## `logbook_sent`, forwarded as GameEvents.dialogue_signal).

const SENT_SIGNAL: String = "logbook_sent"
const FLAG: String = "logbook_sent"

@export var prop: Node3D


func _ready() -> void:
	GameEvents.dialogue_signal.connect(_on_dialogue_signal)
	GameEvents.day_started.connect(_on_day_started)


func _on_dialogue_signal(argument: String) -> void:
	if argument != SENT_SIGNAL:
		return
	GameState.set_flag(FLAG, true)
	if prop != null:
		prop.hide()


func _on_day_started(_day_index: int) -> void:
	if prop != null:
		prop.visible = not bool(GameState.get_flag(FLAG, false))
