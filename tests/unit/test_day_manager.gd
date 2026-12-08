extends GutTest
## DayManager state machine and report (line call) contract.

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
	_dm = DayManager.new()
	_dm.start_on_ready = false
	_dm.days = [_make_day(report_id)] as Array[DayConfig]
	add_child_autofree(_dm)
	_dm.start_day(0)


func test_start_without_intro_goes_active() -> void:
	_start("")
	assert_eq(_dm.state, DayManager.State.ACTIVE)


func test_start_emits_day_started() -> void:
	_start("")
	assert_signal_emitted_with_parameters(GameEvents, "day_started", [0])


func test_interaction_completion_removes_pending() -> void:
	_start("")
	GameEvents.interaction_completed.emit(&"never_done")
	assert_eq(_dm.state, DayManager.State.COMPLETED)


func test_report_requested_emits_line_call() -> void:
	_start("report_d1")
	GameEvents.emit_signal(&"report_requested")
	assert_signal_emitted_with_parameters(GameEvents, "line_call_requested", ["report_d1"])


func test_report_with_empty_id_does_nothing() -> void:
	_start("")
	GameEvents.emit_signal(&"report_requested")
	assert_signal_not_emitted(GameEvents, "line_call_requested")


func test_report_without_active_day_does_nothing() -> void:
	_dm = DayManager.new()
	_dm.start_on_ready = false
	_dm.days = [_make_day("report_d1")] as Array[DayConfig]
	add_child_autofree(_dm)
	GameEvents.emit_signal(&"report_requested")
	assert_signal_not_emitted(GameEvents, "line_call_requested")


func test_report_already_done_is_not_replayed() -> void:
	GameState.completed_interactions.append(&"transmission:report_d1")
	_start("report_d1")
	GameEvents.emit_signal(&"report_requested")
	assert_signal_not_emitted(GameEvents, "line_call_requested")


func test_radio_already_done_is_not_replayed_after_load() -> void:
	GameState.completed_interactions.append(&"transmission:radio_d1")
	_start("")
	_dm.current_day.radio_timeline_id = "radio_d1"
	_dm.current_day.target_frequency_mhz = 96.2
	GameEvents.frequency_locked.emit(96.2)  # RadioLock owns the dwell (test_radio_lock.gd).
	assert_signal_emitted_with_parameters(GameEvents, "interaction_completed", [&"radio_tuned"])
	assert_signal_not_emitted(GameEvents, "radio_transmission_requested")


func test_radio_not_done_is_requested() -> void:
	_start("")
	_dm.current_day.radio_timeline_id = "radio_d1"
	_dm.current_day.target_frequency_mhz = 96.2
	GameEvents.frequency_locked.emit(96.2)
	assert_signal_emitted_with_parameters(GameEvents, "radio_transmission_requested", ["radio_d1"])


func test_intro_already_done_starts_active() -> void:
	GameState.completed_interactions.append(&"transmission:intro_d1")
	_dm = DayManager.new()
	_dm.start_on_ready = false
	var d: DayConfig = _make_day("")
	d.intro_timeline_id = "intro_d1"
	_dm.days = [d] as Array[DayConfig]
	add_child_autofree(_dm)
	_dm.start_day(0)
	assert_eq(_dm.state, DayManager.State.ACTIVE)
	assert_signal_not_emitted(GameEvents, "radio_transmission_requested")
	assert_signal_not_emitted(GameEvents, "line_call_requested")

