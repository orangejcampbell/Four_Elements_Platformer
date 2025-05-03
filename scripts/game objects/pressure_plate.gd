extends "res://scripts/game objects/area_trigger.gd"

@onready var sprite := $"Sprite2D"

func _on_body_entered(body: Node2D):
	super._on_body_entered(body)
	if open:
		sprite.frame = 1

func _on_body_exited(body: Node2D):
	super._on_body_exited(body)
	if not open:
		sprite.frame = 0
