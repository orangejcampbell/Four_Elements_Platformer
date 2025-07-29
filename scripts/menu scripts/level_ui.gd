extends CanvasLayer

@onready var label := %Label
@onready var gg_menu := $GGMenu
@onready var sfx := $AudioStreamPlayer
@onready var player_indicator := $"Player Indicator"
@onready var player_buttons := [$"Player Indicator/p1 button", $"Player Indicator/p2 button", $"Player Indicator/p3 button", $"Player Indicator/p4 button"]
@onready var fps_label := $FpsLabel
@onready var pause_button := $PauseButton
var fps_seconds := 0.0
var fps_frames := 0
var player_change_to := 0
var current_player := 0
var blink_delay := 0.0
var blink_timer := 0.0

func update_lives(amount: int) -> void:
	label.text = ": " + str(amount)
	match (amount):
		10:
			blink_delay = 1.0
		9:
			blink_delay = 0.8
		8:
			blink_delay = 0.6
		7:
			blink_delay = 0.5
		6:
			blink_delay = 0.4
		5:
			blink_delay = 0.3
		4:
			blink_delay = 0.25
		3:
			blink_delay = 0.2
		2:
			blink_delay = 0.15
		1:
			blink_delay = 0.1
		0:
			blink_delay = 0.075

func _ready():
	gg_menu.hide()
	for l in player_buttons:
		l.set_focus_mode(Control.FocusMode.FOCUS_CLICK)
	player_buttons[0].call_deferred("grab_focus")
	label.label_settings.set_font_color(Color.WHITE)


func _process(delta: float) -> void:
	if not get_tree().paused:
		fps_frames += 1
		fps_seconds += delta
		if fps_seconds >= 1:
			fps_label.set_text("{0} fps".format([fps_frames]))
			fps_frames = 0
			fps_seconds = 0
			if current_player:
				player_buttons[current_player - 1].call_deferred("grab_focus")
		
		if blink_delay > 0:
			blink_timer += delta
			if blink_timer >= blink_delay:
				if label.label_settings.font_color == Color.WHITE:
					label.label_settings.set_font_color(Color.RED)
				else:
					label.label_settings.set_font_color(Color.WHITE)
				blink_timer = 0


func reveal_gg_screen() -> void:
	gg_menu.show()
	sfx.play()


func update_player_indicator(player: int):
	if not player:
		player_indicator.hide()
	else:
		player_indicator.show()
		player_buttons[player - 1].call_deferred("grab_focus")
	current_player = player


func _on_p1_button_pressed() -> void:
	player_change_to = 1


func _on_p2_button_pressed() -> void:
	player_change_to = 2


func _on_p3_button_pressed() -> void:
	player_change_to = 3


func _on_p4_button_pressed() -> void:
	player_change_to = 4


func fetch_player() -> int:
	var temp := player_change_to
	player_change_to = 0
	if pause_button.is_pressed():
		temp += 8
	return temp
	
