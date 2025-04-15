extends Resource

@export var inputMappings: Array[InputMappings]

func _init(im : Array[InputMappings] = []) -> void:
	inputMappings = im
