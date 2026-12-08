class_name TitleBoard
extends Node3D
## 3D title board: freed once a day starts (its Viewport2Din3D would keep rendering
## while hidden). After all_days_completed (Continue on a finished save) it stays;
## TitleMenu disables Continue then.

## Viewport2Din3D screen (typed Node3D so the script parses without the plugin).
@export var screen: Node3D  # kept for the scene wiring; the whole board is freed


func _ready() -> void:
	GameEvents.day_started.connect(_on_day_started)


func _on_day_started(_day_index: int) -> void:
	queue_free()
