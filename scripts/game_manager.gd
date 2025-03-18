extends Node

const PLAYER_CAMERA_MARGIN = Vector2(80, 40)
var number_of_players: int
@onready var players_node := %"Players"
@onready var goals_node := %"Goals"
@onready var screenSize := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))
@onready var canvas_transform := get_viewport().get_canvas_transform()
var pause_menu = preload("res://scenes/pause_menu.tscn").instantiate()
var camera_points: Array[Node2D]
var cameraZoom: float
var defaultCameraZoom: float
var reload := false
var goal_reached := 0

func _ready() -> void:
	self.add_child(pause_menu)
	var players_array = players_node.get_children()
	var goals_array = goals_node.get_children()
	number_of_players = goals_array.size()
	camera_points.resize(number_of_players)
	for n in range(number_of_players):
		camera_points[n] = players_array[n]
	defaultCameraZoom = screenSize.x / 240
	updateScreen(true)


func die() -> void:
	print("Oh no! Someone died!")
	reload = true
	
func player_reached_goal() -> void:
	goal_reached += 1
	if goal_reached == number_of_players:
		print("Yay! Everyone reached the goal!")
		reload = true

func player_left_goal() -> void:
	goal_reached -= 1

func _process(_delta: float) -> void:
	updateScreen()
	if reload:
		get_tree().reload_current_scene()

func updateScreen(firstFrame := false) -> void:
	var min_vector = Vector2(camera_points[0].get_global_position())
	var max_vector = Vector2(min_vector)
	if camera_points[0] is Player:
		min_vector -= PLAYER_CAMERA_MARGIN
		max_vector += PLAYER_CAMERA_MARGIN
	
	for n in range(1, camera_points.size()):
		var node = camera_points[n]
		var v1 = Vector2(node.get_global_position())
		var v2 = Vector2(v1)
		if node is Player:
			v1 -= PLAYER_CAMERA_MARGIN
			v2 += PLAYER_CAMERA_MARGIN
		if (v1.x < min_vector.x):
			min_vector.x = v1.x
		if (v2.x > max_vector.x):
			max_vector.x = v2.x
		if (v1.y < min_vector.y):
			min_vector.y = v1.y
		if (v2.y > max_vector.y):
			max_vector.y = v2.y
	var center = (min_vector + max_vector) / 2
	
	cameraZoom = min(defaultCameraZoom, screenSize.x / (max_vector.x - min_vector.x), screenSize.y / (max_vector.y - min_vector.y))
	
	if firstFrame:
		canvas_transform[0] = Vector2(cameraZoom, 0)
		canvas_transform[1] = Vector2(0, cameraZoom)
		canvas_transform[2] = -center * cameraZoom + screenSize / 2
	else:
		canvas_transform[0] = canvas_transform[0] * 0.9 + Vector2(cameraZoom, 0) * 0.1
		canvas_transform[1] = canvas_transform[1] * 0.9 + Vector2(0, cameraZoom) * 0.1
		canvas_transform[2] = canvas_transform[2] * 0.9 + (-center * cameraZoom + screenSize / 2) * 0.1
	get_viewport().set_canvas_transform(canvas_transform)

func camera_include(point: Node2D, include := true) -> void:
	if include:
		camera_points.append(point)
	else:
		camera_points.erase(point)
