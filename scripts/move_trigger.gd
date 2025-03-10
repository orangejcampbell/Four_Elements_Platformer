extends Trigger

@export var offset: Vector2
@export var moveTime := 0.0
@export var target: TileMapLayer
@export var forward_num := 0
@export var backward_num := 1
@onready var velocity: Vector2 = offset / moveTime
@onready var transform := target.get_transform()
var timeLeft := 0.0

func activate(num: int) -> void:
	if num == forward_num:
		if moveTime == 0.0:
			transform[2] += offset
			target.set_transform(transform)
		else:
			timeLeft += moveTime
	if num == backward_num:
		if moveTime == 0.0:
			transform[2] -= offset
			target.set_transform(transform)
		else:
			timeLeft -= moveTime

func _physics_process(delta: float) -> void:
	if (timeLeft > 0):
		delta = min(delta, timeLeft)
		timeLeft -= delta
		transform[2] += velocity * delta
		target.set_transform(transform)
	elif (timeLeft < 0):
		delta = min(delta, -timeLeft)
		timeLeft += delta
		transform[2] -= velocity * delta
		target.set_transform(transform)
