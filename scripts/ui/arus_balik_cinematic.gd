extends Control
## Sembada's Chapter 5 finisher. The bill leads the wave through each living target.

signal finished
signal impact(index: int)
signal released
signal landed

const FRAME := Vector2(1280, 720)
const GOLD := Color("ffdb82")
const FOAM := Color("baffff")
const SURF := Color("2fe5dc")
const Stage := preload("res://scripts/ui/arus_balik_stage.gd")
const EXIT := 15.0
const STRIKE := Stage.LAST_HIT
const LAND := 13.45
const BILL := Vector2(0.997, 0.213)
const TITLE := "Tombak Arus Balik"
const VO_START := 2.08
const VO_SECOND_LINE := 2.33
const THROW := 5.30
const PLUNGE := 5.85
const TIDE := preload("res://assets/ui/battle/arus_balik/tide.tres")
const VOICE_STREAM := preload("res://assets/ui/battle/arus_balik/sembada_ultimate_vo.mp3")
const Water := preload("res://scripts/ui/arus_balik_water.gd")

var _arena := Stage.new()
var _water := Water.new()
var _sea := Node2D.new()
var _crests := Node2D.new()
var _sea_material := TIDE.duplicate() as ShaderMaterial
var _foam_material := TIDE.duplicate() as ShaderMaterial
var _art: Dictionary
var _poses: Dictionary
var _glyphs: PackedStringArray
var _font: Font
var _glyph_font: Font
var _audio: Node
var _clock := 0.0
var _targets: Dictionary
var _sound: AudioStreamPlayer
var _voice: AudioStreamPlayer
var _ducked := false

# Rasterize the two outlined fonts behind the arena, before their first visible frame.
static func prewarm(host: Node, title_font: Font, script_font: Font, glyphs: PackedStringArray) -> void:
	Water.warm_bubbles()
	var proof := Control.new()
	proof.mouse_filter = Control.MOUSE_FILTER_IGNORE
	proof.z_index = -4000
	proof.position = Vector2(60, 100)
	host.add_child(proof)
	var patch := ColorRect.new()
	patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	patch.size = Vector2(4, 4)
	patch.material = TIDE
	proof.add_child(patch)
	var shore := ColorRect.new()
	shore.size = patch.size
	shore.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = Stage.WASH
	mat.set_shader_parameter("flow", TIDE.get_shader_parameter("flow"))
	shore.material = mat
	proof.add_child(shore)
	proof.draw.connect(func():
		for glyph in glyphs:
			proof.draw_string_outline(script_font, Vector2.ZERO, glyph, HORIZONTAL_ALIGNMENT_CENTER, 66, 46, 7)
			proof.draw_string(script_font, Vector2.ZERO, glyph, HORIZONTAL_ALIGNMENT_CENTER, 66, 46)
		proof.draw_string_outline(title_font, Vector2.ZERO, TITLE, HORIZONTAL_ALIGNMENT_CENTER, 730, 55, 7)
		proof.draw_string(title_font, Vector2.ZERO, TITLE, HORIZONTAL_ALIGNMENT_CENTER, 730, 55))

func play(art: Dictionary, poses: Dictionary, glyphs: PackedStringArray, font: Font,
		glyph_font: Font, audio: Node, targets: Dictionary) -> void:
	name = "ArusBalikCinematic"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = FRAME
	z_index = 490
	_art = art
	_poses = poses
	_glyphs = glyphs
	_font = font
	_glyph_font = glyph_font
	_targets = targets
	_audio = audio
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_arena.set_up(art, targets, TIDE.get_shader_parameter("flow"))
	_crests.show_behind_parent = true
	_sea.show_behind_parent = true
	_sea.material = _sea_material
	_sea.draw.connect(_draw_ocean)
	add_child(_sea)
	_foam_material.set_shader_parameter("breaker", true)
	_crests.material = _foam_material
	_crests.draw.connect(_draw_crests)
	add_child(_crests)
	_sound = AudioStreamPlayer.new()
	_sound.stream = preload("res://assets/ui/battle/arus_balik/pasang.ogg")
	add_child(_sound)
	_voice = AudioStreamPlayer.new()
	_voice.name = "SembadaVoice"
	_voice.stream = VOICE_STREAM
	add_child(_voice)
	_update_audio_mix()
	if is_instance_valid(_audio):
		_audio.call("_set_vo_duck", true)
		_ducked = true
	_sound.play()
	set_process(true)

