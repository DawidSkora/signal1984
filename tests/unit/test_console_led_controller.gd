extends GutTest
## ConsoleLedController: power LED pulse, signal LED lock/flicker, power override.

var _ctl: ConsoleLedController
var _power: MeshInstance3D
var _signal: MeshInstance3D
var _shared: StandardMaterial3D


func _led() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.material_override = _shared
	add_child_autofree(m)
	return m


func before_each() -> void:
	_shared = StandardMaterial3D.new()
	_shared.emission_enabled = true
	_shared.emission_energy_multiplier = 1.0
	_power = _led()
	_signal = _led()
	_ctl = ConsoleLedController.new()
	_ctl.power_led = _power
	_ctl.signal_led = _signal
	_ctl.pulse_period_s = 0.2
	_ctl.pulse_min_energy = 0.8
	_ctl.pulse_max_energy = 2.0
	_ctl.locked_energy = 2.5
	_ctl.flicker_step_s = 0.02
	_ctl.start_powered = true
	add_child_autofree(_ctl)


func test_shared_material_not_mutated() -> void:
	GameEvents.emit_signal(&"frequency_locked", 100.0)
	await wait_seconds(0.15)
	assert_eq(_shared.emission_energy_multiplier, 1.0)


func test_power_off_zeroes_both() -> void:
	GameEvents.emit_signal(&"frequency_locked", 100.0)
	GameEvents.emit_signal(&"power_changed", false)
	assert_eq(_ctl.get_power_energy(), 0.0)
	assert_eq(_ctl.get_signal_energy(), 0.0)


func test_power_off_stays_zero_over_time() -> void:
	GameEvents.emit_signal(&"power_changed", false)
	await wait_seconds(0.3)
	assert_eq(_ctl.get_power_energy(), 0.0)


func test_power_on_pulses_within_range() -> void:
	GameEvents.emit_signal(&"power_changed", false)
	GameEvents.emit_signal(&"power_changed", true)
	var lo: float = INF
	var hi: float = -INF
	for i: int in 12:
		await wait_seconds(0.03)
		var e: float = _ctl.get_power_energy()
		lo = minf(lo, e)
		hi = maxf(hi, e)
	assert_gte(lo, 0.8 - 0.01)
	assert_lte(hi, 2.0 + 0.01)
	assert_gt(hi - lo, 0.1, "energy should vary")


func test_locked_sets_locked_energy() -> void:
	GameEvents.emit_signal(&"frequency_locked", 100.0)
	assert_eq(_ctl.get_signal_energy(), 2.5)


func test_lost_zeroes_signal() -> void:
	GameEvents.emit_signal(&"frequency_locked", 100.0)
	GameEvents.emit_signal(&"frequency_lost")
	assert_eq(_ctl.get_signal_energy(), 0.0)


func test_transmission_flicker_changes_energy() -> void:
	GameEvents.emit_signal(&"frequency_locked", 100.0)
	GameEvents.emit_signal(&"radio_transmission_started", "t")
	var seen: Dictionary = {}
	for i: int in 15:
		await wait_seconds(0.025)
		seen[snappedf(_ctl.get_signal_energy(), 0.001)] = true
	assert_gt(seen.size(), 1)


func test_transmission_end_returns_to_locked() -> void:
	GameEvents.emit_signal(&"frequency_locked", 100.0)
	GameEvents.emit_signal(&"radio_transmission_started", "t")
	await wait_seconds(0.1)
	GameEvents.emit_signal(&"radio_transmission_ended", "t")
	await wait_seconds(0.1)
	assert_eq(_ctl.get_signal_energy(), 2.5)


func test_transmission_end_without_lock_is_off() -> void:
	GameEvents.emit_signal(&"radio_transmission_started", "t")
	await wait_seconds(0.1)
	GameEvents.emit_signal(&"radio_transmission_ended", "t")
	await wait_seconds(0.1)
	assert_eq(_ctl.get_signal_energy(), 0.0)


func test_unpowered_overrides_lock() -> void:
	GameEvents.emit_signal(&"power_changed", false)
	GameEvents.emit_signal(&"frequency_locked", 100.0)
	assert_eq(_ctl.get_signal_energy(), 0.0)
	GameEvents.emit_signal(&"radio_transmission_started", "t")
	await wait_seconds(0.1)
	assert_eq(_ctl.get_signal_energy(), 0.0)
