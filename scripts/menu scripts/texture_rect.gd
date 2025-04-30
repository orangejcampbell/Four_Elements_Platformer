extends PanelContainer


func _ready():
	self.pivot_offset.x = size.x / 2
	self.pivot_offset.y = size.y / 2


func _process(delta):
	self.rotation += 1 * delta
	if self.rotation >= 360: self.rotation = 0
