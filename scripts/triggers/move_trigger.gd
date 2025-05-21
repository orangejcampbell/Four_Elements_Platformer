extends Trigger

@export var offset: Vector2
@export var moveTime := 0.0
@export var target: Node2D
@export var forward_num := 0
@export var backward_num := 1
@onready var velocity: Vector2 = offset / moveTime
@onready var transform := target.get_transform()
var timeLeft := 0.0
var triggers_array: Array[Trigger]

func _ready() -> void:
	var nodes_array := get_children()
	for node in nodes_array:
		if node is Trigger:
			triggers_array.append(node)

func activate(num: int) -> void:
	if num == forward_num:
		if moveTime == 0.0:
			transform[2] += offset
			target.set_transform(transform)
		else:
			if timeLeft < 0.0:
				for trigger in triggers_array:
					trigger.activate(3)
			timeLeft += moveTime
		for trigger in triggers_array:
			trigger.activate(0)
	if num == backward_num:
		if moveTime == 0.0:
			transform[2] -= offset
			target.set_transform(transform)
		else:
			if timeLeft > 0.0:
				for trigger in triggers_array:
					trigger.activate(1)
			timeLeft -= moveTime
		for trigger in triggers_array:
			trigger.activate(2)

func _physics_process(delta: float) -> void:
	if timeLeft > 0:
		delta = min(delta, timeLeft)
		timeLeft -= delta
		if timeLeft == 0:
			for trigger in triggers_array:
				trigger.activate(1)
		transform[2] += velocity * delta
		target.set_transform(transform)
	elif timeLeft < 0:
		delta = min(delta, -timeLeft)
		timeLeft += delta
		if timeLeft == 0:
			for trigger in triggers_array:
				trigger.activate(3)
		transform[2] -= velocity * delta
		target.set_transform(transform)
