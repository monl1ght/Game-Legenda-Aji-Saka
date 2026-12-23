extends Node2D
## Drawn cels, practical foreground passes and inserts in 1280 × 720 stage coordinates.
const ART := "res://assets/cinematics/prolog_anime/"
const SHIP := ART + "layar.png"
const AJI := ART + "aji.png"
const SEMBADA := ART + "sembada.png"
const SUNSET := ART + "senja.png"
const VILLAGER := ART + "takut.png"
const SHADOW := ART + "bayang.png"
const PRABU := ART + "prabu.png"
const WAIT := ART + "waspada.png"
const RESOLVE := ART + "tekad.png"
const LOGO := "res://assets/ui/menu_logo.png"
const ROAD := "res://assets/cinematics/prolog/travel_path.png"
const BOOTS := "res://assets/cinematics/prolog/travel_boots.png"
const FRAME := Vector2(1280, 720)
const CENTER := FRAME * 0.5

# An empty insert leaves the 2.5D set and the original character rig on screen.
const EDIT := {
	0.0: &"sea", 2.55: &"journey", 4.30: &"", 6.90: &"",
	9.86: &"guard", 11.49: &"", 14.82: &"", 17.22: &"",
	18.18: &"", 20.62: &"", 23.66: &"", 25.37: &"",
	28.16: &"watch", 31.86: &"boots", 32.68: &"",
	37.60: &"door", 39.04: &"", 41.43: &"", 45.24: &"",
	47.46: &"king", 49.50: &"", 51.78: &"answer", 54.60: &"title",
}

const PLATES_BY_INSERT := {
	&"sea": [SHIP], &"journey": [AJI], &"guard": [SEMBADA],
	&"watch": [SUNSET], &"boots": [ROAD, BOOTS], &"door": [VILLAGER],
	&"king": [SHADOW, PRABU], &"answer": [WAIT, RESOLVE], &"title": [LOGO],
}

var plates: RefCounted
var _marks := EDIT.keys()
var _cut: StringName
var _time := 0.0
var _mote: Texture2D
var _shadow: Texture2D

static func add_paths(t: float, paths: Array[String]) -> void:
	var marks := EDIT.keys()
	var cut: StringName = EDIT[marks[maxi(0, marks.bsearch(t, false) - 1)]]
	paths.append_array(PLATES_BY_INSERT.get(cut, []))

static func add_next_paths(t: float, paths: Array[String]) -> void:
	var marks := EDIT.keys()
	var next := marks.bsearch(t, false)
	if next < marks.size():
		paths.append_array(PLATES_BY_INSERT.get(EDIT[marks[next]], []))

func _plate(path: String) -> Texture2D:
	return plates.texture(path) as Texture2D

func compose(t: float, glow: Texture2D, shadow: Texture2D) -> bool:
	_time = t
	var index := _marks.bsearch(t, false) - 1
	var mark: float = _marks[index]
	_cut = EDIT[mark]
	for path: String in PLATES_BY_INSERT.get(_cut, []):
		_plate(path)
	_mote = glow
	_shadow = shadow
	queue_redraw()
	return _cut == &""

func _draw() -> void:
	var t := _time
	match _cut:
		&"sea":
			_sea()
		&"journey":
			var pose := 0 if t < 3.13 else (1 if t < 3.39 else 2)
			_cel(_plate(AJI), pose, Vector2(0.495, 0.484), 1.04)
			_wind(0.78)
		&"guard":
			_frame(_plate(SEMBADA), 1.08, Vector2(0.52, 0.49))
			_wind(1.0)
		&"watch":
			var dusk := smoothstep(29.1, 31.72, t)
			_frame(_plate(SUNSET), 1.03, Vector2(0.52, 0.50),
				Color.WHITE.lerp(Color("8585b7"), dusk))
			_glitter(Vector2(295, 487), 105.0, 0.7 - dusk * 0.62)
			_birds(Vector2(610, 278), 0.56, 28.16)
			_wind(0.70)
		&"boots":
			_steps()
		&"door":
			_door()
		&"king":
			_king()
		&"answer":
			var anticipation := smoothstep(51.78, 53.62, t)
			var step := smoothstep(53.65, 54.22, t)
			_frame(_plate(WAIT) if t < 53.58 else _plate(RESOLVE), 1.06,
				Vector2(0.515, 0.495 + 0.012 * sin(PI * step)),
				Color("b4c0e7").lerp(Color.WHITE, 0.45 * anticipation + 0.55 * step))
			_wind(1.0, true)
		&"title":
			_title()
		_:
			_on_location()
	# Brief reflections bridge the sun, the polished fittings and the final gong.
	if absf(t - 2.55) < 0.20:
		_flash(Vector2(986, 258), 0.40 * (1.0 - smoothstep(0.0, 0.20, absf(t - 2.55))))
	elif absf(t - 54.60) < 0.20:
		_flash(Vector2(882, 235), 0.72 * (1.0 - smoothstep(0.0, 0.20, absf(t - 54.60))))

