extends GutTest
## TapePlayer M3 additions: power gating, tape_listened and clue timers.

var _deck: TapePlayer
var _audio: AudioStreamPlayer3D


func _make_tape(listened_s: float, clue_s: float = 0.0, clue: StringName = &"") -> TapeData:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 8000
	var data := PackedByteArray()
	data.resize(8000 * 2 * 5) # 5 s of silence
	wav.data = data
	var t := TapeData.new()
	t.tape_id = &"n01"
	t.stream = wav
	t.set(&"listened_time_s", listened_s)
	t.set(&"clue_time_s", clue_s)
	t.set(&"clue_id", clue)
	return t


func before_each() -> void:
	_audio = AudioStreamPlayer3D.new()
	add_child_autofree(_audio)
	_deck = TapePlayer.new()
	_deck.audio_player = _audio
	add_child_autofree(_deck)
	watch_signals(GameEvents)


func test_powered_by_default() -> void:
	_deck.insert_tape(_make_tape(0.0))
	_deck.play()
	assert_eq(_deck.state, TapePlayer.State.PLAYING)


func test_play_refused_while_unpowered() -> void:
	GameEvents.emit_signal(&"power_changed", false)
	_deck.insert_tape(_make_tape(0.0))
	_deck.play()
	assert_eq(_deck.state, TapePlayer.State.STOPPED)
	assert_signal_not_emitted(GameEvents, "tape_playback_started")


func test_play_allowed_again_after_power_returns() -> void:
	GameEvents.emit_signal(&"power_changed", false)
	GameEvents.emit_signal(&"power_changed", true)
	_deck.insert_tape(_make_tape(0.0))
	_deck.play()
	assert_eq(_deck.state, TapePlayer.State.PLAYING)


func test_insert_still_works_while_unpowered() -> void:
	GameEvents.emit_signal(&"power_changed", false)
	_deck.insert_tape(_make_tape(0.0))
	assert_eq(_deck.state, TapePlayer.State.STOPPED)


func test_tape_listened_emitted_after_listened_time() -> void:
	var tape: TapeData = _make_tape(0.1)
	_deck.insert_tape(tape)
	_deck.play()
	await wait_seconds(0.4)
	assert_signal_emitted_with_parameters(GameEvents, "tape_listened", [tape])


func test_tape_listened_not_emitted_before_time() -> void:
	_deck.insert_tape(_make_tape(3.0))
	_deck.play()
	await wait_seconds(0.2)
	assert_signal_not_emitted(GameEvents, "tape_listened")


func test_tape_listened_on_finish_when_time_is_zero() -> void:
	var tape: TapeData = _make_tape(0.0)
	_deck.insert_tape(tape)
	_deck.play()
	_audio.finished.emit()
	assert_signal_emitted_with_parameters(GameEvents, "tape_listened", [tape])


func test_stop_cancels_listened_timer() -> void:
	_deck.insert_tape(_make_tape(0.2))
	_deck.play()
	_deck.stop()
	await wait_seconds(0.5)
	assert_signal_not_emitted(GameEvents, "tape_listened")


func test_eject_cancels_listened_timer() -> void:
	_deck.insert_tape(_make_tape(0.2))
	_deck.play()
	_deck.eject()
	await wait_seconds(0.5)
	assert_signal_not_emitted(GameEvents, "tape_listened")


func test_clue_completed_at_clue_time() -> void:
	_deck.insert_tape(_make_tape(3.0, 0.1, &"clue:n01"))
	_deck.play()
	await wait_seconds(0.4)
	assert_signal_emitted_with_parameters(GameEvents, "interaction_completed", [&"clue:n01"])


func test_clue_not_completed_when_stopped_early() -> void:
	_deck.insert_tape(_make_tape(3.0, 0.2, &"clue:n01"))
	_deck.play()
	_deck.stop()
	await wait_seconds(0.5)
	assert_signal_not_emitted(GameEvents, "interaction_completed")


func test_no_clue_emitted_when_clue_id_empty() -> void:
	_deck.insert_tape(_make_tape(3.0, 0.1))
	_deck.play()
	await wait_seconds(0.4)
	assert_signal_not_emitted(GameEvents, "interaction_completed")


func test_listened_fires_at_stream_end_when_time_exceeds_length() -> void:
	var tape: TapeData = _make_tape(60.0)
	_deck.insert_tape(tape)
	_deck.play()
	_audio.finished.emit()
	assert_signal_emitted_with_parameters(GameEvents, "tape_listened", [tape])


func test_listened_fires_only_once() -> void:
	_deck.insert_tape(_make_tape(60.0))
	_deck.play()
	_audio.finished.emit()
	_deck.play()
	_audio.finished.emit()
	assert_signal_emit_count(GameEvents, "tape_listened", 1)
