class_name InputMappings
extends Resource

@export var leftButtons: InputEvent
@export var rightButtons: InputEvent
@export var jumpButtons: InputEvent
@export var leftButton2: InputEvent
@export var rightButton2: InputEvent
@export var jumpButton2: InputEvent
@export var jumpButton3: InputEvent
@export var controller: bool
@export var controlSetupName: String

func _init(l: InputEvent = null, r: InputEvent = null, j: InputEvent = null, l2: InputEvent = null, r2: InputEvent = null, j2: InputEvent = null, j3: InputEvent = null, c := false, n := "") -> void:
	leftButtons = l
	rightButtons = r
	jumpButtons = j
	leftButton2 = l2
	rightButton2 = r2
	jumpButton2 = j2
	jumpButton3 = j3
	controller = c
	controlSetupName = n