func _frame(tex: Texture2D, lens: float, focal: Vector2, tint := Color.WHITE) -> void:
	var size := tex.get_size() * maxf(FRAME.x / tex.get_width(), FRAME.y / tex.get_height()) * lens
	var origin := (CENTER - size * focal).clamp(FRAME - size, Vector2.ZERO)
	draw_texture_rect(tex, Rect2(origin, size), false, tint)

func _cel(sheet: Texture2D, pose: int, focal: Vector2, lens: float) -> void:
	# A four-pixel guard at the seam prevents neighbouring cels bleeding into the shot.
	var row := sheet.get_height() / 3.0
	var extent := FRAME * ((row - 8.0) / FRAME.y) / lens
	var center := Vector2(sheet.get_width(), row) * focal
	center = center.clamp(extent * 0.5 + Vector2(0, 4),
		Vector2(sheet.get_width(), row - 4) - extent * 0.5)
	var region := Rect2(center - extent * 0.5 + Vector2(0, row * pose), extent)
	draw_texture_rect_region(sheet, Rect2(Vector2.ZERO, FRAME), region)

func _on_location() -> void:
	var t := _time
	if t >= 4.30 and t < 6.90:
		_birds(Vector2(795, 180), 0.78, 4.30)
	elif t >= 6.90 and t < 14.82 or t >= 23.66 and t < 28.16:
		_wind(0.88)
	elif t >= 32.68 and t < 37.60:
		_birds(Vector2(1032, 162), 0.42, 32.68)
	elif t >= 39.04 and t < 41.43:
		var after := t - 39.04
		draw_rect(Rect2(Vector2.ZERO, FRAME), Color(0.04, 0.025, 0.06, 0.83 * exp(-after * 9.0)))
		_wind(0.8, true)
	elif t >= 41.43 and t < 47.46:
		_embers(0.36)
	elif t >= 49.50 and t < 51.78:
		_wind(0.6, true)

func _sea() -> void:
	var t := _time
	var swell := sin(t * 3.05)
	var offset := Vector2(0.49, 0.512 + 0.014 * swell)
	_frame(_plate(SHIP), 1.09, offset)
	_birds(Vector2(918, 149), 0.74, 0.0)
	_glitter(Vector2(1100, 604), 230.0, 0.72)
	# Spray leaves the bow in successive crests, then falls back under gravity.
	for i in 178:
		var seed := float(i) * 4.7382
		var life := fposmod(t * 1.25 + seed, 1.0)
		var velocity := Vector2(-145.0 + 140.0 * sin(seed), -405.0 - 162.0 * cos(seed))
		var bow := Vector2(415 + 130 * sin(seed * 3.5), 518 - 12 * swell)
		var p := bow + velocity * life + Vector2(0.0, 540.0 * life * life)
		var opacity := sin(life * PI) * (0.61 + sin(seed * 2.6) * 0.28)
		var radius := 0.8 + 1.6 * pow(absf(cos(seed * 0.37)), 6.0)
		draw_circle(p, radius, Color(1, 0.98, 0.87, opacity), true, -1, true)

func _glitter(center: Vector2, spread: float, strength: float) -> void:
	for i in 53:
		var seed := float(i) * 17.27
		var wave := fposmod(seed * 0.75 + _time * 0.44, 1.0)
		var p := center + Vector2(sin(seed) * spread * (wave + 0.1), (wave - 0.32) * spread * 0.53)
		var power := pow(absf(sin(seed * 3.6 + _time * 4.0)), 8.0) * sin(PI * wave)
		draw_line(p, p + Vector2((6.0 + 23.0 * wave) * power, 0),
			Color(1, 0.93, 0.63, power * strength), 1.6, true)

