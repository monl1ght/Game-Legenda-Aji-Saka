extends Node2D
## Bab III. Film, pratinjau, dan ekspor memakai waktu yang sama dalam detik.
signal finished

const ROOT := "res://assets/cinematics/kain_laut_selatan/"
const PALACE := "closeup/latar_genggaman"
const CENTER := Vector2(640,360)
const HALF := Vector2(0.5,0.5)
const IMPACT := Vector2(774,344)
const HIT := 55.65
const START := [2.7,12.6,22.3,37.8,43.7,51.55,57.4]
const KAIN_CAPTIONS := {
	"cs_kain_narasi_01": [
		[0.0, 3.20, "Didorong nafsu untuk segera menyantap mangsanya,"],
		[4.15, 7.55, "Prabu Dewata Cengkar menyambar ujung kain itu"],
		[7.62, 9.06, "dengan tawa meremehkan."],
	],
	"cs_kain_01_cengkar": [
		[0.0, 2.15, "Hahaha!"],
		[2.70, 4.32, "Kain sejengkal begini..."],
		[4.67, 6.32, "sekali hentak juga habis!"],
		[6.87, 8.73, "Bersiaplah jadi santapanku!"],
	],
	"cs_kain_narasi_02": [
		[0.0, 2.60, "Namun dibutakan nafsu dan kesombongan,"],
		[3.05, 5.03, "langkahnya mundur kian cepat."],
		[5.91, 10.08, "Tanpa sadar kain di genggamannya terus mengulur tak berujung,"],
		[10.61, 12.40, "jauh keluar dari istana."],
	],
	"cs_kain_02_cengkar": [
		[.82, 1.55, "Tunggu..."],
		[1.91, 3.65, "kenapa kain ini tak habis-habis?!"],
		[4.02, 4.96, "Di mana ujungnya?!"],
	],
	"cs_kain_03_aji": [
		[0.0, 2.29, "Janji raja sudah terucap, Paduka."],
		[3.48, 5.01, "Terimalah batas tanahmu."],
	],
	"cs_kain_04_cengkar": [
		[0.0, 1.20, "Tidak!"],
		[1.48, 3.94, "Kurang ajar kau, Aji Saka!"],
	],
	"cs_kain_narasi_03": [
		[0.0, 3.04, "Raja lalim itu terhempas ke ombak Laut Selatan"],
		[3.39, 5.63, "dan menjelma menjadi buaya putih."],
		[6.89, 7.63, "Hari itu,"],
		[7.94, 11.11, "ketakutan yang mencengkeram Medang Kamulan pun berakhir."],
	],
}


var bg := Sprite2D.new()
var shadow := Node2D.new()
var actor := Sprite2D.new()
var fx := Node2D.new()
var puller := preload("res://scripts/dialogue/kain_pelataran.gd").new()
var fingers := preload("res://scripts/dialogue/kain_jari.gd").new()
const Style := preload("res://scripts/dialogue/cinematic_subtitles.gd")
const PEOPLE := ["Narator","Prabu Dewata Cengkar","Narator","Prabu Dewata Cengkar","Aji Saka","Prabu Dewata Cengkar","Narator"]
var stunt := preload("res://scripts/dialogue/kain_jatuh.gd").new()
var subtitle := Control.new()
var speaker := Label.new()
var caption := Label.new()
var sunshine := Sprite2D.new()
var mixer: Node
var levels := Vector3(-1,-1,-1)
const PlateWindow := preload("res://scripts/dialogue/cinematic_plate_window.gd")
const PRABU_LINE := [PALACE, "layered/prabu_bicara", "layered/prabu_diam", "layered/prabu_tertawa"]
const AJI_LINE := [PALACE, "layered/aji_bicara_tanpa_ikat", "layered/aji_diam"]
const CLIFF_LINE := ["layered/tebing", "layered/tebing_cemas", "layered/tebing_diam"]
const GRIP_SHOT := [PALACE, "closeup/jangkau_ikat_batik", "closeup/jepit_ikat_batik", "closeup/genggam_ikat_batik_lengan"]
const COURTYARD := ["arus/pelataran", "layered/prabu_berpijak"]
const PLATE_SHOTS := [
	[0.0, [PALACE, "layered/ikat_bebas", "batik_parang"]],
	[1.65, [PALACE, "layered/ikat_turun_ramping"]],
	[2.7, [PALACE, "layered/pembuka_ikat_batik"]],
	[6.85, GRIP_SHOT],
	[8.4, PRABU_LINE],
	[10.9, GRIP_SHOT],
	[12.6, PRABU_LINE],
	[21.42, AJI_LINE],
	[22.3, ["layered/lorong", "layered/prabu_berpijak"]],
	[25.04, ["layered/lorong", "layered/prabu_langkah"]],
	[26.69, ["layered/gerbang", "layered/kain_melintas", "batik_parang"]],
	[29.7, ["layered/balik_dataran", "layered/balik_prabu", "batik_parang"]],
	[32.9, COURTYARD],
	[37.8, CLIFF_LINE],
	[39.24, ["tumit_tebing"]],
	[39.72, CLIFF_LINE],
	[43.7, AJI_LINE],
	[48.79, COURTYARD],
	[50.48, ["tumit_tebing"]],
	[51.55, ["arus/fear"]],
	[52.15, ["arus/release"]],
	[52.93, ["tumit_tebing"]],
	[53.14, ["arus/ledge", "arus/fall"]],
	[54.55, ["laut_dari_atas", "arus/fall"]],
	[55.726, ["laut_dari_atas"]],
	[57.15, ["arus/sub"]],
	[59.32, ["arus/crown"]],
	[60.79, ["arus/eye"]],
	[62.03, ["arus/surf"]],
	[64.42, ["layered/permukaan", "layered/buaya"]],
	[66.01, ["layered/permukaan", "layered/buaya", "arus/dawn"]],
	[66.48, ["arus/dawn"]],
	[67.55, ["arus/dawn", "arus/pulang"]],
]
var _plate_window: PlateWindow
var _resident_cut := -1
var latency := 0.0
const VOICES := preload("res://scripts/dialogue/kain_ucap.gd").VOICES
var tracks: Array[AudioStreamPlayer] = []
var t := 0.0
var playback := false
var subs := false
var footprint := Vector2.ZERO
var contact := IMPACT
var light := GradientTexture2D.new()
var arus := _material(preload("res://scripts/shaders/kain_arus.gdshader"))
var motion := _material(preload("res://scripts/shaders/kain_layer_motion.gdshader"))
var hold := _material(preload("res://scripts/shaders/kain_grip_motion.gdshader"))
var sea := _material(preload("res://scripts/shaders/kain_cliff_coast.gdshader"))

