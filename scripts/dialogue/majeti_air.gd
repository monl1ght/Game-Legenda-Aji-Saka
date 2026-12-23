extends "res://scripts/dialogue/amanat_light.gd"
var mode:=0
const FOAM:=preload("res://assets/ui/battle/arus_balik/buih.png")

# Static spray coefficients. Do not rebuild the same trigonometric
# samples for every droplet on every frame.
var _plumes:Array[Vector4]=[]
var _spray_motion:Array[Vector3]=[]

var _spray_batch:=MultiMesh.new()
var _droplet:=GradientTexture2D.new()

func _init() -> void:
	var quad:=QuadMesh.new()
	quad.size=Vector2.ONE
	_spray_batch.transform_format=MultiMesh.TRANSFORM_2D
	_spray_batch.use_colors=true
	_spray_batch.mesh=quad
	_spray_batch.instance_count=214
	_droplet.width=32
	_droplet.height=32
	_droplet.fill=GradientTexture2D.FILL_RADIAL
	_droplet.fill_from=Vector2(.5,.5)
	_droplet.fill_to=Vector2(1.,.5)
	_droplet.gradient=Gradient.new()
	_droplet.gradient.offsets=PackedFloat32Array([0.,.46,.77,1.])
	_droplet.gradient.colors=PackedColorArray([Color.WHITE,Color.WHITE,Color(1.,1.,1.,.63),Color(1.,1.,1.,0.)])
	for i in 214:
		var seed:=float(i)*2.39996
		_plumes.append(Vector4(.48+.23*sin(seed*3.3),.62+.38*sin(seed*5.4),.68+.29*sin(seed),.6+1.8*(.5+.5*cos(seed*7.2))))
		_spray_motion.append(Vector3(91.*sin(seed),9.*cos(seed*3.),-88.+117.*cos(seed*5.)))

func _draw() -> void:
	var t:=_time
	if mode==1:
		# Foam at the point where the leading edge of the keel meets the water.
		var slam:=.55+.45*sin(t*3.12-1.1)
		# Successive, overlapping plumes peel away downwind from the cutwater.
		for j in 5:
			var v:=fposmod(t*1.28+float(j)/5.,1.)
			var plume:=sin(PI*v)
			var height:=(38.+52.*slam)*plume
			var w:=92.+128.*v
			var pos:=bow+Vector2(20.-w*.84-144.*v*v,-height+21.+11.*v)
			draw_texture_rect(FOAM,Rect2(pos,Vector2(w,height+23.)),false,Color(.86,.98,1.,plume*.55))
		var visible_drops:=0
		for i in _plumes.size():
			var pl:=_plumes[i]
			var flight:=_spray_motion[i]
			var u:=fposmod(t/float(pl.x)+float(i)*.61803,1.)
			var rise:=(48.+70.*slam)*pl.y
			var start:=bow+Vector2(flight.x,flight.y)
			var pt:=start+Vector2(flight.z*u,-rise*4.*u*(1.-u))
			if pt.x < -3. or pt.x > 1283.: continue
			var diameter:=pl.w*2.+1.15
			_spray_batch.set_instance_transform_2d(visible_drops,Transform2D(Vector2(diameter,0.),Vector2(0.,diameter),pt))
			_spray_batch.set_instance_color(visible_drops,Color(.90,.99,1.,sin(PI*u)*pl.z))
			visible_drops+=1
		_spray_batch.visible_instance_count=visible_drops
		if visible_drops>0: draw_multimesh(_spray_batch,_droplet)
		if t>6.:
			_birds(Vector2(1050.,151.),.71,6.45)
			_glitter(Vector2(1084,570),200,.62)
		_flash(Vector2(1133,247),.125+.05*slam)
	elif mode==2:
		_wind(.32)
		_flash(Vector2(884.,68.),.22+.09*cos(t*2.8))
	elif mode==3:
		_wind(.38)
		_flash(Vector2(1133,236),.145+.04*cos(t*2.1))
	elif mode==4:
		_birds(Vector2(390.,197.),.63,18.63)
		_glitter(Vector2(283,604),221,.84)
		_flash(Vector2(70,218),.18)
	elif mode==5:
		_wind(.31)
	elif mode==6:
		_glitter(Vector2(91,447),130,.36)
		_flash(Vector2(91,405),.21)
		_wind(.41)
	elif mode==7:
		for i in 41:
			var k:=float(i)*2.39996
			var u:=fposmod(t*(.24+.1*sin(k))+k,1.)
			var pt:=Vector2(640.+(-1. if i%2==0 else 1.)*(404.+210.*sin(k)+42.*sin(t*2.+k)),750.-780.*u)
			draw_circle(pt,1.35+sin(k),Color(1.,.46,.085,sin(PI*u)*.85),true,-1.,true)
