extends AnimatableBody2D

var height = 0
var direction = Vector2.RIGHT
var velocity = Vector2.ZERO
var state = "ground"
var grounded = true

@export var speed = 75
@export var acceleration = 400
@export var deceleration = 800

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(dt: float) -> void:
	var inputVec = Input.get_vector("pLeft", "pRight", "pUp", "pDown")
	_movement(inputVec, dt)
	_physicsMove(velocity * dt)
	
func _movement(input: Vector2, dt: float) -> void:
	if input.length_squared() > 0.1:
		direction = input.normalized()
		velocity = velocity.move_toward(direction * speed, acceleration * dt)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * dt)
		print("hi")
		
func _physicsMove(d: Vector2):
	position += d
	
func _setPosition(pos: Vector2, z: float) -> void:
	global_position = pos
	height = z
	