func _exit_tree() -> void:
	if _ducked and is_instance_valid(_audio):
		_audio.call("_set_vo_duck", false)

func _process(delta: float) -> void:
	var previous := _clock
	_clock = minf(EXIT, _clock + delta)
	if EXIT - _clock < 0.000001:
		_clock = EXIT
	_arena.update(_clock)
	_update_audio_mix()
	if previous < VO_START and _clock >= VO_START:
		_voice.play(_clock - VO_START)
	if previous < THROW and _clock >= THROW:
		released.emit()
	if previous < LAND and _clock >= LAND:
		landed.emit()
	for index: int in _arena.order:
		var at: float = _arena.score[index]
		if previous < at and _clock >= at:
			impact.emit(index)
	_sea_material.set_shader_parameter("reveal", _cover(_clock))
	_sea_material.set_shader_parameter("sec", _clock)
	_sea_material.set_shader_parameter("dive", _submersion(_clock))
	_foam_material.set_shader_parameter("sec", _clock)
	_sea.queue_redraw()
	_crests.queue_redraw()
	queue_redraw()
	if _clock >= EXIT:
		set_process(false)
		_arena.restore()
		finished.emit()

func _update_audio_mix() -> void:
	var master := 1.0
	var effects := 1.0
	var dialogue := 0.5
	if is_instance_valid(_audio):
		master = _audio.master_vol
		effects = _audio.sfx_vol
		dialogue = _audio.vo_vol
	_voice.volume_db = linear_to_db(maxf(0.00001, master * dialogue * 2.0))
	var take_time := _clock - VO_START
	var first_line := smoothstep(-0.12, 0.0, take_time) * (1.0 - smoothstep(1.76, 2.00, take_time))
	var second_line := smoothstep(VO_SECOND_LINE - 0.19, VO_SECOND_LINE, take_time) \
		* (1.0 - smoothstep(3.81, 4.14, take_time))
	# Make room for the spoken lines and restore the surge before the marlin hits.
	var duck_db := 8.0 * maxf(first_line, second_line) * smoothstep(0.0, 0.5, dialogue)
	_sound.volume_db = linear_to_db(maxf(0.00001, master * effects)) - duck_db

func _inscription(font: Font, words: String, baseline: Vector2, width: float, pixels: int, color: Color) -> void:
	draw_string_outline(font, baseline, words, HORIZONTAL_ALIGNMENT_CENTER, width, pixels, 7,
		Color(0.01, 0.05, 0.09, color.a))
	draw_string(font, baseline, words, HORIZONTAL_ALIGNMENT_CENTER, width, pixels, color)

func _submersion(t: float) -> float:
	return smoothstep(6.00, 6.19, t) * (1.0 - smoothstep(9.18, 9.43, t))

func _cover(t: float) -> float:
	return smoothstep(0.60, 1.68, t) * (1.0 - smoothstep(10.31, 10.96, t))

func _draw_ocean() -> void:
	var t := _clock
	var cover := _cover(t)
	if cover <= 0.0:
		return
	var dive := _submersion(t)
	var push := smoothstep(1.0, 4.4, t)
	var follow := smoothstep(5.16, 6.04, t)
	var surge := smoothstep(9.10, 10.84, t)
	var extent := FRAME * (1.10 + 0.16 * push + 0.13 * surge)
	var back := (FRAME - extent) * 0.5 + Vector2(26.0 + 67.0 * push - 196.0 * follow - 86.0 * surge, -35.0 * push - 35.0 * dive)
	_water.ocean(_sea, _art.sea, Rect2(back, extent), t, 1.0, dive)

