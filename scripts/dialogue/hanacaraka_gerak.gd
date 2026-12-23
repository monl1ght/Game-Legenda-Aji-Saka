extends Node2D
## Props and hand animation are in the unscaled 1672 x 941 staging space.
## A plate is always drawn behind the joint. Moving a limb never moves the stone.
const Acting = preload("res://scripts/dialogue/hanacaraka_akting.gd")
const Laku = preload("res://scripts/dialogue/hanacaraka_laku.gd")
const SIZE := Vector2(1672,941)
const CANVAS := Vector2(1280,720)
var lamp: Texture2D
var prop: Texture2D
var clip := ""
var t := 0.

func pose(id: String, sec: float, art: Texture2D, frame: Vector4, opacity: float, halo: Texture2D) -> void:
	clip = id
	t = sec
	prop = art
	visible = art!=null or id in ["beach","earth","moon","sky","carve","kneel","lift","turn","jeda","thought","wet","quiet","kin"]
	if not visible:
		return
	position = -Vector2(frame.x,frame.y)*CANVAS/frame.z
	scale = CANVAS/SIZE/frame.z
	modulate.a = opacity
	lamp = halo
	queue_redraw()

func _bell(at: float,w: float) -> float:
	return exp(-pow((t-at)/w,2.))

func _halo(p: Vector2,r: Vector2,c: Color) -> void:
	draw_texture_rect(lamp,Rect2(p-r,2.*r),false,c)

# Forearm, palm and fingertips bend on different axes. A regular strip mesh
# never includes the ground and can rotate a few degrees at the wrist.
func _joint(origin: Vector2,k: float,twist: float,flex: float,joint: Vector2,shadow: bool=false,weight:=1.) -> void:
	var divisions := [0,180,370,490,645,790,932,1044,1161,1300,1440,1672]
	var base := Vector2(1650,374)
	var uv := PackedVector2Array()
	var points := PackedVector2Array()
	for x in divisions:
		for y in [0,941]:
			var v := Vector2(x,y)
			var bend := flex*(1.-smoothstep(joint.x-201.,joint.x+44.,x))
			var wrist := (v-joint).rotated(bend)+joint
			var pt := (wrist-base).rotated(twist)+base
			points.append(origin+pt*k)
			uv.append(v/SIZE)
	var col := Color(.085,.034,.03,weight) if shadow else Color.WHITE
	for i in range(0,points.size()-2,2):
		var quad := PackedVector2Array([points[i],points[i+1],points[i+3],points[i+2]])
		var coords := PackedVector2Array([uv[i],uv[i+1],uv[i+3],uv[i+2]])
		draw_polygon(quad,PackedColorArray([col]),coords,prop)

func _pulse() -> void:
	var take_back := smoothstep(93.43,95.96,t)
	var lift := 1.-smoothstep(61.41,63.28,t)+take_back
	var press := _bell(63.42,.19)+.55*_bell(64.71,.34)+.5*_bell(81.19,.6)+.75*_bell(92.38,.38)
	var tilt := lift*.205+.004*sin(t*6.3)*lift-.005*press
	var wrist := -.096*lift+.028*_bell(62.58,.37)-.024*_bell(94.33,.44)
	var origin := Vector2(626.+lift*104.,94.-lift*137.+3.*press)
	_halo(Vector2(935+112*lift,582),Vector2(287,65+49*lift),Color(.068,.008,.01,.74-.61*lift))
	_halo(Vector2(739+93*lift,578),Vector2(111,34),Color(.072,.002,.004,.69*(1.-lift)))
	_joint(origin+Vector2(5.,9.+lift*112.),.65,tilt,wrist,Vector2(1136,561),true,.54*(1.-lift))
	_joint(origin,.65,tilt,wrist,Vector2(1136,561))

func _offer() -> void:
	# Two light pats, then a full beat of stillness before he turns away.
	var lift := .14+.76*_bell(297.12,.148)+.57*_bell(297.72,.17)-.14*smoothstep(297.86,298.12,t)
	var origin := Vector2(475.+76.*lift,4.-lift*43.)
	var joint := Vector2(937,456)
	_halo(Vector2(941,525),Vector2(426,164),Color(.075,.048,.009,.58-lift*.29))
	_joint(Vector2(484.,34.+lift*30.),.755,.047*lift,-.02*lift,joint,true,.69-.34*lift)
	_joint(origin,.755,.185*lift,-.134*lift,joint)

