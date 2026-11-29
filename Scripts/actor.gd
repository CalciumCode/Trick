class_name Actor extends Entity

@export var stats : CStats
var direction = Vector2.RIGHT
var state : String = "idle"
var stunTime : float = 0
var minStunSpd : float = 2
var iframes: float = 0

func lose_candy(d: int) -> void:
	if stats.candyCount == 0 and d > 0:
		state = "dead"
		return
		
	var td : int = min(stats.candyCount, d)
	stats.candyCount -= td
	
	var x = TAU / td 
	for i in range(0, td):
		var dir = Vector2.RIGHT.rotated(x * i)
		var cd = Scene.instance.candyAsset.instantiate()
		cd.buff = Candy.spawnBuff
		cd.position = self.position
		cd.grounded = false
		cd.velocity = dir * Candy.scatterSpd
		cd.hvel = Candy.scatterVSpd
		Scene.instance.level.add_child.call_deferred(cd)

func stun(s: float) -> void:
	if s > 0:
		stunTime += s
		state = "stun"
