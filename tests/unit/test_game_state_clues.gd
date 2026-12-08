extends GutTest
## GameState: clue:/key: interactions bump story counters once and save.

const SaveGuard: GDScript = preload("res://tests/unit/save_guard.gd")

var _guard: RefCounted


func before_each() -> void:
	_guard = SaveGuard.new()
	_guard.call(&"backup")
	GameState.completed_interactions.clear()
	GameState.flags.erase("tape_clues_found")
	GameState.flags.erase("math_key_fragments")
	watch_signals(GameEvents)


func after_each() -> void:
	_guard.call(&"restore")


func _clues() -> int:
	return int(GameState.get_flag("tape_clues_found", 0))


func _keys() -> int:
	return int(GameState.get_flag("math_key_fragments", 0))


func test_clue_increments_tape_clues_found() -> void:
	GameEvents.interaction_completed.emit(&"clue:n01")
	assert_eq(_clues(), 1)


func test_same_clue_counts_once() -> void:
	GameEvents.interaction_completed.emit(&"clue:n01")
	GameEvents.interaction_completed.emit(&"clue:n01")
	assert_eq(_clues(), 1)


func test_two_different_clues_count_twice() -> void:
	GameEvents.interaction_completed.emit(&"clue:n01")
	GameEvents.interaction_completed.emit(&"clue:n02")
	assert_eq(_clues(), 2)


func test_key_increments_math_key_fragments() -> void:
	GameEvents.interaction_completed.emit(&"key:k1")
	assert_eq(_keys(), 1)
	assert_eq(_clues(), 0)


func test_same_key_counts_once() -> void:
	GameEvents.interaction_completed.emit(&"key:k1")
	GameEvents.interaction_completed.emit(&"key:k1")
	assert_eq(_keys(), 1)


func test_plain_interaction_changes_no_counter() -> void:
	GameEvents.interaction_completed.emit(&"radio_tuned")
	assert_eq(_clues(), 0)
	assert_eq(_keys(), 0)


func test_clue_is_recorded_as_completed() -> void:
	GameEvents.interaction_completed.emit(&"clue:n01")
	assert_true(GameState.completed_interactions.has(&"clue:n01"))


func test_clue_saves_game() -> void:
	GameEvents.interaction_completed.emit(&"clue:n01")
	assert_signal_emitted(GameEvents, "game_saved")


func test_clue_counter_survives_save_roundtrip() -> void:
	GameEvents.interaction_completed.emit(&"clue:n01")
	GameState.flags.erase("tape_clues_found")
	assert_true(GameState.load_game())
	assert_eq(_clues(), 1)


func test_clue_not_recounted_after_reload() -> void:
	GameEvents.interaction_completed.emit(&"clue:n01")
	GameState.load_game()
	GameEvents.interaction_completed.emit(&"clue:n01")
	assert_eq(_clues(), 1)
