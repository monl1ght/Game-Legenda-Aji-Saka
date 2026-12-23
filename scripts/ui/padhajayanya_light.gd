extends Control
## Pamor, parallax and glass for Dora's solo. All positions use the same 1280 x 720 stage.
const SCREEN := Vector2(1280, 720)
const MID := SCREEN * 0.5
const GOLD := Color("ffb24e")
const WHITE_HOT := Color("fff4cc")
const COPPER := Color("eb642b")
const ICE := Color("99ecff")
const SMOKE := Color("261528")
const SKY := preload("res://assets/ui/battle/padhajayanya/ruang.gdshader")

const RED := Color("ff183f")
const PEARL := Color("fff6e8")
const RUBY := Color("a90e35")
const INK := Color("100819")
const SILVER := Color("e5ecff")
var glass := PackedVector2Array()
var triangles := PackedInt32Array()
var sky := ShaderMaterial.new()
var glow: Texture2D
var art: Dictionary
var clock := 0.0
var _ribbon_meshes := {}

func make_stage(textures: Dictionary, soft: Texture2D) -> void:
	art = textures
	glow = soft
	size = SCREEN
	z_index = 580
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var bg := ColorRect.new()
	bg.name = "Majeti"
	bg.show_behind_parent = true
	bg.size = SCREEN
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.shader = SKY
	sky.set_shader_parameter("abyss",art["nirwarna"])
	bg.material = sky
	add_child(bg)
	_ribbon_indices(38)
	_ribbon_indices(43)
	var rng := RandomNumberGenerator.new()
	rng.seed = 761119
	for y in 9:
		for x in 14:
			var p := Vector2((x-1)*116,(y-1)*120)
			p+=Vector2(rng.randf_range(-48,48),rng.randf_range(-49,49))
			glass.append(p)
	triangles = Geometry2D.triangulate_delaunay(glass)

func plate(key: String, cell: int, zoom: float, pan: Vector2, ruby:=0.0, shade:=0.0, realm:=0.0, speed:=0.0, veins:=0.0, bright:=1.0) -> void:
	var tex: Texture2D=art[key]
	var crop := Vector4(0,0,1,1)
	if cell>=0:
		var pad := Vector2(4,4)/tex.get_size()
		crop=Vector4((cell%2)*0.5+pad.x,floorf(cell/2.0)*0.5+pad.y,0.5-2*pad.x,0.5-2*pad.y)
	var span := Vector2.ONE/zoom
	var origin := ((Vector2.ONE-span)*0.5-pan/SCREEN/zoom).clamp(Vector2.ZERO,Vector2.ONE-span)
	sky.set_shader_parameter("plate",tex)
	sky.set_shader_parameter("crop",crop)
	sky.set_shader_parameter("camera",Vector4(origin.x,origin.y,span.x,span.y))
	sky.set_shader_parameter("sec",clock)
	sky.set_shader_parameter("ruby",ruby)
	sky.set_shader_parameter("shade",shade)
	sky.set_shader_parameter("realm",realm)
	sky.set_shader_parameter("rush",speed)
	sky.set_shader_parameter("veins",veins)
	sky.set_shader_parameter("bright",bright)
	sky.set_shader_parameter("split",0.0)
	sky.set_shader_parameter("shock",0.0)
	sky.set_shader_parameter("dawn",0.0)

func halo(at: Vector2, extent: Vector2, hue: Color, opacity: float) -> void:
	if opacity > 0.001:
		draw_texture_rect(glow, Rect2(at - extent, extent * 2.0), false, Color(hue, minf(1.0, opacity)))

func shadow(at: Vector2, width: float, alpha := 0.86) -> void:
	halo(at, Vector2(width * 1.32, width * 0.13), Color("160e20"), alpha)
	halo(at, Vector2(width, width * 0.051), Color("1e0f18"), alpha)

