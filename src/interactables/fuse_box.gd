class_name FuseBox
extends Node
## Maintenance task component: the box is fixed when every snap zone holds an
## intact fuse of the rating that slot needs. Snapping is done by xr-tools.
##
## Fuse pickables: group `fuse`, meta `fuse_rating` (StringName), `fuse_blown` (bool).
## Emits GameEvents.interaction_completed(task_id) once.

## XRToolsSnapZone nodes (typed Node3D so the script parses without the plugin).
@export var slots: Array[Node3D] = []
## Required fuse rating per slot (same order as `slots`).
@export var slot_ratings: Array[StringName] = []
@export var task_id: StringName = &"fuses_replaced"

var _done: bool = false


func _ready() -> void:
	for slot: Node3D in slots:
		if slot == null:
			continue
		if slot.has_signal(&"has_picked_up"):
			slot.connect(&"has_picked_up", _on_slot_changed)
		if slot.has_signal(&"has_dropped"):
			slot.connect(&"has_dropped", _on_slot_changed)
	GameEvents.day_started.connect(_on_day_started)


## True when every slot holds an intact fuse of the right rating. Emits the task once.
func evaluate() -> bool:
	if slots.is_empty() or slots.size() != slot_ratings.size():
		return false
	for i: int in slots.size():
		if not _slot_ok(slots[i], slot_ratings[i]):
			return false
	if not _done:
		_done = true
		GameEvents.interaction_completed.emit(task_id)
	return true


func _slot_ok(slot: Node3D, rating: StringName) -> bool:
	if slot == null:
		return false
	var fuse: Object = slot.get(&"picked_up_object") as Object
	if fuse == null or not is_instance_valid(fuse):
		return false
	if StringName(fuse.get_meta(&"fuse_rating", &"")) != rating:
		return false
	return not bool(fuse.get_meta(&"fuse_blown", true))


func _on_slot_changed(_arg: Variant = null) -> void:
	# has_dropped fires before picked_up_object is cleared in some xr-tools versions.
	evaluate.call_deferred()


## Continue mid-day: the task is already in the save, so the fuses are good.
func _on_day_started(_day_index: int) -> void:
	if not GameState.completed_interactions.has(task_id):
		return
	_done = true
	for slot: Node3D in slots:
		var fuse: Object = slot.get(&"picked_up_object") as Object if slot != null else null
		if fuse != null and is_instance_valid(fuse):
			fuse.set_meta(&"fuse_blown", false)
			if fuse is Node:
				(fuse as Node).propagate_call(&"refresh_fuse_visual")
