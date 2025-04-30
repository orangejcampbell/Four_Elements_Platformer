extends Trigger

@export var sound_effect: AudioStream
@export var trigger_num := 0
@onready var stream_player := $"AudioStreamPlayer"

func _ready() -> void:
	stream_player.set_stream(sound_effect)
	
func activate(num: int) -> void:
	if num == trigger_num:
		stream_player.play()
