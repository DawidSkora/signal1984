extends GutTest
## DialogueBridge queue, Dialogic duck-typed API and variable sync (fake Dialogic).

const TL_DIR: String = "user://test_timelines"
const BACKUP: String = "user://test_savegame_backup.tmp"

class FakeVar extends RefCounted:
	var sets: Dictionary = {}
	var store: Dictionary = {}
	func set_variable(n: String, v: Variant) -> void:
		sets[n] = v
	func get_variable(n: String, default: Variant, _no_warning: bool = false) -> Variant:
		return store.get(n, default)

class FakeVoice extends RefCounted:
	var buses: Array[String] = []
	func set_bus(bus: String) -> void:
		buses.append(bus)

class FakeStyles extends RefCounted:
	var active: bool = false
	var loaded: Array[String] = []
	func has_active_layout_node() -> bool:
		return active
	func load_style(path: String, _parent: Node) -> void:
		loaded.append(path)

class FakeAuto extends RefCounted:
	var enabled_forced: bool = false

class FakeInputs extends RefCounted:
	var auto_advance: FakeAuto = FakeAuto.new()

class FakeDialogic extends Node:
	signal timeline_ended
	signal signal_event(argument: Variant)
	var started: Array[String] = []
	var vars: FakeVar = FakeVar.new()
	var voice: FakeVoice = FakeVoice.new()
	var styles: FakeStyles = FakeStyles.new()
	var inputs: FakeInputs = FakeInputs.new()
	func start(path: String) -> void:
		started.append(path)
	func get_subsystem(n: String) -> Object:
		match n:
			"VAR": return vars
			"Voice": return voice
			"Styles": return styles
			"Inputs": return inputs
		return null

var _bridge: DialogueBridge
var _fake: FakeDialogic
var _flags_backup: Dictionary
var _had_save: bool
var _save_bytes: PackedByteArray


func before_each() -> void:
	_flags_backup = GameState.flags.duplicate()
	_had_save = FileAccess.file_exists(GameState.SAVE_PATH)
	if _had_save:
		_save_bytes = FileAccess.get_file_as_bytes(GameState.SAVE_PATH)
	DirAccess.make_dir_recursive_absolute(TL_DIR)
	var f: FileAccess = FileAccess.open(TL_DIR + "/exists.dtl", FileAccess.WRITE)
	f.store_string("Hello\n")
	f.close()
	_fake = FakeDialogic.new()
	add_child_autofree(_fake)
	_bridge = DialogueBridge.new()
	_bridge.timelines_dir = TL_DIR
	add_child_autofree(_bridge)
	_bridge.use_dialogic(_fake)
	watch_signals(GameEvents)


func after_each() -> void:
	GameState.flags = _flags_backup
	# save_game() is called by the bridge; restore the player's real save.
	var path: String = ProjectSettings.globalize_path(GameState.SAVE_PATH)
	if _had_save:
		var f: FileAccess = FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(_save_bytes)
		f.close()
	elif FileAccess.file_exists(GameState.SAVE_PATH):
		DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TL_DIR + "/exists.dtl"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TL_DIR))


func test_story_variables_has_nine_entries() -> void:
	assert_eq(DialogueBridge.STORY_VARIABLES.size(), 9)


func test_defaults_match_claude_table() -> void:
	var v: Dictionary = DialogueBridge.STORY_VARIABLES
	assert_eq(v["current_day"], 1)
	assert_eq(v["trust_central"], 0)
	assert_eq(v["escape_arranged"], false)
	assert_eq(v["kept_logbook"], false)


func test_not_busy_initially() -> void:
	assert_false(_bridge.is_busy())


func test_missing_file_emits_started_then_ended() -> void:
	GameEvents.radio_transmission_requested.emit("nope")
	assert_signal_emitted_with_parameters(GameEvents, "radio_transmission_started", ["nope"])
	await wait_process_frames(2)
	assert_signal_emitted_with_parameters(GameEvents, "radio_transmission_ended", ["nope"])
	assert_false(_bridge.is_busy())
	assert_eq(_fake.started.size(), 0)


func test_missing_file_does_not_start_dialogic() -> void:
	GameEvents.line_call_requested.emit("nope")
	await wait_process_frames(2)
	assert_eq(_fake.started.size(), 0)


func test_existing_timeline_starts_dialogic_with_path() -> void:
	GameEvents.radio_transmission_requested.emit("exists")
	assert_eq(_fake.started, [TL_DIR + "/exists.dtl"] as Array[String])
	assert_true(_bridge.is_busy())


func test_radio_request_uses_radio_bus() -> void:
	GameEvents.radio_transmission_requested.emit("exists")
	assert_eq(_fake.voice.buses, ["Radio"] as Array[String])


func test_line_call_uses_line_bus() -> void:
	GameEvents.line_call_requested.emit("exists")
	assert_eq(_fake.voice.buses, ["Line"] as Array[String])


func test_auto_advance_is_forced() -> void:
	_bridge.auto_advance = true
	GameEvents.radio_transmission_requested.emit("exists")
	assert_true(_fake.inputs.auto_advance.enabled_forced)


func test_style_not_loaded_when_path_missing() -> void:
	var host := Node.new()
	host.add_to_group(&"dialogic_layout_host")
	add_child_autofree(host)
	_bridge.style_path = "user://does_not_exist.tres"
	GameEvents.radio_transmission_requested.emit("exists")
	assert_eq(_fake.styles.loaded.size(), 0)


func test_requests_while_busy_are_queued_in_order() -> void:
	GameEvents.radio_transmission_requested.emit("exists")
	GameEvents.radio_transmission_requested.emit("nope")
	assert_eq(_fake.started.size(), 1)
	_fake.timeline_ended.emit()
	assert_signal_emitted_with_parameters(GameEvents, "radio_transmission_ended", ["exists"])
	assert_signal_emitted_with_parameters(GameEvents, "radio_transmission_started", ["nope"])


func test_timeline_end_syncs_variables_to_game_state() -> void:
	_fake.vars.store["trust_central"] = 3
	GameEvents.radio_transmission_requested.emit("exists")
	_fake.timeline_ended.emit()
	assert_eq(GameState.get_flag("trust_central"), 3)


func test_timeline_end_uses_default_for_unset_variable() -> void:
	GameEvents.radio_transmission_requested.emit("exists")
	_fake.timeline_ended.emit()
	assert_eq(GameState.get_flag("kept_logbook"), false)


func test_timeline_end_saves_game() -> void:
	GameEvents.radio_transmission_requested.emit("exists")
	_fake.timeline_ended.emit()
	assert_signal_emitted(GameEvents, "game_saved")


func test_day_started_sets_current_day_one_based() -> void:
	GameEvents.day_started.emit(2)
	assert_eq(_fake.vars.sets["current_day"], 3)


func test_day_started_pushes_flags_to_dialogic() -> void:
	GameState.set_flag("trust_central", 2)
	GameEvents.day_started.emit(0)
	assert_eq(_fake.vars.sets["trust_central"], 2)


func test_day_started_pushes_default_when_flag_missing() -> void:
	GameState.flags.erase("math_key_fragments")
	GameEvents.day_started.emit(0)
	assert_eq(_fake.vars.sets["math_key_fragments"], 0)
