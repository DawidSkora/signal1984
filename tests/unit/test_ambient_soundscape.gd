extends GutTest
## AmbientSoundscape + AudioBusUtil.ensure_lowpass_bus.

const BUS: StringName = &"TestAmbienceWindow"

var _amb: AmbientSoundscape
var _window: AudioStreamPlayer3D
var _hum: AudioStreamPlayer3D
var _relay: AudioStreamPlayer3D


func _player() -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	var s := AudioStreamGenerator.new()
	p.stream = s
	add_child_autofree(p)
	return p


func _remove_bus() -> void:
	var i: int = AudioServer.get_bus_index(BUS)
	if i >= 0:
		AudioServer.remove_bus(i)


func before_each() -> void:
	_remove_bus()
	_window = _player()
	_hum = _player()
	_relay = _player()
	_amb = AmbientSoundscape.new()
	_amb.window_player = _window
	_amb.hum_player = _hum
	_amb.relay_player = _relay
	_amb.window_bus = BUS
	_amb.window_cutoff_hz = 900.0
	_amb.start_powered = true
	add_child_autofree(_amb)


func after_each() -> void:
	_remove_bus()


func test_bus_created_with_lowpass_at_cutoff() -> void:
	var i: int = AudioServer.get_bus_index(BUS)
	assert_gte(i, 0)
	assert_eq(AudioServer.get_bus_effect_count(i), 1)
	var fx: AudioEffectLowPassFilter = AudioServer.get_bus_effect(i, 0) as AudioEffectLowPassFilter
	assert_not_null(fx)
	assert_eq(fx.cutoff_hz, 900.0)


func test_ensure_lowpass_bus_is_idempotent() -> void:
	var a: int = AudioBusUtil.ensure_lowpass_bus(BUS, 900.0)
	var count: int = AudioServer.bus_count
	var b: int = AudioBusUtil.ensure_lowpass_bus(BUS, 900.0)
	assert_eq(a, b)
	assert_eq(AudioServer.bus_count, count)
	assert_eq(AudioServer.get_bus_effect_count(b), 1)


func test_window_player_routed_to_bus() -> void:
	assert_eq(_window.bus, BUS)


func test_window_plays() -> void:
	assert_true(_window.playing)


func test_hum_and_relay_play_when_powered() -> void:
	assert_true(_hum.playing)
	assert_true(_relay.playing)


func test_power_off_stops_hum_and_relay_not_window() -> void:
	GameEvents.emit_signal(&"power_changed", false)
	assert_false(_hum.playing)
	assert_false(_relay.playing)
	assert_true(_window.playing)


func test_power_on_restarts_hum_and_relay() -> void:
	GameEvents.emit_signal(&"power_changed", false)
	GameEvents.emit_signal(&"power_changed", true)
	assert_true(_hum.playing)
	assert_true(_relay.playing)
