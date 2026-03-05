extends CanvasLayer

@onready var start_menu: StartMenu = $"Start Menu"
@onready var level_select_menu: LevelSelect = $"Level Select"
@onready var reset_confirmation: Control = $"Reset Confirmation"
@onready var controls_select := $"Control Select"
@onready var transition := $Transition

# Blocks sfx from playing if set to true
var focus_block: bool = false
var escape_block := false

#NOTE: Use the grab_focus() method to make controllers and keyboards work
#func _ready():
	#play.grab_focus()

func _ready():
	reset_confirmation.off()
	controls_select.off()
	
	if MenuGlobal.from_pause_menu == true:
		start_menu.off()
		level_select_menu.on(true)
		await transition.transition(1)
		focus_block = true
	else:
		start_menu.on()
		level_select_menu.off()
		focus_block = true


func _process(_delta) -> void:
	if Input.is_action_just_pressed("Escape"):
		if not escape_block:
			get_tree().call_deferred("quit")
		else:
			controls_select.escape_pressed()
			escape_block = false


func _on_start_menu_quit() -> void:
	SoundPlayer.play_select()
	get_tree().call_deferred("quit")


func _on_start_menu_play() -> void:
	start_menu.off()
	controls_select.on()
	focus_block = true
	SoundPlayer.play_select()


func _on_start_menu_reset():
	start_menu.off()
	reset_confirmation.on()
	
	focus_block = true
	SoundPlayer.play_select()

func _on_level_select_button_activated(button_number: int, menu_index: int) -> void:
	MenuGlobal.curr_menu_index = menu_index
	MenuGlobal.curr_level = 6 * menu_index + button_number
	var level_path: String = MenuGlobal.level_menu_data.levels[MenuGlobal.curr_level].level_path
	
	SoundPlayer.play_select()
	
	await transition.transition()
	
	get_tree().call_deferred("change_scene_to_file", level_path)



func _on_level_select_back():
	start_menu.on()
	level_select_menu.off()
	
	focus_block = true
	SoundPlayer.play_select()


func _on_level_select_menu_scroll() -> void:
	SoundPlayer.play_select()


# These two signals relate to resetting save data
func _on_reset_confirmation_yes_pressed():
	level_select_menu.create_level_select(false)
	reset_confirmation.off()
	start_menu.on(true)
	
	focus_block = true
	SoundPlayer.play_select()


func _on_reset_confirmation_no_pressed():
	reset_confirmation.off()
	start_menu.on(false)
	
	focus_block = true
	SoundPlayer.play_select()


# Automatic text resizing does not exist in Godot so I had to make it from scratch
# NOTICE: This method is no longer used due to the new font visual style
#func _set_button_text(button: Button, text: String) -> void:
	#var font_size: int = button.get_theme_font_size("font_size")
	#var font: FontFile = FontFile.new()
	#var text_size: Vector2 = font.get_multiline_string_size(text, button.alignment, button.size[0] - 64, font_size)
	#
	#while text_size[0] > button.size[0] - 64 or text_size[1] > button.size[1] - 16:
		#font_size -= 1
		#text_size = font.get_multiline_string_size(text, button.alignment, button.size[0] - 64, font_size)
	#
	#if font_size <= 0:
		#button.text = text
		#return
	#
	#button.remove_theme_font_size_override("font_size")
	#button.add_theme_font_size_override("font_size", font_size)
	
	#button.text = text

func _on_control_select_back():
	controls_select.off()
	escape_block = false
	start_menu.on()
	
	focus_block = true
	SoundPlayer.play_select()


func _on_control_select_confirm():
	controls_select.off()
	escape_block = false
	level_select_menu.on()
	
	focus_block = true
	SoundPlayer.play_select()


func _on_control_select_menu_toggled() -> void:
	SoundPlayer.play_select()


func _on_control_select_player_button_press(esc_block: bool) -> void:
	escape_block = esc_block
	SoundPlayer.play_select()


func _on_control_select_controls_changed() -> void:
	escape_block = false

func _on_focus_changed() -> void:
	if focus_block:
		focus_block = false
		return
	
	SoundPlayer.play_focus()



func _on_mouse_hover() -> void:
	if focus_block:
		return
	SoundPlayer.play_focus()
