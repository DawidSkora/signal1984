extends GutTest
## DayManager M3 contract: phases, power, teletype, tape_listened, report gate.

const SaveGuard: GDScript = preload("res://tests/unit/save_guard.gd")

var _dm: DayManager
var _guard: RefCounted


func before_each() -> void:
	_guard = SaveGuard.new()
	_guard.call(&"backup")
	GameState.completed_interactions.clear()
	watch_signals(GameEvents)


func after_each() -> void:
	_guard.call(&"restore")


func _make_day(report_id: String) -> DayConfig:
	var d := DayConfig.new()
	d.required_interactions = [&"never_done"] as Array[StringName]
	d.set(&"report_timeline_id", report_id)
	return d


func _start(report_id: String) -> void:
	_start_day(_make_day(report_id))


func _start_day(d: DayConfig) -> void:
	_dm = DayManager.new()
	_dm.start_on_ready = false
	_dm.days = [d] as Array[DayConfig]
	add_child_autofree(_dm)
	_dm.start_day(0)


func _tape(id: StringName) -> TapeData:
	var t := TapeData.new()
	t.tape_id = id
	return t


func test_intro_is_a_line_call_not_a_radio_transmission() -> void:
	var d: DayConfig = _make_day("")
	d.intro_timeline_id = "intro_d1"
	_start_day(d)
	assert_eq(_dm.state, DayManager.State.INTRO)
	assert_signal_emitted_with_parameters(GameEvents, "line_call_requested", ["intro_d1"])
	assert_signal_not_emitted(GameEvents, "radio_transmission_requested")


func test_intro_end_goes_active() -> void:
	var d: DayConfig = _make_day("")
	d.intro_timeline_id = "intro_d1"
	_start_day(d)
	GameEvents.radio_transmission_ended.emit("intro_d1")
	assert_eq(_dm.state, DayManager.State.ACTIVE)
	assert_true(GameState.completed_interactions.has(&"transmission:intro_d1"))


func test_start_emits_intro_phase() -> void:
	var d: DayConfig = _make_day("")
	d.intro_timeline_id = "intro_d1"
	_start_day(d)
	assert_signal_emitted_with_parameters(GameEvents, "phase_changed", [&"intro"])


func test_start_emits_teletype_message_id() -> void:
	var d: DayConfig = _make_day("")
	d.teletype_message_id = "teletype_day01"
	_start_day(d)
	assert_signal_emitted_with_parameters(GameEvents, "teletype_message_requested", ["teletype_day01"])


func test_start_emits_powered_by_default() -> void:
	_start_day(_make_day(""))
	assert_signal_emitted_with_parameters(GameEvents, "power_changed", [true])


func test_start_emits_unpowered_when_day_starts_unpowered() -> void:
	var d: DayConfig = _make_day("")
	d.set(&"starts_unpowered", true)
	_start_day(d)
	assert_signal_emitted_with_parameters(GameEvents, "power_changed", [false])


func test_maintenance_task_restores_power_on_unpowered_day() -> void:
	var d: DayConfig = _make_day("")
	d.set(&"starts_unpowered", true)
	d.maintenance_task_id = &"fuses_replaced"
	_start_day(d)
	GameEvents.interaction_completed.emit(&"fuses_replaced")
	assert_signal_emitted_with_parameters(GameEvents, "power_changed", [true])


func test_completion_enters_sleep_phase_without_day_completed() -> void:
	_start("")
	GameEvents.interaction_completed.emit(&"never_done")
	assert_eq(_dm.state, DayManager.State.COMPLETED)
	assert_signal_emitted_with_parameters(GameEvents, "phase_changed", [&"sleep"])
	assert_signal_not_emitted(GameEvents, "day_completed")


func test_tape_listened_completes_tape_interaction() -> void:
	_start("")
	GameEvents.emit_signal(&"tape_listened", _tape(&"n01"))
	assert_signal_emitted_with_parameters(GameEvents, "interaction_completed", [&"tape:n01"])


func test_tape_playback_finished_no_longer_completes_tape() -> void:
	_start("")
	GameEvents.tape_playback_finished.emit(_tape(&"n01"))
	assert_signal_not_emitted(GameEvents, "interaction_completed")


func test_report_blocked_until_tasks_done() -> void:
	var d: DayConfig = _make_day("report_d1")
	d.tape_id = &"n01"
	_start_day(d)
	GameEvents.emit_signal(&"report_requested")
	assert_signal_not_emitted(GameEvents, "line_call_requested")


func test_report_allowed_once_gate_open() -> void:
	var d: DayConfig = _make_day("report_d1")
	d.tape_id = &"n01"
	_start_day(d)
	GameEvents.interaction_completed.emit(&"tape:n01")
	GameEvents.emit_signal(&"report_requested")
	assert_signal_emitted_with_parameters(GameEvents, "line_call_requested", ["report_d1"])


func test_second_report_request_is_ignored_while_first_pending() -> void:
	_start("report_d1")
	GameEvents.emit_signal(&"report_requested")
	GameEvents.emit_signal(&"report_requested")
	assert_signal_emit_count(GameEvents, "line_call_requested", 1)


func test_report_guard_resets_on_start_day() -> void:
	_start("report_d1")
	GameEvents.emit_signal(&"report_requested")
	_dm.start_day(0)
	GameEvents.emit_signal(&"report_requested")
	assert_signal_emit_count(GameEvents, "line_call_requested", 2)
