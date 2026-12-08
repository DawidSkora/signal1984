extends GutTest
## DialogueBridge M3: variables pushed before every start, Dialogic signal_event forwarding.

const Base: GDScript = preload("res://tests/unit/test_dialogue_bridge.gd")
const SaveGuard: GDScript = preload("res://tests/unit/save_guard.gd")
const TL_DIR: String = "user://test_timelines_m3"

var _bridge: DialogueBridge
var _fake: Base.FakeDialogic
var _guard: RefCounted


func before_each() -> void:
	_guard = SaveGuard.new()
	_guard.call(&"backup")
	DirAccess.make_dir_recursive_absolute(TL_DIR)
	var f: FileAccess = FileAccess.open(TL_DIR + "/exists.dtl", FileAccess.WRITE)
	f.store_string("Hello\n")
	f.close()
	_fake = Base.FakeDialogic.new()
	add_child_autofree(_fake)
	_bridge = DialogueBridge.new()
	_bridge.timelines_dir = TL_DIR
	add_child_autofree(_bridge)
	_bridge.use_dialogic(_fake)
	watch_signals(GameEvents)


func after_each() -> void:
	_guard.call(&"restore")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TL_DIR + "/exists.dtl"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TL_DIR))


func test_radio_start_pushes_flags_first() -> void:
	GameState.set_flag("tape_clues_found", 2)
	GameEvents.radio_transmission_requested.emit("exists")
	assert_eq(_fake.vars.sets["tape_clues_found"], 2)


func test_line_call_start_pushes_flags_first() -> void:
	GameState.set_flag("math_key_fragments", 1)
	GameEvents.line_call_requested.emit("exists")
	assert_eq(_fake.vars.sets["math_key_fragments"], 1)


func test_flag_changed_between_timelines_is_pushed_again() -> void:
	GameState.set_flag("tape_clues_found", 0)
	GameEvents.line_call_requested.emit("exists")
	_fake.timeline_ended.emit()
	GameState.set_flag("tape_clues_found", 3)
	GameEvents.line_call_requested.emit("exists")
	assert_eq(_fake.vars.sets["tape_clues_found"], 3)


func test_signal_event_is_forwarded() -> void:
	_fake.signal_event.emit("logbook_sent")
	assert_signal_emitted_with_parameters(GameEvents, "dialogue_signal", ["logbook_sent"])


func test_signal_event_non_string_argument_is_stringified() -> void:
	_fake.signal_event.emit(&"abc")
	assert_signal_emitted_with_parameters(GameEvents, "dialogue_signal", ["abc"])


func test_forwarding_follows_replaced_dialogic() -> void:
	var other: Base.FakeDialogic = Base.FakeDialogic.new()
	add_child_autofree(other)
	_bridge.use_dialogic(other)
	_fake.signal_event.emit("old")
	assert_signal_not_emitted(GameEvents, "dialogue_signal")
	other.signal_event.emit("new")
	assert_signal_emitted_with_parameters(GameEvents, "dialogue_signal", ["new"])


func test_timeline_end_keeps_flag_changed_by_device_during_timeline() -> void:
	GameState.set_flag("tape_clues_found", 0)
	GameEvents.line_call_requested.emit("exists")
	GameState.set_flag("tape_clues_found", 1)
	_fake.timeline_ended.emit()
	assert_eq(GameState.get_flag("tape_clues_found"), 1)


func test_timeline_end_writes_back_variable_changed_by_timeline() -> void:
	GameState.set_flag("trust_central", 0)
	GameEvents.line_call_requested.emit("exists")
	_fake.vars.store["trust_central"] = 2
	_fake.timeline_ended.emit()
	assert_eq(GameState.get_flag("trust_central"), 2)
