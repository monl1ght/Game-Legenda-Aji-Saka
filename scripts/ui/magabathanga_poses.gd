extends RefCounted
## One register per fighter. All sockets are in the source atlas, before
## mirroring Dora. CROPS follow actual transparent gutters, not a uniform grid.
const SOLE := [
	[Vector2(205,390),Vector2(576,387),Vector2(1034,342),Vector2(173,804),Vector2(588,804),Vector2(981,802),Vector2(185,1150),Vector2(657,1228),Vector2(988,1226)],
	[Vector2(207,414),Vector2(598,411),Vector2(1050,340),Vector2(178,799),Vector2(615,799),Vector2(990,799),Vector2(196,1165),Vector2(653,1215),Vector2(1006,1218)]
]
const EDGE := [
	[Vector2(374,319),Vector2(792,244),Vector2(1242,212),Vector2(408,537),Vector2(816,499),Vector2(1244,468),Vector2(356,866),Vector2(800,907),Vector2(1238,1200)],
	[Vector2(274,21),Vector2(656,281),Vector2(1248,178),Vector2(412,488),Vector2(792,488),Vector2(1246,436),Vector2(249,833),Vector2(715,880),Vector2(1193,1197)]
]
const CONTACT := [
	[Vector2(368,554),Vector2(781,517),Vector2(1209,497)],
	[Vector2(378,511),Vector2(759,515),Vector2(1216,462)]
]
const ROWS := [[1,427,838,1246],[1,426,816,1246]]
# Atlas-local bounds, supporting foot, weapon tip and (for the lock) the
# crossing on the blade. The last two rows have asymmetric gutters.
const RAISE := 9
const PRESS := 18
const EXTRA := [
	[
		[Rect2(2,3,408,429),Vector2(209,406),Vector2(302,15)],
		[Rect2(410,3,440,429),Vector2(614,405),Vector2(782,115)],
		[Rect2(850,3,402,429),Vector2(1011,406),Vector2(1225,228)],
		[Rect2(2,432,411,395),Vector2(174,801),Vector2(394,711)],
		[Rect2(413,432,441,395),Vector2(564,801),Vector2(825,801)],
		[Rect2(854,432,398,395),Vector2(1009,803),Vector2(1239,654)],
		[Rect2(2,827,420,426),Vector2(194,1234),Vector2(402,961)],
		[Rect2(422,827,414,426),Vector2(605,1235),Vector2(816,864)],
		[Rect2(836,827,416,426),Vector2(1043,1235),Vector2(1229,863)],
		[Rect2(3,2,499,476),Vector2(219,459),Vector2(473,93),Vector2(429,119)],
		[Rect2(502,2,483,476),Vector2(687,456),Vector2(993,82),Vector2(946,106)],
		[Rect2(985,2,549,476),Vector2(1180,455),Vector2(1524,90),Vector2(1474,124)],
		[Rect2(3,478,475,545),Vector2(226,970),Vector2(467,572),Vector2(424,604)],
		[Rect2(478,478,509,545),Vector2(713,968),Vector2(972,548),Vector2(927,582)],
		[Rect2(987,478,547,545),Vector2(1181,966),Vector2(1513,537),Vector2(1464,575)],
	],[
		[Rect2(2,2,406,399),Vector2(205,398),Vector2(300,110)],
		[Rect2(408,2,427,399),Vector2(600,398),Vector2(685,101)],
		[Rect2(835,2,417,399),Vector2(1017,398),Vector2(1051,98)],
		[Rect2(2,401,411,421),Vector2(222,816),Vector2(275,494)],
		[Rect2(413,401,440,421),Vector2(623,817),Vector2(658,417)],
		[Rect2(853,401,399,421),Vector2(1047,816),Vector2(1060,405)],
		[Rect2(2,822,411,431),Vector2(217,1249),Vector2(245,827)],
		[Rect2(413,822,418,431),Vector2(618,1249),Vector2(754,895)],
		[Rect2(831,822,421,431),Vector2(1025,1249),Vector2(1234,967)],
		[Rect2(2,2,497,508),Vector2(225,487),Vector2(423,73),Vector2(384,116)],
		[Rect2(499,2,469,508),Vector2(689,484),Vector2(973,65),Vector2(926,100)],
		[Rect2(968,2,566,508),Vector2(1180,486),Vector2(1517,85),Vector2(1472,118)],
		[Rect2(2,510,491,512),Vector2(224,1003),Vector2(451,565),Vector2(405,602)],
		[Rect2(493,510,514,512),Vector2(734,1003),Vector2(965,542),Vector2(918,580)],
		[Rect2(1007,510,527,512),Vector2(1242,1002),Vector2(1514,525),Vector2(1461,568)],
	]
]

const NX := 22
const NY := 24
var side: int
var sign_x: float
var _last := -1
var _indices := PackedInt32Array()
var _uv := PackedVector2Array()
var _rest := PackedVector2Array()
var _posed := PackedVector2Array()
var _weights := PackedVector3Array()
var _colors := PackedColorArray()
var sole := Vector2.ZERO
var blade := Vector2.ZERO
var joint := Vector2.ZERO

