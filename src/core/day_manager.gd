class_name DayManager
extends Node
## State machine driving a single day: INTRO -> ACTIVE -> COMPLETED -> NIGHT.
## All day content comes from DayConfig resources; this script has no story logic.
## Talks to the rest of the game only through GameEvents / GameState.
## Loop: see docs/contracts/m3_day1_loop.md.

enum State { IDLE, INTRO, ACTIVE, COMPLETED, FINISHED, NIGHT }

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
var _report_requested: bool = false
var _last_frequency_mhz: float = -1.0
var _powered: bool = true
var _phase: StringName = &""
var _night_event_started: bool = false


func _ready() -> void:
	GameEvents.interaction_completed.connect(_on_interaction_completed)
	GameEvents.frequency_changed.connect(_on_frequency_changed)
	GameEvents.radio_transmission_ended.connect(_on_transmission_ended)
	GameEvents.tape_listened.connect(_on_tape_listened)
	GameEvents.report_requested.connect(_on_report_requested)
	GameEvents.day_start_requested.connect(start_day)
	GameEvents.sleep_requested.connect(_on_sleep_requested)
	GameEvents.night_event_ready.connect(_on_night_event_ready)
	GameEvents.morning_ready.connect(advance_to_next_day)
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
	_report_requested = false
	_night_event_started = false
	_phase = &""
	_pending = current_day.required_interactions.duplicate()
	# Resume mid-day progress from the save.
	for done: StringName in GameState.completed_interactions:
		_pending.erase(done)
	GameEvents.radio_target_changed.emit(
		current_day.target_frequency_mhz, current_day.frequency_tolerance_mhz)
	GameEvents.day_started.emit(index)
	_powered = not current_day.starts_unpowered or GameState.completed_interactions.has(current_day.maintenance_task_id)
	GameEvents.power_changed.emit(_powered)
	if not current_day.teletype_message_id.is_empty():
		GameEvents.teletype_message_requested.emit(current_day.teletype_message_id)
	if current_day.intro_timeline_id.is_empty() or _is_done(current_day.intro_timeline_id):
		_set_state(State.ACTIVE)
		_check_completion()
		_update_phase()
	else:
		_set_state(State.INTRO)
		_set_phase(&"intro")
		GameEvents.line_call_requested.emit(current_day.intro_timeline_id)


## Debug/auto-advance: finishes the current day (COMPLETED or NIGHT) and starts the next.
func advance_to_next_day() -> void:
	if state != State.COMPLETED and state != State.NIGHT:
		return
	GameEvents.day_completed.emit(days.find(current_day))  # GameState advances + saves.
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


func _set_phase(phase: StringName) -> void:
	if phase != _phase:
		_phase = phase
		GameEvents.phase_changed.emit(phase)


func _update_phase() -> void:
	if state == State.ACTIVE or state == State.COMPLETED:
		_set_phase(DayPhaseGate.phase_for(
			current_day, GameState.completed_interactions, state == State.COMPLETED))


func _check_completion() -> void:
	if state != State.ACTIVE or not _pending.is_empty():
		return
	_set_state(State.COMPLETED)
	_update_phase()
	if current_day.auto_advance:
		advance_to_next_day()


func _on_interaction_completed(interaction_id: StringName) -> void:
	if current_day != null and not _powered and interaction_id == current_day.maintenance_task_id:
		_powered = true
		GameEvents.power_changed.emit(true)
	if _pending.has(interaction_id):
		_pending.erase(interaction_id)
		_check_completion()
	_update_phase()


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
		_update_phase()
	GameEvents.interaction_completed.emit(StringName("transmission:%s" % timeline_id))
	if state == State.NIGHT and _night_event_started and timeline_id == current_day.night_timeline_id:
		GameEvents.night_ended.emit(days.find(current_day))
	_check_completion()


func _on_tape_listened(tape: TapeData) -> void:
	if tape != null:
		GameEvents.interaction_completed.emit(tape.get_interaction_id())


func _on_report_requested() -> void:
	if current_day == null or current_day.report_timeline_id.is_empty():
		return
	if state != State.ACTIVE and state != State.COMPLETED:
		return
	if _report_requested or _is_done(current_day.report_timeline_id):
		return
	if DayPhaseGate.can_report(current_day, GameState.completed_interactions):
		_report_requested = true
		GameEvents.line_call_requested.emit(current_day.report_timeline_id)


func _on_sleep_requested() -> void:
	if state != State.COMPLETED:
		return
	_set_state(State.NIGHT)
	_set_phase(&"night")
	GameEvents.night_started.emit(days.find(current_day))


func _on_night_event_ready() -> void:
	if state != State.NIGHT or _night_event_started:
		return
	var night_id: String = current_day.night_timeline_id
	if night_id.is_empty() or _is_done(night_id):
		GameEvents.night_ended.emit(days.find(current_day))
		return
	_night_event_started = true
	GameEvents.radio_transmission_requested.emit(night_id)
