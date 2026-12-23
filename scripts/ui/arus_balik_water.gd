extends RefCounted
## Projected swells, breaking crests and spray for Tombak Arus Balik.
## All motion is sampled from the battle clock, including the airborne droplets.

const FOAM := Color("dcffff")
const MIST := Color("79eee9")
const GLINT := Color("ffe9ab")
const HORIZON := 0.752
const CREST_COLUMNS := 32
const LIP_VERTEX := CREST_COLUMNS + 1 + 30

class Surface:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	var tint := PackedColorArray()
	var indices := PackedInt32Array()

	func _init(cols: int, rows: int) -> void:
		var stride := cols + 1
		for j in rows + 1:
			for i in cols + 1:
				uv.append(Vector2(float(i) / cols, float(j) / rows))
				if i < cols and j < rows:
					var a := j * stride + i
					indices.append_array(PackedInt32Array([a, a + 1, a + stride,
						a + 1, a + stride + 1, a + stride]))
		points.resize(uv.size())
		tint.resize(uv.size())

	func submit(canvas: CanvasItem, texture: Texture2D) -> void:
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices,
			points, tint, uv, PackedInt32Array(), PackedFloat32Array(), texture.get_rid())

var _breaker := Surface.new(CREST_COLUMNS, 6)
var _ocean: Surface
var _fish: Surface
var _fin: Surface
var _grid: PackedVector2Array
var _hair: Surface
var _hair_grid: PackedVector2Array
var _crown: Surface
var _coast := PackedVector2Array()
static var _bubble: Texture2D

# Cache a translucent rim, a reflected patch of sky and a small specular glint.
# Sharing the texture lets CanvasItem batch all the bubbles into one draw.
static func warm_bubbles() -> void:
	if _bubble != null:
		return
	var image := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	for y in 48:
		for x in 48:
			var p := (Vector2(x, y) - Vector2(23.5, 23.5)) / 23.0
			var radius := p.length()
			var rim := smoothstep(0.63, 0.91, radius) * (1.0 - smoothstep(0.91, 1.0, radius))
			var shine := 1.0 - smoothstep(0.04, 0.24, p.distance_to(Vector2(-0.37, -0.57)))
			var light := rim * (0.58 - 0.26 * p.y) + shine
			var tint := MIST.lerp(Color.WHITE, minf(1.0, light))
			tint.a = minf(1.0, light + 0.08 * (1.0 - smoothstep(0.2, 0.95, radius)))
			image.set_pixel(x, y, tint)
	image.generate_mipmaps()
	_bubble = ImageTexture.create_from_image(image)

func _init(with_ocean := true) -> void:
	if not with_ocean:
		return
	warm_bubbles()
	_ocean = Surface.new(32, 26)
	_fish = Surface.new(25, 9)
	_fin = Surface.new(28, 10)
	_grid = _fin.uv.duplicate()
	_hair = Surface.new(25, 12)
	_hair_grid = _hair.uv.duplicate()
	_crown = Surface.new(29, 7)
	# Concentrate rows near the horizon and in the reflective foreground.
	for i in _ocean.uv.size():
		var p := _ocean.uv[i]
		var row := p.y * 26.0
		p.y = HORIZON * row / 15.0 if row <= 15 else HORIZON + (1.0 - HORIZON) * (row - 15.0) / 11.0
		_ocean.uv[i] = p
		var left := 1.0 - smoothstep(0.40, 0.51, p.x + maxf(0.0, p.y - 0.22) * 0.93)
		var right := smoothstep(0.71, 0.91, p.x) * smoothstep(0.36, 0.54, p.y)
		var shore := 1.0 - smoothstep(0.68, HORIZON, p.y)
		_coast.append(Vector2(left, right) * shore)

