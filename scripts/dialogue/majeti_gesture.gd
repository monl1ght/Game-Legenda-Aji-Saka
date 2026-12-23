extends Node2D
## Painted foreground meshes. Guides follow the ink contour in the original
## 1672 × 941 cel, in local coordinates, not a moving rectangle of scenery.
const ARM := [
	447,92, 454,92, 461,96, 473,110, 481,127, 484,149, 484,177, 480,199,
	474,210, 463,200, 453,185, 445,202, 434,220, 421,234, 408,244, 393,259,
	384,271, 379,283, 370,292, 359,307, 347,321, 332,334, 304,353,
	302,357, 304,361, 302,364, 256,401, 251,398, 248,397, 241,407, 237,413,
	230,417, 217,420, 202,421, 188,421, 175,423, 159,431, 151,433, 144,432,
	143,429, 146,426, 163,417, 169,413, 156,414, 143,419, 124,425, 116,426,
	111,425, 110,422, 114,419, 126,414, 144,406, 149,402, 136,407, 115,418,
	105,421, 100,420, 98,418, 102,414, 123,404, 137,395, 116,405, 103,411,
	98,411, 97,409, 102,406, 119,397, 135,386, 144,385, 157,382, 169,377,
	178,378, 196,377, 211,377, 226,374, 231,371, 230,368, 241,360, 255,344,
	270,323, 273,326, 276,327, 289,305, 301,284, 313,265, 326,252, 344,238,
	351,230, 359,213, 371,193, 383,177, 395,162, 398,143, 404,124,
	411,113, 421,102, 434,95
]
const DORA := [
	39,226,40,219,46,211,56,203,74,193,100,176,128,162,150,147,173,133,
	191,124,206,118,230,113,251,108,277,100,310,91,341,81,372,68,393,62,
	407,60,433,59,460,60,468,89,464,137,442,172,414,186,380,196,348,203,
	308,211,272,216,255,217,228,229,201,238,169,246,136,252,102,255,80,254,
	65,252,53,248,44,241,40,234
]
const SEMBADA := [
	233,55,271,60,312,68,347,73,370,76,390,81,413,91,449,106,486,120,
	514,129,535,138,558,146,582,157,611,170,644,186,675,201,690,209,
	697,217,700,229,699,243,693,258,686,265,674,270,650,272,626,272,591,269,
	554,263,528,255,492,241,464,238,431,231,392,222,354,208,339,203,313,203,
	276,200,235,195,212,178,204,128
]

var mesh := Polygon2D.new()
var ink_edge := Line2D.new()
var gold_edge := Line2D.new()
var source := PackedVector2Array()
var guide := Vector2.ZERO
var kind := ""
var lift := 0.
var penumbra: Texture2D

# Anchor opposite sides of the arm at each joint. Never allow the triangle
# fan to cut across the inside of the elbow when its angle changes.
func _topology(ribs: Array) -> Array:
	var faces := []
	var a := 0
	var b := source.size()-1
	for rib in ribs:
		var strip := PackedInt32Array()
		for i in range(a,rib[0]+1):
			strip.append(i)
		for i in range(rib[1],b+1):
			strip.append(i)
		faces.append(strip)
		a = rib[0]
		b = rib[1]
	var tip := PackedInt32Array()
	for i in range(a,b+1):
		tip.append(i)
	faces.append(tip)
	return faces

func _ready() -> void:
	add_child(mesh)
	for edge in [ink_edge,gold_edge]:
		add_child(edge)
		edge.antialiased = true
		edge.joint_mode = Line2D.LINE_JOINT_ROUND
		edge.begin_cap_mode = Line2D.LINE_CAP_ROUND
		edge.end_cap_mode = Line2D.LINE_CAP_ROUND
	ink_edge.default_color = Color(.16,.036,.026,.58)
	gold_edge.default_color = Color(1.,.83,.43,.74)
	ink_edge.width = 1.26
	gold_edge.width = 1.31
	mesh.antialiased = true
	mesh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false

func release_plate() -> void:
	hide()
	mesh.texture = null
	kind = ""