func _material(shader: Shader) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	return m

func _ready() -> void:
	set_process(false)
	for layer in [bg,shadow,actor,puller,fingers,stunt,sunshine,fx,subtitle]:
		add_child(layer)
	for s in [bg,actor,sunshine]:
		s.centered = false
		s.region_filter_clip_enabled = true
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = HALF
	light.fill_to = Vector2(1,0.5)
	light.width = 256
	light.height = 256
	light.gradient = Gradient.new()
	light.gradient.offsets = PackedFloat32Array([0.0,0.14,0.39,0.73,1.0])
	light.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.76),Color(1,1,1,.34),Color(1,1,1,.08),Color(1,1,1,0)])
	fx.draw.connect(_draw_fx)
	shadow.draw.connect(_draw_shadow)
	Style.apply_style(subtitle,speaker,caption)
	subtitle.position.y = 562
	# Both the base and the moving layer use the same fixed time origin.
	fingers.material=hold
	sea.set_shader_parameter("overhead",true)
	sea.set_shader_parameter("impact_center",Vector2(1.0-IMPACT.x/1280.0,IMPACT.y/720.0))
	hold.set_shader_parameter("closure",1.0)
	_plate_window = PlateWindow.new(SceneManager.transition_resources)
	seek(0.0)

func _stream() -> void:
	_plate_window.collect()

func _window_for_cut() -> void:
	var cut := 0
	while cut + 1 < PLATE_SHOTS.size() and t >= PLATE_SHOTS[cut + 1][0]:
		cut += 1
	if cut == _resident_cut:
		return
	_resident_cut = cut
	var paths: Array[String] = []
	var current: Array = PLATE_SHOTS[cut][1]
	for id: String in current:
		paths.append(ROOT + id + ".png")
	var next: Array[String] = []
	if cut + 1 < PLATE_SHOTS.size():
		for id: String in PLATE_SHOTS[cut + 1][1]:
			next.append(ROOT + id + ".png")
	paths.append_array(next)
	_plate_window.set_paths(paths, next)
	if current != PRABU_LINE:
		motion.set_shader_parameter("laugh_pose", null)
	if current != PRABU_LINE and current != AJI_LINE and current != CLIFF_LINE and cut != 0:
		motion.set_shader_parameter("closed_mouth", null)

func _release_hidden_plates() -> void:
	if not actor.visible:
		actor.texture = null
	if not sunshine.visible:
		sunshine.texture = null
	if not fingers.visible:
		fingers.ink = null
	if not puller.visible:
		puller.ink = null
	if not stunt.visible:
		stunt.texture = null

func _exit_tree() -> void:
	_plate_window.clear()
	bg.texture = null
	actor.hide()
	sunshine.hide()
	fingers.hide()
	puller.hide()
	stunt.hide()
	_release_hidden_plates()
	motion.set_shader_parameter("closed_mouth", null)
	motion.set_shader_parameter("laugh_pose", null)
	for player in tracks:
		player.stop()
		player.stream = null

func film_duration() -> float:
	return 73.5

func play() -> void:
	if playback:
		return
	subs = true
	latency = AudioServer.get_output_latency()
	_stream()
	mixer = get_node_or_null("/root/AudioManager")
	for stem in ["sabda","gending","alam"]:
		var p := AudioStreamPlayer.new()
		p.stream = load(ROOT+"arus/"+stem+".ogg")
		add_child(p)
		tracks.append(p)
	_sync_volume()
	for p in tracks:
		p.play()
	playback = true
	set_process(true)

func _sync_volume() -> void:
	if not mixer:
		return
	var v := Vector3(mixer.vo_vol/.50,mixer.bgm_vol/.75,mixer.sfx_vol/.80)*(float(mixer.master_vol)/.85)
	if v==levels:
		return
	levels=v
	for i in tracks.size():
		tracks[i].volume_db=linear_to_db(maxf(.00001,v[i]))

func _input(event: InputEvent) -> void:
	if playback and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C:
		subs = not subs
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	_stream()
	_sync_volume()
	var next := t + delta
	var p := tracks[0]
	if p.playing:
		var clock := p.get_playback_position() + AudioServer.get_time_since_last_mix() - latency
		# Correct small audio-device timing variations gradually on high-refresh displays.
		var drift := clock-next
		next = maxf(t,clock if absf(drift)>.13 else next+clampf(drift*.085,-.14*delta,.14*delta))
	seek(next)
	if t >= film_duration():
		set_process(false)
		playback = false
		finished.emit()

