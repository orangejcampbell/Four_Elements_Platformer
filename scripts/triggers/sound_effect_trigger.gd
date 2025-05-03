extends Trigger

@export var sound_effect: AudioStream
@export var trigger_num := 0
@export var loop_stop := 1
@export var sound_offset := 0.0
## Subtract this value from the duration, helps with loops
@export var end_of_sound := 0.0
@export var looping: bool = false
@onready var stream_player := $"AudioStreamPlayer"

var playing: bool = false
var length: float = 0.0

func _ready() -> void:
	stream_player.set_stream(sound_effect)
	length = sound_effect.get_length()


func _process(_delta):
	if looping and end_of_sound > 0.0:
		var play_length = stream_player.get_playback_position() + AudioServer.get_time_since_last_mix()
		if play_length >= length - end_of_sound:
			stream_player.stop()
			stream_player.play(sound_offset)
		

func activate(num: int) -> void:
	if num == trigger_num:
		stream_player.play(sound_offset)
		playing = true
	
	if looping and playing and num == loop_stop:
		stream_player.stop()
		playing = false


func _on_audio_stream_player_finished():
	if looping:
		stream_player.play(sound_offset)
