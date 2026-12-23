extends RefCounted
## The eye, jaws, nape and attack point are in the same space.
const EYE := Vector2(481,385)
const THROAT := Vector2(897,585)
const JAW := Vector2(673,578)
const NOSE := Vector2(51,455)
const FIRE := Color("ff2537")
const LIGHT := Color("fff3c4")
const JOINTS := 144
const BANDS := 6
const STRIDE := 2*(BANDS+1)

var shape := PackedVector2Array()
var faces := PackedInt32Array()
var bind := PackedVector2Array()
var uv := PackedVector2Array()
var bones := PackedVector2Array()
var spine := PackedVector2Array()
var skin := PackedVector2Array()
var scales := PackedVector2Array()
var tint := PackedColorArray()
var strips := PackedInt32Array()

func _init() -> void:
	const NX := 52
	const NY := 32
	for j in NY+1:
		for i in NX+1:
			var f:=Vector2(float(i)/NX,float(j)/NY)
			var p:=f*Vector2(1672,941)
			bind.append(p)
			uv.append(f)
			# The mandible hinges behind the fangs. The crown and upper jaw stay rigid.
			var chin:=smoothstep(606,718,p.y+0.23*(p.x-341))*(1.0-smoothstep(556,766,p.x))
			var mane:=smoothstep(1004,1610,p.x)*smoothstep(150,345,p.y)
			bones.append(Vector2(chin,mane))
			if i<NX and j<NY:
				var k:=j*(NX+1)+i
				faces.append_array(PackedInt32Array([k,k+1,k+NX+1,k+1,k+NX+2,k+NX+1]))
	shape.resize(bind.size())
	spine.resize(JOINTS+1)
	skin.resize(JOINTS*STRIDE)
	scales.resize(JOINTS*STRIDE)
	tint.resize(JOINTS*STRIDE)
	# Start at the tail. Six rows across the scales keep the inside of a turn smooth.
	for j in JOINTS:
		for row in BANDS:
			var k:=(JOINTS-1-j)*STRIDE+2*row
			strips.append_array(PackedInt32Array([k,k+1,k+2,k+2,k+1,k+3]))

func _jaw(c: CanvasItem, tex: Texture2D, xf: Transform2D, t: float, open: float, ink: Color) -> void:
	var turn:=(1.0-open)*0.31
	var joint:=Transform2D(turn,JAW-JAW.rotated(turn))
	for i in shape.size():
		var p:=bind[i]
		var w:=bones[i]
		var q:=p+(joint*p-p)*w.x
		if w.y>0:
			var wave:=t*11.2-p.x*0.009+p.y*0.007
			q+=Vector2(15.0*cos(wave),46.0*sin(wave))*w.y
		shape[i]=q
	c.draw_set_transform_matrix(xf)
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),faces,shape,PackedColorArray([ink]),uv,
		PackedInt32Array(),PackedFloat32Array(),tex.get_rid())
	c.draw_set_transform(Vector2.ZERO)

func _body(c: CanvasItem, tex: Texture2D, width: float, a: float, t: float) -> void:
	var prev:=Vector2.ZERO
	var arc:=0.0
	var normal:=Vector2.ZERO
	for i in JOINTS+1:
		var u:=float(i)/JOINTS
		var delta:=spine[mini(i+1,JOINTS)]-spine[maxi(i-1,0)]
		var radial:=width*.145*(1.-smoothstep(.29,1.,u)*.982)*(1.+.031*sin(11*t-29*u))
		var pt:=spine[i]
		# Inner edge must stay inside the local radius of curvature even during takeoff.
		if i>0 and i<JOINTS:
			var a0:=pt-spine[i-1]
			var a1:=spine[i+1]-pt
			var bend:=(a1.normalized()-a0.normalized()).length()
			var limit:=.35*(a0.length()+a1.length())/maxf(.001,bend)
			radial=minf(radial,limit)
		var axis:=-delta.normalized().orthogonal()*radial
		if i>0:
			var d:=(pt-prev).length()
			var v:=d/maxf(6.,3.3*(normal.length()+radial))
			var ix:=(i-1)*STRIDE
			var hi:=minf(.99999,arc+v)
			var lit:=.79+.105*cos(t*6-34*u)-.38*u
			var col:=Color(lit+.13,lit,lit,a*(1.-smoothstep(.89,1.,u)))
			for row in BANDS+1:
				var f:=float(row)/BANDS
				var h:=f*2.-1.
				var j:=ix+row*2
				skin[j]=prev+normal*h
				skin[j+1]=pt+axis*h
				scales[j]=Vector2(arc,.058+.853*f)
				scales[j+1]=Vector2(hi,.058+.853*f)
				tint[j]=col
				tint[j+1]=col
			arc=0.0 if hi>=.99999 else hi
		normal=axis
		prev=pt
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),strips,skin,tint,scales,
		PackedInt32Array(),PackedFloat32Array(),tex.get_rid())

func draw(c: Control, eye: Vector2, width: float, angle: float, t: float, opening: float, alpha: float, diving: bool) -> Vector2:
	var xf:=Transform2D(angle,Vector2.ONE*(width/1672.0),0,eye).translated_local(-EYE)
	var snout:=xf*NOSE
	if alpha<=0.002:return snout
	var neck:=xf*THROAT
	var size:=width/810.0
	for i in JOINTS+1:
		var u:=float(i)/JOINTS
		var phase:=5.3*t-u*10.8
		var p:Vector2
		if diving:
			p=neck+Vector2(2214*u,-280*u+115*sin(phase)*smoothstep(0,.19,u)).rotated(angle*.47)
		else:
			# Join the nape to a half-ellipse with matching horizontal tangents.
			var hub:=Vector2(maxf(neck.x+252,916+24*sin(t*3.3)),393+16*cos(t*3.7))
			var radius:=Vector2(222+9*sin(t*3.9),212)
			var high:=hub-Vector2(0,radius.y)
			var low:=hub+Vector2(0,radius.y)
			var curl:=Vector2(177+34*sin(t*3.6),479+25*cos(t*4.2))
			if i<36:
				var f:=float(i)/36.
				var reach:=high.x-neck.x
				p=neck.bezier_interpolate(neck+Vector2(.35*reach,.59*(high.y-neck.y)),
					high-Vector2(.38*reach,0),high,f)
			elif i<=84:
				var theta:=PI*((i-36)/48.-.5)
				p=hub+Vector2.from_angle(theta)*radius
			elif i<124:
				var f:=(i-84)/40.
				p=low.bezier_interpolate(low-Vector2(325,0),curl+Vector2(0,246),curl,f)
			else:
				var f:=(i-124)/20.
				p=curl.bezier_interpolate(curl-Vector2(0,169),Vector2(397,325)+Vector2(17,26)*sin(phase),Vector2(551,495),f)
			p=neck+(p-neck)*minf(1.,size*1.38)
		spine[i]=p
	_body(c,c.art["sisik"],width,alpha,t)
	_jaw(c,c.art["naga"],xf,t,opening,Color(1,1,1,alpha))
	c.glint(eye,0.39*width,alpha*(.72+.23*cos(10*t)),angle-.13,FIRE)
	c.flare(eye,71*size,alpha,LIGHT)
	c.halo(xf*Vector2(381,613),Vector2(133,94)*size,FIRE,opening*alpha*0.76)
	return snout
