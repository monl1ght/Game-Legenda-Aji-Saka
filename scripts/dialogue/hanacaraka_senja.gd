extends Node2D
## Tempat di Tengah • Chapter 8. All animation is seekable and follows the voice master.
signal finished
const ROOT := "res://assets/cinematics/hanacaraka_senja/"
const MAJETI := "res://assets/cinematics/majeti_senja/"
const AMANAT := "res://assets/cinematics/amanat85/"
const BATTLE := "res://assets/ui/battle/"
const SubtitleStyle := preload("res://scripts/dialogue/cinematic_subtitles.gd")
const Cues = preload("res://scripts/dialogue/hanacaraka_cues.gd")
const Paths = preload("res://scripts/dialogue/hanacaraka_paths.gd")
const Action = preload("res://scripts/dialogue/hanacaraka_gerak.gd")
const Acting = preload("res://scripts/dialogue/hanacaraka_akting.gd")
const Laku = preload("res://scripts/dialogue/hanacaraka_laku.gd")
const Ucap = preload("res://scripts/dialogue/hanacaraka_ucap.gd")
const Ink = preload("res://scripts/shaders/hanacaraka_senja.gdshader")
const Spirits = preload("res://scripts/dialogue/hanacaraka_langit.gd")
const SIZE := Vector2(1280,720)
const MID := Vector2(640,360)
const LENGTH := 320.0
const FILES := {
	"call":"panggil","hormat":"palace","angguk":"palace","shock":"terpaku","wet":"sesal","cry":"isak","handle":"batu_lantai",
	"lift":"pusaka","earth":"bumi","moon":"nisan","seat":"menyambut","look":"menyambut",
	"beach":"ombak","boat_art":"jukung","quiet":"hening","arm_art":"raba",
	"invite":"sisih","pat_art":"tepuk",
	"shore":MAJETI+"perahu","weapons":MAJETI+"pamor","court":MAJETI+"senja_akhir",
	"dora":MAJETI+"dora_dueltidur","sembada":MAJETI+"sembada_dueltidur",
	"hand":MAJETI+"bekas_sembada","both":MAJETI+"dua_dueltidur","dora_hand":MAJETI+"bekas_dora",
	"oath":AMANAT+"dora","gift":AMANAT+"aji","pamit":AMANAT+"pamit","walk":AMANAT+"arrival",
	"swear":"sejajar","kin":"cakrawala","bay":MAJETI+"teluk","pair":MAJETI+"kenangan",
	"smile":MAJETI+"sahabat_senyum","glance":MAJETI+"sahabat_pandang","laugh":MAJETI+"sahabat"
}
const MODES := {"alone":39,"sky":38,"beach":6,"empty":7,"shore":1,"call":2,"shock":3,"grief":4,"wet":5,"court":7,"moon":11,"stone":12,
	"tree":13,"kin":14,"carve":15,"earth":16,"kneel":17,"thought":18,"dawn":20,"trio":21,
	"seat":22,"look":22,"turn":23,"jeda":24,"angguk":36,"menunduk":25,"cry":26,"lift":27,
	"oath":28,"palace":29,"hormat":30,"vow":32,"fajar":33,"invite":34,
	"bay":19,"glance":19,"swear":40,"pamit":19,"smile":19,"pair":19,"walk":19,"laugh":19}