func _birds(start: Vector2, scale_factor: float, at: float) -> void:
	for i in 6:
		var offset := float(i) * 2.62
		var elapsed := _time - at
		var p := start + Vector2(i * 43.0 - 142.0 * elapsed,
			16.0 * sin(offset) - 21.0 * elapsed + 7.0 * sin(elapsed * 2.3 + offset)) * scale_factor
		var flap := sin(9.7 * elapsed + offset) * (0.6 + 0.4 * sin(elapsed * 3.3 + offset))
		for side: float in [-1.0, 1.0]:
			var wing := Vector2(side * 13.0, 9.0 * flap)
			var elbow := Vector2(side * 6.0, -3.0 + flap * 2)
			var col := Color(0.105, 0.126, 0.15, 0.79)
			draw_line(p, p + elbow * scale_factor, col, 2.5 * scale_factor, true)
			draw_line(p + elbow * scale_factor, p + wing * scale_factor, col, 1.5 * scale_factor, true)

func _wind(strength: float, night := false) -> void:
	# Tumble around the leaf's stem. Foreground leaves cross faster than the far canopy.
	for i in 14:
		var seed := float(i) * 9.42 + 0.57
		var depth := 0.5 + 0.5 * sin(i * 7.34)
		var phase := fposmod(_time * (0.105 + 0.16 * depth) + i * 0.733, 1.0)
		var spin := _time * (3.0 + 1.94 * depth) + seed
		var p := Vector2(1360 - 1440 * phase, 110.0 + 620.0 * sin(i * 13.65) + 248 * phase)
		p.y += 31.0 * sin(spin * 0.78) + 68.0 * sin(phase * TAU)
		var axis := Vector2.from_angle(0.48 * sin(spin) - 0.3 + seed) * (3.0 + 15.0 * depth * depth)
		var fold := axis.orthogonal() * (0.36 * cos(spin))
		var hue := Color("b49e33").lerp(Color("f1c675"), depth) if i % 3 == 0 else Color("658541")
		if night:
			hue = Color("734837").lerp(Color("d08546"), depth)
		hue.a = (0.42 + 0.54 * depth) * strength
		if fold.length_squared() < 0.025:
			continue
		draw_colored_polygon(PackedVector2Array([p - axis, p + fold - 0.25 * axis, p + axis,
			p - fold + 0.36 * axis]), hue)
		draw_line(p - axis, p + 0.80 * axis, hue.lightened(0.36), 0.65, true)

func _steps() -> void:
	var t := _time
	var road_speed := 1100.0
	# The ground travels at exactly the speed of the planted foot.
	var road_size := FRAME * 2.08
	draw_texture_rect(_plate(ROAD), Rect2(Vector2(-160.0 - road_speed * (t - 31.86), -708.0), road_size), false)
	# A heel strike every 440 ms, followed by the trailing foot rolling off its toe.
	for i: int in [1, 0]:
		var since := fposmod(t - 32.0 - 0.44 * i + 0.44, 0.88) - 0.44
		var swing := smoothstep(-0.44, 0.0, since)
		var x := 745.0 - road_speed * (since + 0.88 * (1.0 - swing))
		var y := 542.0 + (32.0 if i != 1 else 0.0)
		var lift := 106.0 * sin(PI * swing)
		var scale_factor := 1.20 if i != 1 else 1.12
		var heel := Vector2(x, y - lift)
		var roll := 0.41 * (smoothstep(0.24, 0.44, since) + 1.0 - smoothstep(-0.44, -0.23, since))
		var angle := -0.22 * sin(PI * swing) + roll
		var tint := Color.WHITE if i != 1 else Color("b4a199")
		draw_texture_rect(_shadow, Rect2(x - 86, y - 26, 427, 51), false, Color(1, 1, 1, 0.95 - lift / 150.0))
		var pivot := Vector2(240 * scale_factor, 0)
		draw_set_transform(heel + pivot - pivot.rotated(angle), angle, Vector2.ONE * scale_factor)
		draw_texture_rect_region(_plate(BOOTS), Rect2(-37, -550, 285, 568), Rect2(858, 213, 285, 568), tint)
		draw_set_transform(Vector2.ZERO)
		if since >= 0.0 and since < 0.40:
			for j in 16:
				var age := since / 0.40
				var dust := heel + Vector2(-age * (84 + j * 8) + 61.0 * sin(j * 4.3),
					-95.0 * age * (1.0 - age) * (1.0 + sin(j * 5.4)))
				draw_circle(dust, 1.0 + (j % 4) * 0.68, Color(0.88, 0.66, 0.405, 0.76 * (1 - age)))

