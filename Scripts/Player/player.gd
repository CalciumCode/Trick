class_name Player extends Actor

@export var hurtbox : Area2D
@export var speed : float = 75
@export var acceleration : float = 400
@export var deceleration : float = 800
@export var stunDecel: float = 400

@export var jumpforce : float= 5
@export var weight : float= 400
@export var weightF : float = 800

@export var throwforce : float = 300

@export var shoveCol : Shape2D
@export var shoveSpd : float = 100
@export var shoveT : float = .25
@export var shoveHBT : float = .5

var curshovetime : float = 0

signal lost

func _process(dt: float) -> void:
	var inputVec = Input.get_vector("pLeft", "pRight", "pUp", "pDown")
	if iframes > 0:
		iframes -= dt
	match state:
		"stun":
			if stunTime > 0:
				stunTime -= dt
			elif velocity.length_squared() < minStunSpd:
				state = "run"
			if not grounded:
				grav(dt)
				if hvel < 0 and h <= 0:
					grounded = true
					hvel = 0
					h = 0
			else:
				velocity = velocity.move_toward(Vector2.ZERO, stunDecel * dt)
		"run":
			movement(inputVec, dt)
			if Input.is_action_just_pressed("pThrow"):
				throw_candy()
			if grounded == true:
				if Input.is_action_just_pressed("pJump"):
					jump()
				if Input.is_action_just_pressed("pDash"):
					shove()
			else:
				grav(dt)
				if hvel < 0:
					if Input.is_action_just_pressed("pJump"):
						foot_stool()
					if h <= 0:
						grounded = true
						hvel = 0
						h = 0
		"shove":
			curshovetime += dt
			if curshovetime >= shoveT:
				state = "run"
			if Input.is_action_just_pressed("pJump"):
					jump()
			velocity = velocity.move_toward(Vector2.ZERO, deceleration * dt)
		"dead":
			velocity = velocity.move_toward(Vector2.ZERO, deceleration * dt)

func jump() -> void:
	state = "run"
	grounded = false
	hvel += jumpforce

func foot_stool() -> void:
	var hit = false
	for i in hurtbox.get_overlapping_areas():
		if i is HurtBox:
			if i.source.h + 32 > h and h > i.source.h + 16:
				hit = true
				stats.score += Scene.FootStollScr
				i.take_damageNH(0, stats.JumpStun, stats.JumpI)
	if hit:
		hvel = 0
		jump()

func shove() -> void:
	state = "shove"
	curshovetime = 0
	velocity = direction * shoveSpd
	
	var hb = HitBox.new(self, shoveCol, shoveHBT, stats.shoveDam, stats.shoveStun, stats.shoveKB, stats.shoveI)
	hb.hit.connect(successful_shove)
	add_child(hb)

func successful_shove():
	stats.score += Scene.ShoveScr

func grav(dt: float) -> void:
	if hvel > 0:
		hvel -= weight * dt
	else:
		hvel -= weightF * dt

func lose_candy(d: int) -> void:
	
	if stats.candyCount == 0:
		lost.emit()
		state = "dead"
	super.lose_candy(d)

func throw_candy() -> void:
	if stats.candyCount == 0:
		return
	stats.candyCount -= 1
	var cd = Scene.instance.candyAsset.instantiate()
	cd.buff = Candy.spawnBuff
	cd.position = self.position
	cd.grounded = false
	cd.velocity = direction * throwforce
	cd.hvel = Candy.scatterVSpd
	cd.h = h
	Scene.instance.level.add_child.call_deferred(cd)
	
func movement(input: Vector2, dt: float) -> void:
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