func pose(id: String, art: Texture2D, amount: float, feather: Texture2D) -> void:
	visible = true
	penumbra = feather
	if kind != id:
		kind = id
		var path: Array = ARM if kind == "tempat" else (DORA if kind == "jaridora" else SEMBADA)
		guide = Vector2(500,428) if kind == "tempat" else (Vector2(120,495) if kind == "jaridora" else Vector2(740,485))
		position = guide
		source.clear()
		var coords := PackedVector2Array()
		for i in range(0,path.size(),2):
			var v := Vector2(path[i],path[i+1])
			source.append(v)
			coords.append(v+guide)
		mesh.texture = art
		mesh.uv = coords
		if kind == "tempat":
			mesh.polygons = _topology([[10,91],[12,89],[14,87],[15,86],[16,85],[17,84],[19,83],[21,82],[23,81],[26,75],[28,74]])
		elif kind == "jaridora":
			mesh.polygons = _topology([[6,33],[10,30],[14,27],[16,25],[18,24]])
		else:
			mesh.polygons = _topology([[2,34],[5,31],[8,29],[11,26]])
	lift = amount
	var vertices := PackedVector2Array()
	for i in source.size():
		var p := source[i]
		if kind == "tempat":
			# Bend at the elbow first. The wrist counter-rotates so the palm
			# stays parallel to the paving, then relaxes as the fingers land.
			var elbow := Vector2(364,253)
			var wrist := Vector2(248,378)
			var theta := .319*lift
			var lower := (p-elbow).rotated(theta)+elbow
			var pivot := (wrist-elbow).rotated(theta)+elbow
			var hand := (lower-pivot).rotated(-theta*.86)+pivot
			var wrist_weight := smoothstep(24.,28.,minf(i,101-i))
			var elbow_weight := smoothstep(14.,17.,minf(i,101-i))
			vertices.append(p.lerp(lower.lerp(hand,wrist_weight),elbow_weight))
		else:
			var is_dora := kind == "jaridora"
			var joint := Vector2(424,126) if is_dora else Vector2(280,123)
			var flex := (.125 if is_dora else -.111)*lift
			var weight := smoothstep(-12.,91.,(joint.x-p.x)*(1. if is_dora else -1.))
			var digit := (p-joint).rotated(flex*weight)+joint
			var tip := Vector2(207,169) if is_dora else Vector2(521,190)
			var follow := smoothstep(-10.,74.,(tip.x-p.x)*(1. if is_dora else -1.))
			tip = (tip-joint).rotated(flex)+joint
			vertices.append((digit-tip).rotated(-.28*flex*follow)+tip)
	mesh.polygon = vertices
	ink_edge.visible = kind=="tempat"
	gold_edge.visible = kind=="tempat"
	if kind=="tempat":
		ink_edge.points = vertices.slice(10,59)
		gold_edge.points = vertices.slice(65,97)
	var dim := .99 if kind=="tempat" else (.953 if kind=="jarisembada" else .975)
	mesh.self_modulate = Color(dim,dim,dim)
	queue_redraw()

func _shade(p: Vector2, extent: Vector2, opacity: float) -> void:
	draw_texture_rect(penumbra,Rect2(p-extent,extent*2.),false,Color(.085,.035,.050,opacity))

func _draw() -> void:
	if kind == "tempat":
		# At contact the narrow parts of the shadow meet all four fingertips.
		var print_points := PackedVector2Array()
		for i in range(27,76):
			var q := source[i]
			print_points.append(Vector2(q.x+3.+17.*lift,q.y+3.+(415.-q.y)*(.19+.2*lift)))
		draw_colored_polygon(print_points,Color(.115,.039,.012,.69*(1.-smoothstep(0.,.45,lift))))
		_shade(Vector2(287,411),Vector2(157,24),.62)
		_shade(Vector2(184.-21.*lift,419.),Vector2(117.,17.+12.*lift),.92-.51*lift)
		_shade(Vector2(157,427),Vector2(98,13),.77*(1.-lift))
	elif kind == "jaridora":
		_shade(Vector2(112,253),Vector2(120,10.+lift*6.),.62*(1.-lift))
	elif kind == "jarisembada":
		_shade(Vector2(617,270),Vector2(129,10.+lift*5.),.67*(1.-lift))

