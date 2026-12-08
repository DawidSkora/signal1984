class_name NightDirector
extends Node
## Presents the night: fade out, jump the wall clock to the night hour, fade in,
## then hands control back to DayManager through GameEvents. No _process; tweens only.
##
## The xr-tools fade is a static on XRToolsFade; the script is loaded at runtime
## so this file parses (and the signals still fire, after short timers) without it.

const FADE_SCRIPT: String = "res://addons/godot-xr-tools/effects/fade.gd"
const FALLBACK_DELAY_S: float = 0.1

@export var fade_time_s: float = 1.5
@export var night_hour: int = 3
@export var morning_hour: int = 7

var _fade_script: Script = null
var _tween: Tween = null
## Incremented per fade; a superseded fade returns false instead of hanging.
var _seq: int = 0
var _faded: bool = false


func _ready() -> void:
	if ResourceLoader.exists(FADE_SCRIPT):
		_fade_script = load(FADE_SCRIPT) as Script
	GameEvents.night_started.connect(_on_night_started)
	GameEvents.night_ended.connect(_on_night_ended)
	GameEvents.day_started.connect(_on_day_started)
	GameEvents.all_days_completed.connect(_on_all_days_completed)


func _on_night_started(_day_index: int) -> void:
	if not await _fade(0.0, 1.0):
		return
	GameEvents.clock_time_changed.emit(night_hour, 0)
	if not await _fade(1.0, 0.0):
		return
	GameEvents.night_event_ready.emit()


func _on_night_ended(_day_index: int) -> void:
	if await _fade(0.0, 1.0):
		GameEvents.morning_ready.emit()


func _on_day_started(_day_index: int) -> void:
	GameEvents.clock_time_changed.emit(morning_hour, 0)
	_fade_in_if_faded()


## The game ended after the last morning: do not leave the player in black.
func _on_all_days_completed() -> void:
	_fade_in_if_faded()


func _fade_in_if_faded() -> void:
	if _faded:
		_fade(1.0, 0.0)


## Tweens the fade alpha. Returns true when it ran to the end, false when a newer
## fade superseded it (the caller must then stop its sequence). Short timer without xr-tools.
func _fade(from_alpha: float, to_alpha: float) -> bool:
	_seq += 1
	var my_seq: int = _seq
	_faded = _faded or to_alpha > 0.0
	# A killed tween never emits finished: its awaiting caller is simply abandoned.
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if _fade_script == null:
		await get_tree().create_timer(FALLBACK_DELAY_S).timeout
	else:
		var tween: Tween = create_tween()
		_tween = tween
		tween.tween_method(_set_alpha, from_alpha, to_alpha, fade_time_s)
		await tween.finished
	if my_seq != _seq:
		return false
	_faded = to_alpha > 0.0
	return true


func _set_alpha(alpha: float) -> void:
	_fade_script.call(&"set_fade", self, Color(0.0, 0.0, 0.0, alpha))
