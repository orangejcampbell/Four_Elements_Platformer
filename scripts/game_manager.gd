extends Node

const PLAYER_CAMERA_MARGIN := Vector2(80, 40)
const LIVES_PER_PLAYER := 5
@export var camera_top_edge_coord: float
@export var camera_bottom_edge_coord: float
@export var camera_left_edge_coord: float
@export var camera_right_edge_coord: float
@onready var players_node := %"Players"
@onready var goals_node := %"Goals"
@onready var screenSize := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))
@onready var camera_edges := [camera_top_edge_coord, camera_bottom_edge_coord, camera_left_edge_coord, camera_right_edge_coord]
@onready var camera_top_borders := [camera_top_edge_coord]
@onready var camera_bottom_borders := [camera_bottom_edge_coord]
@onready var camera_left_borders := [camera_left_edge_coord]
@onready var camera_right_borders := [camera_right_edge_coord]
@onready var canvas_transform := get_viewport().get_canvas_transform()
var inputMappings := preload("res://scripts/resources/player_input_mappings.tres")
var currentPlayer := 0
var pause_menu: CanvasLayer = preload("res://scenes/pause_menu.tscn").instantiate()
var beat_level_menu: CanvasLayer = preload("res://scenes/beat_level_menu.tscn").instantiate()
var transition := preload("res://scenes/transition.tscn").instantiate()
var level_ui := preload("res://scenes/level_ui.tscn").instantiate()
var number_of_players: int
var camera_points: Array[Node2D]
var cameraZoom: float
var defaultCameraZoom := 240.0
var reload := false
var goal_reached := 0
var lives: int

func _ready() -> void:
	self.add_child(level_ui)
	self.add_child(pause_menu)
	self.add_child(beat_level_menu)
	self.add_child(transition)
	var players_array := players_node.get_children()
	var goals_array := goals_node.get_children()
	var triggers_array := get_children()
	number_of_players = goals_array.size()
	lives = players_array.size() * LIVES_PER_PLAYER
	level_ui.update_lives(lives)
	camera_points.resize(number_of_players)
	for n in range(number_of_players):
		camera_points[n] = players_array[n]
	updateScreen(true)
	for node in triggers_array:
		if node is Trigger:
			node.activate(0)
	
	pause_menu.set_process_unhandled_key_input(false)
	await transition.transition(1)
	pause_menu.set_process_unhandled_key_input(true)

func die() -> bool:
	SoundPlayer.play_death()
	if lives:
		lives -= 1
		level_ui.update_lives(lives)
		print("Oh no, someone died! Lives left: ", lives)
		return true
	print("Oh no, someone died! Game over.")
	level_ui.reveal_gg_screen()
	reload = true
	return false

func player_reached_goal() -> void:
	goal_reached += 1
	if goal_reached == number_of_players:
		print("Yay! Everyone reached the goal!")
		self.remove_child(pause_menu)
		MenuGlobal.level_beat()
		# NOTE - following pauses game:
		beat_level_menu.reveal()
		#reload = true

func player_left_goal() -> void:
	goal_reached -= 1

func _process(delta: float) -> void:
	updateScreen(delta)
	
	if Input.is_action_just_pressed("p1 hot swap"):
		hotSwap(currentPlayer, 0)
		currentPlayer = 0
	if Input.is_action_just_pressed("p2 hot swap"):
		hotSwap(currentPlayer, 1)
		currentPlayer = 1
	if Input.is_action_just_pressed("p3 hot swap"):
		hotSwap(currentPlayer, 2)
		currentPlayer = 2
	if Input.is_action_just_pressed("p4 hot swap"):
		hotSwap(currentPlayer, 3)
		currentPlayer = 3
	
	if reload:
		reload = false
		get_tree().paused = true
		pause_menu.set_process_unhandled_key_input(false)
		await transition.transition(0, 0.5)
		get_tree().paused = false
		get_tree().call_deferred("reload_current_scene")

func hotSwap(player1: int, player2: int) -> void:
	for p in players_node.get_children():
		if p is Player and p.player_number == player1 + 1:
			p.notify_hot_swap()
	for a in [" left", " right", " jump"]:
		var action1 = "p" + str(player1 + 1) + a
		var action2 = "p" + str(player2 + 1) + a
		var t := InputMap.action_get_events(action1)
		InputMap.action_erase_events(action1)
		for b in InputMap.action_get_events(action2):
			InputMap.action_add_event(action1, b)
		InputMap.action_erase_events(action2)
		for b in t:
			InputMap.action_add_event(action2, b)

