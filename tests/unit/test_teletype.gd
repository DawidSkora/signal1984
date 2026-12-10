extends GutTest
## Teletype: prints a TeletypeMessage on request; picking up the printout is reported.

const DIR: String = "user://test_teletype"

class FakePrintout extends Node3D:
	signal picked_up(pickable: Node3D)
	signal has_picked_up(what: Node3D)
	signal dropped(pickable: Node3D)
	var held: bool = false

	func is_picked_up() -> bool:
		return held

class FakeHolder extends Node3D:
	var picked_up_object: Node3D = null

	func pick_up_object(target: Node3D) -> void:
		picked_up_object = target
		target.picked_up.emit(target)

var _tt: Teletype
var _printout: FakePrintout
var _label: Label3D
var _feed: Vector3 = Vector3(0.0, 1.0, 0.5)


func before_each() -> void:
	GameState.completed_interactions.erase(&"printout_taken")  # Left by the pickup test.
	DirAccess.make_dir_recursive_absolute(DIR)
	var msg := TeletypeMessage.new()
	msg.message_id = "tt_test"
	msg.header = "HEADER"
	msg.text = "line one\nline two"
	ResourceSaver.save(msg, DIR + "/tt_test.tres")
	_printout = FakePrintout.new()
	_printout.position = _feed
	add_child_autofree(_printout)
	_label = Label3D.new()
	add_child_autofree(_label)
	var audio := AudioStreamPlayer3D.new()
	add_child_autofree(audio)
	_tt = Teletype.new()
	_tt.printout = _printout
	_tt.printout_label = _label
	_tt.print_player = audio
	_tt.messages_dir = DIR
	add_child_autofree(_tt)
	watch_signals(GameEvents)


func after_each() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + "/tt_test.tres"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR))


func test_request_loads_message_into_label() -> void:
	GameEvents.emit_signal(&"teletype_message_requested", "tt_test")
	assert_eq(_label.text, "HEADER\n\nline one\nline two")


func test_unknown_message_leaves_label_untouched() -> void:
	_label.text = "old"
	GameEvents.emit_signal(&"teletype_message_requested", "does_not_exist")
	assert_eq(_label.text, "old")


func test_empty_message_id_is_ignored() -> void:
	_label.text = "old"
	GameEvents.emit_signal(&"teletype_message_requested", "")
	assert_eq(_label.text, "old")


func test_show_message_sets_label() -> void:
	var msg := TeletypeMessage.new()
	msg.header = "H"
	msg.text = "T"
	_tt.show_message(msg)
	assert_eq(_label.text, "H\n\nT")


func test_printout_hidden_until_a_message_arrives() -> void:
	assert_false(_printout.visible)


func test_show_message_feeds_printout_up_to_feed_position() -> void:
	_printout.position = Vector3(5.0, 5.0, 5.0)
	_tt.feed_time_s = 0.05
	_tt.show_message(TeletypeMessage.new())
	assert_true(_printout.visible)
	assert_lt(_printout.position.y, _feed.y, "starts inside the machine")
	await wait_seconds(0.2)
	assert_almost_eq(_printout.position, _feed, Vector3.ONE * 0.001)


func test_picking_up_printout_completes_printout_taken() -> void:
	_printout.picked_up.emit(_printout)
	_printout.has_picked_up.emit(_printout)
	assert_signal_emitted_with_parameters(GameEvents, "interaction_completed", [&"printout_taken"])


func test_show_message_without_reprint_places_paper_at_feed() -> void:
	_printout.position = Vector3(5.0, 5.0, 5.0)
	var msg := TeletypeMessage.new()
	msg.header = "H"
	msg.text = "T"
	_tt.show_message(msg, false)
	assert_eq(_label.text, "H\n\nT")
	assert_eq(_printout.position, _feed)
	assert_true(_printout.visible)


