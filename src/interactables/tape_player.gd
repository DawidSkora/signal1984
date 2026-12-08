class_name TapePlayer
extends Node
## Component: tape deck controller (EMPTY / STOPPED / PLAYING).
## Wiring (all optional, godot-xr-tools nodes typed loosely so the script parses
## without the plugin):
##   tape_slot    - XRToolsSnapZone; a snapped pickable must carry metadata `tape_data` (TapeData)
##   play_button  - XRToolsInteractableAreaButton (signal button_pressed)
##   stop_button  - XRToolsInteractableAreaButton
## Play is refused while the room is unpowered (GameEvents.power_changed).
## One-shot timers (no _process) fire tape_listened / the clue from the playback position.
## Audio is routed through the "Tape" bus with an AudioEffectBandPassFilter.

enum State { EMPTY, STOPPED, PLAYING }

signal state_changed(new_state: State)

const TAPE_BUS: StringName = &"Tape"
const TAPE_META: StringName = &"tape_data"

@export var audio_player: AudioStreamPlayer3D
@export var tape_slot: Node3D
@export var play_button: Node3D
@export var stop_button: Node3D

var state: State = State.EMPTY
var tape: TapeData = null
var _bandpass: AudioEffectBandPassFilter = null
var _resume_position: float = 0.0
var _powered: bool = true
var _listened_sent: bool = false
var _listened_timer: Timer = null
var _clue_timer: Timer = null


func _ready() -> void:
	_listened_timer = _make_timer(_on_listened_timeout)
	_clue_timer = _make_timer(_on_clue_timeout)
	GameEvents.power_changed.connect(_on_power_changed)
	_bandpass = AudioBusUtil.ensure_bandpass_bus(TAPE_BUS)
	if audio_player == null:
		push_error("TapePlayer: audio_player is not assigned.")
		return
	audio_player.bus = TAPE_BUS
	audio_player.finished.connect(_on_audio_finished)
	_connect_if(tape_slot, &"has_picked_up", _on_slot_picked_up)
	_connect_if(tape_slot, &"has_dropped", eject)
	_connect_if(play_button, &"button_pressed", func(_b: Variant) -> void: play())
	_connect_if(stop_button, &"button_pressed", func(_b: Variant) -> void: stop())


func insert_tape(new_tape: TapeData) -> void:
	if new_tape == null:
		return
	if tape != null:
		eject()
	tape = new_tape
	_listened_sent = false
	audio_player.stream = tape.stream
	audio_player.volume_db = tape.volume_db
	AudioBusUtil.configure_bandpass(_bandpass, tape.bandpass_cutoff_hz, tape.bandpass_resonance)
	_set_state(State.STOPPED)
	GameEvents.tape_inserted.emit(tape)


func eject() -> void:
	if tape == null:
		return
	stop()
	_cancel_timers()
	var old: TapeData = tape
	tape = null
	audio_player.stream = null
	_set_state(State.EMPTY)
	GameEvents.tape_ejected.emit(old)


func play() -> void:
	if not _powered or state != State.STOPPED or tape.stream == null:
		return
	# Resume from the last position like a real deck (no auto-rewind).
	audio_player.play(_resume_position)
	if not _listened_sent:
		_arm(_listened_timer, tape.listened_time_s)  # 0 = end of stream (finished signal).
	if tape.clue_id != &"":
		_arm(_clue_timer, tape.clue_time_s)
	_set_state(State.PLAYING)
	GameEvents.tape_playback_started.emit(tape)


func stop() -> void:
	if state != State.PLAYING:
		return
	_resume_position = audio_player.get_playback_position()
	_cancel_timers()
	audio_player.stop()
	_set_state(State.STOPPED)
	GameEvents.tape_playback_stopped.emit(tape)


func toggle() -> void:
	if state == State.PLAYING:
		stop()
	else:
		play()


func _set_state(new_state: State) -> void:
	if new_state == State.EMPTY:
		_resume_position = 0.0
	if state == new_state:
		return
	state = new_state
	state_changed.emit(new_state)


func _on_audio_finished() -> void:
	_resume_position = 0.0
	_cancel_timers()
	_set_state(State.STOPPED)
	if not _listened_sent:
		_listened_sent = true
		GameEvents.tape_listened.emit(tape)
	GameEvents.tape_playback_finished.emit(tape)


func _make_timer(handler: Callable) -> Timer:
	var timer: Timer = Timer.new()
	timer.one_shot = true
	timer.timeout.connect(handler)
	add_child(timer)
	return timer


## Starts the timer for an event at `at_s` into the stream; skipped when already past or unset.
func _arm(timer: Timer, at_s: float) -> void:
	if at_s > _resume_position:
		timer.start(at_s - _resume_position)


func _cancel_timers() -> void:
	_listened_timer.stop()
	_clue_timer.stop()


func _on_listened_timeout() -> void:
	if tape != null and not _listened_sent:
		_listened_sent = true
		GameEvents.tape_listened.emit(tape)


func _on_clue_timeout() -> void:
	if tape != null:
		GameEvents.interaction_completed.emit(tape.clue_id)


func _on_power_changed(powered: bool) -> void:
	_powered = powered
	if not powered:
		stop()


func _on_slot_picked_up(what: Node) -> void:
	if what != null and what.has_meta(TAPE_META):
		insert_tape(what.get_meta(TAPE_META) as TapeData)
	else:
		push_warning("TapePlayer: snapped object has no `%s` metadata." % TAPE_META)


func _connect_if(source: Object, signal_name: StringName, callable: Callable) -> void:
	if source != null and source.has_signal(signal_name):
		source.connect(signal_name, callable)