func flare(at: Vector2, radius: float, power: float, tint := GOLD) -> void:
	if power * radius < 1.5:
		return
	halo(at, Vector2.ONE * radius, tint, power * 0.54)
	halo(at, Vector2(radius, radius * 0.12), tint, power * 0.76)
	for i in 4:
		var dir := Vector2.from_angle(i * PI * 0.5 - 0.22)
		var tip := at + dir * radius * (0.64 if i % 2 == 0 else 0.31) * power
		var w := dir.orthogonal() * radius * 0.038 * power
		draw_primitive(PackedVector2Array([at-w, tip, at+w]), PackedColorArray([Color(WHITE_HOT, power)]), PackedVector2Array())
	halo(at, Vector2.ONE * radius * 0.29, WHITE_HOT, power)

func spray(at: Vector2, t: float, n: int, scale_factor: float, hue: Color, floor_burst := false) -> void:
	if t < 0.0 or t >= 1.2:
		return
	for i in n:
		var seed := fposmod(i * 0.61803, 1.0)
		var life := 0.34 + fposmod(i * 0.4326, 0.64)
		var age := t - fposmod(i * 0.217, 0.082)
		if age < 0.0 or age >= life:
			continue
		var angle := -PI * seed if floor_burst else TAU * seed
		var speed := (180.0 + fposmod(i * 245.18, 790.0)) * scale_factor
		var v := Vector2.from_angle(angle) * speed
		var pos := at + age * (v * (1.0 - age * 0.46) + Vector2(0, age * 317.0))
		var tail := (v * (1.0 - age * 0.92) + Vector2(0, age * 634.0)) * 0.037 * (1.0 - age)
		var fade := 1.0 - smoothstep(0.03, life, age)
		draw_line(pos, pos - tail, Color(hue, fade * 0.87), 1.2 + seed * 1.8, true)
		if i % 4 == 0:
			halo(pos, Vector2.ONE * 18.0, hue, fade * 0.68)

func dust(at: Vector2, t: float, direction: float, width: float) -> void:
	if t <= 0.0 or t > 1.25:
		return
	for i in 14:
		var p := fposmod(i * 0.38196, 1.0)
		var age := maxf(0.0, t - p * 0.21)
		var r := (16.0 + 95.0 * sqrt(age)) * (0.5 + p)
		var pos := at + Vector2(direction * width * p * (1.0 - exp(-5.0 * age)), -r * (0.16 + 0.36 * sin(i)))
		halo(pos, Vector2(r, r * 0.55), Color("ffbb78"), 0.31 * sin(PI * minf(1.0, age * 1.1)))

func shock_ring(p: Vector2, t: float, hue: Color, radius: float, squash: float) -> void:
	if t <= 0.0 or t >= 0.7:
		return
	var k := 1.0 - pow(1.0 - t / 0.7, 2.3)
	draw_set_transform(p, 0.0, Vector2(1.0, squash))
	draw_arc(Vector2.ZERO, radius * k, 0, TAU, 112, Color(hue, 0.93*(1.0-k)), 1.0+10.0*(1.0-k), true)
	draw_arc(Vector2.ZERO, radius * k * 0.921, 0, TAU, 112, Color(WHITE_HOT, 0.72*(1.0-k)), 1.8, true)
	draw_set_transform(Vector2.ZERO)


func glint(at: Vector2, length: float, a: float, angle:=0.0, hue:=WHITE_HOT) -> void:
	if a<0.002: return
	draw_set_transform(at,angle)
	halo(Vector2.ZERO,Vector2(length,14),hue,a*0.67)
	halo(Vector2.ZERO,Vector2(68,44),COPPER,a*0.91)
	for i in 4:
		var dir:=Vector2.from_angle(i*PI/2.0)
		var r:=length*(0.64 if i%2==0 else 0.126)
		draw_primitive(PackedVector2Array([dir*r,dir.orthogonal()*2.4,-dir.orthogonal()*2.4]),PackedColorArray([Color(hue,0),Color(PEARL,a),Color(PEARL,a)]),PackedVector2Array())
	draw_set_transform(Vector2.ZERO)
	halo(at,Vector2.ONE*30,WHITE_HOT,a*0.8)

