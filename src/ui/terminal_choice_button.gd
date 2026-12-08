class_name TerminalChoiceButton
extends DialogicNode_ChoiceButton
## Terminal choice button: works around a Dialogic 2.0-alpha-20 bug.
##
## subsystem_choices.gd reconnects `choice_selected` with `_on_choice_selected.bind(choice)`
## every time a question is shown, but its `is_connected()` check uses the unbound
## callable, so old connections are never removed. On Quest the question is shown
## twice (auto-advanced question text + the Choice event), one click then selects the
## choice twice and the branch's `set {var} += 1` runs twice. Keep only the newest
## connection before emitting. Remove when Dialogic fixes it upstream.


func _pressed() -> void:
	var connections: Array = choice_selected.get_connections()
	for i: int in range(connections.size() - 1):
		var connection: Dictionary = connections[i]
		var callable: Callable = connection["callable"]
		choice_selected.disconnect(callable)
	super()
