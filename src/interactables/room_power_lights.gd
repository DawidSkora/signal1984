class_name RoomPowerLights
extends Node
## Dims the room lights while the power is out (GameEvents.power_changed).

@export var lights: Array[Light3D] = []
@export var powered_energy: float = 1.0
@export var unpowered_energy: float = 0.25
## Emissive meshes (lamp bulbs) that glow with the lights; each keeps its own material copy.
@export var bulbs: Array[GeometryInstance3D] = []
@export var bulb_powered_energy: float = 4.0
@export var bulb_unpowered_energy: float = 0.3

var _bulb_materials: Array[StandardMaterial3D] = []


func _ready() -> void:
	for bulb: GeometryInstance3D in bulbs:
		if bulb != null and bulb.material_override is StandardMaterial3D:
			var mat: StandardMaterial3D = (bulb.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
			bulb.material_override = mat
			_bulb_materials.append(mat)
	GameEvents.power_changed.connect(set_powered)


## Public for tests/debug.
func set_powered(powered: bool) -> void:
	var energy: float = powered_energy if powered else unpowered_energy
	for light: Light3D in lights:
		if light != null:
			light.light_energy = energy
	var glow: float = bulb_powered_energy if powered else bulb_unpowered_energy
	for mat: StandardMaterial3D in _bulb_materials:
		mat.emission_energy_multiplier = glow
