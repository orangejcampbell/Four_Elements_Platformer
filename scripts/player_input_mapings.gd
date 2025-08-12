extends Resource

enum modes{MULTIPLAYER, KEYBOARD, CONTROLLER, MOBILE}

@export var inputMappings: Array[InputMappings]
@export var hotSwapMappings: Array[HotSwapMappings]
@export var playerInputMappings: Array[int]
@export var controlMode: modes
@export var tutorials: Array[String]

func _init(im: Array[InputMappings] = [], hsm: Array[HotSwapMappings] = [], pim: Array[int] = [], cm := modes.MULTIPLAYER, t: Array[String] = []) -> void:
	inputMappings = im
	hotSwapMappings = hsm
	playerInputMappings = pim
	controlMode = cm
	tutorials = t
