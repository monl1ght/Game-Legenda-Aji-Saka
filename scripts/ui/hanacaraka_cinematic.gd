extends Control
class_name HanacarakaCinematic
## Sabda Pusaka Agung. The eclipse, puppets, light paths and camera share one clock.
## battle_scene retains ownership of targeting, hitstop and all damage.

signal released
signal impact(beat: int, contact: Vector2, direction: Vector2)
signal returning

const BattleVFX = preload("res://scripts/ui/battle_vfx.gd")
const Strike = preload("res://scripts/ui/hanacaraka_strike.gd")
const Rig = preload("res://scripts/ui/hanacaraka_rig.gd")
const Light = preload("res://scripts/ui/hanacaraka_light.gd")
const SKY := preload("res://assets/ui/battle/hanacaraka/gerhana.tres")
const VOICE_KEY := "battle_hanacaraka_aji"
const VOICE_START := 1.32
const RELEASE_AT := 8.66
const DURATION := 16.0
const FRACTURE := 12.0
const LAND := 13.42
const CAST := 13.62
const FINAL_HIT := 14.48
const RETURN := 15.30
const FADE := 15.74
const FRAME := Vector2(1280.0, 720.0)
const ECLIPSE := Vector2(640.0, 281.5)
const FLOOR_SHIFT_Y := 198.0
const GOLD := Color("ffbf4e")
const HOT := Color("fff4bf")
const FIRE := Color("ff5818")
const INK := Color("140c1b")
const TITLE := "Hanacaraka"
const SUBTITLE := "SABDA PUSAKA AGUNG"
const CUES := [1.46, 1.88, 2.30, 2.80, 3.34]
# Eyes and palm light in the four equal cells of aji_dorong.png.
const EYES := [Vector2(363, 170), Vector2(350, 157), Vector2(341, 148), Vector2(311, 144)]
const PALMS := [Vector2(355, 293), Vector2(395, 272), Vector2(496, 220), Vector2(514, 176)]
const WING_TIPS := [Vector2(-438, 98), Vector2(-527, -87), Vector2(302, -132), Vector2(532, -54), Vector2(429, 124)]

var _stage: Control
var _actor: Dictionary
var _enemy_roots: Array = []
var _strike := Strike.new()
var _art: Dictionary
var _glyphs: PackedStringArray
var _font: Font
var _display: Font
var _kelir: TextureRect
var _sky := SKY.duplicate() as ShaderMaterial
var _light := Light.new()
var _rig := Rig.new()
var _glow: Texture2D
var _audio: Node
var _voice_player: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []
var _ducking := false
var _release_at := RELEASE_AT
var _last_t := 0.0
var _t := 0.0
var _home: Vector2
var _sun := ECLIPSE
var _camera := 1.0
var _pulse := 0.0
var _original_tints: Array[Color] = []

static func prewarm(host: Node, display: Font, aksara: Font, glyphs: PackedStringArray) -> void:
	Rig.warm()
	var proof := Node2D.new()
	proof.z_index = -4000
	proof.position = Vector2(50, 150)
	host.add_child(proof)
	var sky := ColorRect.new()
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.size = Vector2(5, 5)
	sky.material = SKY
	proof.add_child(sky)
	var rim := ColorRect.new()
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rim.size = Vector2(3.0, 3.0)
	var rim_mat := ShaderMaterial.new()
	rim_mat.shader = Strike.REACTION_LIGHT
	rim.material = rim_mat
	proof.add_child(rim)
	# Compile the combat screen pass before the first real impact.
	var impact := ColorRect.new()
	impact.mouse_filter = Control.MOUSE_FILTER_IGNORE
	impact.size = Vector2(3, 3)
	var mat := ShaderMaterial.new()
	mat.shader = BattleVFX.CLIMAX_SCREEN_SHADER
	impact.material = mat
	proof.add_child(impact)
	proof.draw.connect(func():
		var serif: Font = host.get_node("/root/Game").serif
		if serif:
			serif.draw_string_outline(proof.get_canvas_item(), Vector2.ZERO, "-0123456789", HORIZONTAL_ALIGNMENT_LEFT, -1, 38, 7)
			serif.draw_string(proof.get_canvas_item(), Vector2.ZERO, "-0123456789", HORIZONTAL_ALIGNMENT_LEFT, -1, 38)
		for text in glyphs:
			for px in [40, 54]:
				proof.draw_string_outline(aksara, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_CENTER, 96, px, 5)
				proof.draw_string(aksara, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_CENTER, 96, px)
		for line in [TITLE, SUBTITLE]:
			var px := 76 if line == TITLE else 23
			proof.draw_string_outline(display, Vector2.ZERO, line, HORIZONTAL_ALIGNMENT_CENTER, 535, px, 7)
			proof.draw_string(display, Vector2.ZERO, line, HORIZONTAL_ALIGNMENT_CENTER, 535, px)
		proof.draw_texture_rect(Rig.WING, Rect2(0, 0, 8, 5), false))

