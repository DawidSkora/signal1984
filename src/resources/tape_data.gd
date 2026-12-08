class_name TapeData
extends Resource
## Data definition of a single cassette/reel. Attach to a pickable tape object
## as metadata `tape_data` (see TapePlayer) - no extra script on the pickable needed.

@export var tape_id: StringName = &""
@export var label: String = ""
@export var stream: AudioStream

@export_group("Lo-fi filter")
## Band-pass centre frequency applied to the Tape bus while this tape plays.
@export_range(200.0, 8000.0, 10.0, "suffix:Hz") var bandpass_cutoff_hz: float = 1800.0
@export_range(0.0, 1.0, 0.01) var bandpass_resonance: float = 0.5
@export_range(-24.0, 6.0, 0.5, "suffix:dB") var volume_db: float = 0.0

@export_group("Progression")
## Playback time at which the tape counts as listened (tape_listened). 0 = end of stream.
@export var listened_time_s: float = 0.0
## Optional hidden clue (interaction ID, e.g. clue:n01) revealed at clue_time_s.
@export var clue_id: StringName = &""
@export var clue_time_s: float = 0.0


func get_interaction_id() -> StringName:
	return StringName("tape:%s" % tape_id)
