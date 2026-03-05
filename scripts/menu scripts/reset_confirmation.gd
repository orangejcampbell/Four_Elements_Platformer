class_name ResetConfirmation extends Control

@onready var no_button := $No

signal yes_pressed
signal no_pressed
signal focus_changed
signal mouse_hover

func off() -> void:
	set_visible(false)

func on() -> void:
	set_visible(true)
	no_button.call_deferred("grab_focus")

func _on_yes_pressed() -> void:
	MenuGlobal.reset_progress()
	yes_pressed.emit()

func _on_no_pressed() -> void:
	no_pressed.emit()

func _on_focus_changed() -> void:
	focus_changed.emit()

func _on_mouse_hover() -> void:
	mouse_hover.emit()
