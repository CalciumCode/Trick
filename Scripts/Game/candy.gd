class_name Candy extends Entity

static var spawnBuff = .25
static var scatterSpd = 75
static var scatterVSpd = 100
@export var drag : int = 1
@export var weight : float = 0
var buff = 0
var value : int = 1

func _process(dt: float) -> void:
	if buff > 0:
		buff -= dt
	if grounded:
		velocity = velocity.move_toward(Vector2.ZERO, drag * dt)
		hvel = 0
		h = 0
	else:
		hvel -= weight * dt
		if hvel < 0 and h <= 0:
			grounded = true
		
func collect(a: Actor) -> void:
		if h + 16 > a.h and a.h > h - 16:
			a.stats.candyCount += value
			a.stats.score += Scene.CandyScr
			call_deferred("queue_free")

func _on_hb_area_entered(area: Area2D) -> void:
		if area is HurtBox and buff <= 0:
			collect(area.source)
