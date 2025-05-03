extends "res://scripts/game objects/area_trigger.gd"

@onready var sprite := $"Sprite2D"
@onready var sfx := $"AudioStreamPlayer"

func _on_body_entered(body: Node2D):
	super._on_body_entered(body)
	if open and sprite.frame == 0:
		sprite.frame = 1
		sfx.play()

func _on_body_exited(body: Node2D):
	super._on_body_exited(body)
	if not open:
		sprite.frame = 0
