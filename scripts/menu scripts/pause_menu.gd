extends CanvasLayer

@onready var conf: ConfirmationModal = $PauseControl/ConfirmationModal
@onready var background_fade: ColorRect = $"PauseControl/Background Fade"
@onready var transition := $Transition

# Focus Variables
@onready var continue_button := $"PauseControl/Background Fade/MarginContainer/BoxContainer/Continue Button"

var focus_block: bool = false

func _ready():
	set_process_unhandled_input(true)
	get_tree().paused = false
	self.hide()
	
	conf.cancel_button.focus_entered.connect(_on_button_focused)
	conf.cancel_button.mouse_entered.connect(_on_mouse_hover)
	conf.confirm_button.focus_entered.connect(_on_button_focused)
	conf.confirm_button.mouse_entered.connect(_on_mouse_hover)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Escape"):
		toggle_pause()
		
func toggle_pause() -> void:
	if get_tree().paused == false:
		get_tree().paused = true
		self.show()
		focus_block = true
		continue_button.call_deferred("grab_focus")
	else:
		get_tree().paused = false
		self.hide()


func _prompt_modal(header: String, message: String, confirm_text: String = "Yes", cancel_text: String = "No") -> bool:
	set_process_unhandled_input(false)
	background_fade.hide()
	
	conf.customize(header, message, confirm_text, cancel_text)

	SoundPlayer.play_select()
	focus_block = true

	var is_confirmed: bool = await conf.prompt(false)
	
	set_process_unhandled_input(true)
	background_fade.show()
	
	SoundPlayer.play_select()
	
	return is_confirmed


func _on_continue_pressed():
	SoundPlayer.play_select()
	get_tree().paused = false
	self.hide()


func _on_level_select_pressed():
	var is_confirmed: bool = await _prompt_modal(
		"Are you certain?",
		"Any progress made in the level will be lost.",
		"Return to Level Select",
		"Back"
	)
	
	if is_confirmed:
		self.hide()
		set_process_unhandled_input(false)
		await transition.transition(0)
		
		MenuGlobal.from_pause_menu = true
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/menus and ui/menu.tscn")
	else:
		continue_button.call_deferred("grab_focus")


func _on_quit_pressed():
	var is_confirmed: bool = await _prompt_modal(
		"Are you certain?",
		"This will close the game.\nAny progress made in the level will not be saved.",
		"Quit Game",
		"Back"
	)
	
	if is_confirmed:
		get_tree().quit()
	else:
		continue_button.call_deferred("grab_focus")


func _on_restart_button_pressed():
	var is_confirmed: bool = await _prompt_modal(
		"Are you certain?",
		"Any progress made in the level will be lost.",
		"Restart",
		"Back"
	)
	
	if is_confirmed:
		self.hide()
		set_process_unhandled_input(false)
		await transition.transition(0)
		get_tree().reload_current_scene()
	else:
		continue_button.call_deferred("grab_focus")


func _on_button_focused() -> void:
	if focus_block:
		focus_block = false
		return
	
	SoundPlayer.play_focus()


func _on_mouse_hover() -> void:
	SoundPlayer.play_focus()
