class_name StartMenu extends Control

@onready var data_reset := $"Data Reset"
@onready var play_button := $MarginContainer/BoxContainer/Play

signal play
signal quit
signal reset
signal focus_changed
signal mouse_hovered

func off() -> void:
	set_visible(false)

func on(reset_data := false) -> void:
	set_visible(true)
	data_reset.set_visible(reset_data)
	play_button.call_deferred("grab_focus")

func _on_play_pressed() -> void:
	play.emit()

func _on_quit_pressed() -> void:
	quit.emit()

func _on_reset_save_pressed() -> void:
	reset.emit()

func _on_focus_changed() -> void:
	focus_changed.emit()

func _on_mouse_hovered() -> void:
	mouse_hovered.emit()