func play(stage: Control, actor: Dictionary, art: Dictionary, glyphs: PackedStringArray,
		font: Font, vfx: BattleVFX, audio: Node, mark_targets: Callable,
		effects: Control, display_font: Font, targets: Array[Dictionary]) -> void:
	name = "HanacarakaCinematic"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 520
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_stage = stage
	_stage.pivot_offset = Vector2.ZERO
	_actor = actor
	_home = actor["home"] + Vector2(float(actor["w"]) * 0.5, float(actor["h"]))
	for target in targets:
		_enemy_roots.append(target["root"])
	for i in targets.size():
		var ray := Vector2(263.0 if targets.size() == 1 else 167.0, 197.0 + 28.0 * i)
		_strike.add_target(targets[i], _hit_time(i), art.get("reaction"), ray)
	_original_tints.append(actor["root"].modulate)
	for r in _enemy_roots: _original_tints.append(r.modulate)
	_actor["root"].modulate.a = 0.0
	_art = art
	_glyphs = glyphs
	_font = font
	_display = display_font if display_font else font
	_audio = audio
	_glow = vfx.get_soft_orb_tex()
	Rig.warm()
	_kelir = TextureRect.new()
	_kelir.name = "KelirGerhana"
	_kelir.z_as_relative = false
	_kelir.z_index = 4
	_kelir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kelir.texture = art["kelir"]
	_kelir.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_kelir.size = FRAME
	_kelir.material = _sky
	add_child(_kelir)
	_prepare_voice()
	for i in 4:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_sfx.append(player)
	_set_bgm_duck(true)
	_animate(0.0)
	# One clock covers the presentation, all enemy hits and the camera return.
	# Brief hitstops slow the arena particles. Pausing still freezes this bound tween.
	var timeline := create_tween().set_parallel(true).set_pause_mode(Tween.TWEEN_PAUSE_BOUND)
	timeline.set_ignore_time_scale(true)
	var extra := _release_at - RELEASE_AT
	var duration := DURATION + extra
	timeline.tween_method(_animate, 0.0, duration, duration)
	timeline.tween_callback(_sound.bind(0, "pusaka_charge", 0.82, 0.89)).set_delay(0.10)
	timeline.tween_callback(_sound.bind(1, "cast", 0.46, 0.77)).set_delay(0.61)
	if _voice_player:
		timeline.tween_callback(_voice_player.play).set_delay(VOICE_START)
	for i in _glyphs.size():
		timeline.tween_callback(_sound.bind(1, "cast", 0.31, 0.79 + 0.086 * i)).set_delay(CUES[i])
	timeline.tween_callback(_sound.bind(0, "pusaka_charge", 0.53, 1.08)).set_delay(4.38)
	timeline.tween_callback(_sound.bind(2, "gong", 0.55, 0.90)).set_delay(5.13)
	timeline.tween_callback(_sound.bind(1, "slash", 0.35, 0.65)).set_delay(5.65)
	timeline.tween_callback(_sound.bind(3, "slash", 0.44, 0.94)).set_delay(_release_at - 1.76)
	timeline.tween_callback(_sound.bind(1, "pusaka_launch", 0.60, 1.08)).set_delay(_release_at - 1.12)
	timeline.tween_callback(_sound.bind(0, "gong", 0.68, 1.19)).set_delay(_release_at)
	timeline.tween_callback(_sound.bind(2, "slash", 0.52, 0.64)).set_delay(9.13 + extra)
	timeline.tween_callback(_sound.bind(1, "pusaka_charge", 0.69, 0.84)).set_delay(9.83 + extra)
	timeline.tween_callback(_sound.bind(0, "gong", 0.42, 1.44)).set_delay(10.72 + extra)
	timeline.tween_callback(_sound.bind(3, "ultimate", 0.76, 0.97)).set_delay(FRACTURE + extra)
	timeline.tween_callback(_sound.bind(1, "pusaka_launch", 0.55, 0.86)).set_delay(12.42 + extra)
	timeline.tween_callback(_sound.bind(2, "slash", 0.42, 0.81)).set_delay(13.36 + extra)
	timeline.tween_callback(_sound.bind(3, "slash", 0.59, 1.20)).set_delay(FINAL_HIT - 0.26 + extra)
	timeline.tween_callback(_sound.bind(2, "slash", 0.26, 0.64)).set_delay(15.31 + extra)
	timeline.tween_callback(mark_targets).set_delay(13.34 + extra)
	timeline.tween_callback(_land.bind(vfx, effects)).set_delay(LAND + extra)
	timeline.tween_callback(released.emit).set_delay(CAST + extra)
	for beat in _enemy_roots.size():
		var target := _strike.targets[beat]
		timeline.tween_callback(impact.emit.bind(beat, target.contact, target.incoming.normalized())).set_delay(target.hit + extra)
	timeline.tween_callback(returning.emit).set_delay(RETURN + extra)
	await timeline.finished
	_strike.restore()
	_restore_cast()
	_set_bgm_duck(false)

func _hit_time(beat: int) -> float:
	# Reserve a fixed interval for the salvo, even with several living targets.
	var gaps := _enemy_roots.size() - 1
	var interval := minf(0.46, 0.76 / maxf(1.0, gaps))
	return FINAL_HIT - (gaps - beat) * interval

static func resolve_voice_path(audio: Node) -> String:
	return String(audio.call("resolve_vo_path", VOICE_KEY)) if is_instance_valid(audio) else ""

func _prepare_voice() -> void:
	var path := resolve_voice_path(_audio)
	if path.is_empty(): return
	var stream := load(path) as AudioStream
	if not stream: return
	_release_at = maxf(RELEASE_AT, VOICE_START + stream.get_length() + 0.18)
	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "AjiVoice"
	_voice_player.stream = stream
	add_child(_voice_player)

