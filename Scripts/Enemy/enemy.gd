class_name Enemy extends Actor

var tick : float = .5
var ct : float = 0
var potentialTs : Array[Entity]
var Ts : Array[Entity]
var tstate : String = "NA"
var cstate : String = "NA"
var cstates : Array[String] = ["NA", "shove", "keepDist", "evade"]

var cweights : Array = [
[0, .5, .5, 0], 
[0, .5, .5, 0], 
[0, .25, .5, .25], 
[0, .125, .625, .25]]

var target : Entity
var targCell : Vector2i
@export var detection : Area2D
@export var optimalTDist : float = 1024

@export var speed : float = 75
@export var pursueSpeed : float = 75
@export var acceleration : float = 400
@export var deceleration : float = 800
@export var stunDecel: float = 400

@export var jumpforce : float= 5
@export var weight : float= 400
@export var weightF : float = 800

@export var shoveCol : Shape2D
@export var shoveSpd : float= 100
@export var shoveT : float = .25
@export var shoveHBT : float = .5
var curshovetime : float = 0

var prevCell : Vector2i
var currCell : Vector2i
var nextCell : Vector2i
var nextCellPos : Vector2

var Apath : Array
 
const PLVAL = 2
const CDIST = 16

func _ready() -> void:
	state = "patrol"
	currCell =  GMap.positionToMap(position)
	nextCell =  currCell
	prevCell =  currCell

func _process(dt: float) -> void:
	if iframes > 0:
		iframes -= dt
	match state: 
		"stun":
			if stunTime > 0:
				stunTime -= dt
			elif velocity.length_squared() < minStunSpd:
				state = "fight"
				cstate = "NA"
			velocity = velocity.move_toward(Vector2.ZERO, stunDecel * dt)
		"patrol":
			random_walk(dt)
			evaluate_targCell()
		"pursue":
			tracking(dt)
		"fight":
			if is_instance_valid(target):
				if target is not Player:
					state = "pursue"
					cstate = "NA"
					return
			else:
				state = "patrol"
				cstate = "NA"
				return
				
			var b : bool = true
			if curshovetime > 0:
				curshovetime -= dt
				b = false

			if ct > 0:
				ct -= dt
			elif b:
				cstate = cstates[Scene.rng.rand_weighted(cweights[cstates.find(cstate)])]
				if cstate == "shove":
					shove()
				target = get_closest_target()
				if not is_instance_valid(target):
					state = "pursue"
					return
				ct = tick
			
			combatLogic(dt)
		"dead":
			if stunTime > 0:
				stunTime -= dt
			elif velocity.length_squared() < minStunSpd:
				queue_free.call_deferred()
			velocity = velocity.move_toward(Vector2.ZERO, stunDecel * dt)

func random_walk(dt: float) -> void:
	if position.distance_squared_to(nextCellPos) < CDIST:
		prevCell = currCell
		currCell = nextCell
		rwalkNext()
	direction = position.direction_to(nextCellPos)
	velocity = velocity.move_toward(direction * speed, acceleration * dt)

func rwalkNext() -> void:
	var choices = GMap.get_neighbors(currCell)
	if choices:
		if len(choices) > 1:
			choices.erase(prevCell)
		nextCell = choices.pick_random()
		nextCellPos = GMap.mapToPosition(nextCell)
	
func evaluate_targCell() -> void:
	if not potentialTs:
		return
		
	var cells : Dictionary
	var space_state = get_world_2d().direct_space_state

	for t in potentialTs:
		var query = PhysicsRayQueryParameters2D.create(global_position, t.global_position, 1, [self, t])
		if space_state.intersect_ray(query):
			continue
		var val : int = 0
		var k = GMap.positionToMap(t.global_position)
		match t:
			_ when t is Player:
				val = PLVAL + t.stats.candyCount
			_ when t is Candy:
				val = t.value
		if cells.has(k):
			cells[k] += val
		else:
			cells.set(k, val)

	if cells:
		state = "pursue"
		targCell = cells.find_key(cells.values().max())
		if targCell == currCell:
			tstate = "entity"
			target = get_closest_target()
		else:
			tstate = "tile"
			genAStar()
			tTrackNext()

func tracking(dt: float) -> void: 
	if is_instance_valid(target):
		targCell = GMap.positionToMap(target.position)
		
	match tstate:
		"tile":
			if not Apath:
				state = "patrol"
				rwalkNext()
				return;
			if currCell == targCell:
				tstate = "entity"
				target = get_closest_target()
			elif position.distance_squared_to(nextCellPos) < CDIST:
				if Apath[-1] != Vector2(targCell):
					genAStar()
				prevCell = currCell
				currCell = nextCell
				tTrackNext()
			direction = position.direction_to(nextCellPos)
			velocity = velocity.move_toward(direction * pursueSpeed, acceleration * dt)

		"entity":
			var t = GMap.positionToMap(global_position)
			if currCell != t:
				prevCell = currCell
				currCell = t
			if currCell != targCell:
				tstate = "tile"
				genAStar()
				tTrackNext()
				return
			if is_instance_valid(target):
				direction = position.direction_to(target.position)
				velocity = velocity.move_toward(direction * speed, acceleration * dt)
				if target is Player and position.distance_squared_to(target.position) < optimalTDist:
					state = "fight"
			else:
				if not potentialTs:
					state = "patrol"
					rwalkNext()
					return
				target = get_closest_target()

func genAStar() -> void:
		Apath = Scene.astarM.get_point_path(currCell, targCell, false)
		Apath.pop_front()

func tTrackNext() -> void:
	if not Apath:
		return
	nextCell = Apath.pop_front()
	nextCellPos = GMap.mapToPosition(nextCell)

func get_closest_target() -> Entity:
	var closest : Entity = null
	var closest_distance : float = INF
	var space_state = get_world_2d().direct_space_state

	for node in potentialTs:
		var query = PhysicsRayQueryParameters2D.create(global_position, node.global_position, 1, [self, node])
		if space_state.intersect_ray(query):
			continue
		var distance : float = position.distance_squared_to(node.global_position)
		if distance < closest_distance:
			closest = node
			closest_distance = distance
	
	return closest

func combatLogic(dt: float) -> void:
	match cstate:
		"shove":
			velocity = velocity.move_toward(Vector2.ZERO, deceleration * dt)
		"keepDist":
			var d = sign(position.distance_squared_to(target.position) - optimalTDist)
			direction = position.direction_to(target.position)
			velocity = velocity.move_toward(direction * d * speed, acceleration * dt)
		"evade":
			direction = -position.direction_to(target.position)
			velocity = velocity.move_toward(direction * pursueSpeed, acceleration * dt)

func shove() -> void:
	curshovetime = shoveT
	direction = position.direction_to(target.position)
	velocity = direction * shoveSpd
	
	var hb = HitBox.new(self, shoveCol, shoveHBT, stats.shoveDam, stats.shoveStun, stats.shoveKB, stats.shoveI)
	add_child(hb)


func _on_detect_body_entered(body: Node2D) -> void:
	if body is Player or body is Candy:
			potentialTs.append(body)

func _on_detect_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
	potentialTs.erase(body)
