class_name OneShotParticles extends GPUParticles2D

# Class for one shot particles

func _ready():
	emitting = true

func _on_finished():
	call_deferred("queue_free")
