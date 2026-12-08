class_name FrequencyDialDisplay
extends Node
## Component: slides a dial pointer along its local X axis to show the tuned frequency.
## Listens to GameEvents.frequency_changed; owns no state besides the pointer's base position.

@export var pointer: Node3D
@export var config: TunerConfig
## Pointer offset (meters, local X) at the band's lowest frequency.
@export var min_offset: float = -0.14
## Pointer offset (meters, local X) at the band's highest frequency.
@export var max_offset: float = 0.14

var _base_position: Vector3 = Vector3.ZERO


func _ready() -> void:
	if config == null:
		config = TunerConfig.new()
	if pointer != null:
		_base_position = pointer.position
	GameEvents.frequency_changed.connect(_on_frequency_changed)


## Public so tests/debug can drive it without VR.
func show_frequency(mhz: float) -> void:
	if pointer == null:
		return
	var cfg: TunerConfig = config if config != null else TunerConfig.new()
	var t: float = clampf(inverse_lerp(cfg.min_frequency_mhz, cfg.max_frequency_mhz, mhz), 0.0, 1.0)
	pointer.position = _base_position + Vector3(lerpf(min_offset, max_offset, t), 0.0, 0.0)


func _on_frequency_changed(frequency_mhz: float) -> void:
	show_frequency(frequency_mhz)