# Safe, independent coverage masks for the sea. No UV motion across hands, faces or headstones.
const WATER := {
	"shore":Vector4(.33,.92,.483,.71),"call":Vector4(.753,1.,.5,.55),"shock":Vector4(.299,.648,.605,.696),"turn":Vector4(.229,.348,.27,.343),"jeda":Vector4(.229,.348,.27,.343),
	"grief":Vector4(.574,.765,.223,.323),"court":Vector4(.46,.58,.139,.211),
	"wet":Vector4(.696,1.,.712,.855),"cry":Vector4(.71,1.,.571,.65),
	"fajar":Vector4(.40,.648,.418,.662),
	"lift":Vector4(.72,1.,.85,.937),
	"sky":Vector4(-.04,1.04,.736,1.04),"tree":Vector4(-.04,1.04,.778,1.04),
	"moon":Vector4(.32,.995,.504,.72),"kneel":Vector4(.32,1.03,.473,.70),
	"carve":Vector4(.316,.824,.48,.71),"dawn":Vector4(.28,.98,.41,.562),
	"trio":Vector4(.28,.98,.41,.562),"seat":Vector4(.35,.69,.40,.635),
	"look":Vector4(.35,.69,.40,.635),"vow":Vector4(-.04,.35,.61,.754),
	"bay":Vector4(.28,.84,.56,.87),"pair":Vector4(.28,.425,.51,.67)
}
# Shot time, plate, lens at start and end, aim point in the original 16:9 plate,
# camera travel in thousandths of the frame, duration of incoming dissolve.
const CUTS := [
	[0.0,"beach",1.20,1.035,0.427,0.561,78,-58,0.0],
	[4.42,"call",1.083,1.083,0.5,0.5,0,0,0.56],
	[7.07,"empty",1.022,1.083,0.5,0.487,0,0,0.0],
	[9.46,"shore",1.04,1.0,0.5,0.5,0,0,0.0],
	[12.43,"empty",1.16,1.19,0.5,0.53,0,0,0.0],
	[16.22,"weapons",1.16,1.09,0.37,0.51,72,26,0.28],
	[20.39,"shock",1.127,1.127,0.5,0.5,0,0,0.0],
	[23.84,"both",1.16,1.054,0.6,0.6,-49,-21,0.0],
	[26.03,"shock",1.18,1.18,0.57,0.49,0,0,0.0],
	[27.61,"court",1.035,1.16,0.5,0.505,0,26,0.0],
	[32.8,"dora",1.12,1.018,0.456,0.55,14,-9,0.48],
	[35.54,"grief",1.07,1.07,0.5,0.5,0,0,0.0],
	[39.98,"dora_hand",1.16,1.043,0.426,0.595,46,-24,0.24],
	[43.08,"menunduk",1.14,1.14,0.45,0.55,0,0,0.0],
	[52.26,"weapons",1.048,1.085,0.5,0.5,0,0,0.56],
	[55.49,"turn",1.058,1.058,0.5,0.5,0,0,0.0],
	[58.86,"hand",1.011,1.05,0.5,0.5,0,0,0.0],
	[61.27,"quiet",1.0,1.0,0.5,0.5,0,0,0.0],
	[65.86,"jeda",1.087,1.087,0.5,0.5,0,0,0.0],
	[69.52,"sembada",1.102,1.016,0.58,0.51,-32,0,0.36],
	[73.76,"gift",1.145,1.024,0.42,0.49,26,0,0.72],
	[75.81,"oath",1.117,1.117,0.5,0.5,0,0,0.0],
	[79.99,"quiet",1.123,1.123,0.456,0.521,0,0,0.32],
	[83.41,"palace",1.012,1.012,0.5,0.5,0,0,0.39],
	[86.94,"hormat",1.012,1.012,0.5,0.5,0,0,0.0],
	[87.15,"angguk",1.012,1.012,0.5,0.5,0,0,0.0],
	[90.63,"quiet",1.0,1.0,0.5,0.5,0,0,0.0],
	[96.19,"sembada",1.04,1.16,0.51,0.5,26,-15,0.45],
	[98.96,"both",1.16,1.16,0.425,0.564,72,0,0.35],
	[104.74,"wet",1.088,1.088,0.5,0.5,0,0,0.0],
	[110.91,"cry",1.103,1.103,0.5,0.5,0,0,0.0],
	[115.79,"alone",1.095,1.041,0.5,0.525,0,-9,0.94],
	[119.35,"handle",1.0,1.0,0.5,0.5,0,0,0.0],
	[121.33,"lift",1.02,1.02,0.5,0.5,0,0,0.0],
	[125.19,"sky",1.119,1.016,0.5,0.52,0,0,1.21],
	[129.88,"earth",1.015,1.015,0.5,0.5,0,0,0.64],
	[134.87,"kneel",1.045,1.045,0.514,0.51,0,0,0.0],
	[140.77,"moon",1.016,1.034,0.5,0.5,0,0,0.84],
	[146.98,"sky",1.08,1.16,0.5,0.46,20,-24,1.07],
	[151.43,"earth",1.13,1.13,0.522,0.477,0,0,0.6],
	[155.09,"carve",1.066,1.081,0.52,0.5,0,0,0.48],
	[160.16,"thought",1.144,1.026,0.564,0.473,-23,15,0.0],
	[164.42,"carve",1.11,1.115,0.49,0.55,0,0,0.46],
	[169.24,"stone",1.374,1.033,0.373,0.369,143,122,0.42],
	[178.89,"pamit",1.148,1.03,0.455,0.511,24,-6,0.74],
	[182.94,"walk",1.037,1.16,0.5,0.51,-23,-16,0.32],
	[186.97,"pair",1.136,1.016,0.469,0.55,18,-22,0.69],
	[191.18,"stone",1.232,1.056,0.422,0.425,119,63,0.64],
	[200.28,"swear",1.018,1.054,0.504,0.48,0,0,0.5],
	[204.42,"both",1.065,1.16,0.5,0.512,0,22,0.54],
	[208.17,"sky",1.16,1.042,0.461,0.63,20,-60,0.83],
	[213.08,"stone",1.176,1.032,0.431,0.55,86,-37,0.42],
	[221.5,"sky",1.008,1.008,0.5,0.5,0,0,0.65],
	[226.1,"kin",1.008,1.008,0.5,0.5,0,0,0.42],
	[231.7,"tree",1.113,1.007,0.5,0.532,0,-15,0.72],
	[240.97,"carve",1.082,1.082,0.52,0.50,0,0,1.2],
	[245.32,"stone",1.2,1.043,0.431,0.581,88,-65,0.55],
	[250.84,"thought",1.16,1.15,0.595,0.585,7,-10,0.08],
	[251.8,"stone",1.09,1.052,0.54,0.54,-18,-18,0.07],
	[255.19,"thought",1.16,1.19,0.569,0.58,0,0,0.0],
	[257.49,"stone",1.29,1.22,0.61,0.61,0,0,0.066],
	[260.07,"glance",1.103,1.038,0.5,0.47,0,13,1.03],
	[262.84,"smile",1.038,1.038,0.5,0.496,0,0,0.0],
	[265.7,"stone",1.143,1.004,0.5,0.514,0,-14,0.91],
	[271.31,"vow",1.047,1.047,0.5,0.5,0,0,0.88],
	[277.02,"dawn",1.10,1.04,0.5,0.5,0,0,0.78],
	[282.12,"stone",1.068,1.014,0.499,0.519,0,-18,1.01],
	[289.26,"bay",1.16,1.045,0.406,0.571,33,-28,1.33],
	[294.18,"seat",1.094,1.094,0.542,0.48,0,0,0.73],
	[296.93,"invite",1.04,1.04,0.5,0.5,0,0,0.0],
	[299.55,"look",1.16,1.16,0.435,0.462,0,0,0.0],
	[304.17,"fajar",1.008,1.008,0.5,0.5,0,0,0.0],
	[305.85,"trio",1.018,1.018,0.5,0.5,0,0,0.37],
	[308.78,"dawn",1.018,1.018,0.5,0.5,0,0,1.91],
]

