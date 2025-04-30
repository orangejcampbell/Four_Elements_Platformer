extends Area2D

@onready var gamemanager := %"GameManager"
@onready var sprite := $"Sprite2D"
@onready var hitbox := $"CollisionShape2D"
@export var player_number := 0

func _ready() -> void:
	match player_number:
		1:
			sprite.texture = load("res://assets/sprites/dirt_door.png")
			hitbox.apply_scale(Vector2(2, 2))
			position.y -= 5
		2:
			sprite.texture = load("res://assets/sprites/doors.png")
		3:
			sprite.texture = load("res://assets/sprites/water_door.png")
		4:
			sprite.texture = load("res://assets/sprites/fire_door.png")



func _on_body_entered(body: Node2D) -> void:
	match player_number:
		1:
			if body is Player1:
				gamemanager.player_reached_goal()
		2:
			if body is Player2:
				gamemanager.player_reached_goal()
		3:
			if body is Player3:
				gamemanager.player_reached_goal()
		4:
			if body is Player4:
				gamemanager.player_reached_goal()


func _on_body_exited(body: Node2D) -> void:
	match player_number:
		1:
			if body is Player1:
				gamemanager.player_left_goal()
		2:
			if body is Player2:
				gamemanager.player_left_goal()
		3:
			if body is Player3:
				gamemanager.player_left_goal()
		4:
			if body is Player4:
				gamemanager.player_left_goal()