func motes(count: int, speed: float, intensity:=1.0, lift:=1.0) -> void:
	for i in count:
		var z:=fposmod(i*0.618034+0.007,1.0)
		var phase:=clock*(0.9+z)+i
		var drift:=clock*(0.48+z)
		var x:=fposmod(i*535.28+speed*drift+31*sin(phase),1490.0)-92
		var y:=fposmod(127*i-125.0*drift*lift+15.0*cos(phase),824.0)-49
		var point:=Vector2(x,y)
		var hue:=GOLD if i%3==0 else RED
		var a:=intensity*(0.53+0.44*sin(2.33*phase))
		var offset:=Vector2(speed*0.033,-3.1*lift)*(0.3+z)
		draw_line(point,point+offset,Color(hue,a),0.65+2.1*z,true)
		if i%3==0:
			halo(point,Vector2.ONE*(13+13*z),hue,a*0.65)
			draw_circle(point,1.8*z,Color(PEARL,a))

# A tapered stroke with translucent edges, axial hot core and a travelling glint.
# The four strips share the same triangles for every stroke of a given length.
func _ribbon_indices(count: int) -> PackedInt32Array:
	if _ribbon_meshes.has(count):
		return _ribbon_meshes[count]
	var mesh := PackedInt32Array()
	for i in count - 1:
		for strip in 4:
			var k := i * 5 + strip
			mesh.append_array(PackedInt32Array([k, k+1, k+5, k+1, k+6, k+5]))
	_ribbon_meshes[count] = mesh
	return mesh

func ribbon(path: PackedVector2Array, width: float, hue: Color, alpha: float, highlight:=0.0) -> void:
	if alpha<0.003 or width<0.01 or path.size()<3: return
	var count:=path.size()
	var points:=PackedVector2Array()
	var colors:=PackedColorArray()
	var indices := _ribbon_indices(count)
	points.resize(count*5)
	colors.resize(count*5)
	for i in count:
		var u:=float(i)/(count-1)
		var wave:=sin(PI*u)
		var tangent:=(path[mini(i+1,count-1)]-path[maxi(0,i-1)]).normalized()
		var normal:=tangent.orthogonal()*width*(0.025+0.975*wave)
		var f:=0.5+0.5*cos(8.0*u-10.0*clock)
		var shine:=highlight*(0.4+0.6*f)
		var edge:=Color(hue,0)
		var body:=Color(hue,alpha*(0.35+0.43*wave))
		var j:=i*5
		points[j]=path[i]-normal*2.7
		points[j+1]=path[i]-normal*0.58
		points[j+2]=path[i]
		points[j+3]=path[i]+normal*0.58
		points[j+4]=path[i]+normal*2.7
		colors[j]=edge
		colors[j+1]=body
		colors[j+2]=Color(hue.lerp(PEARL,shine),alpha)
		colors[j+3]=body
		colors[j+4]=edge
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,points,colors)
	if highlight>0.02:
		draw_polyline(path,Color(PEARL,alpha*highlight*0.88),clampf(width*0.088,0.85,5.0),true)

func thread(p: Vector2, a: Vector2, b: Vector2, q: Vector2, width: float, col: Color, opacity: float,
		phase:=0.0, ripple:=0.0, head:=1.0, tail:=0.0) -> void:
	if opacity<0.004 or head-tail<0.001: return
	var path:=PackedVector2Array()
	var normal:=(q-p).normalized().orthogonal()
	for k in 38:
		var u:=lerpf(tail,head,k/37.0)
		var d:=ripple*sin(PI*u)*(sin(u*15+phase)+0.37*cos(u*33-phase))
		path.append(p.bezier_interpolate(a,b,q,u)+normal*d)
	ribbon(path,width,col,opacity,0.84)