func _sound(channel: int, key: String, strength: float, pitch: float) -> void:
	if not is_instance_valid(_audio): return
	var stream := _audio.call("get_sfx_stream", key) as AudioStream
	if not stream: return
	var player := _sfx[channel]
	player.stream = stream
	player.pitch_scale = pitch
	player.set_meta("strength", strength)
	_mix()
	player.play()

func _mix() -> void:
	if not is_instance_valid(_audio): return
	var master: float = _audio.master_vol
	if _voice_player:
		var gain := clampf(master * float(_audio.vo_vol) * 1.15, 0.0, 1.0)
		_voice_player.volume_db = linear_to_db(maxf(0.0001, gain))
	for p in _sfx:
		if p.stream:
			p.volume_db = linear_to_db(maxf(0.0001, master * _audio.sfx_vol * float(p.get_meta("strength", 1.0))))

func _set_bgm_duck(active: bool) -> void:
	if _ducking == active: return
	_ducking = active
	if is_instance_valid(_audio): _audio.call("_set_vo_duck", active)

func _restore_cast() -> void:
	if _original_tints.is_empty(): return
	if is_instance_valid(_actor.get("root")): _actor["root"].modulate = _original_tints[0]
	for i in _enemy_roots.size():
		if is_instance_valid(_enemy_roots[i]): _enemy_roots[i].modulate = _original_tints[i + 1]
	_original_tints.clear()

func _exit_tree() -> void:
	_strike.restore()
	_restore_cast()
	_set_bgm_duck(false)

func _animate(t: float) -> void:
	_last_t = t
	# Hold the wide shot if a localized voice take is longer.
	_t = t if t < 5.8 else 5.8 + (t - 5.8) * (RELEASE_AT - 5.8) / (_release_at - 5.8)
	if t >= _release_at: _t = RELEASE_AT + t - _release_at
	_mix()
	var enter := smoothstep(0.40, 0.68, _t)
	var close := smoothstep(0.18, 1.64, _t)
	var crane := smoothstep(3.61, 5.48, _t)
	var wide := smoothstep(5.52, 6.91, _t)
	var reveal := smoothstep(12.62, LAND, _t)
	if not _original_tints.is_empty():
		_stage.position = Vector2(0, FLOOR_SHIFT_Y * enter)
		var opacity := 1.0 - smoothstep(0.04, 0.45, _t) + reveal
		for i in _enemy_roots.size():
			var tint := _original_tints[i + 1]
			_enemy_roots[i].modulate = Color(tint, opacity * tint.a)
	if _t >= LAND:
		_strike.animate(_stage, _t, FLOOR_SHIFT_Y)
	modulate.a = 1.0 - smoothstep(FADE, DURATION, _t)
	_kelir.modulate.a = smoothstep(0.0, 0.44, _t)
	var push := _beat(_t, 10.13, 1.78, 1.32)
	_camera = 1.0 + close * (0.27 + 0.15 * smoothstep(1.7, 4.4, _t)) * (1.0 - crane)
	_camera += 0.12 * wide * (1.0 - reveal) + 0.92 * push
	_sun = ECLIPSE + Vector2(154.0, 18.0) * close * (1.0 - crane)
	_sun.y += 23.0 * wide * (1.0 - reveal) + 50.0 * push
	_kelir.scale = Vector2.ONE * _camera
	_kelir.position = _sun - ECLIPSE * _camera
	_pulse = 0.0
	for cue in CUES:
		_pulse += _beat(_t, cue, 0.08, 0.30)
	_sky.set_shader_parameter("follow", _strike.follow)
	_sky.set_shader_parameter("floor_pan", _strike.pan * FLOOR_SHIFT_Y / FRAME.y)
	_sky.set_shader_parameter("drift_back", smoothstep(15.27, 15.96, _t))
	_sky.set_shader_parameter("eclipse_lock", _beat(_t, 10.44, 0.81, 0.98))
	var heat := 0.24 * close + 0.29 * _pulse + 0.75 * crane + 0.29 * wide
	_sky.set_shader_parameter("sec", _t)
	_sky.set_shader_parameter("heat", heat * (1.0 - 0.72 * reveal) + 0.64 * push)
	_sky.set_shader_parameter("dawn", smoothstep(FRACTURE, FRACTURE + 0.78, _t))
	_sky.set_shader_parameter("wave", smoothstep(FRACTURE, FRACTURE + 0.76, _t))
	queue_redraw()

func _land(vfx: BattleVFX, effects: Control) -> void:
	_actor["sprite"].texture = _actor["poses"]["atk2a"]
	_restore_cast()
	var ground := _home - Vector2(0, 4)
	vfx.spawn_shockwave(effects, ground, 89.0, GOLD, 0.55, 0.29, 0.24, 2.0, 0.75)
	vfx.spawn_sparks(effects, ground, HOT, 20, 58.0, 172.0, -PI * 0.5, 2.2, 0.48)

func _beat(t: float, start: float, attack: float, decay: float) -> float:
	return smoothstep(start, start + attack, t) * (1.0 - smoothstep(start + attack, start + attack + decay, t))

func _bloom(pos: Vector2, r: float, color: Color, alpha: float) -> void:
	if r > 0.5 and alpha > 0.002:
		draw_texture_rect(_glow, Rect2(pos - Vector2.ONE * r, Vector2.ONE * r * 2.0), false, Color(color, alpha))

