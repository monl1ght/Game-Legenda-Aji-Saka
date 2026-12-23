extends Node2D
## Senja di Majeti · Chapter 7. The mix, effects, captions, and animation share one clock.
signal finished
const ROOT := "res://assets/cinematics/majeti_senja/"
const Cues := preload("res://scripts/dialogue/majeti_cues.gd")
const Ink := preload("res://scripts/shaders/majeti_senja.gdshader")
const SIZE := Vector2(1280,720)
const HALF := Vector2(.5,.5)
const GUIDE := Vector2(500,282)
const Gesture := preload("res://scripts/dialogue/majeti_gesture.gd")
const PlateWindow := preload("res://scripts/dialogue/cinematic_plate_window.gd")
const ART := {"pusaka":"pamor","dora":"dora_duel","sembada":"sembada_duel",
	"dua":"dua_duel","jaridora":"bekas_dora","jarisembada":"bekas_sembada",
	"tempat":"lantai","bahu":"sahabat","mata":"pantulan","tutup":"senja_akhir"}
const LIMB := {"tempat":"tempat","jaridora":"bekas_dora","jarisembada":"bekas_sembada"}
const MODES := {"sembada":1,"dora":2,"dua":3,"jaridora":4,"jarisembada":5,
	"perahu":6,"kenangan":7,"tempat":8,"teluk":9,"pusaka":10,"tutup":11,"bahu":12,"mata":13}
