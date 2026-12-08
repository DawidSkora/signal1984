extends GutTest
## DayPhaseGate: report gate (phases 2-4 done) and phase naming.


func _day() -> DayConfig:
	var d := DayConfig.new()
	d.maintenance_task_id = &"fuses_replaced"
	d.tape_id = &"n01"
	d.radio_timeline_id = "radio_d1"
	return d


func _all_done() -> Array[StringName]:
	return [&"fuses_replaced", &"tape:n01", &"transmission:radio_d1"] as Array[StringName]


func test_gate_closed_when_nothing_done() -> void:
	assert_false(DayPhaseGate.can_report(_day(), [] as Array[StringName]))


func test_gate_open_when_all_three_done() -> void:
	assert_true(DayPhaseGate.can_report(_day(), _all_done()))


func test_gate_closed_without_maintenance() -> void:
	var done: Array[StringName] = _all_done()
	done.erase(&"fuses_replaced")
	assert_false(DayPhaseGate.can_report(_day(), done))


func test_gate_closed_without_tape() -> void:
	var done: Array[StringName] = _all_done()
	done.erase(&"tape:n01")
	assert_false(DayPhaseGate.can_report(_day(), done))


func test_gate_closed_without_radio_transmission() -> void:
	var done: Array[StringName] = _all_done()
	done.erase(&"transmission:radio_d1")
	assert_false(DayPhaseGate.can_report(_day(), done))


func test_radio_tuned_alone_does_not_open_gate() -> void:
	var done: Array[StringName] = [&"fuses_replaced", &"tape:n01", &"radio_tuned"] as Array[StringName]
	assert_false(DayPhaseGate.can_report(_day(), done))


func test_gate_ignores_missing_parts() -> void:
	var d := DayConfig.new()
	assert_true(DayPhaseGate.can_report(d, [] as Array[StringName]))


func test_gate_open_with_only_tape_defined_and_done() -> void:
	var d := DayConfig.new()
	d.tape_id = &"n01"
	assert_true(DayPhaseGate.can_report(d, [&"tape:n01"] as Array[StringName]))


func test_phase_tasks_while_gate_closed() -> void:
	assert_eq(DayPhaseGate.phase_for(_day(), [] as Array[StringName], false), &"tasks")


func test_phase_report_when_gate_open() -> void:
	assert_eq(DayPhaseGate.phase_for(_day(), _all_done(), false), &"report")


func test_phase_sleep_when_state_completed() -> void:
	var done: Array[StringName] = _all_done()
	done.append(&"transmission:report_d1")
	assert_eq(DayPhaseGate.phase_for(_day(), done, true), &"sleep")
