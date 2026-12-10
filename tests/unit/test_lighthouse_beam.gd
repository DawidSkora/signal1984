extends GutTest
## LighthouseBeam: looping sweep, set_active toggles rotation and visibility.

var _pivot: LighthouseBeam
var _beam: Node3D
var _spot: SpotLight3D


func before_each() -> void:
	_pivot = LighthouseBeam.new()
	_pivot.period_s = 1.0
	_beam = Node3D.new()
	_spot = SpotLight3D.new()
	_pivot.add_child(_beam)
	_pivot.add_child(_spot)
	_pivot.beam = _beam
	_pivot.spot = _spot
	add_child_autofree(_pivot)


func test_rotation_advances_when_active() -> void:
	var start: float = _pivot.rotation.y
	await wait_seconds(0.25)
	assert_ne(_pivot.rotation.y, start)


func test_set_active_false_stops_rotation() -> void:
	await wait_seconds(0.1)
	_pivot.set_active(false)
	var frozen: float = _pivot.rotation.y
	await wait_seconds(0.25)
	assert_eq(_pivot.rotation.y, frozen)


func test_set_active_false_hides_beam_and_spot() -> void:
	_pivot.set_active(false)
	assert_false(_beam.visible)
	assert_false(_spot.visible)


func test_set_active_true_resumes_rotation_and_shows() -> void:
	_pivot.set_active(false)
	await wait_seconds(0.05)
	var frozen: float = _pivot.rotation.y
	_pivot.set_active(true)
	assert_true(_beam.visible)
	assert_true(_spot.visible)
	await wait_seconds(0.25)
	assert_ne(_pivot.rotation.y, frozen)
