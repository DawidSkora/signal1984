class_name PhosphorFlicker
extends Node
## CRT phosphor glow: an additive quad over a screen whose alpha shimmers in small random
## steps, with a rare deeper dip (voltage sag). Cheap: one tween per step, no _process.
## Not tied to power_changed on purpose: the terminal runs on its own supply and must stay
## readable in the dark room before the fuses are repaired.

@export var target: GeometryInstance3D
@export var base_alpha: float = 0.08
@export var shimmer: float = 0.025
@export var dip_alpha: float = 0.02
@export_range(0.0, 1.0) var dip_chance: float = 0.04
@export var step_min_s: float = 0.05
@export var step_max_s: float = 0.18

var _material: StandardMaterial3D
var _timer: Timer
var _tween: Tween


func _ready() -> void:
	if target != null and target.material_override is StandardMaterial3D:
		_material = (target.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
		target.material_override = _material
	_timer = Timer.new()
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(_on_timer_timeout)
	_timer.start(step_max_s)


func get_alpha() -> float:
	return _material.albedo_color.a if _material != null else 0.0


## Next alpha for a given roll in [0, 1); public for tests.
func pick_alpha(roll: float) -> float:
	if roll < dip_chance:
		return dip_alpha
	return clampf(base_alpha + randf_range(-shimmer, shimmer), 0.0, 1.0)


func _on_timer_timeout() -> void:
	if _material == null:
		return
	var step: float = randf_range(step_min_s, step_max_s)
	var color: Color = _material.albedo_color
	color.a = pick_alpha(randf())
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_material, "albedo_color", color, step * 0.5)
	_timer.start(step)
