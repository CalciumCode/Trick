class_name Actor extends Entity

@export var stats : CStats
var direction = Vector2.RIGHT
var state = "idle"
var stunTime : float = 0

func lose_candy(d: int) -> void:
	stats.candyCount -= d
	var x = TAU / d 
	for i in range(0, d):
		var dir = Vector2.RIGHT.rotated(x * i)
		var cd = Scene.instance.candyAsset.instantiate()
		cd.buff = Candy.spawnBuff
		cd.position = self.position
		cd.grounded = false
		cd.velocity = dir * Candy.scatterSpd
		cd.hvel = Candy.scatterVSpd
		Scene.instance.level.add_child(cd)
	pass
	
func stun(s: float) -> void:
	stunTime += s
	state = "stun"
