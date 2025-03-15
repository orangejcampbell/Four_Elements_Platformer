extends CanvasLayer

@onready var start_menu: Control = $"Start Menu"
@onready var level_select_menu: Control = $"Level Select"

func _ready():
	if MenuGlobal.from_pause_menu == true:
		start_menu.visible = false
		level_select_menu.visible = true
		MenuGlobal.from_pause_menu = false
	else:
		start_menu.visible = true
		level_select_menu.visible = false


func _process(_delta) -> void:
	if Input.is_action_just_pressed("Escape"):
		get_tree().quit()


func _on_quit_button_down() -> void:
	get_tree().quit()


func _on_play_button_down() -> void:
	start_menu.visible = false
	level_select_menu.visible = true


func _on_level_1_button_down() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level_1.tscn")


func _on_level_2_button_down():
	get_tree().change_scene_to_file("res://scenes/levels/level_2.tscn")


func _on_test_level_button_down() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/test_scene.tscn")


func _on_back_button_down() -> void:
	start_menu.visible = true
	level_select_menu.visible = false
