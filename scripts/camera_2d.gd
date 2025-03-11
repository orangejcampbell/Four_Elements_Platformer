extends Node

@onready var screenSize := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))
@onready var canvas_transform := get_viewport().get_canvas_transform()
var players: Array[Node2D]
var zoom: float
var defaultZoom: float

func _ready() -> void:
	var nodes = get_children()
	for node in nodes:
		if node is Player:
			players.append(node)
	defaultZoom = screenSize.x / 240
	updateScreen(true)

func _process(_delta: float) -> void:
	updateScreen()

func updateScreen(firstFrame := false) -> void:
	var min_vector = Vector2(players[0].get_global_position())
	var max_vector = Vector2(min_vector)
	
	for n in range(1, players.size()):
		var v = players[n].get_global_position()
		if (v.x < min_vector.x):
			min_vector.x = v.x
		if (v.x > max_vector.x):
			max_vector.x = v.x
		if (v.y < min_vector.y):
			min_vector.y = v.y
		if (v.y > max_vector.y):
			max_vector.y = v.y
	var center = (min_vector + max_vector) / 2
	
	zoom = min(defaultZoom, screenSize.x / ((max_vector.x - min_vector.x) * 1.5), screenSize.y / ((max_vector.y - min_vector.y) * 1.5))
	
	if firstFrame:
		canvas_transform[0] = Vector2(zoom, 0)
		canvas_transform[1] = Vector2(0, zoom)
		canvas_transform[2] = -center * zoom + screenSize / 2
	else:
		canvas_transform[0] = (canvas_transform[0] + Vector2(zoom, 0)) / 2
		canvas_transform[1] = (canvas_transform[1] + Vector2(0, zoom)) / 2
		canvas_transform[2] = (canvas_transform[2] - center * zoom + screenSize / 2) / 2
	get_viewport().set_canvas_transform(canvas_transform)
