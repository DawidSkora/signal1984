extends GutTest
## TapePlayer state machine and GameEvents contract.

var _deck: TapePlayer


func _make_tape(id: StringName) -> TapeData:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 8000
	var data := PackedByteArray()
	data.resize(8000 * 2) # 1 s of 16-bit silence
	wav.data = data
	var t := TapeData.new()
	t.tape_id = id
	t.stream = wav
	return t


func before_each() -> void:
	var audio := AudioStreamPlayer3D.new()
	add_child_autofree(audio)
	_deck = TapePlayer.new()
	_deck.audio_player = audio
	add_child_autofree(_deck)
	watch_signals(GameEvents)


func test_starts_empty() -> void:
	assert_eq(_deck.state, TapePlayer.State.EMPTY)


func test_insert_moves_to_stopped_and_emits() -> void:
	var tape: TapeData = _make_tape(&"a")
	_deck.insert_tape(tape)
	assert_eq(_deck.state, TapePlayer.State.STOPPED)
	assert_signal_emitted_with_parameters(GameEvents, "tape_inserted", [tape])


func test_play_moves_to_playing_and_emits() -> void:
	var tape: TapeData = _make_tape(&"a")
	_deck.insert_tape(tape)
	_deck.play()
	assert_eq(_deck.state, TapePlayer.State.PLAYING)
	assert_signal_emitted_with_parameters(GameEvents, "tape_playback_started", [tape])


func test_stop_moves_to_stopped_and_emits() -> void:
	var tape: TapeData = _make_tape(&"a")
	_deck.insert_tape(tape)
	_deck.play()
	_deck.stop()
	assert_eq(_deck.state, TapePlayer.State.STOPPED)
	assert_signal_emitted_with_parameters(GameEvents, "tape_playback_stopped", [tape])


func test_eject_moves_to_empty_and_emits() -> void:
	var tape: TapeData = _make_tape(&"a")
	_deck.insert_tape(tape)
	_deck.eject()
	assert_eq(_deck.state, TapePlayer.State.EMPTY)
	assert_signal_emitted_with_parameters(GameEvents, "tape_ejected", [tape])


func test_eject_while_playing_stops_first() -> void:
	_deck.insert_tape(_make_tape(&"a"))
	_deck.play()
	_deck.eject()
	assert_signal_emitted(GameEvents, "tape_playback_stopped")
	assert_eq(_deck.state, TapePlayer.State.EMPTY)


func test_play_while_empty_does_nothing() -> void:
	_deck.play()
	assert_eq(_deck.state, TapePlayer.State.EMPTY)
	assert_signal_not_emitted(GameEvents, "tape_playback_started")


func test_inserting_second_tape_ejects_first() -> void:
	var first: TapeData = _make_tape(&"a")
	var second: TapeData = _make_tape(&"b")
	_deck.insert_tape(first)
	_deck.insert_tape(second)
	assert_signal_emitted_with_parameters(GameEvents, "tape_ejected", [first])
	assert_eq(_deck.tape, second)
	assert_eq(_deck.state, TapePlayer.State.STOPPED)


func test_toggle_alternates_play_and_stop() -> void:
	_deck.insert_tape(_make_tape(&"a"))
	_deck.toggle()
	assert_eq(_deck.state, TapePlayer.State.PLAYING)
	_deck.toggle()
	assert_eq(_deck.state, TapePlayer.State.STOPPED)
