class_name GMap

static var map : Array[Array]

static var startindicies : Vector2i

static var gridlength : int = 16
static var gridheight : int = 16
static var roffset : int = 1
static var coffset : int = 0
static var spacing = 2
static var scalefactor : int = 64

static var cPerCell : int = 4
static var cSpread : int = 16

static var cweights : Array = [
	[0, 0, 0, 0],
	[0, .6875, .0625, .25],
	[0, .375, 0, .625],
	[0, .5, .125, .375],
]
# 0 - w
# 1 - e
# 2 - s
# 3 - 4c

static func initMap() -> void:
	for i in range(0, gridheight+1):
		var l = Array()
		l.resize(gridlength)
		l.fill(0)
		map.append(l)

static func generateMap() -> void:
	initMap()
	startindicies = Vector2i(range(roffset, gridheight, spacing).pick_random(), range(coffset, gridlength, spacing).pick_random())
		
	var stack = Array()
	stack.append(startindicies)
	map[startindicies.x][startindicies.y] = 1
	var lc = 1
	while stack:
		var cr = stack[-1].x
		var cc = stack[-1].y
		
		#print(cr, " ", cc)
		
		var n = Array()
		if 0 <= cr - spacing and map[cr-spacing][cc] == 0: n.append("u")
		if cr + spacing < gridheight and map[cr+spacing][cc] == 0: n.append("d")
		if 0 <= cc - spacing and map[cr][cc-spacing] == 0: n.append("l")
		if cc + spacing < gridlength and map[cr][cc+spacing] == 0: n.append("r")
		
		if n: 
			var x = n.pick_random()
			var rx = cr
			var cx = cc
			
			#print(1, rx, " ", cx)
			var dir = Vector2i.ZERO
			#print(n)
			#print(x)
			match x:
				"u":
					dir = Vector2i(0,-1)
				"d":
					dir = Vector2i(0, 1)
				"r":
					dir = Vector2i(1, 0)
				"l":
					dir = Vector2i(-1, 0)
			
			for i in range(1, spacing + 1):
				rx = cr + dir.y * i
				cx = cc + dir.x * i
				lc = Scene.rng.rand_weighted(cweights[lc])
				map[rx][cx] = lc
				
			#print(rx, " ", cx)
			stack.append(Vector2i(rx, cx))
		else:
			stack.pop_back()

static func mapToPosition(indicies: Vector2i) -> Vector2:
	return Vector2(.5 + indicies.y, .5 + indicies.x) * scalefactor

static func positionToMap(position: Vector2) -> Vector2i:
	var c = int(position.x / scalefactor)
	var r = int(position.y / scalefactor)
	return Vector2i(r, c)

static func get_neighbors(indicies: Vector2i) -> Array[Vector2i]:
	var out : Array[Vector2i] 
	if indicies.y > 0 and map[indicies.x][indicies.y - 1] != 0:
		out.append(Vector2i(indicies.x, indicies.y - 1))
		
	if indicies.y < gridlength - 1 and map[indicies.x][indicies.y + 1] != 0:
		out.append(Vector2i(indicies.x, indicies.y + 1))
		
	if indicies.x > 0 and map[indicies.x - 1][indicies.y] != 0:
		out.append(Vector2i(indicies.x - 1, indicies.y))
		
	if indicies.x < gridheight - 1 and map[indicies.x + 1][indicies.y] != 0:
		out.append(Vector2i(indicies.x + 1, indicies.y))
		
	return out
