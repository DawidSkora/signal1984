class_name RoomPowerLights
extends Node
## Dims the room lights while the power is out (GameEvents.power_changed).

@export var lights: Array[Light3D] = []
@export var powered_energy: float = 1.0
@export var unpowered_energy: float = 0.25


func _ready() -> void:
	GameEvents.power_changed.connect(set_powered)


## Public for tests/debug.
func set_powered(powered: bool) -> void:
	var energy: float = powered_energy if powered else unpowered_energy
	for light: Light3D in lights:
		if light != null:
			light.light_energy = energy
