class_name WallClock
extends Node
## Wall clock component: turns the hands (local Z) on GameEvents.clock_time_changed.

@export var hour_hand: Node3D
@export var minute_hand: Node3D


func _ready() -> void:
	GameEvents.clock_time_changed.connect(set_time)


## Public for tests/debug. Clockwise rotation = negative local Z angle.
func set_time(hour: int, minute: int) -> void:
	if hour_hand != null:
		hour_hand.rotation.z = -TAU * (float(hour % 12) + float(minute) / 60.0) / 12.0
	if minute_hand != null:
		minute_hand.rotation.z = -TAU * float(minute) / 60.0
