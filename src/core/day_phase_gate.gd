class_name DayPhaseGate
extends RefCounted
## Pure rules for the daily loop gate: the report to Central opens once the
## maintenance task, the tape and the radio transmission are done (GDD section 4).

const PHASE_TASKS: StringName = &"tasks"
const PHASE_REPORT: StringName = &"report"
const PHASE_SLEEP: StringName = &"sleep"


static func can_report(day: DayConfig, done: Array[StringName]) -> bool:
	if day == null:
		return false
	var needed: Array[StringName] = []
	if not day.maintenance_task_id.is_empty():
		needed.append(day.maintenance_task_id)
	if not day.tape_id.is_empty():
		needed.append(StringName("tape:%s" % day.tape_id))
	if day.has_radio_target():
		needed.append(StringName("transmission:%s" % day.radio_timeline_id))
	for id: StringName in needed:
		if not done.has(id):
			return false
	return true


## Phase after the intro: sleep (all required done), report (gate open, report pending) or tasks.
static func phase_for(day: DayConfig, done: Array[StringName], state_completed: bool) -> StringName:
	if state_completed:
		return PHASE_SLEEP
	if can_report(day, done) \
			and not done.has(StringName("transmission:%s" % day.report_timeline_id)):
		return PHASE_REPORT
	return PHASE_TASKS
