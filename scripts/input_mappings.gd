class_name InputMappings
extends Resource

@export var leftButtons: InputEvent
@export var rightButtons: InputEvent
@export var jumpButtons: InputEvent

func _init(l: InputEvent = null, r: InputEvent = null, j: InputEvent = null):
	leftButtons = l
	rightButtons = r
	jumpButtons = j
