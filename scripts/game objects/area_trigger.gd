extends Area2D

@export var player_number := 0
var triggers: Array[Trigger]
var open := 0

func _ready() -> void:
	var nodes := get_children()
	for node in nodes:
		if node is Trigger:
			triggers.append(node)

func _on_body_entered(body: Node2D) -> void:
	var correct: bool
	match (player_number):
		1:
			correct = body is Player1
		2:
			correct = body is Player2
		3:
			correct = body is Player3
		4:
			correct = body is Player4
		_:
			correct = true
	if correct:
		if not open:
			for trigger in triggers:
				trigger.activate(0)
		open += 1

func _on_body_exited(body: Node2D) -> void:
	var correct: bool
	match (player_number):
		1:
			correct = body is Player1
		2:
			correct = body is Player2
		3:
			correct = body is Player3
		4:
			correct = body is Player4
		_:
			correct = true
	if correct:
		open -= 1
		if not open:
			for trigger in triggers:
				trigger.activate(1)