func _keris() -> void:
	var grip := smoothstep(119.48,119.93,t)
	var pull := smoothstep(119.96,121.49,t)
	var pivot := Vector2(1023,687)
	var target := pivot+Vector2(39.*pull,-423.*pull+7.*grip)
	var turn := .20*pull-.085*sin(PI*pull)
	# Shadow stays on the paving as the blade clears it.
	draw_set_transform(Vector2(4,10+38*pull),-.018*pull)
	draw_texture_rect(prop,Rect2(Vector2.ZERO,SIZE),false,Color(.061,.016,.022,.8-.79*pull))
	draw_set_transform(target-pivot.rotated(turn),turn)
	draw_texture_rect(prop,Rect2(Vector2.ZERO,SIZE),false,Color(.93,.94,1.))
	var u := smoothstep(119.91,121.27,t)
	var spot := Vector2(773,669).lerp(Vector2(61,836),u)+Vector2(0.,12.*sin(u*32.))
	var a := sin(PI*u)
	_halo(spot,Vector2(112,2),Color(1.,.84,.52,a))
	_halo(spot,Vector2(2,48),Color(1.,.93,.73,a))
	_halo(spot,Vector2(29,29),Color(1.,.85,.5,.85*a))
	draw_set_transform(Vector2.ZERO)

func _petal_landing() -> void:
	for i in 3:
		var start := [130.08,131.24,151.25][i] as float
		if t<start:
			continue
		var u := clampf((t-start)/(2.73+.23*i),0.,1.)
		var surface := [Vector2(890,552),Vector2(526,732),Vector2(766,690)][i] as Vector2
		var contact := smoothstep(.86,1.,u)
		var q := surface+Vector2(-273*(1.-u)+98.*sin(u*TAU*1.27)*(1.-u),-(surface.y+135)*(1.-u)+20.*sin(PI*u*4.))
		q.y -= 9.*absf(sin(PI*contact*2.))*(1.-contact)
		var angle := i*.6+u*3.9+.19*sin(u*19.)
		_halo(surface,Vector2(103,33),Color(.048,.017,.012,.8*contact))
		var rot := Transform2D(angle,Vector2.ZERO)
		var squash := .54+.37*sin(u*12.)*(1.-u)
		for petal in 5:
			var axis := Vector2.from_angle(petal*TAU/5.)
			var contour := PackedVector2Array()
			var colors := PackedColorArray()
			for j in 24:
				var x := float(j)/24.*TAU
				var r := .5-.5*cos(x)
				var pt := rot*(axis*(r*83.)+axis.orthogonal()*(sin(x)*29.*(.45+.67*r)+r*r*15.))
				pt.y *= squash
				contour.append(q+pt)
				var warm := Color("ffc04e").lerp(Color("ffe5ba"),smoothstep(.09,.75,r))
				colors.append(warm.darkened(.16+.17*sin(x)+.11*axis.x))
			draw_polygon(contour,colors)
			draw_polyline(contour,Color(.43,.19,.08,.5),.98,true)
		_halo(q,Vector2(13,8),Color(.97,.54,.04,.72))

func _night() -> void:
	if clip in ["moon","sky"]:
		for i in 52:
			var p := Vector2(316.+fposmod(i*326.84,1305.),26.+fposmod(i*239.4,388.))
			if clip=="moon" and (p.x<411. or p.y>361. or p.x>1398.):
				continue
			_halo(p,Vector2.ONE*(1.8+i%4),Color(.88,.93,1.,.88*pow(.5+.5*sin(i*314.+t*1.96),3)))
	if clip in ["carve","kneel","earth","moon"]:
		var base: Vector2 = {"carve":Vector2(226,586),"kneel":Vector2(174,595),"earth":Vector2(224,209),"moon":Vector2(125,644)}[clip]
		for i in 12:
			var f := fposmod(t*(.41+.008*i)+i*.675,1.)
			var p := base+Vector2(sin(i*5.76+f*6.)*f*42.+f*f*97.,-65.-f*156.)
			_halo(p,Vector2(2.7,5.),Color(1.,.71,.24,(1.-f)*.76))
	if clip=="earth":
		_petal_landing()

