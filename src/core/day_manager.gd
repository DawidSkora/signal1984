class_name DayManager
extends Node
## State machine driving a single day: INTRO -> ACTIVE -> COMPLETED.
## All day content comes from DayConfig resources; this script has no story logic.
## Talks to the rest of the game only through GameEvents / GameState.

enum State { IDLE, INTRO, ACTIVE, COMPLETED, FINISHED }

signal state_changed(new_state: State)

const RADIO_TUNED: StringName = &"radio_tuned"

## Ordered list of days (src/resources/days/*.tres).
@export var days: Array[DayConfig] = []
@export var start_on_ready: bool = true

var state: State = State.IDLE
var current_day: DayConfig = null
var _pending: Array[StringName] = []
var _radio_locked: bool = false
var _transmission_requested: bool = false
var _last_frequency_mhz: float = -1.0


func _ready() -> void:
	GameEvents.interaction_completed.connect(_on_interaction_completed)
	GameEvents.frequency_changed.connect(_on_frequency_changed)
	GameEvents.radio_transmission_ended.connect(_on_transmission_ended)
	GameEvents.tape_playback_finished.connect(_on_tape_finished)
	GameEvents.report_requested.connect(_on_report_requested)
	if start_on_ready:
		start_day.call_deferred(GameState.current_day_index)


func start_day(index: int) -> void:
	if index < 0 or index >= days.size():
		_set_state(State.FINISHED)
		GameEvents.all_days_completed.emit()
		return
	current_day = days[index]
	_radio_locked = false
	_transmission_requested = false
	_pending = current_day.required_interactions.duplicate()
	# Resume mid-day progress from the save.
	for done: StringName in GameState.completed_interactions:
		_pending.erase(done)
	GameEvents.radio_target_changed.emit(
		current_day.target_frequency_mhz, current_day.frequency_tolerance_mhz)
	GameEvents.day_started.emit(index)
	if current_day.intro_timeline_id.is_empty() or _is_done(current_day.intro_timeline_id):
		_set_state(State.ACTIVE)
		_check_completion()
	else:
		_set_state(State.INTRO)
		GameEvents.radio_transmission_requested.emit(current_day.intro_timeline_id)


func advance_to_next_day() -> void:
	if state == State.COMPLETED:
		start_day(GameState.current_day_index)


func get_pending_interactions() -> Array[StringName]:
	return _pending.duplicate()


func _set_state(new_state: State) -> void:
	if state == new_state:
		return
	state = new_state
	state_changed.emit(new_state)
	if new_state == State.ACTIVE and _last_frequency_mhz > 0.0:
		_on_frequency_changed(_last_frequency_mhz)  # Knob may already sit on target.


func _check_completion() -> void:
	if state != State.ACTIVE or not _pending.is_empty():
		return
	_set_state(State.COMPLETED)
	var finished_index: int = days.find(current_day)
	GameEvents.day_completed.emit(finished_index)  # GameState advances + saves.
	if current_day.auto_advance:
		advance_to_next_day()


func _on_interaction_completed(interaction_id: StringName) -> void:
	if _pending.has(interaction_id):
		_pending.erase(interaction_id)
		_check_completion()


## True when the timeline already ran today (also after a save/load), so its
## Dialogic variable deltas are never applied twice.
func _is_done(timeline_id: String) -> bool:
	return GameState.completed_interactions.has(StringName("transmission:%s" % timeline_id))


func _on_frequency_changed(frequency_mhz: float) -> void:
	_last_frequency_mhz = frequency_mhz
	if state != State.ACTIVE or current_day == null:
		return
	var on_target: bool = current_day.is_on_target(frequency_mhz)
	if on_target and not _radio_locked:
		_radio_locked = true
		GameEvents.frequency_locked.emit(frequency_mhz)
		GameEvents.interaction_completed.emit(RADIO_TUNED)
		if current_day.has_radio_target() and not _transmission_requested \
				and not _is_done(current_day.radio_timeline_id):
			_transmission_requested = true
			GameEvents.radio_transmission_requested.emit(current_day.radio_timeline_id)
	elif not on_target and _radio_locked:
		_radio_locked = false
		GameEvents.frequency_lost.emit()


func _on_transmission_ended(timeline_id: String) -> void:
	if current_day == null:
		return
	if state == State.INTRO and timeline_id == current_day.intro_timeline_id:
		_set_state(State.ACTIVE)
	GameEvents.interaction_completed.emit(StringName("transmission:%s" % timeline_id))
	_check_completion()


func _on_tape_finished(tape: TapeData) -> void:
	if tape != null:
		GameEvents.interaction_completed.emit(tape.get_interaction_id())


func _on_report_requested() -> void:
	if current_day == null or current_day.report_timeline_id.is_empty():
		return
	if _is_done(current_day.report_timeline_id):
		return
	GameEvents.line_call_requested.emit(current_day.report_timeline_id)
