extends CanvasLayer

@onready var start_menu: Control = $"Start Menu"
@onready var level_select_menu: Control = $"Level Select"
@onready var left_menu_scroll: Button = $"Level Select/Left Menu Scroll"
@onready var right_menu_scroll: Button = $"Level Select/Right Menu Scroll"
@onready var left_panel := $"Level Select/LeftPanel"
@onready var right_panel := $"Level Select/RightPanel"
@onready var reset_confirmation: Control = $"Reset Confirmation"
@onready var data_reset := $"Start Menu/Data Reset"
@onready var controls_select_menu := $"Control Select"
@onready var controls_select_menu_labels := [$"Control Select/MarginContainer/HBoxContainer/Player 1 Button/Label", $"Control Select/MarginContainer/HBoxContainer/Player 2 Button/Label", $"Control Select/MarginContainer/HBoxContainer/Player 3 Button/Label", $"Control Select/MarginContainer/HBoxContainer/Player 4 Button/Label"]
@onready var sp_controls_select_menu := $"SP Control Select"
@onready var sp_controls_select_menu_label := $"SP Control Select/Controls Label"
@onready var transition := $Transition

# Focus Buttons:
@onready var play := $"Start Menu/MarginContainer/BoxContainer/Play"
@onready var no_reset := $"Reset Confirmation/No"
@onready var player_1_button := $"Control Select/MarginContainer/HBoxContainer/Player 1 Button"
@onready var mp_button := $"Control Select/TestButton"
@onready var sp_button := $"SP Control Select/TestButton"

var control_set := -1

var inputMappings := preload("res://scripts/resources/player_input_mappings.tres")

var level_select_pages: Array[Node] = []
var menu_index: int = 0

# Blocks sfx from playing if set to true
var focus_block: bool = false

# Prevents double scrolling for level select portion of menu:
var scroll_lock: bool = false

#NOTE: Use the grab_focus() method to make controllers and keyboards work
#func _ready():
	#play.grab_focus()

func _ready():
	reset_confirmation.visible = false
	data_reset.visible = false
	controls_select_menu.visible = false
	
	create_level_select()
	
	set_left_scroll_button_visibility(false)
	if MenuGlobal.level_amount <= 6:
		set_right_scroll_button_visibility(false)
	else:
		set_right_scroll_button_visibility(true)
	
	if MenuGlobal.from_pause_menu == true:
		menu_index = MenuGlobal.curr_menu_index
		start_menu.visible = false
		level_select_menu.visible = true
		level_select_pages[menu_index].visible = true
		if menu_index > 0:
			set_left_scroll_button_visibility(true)
		if right_menu_scroll.visible and menu_index == level_select_pages.size() - 1:
			set_right_scroll_button_visibility(false)
		MenuGlobal.from_pause_menu = false
		
		await transition.transition(1)
		
		grab_level_select_focus()
	else:
		start_menu.visible = true
		level_select_menu.visible = false
		controls_select_menu.visible = false
		focus_block = true
		play.call_deferred("grab_focus")


func grab_level_select_focus() -> void:
	var button_containers = level_select_pages[menu_index].get_button_containers()
	button_containers[0].get_children()[0].call_deferred("grab_focus")
	focus_block = true


func create_level_select(reset: bool = true) -> void:
	level_select_pages = level_select_menu.get_node("Button Pages").get_children()
	
	var active_levels: int = MenuGlobal.level_amount
	var button_index: int = 0
	var super_break: bool = false
	
	for page in level_select_pages:
		if reset:
			page.level_select_button_activated.connect(_on_level_select_button_activated)
			page.button_focused.connect(_on_focus_changed)
			page.mouse_hover.connect(_on_mouse_hover)
		
		left_menu_scroll.focus_neighbor_right = page.button_1.get_path()
		page.button_1.focus_neighbor_left = left_menu_scroll.get_path()
		page.button_4.focus_neighbor_left = left_menu_scroll.get_path()
		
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
# NOTICE: This method is no longer used due to the new font visual style
func _set_button_text(button: Button, text: String) -> void:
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
	
	button.text = text


func set_left_scroll_button_visibility(p_show: bool) -> void:
	if p_show:
		left_menu_scroll.show()
		left_panel.show()
	else:
		left_menu_scroll.hide()
		left_panel.hide()