func _door() -> void:
	# The left panel slides across the opening. Tight crop keeps the latch below frame.
	var close := pow(smoothstep(38.49, 39.04, _time), 2.4)
	var approach := smoothstep(37.60, 38.88, _time)
	var region := Rect2(Vector2(346, 20).lerp(Vector2(475, 77), approach),
		Vector2(1152, 648).lerp(Vector2(912, 513), approach))
	var tint := Color.WHITE.lerp(Color("624d50"), close)
	draw_texture_rect_region(_plate(VILLAGER), Rect2(Vector2.ZERO, FRAME), region, tint)
	var width := 800.0 - region.position.x + 266.0 * close
	var scale_factor := FRAME.x / region.size.x
	var flame := (Vector2(826, 213) - region.position) * scale_factor
	var flicker := 0.21 + 0.065 * sin(_time * 16.4) + 0.055 * sin(_time * 23.7)
	draw_texture_rect(_mote, Rect2(flame - Vector2(124, 140), Vector2(248, 280)),
		false, Color(1, 0.66, 0.29, flicker * (1.0 - close)))
	draw_texture_rect_region(_plate(VILLAGER), Rect2(0, 0, width * scale_factor, FRAME.y),
		Rect2(800.0 - width, region.position.y, width, region.size.y), tint)

func _king() -> void:
	var t := _time - 47.46
	var snap := 1.0 - pow(1.0 - clampf(t / 0.42, 0.0, 1.0), 4.0)
	var zoom := 1.05
	var focus := Vector2(0.5, 0.50 - 0.042 * snap)
	var pulse := 0.92 + 0.046 * sin(11.0 * t) + 0.026 * sin(23.0 * t)
	_frame(_plate(SHADOW) if t < 0.31 else _plate(PRABU), zoom, focus, Color(1.0, pulse, pulse))
	_embers(1.0)
	var light := sin(PI * smoothstep(0.31, 0.88, t))
	var iris := CENTER + (Vector2(0.458, 0.232) - focus) * FRAME * zoom
	draw_texture_rect(_mote, Rect2(iris - Vector2(155, 9), Vector2(310, 18)),
		false, Color(1, 0.08, 0.025, 0.68 * light))
	draw_circle(iris + Vector2(9, -2), 3 * light, Color(1, 0.94, 0.81, light), true, -1, true)

func _embers(strength: float) -> void:
	for i in 48:
		var seed := float(i) * 4.181 + 2.3 * sin(i * 9.615)
		var age := fposmod(seed * 0.31 + _time * (0.23 + 0.14 * sin(seed)), 1.0)
		var path := Vector2(640 + 618 * sin(seed) + sin(age * 7 + seed) * 54, 754 - age * 780)
		var trail := Vector2(4 * sin(seed + age * 7), 1.0 + 7.5 * absf(sin(seed)))
		var heat := sin(age * PI) * strength
		draw_texture_rect(_mote, Rect2(path - Vector2(10, 10), Vector2(20, 20)), false, Color(1, 0.22, 0, heat * 0.48))
		draw_line(path, path + trail, Color(1, 0.61, 0.23, heat), 1.5, true)

func _flash(point: Vector2, strength: float) -> void:
	draw_texture_rect(_mote, Rect2(point - FRAME, FRAME * 2.0), false, Color(1, 0.89, 0.59, strength))

func _title() -> void:
	var reveal := smoothstep(54.60, 55.04, _time)
	draw_rect(Rect2(Vector2.ZERO, FRAME), Color("0b1019"))
	_flash(Vector2(640, 335), 0.105)
	_embers(0.42)
	var logo_size := _plate(LOGO).get_size() * (0.70 + 0.10 * exp(-(_time - 54.6) * 4.5))
	var center := Vector2(640, 322)
	draw_texture_rect(_plate(LOGO), Rect2(center - logo_size * 0.5, logo_size), false, Color(1, 1, 1, reveal))
	var glint := smoothstep(54.72, 55.84, _time)
	var point := Vector2(320.0 + glint * 685.0, 421.0 + 9.0 * glint)
	draw_texture_rect(_mote, Rect2(point - Vector2(87, 11), Vector2(174, 22)), false,
		Color(1, 0.92, 0.63, 0.62 * sin(PI * glint)))
