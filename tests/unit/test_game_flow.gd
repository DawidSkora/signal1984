extends GutTest
## GameFlow: new/continue requests handled once per session.

const SaveGuard: GDScript = preload("res://tests/unit/save_guard.gd")

var _guard: RefCounted
var _flow: GameFlow


func before_each() -> void:
	_guard = SaveGuard.new()
	_guard.call(&"backup")
	_flow = GameFlow.new()
	add_child_autofree(_flow)
	watch_signals(GameEvents)


func after_each() -> void:
	_guard.call(&"restore")


func test_new_game_requests_day_zero() -> void:
	GameEvents.emit_signal(&"new_game_requested")
	assert_signal_emitted_with_parameters(GameEvents, "day_start_requested", [0])


func test_new_game_resets_progress() -> void:
	GameState.current_day_index = 3
	GameState.set_flag("trust_central", 4)
	GameState.completed_interactions.append(&"radio_tuned")
	GameEvents.emit_signal(&"new_game_requested")
	assert_eq(GameState.current_day_index, 0)
	assert_null(GameState.get_flag("trust_central"))
	assert_false(GameState.completed_interactions.has(&"radio_tuned"))


func test_new_game_writes_fresh_save() -> void:
	GameEvents.emit_signal(&"new_game_requested")
	assert_true(GameState.has_save())
	assert_signal_emitted(GameEvents, "game_saved")


func test_continue_requests_saved_day() -> void:
	GameState.current_day_index = 2
	GameState.save_game()
	GameEvents.emit_signal(&"continue_requested")
	assert_signal_emitted_with_parameters(GameEvents, "day_start_requested", [2])


func test_continue_keeps_progress() -> void:
	GameState.current_day_index = 2
	GameState.set_flag("trust_central", 3)
	GameState.save_game()
	GameEvents.emit_signal(&"continue_requested")
	assert_eq(GameState.get_flag("trust_central"), 3)


func test_second_request_is_ignored() -> void:
	GameEvents.emit_signal(&"new_game_requested")
	GameEvents.emit_signal(&"new_game_requested")
	assert_signal_emit_count(GameEvents, "day_start_requested", 1)


func test_continue_after_new_game_is_ignored() -> void:
	GameEvents.emit_signal(&"new_game_requested")
	GameEvents.emit_signal(&"continue_requested")
	assert_signal_emit_count(GameEvents, "day_start_requested", 1)