func set_right_scroll_button_visibility(p_show: bool) -> void:
	if p_show:
		right_menu_scroll.show()
		right_panel.show()
	else:
		right_menu_scroll.hide()
		right_panel.hide()


func set_input_mappings() -> void:
	for n in range(inputMappings.playerInputMappings.size()):
		InputMap.action_erase_events("p" + str(n + 1) + " left")
		InputMap.action_erase_events("p" + str(n + 1) + " right")
		InputMap.action_erase_events("p" + str(n + 1) + " jump")
		InputMap.action_erase_events("p" + str(n + 1) + " hot swap")
	
	match inputMappings.controlMode:
		inputMappings.modes.MULTIPLAYER:
			for n in range(inputMappings.playerInputMappings.size()):
				var i := inputMappings.inputMappings[inputMappings.playerInputMappings[n]]
				InputMap.action_add_event("p" + str(n + 1) + " left", i.leftButtons)
				InputMap.action_add_event("p" + str(n + 1) + " right", i.rightButtons)
				InputMap.action_add_event("p" + str(n + 1) + " jump", i.jumpButtons)
				if i.leftButton2 != null:
					InputMap.action_add_event("p" + str(n + 1) + " left", i.leftButton2)
				if i.rightButton2 != null:
					InputMap.action_add_event("p" + str(n + 1) + " right", i.rightButton2)
				if i.jumpButton2 != null:
					InputMap.action_add_event("p" + str(n + 1) + " jump", i.jumpButton2)
				if i.jumpButton3 != null:
					InputMap.action_add_event("p" + str(n + 1) + " jump", i.jumpButton3)
		inputMappings.modes.KEYBOARD, inputMappings.modes.CONTROLLER:
			var i := inputMappings.inputMappings[inputMappings.playerInputMappings[0]]
			var h := inputMappings.hotSwapMappings[inputMappings.playerInputMappings[0]]
			InputMap.action_add_event("p1 left", i.leftButtons)
			InputMap.action_add_event("p1 right", i.rightButtons)
			InputMap.action_add_event("p1 jump", i.jumpButtons)
			InputMap.action_add_event("p2 left", i.leftButtons)
			InputMap.action_add_event("p2 right", i.rightButtons)
			InputMap.action_add_event("p2 jump", i.jumpButtons)
			InputMap.action_add_event("p3 left", i.leftButtons)
			InputMap.action_add_event("p3 right", i.rightButtons)
			InputMap.action_add_event("p3 jump", i.jumpButtons)
			InputMap.action_add_event("p4 left", i.leftButtons)
			InputMap.action_add_event("p4 right", i.rightButtons)
			InputMap.action_add_event("p4 jump", i.jumpButtons)
			if i.leftButton2 != null:
				InputMap.action_add_event("p1 left", i.leftButton2)
				InputMap.action_add_event("p2 left", i.leftButton2)
				InputMap.action_add_event("p3 left", i.leftButton2)
				InputMap.action_add_event("p4 left", i.leftButton2)
			if i.rightButton2 != null:
				InputMap.action_add_event("p1 right", i.rightButton2)
				InputMap.action_add_event("p2 right", i.rightButton2)
				InputMap.action_add_event("p3 right", i.rightButton2)
				InputMap.action_add_event("p4 right", i.rightButton2)
			if i.jumpButton2 != null:
				InputMap.action_add_event("p1 jump", i.jumpButton2)
				InputMap.action_add_event("p2 jump", i.jumpButton2)
				InputMap.action_add_event("p3 jump", i.jumpButton2)
				InputMap.action_add_event("p4 jump", i.jumpButton2)
			if i.jumpButton3 != null:
				InputMap.action_add_event("p1 jump", i.jumpButton3)
				InputMap.action_add_event("p2 jump", i.jumpButton3)
				InputMap.action_add_event("p3 jump", i.jumpButton3)
				InputMap.action_add_event("p4 jump", i.jumpButton3)
			if inputMappings.controlMode == inputMappings.modes.KEYBOARD:
				InputMap.action_add_event("p1 hot swap", h.first1)
			InputMap.action_add_event("p2 hot swap", h.second1)
			InputMap.action_add_event("p3 hot swap", h.third1)
			InputMap.action_add_event("p4 hot swap", h.fourth1)
			if h.first2 != null:
				InputMap.action_add_event("p1 hot swap", h.first2)
			if h.second2 != null:
				InputMap.action_add_event("p2 hot swap", h.second2)
			if h.third2 != null:
				InputMap.action_add_event("p3 hot swap", h.third2)
			if h.fourth2 != null:
				InputMap.action_add_event("p4 hot swap", h.fourth2)



