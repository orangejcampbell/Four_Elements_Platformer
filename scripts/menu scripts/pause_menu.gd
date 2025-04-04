extends CanvasLayer

func _ready():
	get_tree().paused = false
	self.hide()


func _process(_delta):
	if Input.is_action_just_pressed("Escape"):
		if get_tree().paused == false:
			get_tree().paused = true
			self.show()
		else:
			get_tree().paused = false
			self.hide()


func _on_continue_pressed():
	get_tree().paused = false
	self.hide()


func _on_level_select_pressed():
	get_tree().paused = false
	MenuGlobal.from_pause_menu = true
	self.hide()
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _on_quit_pressed():
	get_tree().quit()


func _on_restart_button_pressed():
	get_tree().reload_current_scene()
