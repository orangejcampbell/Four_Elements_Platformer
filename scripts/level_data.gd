class_name LevelData
## A resource that stores data for a level. To be used by the menu system.
extends Resource

## The name of the level, displayed on the level's button in the level select menu.
@export var level_name: String

## Indicates if the level is available immediately.
@export var unlocked: bool

## The path to the level itself.
@export_file("*.tscn") var level_path: String


func _init(p_level_str = "Insert Name", p_unlocked = false, p_level_path = ""):
	level_name = p_level_str
	unlocked = p_unlocked
	level_path = p_level_path