# Drawing-space landmarks. X/Y are the lip seam, Z is the half-width and W its slope.
const LIPS := {
	"call":Vector4(845,423,38,.136), "shock":Vector4(1032,603,56,-.128),
	"wet":Vector4(883,634,71,.146), "vow":Vector4(1066,356,15,.038),
	"palace":Vector4(1061,424,44,-.28), "oath":Vector4(1011,468,61,-.323),
	"look":Vector4(494,352,21,.40), "grief":Vector4(658,431,28,.082),
	"seat":Vector4(1254,372,23,-.416), "turn":Vector4(1062,298,22,.002),
	"jeda":Vector4(1010,400,27,-.064)
}
# Alternate art is registered at the lip corners in the original drawing.
# Each row gives drawing, centre, half width, slope and painted half height.
const SPEAKING := {
	"call":["menyeru",Vector4(851,440,32,.16),30.],
	"shock":["tercekat",Vector4(1034,609,56,-.128),29.],
	"grief":["bisik",Vector4(660,438,25,.08),12.],
	"wet":["maaf",Vector4(885,649,70,.146),31.],
	"oath":["bertutur",Vector4(1011,486,47,-.28),24.],
	"palace":["setia",Vector4(1059,434,41,-.25),19.],
	"vow":["pamit_sunyi",Vector4(1064,360,15,.05),6.],
	"seat":["sapa",Vector4(1251,375,23,-.36),9.],
	"look":["sapa",Vector4(497,354,22,.34),8.]
}
const CUTOUTS := {
	"grief":ROOT+"batas_grief.svg", "menunduk":ROOT+"batas_menunduk.svg"
}
const PIVOT := {"grief":Vector2(490,274),"menunduk":Vector2(684,398)}
const PROPS := {"quiet":"arm_art","handle":"angkat","invite":"pat_art"}
const FIELD := ROOT + "aksara.png"
const PlateWindow := preload("res://scripts/dialogue/cinematic_plate_window.gd")
const PLATE_SAMPLERS := [&"resting", &"acting", &"lids", &"outline", &"plate", &"anchor", &"smile", &"jukung", &"field"]
var bg := TextureRect.new()
var front := TextureRect.new()
var fx := Node2D.new()
var spirits := Spirits.new()
var _plate_window: PlateWindow
var _resident_cut := -1
var _resident_outgoing := -2
var tracks: Array[AudioStreamPlayer] = []
var mixer: Node
var last_levels := Vector3(-1,-1,-1)
var latency := 0.
var t := 0.
var playback := false
var replay := false
var subs := false
var held := 0.
var armed := false
var index := 0
var speaker := Label.new()
var caption := Label.new()
var subtitle := Control.new()
var light := GradientTexture2D.new()
var pen := Vector2.ZERO
var strength := 0.
var writing := 0.
var stroke := -1
var grip_amount := 0.
var stone_frame := Vector4.ZERO
var stone_alpha := 0.
var speech := Vector2.ZERO