func _tex(id: String) -> Texture2D:
	return _plate_window.texture(ROOT + id + ".png")

func _place(s: Sprite2D, id: String, zoom := 1.0, point := CENTER, pivot := HALF, angle := 0.0, rect := Rect2()) -> void:
	s.show()
	s.texture = _tex(id)
	s.region_enabled = rect.has_area()
	s.region_rect = rect
	var sz := rect.size if rect.has_area() else s.texture.get_size()
	s.scale = Vector2.ONE * maxf(1280.0/sz.x,720.0/sz.y) * zoom
	s.rotation = angle
	s.position = point - (sz*pivot*s.scale).rotated(angle)

func _world(id: String, zoom := 1.0, focus := HALF, water := 1.1, mode := 0, offset := Vector2.ZERO) -> void:
	_place(bg,id,zoom,focus*CENTER*2.0+offset,focus)
	arus.set_shader_parameter("clock",t)
	arus.set_shader_parameter("water",water)
	arus.set_shader_parameter("scene",mode)
	bg.material = arus

func _cel(id: String, mode: int, zoom := 1.0, travel := 0.0, point := CENTER, pivot := HALF) -> void:
	_place(actor,"layered/"+id,zoom,point,pivot)
	actor.material = motion
	motion.set_shader_parameter("travel",travel)
	motion.set_shader_parameter("motion",mode)
	motion.set_shader_parameter("time_in_shot",t)
	motion.set_shader_parameter("surf",0.0)

func _u(a: float,b: float) -> float:
	return clampf((t-a)/(b-a),0,1)

func _ease(a: float,b: float) -> float:
	return smoothstep(a,b,t)

func _beat(a: float,width: float) -> float:
	return exp(-pow((t-a)/width,2.0))

func seek(seconds: float) -> void:
	t = clampf(seconds,0,film_duration())
	_window_for_cut()
	actor.hide()
	fingers.hide()
	puller.hide()
	stunt.hide()
	sunshine.hide()
	arus.set_shader_parameter("cry",0.)
	actor.material = null
	actor.modulate = Color.WHITE
	bg.flip_h = false
	if t < 22.3:
		_palace()
	elif t < 37.8:
		_journey()
	elif t < 53.14:
		_verdict()
	elif t < 54.55:
		_fall()
	elif t < 57.15:
		_plunge()
	else:
		_white_crocodile()
	_release_hidden_plates()
	subtitle.hide()
	if subs:
		for i in START.size():
			var age: float = t-START[i]
			if age < 0.0 or (i+1 < START.size() and t >= START[i+1]):
				continue
			for cue in KAIN_CAPTIONS.values()[i]:
				if age >= cue[0] and age < cue[1]+.065:
					caption.text = cue[2]
					speaker.text = PEOPLE[i]
					subtitle.show()
					subtitle.modulate.a = minf(smoothstep(0,.06,age-cue[0]),smoothstep(0,.08,cue[1]+.065-age))
					break
	shadow.queue_redraw()
	fx.queue_redraw()

# Relative to the untrimmed takes. Negative width rounds U/O, positive spreads I/E.
# A closed consonant overrides energy (especially P/B/M and the breath before Bersiaplah).
const ARTICULATION := {
	1: [[2.9,.10,.6],[3.46,.10,.8],[3.92,.09,2],[4.05,.12,.9],[4.89,.13,.7],
		[5.26,.1,-1],[5.81,.09,2],[6.03,.09,.86],[6.85,.07,2],[7.03,.1,.8],
		[7.32,.06,2],[7.57,.12,.8],[8.20,.06,2],[8.57,.16,-1]],
	3: [[1.03,.22,-1],[2.12,.13,.68],[2.35,.055,2],[2.59,.14,.87],[2.95,.095,.95],
		[3.22,.06,2],[3.33,.12,.94],[4.12,.08,.8],[4.21,.06,2],[4.54,.11,-1],[4.81,.09,-1]],
	4: [[.39,.1,.96],[.77,.08,-.86],[1.09,.055,.64],[1.31,.08,-1],[1.50,.075,2],
		[1.66,.066,2],[1.86,.08,-.98],[2.09,.09,-1],[3.57,.1,.8],[3.75,.07,.82],
		[3.87,.048,2],[4.70,.054,2],[4.84,.14,-1]]
}

func _syllable(i: int) -> float:
	var cues: Array = VOICES.get(KAIN_CAPTIONS.keys()[i],[])
	var frame: float = (t-START[i])*50.
	var k := floori(frame)
	if k<0 or k+1>=cues.size():
		return 0.
	return lerpf(cues[k],cues[k+1],frame-k)/255.

