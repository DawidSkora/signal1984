class_name IrregularBlinker
extends Node
## Status lamp that blinks with uneven on/off times (old relay logic), only while powered.
## Drives the emission of the target's own material_override copy.

@export var target: GeometryInstance3D
@export var on_energy: float = 3.0
@export var off_energy: float = 0.15
@export var on_min_s: float = 0.08
@export var on_max_s: float = 0.6
@export var off_min_s: float = 0.4
@export var off_max_s: float = 3.5
@export var start_powered: bool = true

var _material: StandardMaterial3D
var _timer: Timer
var _lit: bool = false
var _powered: bool = false


func _ready() -> void:
	if target != null and target.material_override is StandardMaterial3D:
		_material = (target.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
		target.material_override = _material
	_timer = Timer.new()
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(_on_timer_timeout)
	GameEvents.power_changed.connect(set_powered)
	set_powered(start_powered)


## Public for tests/debug.
func set_powered(powered: bool) -> void:
	_powered = powered
	_lit = false
	_apply()
	if powered:
		_timer.start(randf_range(off_min_s, off_max_s))
	else:
		_timer.stop()


func is_lit() -> bool:
	return _lit


func get_energy() -> float:
	return on_energy if _lit else off_energy


func _apply() -> void:
	if _material != null:
		_material.emission_energy_multiplier = get_energy() if _powered else 0.0


func _on_timer_timeout() -> void:
	if not _powered:
		return
	_lit = not _lit
	_apply()
	var wait: float = randf_range(on_min_s, on_max_s) if _lit else randf_range(off_min_s, off_max_s)
	_timer.start(wait)
