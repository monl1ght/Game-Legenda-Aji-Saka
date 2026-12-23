extends "res://scripts/dialogue/prolog_anime.gd"
## Amanat di Pulau Majeti. The master clock is never retimed or paused for a shot.
const LENGTH := 85.0
const ROOT := "res://assets/cinematics/amanat85/"
const VOICE := ROOT+"Suara.ogg"
const CUES := preload(ROOT+"timeline.json")
const LIGHT := preload("res://scripts/dialogue/amanat_light.gd")
const INK := preload("res://scripts/shaders/amanat85.gdshader")
const Diction := preload("res://scripts/dialogue/amanat_diction.gd")
const PLATES := {
	13: ROOT+"tekad_eye.png", 14: ROOT+"samudra.png",
	15: ART+"banyan_day.png", 16: ART+"banyan_day.png",
	10: ROOT+"look.png", 11: ART+"acting/sawah_ground.png",
	12: ROOT+"arrival.png",
	1: Inserts.SHIP, 2: ROOT+"aji.png", 3: ROOT+"pamitan.png",
	4: ROOT+"dora.png", 5: Inserts.SUNSET, 6: ROOT+"prabu.png",
	7: Inserts.RESOLVE, 9: Inserts.SEMBADA,
}
# Line index, center of painted lip, half-width, incline, curvature, travel in source px.
const LIPS := {
	2: [1,Vector4(602,467,36,0.03),Vector2(3,20)],
	8: [2,Vector4(438,400.5,30,-0.133),Vector2(6.8,17)],
	3: [3,Vector4(725,378,28,.207),Vector2(2.6,19)],
	4: [4,Vector4(1012,466,60,-0.296),Vector2(5.2,30)],
	6: [8,Vector4.ZERO,Vector2.ZERO],
	7: [9,Vector4(1370,362,39,0.055),Vector2(9,20)],
}
const MEMORY := "res://assets/cinematics/hanacaraka_senja/"
const CAST := {
	14: ROOT+"angin.png",
	15: ROOT+"sahabat.png",
	16: ART+"keris_before.png",
}
const Breeze := preload("res://scripts/dialogue/majeti_wind.gd")
const INK_PLATES := {
	1: {"drawing": PLATES[1], "sea": PLATES[14], "ship_mask": ROOT+"kapal.svg"},
	2: {"grove": ROOT+"beringin.png", "aji_mask": ROOT+"amanah.svg", "word": ROOT+"suara.png"},
	3: {"bay": ROOT+"teluk.png", "friend_mask": ROOT+"sembada.svg", "farewell": ROOT+"ucap.png"},
	7: {"village": ROOT+"dusun.png", "resolve_mask": ROOT+"tekad.svg"},
}
const REPLY_PLATES := {
	"resting": PLATES[4], "outline": MEMORY+"batas_oath.svg", "plate": MEMORY+"rimbun.png",
	"acting": MEMORY+"bertutur.png", "lids": MEMORY+"janji_tutup.png",
}
const AMANAT_EDITS := [
	[0.,1], [4.2,14], [5.95,0], [8.55,15], [11.51,9], [13.14,16], [14.93,10],
	[16.09,0], [19.83,2], [22.54,8], [24.19,2], [28.76,8], [33.55,3], [36.52,4],
	[39.7,0], [43.66,5], [49.36,11], [52.82,12], [55.10,0], [67.99,6], [73.03,7],
	[76.17,0], [78.78,13], [80.73,7], [81.60,0],
]

var _ink_plate_set := -1
var _reply_bound := false
var _breeze:=Breeze.new()
var _wind_time:=-1.
var _cast: Sprite2D
var _reply: ShaderMaterial
var _ocean: ShaderMaterial
var _plate: Sprite2D
var _ink: ShaderMaterial
var _light: LIGHT
var _curves := {}

func film_duration() -> float:
	return LENGTH

