extends GutTest
## FuseBox: completes the task once every slot holds a matching, intact fuse.

class FakeSlot extends Node3D:
	signal has_picked_up(what: Node3D)
	signal has_dropped
	var picked_up_object: Node3D = null

	func put(fuse: Node3D) -> void:
		picked_up_object = fuse
		has_picked_up.emit(fuse)

	func take() -> void:
		picked_up_object = null
		has_dropped.emit()

var _box: FuseBox
var _slots: Array[FakeSlot] = []


func before_each() -> void:
	_slots = [FakeSlot.new(), FakeSlot.new()] as Array[FakeSlot]
	var nodes: Array[Node3D] = []
	for s: FakeSlot in _slots:
		add_child_autofree(s)
		nodes.append(s)
	_box = FuseBox.new()
	_box.slots = nodes
	_box.slot_ratings = [&"10A", &"20A"] as Array[StringName]
	add_child_autofree(_box)
	watch_signals(GameEvents)


func _fuse(rating: StringName, blown: bool = false) -> Node3D:
	var f := Node3D.new()
	f.add_to_group(&"fuse")
	f.set_meta(&"fuse_rating", rating)
	f.set_meta(&"fuse_blown", blown)
	add_child_autofree(f)
	return f


func test_empty_slots_are_not_complete() -> void:
	assert_false(_box.evaluate())


func test_one_slot_filled_is_not_complete() -> void:
	_slots[0].put(_fuse(&"10A"))
	await wait_process_frames(2)
	assert_false(_box.evaluate())
	assert_signal_not_emitted(GameEvents, "interaction_completed")


func test_all_correct_fuses_complete_task() -> void:
	_slots[0].put(_fuse(&"10A"))
	_slots[1].put(_fuse(&"20A"))
	await wait_process_frames(2)
	assert_signal_emitted_with_parameters(GameEvents, "interaction_completed", [&"fuses_replaced"])


func test_wrong_rating_does_not_complete() -> void:
	_slots[0].put(_fuse(&"20A"))
	_slots[1].put(_fuse(&"10A"))
	await wait_process_frames(2)
	assert_false(_box.evaluate())
	assert_signal_not_emitted(GameEvents, "interaction_completed")


func test_blown_fuse_does_not_complete() -> void:
	_slots[0].put(_fuse(&"10A", true))
	_slots[1].put(_fuse(&"20A"))
	await wait_process_frames(2)
	assert_false(_box.evaluate())
	assert_signal_not_emitted(GameEvents, "interaction_completed")


func test_removing_a_fuse_makes_it_incomplete() -> void:
	_slots[0].put(_fuse(&"10A"))
	_slots[1].put(_fuse(&"20A"))
	_slots[1].take()
	assert_false(_box.evaluate())


func test_completion_emitted_only_once() -> void:
	_slots[0].put(_fuse(&"10A"))
	_slots[1].put(_fuse(&"20A"))
	await wait_process_frames(2)
	_slots[1].take()
	await wait_process_frames(2)
	_slots[1].put(_fuse(&"20A"))
	await wait_process_frames(2)
	assert_signal_emit_count(GameEvents, "interaction_completed", 1)



func test_day_start_with_task_done_does_not_emit_again() -> void:
	GameState.completed_interactions.append(&"fuses_replaced")
	_slots[0].picked_up_object = _fuse(&"10A")
	_slots[1].picked_up_object = _fuse(&"20A")
	GameEvents.day_started.emit(0)
	GameEvents.power_changed.emit(true)
	_box.evaluate()
	assert_signal_not_emitted(GameEvents, "interaction_completed")
	GameState.completed_interactions.erase(&"fuses_replaced")


func test_day_start_with_task_done_repairs_blown_fuses() -> void:
	GameState.completed_interactions.append(&"fuses_replaced")
	var fuse: Node3D = _fuse(&"10A", true)
	_slots[0].picked_up_object = fuse
	GameEvents.day_started.emit(0)
	GameEvents.power_changed.emit(true)
	assert_false(bool(fuse.get_meta(&"fuse_blown")))
	GameState.completed_interactions.erase(&"fuses_replaced")


func test_powered_day_start_removes_loose_fuses() -> void:
	var kept: Node3D = _fuse(&"10A", true)
	var spare: Node3D = _fuse(&"20A")
	_slots[0].picked_up_object = kept
	GameEvents.day_started.emit(1)
	GameEvents.power_changed.emit(true)
	assert_false(kept.is_queued_for_deletion())
	assert_true(spare.is_queued_for_deletion())


func test_unpowered_day_start_keeps_blown_fuses_and_spares() -> void:
	var blown: Node3D = _fuse(&"10A", true)
	var spare: Node3D = _fuse(&"10A")
	_slots[0].picked_up_object = blown
	GameEvents.day_started.emit(0)
	GameEvents.power_changed.emit(false)
	assert_true(bool(blown.get_meta(&"fuse_blown")))
	assert_false(spare.is_queued_for_deletion())


func test_power_restored_mid_day_does_not_remove_fuses() -> void:
	var spare: Node3D = _fuse(&"10A")
	GameEvents.day_started.emit(0)
	GameEvents.power_changed.emit(false)
	GameEvents.power_changed.emit(true)
	assert_false(spare.is_queued_for_deletion())
