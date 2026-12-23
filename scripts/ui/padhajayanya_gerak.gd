extends RefCounted
## All cels face right in the source artwork. Mirror the whole pose, including
## its blade socket, to match the enemy side of the Majeti duel.
const SOLES := [Vector2(246,465), Vector2(758,465), Vector2(246,976),
	Vector2(758,976), Vector2(251,1507), Vector2(762,1507)]
const EDGE := [Vector2(441,172),Vector2(949,97),Vector2(345,549),
	Vector2(843,541),Vector2(310,1027),Vector2(893,1001)]
const GRIP := [Vector2(315,266),Vector2(848,228),Vector2(340,702),
	Vector2(846,694),Vector2(338,1163),Vector2(823,1125)]
const JUMP_HIP := [Vector2(258,357),Vector2(773,254),Vector2(233,844),
	Vector2(746,856),Vector2(229,1347),Vector2(737,1395)]
const JUMP_EDGE := [Vector2(29,372),Vector2(533,266),Vector2(242,556),
	Vector2(728,490),Vector2(490,1116),Vector2(969,1512)]

const DIVE_HIP := [Vector2(261,347),Vector2(741,341),Vector2(1252,344),
	Vector2(241,805),Vector2(734,801),Vector2(1213,807)]
const DIVE_EDGE := [Vector2(274,58),Vector2(901,37),Vector2(1252,3),
	Vector2(456,581),Vector2(984,706),Vector2(1472,938)]
const LAND_SOLE := [Vector2(222,443),Vector2(746,443),Vector2(1255,444),
	Vector2(239,969),Vector2(753,969),Vector2(1262,972)]
const LAND_EDGE := [Vector2(472,440),Vector2(891,418),Vector2(1319,381),
	Vector2(395,785),Vector2(932,750),Vector2(1497,665)]

var tip := Vector2.ZERO
var points := PackedVector2Array()
var coords := PackedVector2Array()
var weights := PackedVector4Array()
var bind := PackedVector2Array()
var tris := PackedInt32Array()
var last := -1
const NX := 30
const NY := 30

func _frame(pos: Vector2, pivot: Vector2, zoom: float, pitch: float) -> Transform2D:
	return Transform2D(pitch,Vector2(-zoom,zoom),0,pos).translated_local(-pivot)

func _cel(c: Control, name: String, rect: Rect2, pivot: Vector2, edge: Vector2,
		pos: Vector2, zoom: float, pitch: float, ink: Color) -> Vector2:
	var xf:=_frame(pos,pivot,zoom,pitch)
	c.draw_set_transform_matrix(xf)
	c.draw_texture_rect_region(c.art[name],rect,rect,ink)
	c.draw_set_transform(Vector2.ZERO)
	tip=xf*edge
	return tip

func jump(c: Control, index: int, hip: Vector2, zoom: float, pitch:=0., ink:=Color.WHITE) -> Vector2:
	# Hand-tuned vertical gutters keep the raised tip and the tucked back foot intact.
	var start:float=[1,1,515,480,993,1051][index]
	var end:float=[495,478,990,1047,1535,1535][index]
	var rect:=Rect2(512*(index%2)+1,start,510,end-start)
	return _cel(c,"lompatan",rect,JUMP_HIP[index],JUMP_EDGE[index],hip,zoom,pitch,ink)

func dive_offset(k: int, zoom: float, angle: float) -> Vector2:
	return ((DIVE_EDGE[k] - DIVE_HIP[k]) * Vector2(-zoom, zoom)).rotated(angle)

func dive(c: Control, k: int, hip: Vector2, zoom: float, angle: float) -> Vector2:
	var rect:=Rect2((k%3)*512,0 if k<3 else 515,511,511 if k<3 else 508)
	if k==4: rect.size.x=488
	if k==5: rect=Rect2(1003,515,532,508)
	return _cel(c,"sambar",rect,DIVE_HIP[k],DIVE_EDGE[k],hip,zoom,angle,Color.WHITE)

func recover(c: Control, k: int, foot: Vector2, zoom: float) -> Vector2:
	var rect:=Rect2((k%3)*512+2,2 if k<3 else 514,508,508)
	return _cel(c,"pulih",rect,LAND_SOLE[k],LAND_EDGE[k],foot,zoom,0.,Color.WHITE)