func _follow_voice(playback: float, delta: float) -> float:
	# Audio buffers can advance in blocks. Keep the visual cadence on frame time,
	# steering it toward the voice without repeating frames between mixer updates.
	if position_seconds == 0. and playback <= 0.:
		return 0.
	var predicted := position_seconds + delta
	var error := playback - predicted
	if absf(error) > 0.18:
		return maxf(position_seconds, playback)
	var correction := clampf(error * (1.-exp(-delta*7.)), -delta*0.10, delta*0.10)
	return minf(predicted + correction, LENGTH - 0.001)

func _soundtrack(master: float, dialogue: float, music: float, sfx: float) -> Array:
	# Stems are balanced at the game's default slider values. Leave peak headroom.
	var gain := master / 0.85 * 0.84
	return [
		[VOICE,"VO",gain*dialogue/0.5,false],
		[ROOT+"Musik.ogg","BGM",gain*music/0.72,false],
		[ROOT+"Suasana.ogg","SFX",gain*sfx/0.85,false],
	]

func start() -> void:
	super.start()
	_door_sfx_played = true # already timed at 56.54 in Suasana

func _build_subtitle_overlay() -> void:
	super._build_subtitle_overlay()
	_sub_label.hide()
	_sub_scrim_rect.hide()
	_ink = ShaderMaterial.new()
	_ink.shader = INK
	_ocean = ShaderMaterial.new()
	_ocean.shader = preload("res://scripts/shaders/amanat_ombak.gdshader")
	# Flashback in Chapter 8 uses this same reverse angle. Share the actual
	# painted eye and lip cels and face rig, with timing from the prologue VO.
	_reply = ShaderMaterial.new()
	_reply.shader = preload("res://scripts/shaders/hanacaraka_senja.gdshader")
	var profile := {
		"scene":28, "opacity":1., "separated":true, "framing":Vector4(0,0,1,1),
		"mouth":Vector4(1011,468,61,-.323), "painted":Vector4(1011,486,47,-.28),
		"depth_px":24., "pivot":Vector2(1331,365),
		"water":Vector4(.052,.316,.597,.713),
	}
	for param: String in profile:
		_reply.set_shader_parameter(param,profile[param])
	var dummy := ImageTexture.create_from_image(Image.create_empty(2, 2, false, Image.FORMAT_RGBA8))
	for index: int in [4,1,14,15,16]:
		var sprite := Sprite2D.new()
		sprite.texture = dummy
		sprite.material = _ocean if index == 1 else (_reply if index == 4 else _ink)
		sprite.scale = Vector2.ONE*.005
		sprite.position = Vector2(9*index,8)
		_warmup_root.add_child(sprite)
	# The first reverse shot uses a textured triangle mesh, not a Sprite2D.
	# Warm this pipeline too while the opening curtain still covers the frame.
	var rehearsal := Acting.new()
	rehearsal.plates = PlateWindow.new(SceneManager.transition_resources)
	rehearsal.material = _ink
	rehearsal.scale = Vector2.ONE * 0.006
	_warmup_root.add_child(rehearsal)
	rehearsal.compose(20.62)
	_plate = Sprite2D.new()
	_plate.centered = false
	_plate.material = _ink
	add_child(_plate)
	_cast = Sprite2D.new()
	_cast.centered = false
	_cast.material = _ink
	_cast.hide()
	add_child(_cast)
	_light = LIGHT.new()
	add_child(_light)
	# Only the king's non-verbal laugh follows amplitude. Dialogue is keyed to articulation.
	for key: int in [6]:
		var line: Dictionary = CUES.data.lines[LIPS[key][0]]
		var samples: Array = line.rms_db_60hz
		var curve := PackedFloat32Array()
		for i in samples.size():
			var power := 0.0
			for j in range(-2,3):
				var db := float(samples[clampi(i+j,0,samples.size()-1)])
				power += (3-absi(j))*smoothstep(-40.,-12.,db)/9.
			curve.append(power)
		_curves[key] = curve

func _update_transition() -> void:
	super._update_transition()
	if _incoming_shot in [8,9]: _incoming_shot = -1

