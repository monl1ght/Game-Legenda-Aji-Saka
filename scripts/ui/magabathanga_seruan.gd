extends Node2D
## Full-size, registered animation cels. Time is relative to the start of each
## line in duajanji_peran, so seeking or pausing doesn't restart the gesture.
const Surface = preload("res://scripts/ui/arus_balik_water.gd").Surface
const DIR := "res://assets/ui/battle/magabathanga/"
const SEMBADA := [preload(DIR+"tahan_sembada.png"), preload(DIR+"awal_sembada.png"), preload(DIR+"seru_sembada.png")]
const DORA := [preload(DIR+"tahan_dora.png"), preload(DIR+"awal_dora.png"), preload(DIR+"seru_dora.png")]
const INK := preload(DIR+"seruan.gdshader")

# Time, jaw opening. The held last vowel has its own attack and release.
const DATASAWALA := [
	Vector2(0,0), Vector2(0.105,0.93), Vector2(0.19,0.85), Vector2(0.25,0.29),
	Vector2(0.32,0.88), Vector2(0.38,0.76), Vector2(0.43,0.16), Vector2(0.51,0.84),
	Vector2(0.62,0.97), Vector2(0.72,0.74), Vector2(0.87,1), Vector2(1.0,0.92),
	Vector2(1.11,0.42), Vector2(1.23,0)]
const PADHAJAYANYA := [
	Vector2(-0.03,0), Vector2(0.07,0.86), Vector2(0.155,0.45), Vector2(0.23,0.78),
	Vector2(0.28,0.48), Vector2(0.4,0.94), Vector2(0.56,0.34), Vector2(0.63,0.41),
	Vector2(0.73,0.96), Vector2(0.92,0.81), Vector2(1.08,1), Vector2(1.23,0.94),
	Vector2(1.34,0.54), Vector2(1.51,0)]
var _rig := Surface.new(48,32)
var _ink := ShaderMaterial.new()
var _texture: Texture2D

func _init() -> void:
	_ink.shader = INK
	material = _ink
	show_behind_parent = true
	visible = false
	_rig.tint.fill(Color.WHITE)

func _opening(keys: Array, sec: float) -> float:
	for i in range(1,keys.size()):
		var a: Vector2 = keys[i-1]
		var b: Vector2 = keys[i]
		if sec <= b.x:
			return lerpf(a.y,b.y,smoothstep(a.x,b.x,sec))
	return 0.0

# The hinge compensates for the jaw already drawn into each cel. Its angle
# jumps at cel changes, so its influence must end before the costume.
func _jaw_weight(first: bool, p: Vector2) -> float:
	if first:
		return smoothstep(417,509,p.y)*smoothstep(1160,1320,p.x)*(1.0-smoothstep(610,664,p.y))
	# Follow Dora's diagonal chin line above his raised arm.
	var edge := 368.0+0.42*(p.y-440.0)
	return (smoothstep(461,614,p.y)*smoothstep(edge,edge+85,p.x)
		*(1.0-smoothstep(682,900,p.x))*(1.0-smoothstep(738,805,p.y)))

func sample_pose(first: bool, sec: float, progress: float) -> void:
	var jaw := _opening(DATASAWALA if first else PADHAJAYANYA,sec)
	var cel := 0 if jaw < 0.22 else (1 if jaw < 0.69 else 2)
	var frames := SEMBADA if first else DORA
	_texture = frames[cel]
	_ink.set_shader_parameter("anchor",frames[2])
	_ink.set_shader_parameter("sembada",first)
	var dims := _texture.get_size()
	var eye := Vector2(1340,295) if first else Vector2(612,295)
	var ear := Vector2(1100,360) if first else Vector2(930,400)
	var neck := Vector2(1060,620) if first else Vector2(910,725)
	var direction := 1.0 if first else -1.0
	var push := smoothstep(0.32,0.81,sec)*(1.0-smoothstep(1.10,1.60,sec))
	var at := Vector2(676+57*progress,229+14*progress) if first else Vector2(618-42*progress,217)
	var scale := 0.735+0.066*progress if first else 0.85+0.065*progress
	var lean := direction*(0.016-0.054*push)
	var delta := jaw - (0.0 if cel == 0 else (0.44 if cel == 1 else 1.0))
	var hinge := delta*(0.22 if first else -0.29)
	for i in _rig.uv.size():
		var p := _rig.uv[i]*dims
		var tip := smoothstep(0.0,1.0,(930-p.x)/920.0 if first else (p.x-1080)/580.0)
		var loose := tip*(1.0-smoothstep(385,540,p.y))
		var wind := sec*8.2-tip*4.0-p.y*0.009
		var head := 1.0-smoothstep(neck.y-125,neck.y+55,p.y)
		if first:
			head *= 1.0-smoothstep(420,564,p.y)*(1.0-smoothstep(510,920,p.x))
		else:
			head *= smoothstep(245,505,p.x)
		# The inked mouth changes with the cel. Pivot the mandible between
		# drawings, leaving the cheekbones, eye line and raised arm fixed.
		var weight := _jaw_weight(first,p)
		p += ((p-ear).rotated(hinge)-(p-ear))*weight
		p += ((p-neck).rotated(lean)-(p-neck))*head
		p.y += loose*(20.0*sin(wind)+7.0*sin(wind*1.78)-14.0*push)
		_rig.points[i] = at+(p-eye)*scale
	queue_redraw()

func _draw() -> void:
	if _texture:
		_rig.submit(self,_texture)
