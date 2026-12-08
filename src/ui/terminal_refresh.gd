class_name TerminalRefresh
extends Node
## Renders the terminal screen only while a transmission is running, then
## once more when it ends (final text / cleared layout).

# Mirrors XRToolsViewport2DIn3D.UpdateMode (plugin enum, kept as ints so this
# file parses without the plugin): 0 = ONCE, 2 = THROTTLED.
const UPDATE_ONCE: int = 0
const UPDATE_THROTTLED: int = 2

@export var screen: Node3D


func _ready() -> void:
	GameEvents.radio_transmission_started.connect(_on_started)
	GameEvents.radio_transmission_ended.connect(_on_ended)


func _on_started(_timeline_id: String) -> void:
	screen.set(&"update_mode", UPDATE_THROTTLED)


func _on_ended(_timeline_id: String) -> void:
	# Setting ONCE triggers one final redraw in the plugin.
	screen.set(&"update_mode", UPDATE_ONCE)
