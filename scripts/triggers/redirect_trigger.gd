extends Trigger

@export var target: Trigger
@export var in_num := 0
@export var out_num := 0
@export var single_use := false
var usable := true

func activate(num: int) -> void:
	if usable and num == in_num:
		target.activate(out_num)
		if single_use:
			usable = false
