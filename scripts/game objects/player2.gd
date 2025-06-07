class_name Player2
extends Player

@onready var sprite_frames: AnimatedSprite2D = $"AnimatedSprite2D"
@onready var sfx1 := $"DoubleJumpSfx"
@onready var sfx2 := $"CloudPowerupSfx"
var doubleJump := 1
var maxClouds := 1
var cloudsTouching := 0

func _physics_process(delta: float) -> void:
	sprite_frames.play("idle")
	super._physics_process(delta)

func handleJump() -> void:
	if cloudsTouching == 0 and is_on_floor():
		doubleJump = maxClouds
	super.handleJump()
	if doubleJump and active and Input.is_action_just_pressed(action("jump")) and not is_on_floor():
		velocity.y = calculateJumpVelocity()
		doubleJump -= 1
		var cloud = preload("res://scenes/game objects/cloud.tscn").instantiate()
		cloud.position = position + Vector2(0, 5)
		get_parent().add_child(cloud)
		sfx1.play()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Cloud or body is Player1:
		cloudsTouching += 1
	elif body is CloudPickup:
		doubleJump += 1
		maxClouds += 1
		body.queue_free()
		sfx2.play()
	else:
		super._on_area_2d_body_entered(body)

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is Cloud or body is Player1:
		cloudsTouching -= 1
