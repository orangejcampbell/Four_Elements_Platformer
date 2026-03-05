class_name ControlSelect extends Control

@onready var singleplayer_menu := $singleplayer
@onready var singleplayer_p1_button := $"singleplayer/MarginContainer/Player 1 Button"
@onready var singleplayer_p1_label := $"singleplayer/Controls Label"
@onready var singleplayer_toggle_modes_button := $singleplayer/Multiplayer
@onready var multiplayer_menu := $multiplayer
@onready var multiplayer_player_buttons: Array[Button] = [
	$"multiplayer/MarginContainer/HBoxContainer/Player 1 Button",
	$"multiplayer/MarginContainer/HBoxContainer/Player 2 Button",
	$"multiplayer/MarginContainer/HBoxContainer/Player 3 Button",
	$"multiplayer/MarginContainer/HBoxContainer/Player 4 Button"]
@onready var multiplayer_player_labels: Array[Label] = [
	$"multiplayer/MarginContainer/HBoxContainer/Player 1 Button/Label",
	$"multiplayer/MarginContainer/HBoxContainer/Player 2 Button/Label",
	$"multiplayer/MarginContainer/HBoxContainer/Player 3 Button/Label",
	$"multiplayer/MarginContainer/HBoxContainer/Player 4 Button/Label"]
@onready var multiplayer_toggle_modes_button := $"multiplayer/Single player"
var inputMappings := preload("res://scripts/resources/player_input_mappings.tres")
var player_currently_setting_controls := -1

signal confirm
signal back
signal focus_changed
signal mouse_hover
signal player_button_press(escape_block: bool)
signal controls_changed
signal menu_toggled

func _ready() -> void:
	match (inputMappings.controlMode):
		inputMappings.modes.MULTIPLAYER:
			multiplayer_menu.set_visible(true)
		inputMappings.modes.KEYBOARD, inputMappings.modes.CONTROLLER:
			singleplayer_menu.set_visible(true)
	
	singleplayer_p1_label.set_text(format_singleplayer_controls(inputMappings.tutorials[inputMappings.playerInputMappings[0]]))
	for n in range(4):
		multiplayer_player_labels[n].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[n]].controlSetupName)

func off() -> void:
	set_visible(false)

func on() -> void:
	set_visible(true)
	match (inputMappings.controlMode):
		inputMappings.modes.MULTIPLAYER:
			multiplayer_player_buttons[0].call_deferred("grab_focus")
		inputMappings.modes.KEYBOARD, inputMappings.modes.CONTROLLER:
			singleplayer_p1_button.call_deferred("grab_focus")


func player_button_pressed(player: int) -> void:
	if player == player_currently_setting_controls:
		multiplayer_player_labels[player].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[player]].controlSetupName)
		if player == 0:
			singleplayer_p1_label.set_text(format_singleplayer_controls(inputMappings.tutorials[inputMappings.playerInputMappings[0]]))
		player_currently_setting_controls = -1
		if inputMappings.controlMode == inputMappings.modes.MULTIPLAYER:
			multiplayer_player_buttons[player].call_deferred("grab_focus")
		else:
			singleplayer_p1_button.call_deferred("grab_focus")
		player_button_press.emit(false)
	else:
		if player_currently_setting_controls != -1:
			multiplayer_player_labels[player_currently_setting_controls].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[player_currently_setting_controls]].controlSetupName)
			if player_currently_setting_controls == 0:
				singleplayer_p1_label.set_text(format_singleplayer_controls(inputMappings.tutorials[inputMappings.playerInputMappings[0]]))
		multiplayer_player_labels[player].set_text("Press jump")
		if player == 0:
			singleplayer_p1_label.set_text("Press jump\nto set controls")
		player_currently_setting_controls = player
		player_button_press.emit(true)


func escape_pressed() -> void:
	multiplayer_player_labels[player_currently_setting_controls].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[player_currently_setting_controls]].controlSetupName)
	if player_currently_setting_controls == 0:
		singleplayer_p1_label.set_text(format_singleplayer_controls(inputMappings.tutorials[inputMappings.playerInputMappings[0]]))
	player_currently_setting_controls = -1
	match (inputMappings.controlMode):
		inputMappings.modes.MULTIPLAYER:
			multiplayer_player_buttons[0].call_deferred("grab_focus")
		inputMappings.modes.KEYBOARD, inputMappings.modes.CONTROLLER:
			singleplayer_p1_button.call_deferred("grab_focus")


