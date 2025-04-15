extends CanvasLayer

@onready var start_menu: Control = $"Start Menu"
@onready var level_select_menu: Control = $"Level Select"
@onready var left_menu_scroll: Button = $"Level Select/Left Menu Scroll"
@onready var right_menu_scroll: Button = $"Level Select/Right Menu Scroll"
@onready var reset_confirmation: Control = $"Reset Confirmation"
@onready var data_reset = $"Start Menu/Data Reset"
@onready var controls_select_menu := $"Control Select"
@onready var controls_select_menu_labels := [$"Control Select/Player 1 Button/Label", $"Control Select/Player 2 Button/Label", $"Control Select/Player 3 Button/Label", $"Control Select/Player 4 Button/Label"]

var inputMappings := preload("res://scripts/resources/player_input_mappings.tres")

var level_select_pages: Array[Node] = []
var menu_index: int = 0


func _ready():
	reset_confirmation.visible = false
	data_reset.visible = false
	
	create_level_select()
	
	left_menu_scroll.visible = false
	if MenuGlobal.level_amount <= 6:
		right_menu_scroll.visible = false
	else:
		right_menu_scroll.visible = true
	
	if MenuGlobal.from_pause_menu == true:
		menu_index = MenuGlobal.curr_menu_index
		start_menu.visible = false
		level_select_menu.visible = true
		level_select_pages[menu_index].visible = true
		if menu_index > 0:
			left_menu_scroll.visible = true
		if right_menu_scroll.visible and menu_index == level_select_pages.size() - 1:
			right_menu_scroll.visible = false
		MenuGlobal.from_pause_menu = false
	else:
		start_menu.visible = true
		level_select_menu.visible = false
		controls_select_menu.visible = false


func create_level_select(reset: bool = true) -> void:
	level_select_pages = level_select_menu.get_node("Button Pages").get_children()
	
	var active_levels: int = MenuGlobal.level_amount
	var button_index: int = 0
	var super_break: bool = false
	
	for page in level_select_pages:
		if reset:
			page.level_select_button_activated.connect(_on_level_select_button_activated)
		
		for container in page.get_button_containers():
			if super_break: break
			container.visible = true
			
			for button in container.get_children():
				button.visible = true
				var button_text: String = MenuGlobal.level_menu_data.levels[button_index].level_name
				_set_button_text(button, button_text)
				button.set_disabled(!MenuGlobal.level_menu_data.levels[button_index].unlocked)
				
				button_index += 1
				if button_index > active_levels - 1:
					super_break = true
					break


# Automatic text resizing does not exist in Godot so I had to make it from scratch
func _set_button_text(button: Button, text: String) -> void:
	var font_size: int = button.get_theme_font_size("font_size")
	var font: FontFile = FontFile.new()
	var text_size: Vector2 = font.get_multiline_string_size(text, button.alignment, button.size[0] - 64, font_size)
	
	while text_size[0] > button.size[0] - 64 or text_size[1] > button.size[1] - 16:
		font_size -= 1
		text_size = font.get_multiline_string_size(text, button.alignment, button.size[0] - 64, font_size)
	
	button.remove_theme_font_size_override("font_size")
	button.add_theme_font_size_override("font_size", font_size)
	
	button.text = text


func _on_level_select_button_activated(button_number: int) -> void:
	MenuGlobal.curr_menu_index = menu_index
	MenuGlobal.curr_level = 6 * menu_index + button_number
	var level_path: String = MenuGlobal.level_menu_data.levels[MenuGlobal.curr_level].level_path
	get_tree().change_scene_to_file(level_path)


func _process(_delta) -> void:
	if Input.is_action_just_pressed("Escape"):
		get_tree().quit()


func _on_quit_button_down() -> void:
	get_tree().quit()


func _on_play_button_down() -> void:
	data_reset.visible = false
	start_menu.visible = false
	controls_select_menu.visible = true
	#level_select_menu.visible = true
	#level_select_pages[menu_index].visible = true
	
	for n in range(4):
		controls_select_menu_labels[n].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[n]].controlSetupName)


func _on_back_button_down() -> void:
	start_menu.visible = true
	level_select_menu.visible = false
	level_select_pages[menu_index].visible = false
	left_menu_scroll.visible = false
	if MenuGlobal.level_amount <= 6:
		right_menu_scroll.visible = false
	else:
		right_menu_scroll.visible = true
	menu_index = 0


func _on_left_menu_scroll_button_down():
	level_select_pages[menu_index].visible = false
	menu_index -= 1
	level_select_pages[menu_index].visible = true
	right_menu_scroll.visible = true
	if menu_index == 0:
		left_menu_scroll.visible = false


func _on_right_menu_scroll_button_down():
	level_select_pages[menu_index].visible = false
	menu_index += 1
	level_select_pages[menu_index].visible = true
	left_menu_scroll.visible = true
	if menu_index == level_select_pages.size() - 1:
		right_menu_scroll.visible = false


# These two signals relate to resetting save data
func _on_yes_button_up():
	MenuGlobal.reset_progress()
	create_level_select(false)
	reset_confirmation.visible = false
	start_menu.visible = true
	data_reset.visible = true


func _on_no_button_up():
	reset_confirmation.visible = false
	start_menu.visible = true


func _on_reset_save_button_up():
	start_menu.visible = false
	reset_confirmation.visible = true


func _on_player_1_button_down() -> void:
	set_controls(0)


func _on_player_2_button_down() -> void:
	set_controls(1)


func _on_player_3_button_down() -> void:
	set_controls(2)


func _on_player_4_button_down() -> void:
	set_controls(3)


func set_controls(playerNumber: int) -> void:
	inputMappings.playerInputMappings[playerNumber] += 1
	if inputMappings.playerInputMappings[playerNumber] >= inputMappings.inputMappings.size():
		inputMappings.playerInputMappings[playerNumber] = 0
	controls_select_menu_labels[playerNumber].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[playerNumber]].controlSetupName)


func _on_confirm_button_down() -> void:
	controls_select_menu.visible = false
	level_select_menu.visible = true
	level_select_pages[menu_index].visible = true


func _on_back_button_down_2() -> void:
	controls_select_menu.visible = false
	start_menu.visible = true