func _grade_profile(shot: int, t: float) -> Dictionary:
	var g := super._grade_profile(shot,t)
	if shot in [9,12]:
		var weight := smoothstep(39.05,40.98,t) if shot == 9 else 1.
		g["exp"] = lerpf(g["exp"],1.18,weight)
		g["con"] = lerpf(g["con"],0.98,weight)
		g["mid"] = g["mid"].lerp(Vector3(0.94,1.01,1.14),weight)
		g["vig"] = 0.17
	return g

func _camera_for_shot(shot: int, t: float) -> Transform2D:
	# Travel across the actual set so the characters, shadows and props keep their marks.
	if shot == 0:
		var coast := clampf((t-4.30)/2.60,0.,1.)
		return _lens(1.17+0.085*coast,Vector2(588+49*coast,374-12*coast))
	if shot == 7:
		var wait := clampf((t-25.37)/2.79,0.,1.)
		return _lens(1.17-0.11*smoothstep(0.,1.,wait),Vector2(616-9*wait,373+5*wait))
	if shot == 12:
		var push := smoothstep(49.50,51.78,t)
		var zoom := lerpf(1.19,1.46,push)
		return Transform2D(Vector2(zoom,0),Vector2(0,zoom),FRAME*0.5-Vector2(547,423)*zoom)
	if shot != 10: return super._camera_for_shot(shot,t)
	var lens := lerpf(1.08,1.39,pow(smoothstep(41.43,45.24,t),1.65))
	return Transform2D(Vector2(lens,0),Vector2(0,lens),FRAME*0.5-Vector2(640,380)*lens)

func _lens(magnification: float, target: Vector2) -> Transform2D:
	return Transform2D(Vector2(magnification,0),Vector2(0,magnification),FRAME*0.5-target*magnification)

# Map the 85 s voice master to the underlying set. The hilt closes at 16.49.
func _stage_time(t: float) -> float:
	if t < 4.20: return t*2.55/4.2
	if t < 14.93: return t-1.65
	if t < 16.09: return 13.32
	if t < 17.15: return 14.82+t-16.09
	if t < 19.83: return 15.88+(t-17.15)*2.30/2.68
	if t >= 22.54 and t < 24.19: return 20.62+(t-22.54)*0.33
	if t < 28.76: return 18.18+2.4*(t-19.83)/8.93
	if t < 33.55: return 20.62+3.03*(t-28.76)/4.79
	if t < 39.7: return 24.13+1.23*(t-33.55)/6.15
	if t < 43.66: return 25.37+2.79*(t-39.7)/3.96
	if t < 49.36: return 28.16+3.70*(t-43.66)/5.70
	if t < 55.10: return 31.80 # do not instantiate the old walk or boots
	if t < 56.95: return maxf(37.60,t-17.50)
	if t < 59.62: return 39.45+1.67*(t-56.95)/2.67
	if t < 67.99: return t-18.5
	if t < 73.03: return 49.49
	if t < 76.17: return 51.78
	if t < 78.78: return 49.50+2.28*(t-76.17)/2.61
	# 81.60 - 27.0 can round just below the insert cut, exposing an old pose for one frame.
	if t >= 81.60: return clampf(t-27.0,54.60,56.99)
	return minf(56.99,t-27.0)