func _on_level_select_button_activated(button_number: int) -> void:
	MenuGlobal.curr_menu_index = menu_index
	MenuGlobal.curr_level = 6 * menu_index + button_number
	var level_path: String = MenuGlobal.level_menu_data.levels[MenuGlobal.curr_level].level_path
	
	set_input_mappings()
	
	SoundPlayer.play_select()
	
	await transition.transition()
	
	get_tree().call_deferred("change_scene_to_file", level_path)


func _process(_delta) -> void:
	if Input.is_action_just_pressed("Escape"):
		if control_set == -1:
			get_tree().call_deferred("quit")
		else:
			controls_select_menu_labels[control_set].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[control_set]].controlSetupName)
			control_set = -1
	scroll_lock = false


func _on_quit_pressed() -> void:
	SoundPlayer.play_select()
	get_tree().call_deferred("quit")


func _on_play_pressed() -> void:
	data_reset.visible = false
	start_menu.visible = false
	if inputMappings.controlMode == inputMappings.modes.MULTIPLAYER:
		controls_select_menu.visible = true
	else:
		sp_controls_select_menu.visible = true
	#level_select_menu.visible = true
	#level_select_pages[menu_index].visible = true
	
	for n in range(4):
		controls_select_menu_labels[n].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[n]].controlSetupName)
	sp_controls_select_menu_label.set_text(format_controls(inputMappings.tutorials[inputMappings.playerInputMappings[control_set]]))
	
	focus_block = true
	SoundPlayer.play_select()
	player_1_button.call_deferred("grab_focus")


func _on_back_pressed():
	start_menu.visible = true
	level_select_menu.visible = false
	level_select_pages[menu_index].visible = false
	set_left_scroll_button_visibility(false)
	if MenuGlobal.level_amount <= 6:
		set_right_scroll_button_visibility(false)
	else:
		set_right_scroll_button_visibility(true)
	menu_index = 0
	
	focus_block = true
	SoundPlayer.play_select()
	play.call_deferred("grab_focus")


func _on_left_menu_scroll_pressed():
	if not scroll_lock:
		scroll_lock = true
		level_select_pages[menu_index].visible = false
		menu_index -= 1
		level_select_pages[menu_index].visible = true
		set_right_scroll_button_visibility(true)
		focus_block = true
		right_menu_scroll.call_deferred("grab_focus")
		if menu_index == 0:
			set_left_scroll_button_visibility(false)
		SoundPlayer.play_select()


func _on_right_menu_scroll_pressed():
	if not scroll_lock:
		scroll_lock = true
		level_select_pages[menu_index].visible = false
		menu_index += 1
		level_select_pages[menu_index].visible = true
		set_left_scroll_button_visibility(true)
		focus_block = true
		left_menu_scroll.call_deferred("grab_focus")
		if menu_index == level_select_pages.size() - 1:
			set_right_scroll_button_visibility(false)
		SoundPlayer.play_select()


# These two signals relate to resetting save data
func _on_yes_pressed():
	MenuGlobal.reset_progress()
	create_level_select(false)
	reset_confirmation.visible = false
	start_menu.visible = true
	data_reset.visible = true
	
	focus_block = true
	play.call_deferred("grab_focus")
	SoundPlayer.play_select()


func _on_no_pressed():
	reset_confirmation.visible = false
	start_menu.visible = true
	
	focus_block = true
	play.call_deferred("grab_focus")
	SoundPlayer.play_select()


func _on_reset_save_pressed():
	start_menu.visible = false
	reset_confirmation.visible = true
	
	focus_block = true
	no_reset.call_deferred("grab_focus")
	SoundPlayer.play_select()


func _on_player_1_button_down() -> void:
	SoundPlayer.play_select()
	set_controls(0)


func _on_player_2_button_down() -> void:
	SoundPlayer.play_select()
	set_controls(1)


func _on_player_3_button_down() -> void:
	SoundPlayer.play_select()
	set_controls(2)


func _on_player_4_button_down() -> void:
	SoundPlayer.play_select()
	set_controls(3)


