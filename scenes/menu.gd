extends Control

func _process(_delta):
	if Input.is_action_just_pressed("Escape"):
		get_tree().quit()


func _on_quit_button_down():
	get_tree().quit()


func _on_play_button_down():
	get_tree().change_scene_to_file("res://scenes/test_scene.tscn")
