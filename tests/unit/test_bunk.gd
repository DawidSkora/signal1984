extends GutTest
## Bunk: holding the area button for hold_time_s requests sleep.

class FakeButton extends Node3D:
	signal button_pressed(button: Variant)
	signal button_released(button: Variant)

var _bunk: Bunk
var _button: FakeButton


func before_each() -> void:
	_button = FakeButton.new()
	add_child_autofree(_button)
	_bunk = Bunk.new()
	_bunk.button = _button
	_bunk.hold_time_s = 0.1
	add_child_autofree(_bunk)
	watch_signals(GameEvents)


func test_default_hold_time() -> void:
	var fresh: Bunk = autofree(Bunk.new())
	assert_eq(fresh.hold_time_s, 1.5)


func test_hold_completed_requests_sleep() -> void:
	_bunk.hold_completed()
	assert_signal_emitted(GameEvents, "sleep_requested")


func test_holding_button_requests_sleep() -> void:
	_button.button_pressed.emit(_button)
	await wait_seconds(0.3)
	assert_signal_emitted(GameEvents, "sleep_requested")


func test_press_alone_does_not_request_sleep_immediately() -> void:
	_button.button_pressed.emit(_button)
	assert_signal_not_emitted(GameEvents, "sleep_requested")


func test_release_before_hold_time_cancels() -> void:
	_button.button_pressed.emit(_button)
	_button.button_released.emit(_button)
	await wait_seconds(0.3)
	assert_signal_not_emitted(GameEvents, "sleep_requested")


func test_second_hold_after_cancel_still_works() -> void:
	_button.button_pressed.emit(_button)
	_button.button_released.emit(_button)
	_button.button_pressed.emit(_button)
	await wait_seconds(0.3)
	assert_signal_emit_count(GameEvents, "sleep_requested", 1)
