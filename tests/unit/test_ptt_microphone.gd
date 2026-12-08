extends GutTest
## PttMicrophone: button press -> GameEvents.report_requested, ignored during transmissions.

class FakeButton extends Node3D:
	signal button_pressed(button: Node)


var _ptt: PttMicrophone


func before_each() -> void:
	_ptt = PttMicrophone.new()
	add_child_autofree(_ptt)
	watch_signals(GameEvents)


func test_press_emits_report_requested() -> void:
	_ptt.press()
	assert_signal_emitted(GameEvents, "report_requested")


func test_press_ignored_during_transmission() -> void:
	GameEvents.radio_transmission_started.emit("x")
	_ptt.press()
	assert_signal_not_emitted(GameEvents, "report_requested")


func test_press_works_again_after_transmission_ends() -> void:
	GameEvents.radio_transmission_started.emit("x")
	GameEvents.radio_transmission_ended.emit("x")
	_ptt.press()
	assert_signal_emitted(GameEvents, "report_requested")


func test_button_signal_triggers_report() -> void:
	var btn := FakeButton.new()
	add_child_autofree(btn)
	var mic := PttMicrophone.new()
	mic.button = btn
	add_child_autofree(mic)
	btn.button_pressed.emit(btn)
	assert_signal_emit_count(GameEvents, "report_requested", 1)


func test_null_button_is_safe() -> void:
	assert_null(_ptt.button)
	_ptt.press()
	assert_signal_emit_count(GameEvents, "report_requested", 1)
