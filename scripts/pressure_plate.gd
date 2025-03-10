extends Area2D

var triggers: Array[Trigger]
var open := 0

func _ready() -> void:
	var nodes := get_children()
	for node in nodes:
		if node is Trigger:
			triggers.append(node)

func _on_body_entered(_body: Node2D) -> void:
	if not open:
		for trigger in triggers:
			trigger.activate(0)
	open += 1


func _on_body_exited(_body: Node2D) -> void:
	open -= 1
	if not open:
		for trigger in triggers:
			trigger.activate(1)
