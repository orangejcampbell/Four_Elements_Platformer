class_name LevelSelect extends Control

@onready var button_pages = $"Button Pages"
@onready var left_menu_scroll = $"Left Menu Scroll"
@onready var right_menu_scroll = $"Right Menu Scroll"
@onready var left_panel = $LeftPanel
@onready var right_panel = $RightPanel
var pages: Array[Node] = []
var menu_index := 0
var scroll_lock := false

signal level_select_button_activated(button_number: int, menu_index: int)
signal back
signal menu_scroll
signal button_focused
signal mouse_hover

func _ready() -> void:
	create_level_select()
	set_left_scroll_button_visibility(false)
	set_right_scroll_button_visibility(MenuGlobal.level_amount > 6)

func _process(_delta: float) -> void:
	scroll_lock = false

func off() -> void:
	set_visible(false)

func on(from_pause_menu := false) -> void:
	set_visible(true)
	if from_pause_menu:
		menu_index = MenuGlobal.curr_menu_index
		MenuGlobal.from_pause_menu = false
	pages[menu_index].set_visible(true)
	set_left_scroll_button_visibility(menu_index > 0)
	set_right_scroll_button_visibility(menu_index != pages.size() - 1)
	pages[menu_index].get_button_containers()[0].get_children()[0].call_deferred("grab_focus")

func create_level_select(reset: bool = true) -> void:
	pages = button_pages.get_children()
	
	var active_levels := MenuGlobal.level_amount
	var button_index := 0
	var super_break := false
	
	for page in pages:
		if reset:
			page.level_select_button_activated.connect(_on_level_select_button_activated)
			page.button_focused.connect(_on_button_focused)
			page.mouse_hover.connect(_on_mouse_hover)
		
		left_menu_scroll.focus_neighbor_right = page.button_1.get_path()
		page.button_1.focus_neighbor_left = left_menu_scroll.get_path()
		page.button_4.focus_neighbor_left = left_menu_scroll.get_path()
		
		for container in page.get_button_containers():
			if super_break: break
			container.set_visible(true)
			
			for button in container.get_children():
				button.set_visible(true)
				var button_text: String = MenuGlobal.level_menu_data.levels[button_index].level_name
				button.set_text(button_text)
				button.set_disabled(!MenuGlobal.level_menu_data.levels[button_index].unlocked)
				
				button_index += 1
				if button_index > active_levels - 1:
					super_break = true
					break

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

func _on_level_select_button_activated(button_number: int) -> void:
	level_select_button_activated.emit(button_number, menu_index)

func _on_back_pressed() -> void:
	back.emit()

func _on_left_menu_scroll_pressed() -> void:
	if not scroll_lock:
		menu_scroll.emit()
		scroll_lock = true
		pages[menu_index].set_visible(false)
		menu_index -= 1
		pages[menu_index].set_visible(true)
		set_right_scroll_button_visibility(true)
		right_menu_scroll.call_deferred("grab_focus")
		if menu_index == 0:
			set_left_scroll_button_visibility(false)

func _on_right_menu_scroll_pressed() -> void:
	if not scroll_lock:
		menu_scroll.emit()
		scroll_lock = true
		pages[menu_index].set_visible(false)
		menu_index += 1
		pages[menu_index].set_visible(true)
		set_left_scroll_button_visibility(true)
		left_menu_scroll.call_deferred("grab_focus")
		if menu_index == pages.size() - 1:
			set_right_scroll_button_visibility(false)

func _on_button_focused() -> void:
	button_focused.emit()

func _on_mouse_hover() -> void:
	mouse_hover.emit()
