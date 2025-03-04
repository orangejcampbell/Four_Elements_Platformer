extends Area2D

var triggers: Array[Trigger]

func _ready() -> void:
	var nodes = get_children()
	for node in nodes:
		if node is Trigger:
			triggers.append(node)

func _on_body_entered(_body: Node2D) -> void:
	for trigger in triggers:
		trigger.activate(0)


func _on_body_exited(_body: Node2D) -> void:
	for trigger in triggers:
		trigger.activate(1)
