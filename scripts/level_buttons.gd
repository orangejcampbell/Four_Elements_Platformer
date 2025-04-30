extends Control

@onready var top_buttons = $"PanelContainer/VBoxContainer/Top Buttons"
@onready var bottom_buttons = $"PanelContainer/VBoxContainer/Bottom Buttons"

signal level_select_button_activated(button_number: int)


func get_button_containers() -> Array[HBoxContainer]:
	return [top_buttons, bottom_buttons]


func _on_button_up(number: int) -> void:
	level_select_button_activated.emit(number)
	
	for container in get_button_containers():
		for button in container.get_children():
			button.call_deferred("grab_focus")
			button.call_deferred("release_focus")


func _on_button_pressed(number: int) -> void:
	level_select_button_activated.emit(number)
	
	for container in get_button_containers():
		for button in container.get_children():
			button.call_deferred("grab_focus")
			button.call_deferred("release_focus")
