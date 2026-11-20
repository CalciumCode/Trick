class_name Candy extends Entity

@export var drag : int = 1
@export var weight : float = 0
var value : int = 1

func _process(dt: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, drag * dt)
	if grounded:
		hvel = 0
		h = 0
	else:
		hvel -= weight * dt
		if hvel < 0 and h <= 0:
			grounded = true
		
func _physics_process(_dt: float) -> void:
	_physicsMove(velocity, hvel)
	
func collect(a: Actor) -> void:
		if h + 16 > a.h and a.h > h - 16:
			a.stats.candyCount += value
			queue_free()

func _on_hb_area_entered(area: Area2D) -> void:
		if area is HurtBox:
			collect(area.source)
