extends GutTest
## DayConfig: target window and the day 1/2 canon data.

func test_is_on_target_inside_tolerance() -> void:
	var day: DayConfig = DayConfig.new()
	day.target_frequency_mhz = 96.2
	day.frequency_tolerance_mhz = 0.3
	assert_true(day.is_on_target(96.4))
	assert_false(day.is_on_target(96.6))


func test_has_radio_target_requires_timeline() -> void:
	var day: DayConfig = DayConfig.new()
	assert_false(day.has_radio_target())
	day.radio_timeline_id = "day01_radio"
	assert_true(day.has_radio_target())


func test_day_01_canon() -> void:
	var day: DayConfig = load("res://src/resources/days/day_01.tres") as DayConfig
	assert_not_null(day)
	assert_almost_eq(day.target_frequency_mhz, 96.2, 0.001)
	assert_eq(day.maintenance_task_id, &"fuses_replaced")
	assert_has(day.required_interactions, &"transmission:day01_report")


func test_day_02_canon() -> void:
	var day: DayConfig = load("res://src/resources/days/day_02.tres") as DayConfig
	assert_not_null(day)
	assert_almost_eq(day.target_frequency_mhz, 101.7, 0.001)
	assert_eq(day.tape_id, &"n02")
