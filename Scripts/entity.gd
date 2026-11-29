class_name Entity extends AnimatableBody2D

var h : float = 0
var hvel : float = 0
var velocity = Vector2.ZERO
var grounded = true

func _physics_process(dt: float) -> void:
	physicsMove(velocity * dt, hvel * dt)

func physicsMove(d: Vector2, dh: float):
	h += dh
	var kb = move_and_collide(d)
	if kb:
		velocity = velocity.slide(kb.get_normal())

func setPosition(pos: Vector2, z: float) -> void:
	global_position = pos
	h = z
