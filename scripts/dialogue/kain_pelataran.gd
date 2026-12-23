extends Node2D
## In plate pixels. The strip, the fists, and the king share the same mesh at x=700.
## All motion is evaluated from film time so a seek does not restart the pull.
const SIZE := Vector2(1672,941)
const SCALE := .358
const FOOT := Vector2(1333,778)
const N := 44
const M := 24
const JOIN := 700.
var ink: Texture2D
var light: Texture2D
var time := 0.
var effort := 0.
var recoil := 0.
var heel := 0.
var points := PackedVector2Array()
var uv := PackedVector2Array()
var colors := PackedColorArray()
var ids := PackedInt32Array()

func _ready() -> void:
	hide()
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	for j in M+1:
		for i in N+1:
			var x := i*JOIN/18. if i<=18 else JOIN+(SIZE.x-JOIN)*(i-18)/(N-18.)
			var v := j/float(M)
			uv.append(Vector2(x/SIZE.x,v))
			var gold := (1.-smoothstep(.10,.94,v))
			var warmth := Color(1.15,.996,.86).lerp(Color(.72,.66,.77),v)
			if x<JOIN:
				warmth=Color(1.08,.99,.86).lerp(warmth,x/JOIN)
			colors.append(Color(warmth.r+.055*gold,warmth.g,warmth.b,smoothstep(0.,105.,x)))
			if i>0 and j>0:
				var k := j*(N+1)+i
				ids.append_array(PackedInt32Array([k-N-2,k-N-1,k,k-N-2,k,k-1]))
	points.resize(uv.size())

func stage(plate: Sprite2D, cel: Texture2D, shade: Texture2D, t: float) -> void:
	ink=cel
	light=shade
	transform=plate.transform
	time=t
	if t<40.:
		effort=-.48+.95*smoothstep(33.18,33.99,t)-.97*smoothstep(34.18,35.1,t)+1.28*smoothstep(35.15,35.94,t)-.49*smoothstep(36.03,36.83,t)+.28*smoothstep(37.07,37.8,t)
		recoil=0.
		heel=0.
	else:
		effort=.57-.71*smoothstep(48.79,49.69,t)+.94*smoothstep(49.71,50.17,t)
		recoil=smoothstep(50.15,50.39,t)
		heel=smoothstep(49.85,50.47,t)
	show()
	queue_redraw()

func _body(x: float,y: float) -> Vector2:
	var p := FOOT+(Vector2(x,y)-Vector2(1240,923))*SCALE
	var spine := 1.-smoothstep(284.,895.,y)
	var arm := (1.-smoothstep(811.,1093.,x))*(1.-smoothstep(426.,606.,y))
	var loose := smoothstep(1214.,1550.,x)*(1.-smoothstep(664.,839.,y))
	var boot := smoothstep(906.,1030.,x)*smoothstep(654.,876.,y)
	var knee := (1.-smoothstep(921.,1079.,x))*maxf(0.,1.-absf(y-628.)/225.)
	var sway := sin(4.2*time-x*.013)+.41*sin(6.1*time-x*.021)
	p.x+=spine*(effort*22.-recoil*27.)+arm*(effort*19.-recoil*17.)+knee*effort*6.
	p.y+=spine*(5.-effort*5.+recoil*12.)+arm*(-effort*10.+recoil*8.)
	p.y+=loose*(sway*6.3-4.*effort)+8.*(1.-smoothstep(870.,1110.,x))*smoothstep(640.,919.,y)
	p+=Vector2(39.*heel,-10.*sin(PI*heel))*boot
	return p

# Drape over stone, then tension up into the continuous painted grip.
func line_at(u: float) -> Vector2:
	var end := _body(JOIN,301.)
	var sag := 34.-effort*20.-recoil*24.
	var p := Vector2(627,656).bezier_interpolate(Vector2(806,762),Vector2(end.x-172,end.y+sag),end,u)
	p.y+=sin(PI*u)*(sag*.42+4.*sin(11.*u-4.*time))*smoothstep(.12,.56,u)+7.*sin(PI*minf(u/.47,1.))
	return p

func _shadow(p: Vector2, size: Vector2, alpha: float) -> void:
	draw_texture_rect(light,Rect2(p-size,size*2.),false,Color(.055,.012,.033,alpha))

func _draw() -> void:
	if not visible or not ink: return
	_shadow(Vector2(1219,795),Vector2(184,32),.66)
	for x in [760.,1164.]:
		var toe := _body(x,919.)
		_shadow(Vector2(toe.x,786. if x<900. else 778.),Vector2(51,11),.96)
	for i in 29:
		var u := i/28.
		_shadow(Vector2(695.+u*452.,700.+u*80.),Vector2(45.,14.+21.*u),.35*(1.-u))
	for i in N+1:
		var x := uv[i].x*SIZE.x
		var u := minf(x/JOIN,1.)
		var at := line_at(u)
		var mid := 316.-15.*u
		var fold := .336+.022*smoothstep(0.,.92,u)
		for j in M+1:
			var k := j*(N+1)+i
			var y := uv[k].y*SIZE.y
			if i<18:
				points[k]=at+Vector2(0,(y-mid)*fold)
			else:
				points[k]=_body(x,y)
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),ids,points,colors,uv,PackedInt32Array(),PackedFloat32Array(),ink.get_rid())
