extends Node2D
## Separate passes keep the cast shadow below the actors and impact debris over the bite.
const GOLD:=Color("ffb647")
const HOT:=Color("fff4bf")
const RED:=Color("ff163d")
const VIOLET:=Color("cd79ff")
const ICE:=Color("75f6ff")
const CENTER:=Vector2(640,360)
var shot
var glow: Texture2D
var latin: Font
var java: Font
var front: bool
var t: float

func setup(c,tex:Texture2D,font:Font,glyph:Font,foreground:bool) -> void:
	shot=c
	glow=tex
	latin=font
	java=glyph
	front=foreground

func _light(p:Vector2,w:float,h:float,c:Color,a:float) -> void:
	if a>.002: draw_texture_rect(glow,Rect2(p-Vector2(w,h)*.5,Vector2(w,h)),false,Color(c,a))

func _gleam(p:Vector2,r:float,c:Color,a:float) -> void:
	_light(p,2.*r,2.*r,c,a*.65)
	_light(p,4.5*r,.09*r,c,a)
	_light(p,.42*r,.36*r,HOT,a)
	_light(p,2.2*r,2.,HOT,a)

func _ring(p:Vector2,r:float,aspect:float,col:Color,a:float,angle:=0.) -> void:
	if a<=0. or r<1.: return
	draw_set_transform(p,angle,Vector2(1.,aspect))
	for i in 3:
		draw_arc(Vector2.ZERO,r,0.,TAU,112,Color(col,a*[.08,.25,.92][i]),[17.,6.,1.7][i],true)
	draw_set_transform(Vector2.ZERO)

func _bolt(p:Vector2,dest:Vector2,seed_angle:float,col:Color,a:float) -> void:
	var points:=PackedVector2Array()
	var normal:=(dest-p).normalized().orthogonal()
	for k in 21:
		var u:=k*.05
		var wave:=sin(PI*u)*(sin(k*4.7+seed_angle+14.*t)*10.+cos(k*1.3+seed_angle+t*17.)*15.)
		points.append(p.lerp(dest,u)+wave*normal)
	draw_polyline(points,Color(col,a*.23),7.,true)
	draw_polyline(points,Color(col,a),2.,true)
	draw_polyline(points,Color(HOT,.8*a),.76,true)

func _spray(p:Vector2,age:float,force:float,col:Color,alpha:=1.) -> void:
	if age<0. or age>1.75: return
	for i in 106:
		var s:=fposmod(sin(37.31*i+3.1)*415.3,1.)
		var q:=age-fposmod(i*.143,.12)
		var opacity:=alpha*(1.-smoothstep(.26,.55+1.2*s,q))
		if q<0. or opacity<.002: continue
		var dir:=Vector2.from_angle(i*2.401)
		var pos:=p+dir*force*(.23+s)*(1.-exp(-3.6*q))+Vector2(0,370.*q*q-147.*q)
		if i%4==0:
			draw_set_transform(pos,i+q*6.,Vector2.ONE*(.36+s))
			draw_colored_polygon(PackedVector2Array([Vector2(-10,-3),Vector2(5,-7),Vector2(9,2),Vector2(2,6)]),Color(.095,.025,.043,opacity))
			draw_line(Vector2(-10,-3),Vector2(5,-7),Color(GOLD,opacity),1.4,true)
			draw_set_transform(Vector2.ZERO)
		else:
			var tail:=pos-dir*(4.+38.*exp(-6.*q))
			draw_line(tail,pos,Color(col if i%3 else HOT,opacity),1.+s*1.8,true)
			if i%5==0: _light(pos,28.,26.,col,opacity*.7)

func _title() -> void:
	var show_title:float=shot.window(13.08,13.43,14.59,14.91)
	if show_title<=0.: return
	var x:=338.-185.*pow(1.-smoothstep(13.08,13.51,t),3.)-510.*smoothstep(14.66,14.93,t)
	_light(Vector2(x,339.),1430.,810.,Color("10020e"),show_title)
	var c:=Vector2(x,333)
	for i in [-1,1]:
		var end:=c+Vector2(i*285*show_title,0.)
		draw_line(c,end,Color(GOLD,show_title),1.35,true)
		_gleam(end,34.,GOLD,show_title)
	for i in 2:
		var font:=java if i==0 else latin
		var label:String=shot.JAVA if i==0 else shot.TITLE
		var size:=44 if i==0 else 62
		var pos:=c+Vector2(-334,-52 if i==0 else 77)
		draw_string_outline(font,pos,label,HORIZONTAL_ALIGNMENT_CENTER,668,size,9,Color(.067,.006,.026,.96*show_title))
		draw_string(font,pos,label,HORIZONTAL_ALIGNMENT_CENTER,668,size,Color(GOLD if i==0 else HOT,show_title))

