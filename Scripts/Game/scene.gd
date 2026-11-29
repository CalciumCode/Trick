class_name Scene extends Node2D

var state = "play"
static var instance : Scene
static var FootStollScr : int = 50
static var ShoveScr : int = 100
static var CandyScr : int = 15
static var astarM : AStarGrid2D
static var rng : RandomNumberGenerator = RandomNumberGenerator.new()

@export var player : Player
@export var level : Node2D
@export var tileMap : TileMapLayer
@export var candyAsset : PackedScene
@export var seniorAsset : PackedScene
@export var t : Transition
@export var GOScene : String
@export var WScene : String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	instance = self
	
	GMap.generateMap()
	_genTileMap()
	
	player.setPosition(GMap.mapToPosition(GMap.startindicies), 0)
	player.state = "run"
	
	player.lost.connect(game_over)
	#print(GMap.startindicies)
	#print(GMap.map[GMap.startindicies.x][GMap.startindicies.y])

func _process(_dt: float) -> void:
	var p = GMap.positionToMap(player.position)
	match state:
		"play":
			if p.x < 0 or p.x >= GMap.gridheight or p.y < 0 or p.y >= GMap.gridlength:
				win()
	

func _genTileMap() -> void:
	astarM = AStarGrid2D.new()
	astarM.set_default_compute_heuristic(AStarGrid2D.HEURISTIC_MANHATTAN)
	astarM.set_diagonal_mode(AStarGrid2D.DIAGONAL_MODE_NEVER)
	astarM.region = Rect2i(0, 0, GMap.gridlength, GMap.gridheight)
	astarM.update()

	for r in range(0, GMap.gridheight):
		for c in range(0, GMap.gridlength):
			if GMap.map[r][c] == 0:
				astarM.set_point_solid(Vector2i(r, c))
				tileMap.set_cell(Vector2i(c, r), 0, Vector2i(0, 0))
			else: 
				tileMap.set_cell(Vector2i(c, r), 0, Vector2i(1, 0))
				match GMap.map[r][c]:
					2:
						var sn = seniorAsset.instantiate()
						sn.position = GMap.mapToPosition(Vector2i(r,c))
						level.add_child(sn)
					3:
						var x = TAU / GMap.cPerCell
						for i in range(0, GMap.cPerCell):
							var dir = Vector2.RIGHT.rotated(x * i)
							var cd = candyAsset.instantiate()
							cd.position = GMap.mapToPosition(Vector2i(r,c)) + dir * GMap.cSpread
							level.add_child(cd)

func win() -> void:
	state = "win"
	t.transition("fade_out_w", WScene)
	
func game_over() -> void:
	state = "loss"
	t.transition("fade_out_b", GOScene)
	
