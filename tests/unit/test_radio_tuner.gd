extends GutTest
## RadioTuner: angle mapping, frequency_changed contract, static volume vs. target.

var _tuner: RadioTuner
var _static: AudioStreamPlayer3D


func before_each() -> void:
	_static = AudioStreamPlayer3D.new()
	add_child_autofree(_static)
	_tuner = RadioTuner.new()
	_tuner.config = TunerConfig.new()
	_tuner.static_player = _static
	add_child_autofree(_tuner)
	watch_signals(GameEvents)


func test_max_angle_gives_max_frequency() -> void:
	_tuner.set_angle(_tuner.config.max_angle_deg)
	assert_almost_eq(_tuner.frequency_mhz, 108.0, 0.001)


func test_frequency_changed_emitted_with_new_value() -> void:
	_tuner.set_angle(_tuner.config.max_angle_deg)
	assert_signal_emitted_with_parameters(GameEvents, "frequency_changed", [108.0])


func test_same_frequency_does_not_reemit() -> void:
	_tuner.set_angle(_tuner.config.max_angle_deg)
	_tuner.set_angle(_tuner.config.max_angle_deg)
	assert_signal_emit_count(GameEvents, "frequency_changed", 1)


func test_set_frequency_clamps_to_band() -> void:
	_tuner.set_frequency(200.0)
	assert_almost_eq(_tuner.frequency_mhz, 108.0, 0.001)


func test_strength_is_zero_without_target() -> void:
	_tuner.set_frequency(96.2)
	assert_eq(_tuner.get_signal_strength(), 0.0)


func test_strength_is_one_on_target() -> void:
	GameEvents.radio_target_changed.emit(96.2, 0.3)
	_tuner.set_frequency(96.2)
	assert_almost_eq(_tuner.get_signal_strength(), 1.0, 0.001)


func test_strength_is_zero_far_from_target() -> void:
	GameEvents.radio_target_changed.emit(96.2, 0.3)
	_tuner.set_frequency(105.0)
	assert_almost_eq(_tuner.get_signal_strength(), 0.0, 0.001)


func test_static_is_quieter_on_target_than_off_target() -> void:
	GameEvents.radio_target_changed.emit(96.2, 0.3)
	_tuner.set_frequency(105.0)
	var off_db: float = _static.volume_db
	_tuner.set_frequency(96.2)
	assert_lt(_static.volume_db, off_db)


func test_static_reaches_min_db_on_target() -> void:
	GameEvents.radio_target_changed.emit(96.2, 0.3)
	_tuner.set_frequency(96.2)
	assert_almost_eq(_static.volume_db, _tuner.config.static_min_db, 0.01)
