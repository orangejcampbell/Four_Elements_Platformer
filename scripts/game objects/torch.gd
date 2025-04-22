extends Area2D

@export var lit: bool
var triggers: Array[Trigger]

func _ready() -> void:
	for node in get_children():
		if node is Trigger:
			triggers.append(node)

func _on_body_entered(body: Node2D) -> void:
	if lit:
		if body is Player3:
			for trigger in triggers:
				trigger.activate(1)
			lit = false
	elif body is Player4:
		for trigger in triggers:
			trigger.activate(0)
		lit = true
