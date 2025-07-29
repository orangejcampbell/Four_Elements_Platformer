class_name Player
extends CharacterBody2D

@onready var gamemanager = %"GameManager"
const SPEED := 100.0
const ACCEL := 400.0
const FRIC := 300.0
const TURN := 550.0
const JUMP_HEIGHT := 24.0
@export var player_number := 0
@onready var starting_pos := get_global_position()

var jumping := false
var deltaHeight := 0.0
var checkpoint: Checkpoint = null
var active := true
var in_area_trigger: Array[AreaTrigger] = []

func _physics_process(delta: float) -> void:
	handleJump()
	if is_on_floor():
		deltaHeight = 0
	else:
		velocity += get_gravity() * delta
	handleMove(delta)
	move_and_slide()
	deltaHeight += velocity.y

func handleJump() -> void:
	jumping = active and Input.is_action_pressed(action("jump"))
	if jumping and is_on_floor():
		velocity.y = calculateJumpVelocity()

func handleMove(delta: float) -> void:
	var direction := Input.get_axis(action("left"), action("right"))
	if not active:
		direction = 0
	if direction:
		if direction * velocity.x < 0:
			if is_on_floor():
				velocity.x = move_toward(velocity.x, direction * SPEED, TURN * delta)
			else:
				velocity.x = move_toward(velocity.x, direction * SPEED, ACCEL * delta)
		elif is_on_floor():
			velocity.x = move_toward(velocity.x, direction * SPEED, ACCEL * delta)
		else:
			velocity.x = move_toward(velocity.x, direction * SPEED, FRIC * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, FRIC * delta)

func calculateJumpVelocity() -> float:
	return -sqrt(2.0 * get_gravity().y * JUMP_HEIGHT)

func action(a: String) -> String:
	return "p{0} {1}".format([player_number, a])

func _on_area_2d_body_entered(_body: Node2D) -> void:
	if gamemanager.die():
		if checkpoint == null:
			set_global_position(starting_pos)
		else:
			set_global_position(checkpoint.get_global_position())

func set_checkpoint(cp: Checkpoint) -> void:
	if checkpoint != null:
		checkpoint.deactivate()
	checkpoint = cp

func set_active(player: int) -> bool:
	if not active and player == player_number:
		for area in in_area_trigger:
			area.increment()
	elif active and player != player_number:
		for area in in_area_trigger:
			area.decrement()
	active = player == player_number
	return active

func add_to_area_list(area: AreaTrigger) -> bool:
	in_area_trigger.append(area)
	return active

func remove_from_area_list(area: AreaTrigger) -> bool:
	in_area_trigger.erase(area)
	return active
