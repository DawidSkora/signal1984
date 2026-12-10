class_name AmbientSoundscape
extends Node
## Room ambience: muffled window loop (always) whose level swells in slow gusts, as if the
## storm leans on thick walls; transformer hum and relay tick close by (powered only).

@export var window_player: AudioStreamPlayer3D
@export var hum_player: AudioStreamPlayer3D
@export var relay_player: AudioStreamPlayer3D
@export var window_bus: StringName = &"AmbienceWindow"
@export var window_cutoff_hz: float = 900.0
@export var start_powered: bool = true
@export var gust_min_db: float = -9.0
@export var gust_max_db: float = 0.0
@export var gust_min_s: float = 3.0
@export var gust_max_s: float = 9.0

var _gust_timer: Timer


func _ready() -> void:
	AudioBusUtil.ensure_lowpass_bus(window_bus, window_cutoff_hz)
	if window_player != null:
		window_player.bus = window_bus
		window_player.play()
		_gust_timer = Timer.new()
		_gust_timer.one_shot = true
		add_child(_gust_timer)
		_gust_timer.timeout.connect(_on_gust_timer_timeout)
		_gust_timer.start(gust_min_s)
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


func _on_gust_timer_timeout() -> void:
	var duration: float = randf_range(gust_min_s, gust_max_s)
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(window_player, "volume_db", randf_range(gust_min_db, gust_max_db), duration)
	_gust_timer.start(duration)
