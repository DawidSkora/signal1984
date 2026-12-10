class_name AudioBusUtil
extends RefCounted
## Static helpers for runtime audio bus setup (no hand-edited bus layout needed).


## Returns the band-pass filter on `bus_name`, creating the bus (sent to Master)
## and the effect if they do not exist yet.
static func ensure_bandpass_bus(bus_name: StringName) -> AudioEffectBandPassFilter:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, &"Master")
	for i: int in AudioServer.get_bus_effect_count(idx):
		var fx: AudioEffect = AudioServer.get_bus_effect(idx, i)
		if fx is AudioEffectBandPassFilter:
			return fx as AudioEffectBandPassFilter
	var bandpass: AudioEffectBandPassFilter = AudioEffectBandPassFilter.new()
	AudioServer.add_bus_effect(idx, bandpass)
	return bandpass


static func configure_bandpass(fx: AudioEffectBandPassFilter, cutoff_hz: float, resonance: float) -> void:
	if fx == null:
		return
	fx.cutoff_hz = cutoff_hz
	fx.resonance = resonance


## Creates (once) a bus sent to Master with one low-pass filter at `cutoff_hz`.
## Returns the bus index. Idempotent: an existing bus only gets its cutoff updated.
static func ensure_lowpass_bus(bus_name: StringName, cutoff_hz: float) -> int:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, &"Master")
	for i: int in AudioServer.get_bus_effect_count(idx):
		var fx: AudioEffect = AudioServer.get_bus_effect(idx, i)
		if fx is AudioEffectLowPassFilter:
			(fx as AudioEffectLowPassFilter).cutoff_hz = cutoff_hz
			return idx
	var lowpass: AudioEffectLowPassFilter = AudioEffectLowPassFilter.new()
	lowpass.cutoff_hz = cutoff_hz
	AudioServer.add_bus_effect(idx, lowpass)
	return idx