func format_singleplayer_controls(input: String) -> String:
	var c := input.split("|")
	var s := "Move: {0}\nJump: {1}\nCycle: {2}".format([c[0], c[1], c[2]])
	if len(c) == 4:
		s += "\nCycle twice: {0}".format([c[3]])
	return s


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


func _input(event: InputEvent) -> void:
	if player_currently_setting_controls == -1: return
	if event is InputEventKey:
		if not event.is_pressed(): return
		match event.get_keycode():
			KEY_W: inputMappings.playerInputMappings[player_currently_setting_controls] = 0
			KEY_E: inputMappings.playerInputMappings[player_currently_setting_controls] = 1
			KEY_R: inputMappings.playerInputMappings[player_currently_setting_controls] = 2
			KEY_T: inputMappings.playerInputMappings[player_currently_setting_controls] = 3
			KEY_Y: inputMappings.playerInputMappings[player_currently_setting_controls] = 4
			KEY_U: inputMappings.playerInputMappings[player_currently_setting_controls] = 5
			KEY_I: inputMappings.playerInputMappings[player_currently_setting_controls] = 6
			KEY_O: inputMappings.playerInputMappings[player_currently_setting_controls] = 7
			KEY_P: inputMappings.playerInputMappings[player_currently_setting_controls] = 8
			KEY_UP: inputMappings.playerInputMappings[player_currently_setting_controls] = 9
			KEY_Z, KEY_X, KEY_C: inputMappings.playerInputMappings[player_currently_setting_controls] = 10
			KEY_SPACE: inputMappings.playerInputMappings[player_currently_setting_controls] = 11
			_: return
	elif event is InputEventJoypadButton:
		if not event.is_pressed(): return
		var index: JoyButton = event.get_button_index()
		if not (index == JOY_BUTTON_A or index == JOY_BUTTON_B): return
		match event.get_device():
			0, 1, 2, 3, 4, 5, 6, 7: inputMappings.playerInputMappings[player_currently_setting_controls] = 12 + event.get_device()
			_: return
	else: return
	
	multiplayer_player_labels[player_currently_setting_controls].set_text(inputMappings.inputMappings[inputMappings.playerInputMappings[player_currently_setting_controls]].controlSetupName)
	if player_currently_setting_controls == 0:
		singleplayer_p1_label.set_text(format_singleplayer_controls(inputMappings.tutorials[inputMappings.playerInputMappings[0]]))
		if inputMappings.controlMode != inputMappings.modes.MULTIPLAYER:
			if inputMappings.inputMappings[inputMappings.playerInputMappings[0]].controller:
				inputMappings.controlMode = inputMappings.modes.CONTROLLER
			else:
				inputMappings.controlMode = inputMappings.modes.KEYBOARD
	player_currently_setting_controls = -1
	get_viewport().set_input_as_handled()
	controls_changed.emit()


func _on_multiplayer_toggle_modes_pressed() -> void:
	if inputMappings.inputMappings[inputMappings.playerInputMappings[0]].controller:
		inputMappings.controlMode = inputMappings.modes.CONTROLLER
	else:
		inputMappings.controlMode = inputMappings.modes.KEYBOARD
	multiplayer_menu.set_visible(false)
	singleplayer_menu.set_visible(true)
	singleplayer_toggle_modes_button.call_deferred("grab_focus")
	menu_toggled.emit()


func _on_singleplayer_toggle_modes_pressed() -> void:
	inputMappings.controlMode = inputMappings.modes.MULTIPLAYER
	singleplayer_menu.set_visible(false)
	multiplayer_menu.set_visible(true)
	multiplayer_toggle_modes_button.call_deferred("grab_focus")
	menu_toggled.emit()


func _on_player_1_button_pressed() -> void:
	player_button_pressed(0)


func _on_player_2_button_pressed() -> void:
	player_button_pressed(1)


func _on_player_3_button_pressed() -> void:
	player_button_pressed(2)


func _on_player_4_button_pressed() -> void:
	player_button_pressed(3)


func _on_confirm_pressed() -> void:
	set_input_mappings()
	confirm.emit()


func _on_back_pressed() -> void:
	back.emit()


func _on_focus_changed() -> void:
	focus_changed.emit()


func _on_confirm_focus_entered() -> void:
	focus_changed.emit()


func _on_mouse_hover() -> void:
	mouse_hover.emit()
