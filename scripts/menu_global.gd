extends Node

var from_pause_menu: bool = false
var curr_menu_index: int = 0

## Used to designate the level order that the menu uses
@onready var level_menu_data: LevelOrder = preload("res://scripts/resources/level_order.tres")

# This makes levels load faster but makes the game take a while to load
# NOTE: fez - Yea me screwing around with making the buttons pretty made the game
# chug a bit, so either this is inherently inefficient or I did something really wrong.
const PAUSE_MENU = preload("res://scripts/resources/pause_menu.tres")
