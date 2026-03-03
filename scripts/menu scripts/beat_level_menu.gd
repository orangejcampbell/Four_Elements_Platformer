extends CanvasLayer

@onready var next_level_button := $"BackgroundFade/Buttons/ButtonPanel/MarginContainer/BoxContainer/Next Level Button"
@onready var retry_level_button := $"BackgroundFade/Buttons/ButtonPanel/MarginContainer/BoxContainer/Retry Level Button"
@onready var transition := $Transition
@onready var timer := $"Timer"
@onready var star_labels = [$"BackgroundFade/StarPanel/Panel/Star1Label", $"BackgroundFade/StarPanel/Panel/Star2Label", $"BackgroundFade/StarPanel/Panel/Star3Label"]
@onready var star_req_labels = [$"BackgroundFade/StarPanel/Panel/Star1ReqLabel", $"BackgroundFade/StarPanel/Panel/Star2ReqLabel", $"BackgroundFade/StarPanel/Panel/Star3ReqLabel"]

var focus_block: bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	self.hide()
	if MenuGlobal.curr_level == MenuGlobal.level_amount - 1:
		next_level_button.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
	#pass


func _on_level_select_button_pressed():
	self.hide()
	SoundPlayer.play_select()
	await transition.transition()
	get_tree().paused = false
	MenuGlobal.from_pause_menu = true
	get_tree().change_scene_to_file("res://scenes/menus and ui/menu.tscn")


func _on_retry_level_button_pressed():
	self.hide()
	SoundPlayer.play_select()
	await transition.transition()
	get_tree().reload_current_scene()


func _on_next_level_button_pressed():
	self.hide()
	SoundPlayer.play_select()
	await transition.transition()
	var level_path: String = MenuGlobal.get_next_level_path()
	get_tree().change_scene_to_file(level_path)


func reveal():
	SoundPlayer.play_win()
	get_tree().paused = true
	self.show()
	focus_block = true
	timer.start()
	


func _on_button_focused() -> void:
	if focus_block:
		focus_block = false
		return
	
	SoundPlayer.play_focus()


func _on_mouse_hover() -> void:
	SoundPlayer.play_focus()


func _on_timer_timeout() -> void:
	if next_level_button.visible:
		next_level_button.call_deferred("grab_focus")
	else:
		retry_level_button.call_deferred("grab_focus")


func update_star_status(star: StarTrigger.stars, amount: int, outOf: int, completed: bool) -> void:
	if star == StarTrigger.stars.SECOND:
		if completed:
			star_labels[1].show()
		else:
			star_labels[1].hide()
		star_req_labels[1].set_text("{0}/{1}".format([amount, outOf]))
	else:
		if completed:
			star_labels[2].show()
		else:
			star_labels[2].hide()
		star_req_labels[2].set_text("{0}/{1}".format([amount, outOf]))
