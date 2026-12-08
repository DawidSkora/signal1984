class_name DialogueBridge
extends Node
## The ONLY place that talks to Dialogic 2. Everything else uses GameEvents:
##   radio_transmission_requested(id) -> Dialogic timeline on the Radio bus
##   line_call_requested(id)          -> Dialogic timeline on the Line bus
##   Dialogic.timeline_ended          -> radio_transmission_ended(id)
##   Dialogic.signal_event(argument)  -> dialogue_signal(str(argument))
## Dialogic is resolved at runtime (duck-typed, parses without it); requests queue while busy.

const DIALOGIC_PATH: NodePath = ^"/root/Dialogic"
## Story variables shared with Dialogic (CLAUDE.md table). name -> default.
const STORY_VARIABLES: Dictionary = StoryVariables.VARIABLES

@export var timelines_dir: String = "res://dialogic/timelines"
@export var style_path: String = "res://dialogic/styles/terminal_style.tres"
@export var layout_host_group: StringName = &"dialogic_layout_host"
@export var radio_bus: StringName = &"Radio"
@export var line_bus: StringName = &"Line"
@export var line_cutoff_hz: float = 1200.0
@export var line_resonance: float = 0.5
@export var auto_advance: bool = true
## Dialogic variable that mirrors the current day (day index + 1).
@export var day_variable: String = "current_day"

var _dialogic: Node = null
var _current_id: String = ""
## Queued requests as {"id": String, "bus": StringName}.
var _queue: Array[Dictionary] = []
var _pushed: Dictionary = {}  # Last values pushed; the pull writes back only differences.


func _ready() -> void:
	GameEvents.radio_transmission_requested.connect(_on_radio_requested)
	GameEvents.line_call_requested.connect(_on_line_requested)
	GameEvents.day_started.connect(_on_day_started)
	var found: Node = get_node_or_null(DIALOGIC_PATH)
	if found == null:
		push_warning("DialogueBridge: Dialogic autoload not found - transmissions are skipped.")
		return
	use_dialogic(found)
	push_variables_to_dialogic.call_deferred()


## Injection point (tests pass a fake). Replaces the resolved Dialogic node.
func use_dialogic(node: Node) -> void:
	_link(_dialogic, false)
	_dialogic = node
	_link(node, true)


func is_busy() -> bool:
	return not _current_id.is_empty()


func set_variable(var_name: String, value: Variant) -> void:
	var vars: Object = _get_subsystem("VAR")
	if vars != null and vars.has_method(&"set_variable"):
		vars.call(&"set_variable", var_name, value)


func push_variables_to_dialogic() -> void:
	for var_name: String in STORY_VARIABLES:
		_pushed[var_name] = GameState.get_flag(var_name, STORY_VARIABLES[var_name])
		set_variable(var_name, _pushed[var_name])


func pull_variables_from_dialogic() -> void:
	var vars: Object = _get_subsystem("VAR")
	if vars == null or not vars.has_method(&"get_variable"):
		return
	for var_name: String in STORY_VARIABLES:
		var default_value: Variant = STORY_VARIABLES[var_name]
		var value: Variant = StoryVariables.coerce(
				vars.call(&"get_variable", var_name, default_value, true), default_value)
		if value == null:
			push_warning("DialogueBridge: '%s' has wrong type." % var_name)
		elif not _pushed.has(var_name) or not GameState.flags.has(var_name) \
				or value != StoryVariables.coerce(_pushed[var_name], default_value):
			GameState.set_flag(var_name, value)  # Changed by the timeline or missing; keeps device updates.


func _link(dialogic: Node, connect_it: bool) -> void:
	if dialogic == null:
		return
	var handlers: Dictionary = {&"timeline_ended": _on_timeline_ended, &"signal_event": _on_signal_event}
	for sig: StringName in handlers:
		var handler: Callable = handlers[sig]
		if not dialogic.has_signal(sig) or dialogic.is_connected(sig, handler) == connect_it:
			continue
		if connect_it:
			dialogic.connect(sig, handler)
		else:
			dialogic.disconnect(sig, handler)


