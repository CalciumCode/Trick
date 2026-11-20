class_name Sceme extends Node2D

@export var player : Player
@export var tileMap : TileMapLayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GMap.generateMap()
	_genTileMap()
	player._setPosition(GMap.mapToPosition(GMap.startindicies), 0)	
	player.state = "run"
	print(GMap.startindicies)
	print(GMap.map)
	
#func _setUpPlayer() -> void


func _genTileMap() -> void:
	GMap.astarmap = AStarGrid2D.new()
	GMap.astarmap.region = Rect2i(0, 0, GMap.gridlength, GMap.gridheight)
	GMap.astarmap.update()
	for r in range(0, GMap.gridheight):
		for c in range(0, GMap.gridlength):
			if GMap.map[r][c] == 0:
				GMap.astarmap.set_point_solid(Vector2i(r, c))
				tileMap.set_cell(Vector2i(r, c), 0, Vector2i(0, 0))
			else: 
				tileMap.set_cell(Vector2i(r, c), 0, Vector2i(1, 0))
