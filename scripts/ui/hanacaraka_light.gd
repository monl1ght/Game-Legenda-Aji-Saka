extends RefCounted
## One mesh per depth layer for ink strokes, sparks, filaments and fragments.
const HONEY := Color("ffb635")
const HOT := Color("fff5c0")
const COPPER := Color("e44c12")
var points := PackedVector2Array()
var colors := PackedColorArray()
var tris := PackedInt32Array()

func submit(c: CanvasItem) -> void:
	if points.is_empty(): return
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), tris, points, colors)
	points.clear()
	colors.clear()
	tris.clear()

func _quad(a: Vector2, b: Vector2, d: Vector2, e: Vector2, head: Color, tail: Color) -> void:
	var i := points.size()
	points.append(a)
	points.append(b)
	points.append(d)
	points.append(e)
	colors.append(head)
	colors.append(head)
	colors.append(tail)
	colors.append(tail)
	tris.append(i)
	tris.append(i + 1)
	tris.append(i + 2)
	tris.append(i)
	tris.append(i + 2)
	tris.append(i + 3)

func blade(tip: Vector2, length: Vector2, width: float, color: Color) -> void:
	var normal := length.orthogonal().normalized() * width
	var middle := tip - length * 0.28
	_quad(tip, middle + normal, tip - length, middle - normal, color, Color(color, color.a * 0.18))

func glint(center: Vector2, r: float, roll: float, alpha: float) -> void:
	for i in 4:
		var axis := Vector2.from_angle(roll + i * PI / 2)
		var span := r if i % 2 == 0 else r * 0.51
		var side := axis.orthogonal() * r * 0.050
		_quad(center - side, center + side, center + axis * span, center + axis * span, Color(HOT, alpha), Color(HONEY, 0.0))

func ribbon(a: Vector2, b: Vector2, d: Vector2, e: Vector2, phase: float, width: float, alpha: float, hot := false) -> void:
	if alpha < 0.005: return
	var l := a
	var r := a
	var prev := Color(HONEY, 0)
	var last := a
	for i in range(1, 31):
		var u := float(i) / 30.0
		var pos := a.bezier_interpolate(b, d, e, u)
		var sweep := sin(u * PI)
		var wave := 0.5 + 0.5 * cos(10.0 * u - phase)
		var normal := (pos - last).orthogonal().normalized() * width * sweep * (0.34 + wave * 0.66)
		var col := HONEY.lerp(HOT, wave) if hot else COPPER.lerp(HONEY, wave)
		col.a = alpha * sweep
		_quad(l, r, pos - normal, pos + normal, prev, col)
		prev = col
		last = pos
		l = pos + normal
		r = pos - normal

func orbit(center: Vector2, radius: Vector2, spin: float, roll: float, width: float, alpha: float, length := 4.2) -> void:
	if alpha < 0.01: return
	var l := center
	var r := center
	var prev := Color(HONEY, 0)
	for i in 53:
		var u := i / 52.0
		var axis := Vector2.from_angle(spin + length * u)
		var pos := center + (axis * radius).rotated(roll)
		var normal := axis.rotated(roll) * width * sin(u * PI)
		var col := COPPER.lerp(HOT, u)
		col.a = alpha * smoothstep(0.0, 0.7, u)
		if i > 0: _quad(l, r, pos - normal, pos + normal, prev, col)
		l = pos + normal
		r = pos - normal
		prev = col
	glint(l, width * 3.8, roll, alpha)

func embers(t: float, alpha: float, gust: float) -> void:
	for i in 124:
		var seed := fposmod(0.618034 * i, 1.0)
		var age := fposmod(0.32813 * i + t * (0.12 + 0.25 * seed), 1.0)
		var wobble := sin(5.6 * age + i)
		var x := fposmod(91.734 * i, 1420.0) - 70.0 + 72.0 * age + 51.0 * wobble
		var p := Vector2(x, 710.0 - 739.0 * age)
		var wind := Vector2((x - 640.0) * 0.32, -109.0) * gust
		p += wind
		var v := (Vector2(0.33 * cos(age * 5.6 + i), -1.0) + 0.008 * wind) * (3.3 + 12.0 * seed * seed)
		var color := HONEY.lerp(HOT, seed)
		color.a = alpha * sin(PI * age) * (0.52 + 0.42 * sin(i + 5.3 * t))
		blade(p, v, 0.55 + 1.7 * seed, color)

func burst(center: Vector2, t: float, age: float, radius: float, alpha: float) -> void:
	if alpha < 0.005: return
	for i in 86:
		var seed := fposmod(0.618034 * i, 1.0)
		var axis := Vector2.from_angle(2.4 * i + 0.046 * sin(i * 71.0 + t))
		var travel := clampf(age * (1.0 + 0.64 * seed) - seed * 0.25, 0.0, 1.0)
		var dist := 1.0 - (1.0 - travel) * (1.0 - travel)
		var pos := center + axis * (12.0 + dist * radius * (0.42 + 0.62 * seed))
		var col := HOT.lerp(HONEY, seed)
		col.a = alpha * sin(travel * PI)
		blade(pos, axis * radius * (0.038 + 0.27 * seed) * (1.0 - travel), 0.8 + seed * 2.1, col)

func fracture(center: Vector2, radius: float, grow: float, t: float, alpha: float) -> void:
	# Irregular fissures follow five principal faults from the underside of the disc.
	for k in 5:
		var axis := Vector2.from_angle(k * TAU / 5.0 - 1.25)
		var last := center
		for j in range(1, 10):
			var s := float(j) / 9.0
			var v := axis.orthogonal() * sin(k * 2.34 + j * 26.12) * radius * 0.11 * s
			var tip := center + axis * radius * s + v
			var f := smoothstep(maxf(0.0, s - 0.16), s, grow) * alpha
			if f <= 0.0: break
			var n := axis.orthogonal() * f * (3.1 - s * 2.25 + sin(21.0 * t) * 0.4)
			_quad(last + n, last - n, tip - n, tip + n, Color(HOT, f), Color(HOT, f))
			if j % 3 == 0: blade(tip + v * 2.3, v * 2.3, 1.6, Color(HONEY, f))
			last = tip

func splinters(center: Vector2, age: float, alpha: float) -> void:
	for i in 76:
		var seed := fposmod(0.618034 * i, 1.0)
		var axis := Vector2.from_angle(i * 2.4)
		var spin := Vector2.from_angle(i + age * (2.0 + 6.0 * seed))
		var pos := center + axis * (48.0 + seed * 94.0 + age * (116.0 + seed * 564.0)) + Vector2(0, age * age * 240.0)
		var tangent := spin.orthogonal() * (4.0 + 14.0 * seed) * sin(7 * age + i)
		var extent := spin * (5.0 + 22.0 * seed)
		_quad(pos + extent, pos + tangent, pos - extent, pos - tangent * 0.27, Color(HONEY, alpha), Color(COPPER, alpha * 0.29))
