class_name DebugLogger
extends Node
## Debug-only logger: one line per GameEvents event plus periodic perf stats.
## Read on the Quest with `adb logcat -s godot`. Does nothing in release builds.

const PREFIX: String = "[GameEvents]"

## Seconds between [Perf] lines. A value <= 0 disables them.
@export var perf_interval_s: float = 5.0


func _ready() -> void:
	if not OS.is_debug_build():
		return
	GameEvents.frequency_locked.connect(func(mhz: float) -> void: _log("frequency_locked %.2f" % mhz))
	GameEvents.frequency_lost.connect(func() -> void: _log("frequency_lost"))
	GameEvents.radio_target_changed.connect(_on_target_changed)
	GameEvents.radio_transmission_requested.connect(_on_timeline.bind("radio_transmission_requested"))
	GameEvents.radio_transmission_started.connect(_on_timeline.bind("radio_transmission_started"))
	GameEvents.radio_transmission_ended.connect(_on_timeline.bind("radio_transmission_ended"))
	GameEvents.tape_inserted.connect(_on_tape.bind("tape_inserted"))
	GameEvents.tape_ejected.connect(_on_tape.bind("tape_ejected"))
	GameEvents.tape_playback_started.connect(_on_tape.bind("tape_playback_started"))
	GameEvents.tape_playback_stopped.connect(_on_tape.bind("tape_playback_stopped"))
	GameEvents.tape_playback_finished.connect(_on_tape.bind("tape_playback_finished"))
	GameEvents.interaction_completed.connect(_on_interaction)
	GameEvents.day_started.connect(_on_day.bind("day_started"))
	GameEvents.day_completed.connect(_on_day.bind("day_completed"))
	GameEvents.all_days_completed.connect(func() -> void: _log("all_days_completed"))
	GameEvents.phase_changed.connect(func(p: StringName) -> void: _log("phase_changed %s" % p))
	GameEvents.power_changed.connect(func(on: bool) -> void: _log("power_changed %s" % on))
	GameEvents.sleep_requested.connect(func() -> void: _log("sleep_requested"))
	GameEvents.night_started.connect(_on_day.bind("night_started"))
	GameEvents.night_ended.connect(_on_day.bind("night_ended"))
	GameEvents.night_event_ready.connect(func() -> void: _log("night_event_ready"))
	GameEvents.morning_ready.connect(func() -> void: _log("morning_ready"))
	GameEvents.tape_listened.connect(_on_tape.bind("tape_listened"))
	if perf_interval_s > 0.0:
		var timer: Timer = Timer.new()
		timer.wait_time = perf_interval_s
		timer.autostart = true
		timer.timeout.connect(_print_perf)
		add_child(timer)


func _log(message: String) -> void:
	print("%s %s" % [PREFIX, message])


func _print_perf() -> void:
	print("[Perf] fps=%d frame_ms=%.1f draw_calls=%d objects=%d" % [
		int(Performance.get_monitor(Performance.TIME_FPS)),
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
	])


func _on_target_changed(target_mhz: float, tolerance_mhz: float) -> void:
	_log("radio_target_changed target=%.2f tolerance=%.2f" % [target_mhz, tolerance_mhz])


# Bound args arrive after the signal args.
func _on_timeline(timeline_id: String, event_name: String) -> void:
	_log("%s %s" % [event_name, timeline_id])


func _on_tape(tape: TapeData, event_name: String) -> void:
	_log("%s tape_id=%s" % [event_name, tape.tape_id if tape != null else &"<null>"])


func _on_interaction(interaction_id: StringName) -> void:
	_log("interaction_completed %s" % interaction_id)


func _on_day(day_index: int, event_name: String) -> void:
	_log("%s %d" % [event_name, day_index])
