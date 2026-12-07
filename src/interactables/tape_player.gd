class_name TapePlayer
extends Node
## Component: tape deck controller (EMPTY / STOPPED / PLAYING).
## Wiring (all optional, godot-xr-tools nodes typed loosely so the script parses
## without the plugin):
##   tape_slot    - XRToolsSnapZone; a snapped pickable must carry metadata `tape_data` (TapeData)
##   play_button  - XRToolsInteractableAreaButton (signal button_pressed)
##   stop_button  - XRToolsInteractableAreaButton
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


func _ready() -> void:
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
	audio_player.stream = tape.stream
	audio_player.volume_db = tape.volume_db
	AudioBusUtil.configure_bandpass(_bandpass, tape.bandpass_cutoff_hz, tape.bandpass_resonance)
	_set_state(State.STOPPED)
	GameEvents.tape_inserted.emit(tape)


func eject() -> void:
	if tape == null:
		return
	stop()
	var old: TapeData = tape
	tape = null
	audio_player.stream = null
	_set_state(State.EMPTY)
	GameEvents.tape_ejected.emit(old)


func play() -> void:
	if state != State.STOPPED or tape.stream == null:
		return
	# Resume from the last position like a real deck (no auto-rewind).
	audio_player.play(_resume_position)
	_set_state(State.PLAYING)
	GameEvents.tape_playback_started.emit(tape)


func stop() -> void:
	if state != State.PLAYING:
		return
	_resume_position = audio_player.get_playback_position()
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
	_set_state(State.STOPPED)
	GameEvents.tape_playback_finished.emit(tape)


func _on_slot_picked_up(what: Node) -> void:
	if what != null and what.has_meta(TAPE_META):
		insert_tape(what.get_meta(TAPE_META) as TapeData)
	else:
		push_warning("TapePlayer: snapped object has no `%s` metadata." % TAPE_META)


func _connect_if(source: Object, signal_name: StringName, callable: Callable) -> void:
	if source != null and source.has_signal(signal_name):
		source.connect(signal_name, callable)