const ALT := {"jaridora":"angkat_dora","jarisembada":"angkat_sembada","bahu":"sahabat_senyum"}
const LAUGH_T0 := 36.10
const LAUGH_FPS := 60.
const LAUGH_DORA := [0, 0, 0, 0, 0, 0, 23, 16, 30, 82, 95, 99, 98, 81, 69, 57, 48, 33, 23, 16, 11, 7, 44, 70, 71, 76, 86, 78, 54, 37, 26, 18, 12, 8, 6, 4, 0, 29, 43, 45, 42, 42, 58, 56, 39, 27, 18, 13, 9, 6, 4, 0, 0, 0, 27, 35, 24, 17, 37, 49, 34, 23, 16, 11, 8, 5, 0, 0, 0, 0, 0, 21, 27, 28, 32, 36, 44, 50, 52, 55, 59, 65, 75, 74, 73, 67, 46, 32, 22, 15, 10, 7, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 54, 84, 84, 79, 66, 46, 31, 22, 15, 10, 7, 5, 0, 0, 0, 0, 31, 43, 43, 30, 21, 14, 10, 7, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
const LAUGH_SEMB := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21, 27, 67, 91, 98, 99, 99, 87, 60, 42, 29, 20, 14, 9, 23, 71, 74, 69, 64, 62, 72, 66, 58, 40, 28, 19, 13, 9, 6, 27, 28, 19, 13, 36, 59, 55, 38, 26, 18, 13, 9, 6, 4, 0, 0, 0, 31, 38, 37, 43, 47, 53, 58, 59, 62, 63, 62, 63, 64, 69, 73, 66, 45, 31, 30, 35, 34, 32, 32, 35, 34, 35, 36, 35, 34, 83, 94, 97, 95, 86, 60, 41, 28, 20, 13, 9, 28, 75, 75, 73, 79, 82, 71, 49, 34, 23, 16, 11, 8, 37, 40, 38, 37, 55, 59, 52, 36, 25, 17, 12, 8, 6, 0, 0, 0, 0, 38, 47, 43, 29, 20, 14, 10, 7, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
# Time in seconds, drawing, lens scale in/out, anchor in normalized coordinates,
# end-of-shot camera drift in canvas pixels, optional incoming dissolve.
const CUTS := [
	[0.0,"pusaka",1.24,1.052,.56,.61, 16,-12,0.],
	[6.48,"dua",1.035,1.098,.50,.59,0,-6,.64],
	[11.96,"sembada",1.016,1.078,.53,.54,-8,1,0.],
	[16.52,"perahu",1.099,1.018,.34,.57,6,1,0.],
	[20.61,"dora",1.15,1.065,.48,.55,12,1,0.],
	[24.31,"sembada",1.19,1.145,.61,.52,-11,3,0.],
	[28.75,"jaridora",1.048,1.048,.26,.69,0,0,0.],
	[31.05,"tempat",1.012,1.012,.46,.72,0,0,.42],
	[33.45,"kenangan",1.095,1.021,.49,.58,0,3,0.],
	[35.53,"bahu",1.014,1.074,.50,.40,-6,4,0.],
	[38.64,"teluk",1.059,1.016,.36,.49,4,-2,.48],
	[40.49,"dora",1.015,1.094,.53,.49,9,4,.66],
	[45.46,"sembada",1.056,1.20,.56,.57,-12,-6,0.],
	[51.43,"dora",1.19,1.154,.50,.52,8,5,0.],
	[54.85,"dua",1.16,1.11,.50,.59,0,6,0.],
	[58.18,"jarisembada",1.058,1.058,.71,.68,0,0,0.],
	[60.83,"mata",1.025,1.086,.58,.50,-8,1,0.],
	[62.37,"dora",1.118,1.164,.47,.57,2,2,0.],
	[64.15,"sembada",1.137,1.137,.60,.54,0,0,0.],
	[66.42,"dora",1.184,1.118,.49,.58,0,4,0.],
	[69.43,"dua",1.143,1.027,.5,.61,0,1,.91],
	[76.48,"pusaka",1.126,1.065,.64,.63,-12,-4,.79],
	[80.51,"tutup",1.30,1.004,.5,.54,0,0,.98],
]
var limbs := {}
var bg := Sprite2D.new()
var front := Sprite2D.new()
var fx := Node2D.new()
var subtitle := Control.new()
var speaker := Label.new()
var caption := Label.new()
var _plate_window: PlateWindow
var _resident_cut := -1
var _resident_outgoing := -2
var latency := 0.0
var mixer: Node
var last_levels := Vector3(-1.,-1.,-1.)
var tracks: Array[AudioStreamPlayer] = []
var t := 0.0
var playback := false
var subs := false
var replay := false
var armed := false
var held := 0.0
var light := GradientTexture2D.new()
var index := 0

func _ready() -> void:
	set_process(false)
	for s in [bg,front]:
		add_child(s)
		s.centered = false
		s.material = ShaderMaterial.new()
		s.material.shader = Ink
		var limb := Gesture.new()
		s.add_child(limb)
		limbs[s] = limb
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(fx)
	_setup_subtitles()
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = HALF
	light.fill_to = Vector2(1,0.5)
	light.width = 256
	light.height = 256
	light.gradient = Gradient.new()
	light.gradient.offsets = PackedFloat32Array([0.0,0.14,0.39,0.73,1.0])
	light.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.76),Color(1,1,1,.34),Color(1,1,1,.08),Color(1,1,1,0)])
	fx.draw.connect(_draw_fx)
	_plate_window = PlateWindow.new(SceneManager.transition_resources)
	seek(0.)

func _setup_subtitles() -> void:
	add_child(subtitle)
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	subtitle.position = Vector2(280, 526)
	subtitle.size = Vector2(720, 82)

	var subtitle_font := FontVariation.new()
	subtitle_font.base_font = ThemeDB.fallback_font
	subtitle_font.variation_embolden = 0.32
	for label in [speaker, caption]:
		subtitle.add_child(label)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_override("font", subtitle_font)
		label.add_theme_color_override("font_color", Color("fffaf5"))
		label.add_theme_color_override("font_outline_color", Color("120f10"))
		label.add_theme_constant_override("outline_size", 4)
	speaker.size = Vector2(subtitle.size.x, 31)
	speaker.add_theme_font_size_override("font_size", 22)
	caption.position = Vector2(0, 48)
	caption.size = Vector2(subtitle.size.x, 34)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 27)