func _init(id: int) -> void:
	side = id
	sign_x = 1.0 if side == 0 else -1.0
	for row in NY:
		for col in NX:
			var n := row*(NX+1)+col
			_indices.append_array(PackedInt32Array([n,n+1,n+NX+1,n+NX+1,n+1,n+NX+2]))
	var count := (NX+1)*(NY+1)
	_uv.resize(count)
	_weights.resize(count)
	_colors.resize(count)
	_rest.resize(count)
	_posed.resize(count)

func _bind(k: int, pixels: Vector2) -> void:
	_last = k
	var y := floori(k/3.0)
	var x := k%3
	var row: Array = ROWS[side]
	y %= 3
	var bounds := Rect2(x*420+1,row[y],419,row[y+1]-row[y])
	if k==5:
		bounds.position.x -= 8
		bounds.size.x += 8
	elif k==4:
		bounds.size.x -= 8
	if k >= RAISE:
		bounds = EXTRA[side][k-RAISE][0]
	var anchor: Vector2 = SOLE[side][k] if k<RAISE else EXTRA[side][k-RAISE][1]
	for j in NY+1:
		for i in NX+1:
			var n := j*(NX+1)+i
			var xy := bounds.position+bounds.size*Vector2(i/float(NX),j/float(NY))
			var p := xy-anchor
			_rest[n] = p
			_uv[n] = xy/pixels
			# Move the whole arm and blade as one, absorb pressure at the knees.
			var body := smoothstep(18,107,-p.y)
			var fabric := smoothstep(48,158,-p.x)*smoothstep(109,165,-p.y)
			if side==1:
				fabric *= 1.0-smoothstep(190,245,-p.y)
			if k in [0,1,6,7,8] or (k>=RAISE and k<PRESS and side==0 and p.y>-190):
				fabric = 0.0
			_weights[n] = Vector3(body,fabric,smoothstep(-53,145,p.x)*body)

# Press is applied in screen space. Supplying a lock point pins both weapons
# independently of stance, camera travel or the side of the playing field.
func paint(c: Control, k: int, base: Vector2, zoom: float, pitch: float, seconds: float,
		press: Vector2, light: float, pin := Vector2.INF, shade := Color.WHITE) -> Vector2:
	var key := "sembada" if side==0 else "dora"
	if k >= PRESS:
		key = "dorong" if side==0 else "desak"
	elif k >= RAISE:
		key = "pasang" if side==0 else "nyala"
	var tex: Texture2D = c.art[key]
	if k != _last:
		_bind(k,tex.get_size())
	var xf := Transform2D(pitch,Vector2(zoom*sign_x,zoom),0,base)
	var offset := press
	var origin: Vector2 = SOLE[side][k] if k<RAISE else EXTRA[side][k-RAISE][1]
	if pin != Vector2.INF:
		var hit: Vector2 = (CONTACT[side][k-3] if k<PRESS else EXTRA[side][k-RAISE][3])-origin
		offset = pin-xf*hit
		joint = xf*hit+offset
	sole = base
	var point: Vector2 = (EDGE[side][k] if k<RAISE else EXTRA[side][k-RAISE][2])-origin
	blade = xf*point + offset*smoothstep(18,107,-point.y)
	var cool := Color(0.09,0.59,0.75) if side==0 else Color(0.89,0.31,0.06)
	for n in _rest.size():
		var p := _rest[n]
		var w := _weights[n]
		var tail := 9.0*w.y*sin(9.0*seconds+0.029*p.x+0.013*p.y)
		_posed[n] = xf*(p+Vector2(0,tail))+offset*w.x
		var rim := light*(0.16+0.84*w.z)
		_colors[n] = Color(shade.r+cool.r*rim,shade.g+cool.g*rim,shade.b+cool.b*rim,shade.a)
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),_indices,_posed,_colors,_uv,
		PackedInt32Array(),PackedFloat32Array(),tex.get_rid())
	return blade

# A braced forearm flexes before the last fall. Keep the contact row of
# palms and knees on the stone while the shoulders move forward and down.
func kneel(c: Control, src: Rect2, pivot: Vector2, contact: Vector2, factor: float, tilt: float, lean: float) -> void:
	var tex: Texture2D = c.art.fall
	var xf := Transform2D(tilt,Vector2.ONE*factor,0,contact)
	_last = -1
	for row in NY+1:
		for col in NX+1:
			var n := row*(NX+1)+col
			var xy := src.size*Vector2(col/float(NX),row/float(NY))
			_uv[n] = (src.position+xy)/tex.get_size()
			var p := xy-pivot
			var weight := smoothstep(13.0,182.0,-p.y)
			var forward := smoothstep(-185.0,68.0,p.x*sign_x)
			var shoulder := Vector2(49*sign_x,83)*forward
			var fold := Vector2(-17*sign_x,38).lerp(shoulder,forward)
			_posed[n] = xf*(p+fold*weight*lean)
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),_indices,_posed,PackedColorArray([Color.WHITE]),_uv,
		PackedInt32Array(),PackedFloat32Array(),tex.get_rid())