# The few grains caught in the light come from the rim or the tip at the
# moment of release. No RNG or deltas, so scrubbing lands on the same drawing.
func _debris(at: float, soil: bool, count: int, span: float) -> void:
	if t<at or t>at+span+.65:
		return
	for i in count:
		var born := at+span*float(i)/count
		var dt := t-born
		if dt<0. or dt>.6:
			continue
		var phase := i*23.47+at
		var side := -1. if sin(phase)<0. else 1.
		var origin := Vector2(661,825)
		if soil:
			origin = Vector2(983.5+4.*sin(phase),545.+17.*cos(phase)) if side<0. else Vector2(1098.,527.+10.*cos(phase))
		var pos := Laku.point(clip,born,origin,true)
		var speed := side*(29.+66.*absf(cos(phase*2.4)))
		var rise := -32.-96.*absf(sin(phase*1.17))
		var floor_y := 646.+8.*sin(phase) if soil else 833.+7.*sin(phase)
		pos += Vector2(speed*dt,(15. if soil else rise)*dt+694.*dt*dt)
		if pos.y>floor_y or (soil and side>0. and pos.y>551.):
			continue
		var size := (.68+.52*absf(sin(i*3.8)))*(1.03 if not soil else 1.84)
		var shade := Color(.41,.22,.096) if soil else Color(.71,.54,.46)
		var fleck := Vector2.from_angle(phase+dt*8.)*size
		draw_line(pos-fleck,pos+fleck,shade,1.42*size,true)
		draw_circle(pos-fleck,.57*size,Color(1.,.77,.44,.91),true,-1.,true)

func _release(at: float, origin: Vector2, span: float) -> void:
	var dt := t-at
	if dt<-.65 or dt>span:
		return
	var travel := maxf(0.,dt)
	var pt := Laku.point(clip,minf(at,t),origin)
	pt += Vector2(-9.*travel,1860.*travel*travel)
	var scale_drop := smoothstep(-.65,.0,dt)*(1.-smoothstep(span-.038,span,dt))
	var r := scale_drop*(2.9 if clip=="carve" else 1.95)
	_halo(pt,Vector2(3.,4.)*r,Color(.93,.87,1.,.51))
	draw_line(pt-Vector2(0.,travel*29.),pt,Color(.78,.89,1.,.57),maxf(.1,r*1.42),true)
	draw_circle(pt,r,Color(.97,.95,.93,.72),true,-1.,true)

func _incision() -> void:
	_night()
	_debris(158.21,false,13,.133)
	_debris(166.62,false,18,.39)
	_debris(167.3,false,19,.89)
	_debris(245.22,false,8,.093)
	_release(Laku.release_time(clip,t),Vector2(1121,485),.284)
	if t>=166.6 and t<170.:
		var a := Laku.point(clip,166.6,Vector2(661,825),true)
		var b := Laku.point(clip,t,Vector2(661,825),true)
		if a.distance_to(b)>1.:
			draw_line(a,b,Color(.10,.046,.02,.72),2.4,true)
			draw_line(a+Vector2.DOWN*1.7,b+Vector2.DOWN*1.7,Color(.98,.73,.45,.65),1.2,true)

# Clock-based projection also works when seeking backwards. Route XY, scale
# and pitch are shared with the sea shader and evaluated at spray launch.
static func sailing(sec: float) -> Vector4:
	var u := sec/5.24
	var travel := u*(1.315-.315*u)
	var k := lerpf(.435,.211,travel)
	var route := Vector2(580.,694.).lerp(Vector2(994.,477.),travel)
	var bank := .026*cos(route.y*.021+route.x*.009-2.75*sec)+.012*sin(sec*4.9)
	return Vector4(route.x,route.y,k,bank)

