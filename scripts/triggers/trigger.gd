class_name Trigger
extends Node

func activate(num: int) -> void:
	for node in get_children():
		if node is Trigger:
			node.activate(num)
