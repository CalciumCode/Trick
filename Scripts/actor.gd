class_name Actor extends Entity

@export var stats : CStats
var direction = Vector2.RIGHT
var state = "idle"
var stunTime : float = 0

func loseCandy(d: int) -> void:
	pass
	
func stun(s: float) -> void:
	stunTime += s
	state = "stun"