func orbit(at: Vector2, radii: Vector2, angle: float, phase: float, hue: Color, a: float, width: float, sweep:=3.5) -> void:
	if a<0.005:return
	var path:=PackedVector2Array()
	for i in 43:
		var u:=i/42.0
		var theta:=phase-sweep*(1.0-u)
		path.append(at+(Vector2.from_angle(theta)*radii).rotated(angle))
	ribbon(path,width,hue,a,0.89)
	flare(path[-1],58.0,a,hue)

func shards(at: Vector2, t: float, count: int, alpha: float, inward:=false) -> void:
	if alpha<=0.003:return
	for i in count:
		var u:=fposmod(i*0.61803,1.0)
		var j:=fposmod(i*0.754877,1.0)
		var z:=fposmod(t*0.45+j,1.0)
		var theta:=u*TAU+0.83*t+(1.0-z)*0.77
		var radius:=lerpf(56,974,z if not inward else 1.0-z)
		var p:=at+Vector2.from_angle(theta)*Vector2(radius,radius*0.59)
		if p.x < -85 or p.x>1365 or p.y < -90 or p.y>810:continue
		var spin:=theta+t*2.8+i
		var axis:=Vector2.from_angle(spin)*(8.0+31.0*j*j+13.0*z)
		var side:=axis.orthogonal()*cos(i+4.2*t)*(0.14+0.35*u)
		var a:=alpha*sin(PI*z)
		var face:=Color("34102b").lerp(RED,0.20+0.23*cos(spin))
		var edge:=SILVER if i%3==1 else GOLD
		draw_primitive(PackedVector2Array([p+axis,p-side,p+side-axis*0.54]),PackedColorArray([Color(face,a),Color(INK,a),Color(edge,a*0.71)]),PackedVector2Array())
		draw_line(p+axis,p-side,Color(edge,a),1.35,true)
		if i%5==1:halo(p,Vector2.ONE*45,RED,0.33*a)

# The visible floor and gate become the glass. Vertices share their original UV until they separate.
func shatter(age: float, power: float) -> void:
	var center:=Vector2(544,352)
	var tex: Texture2D=art["nirwarna"]
	for i in range(0,triangles.size(),3):
		var p:=glass[triangles[i]]
		var q:=glass[triangles[i+1]]
		var r:=glass[triangles[i+2]]
		var c:=(p+q+r)/3.0
		var ray:=c-center
		var dist:=ray.length()
		var j:=fposmod(i*0.75487,1.0)
		var elapsed:=age-0.00048*dist-0.103*j
		var v:=smoothstep(0,0.99,elapsed)
		var pos:=c+ray.normalized()*(v*v*(535+510*j))+Vector2(0,203*v*v-118*v)
		var xf:=Transform2D((j-0.5)*v*4.3,Vector2(cos(v*(3.0+3*j)),1.0)*(1.0+v*0.48),0,pos).translated_local(-c)
		var strength:=power*(1.0-smoothstep(0.25,0.9,v))
		if strength<0.002:continue
		var points:=PackedVector2Array([xf*p,xf*q,xf*r])
		var tint:=Color(1.0+v,0.84+0.34*sin(v*7.0+j*3.0),0.90+0.45*v,strength)
		draw_primitive(points,PackedColorArray([tint]),PackedVector2Array([p/SCREEN,q/SCREEN,r/SCREEN]),tex)
		if elapsed<0.0:continue
		var lit:=strength*(1.0-smoothstep(0.1,0.51,elapsed))
		draw_line(points[0],points[1],Color(RED,lit),4.0,true)
		draw_line(points[0],points[1],Color(PEARL,lit),1.48,true)
		draw_line(points[1],points[2],Color(GOLD,lit*0.72),1.2,true)
		if (i%5)==0:flare(points[1],64,lit)