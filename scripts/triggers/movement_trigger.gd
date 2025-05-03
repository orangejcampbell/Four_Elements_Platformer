extends Node

@export var object: Node2D

var triggers: Array[Trigger]

var prev_position: Vector2 = Vector2.ZERO
var moving: bool = false


# Called when the node enters the scene tree for the first time.
func _ready():
	prev_position = object.position
	
	var nodes := get_children()
	for node in nodes:
		if node is Trigger:
			triggers.append(node)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta):
	var current_position: Vector2 = object.position
	if current_position == prev_position:
		if moving:
			moving = false
			for trigger in triggers:
				trigger.activate(1)
		prev_position = current_position
		return
	
	if not moving:
		moving = true
		for trigger in triggers:
			trigger.activate(0)
	
	prev_position = current_position
