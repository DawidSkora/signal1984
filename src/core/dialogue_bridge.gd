class_name DialogueBridge
extends Node
## The ONLY place that talks to Dialogic 2. Everything else uses GameEvents:
##   GameEvents.radio_transmission_requested(id) -> Dialogic.start(id)
##   Dialogic.timeline_ended -> GameEvents.radio_transmission_ended(id)
## Dialogic is resolved at runtime (/root/Dialogic) so the project still parses
## before the plugin is installed. Requests are queued while a timeline runs.

const DIALOGIC_PATH: NodePath = ^"/root/Dialogic"

## Dialogic variable that mirrors the current day index (create it in Dialogic > Variables).
@export var day_variable: String = "current_day"

var _dialogic: Node = null
var _current_id: String = ""
var _queue: PackedStringArray = PackedStringArray()


func _ready() -> void:
	_dialogic = get_node_or_null(DIALOGIC_PATH)
	if _dialogic == null:
		push_warning("DialogueBridge: Dialogic autoload not found - transmissions are skipped.")
	else:
		_dialogic.connect(&"timeline_ended", _on_timeline_ended)
	GameEvents.radio_transmission_requested.connect(_on_transmission_requested)
	GameEvents.day_started.connect(_on_day_started)


func is_busy() -> bool:
	return not _current_id.is_empty()


func set_variable(var_name: String, value: Variant) -> void:
	var vars: Object = _get_subsystem("VAR")
	if vars != null and vars.has_method(&"set_variable"):
		vars.call(&"set_variable", var_name, value)


func _on_transmission_requested(timeline_id: String) -> void:
	if timeline_id.is_empty():
		return
	if is_busy():
		_queue.append(timeline_id)
		return
	_start(timeline_id)


func _start(timeline_id: String) -> void:
	_current_id = timeline_id
	GameEvents.radio_transmission_started.emit(timeline_id)
	if _dialogic == null:
		_on_timeline_ended.call_deferred()  # Keep progression working without Dialogic.
		return
	_dialogic.call(&"start", timeline_id)


func _on_timeline_ended() -> void:
	var finished: String = _current_id
	_current_id = ""
	GameEvents.radio_transmission_ended.emit(finished)
	if not _queue.is_empty():
		var next_id: String = _queue[0]
		_queue.remove_at(0)
		_start(next_id)


func _on_day_started(day_index: int) -> void:
	if not day_variable.is_empty():
		set_variable(day_variable, day_index + 1)


func _get_subsystem(subsystem_name: String) -> Object:
	if _dialogic == null:
		return null
	if _dialogic.has_method(&"get_subsystem"):
		return _dialogic.call(&"get_subsystem", subsystem_name) as Object
	return _dialogic.get(subsystem_name) as Object