func ocean(canvas: CanvasItem, texture: Texture2D, rect: Rect2, t: float, alpha: float, dive: float) -> void:
	if dive >= 1.0:
		canvas.draw_texture_rect(texture, rect, false)
		return
	var surge := 0.5 + 0.5 * sin(3.7 * t - 0.8)
	var lift := 0.5 + 0.5 * sin(4.4 * t + 0.3)
	for i in _ocean.uv.size():
		var p := _ocean.uv[i]
		var shore := _coast[i]
		var pos := rect.position + rect.size * p
		var light := 1.0
		if p.y > HORIZON:
			# Project two crossing wave trains. Distant waves are compressed in depth.
			var depth := (p.y - HORIZON) / (1.0 - HORIZON)
			# Keep the spatial phase step below pi so distant ripples travel forward.
			var a := 17.0 * log(1.0 + 1.9 * depth) + 12.0 * p.x - 5.2 * t
			var b := 25.0 * depth - 24.0 * p.x - 7.1 * t
			pos.y += (sin(a) * 4.4 + sin(b) * 2.0) * depth
			pos.x += (cos(a) * 11.0 - cos(b) * 6.5) * depth
			light += (0.22 * cos(a) + 0.13 * cos(b)) * sqrt(depth)
		elif shore.x + shore.y > 0.0:
			# The two lips break inward at different times. The sky stays still.
			var phase := 17.0 * p.x - 10.0 * p.y - 5.1 * t
			var curl := Vector2(30.0 * surge + 8.0 * cos(phase), 32.0 * surge - 13.0 + 9.0 * sin(phase))
			pos += curl * shore.x
			pos += Vector2(-26.0 * lift, 10.0 * sin(phase) - 18.0 * lift) * shore.y
			light += 0.12 * sin(phase) * (shore.x + shore.y)
		if p.x == 0.0 or p.x == 1.0:
			pos.x = rect.position.x + rect.size.x * p.x
		if p.y == 0.0:
			pos.y = rect.position.y
		_ocean.points[i] = pos.lerp(rect.position + rect.size * p, dive)
		light = lerpf(light, 1.0, dive)
		_ocean.tint[i] = Color(light, light, light, alpha)
	_ocean.submit(canvas, texture)
	if t >= 2.88 and t <= 3.79:
		return # Portrait and banner cover the waterline.
	alpha *= 1.0 - dive
	_reflections(canvas, rect, t, alpha)
	var lip := rect.position + rect.size * Vector2(0.432, 0.223) + Vector2(25, 27) * surge
	_spray(canvas, lip, t, alpha, 0.84, 1.0)
	var back_lip := rect.position + rect.size * Vector2(0.91, 0.55) - Vector2(24, 18) * lift
	_spray(canvas, back_lip, t + 0.6, alpha, 0.56, -1.0)

func _reflections(canvas: CanvasItem, rect: Rect2, t: float, alpha: float) -> void:
	for i in 80:
		var z := fposmod(i * 0.618034 + t * 0.23, 1.0)
		var offset := fposmod(i * 0.3891, 1.0) - 0.5
		var gold := i % 3 == 0
		var x := 0.52 + offset * (0.055 + 0.24 * z if gold else 1.0)
		var phase := t * (4.0 + 0.33 * (i % 7)) + i * 1.86
		var pos := rect.position + rect.size * Vector2(x, HORIZON + 0.26 * z * z)
		pos.x += sin(phase) * (4.0 + 11.0 * z)
		var shine := (0.55 + 0.45 * cos(phase)) * sin(PI * z)
		var span := Vector2((4.0 + 26.0 * z) * shine, sin(phase * 1.1) * z)
		if span.x > 0.65:
			canvas.draw_line(pos - span, pos + span, Color(GLINT if gold else MIST, alpha * shine * 0.77),
				0.8 + 1.9 * z, true)

