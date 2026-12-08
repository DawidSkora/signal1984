extends GutTest
## Project-level Dialogic settings the terminal depends on.


## Dialogic resets the layout to the DEFAULT style when a timeline starts while the
## layout is still loading (it clears base_style, then the first text event calls
## change_style("")). The terminal style must therefore also be the project default.
func test_terminal_style_is_dialogic_default() -> void:
	var bridge: DialogueBridge = DialogueBridge.new()
	var expected: String = bridge.style_path
	bridge.free()
	assert_eq(ProjectSettings.get_setting("dialogic/layout/default_style", ""), expected)
	assert_true(ResourceLoader.exists(expected))
