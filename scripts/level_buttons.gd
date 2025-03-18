extends Control

@onready var top_buttons = $"VBoxContainer/Top Buttons"
@onready var bottom_buttons = $"VBoxContainer/Bottom Buttons"
signal level_select_button_activated(button_number: int)


func get_button_containers() -> Array[HBoxContainer]:
	return [top_buttons, bottom_buttons]


func _on_button_1_button_down():
	level_select_button_activated.emit(0)


func _on_button_2_button_down():
	level_select_button_activated.emit(1)


func _on_button_3_button_down():
	level_select_button_activated.emit(2)


func _on_button_4_button_down():
	level_select_button_activated.emit(3)


func _on_button_5_button_down():
	level_select_button_activated.emit(4)


func _on_button_6_button_down():
	level_select_button_activated.emit(5)
