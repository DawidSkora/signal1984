extends GutTest
## TerminalChoiceButton: one click selects a choice once (debounced presses).

var _btn: TerminalChoiceButton
var _handler_hits: int = 0
var _other_hits: int = 0


func before_each() -> void:
	_handler_hits = 0
	_other_hits = 0
	_btn = TerminalChoiceButton.new()
	add_child_autofree(_btn)


func _on_choice_selected(_info: Dictionary) -> void:
	_handler_hits += 1


func _on_other() -> void:
	_other_hits += 1


func test_single_press_reaches_all_listeners() -> void:
	_btn.choice_selected.connect(_on_other)
	_btn.choice_selected.connect(_on_choice_selected.bind({"text": "a"}))
	_btn.call(&"_pressed")
	assert_eq(_other_hits, 1)
	assert_eq(_handler_hits, 1)


func test_second_press_within_debounce_is_ignored() -> void:
	_btn.choice_selected.connect(_on_choice_selected.bind({"text": "a"}))
	_btn.call(&"_pressed")
	_btn.call(&"_pressed")
	assert_eq(_handler_hits, 1)


func test_press_after_debounce_is_accepted() -> void:
	_btn.choice_selected.connect(_on_choice_selected.bind({"text": "a"}))
	_btn.call(&"_pressed")
	_btn.set(&"_last_press_ms", Time.get_ticks_msec() - TerminalChoiceButton.DEBOUNCE_MS - 1)
	_btn.call(&"_pressed")
	assert_eq(_handler_hits, 2)
