extends Area2D

@export var lit: bool
@onready var sprite_frames := $"Sprite2D"
var triggers: Array[Trigger]

func _ready() -> void:
	for node in get_children():
		if node is Trigger:
			triggers.append(node)
	if not lit:
		sprite_frames.frame = 1

func _on_body_entered(body: Node2D) -> void:
	if lit:
		if body is Player3:
			for trigger in triggers:
				trigger.activate(1)
			lit = false
			sprite_frames.frame = 1
	elif body is Player4:
		for trigger in triggers:
			trigger.activate(0)
		lit = true
		sprite_frames.frame = 0
