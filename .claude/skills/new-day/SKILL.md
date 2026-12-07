---
name: new-day
description: Create or update a DayConfig resource src/resources/days/day_XX.tres for Signal 1984 from the GDD canon (section 6 scenario and section 8 asset register). Use when adding days 3-7 or fixing day data.
---
# /new-day <N>

1. Read GDD §6 "Day N" and the §8 register row for day N.
2. Create `src/resources/days/day_0N.tres` in exactly the format of `day_01.tres`:
   - `day_index = N`, `title = "Day N - <English title from GDD>"`
   - timelines `day0N_intro`, `day0N_radio`, `day0N_report`, `day0N_night`
   - `target_frequency_mhz` from §8; `frequency_tolerance_mhz` 0.3 by default (0.25 or less for days where the GDD stresses precise tuning)
   - `tape_id`, `maintenance_task_id`, `teletype_message_id = "teletype_day0N"`
   - `required_interactions = [<task>, tape:<tape>, radio_tuned, transmission:day0N_radio, transmission:day0N_report]`. Optional `clue:`/`key:` IDs are never required.
3. Add the resource to the `days` array of `DayManager` in `scenes/main/main.tscn` (new `ext_resource`, bump `load_steps`).
4. Run `python3 tools/checks/check_project.py`; the canon check must pass for the new file.
