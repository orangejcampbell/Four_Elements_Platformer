extends Node

var reload := false
var goal_reached := 0
@export var number_of_players := 4
@onready var screenSize := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))
@onready var canvas_transform := get_viewport().get_canvas_transform()
@onready var player_container = $"../Players"
var pause_menu = preload("res://scenes/pause_menu.tscn").instantiate()
var players: Array[Node2D]
var cameraZoom: float
var defaultCameraZoom: float

func _ready() -> void:
	self.add_child(pause_menu)
	var player_nodes = player_container.get_children()
	for player in player_nodes:
		if player is Player:
			players.append(player)
	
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

func updateScreen(firstFrame := false):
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
	
	cameraZoom = min(defaultCameraZoom, screenSize.x / ((max_vector.x - min_vector.x) * 1.5), screenSize.y / ((max_vector.y - min_vector.y) * 1.5))
	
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
		print("adding node")
		players.append(point)
	else:
		print("removing node")
		players.erase(point)
