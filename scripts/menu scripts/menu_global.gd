extends Node

## Used by the main menu to indicate if the player entered the main menu from the pause menu.
var from_pause_menu: bool = false
## Used by the main menu to bring the player to the last level select page they were on before they entered a level.
var curr_menu_index: int = 0
## Tracks the  level currently being played, used for level progression purposes.
var curr_level: int = 0

## Used to designate the level order that the menu uses
@onready var level_menu_data: LevelOrder = preload("res://scripts/resources/level_order.tres")
## The amount of levels in the game
var level_amount: int = 0

# This makes levels load faster but makes the game take a while to load
# NOTE: fez - Yea me screwing around with making the buttons pretty made the game
# chug a bit, so either this is inherently inefficient or I did something really wrong.
const PAUSE_MENU = preload("res://scripts/resources/pause_menu.tres")


func _ready() -> void:
	level_amount = level_menu_data.levels.size()


func level_beat() -> void:
	if curr_level == level_amount - 1: return
	level_menu_data.levels[curr_level + 1].unlocked = true


func get_next_level_path() -> String:
	curr_level += 1
	curr_menu_index = curr_level / 6
	return level_menu_data.levels[curr_level].level_path
