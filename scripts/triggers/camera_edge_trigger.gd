extends Trigger

enum edges{TOP, BOTTOM, LEFT, RIGHT}

@export var border: edges
@export var borderCoord: float
@export var lockNum := 0
@export var unlockNum := 1
@onready var gamemanager := %"GameManager"

func activate(num: int):
	if num == lockNum:
		gamemanager.camera_edge(borderCoord, border)
	if num == unlockNum:
		gamemanager.camera_edge(borderCoord, border, false)