func _speaker(i: int, zoom: float, pivot: Vector2) -> void:
	var age: float = t-START[i]
	var aji := i == 4
	var cliff := i == 3
	var lips := Vector2(.405,.372) if aji else (Vector2(.710,.353) if cliff else Vector2(.762,.259))
	var size := Vector2(.022,.027) if aji else (Vector2(.025,.021) if cliff else Vector2(.039,.031))
	var rest := "aji_diam" if aji else ("tebing_diam" if cliff else "prabu_diam")
	var cel := "aji_bicara_tanpa_ikat" if aji else ("tebing_cemas" if cliff else "prabu_bicara")
	var v := _syllable(i)
	_world("layered/tebing" if cliff else PALACE,1.06+(zoom-1.0)*.42,pivot,.46 if cliff else 1.1,3 if cliff else 6)
	_cel(cel,2 if aji else (8 if cliff else 13),zoom,0,pivot*CENTER*2.0 + Vector2(0,12 if cliff else 0),pivot)
	motion.set_shader_parameter("lips",lips)
	motion.set_shader_parameter("mouth_size",size)
	motion.set_shader_parameter("time_in_shot",age)
	var tilt := 0.
	var draw := 0.
	var blink := 0.
	if cliff:
		tilt = .046*_ease(38.03,38.76)-.073*_ease(39.13,39.9)+.035*_ease(41.11,41.97)
		draw = .024*_ease(38.04,38.66)-.042*_ease(39.33,40.28)+.036*_ease(41.34,42.12)
		blink = _beat(39.49,.066)+_beat(41.62,.061)
	elif aji:
		tilt = -.039*_ease(43.74,44.51)+.082*_ease(45.39,46.29)-.062*_ease(46.58,47.67)
		draw = -.018*_ease(45.62,46.71)+.045*_ease(48.43,48.79)
		blink = _beat(45.97,.078)+_beat(21.68,.075)
	else:
		tilt = .038*_ease(8.43,10.62)-.084*_ease(12.6,13.2)+.105*_ease(14.23,15.95)-.042*_ease(17.3,17.87)+.037*_ease(19.29,20.88)
		draw = .018*_ease(9.,10.57)-.024*_ease(12.6,13.35)+.024*_ease(14.33,15.14)
		blink = _beat(10.31,.066)+_beat(14.95,.076)+_beat(19.16,.065)
	motion.set_shader_parameter("acting",Vector3(tilt,draw,blink))
	var width := 0.0
	for cue in ARTICULATION[i]:
		var weight := 1.0-smoothstep(0,cue[1],absf(age-cue[0]))
		if cue[2] == 2:
			v *= 1-weight
		else:
			width += weight*cue[2]
	motion.set_shader_parameter("voice",v)
	motion.set_shader_parameter("width_cue",clampf(width,-1,1))
	if i == 1:
		motion.set_shader_parameter("travel",.035*_ease(17.28,17.49)-.016*_ease(17.49,17.94))
	motion.set_shader_parameter("closed_mouth",_tex("layered/"+rest))
	if i == 1:
		motion.set_shader_parameter("laugh_pose",_tex("layered/prabu_tertawa"))

func _palace() -> void:
	_world(PALACE,1.1,HALF,1.1,6)
	if t < 1.65:
		motion.set_shader_parameter("closed_mouth",_tex("layered/ikat_bebas"))
		var draw := -.05+.18*_ease(.22,.72)+.86*_ease(.72,1.31)-.35*_ease(1.31,1.65)
		_cel("ikat_bebas",9,1.02+.035*t,draw)
	elif t < 2.7:
		_cel("ikat_turun_ramping",10,1.14,-.52+1.34*(1-pow(1-_u(1.65,2.18),3))-.14*_ease(2.18,2.58),Vector2(1010,724),Vector2(.789,1))
	elif t < 6.85:
		var p := _ease(2.7,6.85)
		_world(PALACE,1.03+.06*p,HALF,1.1,6)
		_cel("pembuka_ikat_batik",1,.922+.053*p,.02*_ease(4.47,6.83))
	elif t < 8.4 or (t >= 10.9 and t < 12.6):
		var close := _ease(6.86,7.135)+_ease(7.165,7.405)
		var pull := -.07+.27*_ease(7.29,7.73)-.09*_ease(7.73,8.25)-.20*_ease(11.31,11.85)+1.11*_ease(11.85,12.07)-.24*_ease(12.07,12.5)
		_place(actor,"closeup/genggam_ikat_batik_lengan",1.036+.05*_ease(6.85,8.4)+.10*_ease(10.9,12.1))
		if close < 2.:
			var key: String = ["jangkau_ikat_batik","jepit_ikat_batik","genggam_ikat_batik_lengan"][roundi(close)]
			fingers.pose(actor,close,_tex("closeup/"+key))
			actor.hide()
		actor.material = hold
		hold.set_shader_parameter("pull",pull)
		hold.set_shader_parameter("idle_phase",t)
		hold.set_shader_parameter("snap",_beat(12.08,.115))
	elif t < 10.9:
		_speaker(1,1.24+.10*_ease(8.4,10.9),Vector2(.9,.14))
	elif t < 21.42:
		var zoom := 1.08+.13*_ease(12.6,15.25)+.016*_beat(13.7,.16)-.146*_ease(15.25,17.22)+.09*_ease(17.23,17.57)+.117*_ease(19.1,21.42)
		_speaker(1,zoom,Vector2(.83,.22).lerp(Vector2(.48,.36),_ease(14.6,16.96)-_ease(17.28,18.5)))
	else:
		_speaker(4,1.28+.045*_ease(21.42,22.3),Vector2(.27,.25))

