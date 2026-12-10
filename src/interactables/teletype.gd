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
## A released printout that has settled this far below the holder (on the floor)
## returns to the holder; on a desk or shelf it stays where it was put.
const RETURN_DELAY_S: float = 1.5
const RETURN_DROP_M: float = 0.6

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
		if printout.has_signal(&"dropped"):
			printout.connect(&"dropped", _on_printout_dropped)
	GameEvents.teletype_message_requested.connect(_on_message_requested)
	GameEvents.line_call_requested.connect(_on_line_call_requested)
	GameEvents.day_started.connect(_on_day_started)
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
		_release_from_other_zone()
		_put_in_holder()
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


## A pickable held by one snap zone refuses another; let the desk tray drop it first.
func _release_from_other_zone() -> void:
	if not printout.has_method(&"get_picked_up_by"):
		return
	var by: Node = printout.call(&"get_picked_up_by") as Node
	if by != null and by != holder and by.has_method(&"drop_object"):
		by.call(&"drop_object")


func _put_in_holder() -> void:
	holder.set(&"enabled", true)
	holder.call(&"pick_up_object", printout)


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


func _on_line_call_requested(_timeline_id: String) -> void:
	_line_call_active = true


## A call left open by an earlier day must not block today's print.
func _on_day_started(_day_index: int) -> void:
	_line_call_active = false


func _on_transmission_ended(_timeline_id: String) -> void:
	_line_call_active = false
	_print_pending()  # Fallback when the call had no print cue.


func _on_dialogue_signal(argument: String) -> void:
	if argument == print_cue:
		_print_pending()


func _on_printout_picked_up(_pickable: Variant = null) -> void:
	if _in_holder() or not _picked_by_hand():
		return  # A snap zone took it (print time, desk tray); only a hand grab counts.
	if _feed_tween != null:
		_feed_tween.kill()  # The hand owns the paper now.
	# Stop the feed slot from catching the sheet again, so the player can lay it on
	# top of the teletype; _put_in_holder re-enables it when the paper must go back.
	if holder != null:
		holder.set(&"enabled", false)
	if not GameState.completed_interactions.has(&"printout_taken"):
		GameEvents.interaction_completed.emit(&"printout_taken")


func _picked_by_hand() -> bool:
	if not printout.has_method(&"get_picked_up_by"):
		return true
	var by: Node = printout.call(&"get_picked_up_by") as Node
	return by != null and by.has_method(&"is_xr_class") and bool(by.call(&"is_xr_class", "XRToolsFunctionPickup"))


## Released and fallen to the floor: save the player from stooping, return it.
func _on_printout_dropped(_pickable: Variant = null) -> void:
	if holder == null:
		return
	await get_tree().create_timer(RETURN_DELAY_S).timeout
	if not is_inside_tree() or not is_instance_valid(printout) or not is_instance_valid(holder):
		return
	if bool(printout.call(&"is_picked_up")):
		return
	if printout.global_position.y < holder.global_position.y - RETURN_DROP_M:
		_put_in_holder()
