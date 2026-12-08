extends Node
## Lightweight game state + persistence (autoload: GameState).
##
## Stores only progression data. Narrative variables belong to Dialogic;
## use `flags` only for state that devices/scenes need outside of dialogue.

const SAVE_PATH: String = "user://savegame.save"
const SAVE_VERSION: int = 1
const SECTION: String = "progress"
## Optional-find interaction prefixes; each counts once into a story variable.
const CLUE_PREFIX: String = "clue:"
const KEY_PREFIX: String = "key:"

## 0-based index into DayManager.days.
var current_day_index: int = 0
## Interactions already completed in the current day (survives a mid-day quit).
var completed_interactions: Array[StringName] = []
## Free-form persistent flags (bool/int/float/String only).
var flags: Dictionary = {}


func _ready() -> void:
	load_game()
	GameEvents.interaction_completed.connect(_on_interaction_completed)
	GameEvents.day_completed.connect(_on_day_completed)


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value(SECTION, "version", SAVE_VERSION)
	cfg.set_value(SECTION, "current_day_index", current_day_index)
	cfg.set_value(SECTION, "completed_interactions", _to_string_array(completed_interactions))
	cfg.set_value(SECTION, "flags", flags)
	var err: Error = cfg.save(SAVE_PATH)
	if err != OK:
		push_error("GameState: save failed (%s)" % error_string(err))
		return
	GameEvents.game_saved.emit()


func load_game() -> bool:
	if not has_save():
		return false
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		push_warning("GameState: corrupt save, starting fresh")
		return false
	if int(cfg.get_value(SECTION, "version", 0)) != SAVE_VERSION:
		push_warning("GameState: save version mismatch, starting fresh")
		return false
	current_day_index = int(cfg.get_value(SECTION, "current_day_index", 0))
	completed_interactions.clear()
	for id: String in cfg.get_value(SECTION, "completed_interactions", PackedStringArray()):
		completed_interactions.append(StringName(id))
	flags = cfg.get_value(SECTION, "flags", {})
	GameEvents.game_loaded.emit()
	return true


func reset() -> void:
	current_day_index = 0
	completed_interactions.clear()
	flags.clear()
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


func set_flag(key: String, value: Variant) -> void:
	flags[key] = value


func get_flag(key: String, default_value: Variant = null) -> Variant:
	return flags.get(key, default_value)


func _on_interaction_completed(interaction_id: StringName) -> void:
	if interaction_id in completed_interactions:
		return
	completed_interactions.append(interaction_id)
	var text: String = String(interaction_id)
	if text.begins_with(CLUE_PREFIX):
		_bump_flag("tape_clues_found", 7)
	elif text.begins_with(KEY_PREFIX):
		_bump_flag("math_key_fragments", 4)
	save_game()


func _on_day_completed(day_index: int) -> void:
	current_day_index = day_index + 1
	completed_interactions.clear()
	save_game()


func _bump_flag(key: String, max_value: int) -> void:
	flags[key] = mini(int(flags.get(key, 0)) + 1, max_value)


func _to_string_array(ids: Array[StringName]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for id: StringName in ids:
		out.append(String(id))
	return out
