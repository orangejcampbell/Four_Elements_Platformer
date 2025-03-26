extends Trigger

@export var time := 1.0
@export var trigger_num := 0
@onready var timer := $"Timer"
var triggers: Array[Trigger]

func _ready() -> void:
	timer.set_wait_time(time)
	var nodes := get_children()
	for node in nodes:
		if node is Trigger:
			triggers.append(node)

func activate(num: int) -> void:
	if trigger_num == num and timer.is_stopped():
		timer.start()

func _on_timer_timeout() -> void:
	for trigger in triggers:
		trigger.activate(0)
