class_name TunerConfig
extends Resource
## Data definition of a radio tuner: frequency band, knob mapping and audio feel.

@export_group("Band")
@export var min_frequency_mhz: float = 88.0
@export var max_frequency_mhz: float = 108.0
## Smallest change that is broadcast on GameEvents (throttles signal spam).
@export var step_mhz: float = 0.05

@export_group("Knob mapping")
## Must match hinge_limit_min / hinge_limit_max of the XRToolsInteractableHinge.
@export var min_angle_deg: float = -135.0
@export var max_angle_deg: float = 135.0

@export_group("Audio")
@export var static_stream: AudioStream
@export var tick_stream: AudioStream
@export_range(-60.0, 0.0, 0.5, "suffix:dB") var static_max_db: float = -6.0
@export_range(-80.0, 0.0, 0.5, "suffix:dB") var static_min_db: float = -40.0
## Distance from target (MHz) at which static reaches full volume.
@export var static_falloff_mhz: float = 2.0
## Band-pass on the Radio bus (narrow AM/FM "speaker" feel).
@export var bandpass_cutoff_hz: float = 2200.0
@export_range(0.0, 1.0, 0.01) var bandpass_resonance: float = 0.6


func angle_to_frequency(angle_deg: float) -> float:
	var t: float = inverse_lerp(min_angle_deg, max_angle_deg, angle_deg)
	var mhz: float = lerpf(min_frequency_mhz, max_frequency_mhz, clampf(t, 0.0, 1.0))
	return snappedf(mhz, step_mhz)


func frequency_to_angle(frequency_mhz: float) -> float:
	var t: float = inverse_lerp(min_frequency_mhz, max_frequency_mhz, frequency_mhz)
	return lerpf(min_angle_deg, max_angle_deg, clampf(t, 0.0, 1.0))
