class_name EntityAnim extends Sprite2D

@export var e : Entity

func _process(_dt: float) -> void:
	sync()
	
func sync() -> void: 
	position = Vector2(0, -e.h)