func _draw_crests() -> void:
	var t := _clock
	var a := smoothstep(1.20, 1.85, t) * (1.0 - smoothstep(5.25, 5.91, t))
	if a > 0.0:
		_water.breaker(_crests, _art.wave, Rect2(-650 + 129 * t, 380, 922, 349), t, a)
	if t >= 9.13 and t < 10.90:
		var run := smoothstep(9.14, 10.94, t)
		_water.breaker(_crests, _art.wave, Rect2(-400 + 644 * run, 325, 1210, 448), t,
			smoothstep(9.16, 9.53, t) * (1.0 - smoothstep(10.31, 10.90, t)))

func _draw() -> void:
	var t := _clock
	if t < 2.40:
		_gather(t)
	elif t < 4.40:
		_cutin(t)
	elif t < 6.15:
		_launch(t)
	if t > 5.85 and t < 10.97:
		_crossing(t)
	if t >= 10.30:
		_breakers(t)
	if t > 13.04:
		_return(t)
	if t < 5.85:
		_spray(t, 0.58 * _cover(t), false)
		_sweep(t - 2.40, false)
		_sweep(t - 4.40, true)

func _glow(p: Vector2, radius: Vector2, color: Color) -> void:
	draw_texture_rect(_art.glow, Rect2(p - radius, radius * 2.0), false, color)

func _flare(p: Vector2, size: float) -> void:
	if size > 0.7:
		_glow(p, Vector2(3.2, 2.0) * size, Color(1.0, 0.63, 0.1, 0.47))
		_glow(p, Vector2(1.2, 1.2) * size, Color(1.0, 0.93, 0.51, 0.98))
		_glint(p, size)

func _sweep(dt: float, right: bool) -> void:
	dt *= 1.46 if right else 1.1
	if absf(dt) >= 0.255:
		return
	var phase := (dt + 0.255) / 0.51
	var axis := 1.0 if right else -1.0
	var mid := Vector2(640 + 4030 * dt * axis, 874)
	_water.crown(self, _art.buih, mid, 2390, 1250, phase, 0.94)
	var blend := 1.0 - smoothstep(0.0, 0.14, absf(dt))
	_glow(mid - Vector2(125 * axis, 458), Vector2(1140, 716), Color(FOAM, 0.94 * blend))

func _cell(key: String, frame: int, cols: int, side: int, where: Vector2,
		pivot: Vector2, factor: float, tilt := 0.0, alpha := 1.0) -> void:
	var src := Rect2((frame % cols) * side, floori(float(frame) / cols) * side, side, side)
	draw_set_transform(where, tilt, Vector2.ONE * factor)
	draw_texture_rect_region(_art[key], Rect2(-pivot, src.size), src, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)

func _gather(t: float) -> void:
	var foot := _arena.at(_arena.origin)
	var zoom := _arena.stage.scale.x
	var press := smoothstep(0.0, 0.49, t) * (1.0 - smoothstep(0.49, 0.94, t))
	var prepare := smoothstep(0.87, 2.34, t)
	var base := foot + Vector2(34 * prepare, 20 * prepare)
	_glow(base, Vector2(125, 14) * zoom, Color(0.0, 0.045, 0.08, 0.74))
	var stance := "guard" if t < 0.53 else "brace"
	var k := zoom * 0.335 + 0.21 * prepare
	if t < 1.27:
		var scale_xy := Vector2(1.0, 1.0 - 0.049 * press) * k
		draw_set_transform(foot, 0.025 * press, scale_xy)
		draw_texture_rect(_poses[stance], Rect2(-367, -415, 734, 417), false)
		draw_set_transform(Vector2.ZERO)
	else:
		var frame := 0 if t < 1.91 else 1
		var pivot := Vector2(250, 466) if frame == 0 else Vector2(246, 459)
		var tip := Vector2(450, 174) if frame == 0 else Vector2(473, 328)
		var angle := 0.022 * sin(t * 6.0)
		_cell("lontar", frame, 3, 512, base, pivot, k, angle)
		var point := base + (tip - pivot).rotated(angle) * k
		_glyphs_in(t, point)
	if t > 0.39:
		for i in 4:
			var flow := fposmod((t - 0.39) * 0.91 + 0.25 * i, 1.0)
			_water.ripple(self, base, 32.0 + 395.0 * flow, t * 4.0 + i,
				sin(flow * PI) * smoothstep(0.39, 0.69, t))
		_water.crown(self, _art.buih, base, 446, 84, (t - 0.44) / 0.96)

