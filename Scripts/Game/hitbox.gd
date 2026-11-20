class_name HitBox extends Area2D

var source : Entity
var time : float
var shape : Shape2D
var damage : int
var stun : float
var kb : float

func _init(s: Entity, shp: Shape2D, t: float, d : int, stn : float, k : float) -> void:
	source = s
	shape = shp
	time = t
	damage = d
	stun = stn
	kb = k
	
func  _ready() -> void:
	monitorable = false
	if time > 0:
		var t = Timer.new()
		add_child(t)
		t.timeout.connect(queue_free)
		t.start(time)
	var cols = CollisionShape2D.new()
	cols.shape = shape
	area_entered.connect(_attack)
	
func _attack(other: Area2D) -> void:
	if other is HurtBox: other.takeDamage(self)