func breaker(canvas: CanvasItem, texture: Texture2D, rect: Rect2, t: float, alpha: float) -> void:
	if alpha < 0.002 or rect.position.x > 1360.0 or rect.end.x < -120.0:
		return
	for i in _breaker.uv.size():
		var p := _breaker.uv[i]
		var a := 14.0 * p.x - 5.7 * t
		var b := 31.0 * p.x + 4.5 * p.y - 8.4 * t
		var top := 1.0 - p.y
		# The shorter train overtakes the swell. Forward orbital motion peaks at the lip.
		var height := 0.106 * sin(a) + 0.046 * sin(b)
		var drift := 0.023 * cos(a) + 0.009 * cos(b)
		var pos := p + Vector2(-drift, -height) * (0.18 + 0.82 * top)
		pos.x += 0.033 * top * top * sin(4.6 * t - 4.0 * p.x)
		var light := 1.0 + 0.12 * cos(b) + 0.075 * sin(a)
		_breaker.points[i] = rect.position + rect.size * pos
		_breaker.tint[i] = Color(light, light, light, alpha)
	_breaker.submit(canvas, texture)
	_spray(canvas, _breaker.points[LIP_VERTEX], t, alpha, rect.size.y / 232.0, 1.0)

func _spray(canvas: CanvasItem, origin: Vector2, t: float, alpha: float, scale: float, direction: float) -> void:
	# Wind carries the small drops further. Gravity bends the tips back towards the water.
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	for i in 39:
		var seed := fposmod(0.618034 * i, 1.0)
		var life := 0.38 + 0.35 * seed
		var age := fposmod(t + i * 0.173, life)
		var phase := age / life
		var speed := Vector2(direction * (58.0 + 145.0 * seed), -86.0 - (i * 37 % 215))
		var start := Vector2(-direction * (i * 17 % 93), (i * 23 % 31) - 15)
		var pos := origin + (start + speed * age + Vector2(0.0, 505.0 * age * age)) * scale
		var tail := (speed + Vector2(0.0, 1010.0 * age)) * scale * (0.009 + 0.019 * (1.0 - phase))
		var opacity := sin(PI * phase) * alpha
		points.append(pos - tail)
		points.append(pos)
		colors.append(Color(FOAM if i % 4 else MIST, opacity))
	canvas.draw_multiline_colors(points, colors, maxf(0.9, 1.7 * scale), true)

func wake(canvas: CanvasItem, rect: Rect2, t: float, alpha: float) -> void:
	# Streamlines run from the gills to the tail, in the marlin's own coordinates.
	var gills := Vector2(0.674, 0.405)
	var belly := Vector2(0.415, 0.558)
	var bend := Vector2(0.46, 1.055)
	var tail := Vector2(0.108, 0.69)
	for i in 48:
		var travel := fposmod(i * 0.618034 + t * (0.73 + (i % 5) * 0.094), 1.0)
		var lane := 0.14 * (fposmod(i * 0.391, 1.0) - 0.5)
		var offset := Vector2(lane * 0.4, lane + 0.009 * sin(t * 9.0 + i))
		var start := gills.bezier_interpolate(belly, bend, tail, travel)
		var end := gills.bezier_interpolate(belly, bend, tail, minf(1.0, travel + 0.016 + (i % 7) * 0.003))
		canvas.draw_line(rect.position + (start + offset) * rect.size, rect.position + (end + offset) * rect.size,
			Color(FOAM if i % 3 else MIST, 0.61 * alpha * sin(travel * PI)), 1.0 + i % 3, true)
	_spray(canvas, rect.position + rect.size * Vector2(0.227, 0.779), t, alpha, 0.96, -1.0)

func swim(canvas: CanvasItem, texture: Texture2D, rect: Rect2, t: float, color: Color) -> void:
	# A travelling stroke grows towards the tail. Keep the bill fixed to its hit path.
	for i in _fish.uv.size():
		var p := _fish.uv[i]
		var tail := 1.0 - smoothstep(0.0, 0.68, p.x)
		var beat := 10.2 * t + 8.7 * p.x
		var bend := sin(beat) * tail
		var fin := (1.0 - smoothstep(0.04, 0.36, p.y)) * sin(p.x * PI)
		var offset := Vector2(0.022 * tail * cos(beat), 0.084 * bend + 0.022 * fin * sin(beat + 1.1))
		_fish.points[i] = rect.position + rect.size * (p + offset)
		_fish.tint[i] = color
	_fish.submit(canvas, texture)