func _glyphs_in(t: float, point: Vector2) -> void:
	for i in _glyphs.size():
		var enter := smoothstep(1.27 + i * 0.10, 1.54 + i * 0.10, t)
		var pull := smoothstep(1.96 + 0.048 * i, 2.31 + 0.048 * i, t)
		var start := Vector2(733.0 + i * 91.0, 370.0 - 89.0 * sin(PI * i / 4.0))
		var pos := start.lerp(point, pull) + Vector2(0.0, (1.0 - enter) * 184.0 - sin(PI * pull) * 44.0)
		var alpha := enter * (1.0 - smoothstep(0.75, 1.0, pull))
		_water.ripple(self, Vector2(start.x, 570 + i * 9), enter * 84, 7.0 * t + i, alpha)
		_glow(pos, Vector2(110, 110), Color(0.0, 0.11, 0.18, 0.81 * alpha))
		_inscription(_glyph_font, _glyphs[i], pos - Vector2(33, -11), 66, 46, Color(GOLD, alpha))
	_flare(point, smoothstep(1.89, 2.39, t) * 82.0)

func _cutin(t: float) -> void:
	# Key the portrait to the shaft, allowing a deliberate pull through the elbows.
	var frame := 0 if t < 2.91 else (1 if t < 3.81 else (2 if t < 4.19 else 3))
	var breathe := smoothstep(2.4, 3.76, t)
	var wind := smoothstep(3.75, 4.36, t)
	var factor := 1.625 + 0.037 * breathe - 0.023 * wind
	var left := -178.0 - 32.0 * breathe + 142.0 * wind
	var shaft := Vector2(left, 649.0 - 4.0 * breathe + 6.0 * wind)
	var offset := shaft - Vector2(0, 391) * factor
	draw_rect(Rect2(Vector2.ZERO, FRAME), Color(0.01, 0.055, 0.11, 0.32))
	_glow(Vector2(343, 311), Vector2(590, 530), Color(0.04, 0.87, 0.86, 0.51))
	draw_set_transform(offset, 0, Vector2.ONE * factor)
	_water.portrait(self, _art.siaga, frame, t)
	draw_set_transform(Vector2.ZERO)
	var light := smoothstep(2.51, 4.24, t)
	_flare(shaft + Vector2(lerpf(301, 770, light), 0) * factor, 39 * sin(PI * light))
	var fade := smoothstep(2.62, 2.92, t) * (1.0 - smoothstep(3.70, 4.00, t))
	var center := Vector2(945 + 13 * (1.0 - fade), 348 - 15 * breathe)
	_glow(center, Vector2(506, 202), Color(0.003, 0.04, 0.092, fade))
	_inscription(_font, TITLE, center - Vector2(365, 0), 730, 55, Color(GOLD, fade))
	for i in _glyphs.size():
		_inscription(_glyph_font, _glyphs[i], center + Vector2(-183 + i * 75, 60), 66, 46, Color(FOAM, fade))
	_speed_lines(t, 0.46 * wind, 0.22)

const RELEASE_HIP := Vector2(484, 330)
const RELEASE_ANGLE := 0.17
const RELEASE_SCALE := 0.90
const RELEASE_PIVOT := Vector2(220, 285)
const RELEASE_TIP := Vector2(482, 162)
const SPLASH := Vector2(972, 552)

func _release_point() -> Vector2:
	return RELEASE_HIP + (RELEASE_TIP - RELEASE_PIVOT).rotated(RELEASE_ANGLE) * RELEASE_SCALE