func _background() -> void:
	var shade:float=.36*shot.window(0.,1.34,3.93,4.25)+.38*shot.window(6.93,8.55,11.8,13.10)+.44*shot.window(15.86,16.37,18.39,19.82)
	if shade>0.: draw_rect(Rect2(0,0,1280,720),Color(.062,.002,.054,shade))
	if shot.speaker.visible:
		var base:Vector2=shot.speaker.position+shot.speaker.scale*Vector2(.50,.947)
		var width:float=shot.speaker.scale.x
		var intensity:float=(1.-shot.change)*smoothstep(0.,1.32,t)
		_light(base,width*.94,width*.071,Color.BLACK,.89*intensity)
		_light(base,width*.69,width*.11,RED,.42*intensity)
		_light(base-Vector2(.08,.23)*width,width,width*.83,RED,.46*intensity)
	if shot.beast.visible:
		var ground:Vector2=shot.claw
		var extent:Vector2=shot.beast.scale
		var weight:float=smoothstep(.42,.69,shot.change)*shot.beast.modulate.a
		var palm:=ground+Vector2(.091*extent.x,0.)
		_light(palm,extent.x*.94,extent.y*.164,Color.BLACK,.93*weight)
		_light(palm,extent.x*.63,extent.y*.105,RED,.43*weight)
		# Contact shadows sit directly underneath each ivory point.
		for uv in [Vector2(.367,.981),Vector2(.49,.995),Vector2(.647,.986),Vector2(.805,.981)]:
			var tip:Vector2=shot.beast.position+uv*extent
			_light(tip,extent.x*.145,extent.y*.048,Color.BLACK,weight)
			_light(tip,extent.x*.075,extent.y*.012,GOLD,weight*(.33+.5*shot.slam_power))
		_light(Vector2(654,331),1100,1090,RED,.29*weight)
		if t>=4.9 and t<6.85:
			var cracks:float=1.-smoothstep(5.22,6.85,t)
			for i in 13:
				var prev:=ground
				for k in 12:
					var q:=Vector2.from_angle(i*2.4+.045*sin(k*7.+i))
					var cur:=ground+q*Vector2(57,10)*k*smoothstep(4.9,5.14,t)
					draw_line(prev,cur,Color(RED,.42*cracks),5.,true)
					draw_line(prev,cur,Color(GOLD,.68*cracks),1.3,true)
					prev=cur
	if shot.mask.visible:
		var p:Vector2=shot.mask.position+shot.mask.scale*.5
		var size:float=shot.mask.scale.x*.48
		var opacity:float=shot.mask.modulate.a
		for i in 2:
			_ring(p,size+i*21.,1.,GOLD,.37*opacity)
		for i in 64:
			var v:=Vector2.from_angle(TAU*i/64.+t*.12)
			draw_line(p+v*(size+4.),p+v*(size+(42. if i%4==0 else 15.)),Color(GOLD,.63*opacity),2.,true)

func _wind() -> void:
	var end:float=shot.window(0.,.53,18.55,19.94)
	var speed:float=shot.window(14.37,15.43,16.88,17.18)
	var distance:=clampf(t-14.87,0.,2.24)*1180.
	for i in 96:
		var u:=fposmod(.75488*i,1.)
		var p:=Vector2(fposmod(317.*i-(67.+101.*u)*t-distance,1370.)-40.,fposmod(i*113.-(22.+29.*u)*t+18.*sin(t+i),738.))
		var a:=end*(.42+.34*sin(i+t*3.))
		if shot.speaker.visible and p.x<570.: a*=.09
		var col:=RED if i%3==0 else GOLD
		draw_line(p,p+Vector2(4.+speed*(78.+142.*u),2.8-4.*u),Color(col,a),1.+u,true)
		if i%5==0: _light(p,22,18,col,a*.85)

func _power() -> void:
	var a:float=shot.currents
	var p:Vector2=shot.origin
	if a>.0:
		for j in 6:
			var path:=PackedVector2Array()
			for k in 57:
				var u:=k/56.
				var angle:=j*1.0472+u*2.86-t*3.15
				path.append(p+Vector2.from_angle(angle)*Vector2(1.,.65+.23*cos(j*3.))*lerpf(27.,720.,u*u))
			var col:=RED if j%2==0 else GOLD
			draw_polyline(path,Color(col,.14*a),8.,true)
			draw_polyline(path,Color(col,.82*a),1.6,true)
			var tip:=path[roundi(56.*(1.-fposmod(.94*t+j*.18,1.)))]
			_gleam(tip,20.,col,a)
			if j%2: _bolt(p,p+Vector2.from_angle(j*2.+t*2.)*234.,j,VIOLET,a*.81)
		_gleam(p,183.*a,GOLD,a)
	if shot.beast.visible:
		var fire:float=shot.window(7.41,8.23,12.05,12.53)
		_light(p,202.,128.,RED,fire*(.23+.53*shot.speech_power))
		_light(p,65.,45.,GOLD,fire*shot.speech_power*.71)
		_gleam(shot.eye,86.,RED,shot.beast.modulate.a*smoothstep(.21,.56,shot.change))
	if shot.beam.visible:
		var flight:float=shot.window(15.03,15.36,17.11,17.36)
		for i in 4:
			var at:Vector2=shot.jaw+Vector2(324,(-1 if i%2 else 1)*(101+i*16))
			_bolt(at,Vector2(1360,at.y+70.*sin(t*5.+i)),i,VIOLET if i<2 else RED,.72*flight)
		var glint:Vector2=shot.projectile.position+shot.projectile.scale*Vector2(.249,.345)
		_gleam(glint,125.,GOLD,flight)

