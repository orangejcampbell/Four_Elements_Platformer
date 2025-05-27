extends Trigger

@export var time := 1.0
@export var trigger_num := 0
var triggers: Array[Trigger]
var timeLeft := 0.0

func _ready() -> void:
	var nodes := get_children()
	for node in nodes:
		if node is Trigger:
			triggers.append(node)

func _process(delta: float) -> void:
	if timeLeft != 0:
		timeLeft -= delta
		if timeLeft <= 0:
			timeLeft = 0
			for trigger in triggers:
				trigger.activate(0)

func activate(num: int) -> void:
	if trigger_num == num and timeLeft == 0:
		timeLeft = time