func _launch(t: float) -> void:
	var lift := smoothstep(4.68, 5.30, t)
	var rise := smoothstep(4.65, 5.06, t)
	var turn := smoothstep(5.03, THROW, t)
	var foot := Vector2(362, 588)
	if t < 4.72:
		var frame := 1 if t < 4.57 else 2
		var pivot := Vector2(246, 459) if frame == 1 else Vector2(212, 469)
		_cell("lontar", frame, 3, 512, foot, pivot, 1.02, 0.046 - 0.11 * rise)
	elif t < THROW:
		var frame := 3 if t < 4.89 else (4 if t < 5.12 else 5)
		var pivot := Vector2(247, 263) if frame == 3 else (Vector2(247, 246) if frame == 4 else RELEASE_PIVOT)
		var hip := Vector2(387, 389).lerp(RELEASE_HIP, lift) - Vector2(0, 78 * sin(PI * lift))
		_cell("lontar", frame, 3, 512, hip, pivot, lerpf(1.0, RELEASE_SCALE, lift), lerpf(-0.11, RELEASE_ANGLE, turn))
	else:
		var p := clampf((t - THROW) / (PLUNGE - THROW), 0.0, 1.0)
		var falling := t >= 5.51
		var hip := RELEASE_HIP + Vector2(87 * p - 653 * p * p, 35 * p + 218 * p * p)
		var pivot := Vector2(420, 436) if falling else Vector2(480, 401)
		_cell("throw", int(falling), 2, 887, hip, pivot, 0.49 - 0.12 * p, 0.09 * sin(PI * p))
		var tip := _release_point().bezier_interpolate(_release_point() + Vector2(81, 44), SPLASH - Vector2(106, 160), SPLASH, p)
		var angle := RELEASE_ANGLE + atan2(114.0, 335.0) + 0.493 * p
		if t < PLUNGE:
			_spear(tip, angle, 318 + 84 * p, 1.0)
			_speed_lines(t, sin(PI * p), -1.8)
	_water.crown(self, _art.buih, foot - Vector2(45, 0), 663, 211, (t - 4.62) / 0.93)
	_water.plunge(self, foot, t - 4.67)

func _spear(tip: Vector2, pitch: float, length: float, alpha: float) -> void:
	draw_set_transform(tip, pitch)
	draw_texture_rect(_art.spear, Rect2(-length, -0.06 * length, length, 0.12 * length), false,
			Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)
	_flare(tip, 32.0 * alpha)

func _dive_tip(t: float) -> Vector2:
	# The lens follows the metal below the surface before the fish banks upward.
	if t <= 6.13:
		return SPLASH + Vector2(284, 425) * (t - PLUNGE)
	if t <= 7.56:
		var p := (t - 6.13) / 1.43
		return Vector2(495, 85).bezier_interpolate(Vector2(646, 317), Vector2(716, 463), Vector2(836, 500), p)
	if t <= 9.35:
		var p := (t - 7.56) / 1.79
		return Vector2(836, 500).bezier_interpolate(Vector2(965, 546), Vector2(1090, 302), Vector2(982, 107), p)
	return Vector2(982, 107).bezier_interpolate(Vector2(1146, 22), Vector2(888, 372), Vector2(544, 811),
			clampf((t - 9.35) / 1.51, 0.0, 1.0))

