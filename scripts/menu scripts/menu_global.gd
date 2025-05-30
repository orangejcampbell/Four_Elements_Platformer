extends Node

# NOTE: user:// refers to %APPDATA%/roaming/Godot/app_userdata/4 elements platformer on Windows
var save_path: String = "user://save_file.json"
var sound_path: String = "user://sound_file.json"

## Used by the main menu to indicate if the player entered the main menu from the pause menu.
var from_pause_menu: bool = false
## Used by the main menu to bring the player to the last level select page they were on before they entered a level.
var curr_menu_index: int = 0
## Tracks the  level currently being played, used for level progression purposes.
var curr_level: int = 0

## A copy of the level data used for resetting progress
@onready var base_level_data: LevelOrder = preload("res://scripts/resources/level_order.tres")
## Used to designate the level order that the menu uses
var level_menu_data: LevelOrder
## The amount of levels in the game
var level_amount: int = 0

# Options related stuff:
var master_sound_volume := 1.0
var sfx_sound_volume := 1.0
var music_volume := 1.0

# This makes levels load faster but makes the game take a while to load
const FUNNY = preload("res://assets/the_funne.gif")


func _ready() -> void:
	level_menu_data = duplicate_level_data()
	level_amount = level_menu_data.levels.size()
	load_progress()
	load_sound_options()


func level_beat() -> void:
	if curr_level == level_amount - 1: return
	level_menu_data.levels[curr_level + 1].unlocked = true
	save_progress()


func update_volume(master_val: float, sfx_val: float, music_val: float) -> void:
	master_sound_volume = master_val
	sfx_sound_volume = sfx_val
	music_volume = music_val
	
	save_sound_options()


func get_next_level_path() -> String:
	curr_level += 1
	@warning_ignore("integer_division")
	curr_menu_index = curr_level / 6
	return level_menu_data.levels[curr_level].level_path


func save_progress():
	# Serializing data:
	# Currently only saves if a level is unlocked or not
	var save_data: Dictionary = {}
	for level in level_menu_data.levels:
		save_data[level.level_name] = level.unlocked
	
	var save_file = FileAccess.open(save_path, FileAccess.WRITE)
	save_file.store_line(JSON.stringify(save_data))
	save_file.close()


func load_progress():
	if not FileAccess.file_exists(save_path):
		print("No save file available.")
		return
	
	var save_data = FileAccess.open(save_path, FileAccess.READ)
	var json = JSON.new()
	
	var json_string: String = save_data.get_line()
	save_data.close()
	
	var parse_result = json.parse(json_string)
	if not parse_result == OK:
		print("Failed to load save data.")
		return
	
	var level_data: Dictionary = json.data
	
	for save_level_name in level_data.keys():
		# NOTE: Im doing this double loop so that we don't have to save data
		# in a specific order. Shouldn't be too inefficient since the game is small
		for level in level_menu_data.levels:
			if level.level_name == save_level_name:
				level.unlocked = level_data[save_level_name]


func reset_progress():
	level_menu_data = duplicate_level_data()
	save_progress()


func duplicate_level_data() -> LevelOrder:
	var new_data: LevelOrder = LevelOrder.new()
	var level_array: Array[LevelData] = []
	for i in range(base_level_data.levels.size()):
		level_array.append(base_level_data.levels[i].duplicate())
	
	new_data.levels = level_array
	
	return new_data


func save_sound_options():
	var sound_data := {
		"Master": master_sound_volume,
		"SFX": sfx_sound_volume,
		"Music": music_volume
	}

	var sound_file = FileAccess.open(sound_path, FileAccess.WRITE)
	sound_file.store_line(JSON.stringify(sound_data))
	sound_file.close()


func load_sound_options():
	if not FileAccess.file_exists(sound_path):
		print("No sound file available.")
		return
	
	var sound_data = FileAccess.open(sound_path, FileAccess.READ)
	var json = JSON.new()
	
	var json_string: String = sound_data.get_line()
	sound_data.close()
	
	var parse_result = json.parse(json_string)
	if not parse_result == OK:
		print("Failed to load sound data.")
		return
	
	var volume_data: Dictionary = json.data
	
	master_sound_volume = volume_data["Master"]
	sfx_sound_volume = volume_data["SFX"]
	music_volume = volume_data["Music"]
	
	update_bus_volume()


func update_bus_volume():
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(master_sound_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(music_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(sfx_sound_volume))
