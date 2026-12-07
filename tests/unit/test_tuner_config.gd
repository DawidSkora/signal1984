extends GutTest
## TunerConfig: knob angle <-> frequency mapping.

var _cfg: TunerConfig


func before_each() -> void:
	_cfg = TunerConfig.new()


func test_min_angle_maps_to_min_frequency() -> void:
	assert_almost_eq(_cfg.angle_to_frequency(_cfg.min_angle_deg), _cfg.min_frequency_mhz, 0.001)


func test_max_angle_maps_to_max_frequency() -> void:
	assert_almost_eq(_cfg.angle_to_frequency(_cfg.max_angle_deg), _cfg.max_frequency_mhz, 0.001)


func test_angle_outside_limits_is_clamped() -> void:
	assert_almost_eq(_cfg.angle_to_frequency(_cfg.max_angle_deg + 90.0), _cfg.max_frequency_mhz, 0.001)


func test_frequency_is_snapped_to_step() -> void:
	var mhz: float = _cfg.angle_to_frequency(1.234)
	assert_almost_eq(fmod(mhz / _cfg.step_mhz, 1.0), 0.0, 0.01)


func test_roundtrip_frequency_angle() -> void:
	var angle: float = _cfg.frequency_to_angle(96.2)
	assert_almost_eq(_cfg.angle_to_frequency(angle), 96.2, _cfg.step_mhz)
