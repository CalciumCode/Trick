class_name PlayerAnim extends EntityAnim
	
func sync() -> void:
	if e is Player:
		if e.direction.x < -.1:
			flip_h = true
		elif e.direction.x > .1:
			flip_h = false
		
	position = Vector2(0, -e.h)
