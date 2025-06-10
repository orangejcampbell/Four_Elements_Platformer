class_name Checkpoint
extends Area2D

@export var player_num := 0
@onready var sprite := $Sprite2D
var active := false

func _ready() -> void:
	sprite.frame = player_num + player_num - 2

func deactivate() -> void:
	sprite.frame -= 1
	active = false


func _on_body_entered(body: Node2D) -> void:
	if active:
		return
	match player_num:
		1:
			if body is not Player1:
				return
		2:
			if body is not Player2:
				return
		3:
			if body is not Player3:
				return
		4:
			if body is not Player4:
				return
			# GameManager preloads particles once so that it don't lag
			var fire_flare: GPUParticles2D = %GameManager.fire_flare_particles.instantiate()
			self.add_child(fire_flare)
			
	active = true
	sprite.frame += 1
	body.set_checkpoint(self)