func _update_subtitle() -> void:
	subtitle.hide()
	if not subs:
		return
	for cue in Cues.CAPTIONS:
		if t >= cue[0] and t < cue[1]:
			caption.text = cue[2]
			speaker.text = cue[3]
			subtitle.modulate.a = _ease(cue[0], cue[0] + .10) * (1.0 - _ease(cue[1] - .15, cue[1]))
			subtitle.show()
			return

func _stream() -> void:
	_plate_window.collect()

func _cut_paths(cut: int, paths: Array[String]) -> void:
	var id: String = CUTS[cut][1]
	var key: String = ART.get(id, id)
	var face := id in ["sembada", "dora", "dua"]
	var keys: Array[String] = [key, key + "ucap" if face else ALT.get(id, key)]
	if face:
		keys.append(key + "tidur")
	elif id == "bahu":
		keys.append("sahabat_pandang")
	if LIMB.has(id):
		keys.append(LIMB[id])
	for plate: String in keys:
		paths.append(ROOT + plate + ".png")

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

func _clear_plate(layer: Sprite2D) -> void:
	layer.texture = null
	layer.material.set_shader_parameter("lips", null)
	layer.material.set_shader_parameter("lashes", null)
	limbs[layer].release_plate()

func _exit_tree() -> void:
	_clear_plate(bg)
	_clear_plate(front)
	_plate_window.clear()
	for player in tracks:
		player.stop()
		player.stream = null

func film_duration() -> float:
	return 88.0

func play() -> void:
	if playback:
		return
	subs = true
	_update_subtitle()
	var game := get_node_or_null("/root/Game")
	replay = game != null and game.cleared.has("n6_dua_kesetiaan")
	latency = AudioServer.get_output_latency()
	_stream()
	mixer = get_node_or_null("/root/AudioManager")
	for stem in ["sabda","gending","alam"]:
		var p := AudioStreamPlayer.new()
		p.stream = load(ROOT+stem+".ogg")
		add_child(p)
		tracks.append(p)
	_sync_volume()
	for p in tracks:
		p.play()
	playback = true
	set_process(true)

# React to a new volume setting when returning from the global pause menu.
func _sync_volume() -> void:
	if mixer == null:
		return
	var levels := Vector3(mixer.vo_vol/.5,mixer.bgm_vol/.72,mixer.sfx_vol/.85)*(float(mixer.master_vol)/.85)
	if levels == last_levels:
		return
	last_levels = levels
	for channel in tracks.size():
		tracks[channel].volume_db = linear_to_db(maxf(.00001,levels[channel]))

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		held = 0.
		armed = false

func _input(event: InputEvent) -> void:
	if playback and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C:
		subs = not subs
		_update_subtitle()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	_sync_volume()
	_stream()
	if replay:
		var down := Input.is_action_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		if not down:
			armed = true
		held = held+delta if down and armed and t > .65 else 0.
		if held >= 1.15:
			_finish()
			return
	var next := t + delta
	var p := tracks[0]
	if p.playing:
		var clock := p.get_playback_position() + AudioServer.get_time_since_last_mix() - latency
		next = maxf(t,clock if absf(next-clock) > .085 else lerpf(next,clock,.16))
	seek(next)
	if t >= film_duration():
		_finish()

func _finish() -> void:
	if not playback:
		return
	set_process(false)
	playback = false
	for p in tracks:
		p.stop()
	finished.emit()

func _tex(id: String) -> Texture2D:
	return _plate_window.texture(ROOT + id + ".png")

func _ease(a: float,b: float) -> float:
	return smoothstep(a,b,t)

func _beat(a: float,width: float) -> float:
	return exp(-pow((t-a)/width,2.0))

func _blink(start: float) -> float:
	return _ease(start,start+.095)*(1.-_ease(start+.14,start+.315))

func _lift(hit: float,slow: float) -> float:
	return _ease(hit-slow,hit-.105)*(1.-_ease(hit-.105,hit))