func _ready() -> void:
	set_process(false)
	for layer in [bg,front]:
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.size = SIZE
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		layer.material = ShaderMaterial.new()
		layer.material.shader = Ink
		add_child(layer)
		layer.add_child(Action.new())
	add_child(spirits)
	add_child(fx)
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(.5,.5)
	light.fill_to = Vector2(1,.5)
	light.width = 256
	light.height = 256
	light.gradient = Gradient.new()
	light.gradient.offsets = PackedFloat32Array([0.,.12,.39,.71,1.])
	light.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.76),Color(1,1,1,.32),Color(1,1,1,.08),Color(1,1,1,0)])
	fx.draw.connect(_draw_fx)
	_setup_subtitles()
	_plate_window = PlateWindow.new(SceneManager.transition_resources)
	spirits.plates = _plate_window
	seek(0.)

func _path(id: String) -> String:
	var key: String = FILES.get(id,id)
	return (key if key.begins_with("res://") else ROOT+key)+".png"

func _tex(id: String) -> Texture2D:
	return _plate_window.texture(_path(id))

func _stream() -> void:
	_plate_window.collect()

func _cut_paths(cut: int, paths: Array[String]) -> void:
	var id: String = CUTS[cut][1]
	if id in ["hormat", "angguk"]:
		id = "palace"
	var rig := "seat" if id == "look" else id
	var voice := "grief" if id == "menunduk" else id
	var alt: Array = SPEAKING.get(voice, [{"tree":"sky", "kin":"sky"}.get(id,id), Vector4.ZERO, 0.])
	var keys: Array[String] = [id, alt[0], Laku.EYES.get(id, Acting.EYES.get(rig, alt[0]))]
	if Laku.MATTE.has(id):
		keys.append(Laku.BACK[id])
		paths.append(Laku.MATTE[id])
		if id == "trio":
			paths.append(Laku.FRIENDS)
	elif Acting.MATTES.has(rig):
		keys.append(Acting.BACK[rig])
		paths.append(Acting.MATTES[rig])
		if rig == "call":
			paths.append(Acting.SHOUT)
	elif CUTOUTS.has(id):
		keys.append_array(["di_sisi", "grief"])
		paths.append(CUTOUTS[id])
	if id == "beach":
		keys.append("boat_art")
	if id == "stone":
		keys.append_array(["smile", "grip"])
		paths.append(FIELD)
	if PROPS.has(id):
		keys.append(PROPS[id])
	for key: String in keys:
		paths.append(_path(key))
	Spirits.add_paths(CUTS[cut][0], CUTS[cut + 1][0] if cut + 1 < CUTS.size() else LENGTH, paths)

func _window_for_cut(outgoing: int) -> void:
	if _resident_cut == index and _resident_outgoing == outgoing:
		return
	_resident_cut = index
	_resident_outgoing = outgoing
	var paths: Array[String] = []
	if outgoing >= 0:
		_cut_paths(outgoing, paths)
	_cut_paths(index, paths)
	var next: Array[String] = []
	if index + 1 < CUTS.size():
		_cut_paths(index + 1, next)
	paths.append_array(next)
	_plate_window.set_paths(paths, next)

func _clear_plate(layer: TextureRect) -> void:
	layer.texture = null
	layer.set_meta("draw_id", "")
	var material: ShaderMaterial = layer.material
	for sampler: StringName in PLATE_SAMPLERS:
		material.set_shader_parameter(sampler, null)
	layer.get_child(0).prop = null

func _exit_tree() -> void:
	_clear_plate(bg)
	_clear_plate(front)
	_plate_window.clear()
	for player in tracks:
		player.stop()
		player.stream = null

func film_duration() -> float:
	return LENGTH

func play() -> void:
	if playback:
		return
	subs = true
	replay = get_node("/root/Game").cleared.has("n7_hanacaraka")
	mixer = get_node_or_null("/root/AudioManager")
	latency = AudioServer.get_output_latency()
	_stream()
	for stem in ["sabda","gending","alam"]:
		var player := AudioStreamPlayer.new()
		player.stream = load(ROOT+stem+".ogg")
		add_child(player)
		tracks.append(player)
	_sync_volume()
	for player in tracks:
		player.play()
	playback = true
	set_process(true)

func _sync_volume() -> void:
	if not mixer:
		return
	var levels := Vector3(mixer.vo_vol/.5,mixer.bgm_vol/.72,mixer.sfx_vol/.85)*(float(mixer.master_vol)/.85)
	if levels != last_levels:
		last_levels = levels
		for i in tracks.size():
			tracks[i].volume_db = linear_to_db(maxf(.00001,levels[i]))

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		held = 0.
		armed = false

func _input(event: InputEvent) -> void:
	if playback and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_C:
		subs = not subs
		_update_subtitle()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	_stream()
	_sync_volume()
	if replay:
		var down := Input.is_action_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		if not down:
			armed = true
		held = held+delta if down and armed and t>.65 else 0.
		if held>=1.15:
			_finish()
			return
	var next := t+delta
	if tracks[0].playing:
		var clock := tracks[0].get_playback_position()+AudioServer.get_time_since_last_mix()-latency
		next = maxf(t,clock if absf(next-clock)>.085 else lerpf(next,clock,.16))
	seek(next)
	if t>=LENGTH:
		_finish()

