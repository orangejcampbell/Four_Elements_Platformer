extends Node

const PLAYER_CAMERA_MARGIN := Vector2(80, 40)
const LIVES_PER_PLAYER := 5
@export var camera_top_edge_coord: float
@export var camera_bottom_edge_coord: float
@export var camera_left_edge_coord: float
@export var camera_right_edge_coord: float
## Provide tilemaps that you want water and fire particles to appear on
@export var tilemaps: Array[TileMapLayer]
@export var star_2_requirement := 1
@export var star_2_under := false
@export var star_3_requirement := 1
@export var star_3_under := false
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
var currentPlayer := 1
var pause_menu: CanvasLayer = preload("res://scenes/menus and ui/pause_menu.tscn").instantiate()
var beat_level_menu: CanvasLayer = preload("res://scenes/menus and ui/beat_level_menu.tscn").instantiate()
var transition := preload("res://scenes/transition.tscn").instantiate()
var level_ui := preload("res://scenes/menus and ui/level_ui.tscn").instantiate()
var water_drip_particles := preload("res://scenes/particles/water_drips.tscn").instantiate()
var fire_flare_particles := preload("res://scenes/particles/lit_particles.tscn").instantiate()
var smoke_flare_particles := preload("res://scenes/particles/smoke.tscn").instantiate()
var number_of_players: int
var camera_points: Array[Node2D]
var cameraZoom: float
var defaultCameraZoom := 240.0
var reload := false
var goal_reached := 0
var lives: int
var star2 := 0
var star3 := 0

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
	for node in triggers_array:
		if node is Trigger:
			node.activate(0)
	if inputMappings.controlMode != inputMappings.modes.MULTIPLAYER:
		for player in players_array:
			if player.set_active(currentPlayer):
				camera_points.append(player)
		level_ui.update_player_indicator(1)
	else:
		for player in players_array:
			camera_points.append(player)
		level_ui.update_player_indicator(0)
	updateScreen(true)
	
	if tilemaps:
		place_tile_particles()
	
	pause_menu.set_process_unhandled_input(false)
	await transition.transition(1)
	pause_menu.set_process_unhandled_input(true)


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
	pause_menu.set_process_unhandled_input(false)
	return false


# Function that places the water and (not so soon) fire particles onto the tilemaps provided
func place_tile_particles():
	for tile_layer in tilemaps:
		# atlas_id are all the water tiles types in the tilemap atlas
		for atlas_id in [Vector2i(9, 1), Vector2i(11, 1), Vector2i(9, 3), Vector2i(11, 3), Vector2i(13, 3)]:
			for water_tile in tile_layer.get_used_cells_by_id(-1, atlas_id):
				if validate_water_tile(water_tile, tile_layer):
					var water_particle: GPUParticles2D = water_drip_particles.duplicate()
					water_particle.preprocess = randf_range(0.0, 15.0)
					tile_layer.add_child(water_particle)
					water_particle.position = tile_layer.map_to_local(water_tile)


# Checks if there is a gap under the water tile so that water particles are only place on these tiles.
func validate_water_tile(tile_coord: Vector2i, layer: TileMapLayer) -> bool:
	var bottom_neighbor := layer.get_neighbor_cell(tile_coord, TileSet.CELL_NEIGHBOR_BOTTOM_SIDE)
	if layer.get_cell_atlas_coords(bottom_neighbor) == Vector2i(-1, -1):
		return true
	return false


func player_reached_goal() -> void:
	goal_reached += 1
	if goal_reached == number_of_players:
		print("Yay! Everyone reached the goal!")
		self.remove_child(pause_menu)
		MenuGlobal.level_beat()
		if star_2_under:
			beat_level_menu.update_star_status(StarTrigger.stars.SECOND, star2, star_2_requirement, star2 < star_2_requirement)
		else:
			beat_level_menu.update_star_status(StarTrigger.stars.SECOND, star2, star_2_requirement, star2 >= star_2_requirement)
		if star_3_under:
			beat_level_menu.update_star_status(StarTrigger.stars.THIRD, star3, star_3_requirement, star3 < star_3_requirement)
		else:
			beat_level_menu.update_star_status(StarTrigger.stars.THIRD, star3, star_3_requirement, star3 >= star_3_requirement)
		# NOTE - following pauses game:
		beat_level_menu.reveal()
		#reload = true

func player_left_goal() -> void:
	goal_reached -= 1

func _process(delta: float) -> void:
	updateScreen(delta)
	#print("{0} fps".format([1/delta]))
	
	var changingPlayer: int = level_ui.fetch_player()
	if changingPlayer & 8:
		changingPlayer -= 8
		pause_menu.toggle_pause()
	
	if Input.is_action_just_pressed("p1 hot swap"):
		changingPlayer = 1
	if Input.is_action_just_pressed("p2 hot swap"):
		if inputMappings.controlMode == inputMappings.modes.CONTROLLER:
			changingPlayer = currentPlayer + 1
			if changingPlayer == 5:
				changingPlayer = 1
		else:
			changingPlayer = 2
	if Input.is_action_just_pressed("p3 hot swap"):
		if inputMappings.controlMode == inputMappings.modes.CONTROLLER:
			changingPlayer = currentPlayer + 2
			if changingPlayer >= 5:
				changingPlayer -= 4
		else:
			changingPlayer = 3
	if Input.is_action_just_pressed("p4 hot swap"):
		if inputMappings.controlMode == inputMappings.modes.CONTROLLER:
			changingPlayer = currentPlayer - 1
			if changingPlayer == 0:
				changingPlayer = 4
		else:
			changingPlayer = 4
	if changingPlayer:
		updatePlayer(changingPlayer)
	
	if reload:
		reload = false
		get_tree().paused = true
		await transition.transition(0, 0.5)
		get_tree().paused = false
		get_tree().call_deferred("reload_current_scene")

func updatePlayer(player: int) -> void:
	currentPlayer = player
	for p in players_node.get_children():
		if p is Player:
			if not p.set_active(currentPlayer):
				camera_points.erase(p)
			elif p not in camera_points:
				camera_points.append(p)
	level_ui.update_player_indicator(currentPlayer)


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
	
	if not delta or delta > 0.25:
		canvas_transform[0] = Vector2(cameraZoom, 0)
		canvas_transform[1] = Vector2(0, cameraZoom)
		canvas_transform[2] = -center * cameraZoom + screenSize / 2
	else:
		canvas_transform[0] = canvas_transform[0] * (1 - delta * 4) + Vector2(cameraZoom, 0) * delta * 4
		canvas_transform[1] = canvas_transform[1] * (1 - delta * 4) + Vector2(0, cameraZoom) * delta * 4
		canvas_transform[2] = canvas_transform[2] * (1 - delta * 4) + (-center * cameraZoom + screenSize / 2) * delta * 4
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

func update_star(star: StarTrigger.stars, increment: int) -> void:
	if star == StarTrigger.stars.SECOND:
		star2 += increment
	else:
		star3 += increment
