extends GutTest
## TitleMenu: Continue availability and button events.

const SaveGuard: GDScript = preload("res://tests/unit/save_guard.gd")

var _guard: RefCounted
var _menu: TitleMenu
var _continue: Button


func before_each() -> void:
	_guard = SaveGuard.new()
	_guard.call(&"backup")
	GameState.save_game()
	_menu = TitleMenu.new()
	_menu.new_game_button = Button.new()
	_continue = Button.new()
	_menu.continue_button = _continue
	_menu.add_child(_menu.new_game_button)
	_menu.add_child(_continue)
	add_child_autofree(_menu)
	watch_signals(GameEvents)


func after_each() -> void:
	_guard.call(&"restore")


func test_continue_enabled_with_save() -> void:
	assert_false(_continue.disabled)


func test_continue_disabled_after_all_days_completed() -> void:
	GameEvents.all_days_completed.emit()
	assert_true(_continue.disabled)


func test_new_game_button_emits_request() -> void:
	_menu.new_game_button.pressed.emit()
	assert_signal_emitted(GameEvents, "new_game_requested")