func _finish() -> void:
	if not playback:
		return
	playback = false
	set_process(false)
	for player in tracks:
		player.stop()
	finished.emit()

func _setup_subtitles() -> void:
	add_child(subtitle)
	SubtitleStyle.apply_style(subtitle,speaker,caption)

func _update_subtitle() -> void:
	subtitle.hide()
	if not subs:
		return
	for cue in Cues.CAPTIONS:
		if t>=cue[0] and t<cue[1]:
			caption.text = cue[2]
			speaker.text = cue[3]
			subtitle.position.y = 575. if t>=169.24 and t<289.26 else 538.
			subtitle.modulate.a = _window(cue[0],cue[1],.095)
			subtitle.show()
			return

func _voice() -> Vector2:
	for sample in Cues.SPEECH:
		var f: float = (t-sample[0])*50.
		if f<0.:
			break
		if f<sample[1].size()-1:
			var i := int(f)
			var a := Vector2(sample[1][i],sample[2][i])
			var b := Vector2(sample[1][i+1],sample[2][i+1])
			return a.lerp(b,f-i)*.01
	return Vector2.ZERO

func _ease(a: float,b: float) -> float:
	return smoothstep(a,b,t)

func _window(a: float,b: float,f: float) -> float:
	return _ease(a,a+f)*(1.-_ease(b-f,b))

func _beat(at: float,width: float) -> float:
	return exp(-pow((t-at)/width,2.))

func _trace(i: int,u: float) -> Vector2:
	var path: Array = Paths.TRACES[i]
	var f := clampf(u,0.,1.)*64.
	var j := mini(int(f),63)*2
	var p := Vector2(path[j],path[j+1]).lerp(Vector2(path[j+2],path[j+3]),f-j*.5)
	return Vector2(272+184*(i%5),180+116*floori(i/5.))+(p-Vector2(120,120))*.814

func _engrave() -> void:
	stone_alpha = 0.
	strength = 0.
	grip_amount = 0.
	if t<169.:
		return
	writing = 0.
	for i in 20:
		var at: float = Cues.LETTERS[i]
		var end: float = Cues.LETTERS[i+1] if i%5<4 else at+1.2
		var lift := at+minf(.685,(end-at)*.73)
		if t<at-.62:
			break
		if i%5==0:
			if t<at:
				pen = _trace(i,0.)+Vector2(74,-58)*(1.-_ease(at-.62,at))
				grip_amount = _ease(at-.62,at-.10)
				break
		if t<at:
			break
		stroke = i
		var cut := _ease(at,lift)
		writing = i+cut
		strength = _window(at-.03,lift+.045,.081)
		pen = _trace(i,cut)
		grip_amount = 1.
		if i%5<4 and t<end:
			var jump := _ease(lift,end)
			pen = pen.lerp(_trace(i+1,0.),jump)-Vector2(0,19*sin(jump*PI))
			break
		if i%5==4:
			pen += Vector2(126,-64)*_ease(lift,lift+.59)
			grip_amount = 1.-_ease(lift+.07,lift+.59)
	if writing>=20.:
		writing += maxf(0.,t-252.82)
	elif int(writing)%5==0 and writing>0. and grip_amount==0.:
		writing += .001

# Key the head about its ear, then follow through the shoulder and back.
# The resting forearms and environment have their own, stationary plates.
func _acting_pose(id: String) -> Vector4:
	if id=="vow":
		return Laku.pose(id,t)
	if id=="grief":
		var hear := _ease(35.55,36.78)
		var breath := _beat(37.46,.31)
		var falter := _ease(38.25,40.)
		return Vector4(-12.+17.*hear+14.*falter, -11.+14.*hear-10.*breath+14.*falter,
			-.054+.064*hear-.019*breath+.038*falter,7.*hear-12.*breath+6.*falter)
	if id=="menunduk":
		# Work backwards from forehead contact. The neck tips first, then the
		# back follows, with the last breath absorbed at the planted elbow.
		var inhale := _beat(44.87,.47)+.78*_beat(47.05,.36)
		var listen := 1.-_ease(43.29,46.65)
		var tip := 1.-_ease(47.05,49.38)
		var lower := 1.-_ease(47.37,49.59)
		var fall := 1.-_ease(47.69,49.78)
		var sob := _beat(46.5,.19)+.5*_beat(46.83,.15)+.78*_beat(49.94,.22)+.44*_beat(50.46,.27)
		return Vector4(-23.*listen-39.*tip-102.*lower-6.*inhale,
			-14.*listen-37.*tip-45.*lower-8.*inhale,
			-.049*listen-.214*tip-.064*lower-.014*inhale,
			-54.*fall-12.*listen-10.*inhale-6.*sob+2.*sin(t*2.3))
	return Vector4.ZERO