func bubbles(canvas: CanvasItem, tip: Vector2, t: float, alpha: float) -> void:
	for i in 136:
		var seed := fposmod(i * 0.618034, 1.0)
		var progress := fposmod(0.31 * i + (t - 5.0) * (0.35 + seed * 0.34), 1.0)
		var pos := Vector2(fposmod(167.54 * i, 1300.0), 744.0 - progress * 790.0)
		var opacity := sin(PI * progress) * alpha
		if i % 2 == 0:
			var along := 0.32 + 0.87 * progress
			pos = tip - Vector2(335, 503) * along
			pos.x += (seed - 0.5) * 194.0 * along
			opacity *= 1.0 - smoothstep(5.91, 6.49, t)
		if opacity < 0.015:
			continue
		pos.x += sin(6 * t + i) * (6.0 + 8.0 * progress)
		var size := 1.5 + 9.0 * seed * seed * (progress + 0.3)
		var extent := Vector2(size, size * (0.95 + 0.1 * sin(8.0 * t + i)))
		canvas.draw_texture_rect(_bubble, Rect2(pos - extent, extent * 2.0), false, Color(1, 1, 1, opacity))

func ripple(canvas: CanvasItem, origin: Vector2, radius: float, phase: float, alpha: float) -> void:
	if radius < 2.0 or alpha < 0.01:
		return
	var path := PackedVector2Array()
	var colors := PackedColorArray()
	for i in 81:
		var angle := TAU * i / 80.0
		var swell := sin(7.0 * angle + phase)
		var crest := cos(13.0 * angle - 1.4 * phase)
		var r := radius * (1.0 + 0.022 * swell + 0.009 * crest)
		path.append(origin + Vector2.from_angle(angle) * Vector2(r, r * 0.15))
		var glint := smoothstep(-0.72, 0.85, 0.67 * swell + 0.66 * crest)
		colors.append(Color(MIST.lerp(FOAM, glint), alpha * (0.14 + 0.86 * glint)))
	canvas.draw_polyline_colors(path, colors, 1.6, true)

func plunge(canvas: CanvasItem, origin: Vector2, age: float) -> void:
	if age < 0.0 or age > 0.93:
		return
	var fade := 1.0 - smoothstep(0.24, 0.93, age)
	for ring in 3:
		var travel := age - ring * 0.062
		if travel <= 0.0:
			continue
		var radius := (1.0 - exp(-3.6 * travel)) * 265.0
		ripple(canvas, origin, radius, travel * 7.0 + ring, fade)
	for i in 68:
		var flight := age - 0.002 * (i % 31)
		if flight <= 0.0:
			continue
		var spread := fposmod(i * 0.618034, 1.0) * 2.0 - 1.0
		var velocity := Vector2(64.0 + spread * 328.0, -135.0 - (i * 71 % 415))
		var head := origin + velocity * flight + Vector2(0, 660 * flight * flight)
		if head.y >= origin.y:
			continue
		var tail := (velocity + Vector2(0, 1320 * flight)) * minf(flight, 0.042 * fade)
		canvas.draw_line(head - tail, head, Color(FOAM if i % 3 else MIST, fade * 0.78),
			(1.0 + i % 3) * fade, true)

# Three matched drawings. The head is rigid and the tail follows a travelling wave.
const PROFILES := [Rect2(0, 0, 1024, 511), Rect2(0, 513, 1024, 431), Rect2(0, 947, 1024, 589)]
const BEAK := [Vector2(990, 354), Vector2(1006, 106), Vector2(1011, 0)]
const PITCH := [0.43, -0.30, -0.46]

