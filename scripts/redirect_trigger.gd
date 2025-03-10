extends Trigger

@export var target: Trigger
@export var in_num := 0
@export var out_num := 0

func activate(num: int) -> void:
	if num == in_num:
		target.activate(out_num)
