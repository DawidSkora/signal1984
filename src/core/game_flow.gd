class_name GameFlow
extends Node
## Title menu -> game start. Handles New Game / Continue once per session and asks
## DayManager to start the day through GameEvents.day_start_requested.

var _started: bool = false


func _ready() -> void:
	GameEvents.new_game_requested.connect(_on_new_game)
	GameEvents.continue_requested.connect(_on_continue)


func _on_new_game() -> void:
	if _started:
		return
	_started = true
	GameState.reset()
	GameState.save_game()
	GameEvents.day_start_requested.emit(0)


func _on_continue() -> void:
	if _started:
		return
	_started = true
	GameEvents.day_start_requested.emit(GameState.current_day_index)