func _crossing(t: float) -> void:
	var point := _dive_tip(t)
	var dive := _submersion(t)
	if dive > 0.0:
		_water.shoal(self, t, dive * (1.0 - smoothstep(7.50, 8.19, t)))
		var shadow := smoothstep(6.46, 7.26, t) * (1.0 - smoothstep(7.26, 7.82, t))
		if shadow > 0.0:
			var shadow_tip := point + Vector2(110, 165) * (1.0 - smoothstep(6.63, 7.66, t))
			_water.sail(self, _art.layar, shadow_tip, 804.0, 0.31, 0, t, Color(0.005, 0.061, 0.16, 0.79 * shadow))
		_water.bubbles(self, point, t - 1.05, dive)
	if t < 7.61:
		var fall := smoothstep(6.13, 7.61, t)
		var angle := lerpf(0.99, 0.33, fall)
		_spear(point, angle, 402.0 + 151.0 * fall, 1.0)
		var flash := smoothstep(7.24, 7.61, t)
		_glow(point - Vector2.from_angle(angle) * 253, Vector2(630, 340) * flash, Color(FOAM, flash))
		_flare(point, 152 * flash)
	else:
		_breach(t, point)
	if t < 6.39:
		if t < 6.15:
			_water.plunge(self, SPLASH, t - PLUNGE)
		_water.crown(self, _art.buih, SPLASH, 835, 373, (t - PLUNGE) / 0.72)
		_lens(t - 6.13, SPLASH.x)
	if absf(t - 9.35) < 0.43:
		_lens(t - 9.35, point.x - 267)

func _lens(age: float, x: float) -> void:
	var phase := (age + 0.28) / 0.71
	if phase < 0.0 or phase > 1.0:
		return
	var k := 1.0 - smoothstep(0.0, 0.205, absf(age))
	_water.crown(self, _art.buih, Vector2(x - 211.0 * phase, 834), 2560, 1660, phase, 0.99)
	_glow(Vector2(640, 294), Vector2(1530, 963), Color(FOAM, k))
	_spray(_clock, k, true)

func _breach(t: float, point: Vector2) -> void:
	var rise := smoothstep(7.61, 9.36, t)
	var bank := smoothstep(9.52, 10.58, t)
	var flash := 1.0 - smoothstep(7.61, 7.94, t)
	var pitch := 0.33 - 0.87 * rise + 1.22 * bank
	var width := 803.0 + 191.0 * rise + 378.0 * smoothstep(8.54, 9.29, t) - 448.0 * smoothstep(9.32, 9.88, t)
	var frame := 0 if t < 8.13 or t > 10.04 else (2 if t >= 8.85 and t < 9.35 else 1)
	var submerge := smoothstep(10.05, 10.54, t)
	point.y += 398.0 * submerge
	_water.sail(self, _art.layar, point, width, pitch, frame, t, Color(1, 1, 1, 1.0 - submerge))
	_flare(point, (43.0 + 111.0 * flash) * (1.0 - submerge))
	_glow(point - Vector2(271, 32), Vector2(690, 410), Color(FOAM, flash))
	_speed_lines(t, 0.55 * rise * (1.0 - bank), -pitch * 3.1)
	if t > 9.26:
		_water.crown(self, _art.buih, Vector2(481, 663), 1464, 471, (t - 9.26) / 1.31)
		_water.plunge(self, Vector2(590, 596), t - 9.35)
		var surge := smoothstep(9.56, 10.52, t)
		_water.breaker(self, _art.wave, Rect2(-385 + 519 * surge, 530 - 344 * surge, 1501, 685),
				t, 1.0 - smoothstep(10.46, 10.93, t))
		_spray(t, 0.82 * (1.0 - bank), true)