func _spray() -> void:
	# Droplets leave the bow at the position it occupied at launch. The
	# water keeps its inertia as the hull continues towards the beach.
	for i in 114:
		var crest := i>=58
		var life := (.72 if crest else .32)*(.69+.31*sin(i*37.2))
		var f := fposmod(t/life+i*.618034,1.)
		var start := t-f*life
		var peak := 4.*f*(1.-f)
		var point: Vector2
		var size_px: float
		var weight: float
		if crest:
			var x := 212.+sin(i*41.81)*116.
			var y := 438.+x*.62+123.*smoothstep(192.,332.,x)+13.*sin(start*2.78+x*.02)
			point = Vector2(x+f*(39.+27.*cos(i*8.)),y-peak*life*110.+f*32.)
			size_px = .78+.53*sin(i*54.)
			weight = .66+.27*sin(start*3.17+x*.013)
		else:
			var b := sailing(start)
			var heave := sin(b.y*.021+b.x*.009-2.75*start)+.42*sin(b.y*.034-b.x*.005+3.94*start)
			var contact := Vector2(273,-179)
			if i%3==1:
				contact = Vector2(469,-185)
			elif i%3==2:
				contact = Vector2(-177,-210)
			point = Vector2(b.x,b.y-(4.8+8.*b.z)*heave)+contact.rotated(b.w)*b.z
			point += b.z*Vector2(f*(27.+116.*sin(i*24.1)),f*25.-peak*life*248.)
			size_px = b.z*(2.7+1.25*sin(i*39.))
			weight = .68-.28*heave
		var tint := Color(1.,.89,.68) if crest else Color(.88,.97,1.)
		tint.a = peak*weight
		draw_circle(point,size_px,tint,true,-1.,true)
		if i%8==0:
			tint.a *= .49
			_halo(point,Vector2(9.,6.)*size_px,tint)

func _draw() -> void:
	match clip:
		"beach": _spray()
		"quiet": _pulse()
		"invite": _offer()
		"handle": _keris()
		"kneel":
			_night()
			_debris(135.38,true,43,1.19)
			_debris(138.15,true,21,.67)
			_release(Laku.release_time(clip,t),Vector2(1171,429),.168)
		"carve": _incision()
		"lift":
			var f := smoothstep(121.71,124.28,t)
			var path := PackedVector2Array([Vector2(1008,571),Vector2(1051,478),Vector2(1108,384),Vector2(1197,297),Vector2(1226,205),Vector2(1305,105),Vector2(1340,12)])
			var ix := mini(5,int(6.*f))
			var q := Laku.point(clip,t,path[ix].lerp(path[ix+1],f*6.-ix),true)
			var bead := Laku.point(clip,t,Vector2(705,356))
			_halo(bead,Vector2(11,12),Color(1.,.84,.71,_bell(123.32,.33)))
			_halo(q,Vector2(145,3),Color(1.,.87,.55,.7*sin(PI*f)))
			_halo(q,Vector2(26,32),Color(1.,.83,.53,sin(PI*f)))
		"turn","jeda","thought","wet":
			var origin: Vector2 = {"turn":Vector2(1065,341),"jeda":Vector2(1015,450),"thought":Vector2(1104,806),"wet":Vector2(836,484)}[clip]
			var at: float = {"turn":57.63,"jeda":68.19,"thought":257.37,"wet":108.17}[clip]
			var age := t-at
			if age>-.74 and age<.77:
				# Up to release the bead follows the face. Thereafter its
				# origin stays at the release point even while the head moves.
				if Acting.ORIGIN.has(clip):
					var pose_at := Acting.pose(clip,minf(t,at))
					var ref: Vector2 = Acting.ORIGIN[clip]
					origin = ref+(origin-ref).rotated(pose_at.z)+Vector2(pose_at.x,pose_at.y)
				var drop := origin+Vector2(11.*maxf(0.,age),(4130. if clip=="thought" else 1840.)*pow(maxf(0.,age),2.))
				var r := smoothstep(-.74,.01,age)*(1.67 if clip=="thought" else .65)
				_halo(drop,Vector2(8,10)*r,Color(1.,.83,.68,.67))
				draw_circle(drop,3.1*r,Color(1.,.94,.86,.45),true,-1.,true)
		_: _night()