func _journey() -> void:
	if t < 26.69:
		_world("layered/lorong",1.02+.08*_ease(22.3,26.69),HALF,1.1,6)
		if t < 25.04:
			var lean := -.012*_ease(22.3,22.63)+.05*_ease(22.63,23.08)-.024*_ease(23.08,23.68)+.022*_ease(24.13,24.61)
			_cel("prabu_berpijak",3,.74,lean,Vector2(0,384),Vector2(0,.6))
		else:
			_cel("prabu_langkah",11,1.04+.06*_ease(25.04,26.69))
			motion.set_shader_parameter("steps",Vector2(_ease(25.65,26.11),_ease(25.14,25.56)+.45*_ease(26.3,26.54)))
	elif t < 29.7:
		var k := _u(26.69,29.7)
		_world("layered/gerbang",1.018+.08*k)
		_cel("kain_melintas",6,1.03+.07*k,.09*k)
	elif t < 32.9:
		var door := Vector2(.426,.504)
		var zoom := 1.13-.117*_ease(29.7,32.9)
		_world("layered/balik_dataran",zoom,door)
		_cel("balik_prabu",7,.52*zoom,.017*_ease(29.7,32.9),door*CENTER*2,Vector2(.422,.495))
	else:
		var p := _ease(32.9,37.8)
		_world("arus/pelataran",1.11-.096*sin(PI*p)+.235*p,Vector2(.25,.16).lerp(Vector2(.945,.80),p),.33,2)
		_stage_king()

func _verdict() -> void:
	if t < 43.7:
		if t >= 39.24 and t < 39.72:
			_world("tumit_tebing",1.19-.15*_ease(39.24,39.72),Vector2(.45,.7),.52,3)
			bg.flip_h = true
		else:
			_speaker(3,1.04+.145*_ease(37.8,41.6)+.148*_ease(41.8,43.59),Vector2(.83,.32))
	elif t < 48.79:
		var follow := _ease(45.39,46.36)-_ease(46.64,47.74)
		_speaker(4,1.04+.13*_ease(43.7,46.02)+.14*_ease(47.15,48.68),Vector2(.29,.21).lerp(Vector2(.58,.53),follow))
	elif t < 50.48:
		var p := _u(48.79,50.48)
		_world("arus/pelataran",1.39+.12*smoothstep(0.,1.,p),Vector2(.942,.85),.33,2)
		_stage_king()
	elif t < 51.55 or t >= 52.93:
		_world("tumit_tebing",1.035+.06*_ease(50.48,51.55)+.09*_ease(52.93,53.14),Vector2(.61,.63),.5,3,Vector2(0,4*_beat(50.9,.065)))
		bg.flip_h = true
	elif t < 52.15:
		_world("arus/fear",1.016+.095*(1-pow(1-_u(51.55,52.15),2)),Vector2(.34,.31),1.1,7)
		arus.set_shader_parameter("cry",_syllable(5))
	else:
		var i := 0 if t < 52.49 else (1 if t < 52.59 else (2 if t < 52.70 else 3))
		var crop := Rect2(5+836*(i%2),5+470*floori(i/2.0),826,460)
		_place(bg,"arus/release",1.04+.04*_u(52.15,52.93),CENTER+Vector2(9*_beat(52.62,.046),0),HALF,0,crop)
		bg.material = null

func _fall() -> void:
	var age := t-53.14
	var air := maxf(0.,age-.48)
	# Track the drop gradually while the toe and ledge share the same camera transform.
	footprint=Vector2(561,441)+Vector2(-94*air*air,-314*air*air)
	var rock := Vector2(.465,.599)
	_world("arus/ledge",2.,rock,.49,1,footprint-rock*CENTER*2.)
	stunt.pose(age,footprint,_tex("arus/fall"))

func _plunge() -> void:
	var age := t-HIT
	var p := _u(54.55,HIT)
	var shake := maxf(0,1.0-absf(age-.04)*5.0)
	contact = IMPACT + Vector2(sin(age*81)*3,cos(age*65)*6)*shake
	var z := 1.06+.105*p+.17*_ease(HIT,57.15)
	_place(bg,"laut_dari_atas",z,contact,IMPACT/(CENTER*2))
	bg.flip_h = true
	bg.material = sea
	sea.set_shader_parameter("film_clock",t)
	sea.set_shader_parameter("impact_age",age)
	if age < .076:
		var pos := Vector2(829,163).lerp(contact,p*.65+p*p*.35) + Vector2(31,0)*sin(p*PI)
		var size := .46*pow(.24,p)
		_place(actor,"arus/fall",size*627.0/1280.0,pos,HALF,.11+.91*p,Rect2(627,627,627,627))
		actor.modulate = Color(.78,.85,.96,1-_ease(HIT,HIT+.076))

func _white_crocodile() -> void:
	if t < 59.32:
		var p := _u(57.15,59.32)
		_world("arus/sub",1.20-.11*p,HALF,1.1,4,Vector2(0,lerpf(-54,23,p)))
	elif t < 60.79:
		var p := _u(59.32,60.79)
		_place(bg,"arus/crown",1.04+.24*p,Vector2(781,366),Vector2(.606,.514))
		bg.material = arus
		arus.set_shader_parameter("clock",t)
		arus.set_shader_parameter("water",1.1)
		arus.set_shader_parameter("scene",5)
	elif t < 62.03:
		_place(bg,"arus/eye",1.36-.21*_ease(60.79,62.03),Vector2(781,366),Vector2(.587,.454))
		bg.material = arus
		arus.set_shader_parameter("clock",t)
		arus.set_shader_parameter("water",1.1)
		arus.set_shader_parameter("scene",5)
	elif t < 64.42:
		var p := _ease(62.03,64.42)
		_world("arus/surf",1.18-.106*p,HALF,.64,8,Vector2(lerpf(-86,35,p),58-78*_ease(62.03,62.93)+16*p))
	elif t < 66.48:
		var p := _u(64.42,66.48)
		_world("layered/permukaan",1.15-.12*p,HALF,.47)
		_cel("buaya",4,.79-.23*p,0,Vector2(538+382*p,450+sin(p*8)*5))
		motion.set_shader_parameter("surf",.591-.239*_ease(65.06,66.46))
		if t>=66.01:
			_place(sunshine,"arus/dawn",1.105,Vector2(.66,.4)*CENTER*2.,Vector2(.66,.4))
			sunshine.modulate.a=_ease(66.01,66.48)
	else:
		_world("arus/dawn",1.105-.09*_ease(66.48,69.16),Vector2(.66,.4),1.1,6)
		if t>=67.55:
			_place(sunshine,"arus/pulang",1.015+.052*_ease(67.55,73.45),Vector2(381,264),Vector2(.29766,.36667))
			sunshine.modulate.a=_ease(67.55,68.59)