func _breakers(t: float) -> void:
	if _arena.order.is_empty() or t >= 13.76:
		return
	var first: int = _arena.order.front()
	var start: float = _arena.score[first]
	var touch := _arena.bill(t)
	var surge := smoothstep(start - 0.60, start - 0.06, t)
	var drain := 1.0 - smoothstep(12.84, 13.27, t)
	var front := _arena.ground(first)
	var skim := smoothstep(10.40, start - 0.14, t)
	var track := Vector2(43, 692).lerp(front + Vector2(80, 9), skim)
	var trace := smoothstep(10.57, 10.88, t) * (1.0 - smoothstep(start - 0.45, start - 0.16, t))
	if trace > 0:
		_glow(track, Vector2(367, 42), Color(SURF, trace * 0.67))
		_water.ripple(self, track, 277.0 * skim, 8.0 * t, trace)
		# A narrow slice of the real embroidered dorsal fin passes under the foam.
		var height := 72.0 * sin(PI * skim)
		if height > 1.0:
			var crest := track - Vector2(155, height)
			draw_texture_rect_region(_art.marlin, Rect2(crest, Vector2(180, height)),
				Rect2(440, 0, 455, height * 2.57), Color(0.67, 0.98, 1.0, trace))
			_water.ripple(self, track - Vector2(85,0), 143, t * 11, trace)
		_flare(track, 25.0 * trace)
	for i: int in _arena.order:
		var foot := _arena.ground(i)
		var age: float = t - _arena.score[i]
		var weight := smoothstep(-0.75, -0.04, age) * (1.0 - smoothstep(0.0, 0.48, age))
		_glow(foot, Vector2(153, 28), Color(0.003, 0.032, 0.073, weight))
		_water.ripple(self, foot, 158 * weight, 9 * t, weight)
		_water.crown(self, _art.buih, foot, 544, 399 if i == _arena.order.back() else 287, age / 0.83)
	if surge * drain > 0.0:
		var width := 1054.0 + 108.0 * surge
		var size := Vector2(width, width * 0.563)
		var fish := Rect2(-BILL * size, size)
		draw_set_transform(touch, 0.28)
		_water.swim(self, _art.marlin, fish, t, Color(1, 1, 1, surge * drain))
		draw_set_transform(Vector2.ZERO)
		_flare(touch, 40.0 * drain)
		_water.breaker(self, _art.wave, Rect2(touch.x - 1285, 403, 1262, 385), t, surge * drain)
	for i: int in _arena.order:
		_arena.react(self, _art, i, t)
		var age: float = t - _arena.score[i]
		if age >= 0.0 and age < 0.91:
			var contact := _arena.at(_targets[i])
			_splash(contact, age)
			_flare(contact, (119.0 if i == _arena.order.back() else 73.0) * (1.0 - smoothstep(0.0, 0.19, age)))
			_water.crown(self, _art.buih, _arena.ground(i), 691, 163, age / 0.84)
	if t >= STRIKE and t < STRIKE + 0.27:
		var kick := 1.0 - smoothstep(STRIKE, STRIKE + 0.27, t)
		draw_rect(Rect2(Vector2.ZERO, FRAME), Color(FOAM, 0.27 * kick))

func _return(t: float) -> void:
	var base := _arena.at(_arena.origin)
	var z := _arena.stage.scale.x
	var k := z * 0.213
	var drop := clampf((t - 13.04) / (LAND - 13.04), 0.0, 1.0)
	var settle := smoothstep(13.59, 13.99, t)
	var foot := base - Vector2(77, 634) * (1.0 - drop * drop)
	var grip := Vector2(488, 350) - Vector2(349, 685)
	var palm := (Vector2(542, 470) - Vector2(350, 685)).rotated(-0.074 * settle)
	var receive := base + palm.lerp(grip, smoothstep(14.18, 14.30, t)) * k
	var travel := clampf((t - 13.05) / 1.25, 0.0, 1.0)
	var path := Vector2(1316, 573).bezier_interpolate(Vector2(1051, 658), Vector2(739, 570), receive, travel)
	_glow(base, Vector2(107, 15) * z, Color(0.01, 0.026, 0.057, drop * 0.79))
	if t < LAND:
		_cell("throw", 1, 2, 887, foot - Vector2(0, 68 * z), Vector2(420, 436), z * 0.17)
	elif t < 13.78:
		var compress := sin(PI * (t - LAND) / 0.33)
		var scale_xy := Vector2(1.0, 1.0 - 0.07 * compress) * z * 0.335
		draw_set_transform(base, 0.0, scale_xy)
		draw_texture_rect(_poses.land, Rect2(-367, -415, 734, 417), false)
		draw_set_transform(Vector2.ZERO)
	elif t < 14.30:
		_cell("tangkap", 0, 3, 724, base, Vector2(350, 685), k, -0.074 * settle)
	elif t < 14.58:
		_cell("tangkap", 1, 3, 724, base, Vector2(349, 685), k, 0.043 * sin(PI * (t - 14.30) / 0.28))
	else:
		_cell("tangkap", 2, 3, 724, base, Vector2(361, 685), k, 0.078 * (1.0 - smoothstep(14.58, 14.99, t)))
	_water.plunge(self, base, t - LAND)
	_water.crown(self, _art.buih, base, 507, 113, (t - LAND) / 0.73)
	if travel < 1.0:
		var emerge := smoothstep(13.70, 14.19, t)
		var angle := lerpf(-0.035, -0.541, emerge)
		var tip := path + Vector2.from_angle(angle) * 245.0 * k
		_glow(path, Vector2(303, 47), Color(GOLD, 0.74 * (1.0 - emerge)))
		_water.ripple(self, path, 177.0, t * 7.9, 1.0 - emerge)
		_water.crown(self, _art.buih, path + Vector2(0, 31), 374, 133, (t - 13.33) / 0.97)
		if emerge > 0.0:
			_spear(tip, angle, 641 * k, emerge)
	if t >= 14.30:
		_flare(receive, 53 * (1.0 - smoothstep(14.30, 14.45, t)))