func set_controls(playerNumber: int) -> void:
	if control_set == playerNumber:
		controls_select_menu_labels[playerNumber].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[playerNumber]].controlSetupName)
		control_set = -1
	else:
		if control_set != -1:
			controls_select_menu_labels[control_set].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[control_set]].controlSetupName)
			sp_controls_select_menu_label.set_text(format_controls(inputMappings.tutorials[inputMappings.playerInputMappings[control_set]]))
		controls_select_menu_labels[playerNumber].set_text("Press start/jump")
		control_set = playerNumber


func format_controls(input: String) -> String:
	var c := input.split("|")
	var s := "Move: {0}\nJump: {1}\nCycle: {2}".format([c[0], c[1], c[2]])
	if len(c) == 4:
		s += "\nCycle twice: {0}".format([c[3]])
	return s


func _input(event: InputEvent) -> void:
	if control_set == -1:
		return
	if event is InputEventKey:
		if not event.is_pressed():
			return
		match event.get_keycode():
			KEY_W:
				inputMappings.playerInputMappings[control_set] = 0
			KEY_E:
				inputMappings.playerInputMappings[control_set] = 1
			KEY_R:
				inputMappings.playerInputMappings[control_set] = 2
			KEY_T:
				inputMappings.playerInputMappings[control_set] = 3
			KEY_Y:
				inputMappings.playerInputMappings[control_set] = 4
			KEY_U:
				inputMappings.playerInputMappings[control_set] = 5
			KEY_I:
				inputMappings.playerInputMappings[control_set] = 6
			KEY_O:
				inputMappings.playerInputMappings[control_set] = 7
			KEY_P:
				inputMappings.playerInputMappings[control_set] = 8
			KEY_UP:
				inputMappings.playerInputMappings[control_set] = 9
			KEY_Z, KEY_X, KEY_C:
				inputMappings.playerInputMappings[control_set] = 10
			KEY_SPACE:
				inputMappings.playerInputMappings[control_set] = 11
			_:
				return
	elif event is InputEventJoypadButton:
		if not event.is_pressed():
			return
		var index: JoyButton = event.get_button_index()
		if not (index == JOY_BUTTON_A or index == JOY_BUTTON_B):
			return
		match event.get_device():
			0, 1, 2, 3, 4, 5, 6, 7:
				inputMappings.playerInputMappings[control_set] = 12 + event.get_device()
			_:
				return
	else:
		return
	
	controls_select_menu_labels[control_set].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[control_set]].controlSetupName)
	control_set = -1
	if inputMappings.controlMode != inputMappings.modes.MULTIPLAYER:
		if inputMappings.inputMappings[inputMappings.playerInputMappings[0]].controller:
			inputMappings.controlMode = inputMappings.modes.CONTROLLER
		else:
			inputMappings.controlMode = inputMappings.modes.KEYBOARD
	get_viewport().set_input_as_handled()


func _on_back_2_pressed():
	controls_select_menu.visible = false
	sp_controls_select_menu.visible = false
	start_menu.visible = true
	
	focus_block = true
	SoundPlayer.play_select()
	play.call_deferred("grab_focus")


func _on_confirm_pressed():
	controls_select_menu.visible = false
	sp_controls_select_menu.visible = false
	level_select_menu.visible = true
	level_select_pages[menu_index].visible = true
	
	SoundPlayer.play_select()
	grab_level_select_focus()


func _on_focus_changed() -> void:
	if focus_block:
		focus_block = false
		return
	
	SoundPlayer.play_focus()


func _on_mouse_hover() -> void:
	if focus_block:
		return
	SoundPlayer.play_focus()


func _on_test_button_pressed() -> void:
	if inputMappings.controlMode == inputMappings.modes.MULTIPLAYER:
		if inputMappings.inputMappings[inputMappings.playerInputMappings[0]].controller:
			inputMappings.controlMode = inputMappings.modes.CONTROLLER
		else:
			inputMappings.controlMode = inputMappings.modes.KEYBOARD
		controls_select_menu.visible = false
		sp_controls_select_menu.visible = true
		sp_button.call_deferred("grab_focus")
	else:
		inputMappings.controlMode = inputMappings.modes.MULTIPLAYER
		sp_controls_select_menu.visible = false
		controls_select_menu.visible = true
		mp_button.call_deferred("grab_focus")
