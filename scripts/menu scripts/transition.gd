extends CanvasLayer

## OUT means it will cause the screen to transition to black, IN will start with a black screen and reveal it.
@export_enum("OUT", "IN") var transition_type: int = 0
@export_range(0.0, 1.05, 0.01) var transition_progress: float = 0.0
@onready var color_rect: ColorRect = $ColorRect
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var playing: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.hide()
	set_transition_type()
	
	
	# color_rect.size = Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))
	color_rect.material.set_shader_parameter("screen_width", color_rect.size.x)
	color_rect.material.set_shader_parameter("screen_height", color_rect.size.y)


func set_transition_type():
	match transition_type:
		0:
			color_rect.material.set_shader_parameter("circle_size", 1.05)
			transition_progress = 1.05
		1:
			color_rect.material.set_shader_parameter("circle_size", 0.0)
			transition_progress = 0.0


func _process(_delta):
	if playing:
		update_transition()


## 0 for out transition, 1 for in transition
func transition(type: int = 0, duration: float = 1.0) -> bool:
	self.show()
	transition_type = type
	set_transition_type()
	if not playing:
		match type:
			0:
				animation_player.play("transition", -1, -duration, true)
			1:
				animation_player.play("transition", -1, duration)
	
		playing = true
		
	update_transition()
	
	await animation_player.animation_finished
	
	if type == 1:
		transition_progress = 1.05
	
	update_transition()
	
	playing = false
	
	animation_player.play("RESET")
	
	return true


func update_transition() -> void:
	color_rect.material.set_shader_parameter("circle_size", transition_progress)