func _render_timeline(clock: float) -> void:
	var t := clampf(clock,0.,LENGTH)
	# A longer edit can reuse the staging without rewinding the physical clock.
	var air_time:=_wind_time if _wind_time>=0. else t
	_breeze.apply(_ink,air_time)
	if t>=36.52 and t<39.70:
		_reply.set_shader_parameter("coastal_air",true)
		_breeze.apply(_reply,air_time)
	_stage_main.actor_hero.flip_h = false
	var shot_art := _amanat_art(t)
	if shot_art == 0 or shot_art == 8:
		super._render_timeline(_stage_time(t))
	else:
		_incoming_shot = -1
		if is_instance_valid(_warmup_root) and t > .05:
			_warmup_root.queue_free()
			_warmup_root = null
	position_seconds = t
	_inserts.transform = Transform2D.IDENTITY
	_performance.material = _ink if t >= 28.76 and t < 33.55 else null
	_performance.transform = Transform2D.IDENTITY
	_plate.hide()
	_plate.flip_h = false
	_cast.hide()
	_plate.material = _ink
	_light.expose(t,_mote_tex)
	if t < 4.2:
		_shot_art(1,t,1.038+.096*smoothstep(-.7,4.85,t),Vector2(.503-.008*t,.507-.005*t))
	elif t < 5.95:
		var lift := smoothstep(4.05,6.15,t)
		_shot_art(14,t,1.28+.04*lift,Vector2(.598-.026*lift,.532))
		_players(14,Vector2(95.-21.*lift,-17.-19.*lift),.682+.034*lift)
	elif t >= 8.55 and t < 11.51:
		var friends := smoothstep(8.17,11.97,t)
		_shot_art(15,t,1.045+.021*friends,Vector2(.485+.019*friends,.509))
		_players(15,Vector2(-15.-20.*friends,-4.-21.*friends),.785+.031*friends)
	elif t >= 13.14 and t < 14.93:
		var offer := smoothstep(12.86,15.04,t)
		_shot_art(16,t,1.07+.015*offer,Vector2(.516,.486))
		_players(16,Vector2(648.,58.-18.*offer)-Vector2(527.,0.)*(.89+.06*offer),.89+.06*offer)
	elif t >= 11.51 and t < 13.14:
		_shot_art(9,t,1.03+0.07*smoothstep(11.5,13.4,t),Vector2(0.525,0.487))
		_plate.flip_h = true
	elif t >= 14.93 and t < 16.09:
		var down := smoothstep(14.86,16.25,t)
		_shot_art(10,t,1.071+0.046*down,Vector2(0.489,0.481+0.041*down))
	elif t >= 22.54 and t < 24.19:
		# The same held keris and hands, cut in on the carved scabbard.
		var cradle := smoothstep(22.54,24.19,t)
		_performance.scale = Vector2.ONE*(1.27+0.07*cradle)
		_performance.position = Vector2(639,378-25*cradle)-Vector2(987,751)*_performance.scale
	elif t >= 19.83 and t < 28.76:
		var vow := smoothstep(21.6,28.9,t)
		_shot_art(2,t,1.025+0.176*vow,Vector2(0.5-0.067*vow,0.5-0.059*vow))
	elif t >= 28.76 and t < 33.55:
		_performance.scale = Vector2.ONE*(0.835+0.054*smoothstep(28.76,33.55,t))
		_performance.position = Vector2(77,55)
		_perform(8,t)
	elif t >= 33.55 and t < 36.52:
		var turn := smoothstep(33.55,36.7,t)
		_shot_art(3,t,1.018+0.086*turn,Vector2(0.502-0.035*turn,0.497-0.022*turn))
	elif t >= 36.52 and t < 39.7:
		_shot_art(4,t,1.10-0.087*smoothstep(36.52,39.7,t),Vector2(0.529,0.484))
	elif t >= 39.7 and t < 43.66:
		# The gate and the departing ship are on Dora's left. Keep his gaze there.
		var vigil := _stage_main.actor_hero
		vigil.flip_h = true
	elif t >= 43.66 and t < 49.36:
		var dusk := smoothstep(44.45,49.36,t)
		_shot_art(5,t,1.13-0.12*smoothstep(43.3,49.8,t),Vector2(0.523,0.519))
		_plate.modulate = Color.WHITE.lerp(Color("8685b8"),dusk)
	elif t >= 49.36 and t < 52.82:
		# Footsteps continue off camera. Move from the rice terraces to the village.
		var fields := (t-49.36)/3.46
		_shot_art(11,t,1.23-0.155*fields,Vector2(0.433+0.094*fields,0.524-0.041*fields))
	elif t >= 52.82 and t < 55.10:
		var destination := smoothstep(52.59,55.26,t)
		_shot_art(12,t,1.017+0.118*destination,Vector2(.504+.052*destination,.502-.023*destination))
	elif t >= 67.99 and t < 73.03:
		var pull := 1.-pow(1.-smoothstep(67.99,72.87,t),2.)
		_shot_art(6,t,1.287-0.257*pull,Vector2(0.505,0.376+0.12*pull))
		_plate.modulate = Color.WHITE.lerp(Color("672a35"),smoothstep(72.55,73.03,t))
	elif t >= 73.03 and t < 76.17:
		_shot_art(7,t,1.16-0.12*smoothstep(73.03,76.2,t),Vector2(0.565,0.488))
		_plate.modulate = Color("8d85a2").lerp(Color.WHITE,smoothstep(73.03,73.48,t))
	elif t >= 78.78 and t < 80.73:
		var reflection := smoothstep(78.67,80.87,t)
		_shot_art(13,t,1.028+.186*reflection,Vector2(.511+.059*reflection,.491-.014*reflection))
	elif t >= 80.73 and t < 81.60:
		var decision := 1.-pow(1.-smoothstep(80.73,81.44,t),3.)
		_shot_art(7,t,1.13-.111*decision,Vector2(.552-.043*decision,.472+.02*decision))
	_release_covered_plates()
	var fade := maxf(1.-smoothstep(0.,1.05,t),smoothstep(84.,85.,t))
	_curtain_rect.color = Color(0.008,0.01,0.024,fade)
	_curtain_rect.visible = fade > 0.001

