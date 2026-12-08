extends GutTest
## RadioLock: the dial must rest on the target for dwell_s before the station locks.

var _lock: RadioLock


func before_each() -> void:
	_lock = RadioLock.new()
	_lock.dwell_s = 0.2
	add_child_autofree(_lock)
	watch_signals(GameEvents)
	GameEvents.radio_target_changed.emit(96.2, 0.3)


func test_sweeping_past_target_does_not_lock() -> void:
	GameEvents.frequency_changed.emit(96.2)
	GameEvents.frequency_changed.emit(98.0)
	await wait_seconds(0.35)
	assert_signal_not_emitted(GameEvents, "frequency_locked")
	assert_false(_lock.is_locked())


func test_resting_on_target_locks_after_dwell() -> void:
	GameEvents.frequency_changed.emit(96.1)
	assert_signal_not_emitted(GameEvents, "frequency_locked")
	await wait_seconds(0.35)
	assert_signal_emitted_with_parameters(GameEvents, "frequency_locked", [96.1])
	assert_true(_lock.is_locked())


func test_small_moves_within_tolerance_keep_the_dwell() -> void:
	GameEvents.frequency_changed.emit(96.1)
	await wait_seconds(0.1)
	GameEvents.frequency_changed.emit(96.3)
	await wait_seconds(0.2)
	assert_signal_emit_count(GameEvents, "frequency_locked", 1)


func test_leaving_after_lock_emits_lost() -> void:
	GameEvents.frequency_changed.emit(96.2)
	await wait_seconds(0.35)
	GameEvents.frequency_changed.emit(100.0)
	assert_signal_emitted(GameEvents, "frequency_lost")
	assert_false(_lock.is_locked())


func test_new_target_resets_lock() -> void:
	GameEvents.frequency_changed.emit(96.2)
	await wait_seconds(0.35)
	GameEvents.radio_target_changed.emit(101.7, 0.3)
	assert_false(_lock.is_locked())
