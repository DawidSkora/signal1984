class_name LighthouseBeam
extends Node3D
## Rotating lighthouse pivot: sweeps rotation.y 0..TAU with a looping Tween (no _process).

@export var period_s: float = 11.0
@export var active: bool = true
## Cone mesh of the beam (hidden while inactive).
@export var beam: Node3D
## Optional spot light (no shadows).
@export var spot: Light3D

var _tween: Tween


func _ready() -> void:
	set_active(active)


## Starts or stops the sweep and shows/hides the beam and spot.
func set_active(on: bool) -> void:
	active = on
	_kill_tween()
	if beam != null:
		beam.visible = on
	if spot != null:
		spot.visible = on
	if on and period_s > 0.0:
		rotation.y = 0.0
		_tween = create_tween().set_loops()
		_tween.tween_property(self, "rotation:y", TAU, period_s).from(0.0)


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