func _mouth(data: Array) -> float:
	var frame := clampf(t*50.,0.,float(data.size()-1))
	var i := int(frame)
	return lerpf(data[i],data[mini(i+1,data.size()-1)],frame-i)*.01

func _laugh_mouth(data: Array) -> float:
	if t < LAUGH_T0:
		return 0.
	var frame := (t-LAUGH_T0)*LAUGH_FPS
	if frame >= float(data.size()-1):
		return 0.
	var i := int(frame)
	return lerpf(data[i],data[i+1],frame-i)*.01

func _compose(s: Sprite2D, cut: int, alpha: float) -> void:
	var c: Array = CUTS[cut]
	var id: String = c[1]
	var end: float = CUTS[cut+1][0] if cut+1 < CUTS.size() else 87.75
	var u := _ease(c[0],end)
	var pivot := Vector2(c[4],c[5])
	var key: String = ART.get(id,id)
	var tex := _tex(key)
	var m: ShaderMaterial = s.material
	if s.texture != tex:
		s.texture = tex
		var face := id in ["sembada","dora","dua"]
		m.set_shader_parameter("shot",MODES[id])
		m.set_shader_parameter("lips",_tex(key+"ucap" if face else ALT.get(id,key)))
		m.set_shader_parameter("lashes",_tex(key+"tidur") if face else (_tex("sahabat_pandang") if id == "bahu" else tex))
	var dim := tex.get_size()
	s.scale = Vector2.ONE*maxf(SIZE.x/dim.x,SIZE.y/dim.y)*lerpf(c[2],c[3],u)
	s.position = (SIZE-dim*s.scale)*pivot + Vector2(c[6],c[7])*u
	s.modulate.a = alpha
	var tide := Vector2(.5+.5*sin(t*1.58+.7),.5+.5*sin(t*1.91))
	tide.x *= 1.-_ease(57.3,59.24)
	tide.y *= 1.-_ease(65.3,67.97)
	var lids := Vector2(_blink(9.1)+_blink(14.02)+_blink(27.7)+_blink(48.05)+_ease(57.38,58.10),
		_blink(8.79)+_blink(22.85)+_blink(42.68)+_blink(53.91)+_ease(66.97,67.91))
	var tap := 0.
	match id:
		"jaridora": tap = _lift(30.02,.58)+_lift(30.67,.45)
		"jarisembada": tap = _lift(59.28,.89)
		"tempat": tap = _ease(31.82,32.29)*(1.-_ease(32.34,32.59))
		"bahu": tap = 1.-_ease(36.25,36.44)+_beat(37.01,.136)+_ease(38.05,38.29)
	var limb: Gesture = limbs[s]
	if LIMB.has(id):
		limb.pose(id,_tex(LIMB[id]),tap,light)
	else:
		limb.release_plate()
	m.set_shader_parameter("clock",t)
	m.set_shader_parameter("rise",tap)
	m.set_shader_parameter("breath",tide)
	m.set_shader_parameter("voice",Vector2(_laugh_mouth(LAUGH_SEMB),_laugh_mouth(LAUGH_DORA)) if id=="bahu" else Vector2(_mouth(Cues.SEMBADA),_mouth(Cues.DORA)))
	m.set_shader_parameter("shut",lids)
	m.set_shader_parameter("light",.26*_beat(31.20,.29)+.13*_beat(40.71,.39))
	m.set_shader_parameter("afterglow",_ease(58.18,85.7))

func seek(seconds: float) -> void:
	t = clampf(seconds,0.,film_duration())
	index = 0
	while index+1 < CUTS.size() and t >= CUTS[index+1][0]:
		index += 1
	var c: Array = CUTS[index]
	var mix_time: float = c[8]
	front.visible = mix_time > 0. and t < c[0]+mix_time
	_window_for_cut(index - 1 if front.visible else -1)
	if front.visible:
		_compose(bg,index-1,1.)
		_compose(front,index,_ease(c[0],c[0]+mix_time))
	else:
		_compose(bg,index,1.)
		if front.texture != null:
			_clear_plate(front)
	_update_subtitle()
	fx.queue_redraw()

