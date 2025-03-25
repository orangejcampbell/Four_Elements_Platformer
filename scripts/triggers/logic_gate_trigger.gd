extends Trigger

enum logic_operators{AND, OR, XOR, NOR, NAND, NXOR, IMPLIES}

@export var logic_operator: logic_operators
@export var true_in_num_1 := 0
@export var false_in_num_1 := 1
@export var true_in_num_2 := 2
@export var false_in_num_2 := 3
@export var true_out_num := 0
@export var false_out_num := 1
var triggers: Array[Trigger]
var state: bool
var in1 := false
var in2 := false

func _ready() -> void:
	var nodes := get_children()
	for node in nodes:
		if node is Trigger:
			triggers.append(node)
	
	match (logic_operator):
		logic_operators.AND, logic_operators.OR, logic_operators.XOR, logic_operators.IMPLIES:
			state = false
		logic_operators.NOR, logic_operators.NAND, logic_operators.NXOR:
			state = true

func activate(num: int) -> void:
	var updated := false
	match (num):
		true_in_num_1:
			if not in1:
				in1 = true
				updated = true
		false_in_num_1:
			if in1:
				in1 = false
				updated = true
		true_in_num_2:
			if not in2:
				in2 = true
				updated = true
		false_in_num_2:
			if in2:
				in2 = false
				updated = true
	
	if updated:
		var new_state: bool
		match (logic_operator):
			logic_operators.AND:
				new_state = in1 and in2
			logic_operators.OR:
				new_state = in1 or in2
			logic_operators.XOR:
				new_state = in1 != in2
			logic_operators.NOR:
				new_state = not (in1 or in2)
			logic_operators.NAND:
				new_state = not (in1 and in2)
			logic_operators.NXOR:
				new_state = in1 == in2
			logic_operators.IMPLIES:
				new_state = in2 or not in1
		
		if state != new_state:
			state = new_state
			if state:
				for target in triggers:
					target.activate(true_out_num)
			else:
				for target in triggers:
					target.activate(false_out_num)
