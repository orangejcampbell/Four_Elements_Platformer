extends Area2D

@export var lit: bool
@onready var sprite_frames := $"Sprite2D"
var triggers: Array[Trigger]

# Particles:
@onready var embers := $Embers


func _ready() -> void:
	embers.preprocess = randf_range(0.0, 2.5)
	for node in get_children():
		if node is Trigger:
			triggers.append(node)
	if not lit:
		embers.emitting = false
		sprite_frames.frame = 1

func _on_body_entered(body: Node2D) -> void:
	if lit:
		if body is Player3:
			for trigger in triggers:
				trigger.activate(1)
			lit = false
			embers.emitting = false
			sprite_frames.frame = 1
			
			# Smoke Particles
			var smoke: OneShotParticles = %GameManager.smoke_flare_particles.instantiate()
			self.add_child(smoke)
			
	elif body is Player4:
		for trigger in triggers:
			trigger.activate(0)
		lit = true
		sprite_frames.frame = 0
		embers.emitting = true
		
		# GameManager preloads particles once so that it don't lag
		var fire_flare: OneShotParticles = %GameManager.fire_flare_particles.instantiate()
		self.add_child(fire_flare)
		