func _halo(p: Vector2, half: Vector2, color: Color) -> void:
	fx.draw_texture_rect(light,Rect2(p-half,half*2.),false,color)

func _project(x: float,y: float) -> Vector2:
	return bg.transform*(bg.texture.get_size()*Vector2(x,y)/GUIDE)
# Falling foliage is confined to the memory. The original leaf on the paving
# stays exactly where it landed at the end of Magabathanga.
func _leaf(at: Vector2, angle: float, width: float, depth: float, opacity: float) -> void:
	var axis := Vector2.from_angle(angle)*width
	var n := axis.orthogonal()*depth
	var points := PackedVector2Array([at-axis,at-axis*.65+n*.34,at-axis*.08+n*.42,at+axis*.65+n*.2,at+axis,at+axis*.56-n*.18,at-axis*.21-n*.28,at-axis*.71-n*.21])
	fx.draw_colored_polygon(points,Color(.58,.59,.11,opacity))
	fx.draw_colored_polygon(PackedVector2Array([at-axis,at-axis*.65+n*.34,at-axis*.08+n*.42,at+axis*.65+n*.2,at+axis]),Color(1.,.82,.23,opacity*.73))
	fx.draw_line(at-axis*1.27,at+axis*.79,Color(.99,.87,.37,opacity),.72,true)

func _gleam(p: Vector2, amount: float, r: float) -> void:
	_halo(p,Vector2.ONE*r,Color(1.,.65,.26,amount*.57))
	_halo(p,Vector2.ONE*r*.22,Color(1.,.98,.84,amount))
	_halo(p,Vector2(r*.85,1.4),Color(1.,.96,.72,amount*.84))

# A pair of distant swifts follows the same arc in the memory and beyond
# the gate at dusk. Their silhouette is narrower as they bank out to sea.
func _swifts(memory: bool) -> void:
	var start := 33.46 if memory else 81.63
	var duration := 2.32 if memory else 4.34
	for k in 2:
		var u := (t-start-.24*k)/duration
		if u<=0. or u>=1.:
			continue
		var pos := Vector2(145.+114.*u,87.+5.*k-13.*sin(u*2.7)) if memory else Vector2(221.+62.*u,38.+4.*k-14.*u-4.*sin(PI*u))
		var pivot := _project(pos.x,pos.y)
		var phase := sin(t*12.6+.8*k)
		var flap := lerpf(phase,-.16,smoothstep(.35,.55,u)*(1.-smoothstep(.68,.86,u)))
		var r := lerpf(8.2,4.7,u)*(1. if memory else .68)
		var color := Color(.108,.046,.056,.89*smoothstep(.0,.12,u)*(1.-smoothstep(.8,1.,u)))
		var path := PackedVector2Array()
		for v in [Vector2(-1.,.6*flap),Vector2(-.51,-.25+.26*flap),Vector2(0.,.09),Vector2(.40,-.29+.22*flap),Vector2(.94,.48*flap)]:
			path.append(pivot+v.rotated(-.21+.17*sin(t*2.+k))*r)
		fx.draw_polyline(path,color,1.16,true)

