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
	collision_mask = 2
	if time > 0:
		var t = Timer.new()
		add_child(t)
		t.timeout.connect(queue_free)
		t.start(time)
	var cols = CollisionShape2D.new()
	cols.shape = shape
	add_child(cols)
	area_entered.connect(attack)
	
func attack(other: Area2D) -> void:
	if other is HurtBox and other.source != source: other.take_damage(self)
