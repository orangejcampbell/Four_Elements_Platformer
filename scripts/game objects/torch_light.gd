class_name TorchLight extends PointLight2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func play_light_on_anim() -> void:
	animation_player.play("light_startup", 1)


func play_light_off_anim() -> void:
	animation_player.play("light_off", 1)