func _impact() -> void:
	var age:float=t-shot.HIT
	var p:Vector2=shot.contact
	var guard:bool=shot.shield>0
	var blocked:bool=shot.struck and shot.loss==0
	var col:=ICE if blocked else RED
	if guard:
		var until:=.56 if blocked else .055
		var alpha:float=shot.window(16.44,16.94,shot.HIT+until,shot.HIT+until+.22)
		var center:=p-Vector2(165,0)
		_ring(center,178.,1.21,ICE,alpha*.91)
		_ring(center,165.,1.21,ICE,alpha*.51)
		_light(p,190,435,ICE,alpha*.5)
		if not blocked and age>0.: _spray(p,age,243.,ICE)
	if age<0.: return
	var kick:=age-.08
	var blaze:=1.-smoothstep(.08,.47,age)
	_light(p,900,780,col,blaze*.83)
	_gleam(p,272.,HOT,blaze)
	if kick>=0.:
		var burst:=1.-smoothstep(.01,.36,kick)
		draw_rect(Rect2(0,0,1280,720),Color(1.,.73,.55,.45*burst))
		for i in 34:
			var d:=Vector2.from_angle(i*2.4)
			var e:=p+d*(115.+kick*670.)
			draw_line(e,e+d*(310.+270.*sin(i*3.7)),Color(HOT if i%3 else col,burst*.76),2.6,true)
		for j in 3:
			var k:=kick-j*.068
			if k>=0.: _ring(p,42.+(1.-exp(-4.2*k))*846.,1.,col if j%2 else GOLD,1.-smoothstep(.02,.61,k))
		_spray(p,kick,628.,col)
		_spray(p+Vector2(0,153),kick-.045,388.,GOLD)
	if age>.20:
		var fade:float=smoothstep(.20,.31,age)*(1.-smoothstep(1.01,1.39,age))
		var label:="Tertahan" if blocked else "−%d" % shot.loss
		var pos:=Vector2(p.x-205,maxf(90.,p.y-205.-34.*smoothstep(.22,.76,age)))
		draw_string_outline(latin,pos,label,HORIZONTAL_ALIGNMENT_CENTER,364,56,9,Color(.07,.016,.044,fade))
		draw_string(latin,pos,label,HORIZONTAL_ALIGNMENT_CENTER,364,56,Color(ICE if blocked else HOT,fade))

func _draw() -> void:
	t=shot.time
	if not front:
		_background()
		return
	_wind()
	_power()
	_title()
	var glow:float=shot.window(3.43,3.86,3.98,4.34)
	if glow>0.:
		_gleam(shot.ignition,147.*glow,RED,glow)
		_light(shot.ignition,680.,8.,GOLD,.81*glow)
	if shot.change>0. and shot.change<1.:
		_spray(shot.ignition,shot.change*.97,475.,RED,sin(PI*shot.change))
	if shot.flare>0.: draw_rect(Rect2(0,0,1280,720),Color(1.,.33,.18,.48*shot.flare))
	var pass_by:float=shot.window(15.91,16.083,16.11,16.32)
	if pass_by>0.:
		draw_rect(Rect2(0,0,1280,720),Color(.15,.003,.038,pass_by))
		for i in 15:
			var x:=fposmod(i*383.-(t-15.91)*3900.,2300.)-500.
			var y:=fposmod(i*97.,832.)-50.
			_light(Vector2(x,y),1960.,75.+i*10.,RED if i%3 else GOLD,pass_by*.8)
			_light(Vector2(x,y),1300.,6.+i,HOT,pass_by*.87)
	if t>=shot.SLAM and t<6.8:
		var age:float=t-shot.SLAM
		_spray(shot.claw,age,395.,GOLD)
		_ring(shot.claw,740.*(1.-exp(-age*4.)),.21,GOLD,1.-smoothstep(.04,.66,age))
		_gleam(shot.claw,305.,GOLD,shot.slam_power)
	if t>16.3: _impact()
	if t>19.03 and t<19.55 and not shot.down:
		var glow_back:float=shot.window(19.03,19.25,19.26,19.55)
		var standing:Vector2=shot.stage.get_transform()*shot.foot
		_gleam(standing-Vector2(0.,61.*shot.scale_cam),105.,GOLD,glow_back*.85)

