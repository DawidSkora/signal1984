extends RefCounted
## Test helper (not a test): snapshots GameState and the real save file, then restores them.
## Usage: const SaveGuard = preload("res://tests/unit/save_guard.gd"); var _guard := SaveGuard.new()

var _index: int = 0
var _done: Array[StringName] = []
var _flags: Dictionary = {}
var _had_save: bool = false
var _bytes: PackedByteArray = PackedByteArray()


func backup() -> void:
	_index = GameState.current_day_index
	_done = GameState.completed_interactions.duplicate()
	_flags = GameState.flags.duplicate()
	_had_save = FileAccess.file_exists(GameState.SAVE_PATH)
	if _had_save:
		_bytes = FileAccess.get_file_as_bytes(GameState.SAVE_PATH)


func restore() -> void:
	GameState.current_day_index = _index
	GameState.completed_interactions = _done
	GameState.flags = _flags
	if _had_save:
		var f: FileAccess = FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(_bytes)
		f.close()
	elif FileAccess.file_exists(GameState.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.SAVE_PATH))
