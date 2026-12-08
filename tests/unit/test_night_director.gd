extends GutTest
## NightDirector: clock signals and overlapping fades (short fade time; xr-tools fade may be a no-op headless).

var _nd: NightDirector


func before_each() -> void:
	_nd = NightDirector.new()
	_nd.fade_time_s = 0.05
	add_child_autofree(_nd)
	watch_signals(GameEvents)


func test_day_start_sets_morning_clock() -> void:
	GameEvents.day_started.emit(1)
	assert_signal_emitted_with_parameters(GameEvents, "clock_time_changed", [7, 0])


func test_night_started_sets_night_clock_and_signals_event() -> void:
	GameEvents.emit_signal(&"night_started", 0)
	await wait_seconds(0.6)
	assert_signal_emitted_with_parameters(GameEvents, "clock_time_changed", [3, 0])
	assert_signal_emitted(GameEvents, "night_event_ready")


func test_night_ended_signals_morning() -> void:
	GameEvents.emit_signal(&"night_ended", 0)
	await wait_seconds(0.4)
	assert_signal_emitted(GameEvents, "morning_ready")


func test_all_days_completed_supersedes_running_night_fade() -> void:
	GameEvents.emit_signal(&"night_started", 0)
	GameEvents.all_days_completed.emit()
	await wait_seconds(0.6)
	assert_signal_not_emitted(GameEvents, "night_event_ready")
