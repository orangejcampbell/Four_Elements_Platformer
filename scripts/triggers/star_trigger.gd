class_name StarTrigger
extends Trigger

enum stars{SECOND, THIRD}

@export var star_number: stars
@export var amount := 1
@export var increment_num := 0
@export var decrement_num := 1
@onready var gameManager = %GameManager

func activate(num: int) -> void:
	if num == increment_num:
		gameManager.update_star(star_number, amount)
	elif num == decrement_num:
		gameManager.update_star(star_number, -amount)
