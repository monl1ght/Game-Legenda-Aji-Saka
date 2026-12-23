extends RefCounted
## Secondary motion on the two full-size reveal plates. Keep the eye as
## the camera anchor and the bill rigid. Each mesh is allocated only once.
const Surface = preload("res://scripts/ui/arus_balik_water.gd").Surface
const SIZE := Vector2(1672,941)
const FISH_EYE := Vector2(1115,300)
const DRAGON_EYE := Vector2(404,217)
var _fin := Surface.new(32,18)
var _coil := Surface.new(48,28)
var _swim := PackedVector4Array()
var _neck := PackedVector4Array()

func _init() -> void:
	for uv in _fin.uv:
		var p := uv*SIZE
		var tail := 1.0-smoothstep(120.0,805.0,p.x)
		var sail := (1.0-smoothstep(193.0,432.0,p.y))*smoothstep(248.0,469.0,p.x)*(1.0-smoothstep(859.0,1057.0,p.x))
		var fin := smoothstep(516.0,753.0,p.y)*smoothstep(920.0,1139.0,p.x)
		_swim.append(Vector4(tail,sail,fin,1.0-smoothstep(477.0,1075.0,p.x)))
	for uv in _coil.uv:
		var p := uv*SIZE
		var jaw := (1.0-smoothstep(403.0,542.0,p.x))*smoothstep(319.0,408.0,p.y)*(1.0-smoothstep(525.0,561.0,p.y))
		var mane := smoothstep(584.0,1331.0,p.x)*(1.0-smoothstep(215.0,401.0,p.y))
		var anchor := smoothstep(378.0,752.0,p.y)
		var breath := smoothstep(456.0,1058.0,p.x)*(1.0-smoothstep(761.0,922.0,p.y))
		_neck.append(Vector4(jaw,mane,anchor,breath))

func breach(c: Control, eye: Vector2, scale_cel: float, angle: float, t: float) -> void:
	var fold := 0.5+0.5*cos(5.0*t)
	for i in _fin.points.size():
		var p := _fin.uv[i]*SIZE
		var w := _swim[i]
		var phase := 7.15*t+0.006*p.x
		var arc := 0.24*sin(phase)*w.x
		var root := Vector2(540,711)
		var move := (p-root).rotated(arc)-(p-root)
		move.y += 17.0*w.w*sin(phase)-27.0*w.y*sin(4.1*t+0.008*p.x)
		move.x += w.y*21.0*fold-w.z*71.0*fold
		move.y -= w.z*53.0*fold
		_fin.points[i] = p-FISH_EYE+move
		var glimmer := pow(maxf(0.0,sin(8.2*t-0.016*p.x-0.006*p.y)),6.0)
		_fin.tint[i] = Color(0.94+0.13*glimmer,0.98+0.21*glimmer,1.0+0.25*glimmer)
	c.draw_set_transform(eye,angle,Vector2.ONE*scale_cel)
	_fin.submit(c,c.art.menyelam)
	c.draw_set_transform(Vector2.ZERO)

func coil(c: Control, eye: Vector2, scale_cel: float, angle: float, t: float) -> Vector2:
	var base := Vector2(838,839)
	var pose := Transform2D(angle,Vector2.ONE*scale_cel,0,eye).translated_local(-DRAGON_EYE)
	var hinge := Vector2(453,306)
	var open := 0.26*(1.0-smoothstep(0.06,0.57,t))+0.17*smoothstep(1.43,2.82,t)+0.019*sin(17.0*t)
	var root := Vector2(645,651)
	for i in _coil.points.size():
		var p := _coil.uv[i]*SIZE
		var w := _neck[i]
		var jaw := (p-hinge).rotated(open*w.x)+hinge
		var upper := pose*jaw
		upper.y += w.y*20.0*sin(t*7.1-0.011*p.x)
		upper.x += w.y*13.0*cos(t*5.0-0.009*p.x)
		var bottom := root+(p-base)*(0.59+0.075*smoothstep(0.0,1.7,t))
		bottom.y += w.w*14.0*sin(4.1*t-0.007*p.x)
		_coil.points[i] = upper.lerp(bottom,w.z)
		var pulse := pow(maxf(0.0,sin(0.009*p.x+0.01*p.y-6.0*t)),5.0)
		_coil.tint[i] = Color(1.0+0.26*pulse,0.96+0.18*pulse,0.98+0.11*pulse)
	_coil.submit(c,c.art.belitan)
	return pose*Vector2(318,349)