func updateScreen(delta := 0.0) -> void:
	var min_vector := Vector2(camera_points[0].get_global_position())
	var max_vector := Vector2(min_vector)
	if camera_points[0] is Player:
		min_vector -= PLAYER_CAMERA_MARGIN
		max_vector += PLAYER_CAMERA_MARGIN
	
	for n in range(1, camera_points.size()):
		var node := camera_points[n]
		var v1 := Vector2(node.get_global_position())
		var v2 := Vector2(v1)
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
	if min_vector.y < camera_edges[0]:
		min_vector.y = camera_edges[0]
	if max_vector.y > camera_edges[1]:
		max_vector.y = camera_edges[1]
	if min_vector.x < camera_edges[2]:
		min_vector.x = camera_edges[2]
	if max_vector.x > camera_edges[3]:
		max_vector.x = camera_edges[3]
	
	var center := (min_vector + max_vector) / 2
	var vectorZoom := Vector2(max_vector.x - min_vector.x, max_vector.y - min_vector.y)
	
	var screenRatio := screenSize.x / screenSize.y
	if vectorZoom.x / vectorZoom.y > screenRatio:
		var ratio := (screenSize.y * vectorZoom.x) / (vectorZoom.y * screenSize.x)
		min_vector.y = (min_vector.y - center.y) * ratio + center.y
		max_vector.y = (max_vector.y - center.y) * ratio + center.y
		vectorZoom.y *= ratio
	else:
		var ratio := (screenSize.x * vectorZoom.y) / (vectorZoom.x * screenSize.y)
		min_vector.x = (min_vector.x - center.x) * ratio + center.x
		max_vector.x = (max_vector.x - center.x) * ratio + center.x
		vectorZoom.x *= ratio
	
	if vectorZoom.x < defaultCameraZoom:
		var ratio := defaultCameraZoom / vectorZoom.x
		min_vector = (min_vector - center) * ratio + center
		max_vector = (max_vector - center) * ratio + center
		vectorZoom *= ratio
	if camera_edges[1] - camera_edges[0] < vectorZoom.y:
		var ratio: float = (camera_edges[1] - camera_edges[0]) / vectorZoom.y
		min_vector = (min_vector - center) * ratio + center
		max_vector = (max_vector - center) * ratio + center
		vectorZoom *= ratio
	if camera_edges[3] - camera_edges[2] < vectorZoom.x:
		var ratio: float = (camera_edges[3] - camera_edges[2]) / vectorZoom.x
		min_vector = (min_vector - center) * ratio + center
		max_vector = (max_vector - center) * ratio + center
		vectorZoom *= ratio
	
	if camera_edges[0] > min_vector.y:
		var offset: float = camera_edges[0] - min_vector.y
		min_vector.y += offset
		max_vector.y += offset
		center.y += offset
	elif camera_edges[1] < max_vector.y:
		var offset: float = camera_edges[1] - max_vector.y
		min_vector.y += offset
		max_vector.y += offset
		center.y += offset
	if camera_edges[2] > min_vector.x:
		var offset: float = camera_edges[2] - min_vector.x
		min_vector.x += offset
		max_vector.x += offset
		center.x += offset
	elif camera_edges[3] < max_vector.x:
		var offset: float = camera_edges[3] - max_vector.x
		min_vector.x += offset
		max_vector.x += offset
		center.x += offset
	
	cameraZoom = screenSize.x / vectorZoom.x
	
	if not delta or delta > 0.5:
		canvas_transform[0] = Vector2(cameraZoom, 0)
		canvas_transform[1] = Vector2(0, cameraZoom)
		canvas_transform[2] = -center * cameraZoom + screenSize / 2
	else:
		canvas_transform[0] = canvas_transform[0] * (1 - delta * 2) + Vector2(cameraZoom, 0) * delta * 2
		canvas_transform[1] = canvas_transform[1] * (1 - delta * 2) + Vector2(0, cameraZoom) * delta * 2
		canvas_transform[2] = canvas_transform[2] * (1 - delta * 2) + (-center * cameraZoom + screenSize / 2) * delta * 2
	get_viewport().set_canvas_transform(canvas_transform)

func camera_include(point: Node2D, include := true) -> void:
	if include:
		camera_points.append(point)
	else:
		camera_points.erase(point)

func camera_edge(coord: float, edge: int, lock := true) -> void:
	match (edge):
		0:
			if lock:
				if coord > camera_top_borders.min():
					camera_edges[0] = coord
				camera_top_borders.append(coord)
			else:
				camera_top_borders.erase(coord)
				if camera_top_borders.min() < camera_edges[0]:
					camera_edges[0] = camera_top_borders.min()
		1:
			if lock:
				if coord < camera_bottom_borders.max():
					camera_edges[1] = coord
				camera_bottom_borders.append(coord)
			else:
				camera_bottom_borders.erase(coord)
				if camera_bottom_borders.max() > camera_edges[1]:
					camera_edges[1] = camera_top_borders.max()
		2:
			if lock:
				if coord > camera_left_borders.min():
					camera_edges[2] = coord
				camera_left_borders.append(coord)
			else:
				camera_left_borders.erase(coord)
				if camera_left_borders.min() < camera_edges[2]:
					camera_edges[2] = camera_left_borders.min()
		3:
			if lock:
				if coord < camera_right_borders.max():
					camera_edges[3] = coord
				camera_right_borders.append(coord)
			else:
				camera_right_borders.erase(coord)
				if camera_right_borders.max() > camera_edges[3]:
					camera_edges[3] = camera_right_borders.max()