func _halo(node: Node2D, p: Vector2, half: Vector2, tint: Color) -> void:
	node.draw_texture_rect(light,Rect2(p-half,half*2),false,tint)

func _project(s: Sprite2D, uv: Vector2) -> Vector2:
	return s.transform * (s.texture.get_size()*uv)

func _draw_shadow() -> void:
	var dark := Color(.042,.011,.019,.88)
	if t >= 2.7 and t < 6.85:
		for x in [.298,.713]:
			_halo(shadow,_project(actor,Vector2(x,.926)),Vector2(156,20),dark)
	elif t >= 22.3 and t < 25.04:
		_halo(shadow,_project(actor,Vector2(.63,.857)),Vector2(163,19),dark)
	elif t >= 29.7 and t < 32.9:
		for x in [.569,.73]:
			_halo(shadow,_project(actor,Vector2(x,.93)),Vector2(47,9),dark)
	elif t >= 53.14 and t < 53.69:
		dark.a *= 1-_ease(53.36,53.69)
		_halo(shadow,footprint-Vector2(87,0),Vector2(145,15),dark)
	elif t >= 54.55 and t < HIT:
		_halo(shadow,contact,Vector2(54,24),Color(.01,.05,.12,.55*_ease(55.13,HIT)))

func _spray(origin: Vector2, age: float, strength: float) -> void:
	# Ballistic sheets break into streaks, then separate droplets on descent.
	for i in 174:
		var a := age-fmod(i*.1377,.225)
		if a < 0 or a > 1.11:
			continue
		var theta := i*2.39996
		var r := fmod(i*.61803,1.0)
		var v := Vector2(cos(theta)*(80+220*r),sin(theta)*92-220-406*fmod(i*.347,1.0))*strength
		var p := origin+v*a+Vector2(0,656*a*a*strength)
		var tail := p-(v+Vector2(0,1312*a*strength))*(.009+.026*(1-r)*(1-smoothstep(.08,.47,a)))
		var alpha := (1-smoothstep(origin.y,origin.y+36,p.y))*(1-smoothstep(.51,1.11,a))
		if alpha <= 0:
			continue
		fx.draw_line(tail,p,Color(.81,.96,1,.82*alpha),1+r*2.6,true)
		if i%3 == 0:
			_halo(fx,p,Vector2.ONE*(4+16*r),Color(.58,.85,.97,.55*alpha))

func _batik_wipe() -> void:
	# One continuous fold crosses the lens, covering the gate-to-courtyard cut.
	var p := _u(29.38,30.02)
	var y := lerpf(910,-1540,p)
	var tex := _tex("batik_parang")
	var top := Vector2.ZERO
	var bottom := Vector2.ZERO
	var previous := Color.WHITE
	for i in 65:
		var x := i/64.0
		var phase := x*11.0-p*8
		var a := Vector2(x*1280,y+x*193+66*sin(phase))
		var b := a+Vector2(0,1150-95*sin(phase))
		var tint := Color(.95,.89,.78)*(.58+.3*sin(phase+.8)+.11*cos(phase*2.0))
		tint.a = 1
		if i > 0:
			var u := x-1.0/64.0
			fx.draw_polygon(PackedVector2Array([top,a,b,bottom]),PackedColorArray([previous,tint,tint,previous]),
				PackedVector2Array([Vector2(u,0),Vector2(x,0),Vector2(x,1),Vector2(u,1)]),tex)
			fx.draw_line(top,a,Color(.91,.62,.28),3,true)
			fx.draw_line(bottom,b,Color(.62,.38,.14),4,true)
		top = a
		bottom = b
		previous = tint

# Unwrap the loose end in the plane of the forehead. The far end lifts last,
# following an arc above the hair. The near end stays under the thumb.
func _unwind() -> void:
	var hand := Vector2(386,126)+Vector2(40.96,-14.76)*float(motion.get_shader_parameter("travel"))
	var tip := Vector2(74,153).lerp(Vector2(121,-106),_ease(.69,1.23))
	var peak := Vector2(168,22).lerp(Vector2(276,-216),_ease(.76,1.30))
	var elbow := Vector2(253,65).lerp(Vector2(334,-126),_ease(.84,1.38))
	var tex := _tex("batik_parang")
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var ids := PackedInt32Array()
	var tug := _ease(1.24,1.61)
	for i in 57:
		var f := i/56.
		var u := lerpf(tug,1.,f)
		var mid := tip.bezier_interpolate(peak,elbow,hand,u)
		var slope := tip.bezier_derivative(peak,elbow,hand,u).normalized()
		var width := (5.+7.*sin(PI*f))*(1.-tug)
		var tone := .84+.14*cos(10.*u-2.*t)
		for j in 2:
			points.append(_project(actor,(mid+slope.orthogonal()*width*(j*2.-1.))/Vector2(640,360)))
			uvs.append(Vector2(u,j*.36))
			colors.append(Color(tone,tone*.83,tone*.63))
		if i>0:
			var k := i*2
			ids.append_array(PackedInt32Array([k-2,k-1,k,k,k-1,k+1]))
	RenderingServer.canvas_item_add_triangle_array(fx.get_canvas_item(),ids,points,colors,uvs,PackedInt32Array(),PackedFloat32Array(),tex.get_rid())

