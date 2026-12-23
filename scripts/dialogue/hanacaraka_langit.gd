extends Node2D
## The two couriers travel together. The dragon follows a continuous spine,
## with a tapered train of scales. Their wake draws the roots on the sea.
const MARLIN = "res://assets/ui/battle/arus_balik/marlin.png"
const HEAD = "res://assets/ui/battle/padhajayanya/naga.png"
const SCALES = "res://assets/ui/battle/padhajayanya/sisik.png"
const FOAM := Color("61e5ff")
const EMBER := Color("ff9950")
const GOLD := Color("ffe59c")
var plates: RefCounted
var t := 0.
var lamp: Texture2D
var body := ArrayMesh.new()
var fins := ArrayMesh.new()

static func add_paths(start: float, end: float, paths: Array[String]) -> void:
	if start < 242.4 and end > 220.0:
		paths.append_array([MARLIN, HEAD, SCALES])

func pose(seconds: float, halo: Texture2D) -> void:
	t = seconds
	lamp = halo
	visible = (t>199. and t<214.) or (t>220. and t<242.4)
	if visible:
		queue_redraw()

func _fade(a: float,b: float,f: float) -> float:
	return smoothstep(a,a+f,t)*(1.-smoothstep(b-f,b,t))

func _glow(p: Vector2,r: Vector2,color: Color) -> void:
	draw_texture_rect(lamp,Rect2(p-r,2.*r),false,color)

func _line(points: PackedVector2Array,c: Color,power: float,width: float) -> void:
	draw_polyline(points,Color(c,power*.085),width*10.,true)
	draw_polyline(points,Color(c,power*.22),width*3.4,true)
	draw_polyline(points,Color(c.lightened(.36),power*.89),width,true)

func _ribbons() -> void:
	var a := _fade(199.36,213.95,1.48)
	var time := t-200.
	for sign_dir in [-1.,1.]:
		var c := FOAM if sign_dir<0 else EMBER
		var points := PackedVector2Array()
		for i in 100:
			var u := i/99.
			var start := Vector2(639.+110.*sign_dir,415.)
			var x: float = 640.+sign_dir*(220.+370.*u)*(1.-smoothstep(208.,213.,t)*.84)
			var y := 435.-u*325.+86.*sin(u*6.+time*1.38)*u
			var p := start.lerp(Vector2(x,y),smoothstep(.0,1.,u))
			p.x += 150.*sin(u*5.6-time*1.43)*u
			p.y += 79.*cos(time*1.17+u*2.4)*u
			points.append(p)
			if i%3==0:
				_glow(p,Vector2(36,31),Color(c,a*.12))
		_line(points,c,a*.73,1.45)
		for i in 76:
			var u := fposmod(i*.317+t*.28,1.)
			var p := points[int(u*99.)]+Vector2.from_angle(i*3.87+t)*sin(PI*u)*(5.+i%42)
			_glow(p,Vector2.ONE*(2.+i%5),Color(c,a*sin(u*PI)*.77))

func _flight(at: float) -> float:
	return clampf((at-226.1)/4.96,0.,1.)

func _course(at: float,fish: bool,high: bool=false) -> Vector2:
	if high:
		var v := (at-226.1)/4.96
		var lift := _flight(at)
		var side := (1. if fish else -1.)*(1.-pow(lift,2.))
		var x := -247.+v*1420.+64.*sin(PI*lift)
		var y := 512.-343.*lift+47.*sin(v*TAU+.4)*sin(PI*lift)
		return Vector2(x+side*73.,y+side*(136.+34.*sin(v*8.)))
	var u := at-221.6
	var x := -522.+u*465.+(94. if fish else -32.)
	if fish:
		var crest := exp(-pow((at-223.92)/.84,2.))
		return Vector2(x,532.-73.*crest+17.*sin(4.3*u+.8))
	return Vector2(x,184.-u*7.+29.*cos(.76*u*2.27+.47)+7.*sin(3.*u))

