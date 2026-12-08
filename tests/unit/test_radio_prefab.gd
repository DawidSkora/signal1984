extends GutTest
## Radio prefab wiring: tuner, dial display and pointer work together on start.

const PREFAB: PackedScene = preload("res://scenes/prefabs/radio_r108.tscn")

var _radio: Node
var _tuner: RadioTuner
var _dial: FrequencyDialDisplay
var _pointer: Node3D
var _base_x: float


func before_each() -> void:
	_radio = PREFAB.instantiate()
	_base_x = (_radio.get_node("Dial/Pointer") as Node3D).position.x
	add_child_autofree(_radio)
	await wait_frames(1)
	_tuner = _radio.get_node("RadioTuner") as RadioTuner
	_dial = _radio.get_node("FrequencyDialDisplay") as FrequencyDialDisplay
	_pointer = _radio.get_node("Dial/Pointer") as Node3D


func test_tuner_starts_at_88() -> void:
	assert_almost_eq(_tuner.frequency_mhz, 88.0, 0.001)


func test_pointer_starts_at_left_end() -> void:
	assert_almost_eq(_pointer.position.x, _base_x + _dial.min_offset, 0.0001)


func test_max_angle_moves_pointer_to_right_end() -> void:
	_tuner.set_angle(135.0)
	assert_almost_eq(_tuner.frequency_mhz, 108.0, 0.001)
	assert_almost_eq(_pointer.position.x, _base_x + _dial.max_offset, 0.0001)
