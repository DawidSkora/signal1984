class_name RadioTuner
extends Node
## Component: maps an XRToolsInteractableHinge angle to a radio frequency.
## Add as a child of the radio prefab and point `hinge` at the knob's hinge node.
## Does NOT implement grabbing/rotation - godot-xr-tools does that.
##
## Emits GameEvents.frequency_changed; static volume follows the distance to the
## day's target (received via GameEvents.radio_target_changed).

const RADIO_BUS: StringName = &"Radio"

@export var config: TunerConfig
## XRToolsInteractableHinge (typed as Node3D so the script parses without the plugin).
@export var hinge: Node3D
@export var static_player: AudioStreamPlayer3D
@export var tick_player: AudioStreamPlayer3D
@export var start_frequency_mhz: float = 88.0

var frequency_mhz: float = 0.0
var _target_mhz: float = -1.0
var _tolerance_mhz: float = 0.0


func _ready() -> void:
	if config == null:
		config = TunerConfig.new()
	var bandpass: AudioEffectBandPassFilter = AudioBusUtil.ensure_bandpass_bus(RADIO_BUS)
	AudioBusUtil.configure_bandpass(bandpass, config.bandpass_cutoff_hz, config.bandpass_resonance)
	_setup_players()
	GameEvents.radio_target_changed.connect(_on_radio_target_changed)
	if hinge != null and hinge.has_signal(&"hinge_moved"):
		# The setter only aligns the knob visually (it does not emit hinge_moved);
		# the explicit set_frequency() below reports the start value.
		if &"hinge_position" in hinge:
			hinge.set(&"hinge_position", config.frequency_to_angle(start_frequency_mhz))
		hinge.connect(&"hinge_moved", set_angle)
	else:
		push_warning("RadioTuner: `hinge` missing or not an XRToolsInteractableHinge.")
	set_frequency(start_frequency_mhz)


## Called by the hinge (degrees). Public so it can be driven from tests/debug UI.
func set_angle(angle_deg: float) -> void:
	set_frequency(config.angle_to_frequency(angle_deg))


func set_frequency(new_mhz: float) -> void:
	new_mhz = clampf(new_mhz, config.min_frequency_mhz, config.max_frequency_mhz)
	if is_equal_approx(new_mhz, frequency_mhz):
		return
	frequency_mhz = new_mhz
	_update_static()
	if tick_player != null and tick_player.stream != null:
		tick_player.play()
	GameEvents.frequency_changed.emit(frequency_mhz)


## 0.0 = pure static, 1.0 = clean signal.
func get_signal_strength() -> float:
	if _target_mhz < 0.0:
		return 0.0
	var distance: float = maxf(absf(frequency_mhz - _target_mhz) - _tolerance_mhz, 0.0)
	return 1.0 - clampf(distance / config.static_falloff_mhz, 0.0, 1.0)


func _setup_players() -> void:
	if static_player != null:
		static_player.bus = RADIO_BUS
		if config.static_stream != null:
			static_player.stream = config.static_stream
		if static_player.stream != null and not static_player.playing:
			static_player.play()
	if tick_player != null:
		tick_player.bus = RADIO_BUS
		if config.tick_stream != null:
			tick_player.stream = config.tick_stream


func _update_static() -> void:
	if static_player == null:
		return
	var strength: float = get_signal_strength()
	static_player.volume_db = lerpf(config.static_max_db, config.static_min_db, strength)


func _on_radio_target_changed(target_mhz: float, tolerance_mhz: float) -> void:
	_target_mhz = target_mhz
	_tolerance_mhz = tolerance_mhz
	_update_static()
