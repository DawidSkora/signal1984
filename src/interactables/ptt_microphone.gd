class_name PttMicrophone
extends Node
## Service-line push-to-talk. A press requests the day's report call through
## GameEvents; presses are ignored while any transmission is running.
## Never touches Dialogic.

## xr-tools XRToolsInteractableAreaButton (typed Node3D so this parses without plugins).
@export var button: Node3D

var _busy: bool = false


func _ready() -> void:
	GameEvents.radio_transmission_started.connect(_on_started)
	GameEvents.radio_transmission_ended.connect(_on_ended)
	if button != null and button.has_signal(&"button_pressed"):
		button.connect(&"button_pressed", _on_button_pressed)


## Callable from tests/debug without VR.
func press() -> void:
	if _busy:
		return
	GameEvents.report_requested.emit()


func _on_button_pressed(_pressed_button: Variant = null) -> void:
	press()


func _on_started(_timeline_id: String) -> void:
	_busy = true


func _on_ended(_timeline_id: String) -> void:
	_busy = false
