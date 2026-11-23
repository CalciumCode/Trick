class_name Enemy extends Actor

var potentialTs : Array[Entity]
@export var target : Entity
@export var detection : Area2D

@export var speed : float = 75
@export var acceleration : float = 400
@export var deceleration : float = 800

@export var jumpforce : float= 5
@export var weight : float= 400
@export var weightF : float = 800

@export var shoveSpd : float= 100
@export var shoveT : float = .25
var curshovetime : float = 0
 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(dt: float) -> void:
	match state: 
		"patrol":
			velocity = Vector2.ZERO
		"pursue":
			tracking()
			movement(dt)
			
#func _evalTarget() -> void:
	
func tracking() -> void: 
	#var path = GMap.astarmap.get_point_path(GMap.positionToMap(position), target.global_position)
	#direction = path[0] - position 
	if target:
		direction = target.global_position - position
	
func movement(dt: float) -> void:
	#velocity = velocity.move_toward(direction * speed, acceleration * dt)
	pass

func _on_detect_body_entered(body: Node2D) -> void:
	if body is Entity:
		potentialTs.append(body)
		state = "pursue"

func _on_detect_body_exited(body: Node2D) -> void:
	potentialTs.erase(body)
	if not potentialTs:
		state = "patrol"
