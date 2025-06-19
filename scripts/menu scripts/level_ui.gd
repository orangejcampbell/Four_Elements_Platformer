extends CanvasLayer

@onready var label := %Label
@onready var gg_menu := $GGMenu
@onready var sfx := $AudioStreamPlayer
@onready var player_indicator := $"Player Indicator"
@onready var player_labels := [$"Player Indicator/p1 label", $"Player Indicator/p2 label", $"Player Indicator/p3 label", $"Player Indicator/p4 label"]
@onready var fps_label := $FpsLabel

func update_lives(amount: int) -> void:
	label.text = ": " + str(amount)

func _ready():
	gg_menu.hide()


func _process(delta: float) -> void:
	fps_label.set_text("{0} fps".format([int(1/delta)]))


func reveal_gg_screen() -> void:
	gg_menu.show()
	sfx.play()


func update_player_indicator(player: int):
	if not player:
		player_indicator.hide()
	else:
		player_indicator.show()
		for n in range(4):
			if player == n + 1:
				player_labels[n].show()
			else:
				player_labels[n].hide()