func _on_radio_requested(timeline_id: String) -> void:
	_request(timeline_id, radio_bus)


func _on_line_requested(timeline_id: String) -> void:
	_request(timeline_id, line_bus)


func _request(timeline_id: String, bus: StringName) -> void:
	if timeline_id.is_empty():
		return
	if is_busy():
		_queue.append({"id": timeline_id, "bus": bus})
		return
	_start(timeline_id, bus)


func _start(timeline_id: String, bus: StringName) -> void:
	_current_id = timeline_id
	GameEvents.radio_transmission_started.emit(timeline_id)
	var path: String = "%s/%s.dtl" % [timelines_dir, timeline_id]
	if _dialogic == null or not ResourceLoader.exists(path):
		if _dialogic != null:
			push_warning("DialogueBridge: timeline missing: %s" % path)
		_finish.call_deferred()  # Keep progression working without Dialogic/content.
		return
	push_variables_to_dialogic()  # Devices may have changed flags since the last pull.
	_prepare_audio(bus)
	_prepare_layout()
	_dialogic.call(&"start", path)


func _prepare_audio(bus: StringName) -> void:
	if bus == line_bus:
		var fx: AudioEffectBandPassFilter = AudioBusUtil.ensure_bandpass_bus(line_bus)
		AudioBusUtil.configure_bandpass(fx, line_cutoff_hz, line_resonance)
	else:
		AudioBusUtil.ensure_bandpass_bus(bus)  # Radio params are owned by RadioTuner.
	var voice: Object = _get_subsystem("Voice")
	if voice != null and voice.has_method(&"set_bus"):
		voice.call(&"set_bus", String(bus))


func _prepare_layout() -> void:
	var inputs: Object = _get_subsystem("Inputs")
	if inputs != null:
		var adv: Object = inputs.get(&"auto_advance") as Object
		if adv != null:
			adv.set(&"enabled_forced", auto_advance)
	_ensure_layout(true)


## Loads the terminal layout once. Returns false when it must be retried (host missing).
func _ensure_layout(allow_default_parent: bool) -> bool:
	var styles: Object = _get_subsystem("Styles")
	if styles == null or not styles.has_method(&"load_style") \
			or not styles.has_method(&"has_active_layout_node") \
			or bool(styles.call(&"has_active_layout_node")) or not ResourceLoader.exists(style_path):
		return true
	var host: Node = get_tree().get_first_node_in_group(layout_host_group)
	if host == null and not allow_default_parent:
		return false
	styles.call(&"load_style", style_path, host)
	return true


func _preload_layout(retry: bool) -> void:
	if _dialogic != null and is_inside_tree() and not _ensure_layout(false) and retry:
		_preload_layout.call_deferred(false)  # Host appears after Viewport2Din3D instances its scene.


func _finish() -> void:
	var finished: String = _current_id
	_current_id = ""
	GameEvents.radio_transmission_ended.emit(finished)
	if not _queue.is_empty():
		var next: Dictionary = _queue.pop_front()
		_start(str(next["id"]), next["bus"] as StringName)


func _on_timeline_ended() -> void:
	if _current_id.is_empty():
		return
	pull_variables_from_dialogic()
	GameState.save_game()
	_finish()


func _on_signal_event(argument: Variant) -> void:
	GameEvents.dialogue_signal.emit(str(argument))


func _on_day_started(day_index: int) -> void:
	if not day_variable.is_empty():
		GameState.set_flag(day_variable, day_index + 1)
	push_variables_to_dialogic()
	_preload_layout.call_deferred(true)


func _get_subsystem(subsystem_name: String) -> Object:
	if _dialogic == null:
		return null
	if not _dialogic.has_method(&"get_subsystem"):
		return _dialogic.get(subsystem_name) as Object
	return _dialogic.call(&"get_subsystem", subsystem_name) as Object
