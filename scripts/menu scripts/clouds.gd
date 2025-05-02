extends Node2D

var clouds: Array[Node]
var cloud_speeds: Array[float]

# Called when the node enters the scene tree for the first time.
func _ready():
	clouds = self.get_children()
	for cloud in clouds:
		cloud.position.x = randf() * 240
		cloud.position.y = randf() * 135
		cloud_speeds.append(randf_range(0.05, 0.3))



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	var i: int = 0
	for cloud in clouds:
		cloud.position.x += cloud_speeds[i] * 60 * delta 
		if cloud.position.x > 240 + cloud.get_rect().size.x / 2:
			cloud.position.x = -cloud.get_rect().size.x / 2
			cloud.position.y = randf() * 135
			cloud_speeds[i] = randf_range(0.05, 0.3)
		i += 1
