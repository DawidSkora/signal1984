class_name TitleMenu
extends Control
## Title menu (inside the board viewport): New Game / Continue via GameEvents.

## Presses within this window are ignored (see TerminalChoiceButton: one trigger
## pull through xr-tools pointer + Viewport2Din3D can press a button twice on Quest).
const DEBOUNCE_MS: int = 300

@export var new_game_button: Button
@export var continue_button: Button

var _last_press_ms: int = -DEBOUNCE_MS


func _ready() -> void:
	if continue_button != null:
		continue_button.disabled = not GameState.has_save()
		continue_button.pressed.connect(_on_continue_pressed)
	GameEvents.all_days_completed.connect(_on_all_days_completed)
	if new_game_button != null:
		new_game_button.pressed.connect(_on_new_game_pressed)


func _debounced() -> bool:
	var now: int = Time.get_ticks_msec()
	if now - _last_press_ms < DEBOUNCE_MS:
		return true
	_last_press_ms = now
	return false


func _on_new_game_pressed() -> void:
	if not _debounced():
		GameEvents.new_game_requested.emit()


func _on_continue_pressed() -> void:
	if not _debounced():
		GameEvents.continue_requested.emit()


## Continue on a finished save: nothing left to continue (the board stays visible).
func _on_all_days_completed() -> void:
	if continue_button != null:
		continue_button.disabled = true
