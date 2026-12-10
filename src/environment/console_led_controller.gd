class_name ConsoleLedController
extends Node
## Animates the radio console LEDs from GameEvents (Tweens only, no _process).

@export var power_led: MeshInstance3D
@export var signal_led: MeshInstance3D
@export var pulse_period_s: float = 2.4
@export var pulse_min_energy: float = 0.8
@export var pulse_max_energy: float = 2.0
@export var locked_energy: float = 2.5
@export var flicker_step_s: float = 0.07
## Title screen state before any power_changed event.
@export var start_powered: bool = true

var _power_mat: StandardMaterial3D
var _signal_mat: StandardMaterial3D
var _power_tween: Tween
var _signal_tween: Tween
var _powered: bool = true
var _locked: bool = false
var _transmitting: bool = false


func _ready() -> void:
	_power_mat = _own_material(power_led)
	_signal_mat = _own_material(signal_led)
	_powered = start_powered
	GameEvents.power_changed.connect(_on_power_changed)
	GameEvents.frequency_locked.connect(_on_frequency_locked)
	GameEvents.frequency_lost.connect(_on_frequency_lost)
	GameEvents.radio_transmission_started.connect(_on_transmission_started)
	GameEvents.radio_transmission_ended.connect(_on_transmission_ended)
	_refresh()


func get_power_energy() -> float:
	return _power_mat.emission_energy_multiplier if _power_mat != null else 0.0


func get_signal_energy() -> float:
	return _signal_mat.emission_energy_multiplier if _signal_mat != null else 0.0


func _own_material(led: MeshInstance3D) -> StandardMaterial3D:
	if led == null or not (led.material_override is StandardMaterial3D):
		return null
	var mat: StandardMaterial3D = (led.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
	led.material_override = mat
	return mat


func _refresh() -> void:
	_kill(_power_tween)
	_kill(_signal_tween)
	_power_tween = null
	_signal_tween = null
	if not _powered:
		_set_energy(_power_mat, 0.0)
		_set_energy(_signal_mat, 0.0)
		return
	if _power_mat != null:
		_power_mat.emission_energy_multiplier = pulse_max_energy
		_power_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		var half: float = maxf(pulse_period_s * 0.5, 0.01)
		_power_tween.tween_property(_power_mat, "emission_energy_multiplier", pulse_min_energy, half)
		_power_tween.tween_property(_power_mat, "emission_energy_multiplier", pulse_max_energy, half)
	if _transmitting and _signal_mat != null:
		var step: float = maxf(flicker_step_s, 0.01)
		_signal_tween = create_tween().set_loops()
		_signal_tween.tween_property(_signal_mat, "emission_energy_multiplier", locked_energy * 0.3, step)
		_signal_tween.tween_property(_signal_mat, "emission_energy_multiplier", locked_energy, step * 1.5)
	else:
		_set_energy(_signal_mat, locked_energy if _locked else 0.0)


func _set_energy(mat: StandardMaterial3D, value: float) -> void:
	if mat != null:
		mat.emission_energy_multiplier = value


func _kill(tween: Tween) -> void:
	if tween != null and tween.is_valid():
		tween.kill()


func _on_power_changed(powered: bool) -> void:
	_powered = powered
	_refresh()


func _on_frequency_locked(_frequency_mhz: float) -> void:
	_locked = true
	_refresh()


func _on_frequency_lost() -> void:
	_locked = false
	_refresh()


func _on_transmission_started(_timeline_id: String) -> void:
	_transmitting = true
	_refresh()


func _on_transmission_ended(_timeline_id: String) -> void:
	_transmitting = false
	_refresh()
