class_name Bunk
extends Node
## Bunk component: hold the area button for `hold_time_s` to go to sleep.
## Whether sleeping is allowed is decided by DayManager (only after the day is done).

## XRToolsInteractableAreaButton (typed Node3D so the script parses without the plugin).
@export var button: Node3D
@export var hold_time_s: float = 1.5

var _timer: Timer


func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.wait_time = hold_time_s
	_timer.timeout.connect(hold_completed)
	add_child(_timer)
	if button == null:
		push_warning("Bunk: `button` is not set.")
		return
	if button.has_signal(&"button_pressed"):
		button.connect(&"button_pressed", _on_button_pressed)
	if button.has_signal(&"button_released"):
		button.connect(&"button_released", _on_button_released)


## Called when the hold finishes. Public so tests/debug can trigger it.
func hold_completed() -> void:
	_timer.stop()
	GameEvents.sleep_requested.emit()


func _on_button_pressed(_button: Variant = null) -> void:
	_timer.start(hold_time_s)


func _on_button_released(_button: Variant = null) -> void:
	_timer.stop()
