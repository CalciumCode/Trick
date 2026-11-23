class_name Scene extends Node2D

static var instance : Scene

static var FootStollScr : int = 100
static var ShoveScr : int = 50
static var CandyScr : int = 15

@export var player : Player
@export var level : Node2D
@export var tileMap : TileMapLayer
@export var candyAsset : PackedScene
@export var seniorAsset : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	instance = self
	
	GMap.generateMap()
	_genTileMap()
	
	player.setPosition(GMap.mapToPosition(GMap.startindicies), 0)
	player.state = "run"
	
	print(GMap.startindicies)
	print(GMap.map[GMap.startindicies.x][GMap.startindicies.y])
	#print(GMap.map)

#func _setUpPlayer() -> void:

func _genTileMap() -> void:
	GMap.astarmap = AStarGrid2D.new()
	GMap.astarmap.region = Rect2i(0, 0, GMap.gridlength, GMap.gridheight)
	GMap.astarmap.update()

	for r in range(0, GMap.gridheight):
		for c in range(0, GMap.gridlength):
			if GMap.map[r][c] == 0:
				GMap.astarmap.set_point_solid(Vector2i(r, c))
				tileMap.set_cell(Vector2i(c, r), 0, Vector2i(0, 0))
			else: 
				tileMap.set_cell(Vector2i(c, r), 0, Vector2i(1, 0))
				match GMap.map[r][c]:
					2:
						var sn = seniorAsset.instantiate()
						sn.position = GMap.mapToPosition(Vector2i(r,c))
						level.add_child(sn)
					3:
						var cd = candyAsset.instantiate()
						cd.position = GMap.mapToPosition(Vector2i(r,c))
						level.add_child(cd)