func _bind_stance(k: int) -> void:
	last=k
	var pivot:Vector2=SOLES[k]
	var top:float=[2,2,508,508,993,990][k]
	var bottom:float=[497,497,990,988,1534,1534][k]
	var rect:=Rect2(512*(k%2)+2,top,508,bottom-top)
	var hand:Vector2=GRIP[k]
	bind.clear()
	coords.clear()
	weights.clear()
	tris.clear()
	for j in NY+1:
		for i in NX+1:
			var p:=rect.position+rect.size*Vector2(float(i)/NX,float(j)/NY)
			var h:=pivot.y-p.y
			var body:=smoothstep(32,209,h)
			var head:=smoothstep(276,319,h)
			var wrist:=smoothstep(hand.x-75.,hand.x-20.,p.x)*(1.-smoothstep(hand.y+11.,hand.y+58.,p.y))
			var sash:=(1.-smoothstep(-138,-32,p.x-pivot.x))*smoothstep(97,153,h)
			bind.append(p)
			coords.append(p/Vector2(1024,1536))
			weights.append(Vector4(body,head,wrist,sash))
			if j<NY and i<NX:
				var a:=j*(NX+1)+i
				tris.append_array(PackedInt32Array([a,a+1,a+NX+1,a+1,a+NX+2,a+NX+1]))
	points.resize(bind.size())

func stance(c: Control, k: int, soles: Vector2, zoom: float, t: float,
		press: float) -> Vector2:
	if last!=k: _bind_stance(k)
	var xf:=_frame(soles,SOLES[k],zoom,0.)
	var breath:=sin(4.45*t)
	var shift:=Vector2(6.8*press+1.8*breath,6.1*press-3.8*breath)
	var neck:Vector2=SOLES[k]-Vector2(10,293)
	var tilt:=.023*sin(5.2*t)-.045*press
	var head:=Transform2D(tilt,neck-neck.rotated(tilt))
	var hand:Vector2=GRIP[k]
	var twist:=.036*cos(4.2*t)-.095*press
	var blade:=Transform2D(twist,hand-hand.rotated(twist)+Vector2(3.6*press,-7.5*press+3.3*breath))
	for i in bind.size():
		var p:=bind[i]
		var w:=weights[i]
		var q:=p+(head*p-p)*w.y
		q=q.lerp(blade*p,w.z)+shift*w.x
		q.y+=w.w*(7.0+4.0*press)*sin(9.6*t+.032*p.x+.016*p.y)
		points[i]=q
	c.draw_set_transform_matrix(xf)
	var tex:Texture2D=c.art["ikrar"]
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),tris,points,PackedColorArray([Color.WHITE]),coords,
		PackedInt32Array(),PackedFloat32Array(),tex.get_rid())
	c.draw_set_transform(Vector2.ZERO)
	tip=xf*(blade*EDGE[k]+shift)
	return tip

