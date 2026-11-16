extends Sprite2D

@export var player : Player

func _process(_dt: float) -> void:
	
	if player.direction.x < -.1:
		flip_h = true
	elif player.direction.x > .1:
		flip_h = false
		
	position = Vector2(0, -player.h)
	
