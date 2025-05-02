extends Control

@onready var top_buttons = $"PanelContainer/VBoxContainer/Top Buttons"
@onready var bottom_buttons = $"PanelContainer/VBoxContainer/Bottom Buttons"
@onready var button_1 = $"PanelContainer/VBoxContainer/Top Buttons/Button 1"
@onready var button_4 = $"PanelContainer/VBoxContainer/Bottom Buttons/Button 4"

signal level_select_button_activated(button_number: int)
signal button_focused
signal mouse_hover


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

func _on_button_focused() -> void:
	button_focused.emit()


func _on_mouse_hover(container: int, button: int) -> void:
	if get_button_containers()[container].get_children()[button].disabled:
		return
	mouse_hover.emit()
