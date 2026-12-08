extends GutTest
## DayManager night sequence: COMPLETED -> sleep -> night -> event -> morning -> next day.

const SaveGuard: GDScript = preload("res://tests/unit/save_guard.gd")

var _dm: DayManager
var _guard: RefCounted


func before_each() -> void:
	_guard = SaveGuard.new()
	_guard.call(&"backup")
	GameState.completed_interactions.clear()
	GameState.current_day_index = 0
	watch_signals(GameEvents)


func after_each() -> void:
	_guard.call(&"restore")


func _night_state() -> int:
	return int(DayManager.State.get("NIGHT", -99))


func _day(night_id: String) -> DayConfig:
	var d := DayConfig.new()
	d.required_interactions = [&"never_done"] as Array[StringName]
	d.night_timeline_id = night_id
	return d


func _start(night_id: String, day_count: int = 2) -> void:
	_dm = DayManager.new()
	_dm.start_on_ready = false
	var list: Array[DayConfig] = []
	for i: int in day_count:
		list.append(_day(night_id))
	_dm.days = list
	add_child_autofree(_dm)
	_dm.start_day(0)


func _to_night(night_id: String, day_count: int = 2) -> void:
	_start(night_id, day_count)
	GameEvents.interaction_completed.emit(&"never_done")
	GameEvents.emit_signal(&"sleep_requested")


func test_sleep_when_completed_enters_night() -> void:
	_to_night("night_d1")
	assert_eq(int(_dm.state), _night_state())
	assert_signal_emitted_with_parameters(GameEvents, "night_started", [0])


func test_sleep_ignored_when_not_completed() -> void:
	_start("night_d1")
	GameEvents.emit_signal(&"sleep_requested")
	assert_eq(_dm.state, DayManager.State.ACTIVE)
	assert_signal_not_emitted(GameEvents, "night_started")


func test_second_sleep_request_is_ignored() -> void:
	_to_night("night_d1")
	GameEvents.emit_signal(&"sleep_requested")
	assert_signal_emit_count(GameEvents, "night_started", 1)


func test_night_event_requests_night_timeline_on_radio() -> void:
	_to_night("night_d1")
	GameEvents.emit_signal(&"night_event_ready")
	assert_signal_emitted_with_parameters(GameEvents, "radio_transmission_requested", ["night_d1"])


func test_night_not_ended_before_timeline_ends() -> void:
	_to_night("night_d1")
	GameEvents.emit_signal(&"night_event_ready")
	assert_signal_not_emitted(GameEvents, "night_ended")


func test_night_ends_when_timeline_ends() -> void:
	_to_night("night_d1")
	GameEvents.emit_signal(&"night_event_ready")
	GameEvents.radio_transmission_ended.emit("night_d1")
	assert_signal_emitted_with_parameters(GameEvents, "night_ended", [0])


func test_night_without_timeline_ends_immediately() -> void:
	_to_night("")
	GameEvents.emit_signal(&"night_event_ready")
	assert_signal_not_emitted(GameEvents, "radio_transmission_requested")
	assert_signal_emitted_with_parameters(GameEvents, "night_ended", [0])


func test_night_timeline_already_done_ends_immediately() -> void:
	GameState.completed_interactions.append(&"transmission:night_d1")
	_to_night("night_d1")
	GameEvents.emit_signal(&"night_event_ready")
	assert_signal_not_emitted(GameEvents, "radio_transmission_requested")
	assert_signal_emitted_with_parameters(GameEvents, "night_ended", [0])


func test_night_event_ignored_outside_night() -> void:
	_start("night_d1")
	GameEvents.emit_signal(&"night_event_ready")
	assert_signal_not_emitted(GameEvents, "radio_transmission_requested")
	assert_signal_not_emitted(GameEvents, "night_ended")


func test_morning_completes_day() -> void:
	_to_night("")
	GameEvents.emit_signal(&"night_event_ready")
	GameEvents.emit_signal(&"morning_ready")
	assert_signal_emitted_with_parameters(GameEvents, "day_completed", [0])


func test_morning_starts_next_day() -> void:
	_to_night("")
	GameEvents.emit_signal(&"night_event_ready")
	GameEvents.emit_signal(&"morning_ready")
	assert_signal_emitted_with_parameters(GameEvents, "day_started", [1])
	assert_eq(GameState.current_day_index, 1)


func test_morning_after_last_day_finishes_game() -> void:
	_to_night("", 1)
	GameEvents.emit_signal(&"night_event_ready")
	GameEvents.emit_signal(&"morning_ready")
	assert_eq(_dm.state, DayManager.State.FINISHED)
	assert_signal_emitted(GameEvents, "all_days_completed")


func test_morning_ignored_when_not_in_night() -> void:
	_start("")
	GameEvents.emit_signal(&"morning_ready")
	assert_signal_not_emitted(GameEvents, "day_completed")
