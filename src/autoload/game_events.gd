extends Node
## Global signal bus (autoload: GameEvents).
##
## Devices in the room never reference each other directly. They emit and listen
## here. This script holds NO logic and NO state - signals only.
##
## Interaction ID convention (StringName, used by DayConfig.required_interactions):
##   radio_tuned                 - tuner locked on the day's target frequency
##   transmission:<timeline_id>  - a Dialogic radio timeline finished
##   tape:<tape_id>              - a tape was listened to (tape_listened)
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

## The tape was listened to (at TapeData.listened_time_s, or at end of stream when 0).
## DayManager answers with interaction_completed(tape:<id>).
@warning_ignore("unused_signal")
signal tape_listened(tape: TapeData)

# --- Progression -----------------------------------------------------------------
@warning_ignore("unused_signal")
signal interaction_completed(interaction_id: StringName)
@warning_ignore("unused_signal")
signal day_started(day_index: int)
@warning_ignore("unused_signal")
signal day_completed(day_index: int)
@warning_ignore("unused_signal")
signal all_days_completed

# --- Room, night and flow (M3) -------------------------------------------------
## Mains power of the room (DayManager). TapePlayer refuses to play while false.
@warning_ignore("unused_signal")
signal power_changed(powered: bool)
## Day phase: &"intro", &"tasks", &"report", &"sleep", &"night" (DayManager, log only).
@warning_ignore("unused_signal")
signal phase_changed(phase: StringName)
## Request: "print this teletype message" (DayManager at day start -> Teletype).
@warning_ignore("unused_signal")
signal teletype_message_requested(message_id: String)
## Bunk held long enough: the player wants to sleep.
@warning_ignore("unused_signal")
signal sleep_requested
## Night begins (DayManager -> NightDirector). Night sequence: night_event_ready
## (NightDirector) -> night_ended (DayManager) -> morning_ready (NightDirector).
@warning_ignore("unused_signal")
signal night_started(day_index: int)
@warning_ignore("unused_signal")
signal night_event_ready
@warning_ignore("unused_signal")
signal night_ended(day_index: int)
@warning_ignore("unused_signal")
signal morning_ready
## Wall clock time to show (NightDirector -> WallClock).
@warning_ignore("unused_signal")
signal clock_time_changed(hour: int, minute: int)
## Dialogic `signal_event` argument forwarded by DialogueBridge (e.g. "logbook_sent").
@warning_ignore("unused_signal")
signal dialogue_signal(argument: String)
## Title menu choices (TitleMenu -> GameFlow) and the resulting day start request.
@warning_ignore("unused_signal")
signal new_game_requested
@warning_ignore("unused_signal")
signal continue_requested
@warning_ignore("unused_signal")
signal day_start_requested(day_index: int)

# --- Persistence -----------------------------------------------------------------
@warning_ignore("unused_signal")
signal game_saved
@warning_ignore("unused_signal")
signal game_loaded
