extends Trigger

@export var include_num := 0
@export var exclude_num := 1
@onready var gamemanager := %"GameManager"
var nodes: Array[Node2D]
var included := false

func _ready() -> void:
	var n = get_children()
	for node in n:
		if node is Node2D:
			nodes.append(node)

func activate(num: int) -> void:
	if num == include_num:
		if not included:
			for node in nodes:
				gamemanager.camera_include(node)
			included = true
	elif num == exclude_num:
		if included:
			for node in nodes:
				gamemanager.camera_include(node, false)
			included = false
