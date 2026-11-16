class_name Player extends AnimatableBody2D

var h : float = 0
var hvel : float = 0
var velocity = Vector2.ZERO
var direction = Vector2.RIGHT
var state = "idle"
var grounded = true

@export var stats : CStats

@export var speed : float = 75
@export var acceleration : float = 400
@export var deceleration : float = 800

@export var jumpforce : float= 5
@export var weight : float= 400
@export var weightF : float = 800

@export var shoveSpd : float= 100
@export var shoveT : float = .25
var curshovetime : float = 0

signal lost

func _ready() -> void:
	pass

func _process(dt: float) -> void:
	var inputVec = Input.get_vector("pLeft", "pRight", "pUp", "pDown")
	match state:
		"run":
			_movement(inputVec, dt)
			if grounded == true:
				if Input.is_action_just_pressed("pJump"):
					_jump()
				if Input.is_action_just_pressed("pDash"):
					_shove()
			else:
				_grav(dt)
				if hvel < 0 and h <= 0:
					grounded = true
					hvel = 0
					h = 0
		"shove":
			curshovetime += dt
			if curshovetime >= shoveT:
				state = "run"
			if Input.is_action_just_pressed("pJump"):
					_jump()
			velocity = velocity.move_toward(Vector2.ZERO, deceleration * dt)
		"dead":
			velocity = velocity.move_toward(Vector2.ZERO, deceleration * dt)
			
func _physics_process(dt: float) -> void:
	_physicsMove(velocity * dt, hvel * dt)

func _jump() -> void:
	state = "run"
	grounded = false
	hvel += jumpforce

func _shove() -> void:
	state = "shove"
	curshovetime = 0
	velocity = direction * shoveSpd

func _grav(dt: float) -> void:
	if hvel > 0:
		hvel -= weight * dt
	else:
		hvel -= weightF * dt

func _takeDamage(d: float) -> void:
	if stats.candyCount == 0:
		lost.emit()
		state = "loss"
	stats.candyCount = max(0, stats.candyCount - d)

func _movement(input: Vector2, dt: float) -> void:
	if input.length_squared() > 0.1:
		direction = input.normalized()
		var dot = input.dot(velocity)
		if grounded: 
			velocity = velocity.move_toward(direction * speed, acceleration * dt)
			if dot < 0:
				velocity = velocity.move_toward(Vector2.ZERO, deceleration * dt * -dot)
		elif dot < speed:
			velocity = velocity.move_toward(direction * speed, acceleration * dt)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * dt)

func _physicsMove(d: Vector2, dh: float):
	h += dh
	move_and_collide(d)

func _setPosition(pos: Vector2, z: float) -> void:
	global_position = pos
	h = z
