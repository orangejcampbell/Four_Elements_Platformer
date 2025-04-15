extends Resource

@export var inputMappings: Array[InputMappings]
@export var playerInputMappings: Array[int]

func _init(im: Array[InputMappings] = [], pim: Array[int] = []) -> void:
	inputMappings = im
	playerInputMappings = pim
