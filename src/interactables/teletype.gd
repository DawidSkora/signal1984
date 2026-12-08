class_name Teletype
extends Node
## Teletype component: prints the day's message (TeletypeMessage .tres) on a
## printout the player can pick up (xr-tools pickable). Data-driven by id.
## The paper stays hidden until a message arrives, then rises out of the feed slot held
## by `holder` (an XRToolsSnapZone): on Quest the hand's grab area does not detect a
## frozen loose pickable, but it does grab from a snap zone (same as the fuse slots).
## If a service-line call starts with the day, printing waits for the timeline's
## `[signal arg="teletype_print"]` cue (or the end of the call).

const FEED_DEPTH_M: float = 0.3

## The paper (XRToolsPickable); its start transform is the feed position.
@export var printout: Node3D
## XRToolsSnapZone at the feed position that holds the paper until it is taken.
@export var holder: Node3D
@export var printout_label: Label3D
@export var print_player: AudioStreamPlayer3D
@export var messages_dir: String = "res://src/resources/teletype"
@export var feed_time_s: float = 2.0
## Dialogic `[signal arg=...]` that starts the print during a line call.
@export var print_cue: String = "teletype_print"

var _feed_transform: Transform3D = Transform3D.IDENTITY
var _feed_tween: Tween
var _pending: TeletypeMessage
var _line_call_active: bool = false


func _ready() -> void:
	if holder != null:
		_feed_transform = holder.transform
	elif printout != null:
		_feed_transform = printout.transform
	if printout != null:
		printout.hide()
		if printout.has_signal(&"picked_up"):
			printout.connect(&"picked_up", _on_printout_picked_up)
	GameEvents.teletype_message_requested.connect(_on_message_requested)
	GameEvents.line_call_requested.connect(func(_id: String) -> void: _line_call_active = true)
	GameEvents.radio_transmission_ended.connect(_on_transmission_ended)
	GameEvents.dialogue_signal.connect(_on_dialogue_signal)


## `reprint` false places the paper without the print animation and sound (Continue).
func show_message(msg: TeletypeMessage, reprint: bool = true) -> void:
	if msg == null:
		return
	if printout_label != null:
		printout_label.text = "%s\n\n%s" % [msg.header, msg.text]
	if printout == null or _is_in_hand():
		return
	if _feed_tween != null:
		_feed_tween.kill()
	var feeder: Node3D = holder if holder != null else printout
	feeder.transform = _feed_transform
	printout.show()
	if holder != null:
		holder.call(&"pick_up_object", printout)
	else:
		printout.set(&"freeze", true)
	if not reprint:
		return
	# Feed the paper up out of the slot along its own up axis while the print sound plays.
	feeder.transform.origin -= _feed_transform.basis.y.normalized() * FEED_DEPTH_M
	_feed_tween = create_tween()
	_feed_tween.tween_property(feeder, ^"transform", _feed_transform, feed_time_s)
	if print_player != null:
		print_player.play()


## Held by a hand, not resting in the holder.
func _is_in_hand() -> bool:
	if printout == null or not printout.has_method(&"is_picked_up"):
		return false
	return bool(printout.call(&"is_picked_up")) and not _in_holder()


func _in_holder() -> bool:
	return holder != null and holder.get(&"picked_up_object") == printout


func _on_message_requested(message_id: String) -> void:
	var path: String = "%s/%s.tres" % [messages_dir, message_id]
	if not ResourceLoader.exists(path):
		push_warning("Teletype: message not found: %s" % path)
		return
	var msg: TeletypeMessage = load(path) as TeletypeMessage
	# Continue mid-day: the paper was already taken, just put it back without printing.
	if GameState.completed_interactions.has(&"printout_taken"):
		show_message(msg, false)
		return
	if printout_label != null and msg != null:
		printout_label.text = "%s\n\n%s" % [msg.header, msg.text]
	_pending = msg
	# DayManager requests the line call right after this signal; decide once it has.
	_print_unless_line_call.call_deferred()


func _print_unless_line_call() -> void:
	if not _line_call_active:
		_print_pending()


func _print_pending() -> void:
	if _pending != null:
		show_message(_pending)
		_pending = null


func _on_transmission_ended(_timeline_id: String) -> void:
	_line_call_active = false
	_print_pending()  # Fallback when the call had no print cue.


func _on_dialogue_signal(argument: String) -> void:
	if argument == print_cue:
		_print_pending()


func _on_printout_picked_up(_pickable: Variant = null) -> void:
	if _in_holder():
		return  # The holder took it at print time; only a hand grab counts.
	if _feed_tween != null:
		_feed_tween.kill()  # The hand owns the paper now.
	GameEvents.interaction_completed.emit(&"printout_taken")