func _star(pos: Vector2, radius: float, alpha: float, t: float) -> void:
	if alpha <= 0.005: return
	_bloom(pos, radius * 2.8, FIRE, alpha * 0.57)
	_bloom(pos, radius * 1.45, GOLD, alpha * 0.99)
	_bloom(pos, radius * 0.61, Color.WHITE, alpha)
	_light.glint(pos, radius * 1.84, t * 0.69, alpha)
	_light.glint(pos, radius * 0.81, 1.06 + t * 0.69, alpha)
	_light.submit(self)

func _draw() -> void:
	if not _kelir: return
	var t := _t
	var visible_sky := smoothstep(0.0, 0.47, t)
	var surge := _beat(t, 4.18, 0.56, 0.88) + _beat(t, 9.14, 0.49, 0.90)
	surge += _beat(t, FRACTURE - 0.20, 0.23, 1.13)
	_light.embers(t, visible_sky * 0.69, surge)
	_light.submit(self)
	if t > 4.42 and t < 11.15: _awakening(t)
	if t < 5.98 or (t > 12.44 and t < LAND): _caster(t)
	if t > 5.01 and t < 6.99: _runes(t, _sun, 1.0)
	if t > 6.77 and t < 8.77: _portrait(t)
	if t > 8.47 and t < FRACTURE + 0.25: _solar_seal(t)
	if t > FRACTURE - 0.4 and t < 13.29: _break_sun(t)
	if t > FRACTURE and t < 15.63: _salvo(t)
	if t < 0.5:
		var curtain := _beat(t, 0.0, 0.19, 0.31)
		draw_rect(Rect2(Vector2.ZERO, FRAME), Color(INK, curtain * 0.46))

func _caster(t: float) -> void:
	var launch := smoothstep(0.47, 1.26, t)
	var enter := smoothstep(0.0, 0.67, t)
	var gather := smoothstep(1.24, 4.31, t)
	var lift := smoothstep(4.35, 5.62, t)
	var leaving := smoothstep(5.27, 5.97, t)
	var rise := 1.0 - smoothstep(LAND - 0.61, LAND, t)
	var alpha := (1.0 - leaving) if t < 7.0 else smoothstep(12.64, 13.01, t)
	if alpha < 0.001: return
	var grounded := _home + Vector2(0, FLOOR_SHIFT_Y)
	var feet := _home.lerp(Vector2(390, 629), enter)
	feet += Vector2(40.0 * launch - 89.0 * gather - 114.0 * lift, -95 * launch + 49 * gather - 31 * lift)
	feet.y += (11.0 * sin(3.9 * t) + 3.6 * _pulse) * launch
	var sc := 0.34 + 0.49 * enter + 0.17 * launch + 0.16 * gather - 0.60 * lift - 0.11 * leaving
	feet.x -= 82.0 * leaving
	var roll := -0.09 * sin(launch * PI) + 0.025 * sin(3.9 * t) * launch - 0.037 * _pulse
	var windup := _beat(t, 3.42, 0.76, 0.46)
	roll += 0.075 * windup - 0.085 * _beat(t, 4.23, 0.39, 0.56)
	feet += Vector2(-24.0, 11.0) * windup
	if t > 8.44:
		feet = grounded + Vector2(-33.0, -92.0 + 5.0 * sin(t * 4.0)) * rise
		sc = 0.34 + 0.11 * rise
		roll = -0.04 * rise
	var floor_pos := grounded.lerp(Vector2(feet.x, 631), enter * rise)
	var ring := smoothstep(0.16, 0.69, t) * alpha
	var span := Vector2(178 + 55 * gather - 112 * lift, 31 - 12 * lift)
	_light.orbit(floor_pos, span, t * 3.3, 0.0, 3.0, ring)
	_light.orbit(floor_pos, span * 0.74, PI - t * 3.9, 0.0, 1.9, ring)
	_light.burst(feet - Vector2(0, 7), t, clampf((t - 0.39) / 0.58, 0, 1), 252, 1.0 - launch)
	_light.submit(self)
	draw_texture_rect(_glow, Rect2(floor_pos - Vector2(span.x, 26), Vector2(span.x * 2, 52)), false, Color(GOLD, ring * 0.55))
	var raised := t >= 4.49
	var pulse := _beat(t, 4.30, 0.19, 0.30)
	var focus := Vector2.ZERO
	var xf := Transform2D(roll, Vector2.ONE * sc, 0.0, feet).translated_local(Vector2(-313.5, -450))
	draw_set_transform_matrix(xf)
	if t < 1.26 or t >= LAND - 0.42:
		var pose := "charge" if t < 0.63 or t > LAND - 0.12 else "fly"
		var area := Rect2(0, 0, 627, 456)
		if pose == "charge" and t < 1.26:
			area.size.y -= 43.0 * _beat(t, 0.0, 0.39, 0.26)
			area.position.y = 456.0 - area.size.y
		draw_texture_rect(_actor["poses"][pose], area, false, Color(1, 1, 1, alpha))
	else:
		var open := smoothstep(3.77, 4.48, t) if not raised else smoothstep(4.49, 5.12, t)
		var anchor := _rig.summon(self, _art["lift" if raised else "sprite"], raised, t, _pulse, open, Color(1, 1, 1, alpha))
		focus = xf * anchor
		if raised and t < 4.69:
			var u := smoothstep(4.49, 4.69, t)
			focus = (xf * Vector2(421, 166)).lerp(focus, u) + Vector2(35.0 * sin(u * PI), 0)
	draw_set_transform(Vector2.ZERO)
	if t < 1.33:
		_star(feet - Vector2(0, 123), 115.0, _beat(t, 0.48, 0.15, 0.26) * 0.82, t)
	elif t < 5.83:
		var arrival := smoothstep(4.51, 5.31, t)
		var end := focus.bezier_interpolate(focus + Vector2(129, -162), _sun + Vector2(-85, -111), _sun, arrival)
		if arrival > 0.0:
			for i in 3:
				var fan := (i - 1.0) * 65.0
				_light.ribbon(focus, focus + Vector2(110, -112 + fan), end + Vector2(-77, -80 + fan), end,
					t * 11.0, 7.2 if i == 1 else 2.5, sin(PI * arrival), i == 1)
			_light.submit(self)
		var aura := smoothstep(1.33, 1.58, t) * (1.0 - smoothstep(5.23, 5.76, t))
		_star(end, 22.0 + 8.0 * gather + 10.0 * _pulse + 27.0 * arrival + 15.0 * pulse, aura, t)
		if t <= 5.01: _runes(t, end, arrival)
	if pulse > 0.0:
		_light.orbit(Vector2(411, 339), Vector2(344, 135), t * 7.1, -0.50, 17, 0.9 * pulse)
		_light.submit(self)
		draw_rect(Rect2(Vector2.ZERO, FRAME), Color(HOT, 0.34 * pulse))