func _splash(point: Vector2, age: float) -> void:
	var k := 1.0 - smoothstep(0.12, 1.03, age)
	var origin := point + Vector2(0, 64)
	# Batch the thin spray and heavier foam separately while several hits overlap.
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	for layer in 2:
		points.clear()
		colors.clear()
		for i in range(layer, 40, 2):
			var angle := -2.7 + 2.54 * fposmod(i * 0.618, 1.0)
			var velocity := Vector2.from_angle(angle) * (190.0 + fposmod(i * 97.0, 433.0))
			var p := origin + velocity * age + Vector2(0.0, 465.0 * age * age)
			if p.y >= origin.y:
				continue
			var trail := minf(age, (0.052 + 0.008 * (i % 6)) * k)
			var prev := age - trail
			points.append(origin + velocity * prev + Vector2(0.0, 465.0 * prev * prev))
			points.append(p)
			var tint := GOLD if i % 5 == 0 else (SURF if layer else FOAM)
			colors.append(Color(tint, k * (0.84 if layer else 0.98)))
		if not points.is_empty():
			draw_multiline_colors(points, colors, 2.0 + layer * 2.5, true)
	_glint(point, 75.0 * (1.0 - smoothstep(0.03, 0.32, age)))

func _glint(point: Vector2, radius: float) -> void:
	if radius < 1.0:
		return
	# Triangulate a fixed local shape, even at the very end of a fading spark.
	draw_set_transform(point, -0.16, Vector2.ONE * radius)
	for i in 4:
		var axis := Vector2.from_angle(PI * 0.5 * i)
		var width := axis.orthogonal() * 0.102
		draw_colored_polygon(PackedVector2Array([width, axis, -width, -axis * 0.14]), Color("fff8c8"))
	draw_set_transform(Vector2.ZERO)

func _spray(t: float, alpha: float, foreground: bool) -> void:
	for i in 68:
		var travel := fposmod(i * 0.61 + t * (0.21 + (i % 7) * 0.052), 1.0)
		var pos := Vector2(fposmod(i * 123.1 + travel * 293, 1290), 730 - 760 * travel)
		var radius := 1.0 + (i % 4) * (0.69 if foreground else 0.38)
		var color := GOLD if i % 5 == 0 else FOAM
		draw_circle(pos, radius, Color(color, alpha * sin(travel * PI) * 0.77), true, -1, true)

func _speed_lines(t: float, alpha: float, slope: float) -> void:
	for i in 38:
		var x := fposmod(i * 77.13 + t * (1290 + (i % 7) * 174), 1710) - 260
		var y := fposmod(i * 91.0, 215.0) + (535.0 if i % 2 else 0.0)
		var tip := Vector2(x, y - (x - 640.0) * slope * 0.17)
		var tail := tip - Vector2(1, -0.17 * slope) * (82 + (i % 6) * 40)
		draw_line(tail, tip, Color(FOAM if i % 3 else GOLD, 0.5 * alpha), 1.0 + i % 3, true)
