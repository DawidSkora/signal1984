extends Node
## Global signal bus (autoload: GameEvents).
##
## Devices in the room never reference each other directly. They emit and listen
## here. This script holds NO logic and NO state - signals only.
##
## Interaction ID convention (StringName, used by DayConfig.required_interactions):
##   radio_tuned                 - tuner locked on the day's target frequency
##   transmission:<timeline_id>  - a Dialogic radio timeline finished
##   tape:<tape_id>              - a tape was played to the end
##   clue:<id> / key:<id>        - optional hidden clue / math key fragment (GDD section 8)
##   <maintenance_task_id>       - daily maintenance task (e.g. fuses_replaced)
##   <custom>                    - any device emitting interaction_completed itself

# --- Radio -------------------------------------------------------------------
@warning_ignore("unused_signal")
signal frequency_changed(frequency_mhz: float)
@warning_ignore("unused_signal")
signal frequency_locked(frequency_mhz: float)
@warning_ignore("unused_signal")
signal frequency_lost
## Emitted by DayManager when a day starts, so tuners can compute signal strength.
@warning_ignore("unused_signal")
signal radio_target_changed(target_mhz: float, tolerance_mhz: float)

# --- Dialogue (Dialogic bridge) ------------------------------------------------
## Request: "play this Dialogic timeline as a radio transmission".
@warning_ignore("unused_signal")
signal radio_transmission_requested(timeline_id: String)
@warning_ignore("unused_signal")
signal radio_transmission_started(timeline_id: String)
@warning_ignore("unused_signal")
signal radio_transmission_ended(timeline_id: String)

## Service-line PTT pressed (PttMicrophone). DayManager answers with line_call_requested.
@warning_ignore("unused_signal")
signal report_requested
## Request: "play this timeline on the service line" (Line bus). Line calls also
## emit radio_transmission_started/ended, like radio transmissions.
@warning_ignore("unused_signal")
signal line_call_requested(timeline_id: String)

# --- Tape player ---------------------------------------------------------------
@warning_ignore("unused_signal")
signal tape_inserted(tape: TapeData)
@warning_ignore("unused_signal")
signal tape_ejected(tape: TapeData)
@warning_ignore("unused_signal")
signal tape_playback_started(tape: TapeData)
@warning_ignore("unused_signal")
signal tape_playback_stopped(tape: TapeData)
@warning_ignore("unused_signal")
signal tape_playback_finished(tape: TapeData)

# --- Progression -----------------------------------------------------------------
@warning_ignore("unused_signal")
signal interaction_completed(interaction_id: StringName)
@warning_ignore("unused_signal")
signal day_started(day_index: int)
@warning_ignore("unused_signal")
signal day_completed(day_index: int)
@warning_ignore("unused_signal")
signal all_days_completed

# --- Persistence -----------------------------------------------------------------
@warning_ignore("unused_signal")
signal game_saved
@warning_ignore("unused_signal")
signal game_loaded
