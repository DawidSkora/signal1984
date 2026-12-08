extends GutTest
## FrequencyDialDisplay: pointer x offset follows the frequency across the band.

const BASE := Vector3(1.0, 2.0, 3.0)

var _pointer: Node3D
var _dial: FrequencyDialDisplay


func before_each() -> void:
	_pointer = Node3D.new()
	_pointer.position = BASE
	add_child_autofree(_pointer)
	_dial = FrequencyDialDisplay.new()
	_dial.pointer = _pointer
	_dial.config = TunerConfig.new()
	add_child_autofree(_dial)


func test_min_frequency_puts_pointer_at_min_offset() -> void:
	_dial.show_frequency(88.0)
	assert_almost_eq(_pointer.position.x, BASE.x + _dial.min_offset, 0.0001)


func test_max_frequency_puts_pointer_at_max_offset() -> void:
	_dial.show_frequency(108.0)
	assert_almost_eq(_pointer.position.x, BASE.x + _dial.max_offset, 0.0001)


func test_middle_frequency_puts_pointer_at_middle() -> void:
	_dial.show_frequency(98.0)
	var mid: float = lerpf(_dial.min_offset, _dial.max_offset, 0.5)
	assert_almost_eq(_pointer.position.x, BASE.x + mid, 0.0001)


func test_below_band_clamps_to_min() -> void:
	_dial.show_frequency(50.0)
	assert_almost_eq(_pointer.position.x, BASE.x + _dial.min_offset, 0.0001)


func test_above_band_clamps_to_max() -> void:
	_dial.show_frequency(150.0)
	assert_almost_eq(_pointer.position.x, BASE.x + _dial.max_offset, 0.0001)


func test_other_axes_are_untouched() -> void:
	_dial.show_frequency(108.0)
	assert_eq(_pointer.position.y, BASE.y)
	assert_eq(_pointer.position.z, BASE.z)


func test_reacts_to_frequency_changed_event() -> void:
	GameEvents.frequency_changed.emit(108.0)
	assert_almost_eq(_pointer.position.x, BASE.x + _dial.max_offset, 0.0001)