func _bind_ink_plates(id: int) -> void:
	var samplers: Dictionary = INK_PLATES.get(id, {})
	if id != _ink_plate_set:
		for param: String in INK_PLATES.get(_ink_plate_set, {}):
			if not samplers.has(param):
				_ink.set_shader_parameter(param, null)
		_ink_plate_set = id
	for param: String in samplers:
		_ink.set_shader_parameter(param, _plate_at(samplers[param]))

func _release_covered_plates() -> void:
	if not _plate.visible:
		_plate.texture = null
	if not _cast.visible:
		_cast.texture = null
	if not _plate.visible or _plate.material != _reply:
		if _reply_bound:
			for param: String in REPLY_PLATES:
				_reply.set_shader_parameter(param, null)
			_reply_bound = false
	if not _plate.visible and not _cast.visible and _performance.material != _ink:
		_bind_ink_plates(-1)

func _lookahead_paths(clock: float, paths: Array[String]) -> void:
	_lookahead_before_r3(clock, paths)

func _amanat_art(t: float) -> int:
	var art := 0
	for edit: Array in AMANAT_EDITS:
		if edit[0] > t:
			break
		art = edit[1]
	return art

func _lookahead_before_r3(clock: float, paths: Array[String], limit: float = LENGTH) -> bool:
	var next_time := limit
	for edit: Array in AMANAT_EDITS:
		if edit[0] > clock:
			next_time = minf(next_time, edit[0])
			break
	if _amanat_art(clock) == 0:
		for stage_cut: float in [56.54, 59.93, 63.74, 65.40, 65.96]:
			if stage_cut > clock:
				next_time = minf(next_time, stage_cut)
				break
	if next_time >= limit:
		return false
	_amanat_paths(next_time + .000001, _amanat_art(next_time + .000001), paths)
	return true

func _amanat_paths(clock: float, id: int, paths: Array[String]) -> void:
	if id == 0 or id == 8:
		var stage := _stage_time(clock + .000001)
		_stage_paths(clampi(CUTS.bsearch(stage, false) - 1, 0, BACKGROUNDS.size() - 1), paths)
		Inserts.add_paths(stage, paths)
		Acting.add_paths(stage, paths)
	else:
		paths.append(PLATES[id])
		if CAST.has(id):
			paths.append(CAST[id])
		paths.append_array(INK_PLATES.get(id, {}).values())
		if id == 4:
			paths.append_array(REPLY_PLATES.values())

