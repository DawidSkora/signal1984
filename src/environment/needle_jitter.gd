class_name NeedleJitter
extends Node
## Analogue meter needle that never sits still: small random wobble around its rest angle,
## stronger while a station is locked. Rotation only (position belongs to the dial display).

@export var target: Node3D
@export var idle_amplitude_deg: float = 0.6
@export var locked_amplitude_deg: float = 2.2
@export var step_min_s: float = 0.06
@export var step_max_s: float = 0.22
@export var start_powered: bool = true

var _base_z: float = 0.0
var _locked: bool = false
var _powered: bool = false
var _timer: Timer
var _tween: Tween


func _ready() -> void:
	if target != null:
		_base_z = target.rotation.z
	_timer = Timer.new()
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(_on_timer_timeout)
	GameEvents.power_changed.connect(set_powered)
	GameEvents.frequency_locked.connect(_on_frequency_locked)
	GameEvents.frequency_lost.connect(_on_frequency_lost)
	set_powered(start_powered)


## Public for tests/debug.
func set_powered(powered: bool) -> void:
	_powered = powered
	if powered:
		_timer.start(step_max_s)
	else:
		_timer.stop()
		_kill_tween()
		if target != null:
			target.rotation.z = _base_z


func get_amplitude_deg() -> float:
	if not _powered:
		return 0.0
	return locked_amplitude_deg if _locked else idle_amplitude_deg


func _kill_tween() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null


func _on_timer_timeout() -> void:
	if target == null or not _powered:
		return
	var amp: float = deg_to_rad(get_amplitude_deg())
	var step: float = randf_range(step_min_s, step_max_s)
	_kill_tween()
	_tween = create_tween()
	_tween.tween_property(target, "rotation:z", _base_z + randf_range(-amp, amp), step)
	_timer.start(step)


func _on_frequency_locked(_frequency_mhz: float) -> void:
	_locked = true


func _on_frequency_lost() -> void:
	_locked = false
