extends GutTest
## DayManager state machine and report (line call) contract.

var _dm: DayManager
var _saved_index: int
var _saved_done: Array[StringName]


func before_each() -> void:
	_saved_index = GameState.current_day_index
	_saved_done = GameState.completed_interactions.duplicate()
	GameState.completed_interactions.clear()
	watch_signals(GameEvents)


func after_each() -> void:
	GameState.current_day_index = _saved_index
	GameState.completed_interactions = _saved_done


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
