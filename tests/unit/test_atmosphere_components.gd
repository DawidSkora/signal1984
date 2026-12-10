extends GutTest
## Art-direction components: IrregularBlinker, NeedleJitter, PhosphorFlicker, RoomPowerLights bulbs.


func _mesh(mat: StandardMaterial3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.material_override = mat
	add_child_autofree(m)
	return m


func _emissive() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.emission_enabled = true
	mat.emission_energy_multiplier = 1.0
	return mat


func test_blinker_blinks_while_powered_and_keeps_shared_material() -> void:
	var shared := _emissive()
	var blinker := IrregularBlinker.new()
	blinker.target = _mesh(shared)
	blinker.on_min_s = 0.02
	blinker.on_max_s = 0.03
	blinker.off_min_s = 0.02
	blinker.off_max_s = 0.03
	add_child_autofree(blinker)
	var seen_lit: bool = false
	for i: int in 20:
		await wait_seconds(0.01)
		seen_lit = seen_lit or blinker.is_lit()
	assert_true(seen_lit, "lamp lit at least once")
	assert_eq(shared.emission_energy_multiplier, 1.0, "shared material untouched")


func test_blinker_dark_without_power() -> void:
	var blinker := IrregularBlinker.new()
	var mesh := _mesh(_emissive())
	blinker.target = mesh
	add_child_autofree(blinker)
	blinker.set_powered(false)
	assert_false(blinker.is_lit())
	assert_eq((mesh.material_override as StandardMaterial3D).emission_energy_multiplier, 0.0)


func test_needle_amplitude_follows_lock_and_power() -> void:
	var needle := Node3D.new()
	add_child_autofree(needle)
	var jitter := NeedleJitter.new()
	jitter.target = needle
	add_child_autofree(jitter)
	assert_eq(jitter.get_amplitude_deg(), jitter.idle_amplitude_deg)
	GameEvents.frequency_locked.emit(92.8)
	assert_eq(jitter.get_amplitude_deg(), jitter.locked_amplitude_deg)
	GameEvents.frequency_lost.emit()
	assert_eq(jitter.get_amplitude_deg(), jitter.idle_amplitude_deg)
	jitter.set_powered(false)
	assert_eq(jitter.get_amplitude_deg(), 0.0)
	assert_eq(needle.rotation.z, 0.0, "needle rests when unpowered")


func test_needle_stays_within_amplitude() -> void:
	var needle := Node3D.new()
	add_child_autofree(needle)
	var jitter := NeedleJitter.new()
	jitter.target = needle
	jitter.step_min_s = 0.01
	jitter.step_max_s = 0.02
	add_child_autofree(jitter)
	for i: int in 10:
		await wait_seconds(0.02)
		assert_lte(absf(needle.rotation.z), deg_to_rad(jitter.idle_amplitude_deg) + 0.0001)


func test_phosphor_pick_alpha() -> void:
	var flicker := PhosphorFlicker.new()
	flicker.target = _mesh(StandardMaterial3D.new())
	add_child_autofree(flicker)
	assert_eq(flicker.pick_alpha(0.0), flicker.dip_alpha, "low roll dips")
	var a: float = flicker.pick_alpha(0.99)
	assert_between(a, flicker.base_alpha - flicker.shimmer, flicker.base_alpha + flicker.shimmer)


func test_room_power_lights_drive_bulbs() -> void:
	var shared := _emissive()
	var bulb := _mesh(shared)
	var rpl := RoomPowerLights.new()
	var bulbs: Array[GeometryInstance3D] = [bulb]
	rpl.bulbs = bulbs
	rpl.bulb_powered_energy = 5.0
	rpl.bulb_unpowered_energy = 0.25
	add_child_autofree(rpl)
	rpl.set_powered(true)
	assert_eq((bulb.material_override as StandardMaterial3D).emission_energy_multiplier, 5.0)
	rpl.set_powered(false)
	assert_eq((bulb.material_override as StandardMaterial3D).emission_energy_multiplier, 0.25)
	assert_eq(shared.emission_energy_multiplier, 1.0, "shared material untouched")
