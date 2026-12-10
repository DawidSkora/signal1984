class_name AmbientSoundscape
extends Node
## Room ambience: muffled window loop (always), transformer hum and relay tick (powered only).

@export var window_player: AudioStreamPlayer3D
@export var hum_player: AudioStreamPlayer3D
@export var relay_player: AudioStreamPlayer3D
@export var window_bus: StringName = &"AmbienceWindow"
@export var window_cutoff_hz: float = 900.0
@export var start_powered: bool = true


func _ready() -> void:
	AudioBusUtil.ensure_lowpass_bus(window_bus, window_cutoff_hz)
	if window_player != null:
		window_player.bus = window_bus
		window_player.play()
	GameEvents.power_changed.connect(_on_power_changed)
	_on_power_changed(start_powered)


func _on_power_changed(powered: bool) -> void:
	for player: AudioStreamPlayer3D in [hum_player, relay_player]:
		if player == null:
			continue
		if powered and not player.playing:
			player.play()
		elif not powered:
			player.stop()
