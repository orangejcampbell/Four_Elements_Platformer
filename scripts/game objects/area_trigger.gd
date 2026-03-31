class_name AreaTrigger
extends Area2D

@export var player_number := 0
@export var active_player_only := false
var triggers: Array[Trigger]
var open := 0

func _ready() -> void:
	var nodes := get_children()
	for node in nodes:
		if node is Trigger:
			triggers.append(node)
	for body in self.get_overlapping_bodies():
		if body is Player:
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
			if active_player_only and correct:
				correct = body.add_to_area_list(self)
			if correct:
				increment()

func _on_body_entered(body: Node2D) -> void:
	if body is not Player:
		return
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
	if active_player_only and correct:
		correct = body.add_to_area_list(self)
	if correct:
		increment()

func _on_body_exited(body: Node2D) -> void:
	if body is not Player:
		return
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
	if active_player_only and correct:
		correct = body.remove_from_area_list(self)
	if correct:
		decrement()

func increment() -> void:
	if not open:
		for trigger in triggers:
			trigger.activate(0)
	open += 1

func decrement() -> void:
	open -= 1
	if not open:
		for trigger in triggers:
			trigger.activate(1)
