class_name RadioLock
extends Node
## Turns dial movement into a station lock: the dial must stay within the day's
## tolerance for `dwell_s` before GameEvents.frequency_locked fires, so sweeping
## quickly across the band never triggers a transmission. Leaving the target after
## a lock emits frequency_lost. Target comes from GameEvents.radio_target_changed.

## Seconds the dial must rest on the target before the station locks.
@export var dwell_s: float = 1.5

var _target_mhz: float = -1.0
var _tolerance_mhz: float = 0.0
var _last_mhz: float = -1.0
var _on_target: bool = false
var _locked: bool = false
var _timer: Timer


func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(_on_dwell_timeout)
	GameEvents.radio_target_changed.connect(_on_target_changed)
	GameEvents.frequency_changed.connect(_on_frequency_changed)


func is_locked() -> bool:
	return _locked


func _on_target_changed(target_mhz: float, tolerance_mhz: float) -> void:
	_target_mhz = target_mhz
	_tolerance_mhz = tolerance_mhz
	_on_target = false
	_locked = false
	_timer.stop()
	if _last_mhz > 0.0:
		_on_frequency_changed(_last_mhz)  # The knob may already rest on the new target.


func _on_frequency_changed(frequency_mhz: float) -> void:
	_last_mhz = frequency_mhz
	var on_target: bool = _target_mhz > 0.0 and absf(frequency_mhz - _target_mhz) <= _tolerance_mhz
	if on_target == _on_target:
		return
	_on_target = on_target
	if on_target:
		if dwell_s <= 0.0:
			_on_dwell_timeout()
		else:
			_timer.start(dwell_s)
		return
	_timer.stop()
	if _locked:
		_locked = false
		GameEvents.frequency_lost.emit()


func _on_dwell_timeout() -> void:
	if _on_target and not _locked:
		_locked = true
		GameEvents.frequency_locked.emit(_last_mhz)