func _draw_fx() -> void:
	if t < 1.60:
		_unwind()
	if t >= 29.38 and t < 30.02:
		_batik_wipe()
	if t < 32.9 or (t >= 43.7 and t < 48.79):
		for i in 42:
			var p := Vector2(fposmod(i*263.6+t*13,1280),fposmod(i*74.8-t*(9+i%7),720))
			var a := .15+.13*sin(t*2+i*12)
			_halo(fx,p,Vector2.ONE*(3+i%5),Color(1,.68,.26,a))
			fx.draw_circle(p,.6+i%2*.35,Color(1,.88,.63,a*1.9),true,-1,true)
	if (t >= 32.9 and t < 37.8) or (t >= 48.79 and t < 50.48):
		_thread()
	if (t >= 50.87 and t < 51.55) or (t >= 52.93 and t < 54.55):
		var base := footprint if t >= 53.14 else _project(bg,Vector2(.59,.676))
		for i in 27:
			var a := t-(53.14 if t >= 53.14 else (50.87 if t < 52 else 52.93))-fmod(i*.051,.23)
			if a < 0:
				continue
			var p := base+Vector2(i%6-3+a*(32+i*6),a*(760*a-23-i%7*28))
			var e := Vector2.from_angle(i*21.0+a*9)*(1.5+i%8)
			fx.draw_colored_polygon(PackedVector2Array([p-e,p+e*.82,p+e.orthogonal()*.87]),Color(.15,.12,.13,.95))
			fx.draw_line(p-e,p+e*.82,Color(.84,.61,.39,.76),1,true)
	if t >= HIT and t < 57.15:
		_spray(contact,t-HIT,1)
		_halo(fx,contact-Vector2(0,33),Vector2(109,135),Color(.79,.96,1,.83*_beat(55.90,.229)))
	if t >= 57.15 and t < 62.03:
		for i in 76:
			var r := 1.2+fmod(i*1.76,5)
			var p := Vector2(fmod(i*183.13,1280)+sin(i+t*2)*11,fposmod(i*84.89-t*(78+14*r),754))
			fx.draw_arc(p,r,.28,5.26,12,Color(.49,.93,1,.24),.85,true)
			fx.draw_arc(p,r*.79,3.51,4.62,6,Color(.98,1,1,.65),1.0,true)
		var a := _beat(60.79,.14)
		_halo(fx,Vector2(781,366),Vector2(804,295),Color(1,.70,.16,a))
		_halo(fx,Vector2(781,366),Vector2(1140,19),Color(1,.96,.72,a))
		_halo(fx,Vector2(781,366),Vector2(178,128),Color(1,.99,.89,a))
	if t >= 62.03 and t < 64.42:
		for i in 4:
			_spray(Vector2(146+i*238,451+sin(i*4)*45),t-61.98-.28*i,.54)
	if t >= 64.42 and t < 66.48:
		var swim := _u(64.42,66.48)
		# Small bow crests and streaks where the animated waterline crosses the scales.
		for i in 124:
			var f := fmod(i*.618,1.)
			var u := .12+.754*f
			var age := fposmod(t*1.7+i*.823,1.)
			var v := .591-.239*_ease(65.06,66.46)+.01*sin(u*26.-4.4*t)
			var p := _project(actor,Vector2(u,v))+Vector2(-age*38,age*age*36.-age*23.+6*sin(float(i)))
			var a := sin(PI*age)*.63*(1.-_ease(65.22,66.23))
			_halo(fx,p,Vector2(28.+9.*age,5.),Color(.69,.91,.99,a*.5))
			fx.draw_line(p,p+Vector2(6+i%14,-1.6),Color(.82,.94,1,a),1.3,true)
		for i in 91:
			var w := fposmod(t*1.3+i*.197,1.0)
			var x := 460+382*swim-i*6-w*47
			var y := 490+sin(i*12.8+t*2)*10+w*20+sin(swim*10)*5
			var alpha := .46*sin(PI*w)*(1-_ease(65.79,66.48))
			fx.draw_line(Vector2(x,y),Vector2(x+5+w*20,y-1),Color(.73,.91,1,alpha),1.2,true)
	if t >= 66.48 and t<68.59:
		for i in 7:
			var a := t-66.48
			var p := Vector2(381+i*53+a*(47+i*3),199-absf(i-3)*12-15*a+i%2*19)
			var wing := Vector2(8+i%3,-2+sin(5*a+i*1.3)*4)
			fx.draw_polyline(PackedVector2Array([p+Vector2(-wing.x,wing.y),p+Vector2(-4,-2),p,p+Vector2(4,-2),p+wing]),Color(.14,.074,.079,.82*(1-_ease(67.56,68.47))),1.6,true)
	var foam := .33*_beat(57.15,.12)+.38*_beat(62.03,.096)
	if foam > .003:
		fx.draw_rect(Rect2(0,0,1280,720),Color(.65,.91,1,foam))
	_accents()
	var fade := 1-_ease(0,.48)+_ease(71.65,73.45)
	if fade > 0:
		fx.draw_rect(Rect2(0,0,1280,720),Color(0,0,0,fade))