# Framed close-up. The neck, elbow and weapon turn around separate joints.
class OathRig:
	var bind := PackedVector2Array()
	var texcoord := PackedVector2Array()
	var posed := PackedVector2Array()
	var bone := PackedVector4Array()
	var tri := PackedInt32Array()
	var head := Transform2D.IDENTITY
	var arm := Transform2D.IDENTITY

	# Shared contour sampled along the original ink on the 1536 x 1024 portrait.
	# The two bordering rows sample the SAME texels when the lips are closed.
	const LIPS := [Vector2(677,334), Vector2(679,330), Vector2(681,326), Vector2(684,324),
		Vector2(687,322.7), Vector2(691,321.4), Vector2(696,319.7), Vector2(701,317.7),
		Vector2(706,315.9), Vector2(711,315.4), Vector2(716,315.1), Vector2(721,315.1),
		Vector2(726,315.3), Vector2(731,315.7), Vector2(736,316.3), Vector2(741,316.5),
		Vector2(744,316.8), Vector2(747,317.6)]
	const LIP_COL := 27
	const STRIDE := 76 # 61 columns minus 3 coarse points plus 18 lip points.
	const UPPER := 13 * STRIDE + LIP_COL
	const LOWER := UPPER + STRIDE
	var jaw := PackedVector2Array()
	var round_lip := PackedVector2Array()

	func _init() -> void:
		# Refine only the columns around the mouth. Leave a seam between
		# upper and lower jaw so no painted line is ever drawn through a vowel.
		for row in 44:
			var j := row if row <= 13 else row - 1
			for i in STRIDE:
				var index := i - LIP_COL
				var on_lip := index >= 0 and index < LIPS.size()
				var col := i if index < 0 else i - LIPS.size() + 3
				var p := Vector2(col * 25.6, j * (1024.0 / 42.0))
				var spread := 0.0
				var lower := 0.0
				if on_lip:
					var seam: Vector2 = LIPS[index]
					p.x = seam.x
					if j == 13:
						p.y = seam.y
					if row == 14:
						# The corners stay joined. Most travel belongs to the lower lip.
						spread = pow(sin(PI * index / (LIPS.size() - 1.0)), 0.91) if index > 0 and index < LIPS.size()-1 else 0.0
						lower = spread
					elif row == 13:
						spread = -0.11 * sin(PI * index / (LIPS.size() - 1.0))
				if row >= 15:
					var face := 1.0 - smoothstep(37, 116, absf(p.x - 714.0))
					spread = face * (1.0 - smoothstep(374, 484, p.y)) * 0.57
					lower = spread
				jaw.append(Vector2(lower * 2.7, spread * 15.0))
				var curve := Vector2.ZERO
				if on_lip and (row == 13 or row == 14):
					var u := (p.x - 712.0) / 35.0
					curve.x = -3.0 - 8.4 * u
					curve.y = -3.0 * absf(u) * lower
				round_lip.append(curve)
				var wrist := (1.0-smoothstep(582,710,p.x)) * (1.0-smoothstep(710,980,p.y))
				if p.y<387: wrist *= 1.0-smoothstep(463,546,p.x)
				var neck := (1.0-smoothstep(391,548,p.y))*smoothstep(474,645,p.x)*(1.0-wrist)
				var silk := smoothstep(942,1405,p.x)*(1.0-smoothstep(414,560,p.y))
				bind.append(p)
				texcoord.append(p / Vector2(1536,1024))
				bone.append(Vector4(neck,wrist,silk,0))
				if row < 43 and row != 13 and i < STRIDE - 1:
					var k := row * STRIDE + i
					tri.append_array(PackedInt32Array([k,k+1,k+STRIDE,k+1,k+STRIDE+1,k+STRIDE]))
		posed.resize(bind.size())

	func _around(p: Vector2, a: float, motion: Vector2) -> Transform2D:
		return Transform2D(a,p-p.rotated(a)+motion)

	func arm_pose(t: float) -> Transform2D:
		var grip := smoothstep(0.05,1.14,t) - 0.26*smoothstep(1.41,2.45,t)
		return _around(Vector2(365,840),-0.116+0.141*grip+0.012*sin(t*4),Vector2(0,34-46*grip))

	func show(c: CanvasItem, tex: Texture2D, t: float, speak: float, lift: float, rounded := 0.0) -> void:
		var breath := sin(3.7*t)
		var grip := smoothstep(0.05,1.14,t) - 0.26*smoothstep(1.41,2.45,t)
		head = _around(Vector2(841,428),-0.087+0.116*lift+0.009*breath,Vector2(-4*lift,-9.0*lift))
		arm = arm_pose(t)
		for i in bind.size():
			var p := bind[i]
			var w := bone[i]
			var q := p+(head*p-p)*w.x+(arm*p-p)*w.y
			q += head.basis_xform(jaw[i] * speak + round_lip[i] * rounded)
			q.y-=breath*4.5*(1.0-w.y)*smoothstep(372,595,p.y)
			if w.z>0:
				var phase := 9.1*t - 0.016*p.x + p.y*0.009
				q+=Vector2(9.0*cos(phase),40*sin(phase)-22.0*grip)*w.z
			posed[i]=q
		RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),tri,posed,PackedColorArray([Color.WHITE]),texcoord,
			PackedInt32Array(),PackedFloat32Array(),tex.get_rid())
		if speak > 0.001:
			_articulate(c, speak, rounded)

	func _articulate(c: CanvasItem, speak: float, rounded: float) -> void:
		# Fill only the opening in the facial mesh. Shade the dental edge
		# continuously, with the darkest values at both corners.
		var points := PackedVector2Array()
		var shades := PackedColorArray()
		var faces := PackedInt32Array()
		var accent := smoothstep(0.19, 0.88, speak) * (1.0 - 0.72 * rounded)
		for i in LIPS.size():
			var a := posed[UPPER + i]
			var b := posed[LOWER + i]
			var x := float(i) / (LIPS.size() - 1)
			var lit := smoothstep(0.15, 0.42, x) * (1.0 - smoothstep(0.72, 1.0, x))
			var tooth := Color("39171a").lerp(Color("edd2af"), lit * accent)
			var tongue := Color("4b1c1c").lerp(Color("ad4f47"), lit * accent)
			var edge := 0.09 + 0.21 * lit
			points.append_array(PackedVector2Array([a, a.lerp(b, 0.076), a.lerp(b, edge),
				a.lerp(b, edge + 0.069), a.lerp(b, 0.62), a.lerp(b, 0.81), b]))
			shades.append_array(PackedColorArray([Color("281013"), tooth.darkened(0.19), tooth,
				Color("41191d"), Color("511d23"), tongue, Color("351013")]))
			if i == LIPS.size() - 1:
				continue
			for j in 6:
				var k := 7 * i + j
				faces.append_array(PackedInt32Array([k,k+1,k+7,k+1,k+8,k+7]))
		RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), faces, points, shades)

var portrait := OathRig.new()