func _runes(t: float, focus: Vector2, arrival: float) -> void:
	for i in _glyphs.size():
		var age: float = t - CUES[i]
		if age <= 0: continue
		var cast := 1.0 - pow(1.0 - clampf(age / 0.47, 0.0, 1.0), 3.0)
		var orbit := smoothstep(3.43, 4.69, t)
		var spread := smoothstep(4.56 + i * 0.052, 6.36 + i * 0.061, t)
		var a := smoothstep(0.0, 0.18, age) * (1.0 - smoothstep(6.73, 6.98, t))
		if a < 0.004: continue
		# Open an arc into a circle in polar space so adjacent glyphs never cross.
		var spacing := lerpf(0.67, TAU / 5.0, orbit)
		var spin := _beat(t, 3.57, 0.96, 1.65)
		var phase := (i - 2) * spacing - PI * 0.5 + 0.53 * spin
		var center := Vector2(794, 407).lerp(_sun, orbit)
		var seat := center + Vector2.from_angle(phase) * Vector2(215, 164 + 17 * orbit)
		seat.y += 6.0 * cos(t * 3.0 + i) * (1.0 - orbit)
		var tip: Vector2 = _sun + WING_TIPS[i]
		var p := focus.lerp(seat, cast).lerp(tip, spread)
		p.y -= sin(cast * PI) * 84.0
		var dif := p - focus
		var n := dif.orthogonal().normalized() * sin(2.4 * t + i) * 111.0
		if dif.length() > 40 and arrival < 1.0:
			_light.ribbon(focus, focus + dif * 0.3 + n, p - dif * 0.2 + n, p, t * 8.4 + i, 1.8, (1.0 - arrival) * 0.71 * a, true)
		var radius := (38.0 + 7.0 * sin(cast * PI)) * (1.0 - spread * 0.20)
		_light.orbit(p, Vector2.ONE * radius, t * 4.4 + i, 0, 2.4, a)
		_light.orbit(p, Vector2.ONE * (radius + 5), i - 3.2 * t, 0, 1.4, a * 0.84)
		_light.submit(self)
		_bloom(p, 78.0, FIRE, 0.44 * a)
		draw_circle(p, radius - 3.0, Color(INK, 0.78 * a), true, -1, true)
		_text(_font, _glyphs[i], p + Vector2(0, 14), 96, 40 if spread > 0.36 else 54, Color(HOT, a), 5)
		_star(p, 33.0, 0.82 * _beat(age, 0.20, 0.09, 0.22), t)

func _text(font: Font, text: String, at: Vector2, width: float, px: int, color: Color, line: int) -> void:
	var pos := at - Vector2(width * 0.5, 0)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, width, px, line, Color(INK, color.a))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, width, px, color)