func test_day_start_with_printout_taken_places_paper_without_printing() -> void:
	GameState.completed_interactions.append(&"printout_taken")
	_printout.position = Vector3(5.0, 5.0, 5.0)
	GameEvents.emit_signal(&"teletype_message_requested", "tt_test")
	GameState.completed_interactions.erase(&"printout_taken")
	assert_eq(_label.text, "HEADER\n\nline one\nline two")
	assert_eq(_printout.position, _feed, "no feed animation on Continue")


func test_reset_skipped_while_printout_is_held() -> void:
	_printout.held = true
	_printout.position = Vector3(5.0, 5.0, 5.0)
	_tt.show_message(TeletypeMessage.new())
	assert_eq(_printout.position, Vector3(5.0, 5.0, 5.0))


func test_request_without_line_call_prints_next_frame() -> void:
	GameEvents.emit_signal(&"teletype_message_requested", "tt_test")
	await wait_physics_frames(2)
	assert_true(_printout.visible)


func test_print_waits_for_dialogue_cue_during_line_call() -> void:
	GameEvents.emit_signal(&"teletype_message_requested", "tt_test")
	GameEvents.emit_signal(&"line_call_requested", "intro")
	await wait_physics_frames(2)
	assert_false(_printout.visible, "waits for the cue")
	GameEvents.emit_signal(&"dialogue_signal", "something_else")
	assert_false(_printout.visible)
	GameEvents.emit_signal(&"dialogue_signal", "teletype_print")
	assert_true(_printout.visible)


func test_line_call_end_prints_when_no_cue_came() -> void:
	GameEvents.emit_signal(&"teletype_message_requested", "tt_test")
	GameEvents.emit_signal(&"line_call_requested", "intro")
	await wait_physics_frames(2)
	GameEvents.emit_signal(&"radio_transmission_ended", "intro")
	assert_true(_printout.visible)


func test_holder_takes_paper_at_print_without_counting_as_taken() -> void:
	var holder := FakeHolder.new()
	holder.position = Vector3(0.0, 2.0, 0.0)
	add_child_autofree(holder)
	_tt.holder = holder
	_tt.set(&"_feed_transform", holder.transform)
	_tt.show_message(TeletypeMessage.new(), false)
	assert_eq(holder.picked_up_object, _printout)
	assert_signal_not_emitted(GameEvents, "interaction_completed")
	holder.picked_up_object = null  # A hand grabs it out of the holder.
	_printout.picked_up.emit(_printout)
	assert_signal_emitted_with_parameters(GameEvents, "interaction_completed", [&"printout_taken"])


func test_paper_dropped_on_the_floor_returns_to_holder() -> void:
	var holder := FakeHolder.new()
	holder.position = Vector3(0.0, 2.0, 0.0)  # Paper at y 1.0 is well below it.
	add_child_autofree(holder)
	_tt.holder = holder
	_printout.dropped.emit(_printout)
	await wait_seconds(Teletype.RETURN_DELAY_S + 0.2)
	assert_eq(holder.picked_up_object, _printout)


func test_paper_put_on_a_surface_stays() -> void:
	var holder := FakeHolder.new()
	holder.position = Vector3(0.0, 1.2, 0.0)  # Paper at y 1.0: on a desk, not the floor.
	add_child_autofree(holder)
	_tt.holder = holder
	_printout.dropped.emit(_printout)
	await wait_seconds(Teletype.RETURN_DELAY_S + 0.2)
	assert_null(holder.picked_up_object)


func test_paper_still_held_after_drop_delay_stays() -> void:
	var holder := FakeHolder.new()
	holder.position = Vector3(0.0, 2.0, 0.0)
	add_child_autofree(holder)
	_tt.holder = holder
	_printout.dropped.emit(_printout)
	_printout.held = true  # Caught by the other hand / a snap zone.
	await wait_seconds(Teletype.RETURN_DELAY_S + 0.2)
	assert_null(holder.picked_up_object)