func _players(id: int,top: Vector2,ratio: float) -> void:
	_cast.flip_h = id == 15
	_cast.texture = _plate_at(CAST[id])
	_cast.position = top
	_cast.scale = Vector2.ONE*ratio
	_cast.show()

func _shot_art(id: int,t: float,lens: float,focal: Vector2) -> void:
	_stage_main.hide()
	_grade_rect.hide()
	_incoming_group.hide()
	_inserts.hide()
	_performance.hide()
	if CAST.has(id):
		_plate.material = _ocean
		_ocean.set_shader_parameter("clock_s",t)
		_ocean.set_shader_parameter("woods",id != 14)
	_plate.show()
	_plate.texture = _plate_at(PLATES[id])
	_plate.modulate = Color.WHITE
	var px := _plate.texture.get_size()
	_plate.scale = Vector2.ONE*maxf(FRAME.x/px.x,FRAME.y/px.y)*lens
	var extent := px*_plate.scale
	_plate.position = (FRAME*0.5-extent*focal).clamp(FRAME-extent,Vector2.ZERO)
	if id == 1:
		_light.bow = _plate.position + _plate.scale * Vector2(558.+24.*t-98.,645.+15.*sin(2.13*t))
	_perform(id,t)

func _perform(id: int,t: float) -> void:
	_bind_ink_plates(id)
	var jaw := 0.
	var pose: Vector4 = Diction.POSE.X
	var blink := 0.
	var glance := 0.
	if id == 14:
		blink = 1.-smoothstep(4.38,4.63,t)
	elif id == 2:
		blink = maxf(_blink(t,22.17),_blink(t,26.11))
		glance = smoothstep(21.9,22.26,t)-smoothstep(23.4,24.12,t)
	elif id == 3:
		blink = _blink(t,34.14)
	elif id == 4:
		blink = _blink(t,38.97)
	elif id == 10:
		glance = smoothstep(15.03,15.49,t)
	if LIPS.has(id):
		var row: Array = LIPS[id]
		var line: Dictionary = CUES.data.lines[row[0]]
		var local := t-float(line.start)
		if id == 6:
			var index := (local+0.025)*float(CUES.data.fps)
			var samples: PackedFloat32Array = _curves[id]
			if index >= 0. and index < samples.size()-1:
				var pos := int(index)
				jaw = lerpf(samples[pos],samples[pos+1],index-pos)
		else:
			pose = Diction.sample(id,local+0.018)
			jaw = pose.x
		_ink.set_shader_parameter("arc",row[2])
		_ink.set_shader_parameter("lip",row[1])
	else:
		_ink.set_shader_parameter("lip",Vector4.ZERO)
	if id == 4:
		for param: String in REPLY_PLATES:
			_reply.set_shader_parameter(param, _plate_at(REPLY_PLATES[param]))
		_reply_bound = true
		var nod := smoothstep(36.82,37.39,t)-smoothstep(37.52,38.41,t)+.48*smoothstep(39.03,39.64,t)
		_plate.material = _reply
		_reply.set_shader_parameter("clock",t+39.29)
		_reply.set_shader_parameter("viseme",pose)
		_reply.set_shader_parameter("blink",blink)
		_reply.set_shader_parameter("bone",Vector4(-10.*nod,14.*nod,-.045*nod,3.*sin(2.67*t)))
		return
	_ink.set_shader_parameter("shot",id)
	_ink.set_shader_parameter("clock_s",t)
	_ink.set_shader_parameter("jaw",jaw)
	_ink.set_shader_parameter("diction",Vector3(pose.y,pose.z,pose.w))
	_ink.set_shader_parameter("blink",blink)
	_ink.set_shader_parameter("glance",glance)

func _blink(t: float,at: float) -> float:
	return smoothstep(at-0.071,at,t)-smoothstep(at+0.027,at+0.135,t)