func _awakening(t: float) -> void:
	var arrive := smoothstep(4.72, 5.75, t)
	var unfurl := smoothstep(5.24, 6.68, t)
	var lift := smoothstep(5.45, 6.96, t)
	var downstroke := _beat(t, 8.86, 0.53, 0.77)
	var strike := smoothstep(10.0, 10.78, t)
	var fold := smoothstep(10.18, 11.02, t)
	var fade := 1.0 - smoothstep(10.4, 11.02, t)
	var scale_factor := 0.42 + 0.48 * arrive + 0.28 * lift + 0.04 * strike
	scale_factor *= 1.0 - 0.58 * fold
	var center := _sun + Vector2(0, 29.0 + 146.0 * (1.0 - arrive) - 20.0 * lift + 7.0 * sin(t * 3.7))
	center.y += 24.0 * downstroke - 30.0 * fold
	var aura := smoothstep(4.42, 5.27, t) * fade
	var size := 363.0 + 140.0 * arrive + 64.0 * lift + 131.0 * strike
	draw_set_transform(_sun, 0.56 * t + 0.78 * unfurl + 1.08 * strike)
	draw_texture_rect(_art["surya"], Rect2(-Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(1, 0.92, 0.74, 0.82 * aura))
	draw_set_transform(Vector2.ZERO)
	var radial := size * 0.36
	for i in 5:
		var angle := -0.73 * t + TAU * i / 5.0
		_light.orbit(_sun, Vector2.ONE * (radial + 19.0), angle, 0, 2.7, aura, 1.1)
		var axis := Vector2.from_angle(angle)
		var p := _sun + axis * (radial + 30)
		_light.ribbon(p, p + axis * 90, _sun + axis.orthogonal() * 246, _sun, t * 7.0 + i, 4, aura * (1.0 - lift), true)
	_light.submit(self)
	_rig.wings(self, center, t, unfurl * (1.0 - 0.68 * fold), downstroke * 0.52 + strike * 0.80, smoothstep(5.25, 5.77, t) * fade)
	_bloom(center, 222.0, FIRE, 0.65 * aura)
	_bloom(center, 154.0, GOLD, 0.83 * aura)
	_rig.puppet(self, center, scale_factor, t, 1.0 - unfurl, lift, downstroke * 0.44 + strike * 0.96, arrive * fade)
	if t < 7.21:
		var spark := _beat(t, 5.00, 0.26, 0.46)
		_light.burst(_sun, t, clampf((t - 5.13) / 0.99, 0, 1), 549.0, aura)
		_star(_sun, 97.0, spark, t)
		for k in 2:
			var lane := 1.0 if k == 0 else -1.0
			var tail := _sun + Vector2(614 * lane, -146 + 104 * sin(t * 3.0))
			_light.ribbon(_sun + Vector2(0, 215), _sun + Vector2(250 * lane, 330), tail + Vector2(0, 190), tail, t * 9, 4.0, aura * unfurl, true)
		_light.submit(self)

func _solar_seal(t: float) -> void:
	# The five letters leave the wings and spiral into the same axes as the cracks.
	var lock := smoothstep(9.18, 10.95, t)
	var charge := smoothstep(10.91, 11.94, t)
	var fade := 1.0 - smoothstep(FRACTURE, FRACTURE + 0.24, t)
	for i in _glyphs.size():
		var u := smoothstep(8.71 + 0.092 * i, 9.57 + 0.092 * i, t)
		var seat := smoothstep(10.05 + 0.054 * i, 10.81 + 0.068 * i, t)
		var a := smoothstep(8.47, 8.78, t) * fade
		if a < 0.001: continue
		var angle := i * TAU / 5.0 - 1.25 + (lock - 1.0) * 2.73
		var axis := Vector2.from_angle(angle)
		var radius := Vector2(333.0, 251.0 + 25.0 * axis.y).lerp(Vector2.ONE * 101.0 * _camera, seat)
		var origin: Vector2 = _sun + WING_TIPS[i]
		var goal := _sun + axis * radius
		var p := origin.bezier_interpolate(origin + WING_TIPS[i] * 0.13, goal + axis * 66.0, goal, u)
		var latch := _beat(t, 10.68 + 0.068 * i, 0.13, 0.29)
		if seat > 0.0:
			var previous := _sun + axis.rotated(-TAU / 5.0) * radius.x
			_light.ribbon(previous, previous.lerp(p, 0.33), previous.lerp(p, 0.67), p, t * 11 + i, 2.2, a * seat * seat, true)
			_light.orbit(_sun, Vector2.ONE * radius.x, angle, 0.0, 2.4, a * seat, TAU / 5.0)
		var tail := p + axis.orthogonal() * 110.0
		_light.ribbon(origin.lerp(tail - axis * 48.0, u), tail, p + axis.orthogonal() * 58.0, p, t * 6 + i, 4.4, a * (1.0 - seat), true)
		_light.orbit(p, Vector2.ONE * 39.0, t * 3.2 + i, 0.0, 2.6, a)
		_light.submit(self)
		_bloom(p, 86.0 + 44.0 * latch, GOLD, a * (0.66 + 0.34 * latch))
		draw_circle(p, 34, Color(INK, a * 0.74), true, -1, true)
		draw_arc(p, 34, 0, TAU, 48, Color(GOLD, a * 0.74), 1.1, true)
		_text(_font, _glyphs[i], p + Vector2(0, 13), 96, 40, Color(HOT, a), 5)
	_light.fracture(_sun, 127 * _camera, charge, t, fade)
	_light.submit(self)
	_star(_sun, 18.0 + 62.0 * charge, smoothstep(10.42, 10.97, t) * fade, t)

func _salvo(t: float) -> void:
	# Each crack launches a ray. The five paths converge on the actual living targets.
	for beat in _strike.targets.size():
		var target := _strike.targets[beat]
		var impact_age := t - target.hit
		var world := _stage.get_transform()
		var foot := world * target.foot
		var contact := world * target.contact
		if impact_age >= 0.0:
			_aftershock(foot, contact, impact_age, t)
			continue
		var follow := _strike.follow
		var converge := smoothstep(12.63, 13.54, t)
		var initial := Vector2(635 + 93 * beat, 196 - 29 * beat)
		var approach := contact - target.incoming
		var focus := initial.lerp(approach, follow)
		focus += Vector2(54 * sin(PI * follow), -41 * sin(PI * follow))
		focus = focus.lerp(approach, smoothstep(-0.51, -0.24, impact_age))
		for i in range(beat, 5, _strike.targets.size()):
			var phase := clampf((t - FRACTURE - i * 0.029) / 1.36, 0.0, 1.0)
			var u := smoothstep(0.0, 1.0, phase)
			var axis := Vector2.from_angle(i * TAU / 5.0 - 1.25)
			var origin := _sun + axis * (101.0 * _camera)
			var bend := origin + axis * 393.0
			var end := focus + axis.rotated(1.21) * 339.0
			var head := origin.bezier_interpolate(bend, end, focus, u)
			var a := smoothstep(0.0, 0.09, phase) * (1.0 - smoothstep(13.31, 13.68, t))
			if a < 0.001: continue
			var ab := origin.lerp(bend, u)
			var mid := ab.lerp(bend.lerp(end, u), u)
			_light.ribbon(origin, ab, mid, head, t * 12 + i, 10.5, a)
			_light.ribbon(origin, ab, mid, head, t * 12 + i, 3.4, a, true)
			_light.glint(head, 58.0, t * 2.3, a)
			_bloom(head, 74.0, GOLD, a)
		var dash := pow(smoothstep(-0.44, 0.0, impact_age), 2.2)
		var head := focus.lerp(contact, dash)
		var direction := (contact - focus).normalized()
		var launch := head - direction * (125.0 + 429.0 * dash)
		var radius := 53.0 + 22.0 * sin(PI * follow) - 27.0 * dash
		var flare := smoothstep(0.44, 1.0, converge)
		for side in [-1.0, 1.0]:
			var normal: Vector2 = direction.orthogonal() * side
			_light.ribbon(launch, launch + normal * 82.0, head + normal * 36.0, head, t * 13, 7.0, flare, true)
			_light.orbit(head, Vector2(radius, radius * 0.51), side * 5.9 * t, side * 0.9, 3.1, flare)
		_light.ribbon(launch, launch, focus, head, t * 9, 8.0 + dash * 38.0, flare)
		_light.ribbon(launch, launch, focus, head, t * 9, 2.5 + dash * 15.0, flare, true)
		_light.submit(self)
		_star(head, 47.0 + 33.0 * follow + 23.0 * dash, flare, t)

func _aftershock(foot: Vector2, contact: Vector2, age: float, t: float) -> void:
	if age > 0.91: return
	var flash := 1.0 - smoothstep(0.035, 0.17, age)
	var spread := 1.0 - pow(1.0 - minf(age / 0.90, 1.0), 2.0)
	var a := 1.0 - smoothstep(0.28, 0.90, age)
	_star(contact, 111.0, flash, t)
	_light.burst(contact, t, minf(1.0, age / 0.46), 478, 0.89 * a)
	for i in 3:
		var radius := 47 + (340.0 + 82.0 * i) * spread
		_light.orbit(foot, Vector2(radius, radius * 0.16), 2.09 * i - t * 2.0, 0.0, 4.3 * a, a, 3.1)
	# Debris starts at the floor and falls back under gravity while the camera pulls out.
	for i in 42:
		var seed := fposmod(i * 0.618, 1.0)
		var side := -1.0 if i % 2 else 1.0
		var vx := (119.0 + 480.0 * seed) * side
		var vy := -155.0 - fposmod(83.0 * i, 356.0)
		var rise := age * (vy + 620.0 * age)
		if rise > 0.0: continue
		var pos := foot + Vector2(vx * age, rise)
		var spin := Vector2.from_angle(i + age * 9.7)
		_light.blade(pos, spin * (7 + 26 * seed), 1.0 + 5.0 * seed, Color(INK, a))
		_light.blade(pos, spin * (5 + 18 * seed), 1.2, Color(GOLD, a))
	_light.submit(self)

func _portrait(t: float) -> void:
	var enter := smoothstep(6.77, 7.08, t)
	var exit := smoothstep(8.38, 8.77, t)
	var alpha := enter * (1.0 - exit)
	var thrust := smoothstep(7.25, 7.76, t)
	var push := (t - 6.77) / 2.0
	var fade := smoothstep(7.565, 7.83, t) * (1.0 - smoothstep(8.34, 8.59, t))
	var bg := FRAME * (1.18 + 0.08 * push)
	draw_texture_rect(_art["cutin"], Rect2(Vector2(-224 + 209 * push, -109), bg), false, Color(1, 1, 1, alpha))
	draw_rect(Rect2(Vector2.ZERO, FRAME), Color(INK, alpha * 0.38))
	# Sweep from the eyes to the open hand. The palm drives the lens flare.
	var strike := _beat(t, 7.42, 0.29, 0.48)
	var sc := lerpf(1.64, 0.945, thrust) + 0.065 * strike + 0.035 * push
	var face := Vector2(561, 309).lerp(Vector2(318, 225), thrust)
	face.x += -331.0 * (1.0 - enter) + 212.0 * exit + 27.0 * strike
	var tint := Color(1, 1, 1, alpha)
	var palm: Vector2
	if t < 7.22:
		var pull := smoothstep(6.77, 7.22, t)
		var zoom := 1.44 + 0.20 * pull
		var xf := Transform2D(-0.035 + 0.04 * pull, Vector2.ONE * zoom, 0.0, face).translated_local(Vector2(-428, -205))
		draw_set_transform_matrix(xf)
		palm = xf * _rig.concentrate(self, _art["hening"], t, pull, tint)
	elif t < 7.59:
		var index := 0
		if t >= 7.32: index = 1
		if t >= 7.43: index = 2
		if t >= 7.51: index = 3
		var stride := Vector2(627, 627)
		var region := Rect2(Vector2(index % 2, floori(index / 2.0)) * stride, stride)
		var angle := lerpf(0.006, -0.024, thrust)
		var xf := Transform2D(angle, Vector2.ONE * sc * 1.263, 0.0, face).translated_local(-EYES[index])
		draw_set_transform_matrix(xf)
		draw_texture_rect_region(_art["thrust"], Rect2(Vector2.ZERO, stride), region, tint)
		palm = xf * PALMS[index]
	else:
		var xf := Transform2D(0.025 * strike - 0.048 * exit, Vector2.ONE * sc, 0.0, face).translated_local(Vector2(-354, -182))
		draw_set_transform_matrix(xf)
		palm = xf * _rig.portrait(self, _art["climax"], t, 0.70 * thrust + 0.30 * strike, tint)
	draw_set_transform(Vector2.ZERO)
	var breath := _beat(t, 6.88, 0.43, 0.27)
	if t < 7.58:
		_star(palm, 25.0 + 28.0 * breath, alpha * (1.0 - thrust), t)
		for i in 2:
			_light.orbit(palm, Vector2(134, 63) * (1.25 - 0.79 * breath), t * 8 + i * PI, i + 0.31, 4.4, alpha * (1.0 - thrust))
	var snap := _beat(t, 7.54, 0.07, 0.15)
	if snap > 0:
		draw_rect(Rect2(Vector2.ZERO, FRAME), Color(HOT, 0.19 * snap))
		_light.glint(palm, 505, 0.01, snap)
	var flash := _beat(t, 7.50, 0.22, 0.43)
	for k in 3:
		var r := 53.0 + 28 * k + 45.0 * flash
		_light.orbit(palm, Vector2(r, r * 0.59), t * (5.2 + 1.42 * k), k * 1.11, 3.2, alpha * thrust)
	_light.burst(palm, t, clampf((t - 7.50) / 0.88, 0, 1), 827, alpha * thrust)
	_light.embers(t, alpha * 0.74, 0.60 + 0.25 * flash)
	_light.submit(self)
	_star(palm, 32.0 + 36.0 * flash, alpha * thrust, t)
	# A crescent leaves the palm and carries the gesture across the feather cut.
	if t > 8.12:
		var flight := smoothstep(8.12, 8.70, t)
		var tip := palm.lerp(Vector2(1370, -64), flight)
		_light.ribbon(palm, palm + Vector2(91, 21), tip + Vector2(-72, 47), tip, t * 16, 10, alpha * sin(flight * PI), true)
		_star(tip, 55.0 + 43.0 * flight, alpha * sin(flight * PI), t)
	var anchor := Vector2(982 + 39 * (1.0 - fade) - push * 24, 410)
	if fade > 0.0:
		_bloom(anchor, 310, INK, 0.91 * fade)
		_text(_display, TITLE, anchor, 535, 76, Color(HOT, fade), 7)
		_text(_display, SUBTITLE, anchor + Vector2(0, 61), 535, 23, Color(GOLD, fade), 7)
		for i in _glyphs.size():
			var f := smoothstep(7.34 + 0.077 * i, 7.65 + 0.077 * i, t)
			var p := anchor + Vector2((i - 2) * 57, -94 - 31 * (1.0 - f))
			_text(_font, _glyphs[i], p, 96, 40, Color(GOLD, f * fade), 5)
		for k in [-1.0, 1.0]:
			var p := anchor + Vector2(0, 24)
			_light.blade(p, Vector2(k * 211 * fade, 0), 1.5, Color(GOLD, fade))
		_light.glint(anchor + Vector2(0, 24), 26, t * 0.25, fade)
		_light.submit(self)
	var wipe := _beat(t, 6.77, 0.15, 0.26) + _beat(t, 8.42, 0.17, 0.18)
	if wipe > 0.0:
		# A feather crosses the lens, masking the cut in motion.
		var u := smoothstep(6.77, 7.14, t) if t < 7.5 else smoothstep(8.4, 8.77, t)
		for i in 2:
			var y := 1110.0 - 1570.0 * u + 150.0 * i
			draw_set_transform(Vector2(-630 + 440 * u, y), -0.21)
			draw_texture_rect_region(Rig.WING, Rect2(0, -238, 2230, 540), Rig.PRIM, Color(1, 0.93, 0.78, 0.92 * wipe))
		draw_set_transform(Vector2.ZERO)

func _break_sun(t: float) -> void:
	var age := t - FRACTURE
	var hush := _beat(t, FRACTURE - 0.32, 0.21, 0.13)
	if hush > 0.0:
		draw_rect(Rect2(Vector2.ZERO, FRAME), Color(INK, 0.41 * hush))
		_light.glint(_sun, 433.0, 0.04, hush)
		_light.submit(self)
	if age <= 0: return
	var flash := _beat(age, 0.0, 0.072, 0.35)
	var fade := 1.0 - smoothstep(0.28, 0.93, age)
	var progress := smoothstep(0.0, 0.77, age)
	_light.burst(_sun, t, progress, 925.0, fade)
	_light.splinters(_sun, age, fade)
	_light.submit(self)
	_star(_sun, 239, flash, t)
	draw_rect(Rect2(Vector2.ZERO, FRAME), Color(HOT, 0.65 * flash))