func _scale_at(at: float,high: bool) -> float:
	if high:
		return lerpf(.79,.075,smoothstep(226.68,231.04,at))
	return .71+.38*smoothstep(221.55,224.64,at)

func _heading(at: float,high: bool) -> float:
	var dir := _course(at+.06,true,high)-_course(at-.06,true,high)
	return dir.angle()*(.47 if high else .53)+.105

# The grid never changes topology. Only the vertices and caustic colours
# travel with the fish. Keep the original UVs and triangle winding on replay.
const NX := 44
const NY := 10
var fin_uv := PackedVector2Array()
var fin_indices := PackedInt32Array()

func _init() -> void:
	fin_uv.resize((NX+1)*(NY+1))
	for j in NY+1:
		for i in NX+1:
			var k := j*(NX+1)+i
			fin_uv[k]=Vector2(i/float(NX),j/float(NY))
			if i<NX and j<NY:
				fin_indices.append_array(PackedInt32Array([k,k+1,k+NX+1,k+1,k+NX+2,k+NX+1]))

# The fin, spine and underside share the same wave at each longitudinal
# station. Compute its phase once per column, including for the spray origin.
class FinSection:
	var center_x: float
	var axis: float
	var tail: float
	var dorsal_in: float
	var dorsal_out: float
	var shift: float
	var twist: float
	var lift: float
	var swell: float
	var fin_x: float
	var fin_y: float

	func sample(u: float,at: float) -> void:
		var phase := (at-222.)*7.45+u*6.4
		center_x=(u-.5)*596.
		axis=.763-.425*smoothstep(.29,.716,u)
		tail=1.-smoothstep(.0,.74,u)
		dorsal_in=smoothstep(.07,.42,u)
		dorsal_out=1.-smoothstep(.61,.78,u)
		shift=8.*cos(phase*2.)
		twist=cos(phase)
		lift=49.*(sin(phase)*tail)
		swell=tail*7.*sin(phase*2.+.3)
		fin_x=cos(phase-1.1)
		fin_y=17.+21.*sin(phase-.54)

	func point(v: float) -> Vector2:
		var fin := maxf(0.,axis-v-.115)*dorsal_in*dorsal_out
		var x := center_x+tail*(shift-38.*(v-axis)*twist)
		var y := (v-.5)*335.+lift+swell
		return Vector2(x+fin*28.*fin_x,y+fin*fin_y)

var section := FinSection.new()

func _station(u: float,v: float,at: float) -> Vector2:
	section.sample(u,at)
	return section.point(v)

func _marlin(at: float,high: bool,a: float) -> void:
	var size := _scale_at(at,high)
	var p := _course(at,true,high)
	var angle := _heading(at,high)
	var verts := PackedVector2Array()
	var cols := PackedColorArray()
	verts.resize(fin_uv.size())
	cols.resize(fin_uv.size())
	for i in NX+1:
		var u := i/float(NX)
		section.sample(u,at)
		for j in NY+1:
			var v := j/float(NY)
			var k := j*(NX+1)+i
			verts[k]=section.point(v)
			var caustic := pow(.5+.5*cos((u+.31*v)*22.+at*8.),5.)
			cols[k]=Color(1.,1.+.21*caustic,1.+.32*caustic)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = verts
	data[Mesh.ARRAY_TEX_UV] = fin_uv
	data[Mesh.ARRAY_COLOR] = cols
	data[Mesh.ARRAY_INDEX] = fin_indices
	fins.clear_surfaces()
	fins.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	draw_set_transform(p,angle,Vector2.ONE*size)
	draw_mesh(fins,plates.texture(MARLIN),Transform2D.IDENTITY,Color(1,1,1,a))
	draw_set_transform(Vector2.ZERO)
	var eye := p+_station(.748,.341,at).rotated(angle)*size
	_glow(eye,Vector2(17,5)*size,Color(GOLD,a*.53))

func _tail(at: float,high: bool) -> Vector2:
	return _course(at,true,high)+_station(.128,.735,at).rotated(_heading(at,high))*_scale_at(at,high)

