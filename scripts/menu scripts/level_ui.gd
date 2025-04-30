extends CanvasLayer

@onready var label := %Label
@onready var gg_menu := $GGMenu
@onready var sfx := $AudioStreamPlayer

func update_lives(amount: int) -> void:
	label.text = ": " + str(amount)

func _ready():
	gg_menu.hide()


func reveal_gg_screen() -> void:
	gg_menu.show()
	sfx.play()
