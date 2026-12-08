class_name TerminalChoiceButton
extends DialogicNode_ChoiceButton
## Terminal choice button: one pointer click selects a choice exactly once.
##
## On Quest a single trigger pull through the xr-tools pointer + Viewport2Din3D could
## press the button twice in the same frame; Dialogic then handled the choice twice
## and the branch's `set {var} += 1` ran twice (albatros_contact was 2 after Day 1).
## Presses within DEBOUNCE_MS of the previous one are ignored.

const DEBOUNCE_MS: int = 300

var _last_press_ms: int = -DEBOUNCE_MS


func _pressed() -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_press_ms < DEBOUNCE_MS:
		return
	_last_press_ms = now
	super()