func _draw_fx() -> void:
	var summer := _ease(30.64,31.81)*(1.-_ease(40.22,41.04))
	var id: String = CUTS[index][1]
	var silence := _ease(57.8,60.)
	if id in ["kenangan","tutup"] and not front.visible:
		_swifts(id=="kenangan")
	if id == "tutup" and not front.visible:
		var sun := _project(259,37)
		var release := _ease(81.49,83.15)*(1.-_ease(84.25,86.43))
		_halo(sun,Vector2(305,175),Color(1.,.41,.12,.31*release))
		_halo(sun,Vector2(362,5.5),Color(1.,.76,.35,.33*release))
		_gleam(_project(257,205),.55*_beat(83.23,.54),21.)
	# Short drifts of backlit pollen catch the light on the edge of the frame.
	for i in 48:
		var speed := 3.+(i%6)*2.6
		var phase := i*5.816+t*.84
		var x := fposmod(i*313.15+t*speed+12.*sin(phase*.4),1370.)-45.
		var y := fposmod(i*97.34-t*speed*.51+17.*sin(phase*.63),830.)-55.
		var a := (.12+.34*summer-.055*silence)*pow(.5+.5*sin(phase),2.)
		if id in ["sembada","dora","mata","dua","bahu"]:
			a *= smoothstep(265.,520.,absf(x-640.))
		if a < .015:
			continue
		var radius := 2.+(i%5)*.6
		_halo(Vector2(x,y),Vector2.ONE*radius*2.,Color(1.,.71,.28,a*.48))
		_halo(Vector2(x,y),Vector2.ONE*radius*.77,Color(1.,.92,.64,a))
	if summer > 0.:
		for i in 9:
			var u := fposmod(t*.17+i*.326,1.)
			var p := Vector2(fposmod(i*317.+u*450.+51.*sin(u*8.+i),1550.)-125.,u*875.-68.+30.*sin(i+u*12.))
			var a := .8*summer*sin(PI*u)
			if id == "bahu":
				a *= smoothstep(280.,470.,absf(p.x-640.))
			_leaf(p,.27+sin(i*3.+t*2.9)*1.05,5.+i*.88,.17+.68*absf(sin(i+t*3.4)),a)
		var sun := Vector2(415,54) if id != "bahu" else Vector2(1040,58)
		_halo(sun,Vector2(395,307),Color(1.,.77,.33,summer*(.19+.06*sin(t*3.2))))
		_halo(sun,Vector2(576,9),Color(1.,.87,.62,summer*.21))
	if not front.visible:
		match id:
			"sembada":
				var drop := _ease(48.29,50.86)
				_gleam(_project(262.-drop*8.,132.+drop*34.),.29+.4*_beat(49.68,.42),12.)
			"dora":
				_gleam(_project(271,107),.22+.26*_beat(43.56,.56),10.)
			"mata":
				_gleam(_project(352,120),.4+.56*_beat(61.78,.35),42.)
				_gleam(_project(271,145),.6*_beat(61.96,.4),26.)
			"teluk":
				_gleam(_project(189,164),_beat(39.93,.3),35.)
			"pusaka":
				_gleam(_project(310,161),.78*(_beat(3.9,.63)+_beat(79.15,.49)),34.)
			"dua":
				_halo(_project(250,99),Vector2(220,88),Color(1.,.53,.16,.13+.04*sin(t*1.26)))
	if id in ["perahu","kenangan","teluk","tutup"] and not front.visible:
		var center := Vector2(272,139)
		var spread := 47.
		if id=="kenangan":
			center = Vector2(178,139)
			spread = 23.
		elif id=="teluk":
			center = Vector2(127,193)
		elif id=="tutup":
			center = Vector2(259,44)
			spread = 19.
		for i in 39:
			var w := fposmod(i*.69+t*.83,1.)
			var v := fposmod(i*.371,.98)
			var p := center+Vector2(sin(17.3*i)*v*spread*.68,v*spread+2.*w)
			_halo(_project(p.x,p.y),Vector2(2.7+i%7,1.4),Color(1.,.88,.51,.54*pow(sin(PI*w),3.)))
	var fade := 1.-_ease(0.,.81)+_ease(85.18,87.94)
	if fade > 0.:
		fx.draw_rect(Rect2(0,0,1280,720),Color(0,0,0,fade))
	if held>.14:
		fx.draw_string(ThemeDB.fallback_font,Vector2(1008,58),"Tahan untuk lewati",HORIZONTAL_ALIGNMENT_CENTER,220,19,Color("fff2cc"))
		fx.draw_rect(Rect2(1008,70,220.*held/1.15,2),Color("fad386"))