func _compose(layer: TextureRect,i: int,alpha: float) -> void:
	var c: Array = CUTS[i]
	var id: String = c[1]
	# Keep one continuous salutation. Its three editorial markers are seekable.
	if id in ["hormat","angguk"]:
		id = "palace"
	var rig := "seat" if id=="look" else id
	var speaker := "grief" if id=="menunduk" else id
	var end: float = CUTS[i+1][0] if i+1<CUTS.size() else 315.
	var u := _ease(c[0],end)
	if id=="beach":
		# The camera is already travelling as the image comes up. Ease out
		# through the dissolve instead of braking at the next cut marker.
		u = 1.-pow(1.-clampf(t/5.24,0.,1.),1.78)
	var zoom := lerpf(c[2],c[3],u)
	var aim := Vector2(c[4],c[5])+Vector2(c[6],c[7])*u*.001
	# These paths are independent of the voice envelope. Share a single lens
	# across every drawing in the forehead contact and bow.
	if id=="menunduk":
		var settle := _ease(49.52,52.78)
		zoom -= .047*settle
		aim.x += .022*settle
	elif id=="palace":
		var low := _ease(87.76,90.71)
		zoom += .025*low
		aim.y += .01*low
	elif id=="cry":
		zoom += .066*_ease(111.64,116.35)
		aim += Vector2(-.016,.022)*_ease(111.64,116.35)
	elif id=="look":
		zoom -= .072*_ease(300.85,304.17)
		aim.x += .061*_ease(300.85,304.17)
	var span := 1./zoom
	var framing := Vector4(clampf(aim.x-span*.5,0.,1.-span),clampf(aim.y-span*.5,0.,1.-span),span,span)
	var tex := _tex(id)
	var mat: ShaderMaterial = layer.material
	if layer.texture!=tex or layer.get_meta("draw_id","")!=id:
		_clear_plate(layer)
		layer.set_meta("draw_id",id)
		layer.texture = tex
		mat.set_shader_parameter("resting",tex)
		if id=="beach":
			mat.set_shader_parameter("jukung",_tex("boat_art"))
		var alt: Array = SPEAKING.get(speaker,[{"tree":"sky","kin":"sky"}.get(id,id),Vector4.ZERO,0.])
		mat.set_shader_parameter("acting",_tex(alt[0]))
		mat.set_shader_parameter("painted",alt[1])
		mat.set_shader_parameter("depth_px",alt[2])
		mat.set_shader_parameter("lids",_tex(Laku.EYES.get(id,Acting.EYES.get(rig,alt[0]))))
		mat.set_shader_parameter("separated",Acting.MATTES.has(rig))
		mat.set_shader_parameter("staged",Laku.MATTE.has(id))
		if Laku.MATTE.has(id):
			mat.set_shader_parameter("outline",_plate_window.texture(Laku.MATTE[id]))
			mat.set_shader_parameter("plate",_tex(Laku.BACK[id]))
			mat.set_shader_parameter("pivot",Laku.ORIGIN[id])
			if id=="trio":
				mat.set_shader_parameter("anchor",_plate_window.texture(Laku.FRIENDS))
		elif Acting.MATTES.has(rig):
			mat.set_shader_parameter("outline",_plate_window.texture(Acting.MATTES[rig]))
			mat.set_shader_parameter("pivot",Acting.ORIGIN[rig])
			mat.set_shader_parameter("plate",_tex(Acting.BACK[rig]))
			if rig=="call":
				mat.set_shader_parameter("anchor",_plate_window.texture(Acting.SHOUT))
		elif CUTOUTS.has(id):
			mat.set_shader_parameter("outline",_plate_window.texture(CUTOUTS[id]))
			mat.set_shader_parameter("plate",_tex("di_sisi"))
			mat.set_shader_parameter("anchor",_tex("grief"))
			mat.set_shader_parameter("pivot",PIVOT[id])
		if id=="stone":
			mat.set_shader_parameter("field", _plate_window.texture(FIELD))
			mat.set_shader_parameter("smile",_tex("smile"))
	if id=="beach":
		mat.set_shader_parameter("sailing",Action.sailing(t))
	if id=="stone":
		stone_frame = framing
		stone_alpha = alpha
		mat.set_shader_parameter("pen",pen)
		mat.set_shader_parameter("writing",writing)
		mat.set_shader_parameter("awareness",strength)
	if Laku.MATTE.has(id):
		mat.set_shader_parameter("bone",Laku.pose(id,t))
		var tool := Laku.hand(id,t)
		if id=="carve":
			mat.set_shader_parameter("tear_release",Laku.release_time(id,t))
		if id=="swear":
			var answer := _beat(202.38,.40)+.53*_beat(203.05,.27)
			tool = Vector4(-7.*answer,-14.*answer,-.046*answer,-7.*answer)
		mat.set_shader_parameter("companion",tool)
	elif CUTOUTS.has(id):
		mat.set_shader_parameter("bone",_acting_pose(id))
	elif Acting.MATTES.has(rig):
		mat.set_shader_parameter("bone",Acting.pose(rig,t))
		if rig=="seat":
			mat.set_shader_parameter("companion",Acting.pose("look",t))
			mat.set_shader_parameter("second_blink",Acting.eyelid("look",t))
	var blink := Laku.lids(speaker if id=="menunduk" else rig,t)
	var action = layer.get_child(0)
	action.pose(id,t,_tex(PROPS[id]) if PROPS.has(id) else null,framing,alpha,light)
	mat.set_shader_parameter("viseme",Ucap.shape(speaker,t,speech.x))
	mat.set_shader_parameter("scene",MODES.get(id,0))
	mat.set_shader_parameter("mouth",LIPS.get(speaker,Vector4.ZERO))
	mat.set_shader_parameter("water",WATER.get(id,Vector4.ZERO))
	mat.set_shader_parameter("blink",blink)
	mat.set_shader_parameter("framing",framing)
	mat.set_shader_parameter("opacity",alpha)
	mat.set_shader_parameter("clock",t)
	mat.set_shader_parameter("shade",.48*_window(27.,34.2,1.32)+.78*_window(115.4,126.2,4.)+.71*_window(150.,268.,8.)*float(id=="stone")+.51*_window(203.9,209.2,1.6))
	mat.set_shader_parameter("light",.32*_beat(74.18,.48)+.20*_beat(83.8,.47)+.18*_beat(178.98,.6)+.26*_beat(226.2,.34)+.36*_beat(260.57,.67)+.32*_beat(294.32,.83))