func _stage_king() -> void:
	puller.stage(bg,_tex("layered/prabu_berpijak"),light,t)

# A moving needle of gold follows the actual folds of the cloth, by distance along the spline.
var route := Curve2D.new()

func _thread() -> void:
	if route.point_count==0:
		var keys := PackedVector2Array([Vector2(248,261),Vector2(364,301),Vector2(322,323),Vector2(570,360),Vector2(595,381),Vector2(339,435),Vector2(360,463),Vector2(582,509),Vector2(584,536),Vector2(481,582),Vector2(527,623),Vector2(627,656)])
		for j in keys.size():
			var tangent := (keys[mini(j+1,keys.size()-1)]-keys[maxi(0,j-1)])*.158
			route.add_point(keys[j],-tangent,tangent)
	var fast := t>40.
	var u := _u(48.79,50.39) if fast else _u(33.12,37.51)
	var total := route.get_baked_length()
	var last := Vector2.ZERO
	for i in 54:
		var f := u*(1.13 if fast else 1.11)-i*.00248
		if f<0. or f>1.:
			continue
		var loc := route.sample_baked(total*f/.738,true) if f<.738 else puller.line_at((f-.738)/.262)
		var pos := bg.transform*loc
		var power := (1.-i/54.)*(.46+.54*f)
		if last!=Vector2.ZERO:
			fx.draw_line(last,pos,Color(1.,.48,.064,power*.55),power*8.+.4,true)
			fx.draw_line(last,pos,Color(1.,.953,.679,power),power*2.5+.3,true)
		if i%4==0:
			_halo(fx,pos,Vector2(35,19)*(.63+f),Color(1.,.55,.15,power*.58))
		if i==0:
			_halo(fx,pos,Vector2(83,4),Color(1,.90,.56,.93))
			_halo(fx,pos,Vector2(8,17),Color(1,.95,.63,.88))
		last=pos

func _accents() -> void:
	# The same gold glint marks the oath, the parting of the hand, then the tear.
	if t>=43.7 and t<48.79 and (t<46.03 or t>47.15):
		var knot := _project(actor,Vector2(.624,.688))
		var pulse := _beat(48.68,.22)
		_halo(fx,knot,Vector2(152,78),Color(1,.62,.12,pulse*.46))
		_halo(fx,knot,Vector2(216,4),Color(1,.91,.58,pulse*.83))
	if t>=52.49 and t<52.93:
		for i in 38:
			var age := t-52.49-fmod(i*.037,.20)
			if age<0.: continue
			var pos := Vector2(552.-age*(820+i*19),340.+i*5+age*(i*21-276))
			fx.draw_line(pos,pos+Vector2(12+16*sin(i*.33),-3),Color(1,.7,.22,.79*(1.-smoothstep(.06,.26,age))),1.6,true)
	if t>55.65 and t<56.91:
		var age := t-HIT
		# Interrupted whitecaps spread along the plane of the water.
		for i in 56:
			var a := i*TAU/56.
			var r := (1.-exp(-age*2.36))*(175.+13*sin(i*22.3))
			var p := contact+Vector2(cos(a)-.26*sin(a),sin(a)*.52)*r
			var k := _beat(56.04,.327)*(.35+.22*sin(i*8.))
			_halo(fx,p,Vector2(19,6),Color(.65,.91,1,k))
	if t>62.03 and t<64.42:
		# Drops detach below the jaw, in the same screen transform as the surf.
		for i in 108:
			var a := fposmod(t-62.03+i*.1327,.61)
			var v := .48+.44*fmod(i*.618,1.)
			var p := _project(bg,Vector2(v,.76-.29*(v-.48)/.44))+Vector2(-82*a,603*a*a)
			var k := sin(PI*a/.61)*_ease(62.03,62.34)*(1.-_ease(64.08,64.42))
			fx.draw_line(p,p+Vector2(1.3,-1.7-11*a),Color(.9,.96,1,.62*k),.75+fmod(i*.39,1.),true)
	if t>=65.21:
		var light_up := _beat(66.48,.32)*.76+_beat(68.04,.53)*.25
		_halo(fx,Vector2(932,236),Vector2(1530,845),Color(1,.79,.47,light_up))
	if t>=67.55:
		var open := _ease(67.55,68.59)
		var sun := _project(sunshine,Vector2(.947,.231))
		_halo(fx,sun,Vector2(550,345),Color(1,.83,.48,.24*open))
		var tear := _project(sunshine,Vector2(.256,.47))
		var a := maxf(0.,t-70.26)
		var w := _beat(70.28,.32)
		_halo(fx,tear,Vector2(20,3),Color(1,.94,.78,w*.85))
		if a>0. and a<.67:
			var p := tear+Vector2(-9*a,855*a*a)
			fx.draw_line(p,p+Vector2(.3,-5.-a*13),Color(1,.87,.67,.73*(1.-smoothstep(.36,.62,a))),1.45,true)
			_halo(fx,p,Vector2(6,10),Color(1,.77,.45,.45*(1.-smoothstep(.36,.62,a))))
		for i in 42:
			var p := Vector2(482+fposmod(i*128.83-16*t,807),fposmod(i*96.138+12*t+8*sin(i+t),720))
			_halo(fx,p,Vector2.ONE*(2+i%5),Color(1,.89,.58,open*(.29+.24*sin(i+t*2))))