func _spray(high: bool,a: float) -> void:
	var scale_factor := _scale_at(t,high)
	var from := _tail(t,high)
	var cyan := Color("b7faff")
	for k in 4:
		var stream := PackedVector2Array()
		for i in 36:
			var age := i/35.*(.36+.046*k)
			var pt := _tail(t-age,high)
			pt.y += scale_factor*age*(-210.+86.*k+615.*age+34.*sin(t*11.+k))
			stream.append(pt)
		_line(stream,cyan,a*(.56-k*.09),maxf(.39,(2.4-k*.39)*scale_factor))
	for i in 124:
		var f := fposmod(t*(1.21+.021*(i%18))+i*.618,1.)
		var age := f*.77
		var v := Vector2(-113.+123.*sin(i*34.63),-293.+214.*cos(i*84.11))
		var pt := _tail(t-age,high)+(v*age+Vector2(0.,688.*age*age))*scale_factor
		var r := (1.-f)*scale_factor*(1.1+.35*(i%8))
		var b := a*(1.-f)
		var axis := (v+Vector2(0.,1376.*age)).normalized()
		draw_line(pt-axis*r,pt+axis*r,Color(cyan,.78*b),maxf(.55,r*.76),true)
		_glow(pt,Vector2.ONE*r*3.5,Color(FOAM,.39*b))
	if high:
		return
	# A horizontal bow wave spreads out after the tail has already left.
	for i in 21:
		var age := t-(222.75+.135*i)
		if age<=0. or age>1.65:
			continue
		var hit := _tail(t-age,false)
		var depth := clampf((hit.y-402.)/160.,0.,1.)
		var surface := Vector2(hit.x,591.+12.*sin(i*1.4))
		var b := a*depth*(1.-age/1.65)
		_glow(surface,Vector2(111.,6.)*(1.+age),Color(FOAM,.48*b))
		draw_set_transform(surface,0.,Vector2(1.,.14))
		draw_arc(Vector2.ZERO,19.+138.*age,.15,2.97,37,Color(FOAM,b*.72),2.9,true)
		draw_arc(Vector2.ZERO,9.+104.*age,3.42,5.95,37,Color(cyan,b*.51),2.2,true)
		draw_set_transform(Vector2.ZERO)
		for k in 13:
			var offset := Vector2((k-6)*19.*age,age*(575.*age-132.-(k*397%194)))
			if offset.y<0.:
				var drop := surface+offset
				_glow(drop,Vector2(4,9),Color(cyan,.71*b))
				draw_circle(drop,1.5,Color(.86,1.,1.,b))
				draw_line(drop,drop+Vector2((k-6)*.5,age*19.-6.),Color(cyan,b*.65),1.7,true)
	_glow(Vector2(from.x,584),Vector2(178,21),Color(FOAM,.29*a))


func _dragon(at: float,scale_factor: float,a: float,high: bool) -> void:
	var nose := _course(at,false,high)
	# A single strip with shared edges, even where the tail changes direction.
	var step := 13.*scale_factor
	var spine := PackedVector2Array([nose])
	for i in range(1,71):
		var p := nose-Vector2(step*i,0)
		p.y += sin(i*.126-at*3.36)*minf(1.,i*.078)*78.*scale_factor
		p.y += (3.8 if high else 1.44)*i*scale_factor
		spine.append(p)
	var points := PackedVector2Array()
	var coords := PackedVector2Array()
	for i in range(6,70):
		var p := spine[i]
		var radius := (1.-i/72.)*86.*scale_factor
		var normal := (spine[i-1]-spine[i+1]).normalized().orthogonal()
		points.append(p+normal*radius)
		points.append(p-normal*radius)
		coords.append(Vector2((i-6)/63.,0))
		coords.append(Vector2((i-6)/63.,1))
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = points
	data[Mesh.ARRAY_TEX_UV] = coords
	body.clear_surfaces()
	body.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP,data)
	draw_mesh(body,plates.texture(SCALES),Transform2D.IDENTITY,Color(1,1,1,a))
	draw_set_transform(nose,-.26 if high else -.135,Vector2(-1,1)*scale_factor)
	draw_texture_rect(plates.texture(HEAD),Rect2(-199,-101,398,224),false,Color(1,1,1,a))
	draw_set_transform(Vector2.ZERO)
	_glow(nose+Vector2(81,-32)*scale_factor,Vector2(81,14),Color(EMBER,.55*a))