func seek(seconds: float) -> void:
	t = clampf(seconds,0.,LENGTH)
	index = 0
	while index+1<CUTS.size() and t>=CUTS[index+1][0]:
		index += 1
	_engrave()
	speech = _voice()
	var start: float = CUTS[index][0]
	var fade: float = CUTS[index][8]
	front.visible = fade>0. and t<start+fade
	_window_for_cut(index - 1 if front.visible else -1)
	if front.visible:
		var mix_amount := _ease(start,start+fade)
		_compose(bg,index-1,1.)
		if CUTS[index-1][1]=="stone":
			stone_alpha = 1.-mix_amount
		_compose(front,index,mix_amount)
	else:
		_compose(bg,index,1.)
		if front.texture != null:
			_clear_plate(front)
	spirits.pose(t,light)
	_update_subtitle()
	fx.queue_redraw()


func _halo(p: Vector2,r: Vector2,color: Color) -> void:
	fx.draw_texture_rect(light,Rect2(p-r,r*2.),false,color)

func _gleam(p: Vector2,a: float,r: float) -> void:
	_halo(p,Vector2.ONE*r,Color(1.,.56,.14,.57*a))
	_halo(p,Vector2(r*1.92,1.45),Color(1.,.89,.54,.79*a))
	_halo(p,Vector2(1.5,r*.47),Color(1.,.88,.58,.91*a))
	_halo(p,Vector2.ONE*r*.17,Color(1.,1.,.97,a))

func _carving() -> void:
	if stone_alpha<.005:
		return
	var local := Vector2(stone_frame.x,stone_frame.y)*SIZE
	var zoom := 1./stone_frame.z
	var a := grip_amount*stone_alpha
	if a>.001:
		var at := (pen-local)*zoom
		var angle := .42-.11*(pen.y/720.)+.023*sin(t*3.5)
		var scale_factor := maxf(.54*zoom,(1360.-at.x)/1375.)
		var rect := Rect2(-122,-921,1672,941)
		var grip := _tex("grip")
		fx.draw_set_transform(at+Vector2(3,7),angle,Vector2.ONE*scale_factor)
		fx.draw_texture_rect(grip,rect,false,Color(.04,.02,.01,.46*a))
		fx.draw_set_transform(at,angle,Vector2.ONE*scale_factor)
		fx.draw_texture_rect(grip,rect,false,Color(.98,.94,.91,a))
		fx.draw_set_transform(Vector2.ZERO)
		_gleam(at,strength*a,34.)
		for branch in 16:
			var u := fposmod(branch*.469+t*3.1,1.)
			var origin := at+Vector2.from_angle(-2.94+branch*.169)*u*(11+branch*1.43)
			origin.y += 13.*u*u
			var radius := (1.-u)*3.7
			_halo(origin,Vector2.ONE*radius,Color(1.,.79,.31,(1.-u)*strength*a))
	if t>=257.49 and t<260.:
		var target := (Vector2(1007,532)-local)*zoom
		var falling := clampf((t-257.49)/.23,0.,1.)
		var at := target-Vector2(0,562*(1.-falling*falling))
		_gleam(at,1.-_ease(257.72,258.17),22.)
		if falling<1.:
			fx.draw_circle(at,4.,Color(.87,.96,1.,.95),true,-1.,true)
		else:
			for j in 12:
				var age := t-257.72
				var q := target+Vector2.from_angle(j*2.399)*age*88.
				q.y += -age*(67.+j*9.)+age*age*220.
				_halo(q,Vector2(2.8,3.9),Color(.87,.94,1.,.93*(1.-_ease(257.89,258.29))))

