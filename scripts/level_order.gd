class_name LevelOrder
## A resource that stores level data and level file paths for loading levels.
extends Resource

## The array that stores the level data. ORDER MATTERS, as the order of the level data resources[br]
## determines the unlock order of the levels.
@export var levels: Array[LevelData]

func _init(p_levels: Array[LevelData] = []):
	levels = p_levels