func _pass() -> void:
	var high := t>=226.10
	var a := _fade(226.1,231.51,.51) if high else _fade(221.34,226.10,.43)
	for fish in [false,true]:
		var c := FOAM if fish else EMBER
		var size := _scale_at(t,high)
		var path := PackedVector2Array()
		path.resize(86)
		for i in 86:
			path[i]=_course(t-(i/85.)*2.14,fish,high)
		for k in 3:
			var points := path.duplicate()
			for i in 86:
				var u := i/85.
				points[i].y += sin(u*11.+k*1.4+t*2.2)*u*73.*size
			_line(points,c,a*(.53-k*.12),1.3+k*.35)
		for i in 165:
			var u := fposmod(i*.217+t*.97,1.)
			var q := _course(t-u*1.7,fish,high)
			var angle := float(i)*21.56
			q += Vector2.from_angle(angle)*sqrt(u)*(.5+i%119)*size
			var r := (1.-u)*float(3+i%8)
			_glow(q,Vector2(r*2.,r),Color(c,(1.-u)*a))
		if fish:
			_marlin(t,high,a)
			_spray(high,a)
		else:
			_dragon(t,size*(.96 if high else .87),a,high)
	if high:
		var star := Vector2(1174.,171.)
		var pulse := _fade(229.,231.55,.86)
		_glow(star,Vector2(262,82),Color(GOLD,.48*pulse))
		_glow(star,Vector2(552,3),Color(GOLD,.75*pulse))

func _roots() -> void:
	var power := _fade(230.67,241.85,1.8)
	var u := smoothstep(231.23,236.94,t)
	for k in 8:
		var c := FOAM if k%2==0 else EMBER
		var theta := k*PI*.25+t*1.63
		var path := PackedVector2Array()
		for i in 80:
			var fraction := i/79.
			var f := u*fraction
			var angle := theta-f*5.1
			var radius := 24.+pow(f,2.)*501.
			var target := Vector2(640.+cos(angle)*radius,547.-f*421.+sin(angle)*radius*.21)
			path.append(target)
			if i%4==0:
				_glow(target,Vector2.ONE*24,Color(c,.084*power))
		if u>.002:
			_line(path,c,power*(1.-smoothstep(235.,238.9,t))*.8,1.27)
		_glow(path[-1],Vector2(42,24),Color(c,power*.76))
	for i in 278:
		var f := fposmod(i*.1791+t*(.056+.011*(i%8)),1.)
		var phase := float(i)*2.11
		var spread := 61.+pow(f,.60)*657.
		var p := Vector2(640.+sin(phase+.57*t+f*1.81)*spread,564.-f*574.+18.*cos(phase+f*9.))
		var r := float(2+i%6)
		var opacity := power*sin(f*PI)*(.62+.37*sin(t*2.67+i))
		_glow(p,Vector2(r,r),Color(GOLD,opacity))
		if i%13==0:
			_glow(p,Vector2(1.05,r*3.),Color(GOLD,opacity))
			_glow(p,Vector2(r*2.,1.1),Color(GOLD,opacity))

func _draw() -> void:
	if t<214.:
		_ribbons()
	elif t>=221.34:
		if t<231.51:
			_pass()
		if t>226.1 and t<232.:
			for i in 104:
				var theta := i*9.129
				var f := fposmod(i*.37+.29*t,1.)
				var p := Vector2(1174,171)+Vector2(-1.,.4).rotated(sin(theta)*.77)*f*1470.
				var a := _fade(226.1,232.,.68)*sin(f*PI)
				_glow(p,Vector2(9,2.1),Color(GOLD if i%2 else FOAM,a*.65))
		if t>230.67:
			_roots()