func _wind() -> void:
	var day := _window(73.6,80.4,.74)+_window(83.,90.9,.63)+_window(178.73,191.94,1.16)+_window(259.9,266.39,1.)+_window(289.3,314.,1.65)
	var night := _window(124.8,169.6,2.)+_window(208.2,213.5,.49)+_window(221.,246.,1.14)
	var drift := .63*_window(.2,18.9,2.43)+.78*_window(115.5,125.37,1.67)+day
	for i in 58:
		var phase := i*1.74+t*(.74+.1*(i%5))
		var x := fposmod(i*159.71+t*(4.+i%16)+9.*sin(phase),1360.)-40.
		var y := fposmod(i*293.72-t*(5.+i%21)+19.*sin(phase*.63),792.)-36.
		var a := pow(.5+.5*sin(phase),2.)*(.13+.28*day+.38*night)
		var r := 1.8+i%4
		var color := Color(1.,.8,.37,a)
		if night>0. and i%3==0:
			color = Color(.58,.9,1.,a)
		_halo(Vector2(x,y),Vector2.ONE*r,color)
		if night>0. and i%4==0:
			_halo(Vector2(x,y),Vector2.ONE*r*3.4,Color(color,a*.25))
	if drift>.01:
		for i in 9:
			var f := fposmod(t*(.089+(i%4)*.017)+i*.234,1.)
			var at := Vector2(fposmod(i*351.+f*496.+sin(13.*f+i)*60.,1560.)-140.,810.*f-43.+24.*sin(15.*f+i))
			var a := sin(f*PI)*drift*.87
			var axis := Vector2.from_angle(.67*sin(t*2.+i)+.21)*(6.+i*.95)
			var n := axis.orthogonal()*(.15+.34*absf(cos(t*3.+i)))
			fx.draw_colored_polygon(PackedVector2Array([at-axis,at-axis*.41+n*.72,at+n,at+axis,at+.14*axis-n*.78,at-axis*.48-n*.54]),Color(.77,.385,.073,a))
			fx.draw_line(at-axis*1.12,at+axis,Color(1.,.843,.39,a),.82,true)

func _swifts() -> void:
	for start in [1.2,10.,181.31,290.3,305.1]:
		for i in 2:
			var f: float = (t-start-i*.26)/4.1
			if f<=0. or f>=1.:
				continue
			var p := Vector2(327.+692.*f,197.-123.*f+28.*i+27.*cos(f*PI*1.6))
			var k := sin(12.*t+i)*6.
			var wings := PackedVector2Array([p+Vector2(-12,k),p+Vector2(-6,-1),p+Vector2(.1,1.4),p+Vector2(6,-3),p+Vector2(12,k-3)])
			fx.draw_polyline(wings,Color(.11,.064,.105,.79*_window(start+i*.26,start+i*.26+4.1,.57)),1.34,true)

func _draw_fx() -> void:
	_carving()
	_wind()
	_swifts()
	if t>4.17 and t<5.36:
		var sun := _beat(4.70,.277)
		_halo(Vector2(275,222),Vector2(1320,985),Color(1.,.74,.39,.34*sun))
		_halo(Vector2(448,253),Vector2(912,118),Color(1.,.89,.66,.19*sun))
	if t>293. and t<313.:
		var a := _window(293.,313.,1.48)*(1.-_window(296.84,299.67,.1))
		_halo(Vector2(762,251),Vector2(321,184),Color(1.,.73,.31,a*.15))
		_halo(Vector2(762,251),Vector2(421,6),Color(1.,.77,.53,a*.09))
	if t>230. and t<242.:
		var a := _beat(236.31,1.32)
		_gleam(Vector2(640,532),a,139.)
		_halo(Vector2(640,532),Vector2(790,6),Color(1.,.82,.39,a*.39))
	var fade := 1.-_ease(0.,.74)+_ease(312.03,314.21)
	if fade>0.:
		fx.draw_rect(Rect2(Vector2.ZERO,SIZE),Color(.019,.014,.029,fade))
	if t>313.64:
		var a := _window(313.64,319.76,1.14)
		var font: Font = get_node("/root/Game").serif
		fx.draw_string(font,Vector2(0,347),"Untuk Dora dan Sembada.",HORIZONTAL_ALIGNMENT_CENTER,1280,35,Color(.989,.877,.68,a))
		fx.draw_string(font,Vector2(0,393),"Dua sahabat yang tak pernah mengingkari janjinya.",HORIZONTAL_ALIGNMENT_CENTER,1280,22,Color(.94,.883,.80,a*_ease(314.49,315.62)))
	if held>.14:
		fx.draw_string(ThemeDB.fallback_font,Vector2(1008,58),"Tahan untuk lewati",HORIZONTAL_ALIGNMENT_CENTER,220,19,Color("fff2cc"))
		fx.draw_rect(Rect2(1008,70,220.*held/1.15,2),Color("fad386"))