func sail(canvas: CanvasItem, texture: Texture2D, tip: Vector2, width: float,
		angle: float, frame: int, t: float, color: Color) -> void:
	var region: Rect2 = PROFILES[frame]
	var pivot: Vector2 = BEAK[frame]
	var pixels := texture.get_size()
	canvas.draw_set_transform(tip, angle - PITCH[frame], Vector2.ONE * (width / region.size.x))
	for i in _fin.uv.size():
		var p := _grid[i]
		var tail := 1.0 - smoothstep(0.0, 0.64, p.x)
		var beat := t * 9.4 + p.x * 7.6
		var sail_flex := (1.0 - smoothstep(0.0, 0.41, p.y)) * sin(PI * p.x) * tail
		var sway := Vector2(21.0 * cos(beat), 54.0 * sin(beat)) * tail
		sway.y += 20.0 * sail_flex * sin(beat + p.y * 3.0)
		var xy := region.position + p * region.size
		if frame == 2:
			xy.y += (1.0 - p.y) * (1.0 - p.x) * 11.0
		_fin.uv[i] = xy / pixels
		_fin.points[i] = p * region.size - pivot + sway
		_fin.tint[i] = color
	_fin.submit(canvas, texture)
	canvas.draw_set_transform(Vector2.ZERO)

func crown(canvas: CanvasItem, texture: Texture2D, foot: Vector2, span: float,
		peak: float, phase: float, alpha := 1.0) -> void:
	if phase <= 0.0 or phase >= 1.0 or alpha <= 0.005:
		return
	var open := 1.0 - pow(1.0 - phase, 3.0)
	var w := span * (0.15 + 0.85 * open)
	var h := peak * sin(PI * pow(phase, 0.68))
	for i in _crown.uv.size():
		var p := _crown.uv[i]
		var u := 2.0 * p.x - 1.0
		var lip := 1.0 - p.y
		var delay := 24.0 * p.x + 3.4 * lip - 13.0 * phase
		var fold := sin(delay) * 0.07 + 0.055 * cos(delay * 1.94)
		var curl := 0.05 * sin(delay + 1.1) + 0.09 * u * (phase - 0.5)
		_crown.points[i] = foot + Vector2(w * (u * 0.5 + curl * lip), -h * lip * (1.0 + fold))
		var light := 1.0 + 0.12 * cos(delay)
		_crown.tint[i] = Color(light, light, 1.0, alpha * (1.0 - smoothstep(0.49, 1.0, phase)))
	_crown.submit(canvas, texture)

# Local wind only moves the loose hair. Hands, shaft, shoulders and jaw share one rigid cel.
func portrait(canvas: CanvasItem, texture: Texture2D, index: int, t: float) -> void:
	var offset := Vector2(887 * (index % 2), 0 if index < 2 else 449)
	var size := Vector2(887, 443 if index < 2 else 437)
	var pixels := texture.get_size()
	for i in _hair.uv.size():
		var p := _hair_grid[i]
		var bend := (1.0 - smoothstep(0.19, 0.405, p.x)) * (1.0 - smoothstep(0.39, 0.63, p.y))
		var wave := 7.7 * t + 14.0 * p.x + 3.3 * p.y
		_hair.points[i] = p * size + Vector2(4.0 * cos(wave), 8.0 * sin(wave)) * bend
		_hair.uv[i] = (offset + p * size) / pixels
		_hair.tint[i] = Color.WHITE
	_hair.submit(canvas, texture)

func shoal(canvas: CanvasItem, t: float, alpha: float) -> void:
	var pts := PackedVector2Array()
	var colors := PackedColorArray()
	for i in 39:
		var k := fposmod(i * 0.618034, 1.0)
		var dart := smoothstep(6.82 + k * 0.34, 8.12 + k * 0.42, t)
		var z := 0.48 + k
		var point := Vector2(1090.0 - (t - 6.0) * 134.0 * z - fposmod(i * 53.8, 518.0),
				155 + fposmod(i * 91.34, 296.0) + 14.0 * sin(t * 4.8 + i))
		var d := -1.0 if point.y < 320 else 1.0
		point += Vector2(-179.0 * z, 390.0 * d) * dart
		var axis := Vector2(-1.0, d * dart * 1.8).normalized() * z
		var tail := point - axis * 8.8
		var fan := axis.orthogonal() * 2.1 * sin(14.0 * t + i)
		var ink := Color(0.003, 0.077, 0.144, alpha * 0.65)
		pts.append_array(PackedVector2Array([point + 5 * axis, tail, tail + fan, tail - fan]))
		colors.append(ink)
		colors.append(ink)
	canvas.draw_multiline_colors(pts, colors, 2.0, true)
