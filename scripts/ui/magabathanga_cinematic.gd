extends "res://scripts/ui/padhajayanya_light.gd"
## Magabathanga, the last exchange on Majeti. Both weapons and the camera
## sample one pausable clock, including the instant the two guardians meet.
signal finished

const Water = preload("res://scripts/ui/arus_balik_water.gd")
const Dragon = preload("res://scripts/ui/padhajayanya_naga.gd")
const Dora = preload("res://scripts/ui/padhajayanya_gerak.gd")
const DIR := "res://assets/ui/battle/magabathanga/"
const TIDE := "res://assets/ui/battle/arus_balik/"
const BLADE := "res://assets/ui/battle/padhajayanya/"
const ART := {
	"palung": preload(DIR+"palung.png"),
	"menyelam": preload(DIR+"menyelam.png"),
	"belitan": preload(DIR+"belitan.png"),
	"kaldera": preload(DIR+"kaldera.png"),
	"tatap_akhir": preload(DIR+"tatap_akhir.png"),
	"janji": preload(DIR+"janji.png"),
	"pasang": preload(DIR+"pasang.png"),
	"nyala": preload(DIR+"nyala.png"),
	"dorong": preload(DIR+"dorong.png"),
	"desak": preload(DIR+"desak.png"),
	"arena": preload("res://assets/backgrounds/bg_majeti_duel.png"),
	"spear": preload("res://assets/sembada/spear.png"),
	"eclipse": preload(DIR+"gerhana.png"),
	"lock": preload(DIR+"silang.png"),
	"burst": preload(DIR+"ledakan.png"),
	"fall": preload(DIR+"gugur.png"),
	"wave": preload(TIDE+"wave.png"),
	"foam": preload(TIDE+"buih.png"),
	"fin": preload(TIDE+"layar.png"),
	"sea": preload(TIDE+"sea.png"),
	"lontar": preload(TIDE+"lontar.png"),
	"naga": preload(BLADE+"naga.png"),
	"sisik": preload(BLADE+"sisik.png"),
	"sumpah": preload(BLADE+"sumpah_solo.png"),
	"ikrar": preload(BLADE+"ikrar.png"),
	"sembada": preload(DIR+"tombak.png"),
	"dora": preload(DIR+"keris.png"),
	"tatap": preload(BLADE+"tatap.png"),
	"pamit": preload(DIR+"pamit.png"),
	"majeti": preload(BLADE+"majeti.png"),
	"pusaka": preload("res://assets/ui/keris.png"),
	"leaf": preload(BLADE+"daun.png"),
	"nirwarna": preload(BLADE+"nirwarna.png"),
}
const SURF := Color("19dbea")
const BLUE := Color("0462be")
const END := 60.0
const BURST := 48.0
const RAM := BURST - 0.36
const HOLD := 5.0/60.0
const LOCK_IN := 39.30
const LOCK_OUT := 40.38
const STRIKES := [11.90,12.95,15.91,20.27,22.29,25.0,26.91,37.4,38.04,39.62,LOCK_OUT,46.28,RAM,BURST]
# Dialogue and invocations keep their original lip timings. All 16 voice
# events are sample-aligned in the voice stem, including the paired efforts.
const VO_CUES := [5.34,8.09,31.33,32.97]
const STEMS := [
	preload(DIR+"duajanji_peran.ogg"),
	preload(DIR+"duajanji_gending.ogg"),
	preload(DIR+"duajanji_bentur.ogg"),
	preload(DIR+"duajanji_pesisir.ogg"),
]
const LINES := ["Maafkan aku, Dora…","Andai saja kita tak harus bertarung…","Datasawala","Padhajayanya"]

const Fighter = preload("res://scripts/ui/magabathanga_poses.gd")
const LipSync = preload("res://scripts/ui/magabathanga_lips.gd")
var _actors: Array[Fighter] = [Fighter.new(0),Fighter.new(1)]
var _lips := LipSync.new()
var _shouts := preload("res://scripts/ui/magabathanga_seruan.gd").new()
var water := Water.new()
var _guardians := preload("res://scripts/ui/magabathanga_penjaga.gd").new()
var naga := Dragon.new()
var dora := Dora.new()
var _tracks: Array[AudioStreamPlayer] = []
var _levels := Vector3(-1, -1, -1)
var _latency := 0.0
var _follow_audio := false
var _last_audio_pos := -1.0
var _stalled := 0.0
var _on_replay := false
var _hold_skip := 0.0
var _skip_prompt := 4.5
var _skip_touch := -1
const SKIP_AREA := Rect2(990,646,260,56)
var _am: Node
var _font: Font
var _script: Font
var _letters: PackedStringArray
var _sun := ShaderMaterial.new()
var _shock := ShaderMaterial.new()
var _sky_rect := ColorRect.new()
var _copy := BackBufferCopy.new()
var _pulse := ColorRect.new()
var _point := MID
var _crest_left := Vector2.ZERO
var _crest_right := Vector2.ZERO
var _feet := PackedVector2Array()
var _standing := PackedFloat32Array()
var _pamit := Sprite2D.new()
var _undertow := Node2D.new()
var _dora_vow := Node2D.new()
var _sembada_lips: ShaderMaterial
var _dora_lips: ShaderMaterial
var _poses: Array[Sprite2D] = []
var _basis: Array[Transform2D] = []
var _flood := ColorRect.new()
var _tide_mat := ShaderMaterial.new()
const SpiritLayer = preload("res://scripts/ui/padhajayanya_light.gd")
const MELT_FX := preload(DIR+"lebur.gdshader")
var _spirits: Array[SpiritLayer] = []
var _bill_angle := 0.0
var _face_angle := 0.0
var _jaw := 0.0
var _spirit_size := 1.0
var _contact_base := Vector2.ZERO
var _contact_zoom := 1.0
const WATER_FX := preload(DIR+"limpasan.gdshader")
const SKY_FX := preload(DIR+"gerhana.gdshader")
const ELEMENT_FX := preload(DIR+"cakrawala.gdshader")
var _element := ShaderMaterial.new()
const PULSE_FX := preload(DIR+"gelombang.gdshader")

static func prewarm(host: Node, face: Font, script_font: Font, letters: PackedStringArray) -> void:
	# Draw behind the arena during phase I to prepare the stage, water and pulse shaders.
	var preview := Control.new()
	preview.size = Vector2(4,4)
	preview.z_index = -3980
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.clip_contents = true
	host.add_child(preview)
	for shader in [SKY_FX,PULSE_FX,WATER_FX,MELT_FX,ELEMENT_FX,preload(DIR+"seruan.gdshader")]:
		var tile := ColorRect.new()
		var mat := ShaderMaterial.new()
		mat.shader = shader
		if shader == SKY_FX:
			mat.set_shader_parameter("backdrop",ART.eclipse)
			mat.set_shader_parameter("zoom",1.0)
		elif shader == ELEMENT_FX:
			mat.set_shader_parameter("world",ART.palung)
		elif shader == PULSE_FX:
			mat.set_shader_parameter("burst_map",ART.burst)
		elif shader == WATER_FX:
			mat.set_shader_parameter("coast",ART.arena)
		tile.material = mat
		tile.size = preview.size
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.add_child(tile)
	var lip_sync := LipSync.new()
	for side in 2:
		var portrait := TextureRect.new()
		portrait.texture = ART.pamit if side==0 else ART.sumpah
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.size = preview.size
		portrait.material = lip_sync.material_for(side)
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.add_child(portrait)
	preview.draw.connect(func() -> void:
		for ch in letters:
			preview.draw_string_outline(script_font,Vector2.ZERO,ch,HORIZONTAL_ALIGNMENT_CENTER,158,89,8)
			preview.draw_string(script_font,Vector2.ZERO,ch,HORIZONTAL_ALIGNMENT_CENTER,158,89)
		preview.draw_string(face,Vector2.ZERO,"Magabathanga",HORIZONTAL_ALIGNMENT_CENTER,1280,61))

func play(units: Array, soft: Texture2D, font: Font, script_font: Font, letters: PackedStringArray, audio: Node) -> void:
	name = "Magabathanga"
	make_stage(ART,soft)
	_font = font
	_script = script_font
	_letters = letters
	_am = audio
	_on_replay = get_node("/root/Game").cleared.has("n6_dua_kesetiaan")
	add_child(_shouts)
	# Copy the actual pose, including the selected phase II art and its shader.
	for unit in units:
		var live: TextureRect = unit.sprite
		var actor := Sprite2D.new()
		actor.centered = false
		actor.texture = unit.poses.idle
		actor.flip_h = live.flip_h
		actor.material = live.material
		actor.texture_filter = live.texture_filter
		actor.show_behind_parent = true
		add_child(actor)
		var frame := get_global_transform_with_canvas().affine_inverse() * live.get_global_transform_with_canvas()
		actor.transform = frame * Transform2D(0.0,live.size / actor.texture.get_size(),0,Vector2.ZERO)
		_basis.append(actor.transform)
		_poses.append(actor)
		_feet.append(frame*(live.size*Vector2(0.5,0.983)))
		# Visible crown-to-sole height, excluding the transparent margins
		# in guard_hd and Dora's refined phase II idle respectively.
		var occupied := 789.0/834.0 if _standing.is_empty() else 770.0/912.0
		_standing.append(live.size.y*frame.y.length()*occupied)
		unit.root.hide()
	_undertow.show_behind_parent = true
	_undertow.draw.connect(_draw_undertow)
	add_child(_undertow)
	_pamit.texture = ART.pamit
	_pamit.centered = false
	_pamit.show_behind_parent = true
	_sembada_lips = _lips.material_for(0)
	_pamit.material = _sembada_lips
	add_child(_pamit)
	_dora_lips = _lips.material_for(1)
	_dora_vow.material = _dora_lips
	_dora_vow.show_behind_parent = true
	_dora_vow.draw.connect(_draw_dora_vow)
	add_child(_dora_vow)
	_element.shader = ELEMENT_FX
	_tide_mat.shader = WATER_FX
	_tide_mat.set_shader_parameter("coast",ART.arena)
	_flood.material = _tide_mat
	_flood.show_behind_parent = true
	_flood.size = SCREEN
	_flood.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flood)
	_sun.shader = SKY_FX
	_sun.set_shader_parameter("backdrop",ART.eclipse)
	_sky_rect.material = _sun
	_sky_rect.show_behind_parent = true
	_sky_rect.size = SCREEN
	_sky_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sky_rect)
	# Separate canvases keep the erosion away from the actors and weapons.
	for i in 2:
		var spirit := SpiritLayer.new()
		spirit.name = "Marlin" if i==0 else "NagaPamor"
		spirit.size = SCREEN
		spirit.show_behind_parent = true
		spirit.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spirit.art = ART
		spirit.glow = glow
		var mat := ShaderMaterial.new()
		mat.shader = MELT_FX
		mat.set_shader_parameter("side",-1.0 if i==0 else 1.0)
		spirit.material = mat
		spirit.draw.connect(_paint_spirit.bind(i))
		_spirits.append(spirit)
		add_child(spirit)
	_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_copy.z_index = 1
	add_child(_copy)
	_shock.shader = PULSE_FX
	_shock.set_shader_parameter("burst_map",ART.burst)
	_pulse.material = _shock
	_pulse.size = SCREEN
	_pulse.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pulse.z_index = 2
	add_child(_pulse)
	_start_audio()
	_layers()
	set_process(true)

func _start_audio() -> void:
	# The duel normally loops a second ocean track, including in the
	# pre-impact silence. From here the cinematic owns the shoreline.
	if _am:
		_am.play_ambient("none")
	_latency = AudioServer.get_output_latency()
	_follow_audio = Engine.get_write_movie_path().is_empty() and not OS.get_cmdline_args().has("--fixed-fps")
	for stem in STEMS:
		var track := AudioStreamPlayer.new()
		track.stream = stem
		add_child(track)
		_tracks.append(track)
	_mix()
	for track in _tracks:
		track.play()

func _mix() -> void:
	# Unity is the game's default balance, matching the following Senja scene.
	# All fades and local reductions are authored separately in the stems.
	var gains := Vector3.ONE
	if _am:
		gains = Vector3(_am.vo_vol / 0.50, _am.bgm_vol / 0.75, _am.sfx_vol / 0.80)
		gains *= float(_am.master_vol) / 0.85
	if gains == _levels:
		return
	_levels = gains
	for i in _tracks.size():
		_tracks[i].volume_linear = gains[mini(i, 2)]

# Only a completed route can be skipped. Use the same end frame, cleanup
# and finished signal as uninterrupted playback, even with a held button.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_skip_touch = -1
		_hold_skip = 0.0

func _input(event: InputEvent) -> void:
	if not _on_replay or not is_processing() or get_tree().paused:
		return
	if event is InputEventScreenTouch:
		if event.pressed and SKIP_AREA.has_point(make_input_local(event).position):
			_skip_touch = event.index
		elif not event.pressed and event.index == _skip_touch:
			_skip_touch = -1
	if event is InputEventScreenDrag and event.index == _skip_touch and not SKIP_AREA.has_point(make_input_local(event).position):
		_skip_touch = -1
	if event is InputEventMouseMotion or event is InputEventScreenTouch:
		_skip_prompt = clock + 2.8

func _skip_overlay() -> void:
	if not _on_replay or clock >= END-0.3 or (clock > _skip_prompt and _hold_skip <= 0.0):
		return
	var fade := 1.0 if _hold_skip>0.0 else 1.0-smoothstep(_skip_prompt-0.28,_skip_prompt,clock)
	draw_rect(SKIP_AREA,Color(INK,0.62*fade))
	draw_string(_font,SKIP_AREA.position+Vector2(0,35),"Tahan untuk lewati",HORIZONTAL_ALIGNMENT_CENTER,260,21,Color(PEARL,fade))
	draw_rect(Rect2(SKIP_AREA.position+Vector2(0,52),Vector2(260*_hold_skip,4)),GOLD)

func _process(delta: float) -> void:
	var next := clock + delta
	# Keep longer frames and pause/resume from drifting away from the VO.
	# Offline renders drive the original deterministic delta clock.
	if _follow_audio and _tracks[0].playing:
		var pos := _tracks[0].get_playback_position()
		_stalled = _stalled + delta if pos == _last_audio_pos else 0.0
		_last_audio_pos = pos
		# Never block story completion if the audio device disappears.
		if _stalled > 0.35:
			_follow_audio = false
		else:
			var heard := pos + AudioServer.get_time_since_last_mix() - _latency
			next = maxf(clock, heard if absf(next-heard) > 0.085 else lerpf(next,heard,0.16))
	clock = minf(next,END)
	if _on_replay and clock>0.8:
		var held := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and SKIP_AREA.has_point(get_local_mouse_position())
		if held or _skip_touch>=0 or Input.is_action_pressed("ui_accept"):
			_hold_skip = minf(1.0,_hold_skip+delta)
		else:
			_hold_skip = 0.0
		if _hold_skip>=1.0:
			clock = END
	# Keep exact cue boundaries stable across fixed-rate captures without
	# quantising the normal variable frame time.
	var tick := roundf(clock*60.0)/60.0
	if absf(clock-tick)<0.0000001:
		clock = tick
	_mix()
	_layers()
	queue_redraw()
	if clock >= END - 0.000001:
		set_process(false)
		for track in _tracks:
			track.stop()
		finished.emit()

func _layers() -> void:
	_shouts.visible = clock >= 31.30 and clock < 34.55
	if _shouts.visible:
		var first := clock < 32.94
		var sec := clock - float(VO_CUES[2 if first else 3])
		_shouts.sample_pose(first,sec,smoothstep(0.0,1.29,_cry_time(first)))
	var eclipse := (clock >= 27.65 and clock < 31.3) or (clock >= 34.55 and clock < 53.0 and (clock < LOCK_IN or clock >= LOCK_OUT))
	_flood.visible = (clock>=11.0 and clock<13.35) or (clock>=18.35 and clock<20.60)
	var realm := (clock>=13.35 and clock<15.65) or (clock>=20.6 and clock<25.0)
	if _flood.visible or realm:
		_flood.material = _element if realm else _tide_mat
	_flood.visible = _flood.visible or realm
	_pamit.visible = clock>=5.3 and clock<8.05
	_undertow.visible = _pamit.visible
	if _pamit.visible:
		_undertow.queue_redraw()
		var t := (clock-5.3)*1.85/2.75
		var u := smoothstep(0.0,1.88,t)
		var eye := Vector2(658+57*u,266+9*u+3*sin(t*3))
		_lips.apply_pose(_sembada_lips,0,clock-float(VO_CUES[0]),t)
		_pamit.transform = Transform2D(-0.035+0.044*u,Vector2.ONE*(0.695+0.055*u),0,eye).translated_local(-Vector2(1130,342))
	_dora_vow.visible = clock>=8.05 and clock<11.0
	if _dora_vow.visible:
		var t := (clock-8.05)*2.15/2.95
		_lips.apply_pose(_dora_lips,1,clock-float(VO_CUES[1]),t)
		_dora_vow.queue_redraw()
	_spirit_layers()
	_sky_rect.visible = eclipse
	$Majeti.visible = not realm and (not eclipse or clock < 28.55 or clock >= 51.2) and not ((clock>=15.65 and clock<18.35) or (clock>=25.0 and clock<26.85))
	for i in _poses.size():
		_poses[i].visible = clock < 3.0
		if clock < 3.0:
			var cam := _opening_camera()
			var breath := sin(3.6*clock+i*1.9)
			var lean := (-0.037 if i==0 else 0.019)*smoothstep(1.47,2.66,clock)
			var body := Transform2D(lean,Vector2(1,1+0.008*breath),0,_feet[i]).translated_local(-_feet[i])
			_poses[i].transform = cam*body*_basis[i]
	if eclipse:
		var age := maxf(0.0,clock-BURST-HOLD)
		var energy := smoothstep(44.8,47.8,clock)*(1.0-smoothstep(0.0,0.91,age))
		var z := 1.23 - 0.22*smoothstep(28.55,31.3,clock)
		z += 0.23*smoothstep(36.12,37.4,clock)*(1.0-smoothstep(40.38,45.42,clock))
		z += 0.22*energy
		_sun.set_shader_parameter("zoom",z)
		_sun.set_shader_parameter("sec",minf(clock,BURST)+age)
		_sun.set_shader_parameter("drift",_shake(age,11.0)/SCREEN)
		_sun.set_shader_parameter("energy",energy)
		_sun.set_shader_parameter("eclipse_in",smoothstep(27.65,28.55,clock))
		_sun.set_shader_parameter("ebb",smoothstep(51.2,53.0,clock))
		_sun.set_shader_parameter("flash",0.43*_decay(clock-BURST,0.29))
		_sun.set_shader_parameter("darkness",0.18+0.46*smoothstep(48.06,49.03,clock))
	var age := 10.0
	for cue in STRIKES:
		if clock >= cue:
			age = clock - float(cue)
	var charge := 0.54*smoothstep(47.43,47.82,clock)*(1.0-smoothstep(47.82,BURST,clock))
	_pulse.visible = age < 0.66 or charge > 0.0 or (clock >= BURST and clock < BURST+0.96)
	_copy.visible = _pulse.visible
	if _pulse.visible:
		_shock.set_shader_parameter("sec",clock)
		_shock.set_shader_parameter("charge",charge)
		_shock.set_shader_parameter("age",age)
		_shock.set_shader_parameter("blast",clock-BURST)
		_shock.set_shader_parameter("force",0.81 if clock >= BURST else (0.42 if clock >= 37.4 else 0.28))

func _opening_camera() -> Transform2D:
	var z := 1.0 + 0.5*smoothstep(0.06,2.98,clock)
	return Transform2D(0,Vector2.ONE*z,0,Vector2(640,385)*(1.0-z))

func _shake(age: float, strength: float) -> Vector2:
	if age < 0 or age > 0.52:
		return Vector2.ZERO
	return Vector2(sin(age*69),sin(age*101))*strength*exp(-8.1*age)

func _decay(age: float, span: float) -> float:
	return 0.0 if age < 0.0 else 1.0-smoothstep(0,span,age)

func _draw() -> void:
	if clock < 3.0:
		_opening()
	elif clock < 5.3:
		_memory(clock-3.0)
	elif clock < 11.0:
		_vows()
	elif clock < 13.35:
		_invoke(0,clock-11.0)
	elif clock < 15.65:
		_depths(clock-13.35)
	elif clock < 18.35:
		_breach(clock-15.65)
	elif clock < 20.6:
		_invoke(1,clock-18.35)
	elif clock < 21.8:
		_pupil(clock-20.6)
	elif clock < 25.0:
		_coils(clock-21.8)
	elif clock < 26.85:
		_summoned(0,clock-25.0)
	elif clock < 28.55:
		_summoned(1,clock-26.85)
	elif clock < 31.3:
		_standoff((clock-28.55)*1.65/2.75)
	elif clock < 34.55:
		_cry()
	elif clock < 36.12:
		_anticipate(clock-34.55)
	elif clock < 37.4:
		_charge(clock-36.12)
	elif clock < 38.07:
		_exchange(clock-37.4)
	elif clock < LOCK_IN:
		_duress(clock-38.07,false)
	elif clock < LOCK_OUT:
		_crossed_steel((clock-LOCK_IN)*2.44/(LOCK_OUT-LOCK_IN))
	elif clock < 41.7:
		_duress(clock-LOCK_OUT,true)
	elif clock < 44.8:
		_flyby(clock-41.7)
	elif clock < BURST:
		_convergence(clock-44.8)
	elif clock < 53.0:
		_five(clock-BURST)
	elif clock < 55.0:
		_silence(clock-53.0)
	elif clock < 57.25:
		_last_look(clock-55.0)
	else:
		_silence(clock-55.25)
	if _pulse.visible:
		_shock.set_shader_parameter("point",_point)
	_transitions()
	_skip_overlay()

func _image(key: String, src: Rect2, pivot: Vector2, at: Vector2, factor: float, angle := 0.0, flipped := false, ink := Color.WHITE) -> void:
	draw_set_transform(at,angle,Vector2(-factor if flipped else factor,factor))
	draw_texture_rect_region(ART[key],Rect2(-pivot,src.size),src,ink)
	draw_set_transform(Vector2.ZERO)

func _sprite(key: String, pivot: Vector2, at: Vector2, factor: float, angle := 0.0, ink := Color.WHITE) -> void:
	_image(key,Rect2(Vector2.ZERO,ART[key].get_size()),pivot,at,factor,angle,false,ink)

func _leaf(p: Vector2, span: float, tilt: float, opacity: float) -> void:
	var extent := Vector2(span,span*(0.14+0.18*absf(cos(tilt*1.74))))
	draw_set_transform(p,tilt)
	draw_texture_rect(ART.leaf,Rect2(-extent*0.5,extent),false,Color(Color.WHITE,opacity))
	draw_set_transform(Vector2.ZERO)

func _leaves(t: float, amount: int, alpha: float) -> void:
	for i in amount:
		var seed := fposmod(0.61803*i,1.0)
		var u := fposmod(t*(0.12+0.14*seed)+i*0.3751,1.0)
		var phase := i*5.4+t*(2.4+seed)
		var p := Vector2(fposmod(i*417.2+u*530+sin(phase)*77,1490)-96,u*865-90)
		_leaf(p,14+54*seed*seed,phase*0.68,alpha*(0.51+seed*0.44))

func _opening() -> void:
	var cam := _opening_camera()
	var zoom := cam.x.x
	plate("arena",-1,zoom,Vector2(0,-25)*(zoom-1))
	var weight := smoothstep(0.1,2.52,clock)
	draw_rect(Rect2(Vector2.ZERO,SCREEN),Color(INK,0.28*weight))
	for side in 2:
		var foot := cam*_feet[side]
		var tint := SURF if side == 0 else RED
		shadow(foot,66*zoom,0.74)
		var pulse := 0.5+0.5*sin(6.0*clock-0.7)
		halo(foot,Vector2(106,10)*zoom,tint,weight*(0.36+pulse*0.36))
		if side == 1:
			glint(foot+Vector2(-36,-96)*zoom,83,weight*0.64,-0.6,GOLD)
		if side == 0:
			water.ripple(self,foot,88.0*zoom,clock*0.42,weight*0.72)
	_leaves(clock,15,0.83)
	_leaf(Vector2(-219+1823*smoothstep(1.62,3.23,clock),185+135*sin(3.2*clock)),264,clock*2.3,0.9)

func _caption(idx: int, t: float, span: float) -> void:
	if idx < 2:
		return
	var alpha := smoothstep(0.03,0.24,t)*(1.0-smoothstep(span-0.32,span-0.04,t))
	var pos := Vector2(640,611) if idx < 2 else Vector2(965 if idx == 2 else 312,576)
	var pixels := 34 if idx < 2 else 55
	var tint := ICE if idx % 2 == 0 else Color("ffd291")
	halo(pos,Vector2(490,87),INK,alpha)
	var p := pos+Vector2(-323,14+13*(1.0-alpha))
	draw_string_outline(_font,p,LINES[idx],HORIZONTAL_ALIGNMENT_CENTER,646,pixels,6,Color(INK,alpha))
	draw_string(_font,p,LINES[idx],HORIZONTAL_ALIGNMENT_CENTER,646,pixels,Color(tint,alpha))

func _draw_undertow() -> void:
	var t := (clock-5.3)*1.85/2.75
	var swell := smoothstep(0.06,1.66,t)
	# The crest rises from below the shoulder and passes behind the hair.
	var rect := Rect2(23+104*swell,575-245*swell,1420,410)
	water.breaker(_undertow,ART.wave,rect,t*0.76,0.25+0.57*swell)

func _farewell(t: float, u: float) -> void:
	# A tear catches the same light that travels along the marlin's bill.
	# All attachments are in the full-resolution portrait's own coordinates.
	var tear := smoothstep(0.36,1.84,t)
	var eye := _pamit.transform*Vector2(1070,343)
	var p := _pamit.transform*Vector2(1070-20*tear,344+147*tear*tear)
	var glimmer := sin(PI*u)
	halo(Vector2(1119,423),Vector2(406,488),BLUE,0.39)
	halo(Vector2(36,606),Vector2(502,317),SURF,0.24)
	halo(Vector2(230,31),Vector2(415,203),GOLD,0.27)
	if tear>0.0:
		draw_line(eye,p,Color(ICE,0.33*glimmer),1.6,true)
		draw_circle(p,3.6,Color(WHITE_HOT,0.77*glimmer),true,-1,true)
		glint(p,65,glimmer*0.65,-0.14,ICE)
	glint(eye,115,0.62*sin(PI*smoothstep(0.02,0.69,t)),-0.06,WHITE_HOT)
	# Foreshadow the incoming tide. Keep the central facial silhouette clear.
	for j in 3:
		var edge := Vector2(1369,122+75*j+76*sin(3*t+j))
		var base := Vector2(761+72*j,786)
		thread(base,base+Vector2(379,-109),edge-Vector2(185,-266),edge,
			3.5+3*j,ICE if j!=1 else SURF,glimmer*(0.58-0.09*j),3*t+j,10)
	for j in 31:
		var h := fposmod(0.618*j+0.34*t,1)
		var s := Vector2(1022+fposmod(j*137.2,381)-88*h,797-778*h)
		var radius := 1.0+2.6*fposmod(0.412*j,1)
		var a := 0.86*sin(PI*h)
		draw_circle(s,radius,Color(ICE,a*0.85),false,0.94,true)
		draw_circle(s+Vector2(-0.34,-0.36)*radius,radius*0.4,Color(PEARL,a),true,-1,true)
		if j%8==0:
			glint(s,47,a*0.75,-0.37,ICE)

func _dora_vow_transform(u: float) -> Transform2D:
	var face := Vector2(844-71*u,237-16*u)
	return Transform2D(-0.028+0.04*u,Vector2.ONE*(0.91+u*0.13),0,face).translated_local(-Vector2(754,215))

func _draw_dora_vow() -> void:
	var t := (clock-8.05)*2.15/2.95
	var u := smoothstep(0,1.96,t)
	_dora_vow.draw_set_transform_matrix(_dora_vow_transform(u))
	dora.portrait.show(_dora_vow,ART.sumpah,t,0.0,smoothstep(0.3,1.86,t))
	_dora_vow.draw_set_transform(Vector2.ZERO)

func _vows() -> void:
	var first := clock < 8.05
	var t := (clock-5.3)*1.85/2.75 if first else (clock-8.05)*2.15/2.95
	var u := smoothstep(0,1.96,t)
	if first:
		plate("arena",-1,1.04+0.07*u,Vector2(-18-34*u,12),0,0,0,0,0,0.64)
		_farewell(t,u)
	else:
		plate("majeti",3,1.31+0.17*u,Vector2(42,-18),0,0,0,0,0,0.62)
		var blade := _dora_vow_transform(u)*dora.portrait.arm_pose(t)
		glint(blade*Vector2(475,421).lerp(Vector2(234,9),u),314,0.87,-0.25)
	motes(58,108 if first else -128,0.57)
	_caption(0 if first else 1,t,1.85 if first else 2.15)
	_leaves(clock,8,0.55)

const LONTAR_FEET := [Vector2(240,466),Vector2(246,459),Vector2(212,469),Vector2(247,263),Vector2(247,246),Vector2(220,285)]
const LONTAR_HEAD := [Vector2(450,174),Vector2(475,332),Vector2(441,168),Vector2(395,76),Vector2(376,55),Vector2(482,162)]
func _spear_tip(k: int, factor: float, tilt: float) -> Vector2:
	return (LONTAR_HEAD[k]-LONTAR_FEET[k]).rotated(tilt)*factor

func _lontar(k: int, anchor: Vector2, factor: float, tilt: float) -> Vector2:
	var src := Rect2(k%3*512+2,floori(k/3.0)*512+2,508,508)
	_image("lontar",src,LONTAR_FEET[k]-Vector2(2,2),anchor,factor,tilt)
	return anchor+_spear_tip(k,factor,tilt)

func _fish(tip: Vector2, width: float, pitch: float, alpha := 1.0) -> void:
	water.sail(self,ART.fin,tip,width,pitch,1,clock,Color(1,1,1,alpha))
	halo(tip,Vector2(115,67),SURF,0.84*alpha)
	glint(tip,223,0.87*alpha,pitch,ICE)
	_crest_left = tip

func _dragon(tip: Vector2, width: float, pitch: float, jaw: float, alpha := 1.0) -> void:
	var eye := tip - (Dragon.NOSE-Dragon.EYE).rotated(pitch)*(width/1672.0)
	_crest_right = naga.draw(self,eye,width,pitch,clock,jaw,alpha,true)

func _flood_stage(z: float, pan: Vector2, reach: float, wet: float, heat: float, ember: Vector2) -> void:
	_tide_mat.set_shader_parameter("sec",clock)
	_tide_mat.set_shader_parameter("zoom",z)
	_tide_mat.set_shader_parameter("pan",pan/SCREEN)
	_tide_mat.set_shader_parameter("reach",reach)
	_tide_mat.set_shader_parameter("wet",wet)
	_tide_mat.set_shader_parameter("heat",heat)
	_tide_mat.set_shader_parameter("ember",ember/SCREEN)
	_tide_mat.set_shader_parameter("dusk",smoothstep(18.35,19.15,clock))

func _memory(t: float) -> void:
	var u := smoothstep(0.0,2.34,t)
	var z := 1.19-0.16*u
	var pan := Vector2(0,-43+46*u)
	plate("janji",-1,z,pan)
	var sun := MID+Vector2(3,-88)*z+pan
	halo(sun,Vector2(262,222),GOLD,0.32+0.18*cos(t*4.0))
	glint(sun,402,0.28+0.24*sin(t*3.0),-0.14,WHITE_HOT)
	motes(62,86,0.64)
	_leaves(t+0.38,10,0.74)
	_leaf(Vector2(-133+705*t,493+79*sin(4*t)),155,-0.8+3.7*t,0.89)
	draw_rect(Rect2(Vector2.ZERO,SCREEN),Color(WHITE_HOT,0.46*_decay(t,0.39)))

func _element_stage(under: bool, z: float, pan: Vector2, power: float) -> void:
	var span := Vector2.ONE/z
	var at := ((Vector2.ONE-span)*0.5-pan/SCREEN/z).clamp(Vector2.ZERO,Vector2.ONE-span)
	_element.set_shader_parameter("world",ART.palung if under else ART.kaldera)
	_element.set_shader_parameter("seconds",clock)
	_element.set_shader_parameter("camera",Vector4(at.x,at.y,span.x,span.y))
	_element.set_shader_parameter("submerged",under)
	_element.set_shader_parameter("flare",power)

# Wind-up, plant, gather and release. Contacts on the atlas drive the light,
# including the instant the spear scrapes the shallows before it rises.
func _invoke(side: int, t: float) -> void:
	const MARKS := [[0.25,0.43,0.59,0.72,0.99,1.14,1.27,1.44],[0.22,0.41,0.89,1.08,1.27,1.44,1.76,1.92]]
	var sea := side==0
	var k := 0
	while k<8 and t>=MARKS[side][k]:
		k+=1
	var gather := smoothstep(0,1.21,t)
	var strike := smoothstep(1.34,2.27,t)
	var impulse := t-(0.90 if sea else 1.92)
	var jolt := _shake(impulse,8.0)+_shake(t-1.95,9.0)
	var z := 1.23+0.14*gather-0.32*strike
	var foot := Vector2(471-127*strike if sea else 861+83*strike,610+18*gather-34*strike)+jolt
	var scale_cel := (1.18+0.13*gather-0.31*strike)*(1.0 if sea else 0.92)
	var hue := ICE if sea else GOLD
	plate("arena",-1,z,jolt,0,0.03,0,0,0,0.77)
	if sea:
		water.breaker(self,ART.wave,Rect2(-756+569*strike,564-284*strike,1276,377),clock,0.84*gather)
	halo(foot-Vector2(0,170),Vector2(293,319),INK,0.72)
	shadow(foot,156*scale_cel)
	var bow := Vector2(8*sin(4*t),6*sin(5*t))
	var edge := _actors[side].paint(self,Fighter.RAISE+k,foot,scale_cel,0.0,clock,bow,0.21+0.34*strike)
	_point = edge
	_flood_stage(z,jolt,0.73*gather if sea else 1.0,0.92,0.0 if sea else 0.36+1.04*gather,edge)
	water.ripple(self,foot,163*scale_cel,clock*0.71,0.74)
	glint(edge,155+101*gather,0.61+0.25*gather,-0.33,hue)
	spray(edge,impulse,48,0.97,hue)
	if sea:
		var source := Vector2(814,622)
		water.crown(self,ART.foam,source,735,237,(t-0.72)/0.94,0.91)
		water.crown(self,ART.foam,Vector2(845,717),1790,737,(t-1.78)/1.46)
		water.bubbles(self,edge,clock,0.79*strike)
		for i in 3:
			var p := Vector2(1350,627+29*i)
			thread(p,p+Vector2(-284,38),edge+Vector2(193,137+113*i),edge,6+i*3,
				ICE if i==1 else SURF,0.83*strike,clock*5+i,14)
	else:
		for i in 4:
			var start := Vector2(-77+409*i,755-77*(i%2))
			thread(start,start-Vector2(119,223),edge+Vector2(-248+105*i,153),edge,6+i*2,
				RED if i%2 else GOLD,0.72*gather,clock*5+i,13)
		if k==8:
			var q := edge-Vector2(833*smoothstep(1.92,2.24,t),49)
			thread(edge,edge-Vector2(151,-17),q+Vector2(224,-25),q,22,RED,0.91,clock*7,4)
			glint(q,328,0.81,-0.09)
		shards(edge,t,48,gather*0.82,true)
		motes(76,-174,0.73)

func _depths(t: float) -> void:
	var u := clampf(t/2.3,0.0,1.0)
	var rise := smoothstep(0.71,2.3,t)
	_element_stage(true,1.19-0.16*rise,Vector2(-63*u,56*rise),rise)
	var tip := Vector2(-94,551).bezier_interpolate(Vector2(746,592),Vector2(923,439),Vector2(1390,-125),u)
	var pitch := 0.09-0.79*rise
	var width := 537.0+792*u*u
	for j in 3:
		var end := tip+Vector2(-0.41*width,22+32*j).rotated(pitch)
		var back := end+Vector2(-973,213*rise+65*j)
		thread(back,back+Vector2(260,-166),end+Vector2(-341,111+93*j),end,
			8+j*4,SURF if j!=1 else ICE,0.58,7*t+j,13)
	water.sail(self,ART.fin,tip,width,pitch,1,clock,Color("c7faff"))
	glint(tip,183,0.72,pitch,ICE)
	water.bubbles(self,tip,clock,0.79)
	for j in 64:
		var h := fposmod(0.618*j+(0.22+0.014*(j%13))*t,1.0)
		var p := Vector2(fposmod(87.17*j-272*t+22*sin(j+6*h),1330),775-842*h)
		var r := 1.2+0.095*(j%9)*(j%9)
		var a := sin(PI*h)*0.62
		draw_circle(p,r,Color(SURF,a*0.72),false,1.24,true)
		draw_circle(p-Vector2(0.3,0.38)*r,r*0.31,Color(ICE,a),true,-1,true)
	halo(Vector2(1117,52),Vector2(960,676),ICE,0.74*pow(rise,5.0))
	_rush_lines(t,1.0,ICE,0.61*rise)

func _ocean(z: float, pan: Vector2) -> void:
	water.ocean(self,ART.sea,Rect2(MID-SCREEN*z*0.5+pan,SCREEN*z),clock,1.0,0.0)

func _breach(t: float) -> void:
	var leap := 1.0-pow(1.0-clampf(t/2.7,0,1),2.3)
	var u := smoothstep(0.11,2.7,t)
	var arc := sin(PI*leap)
	var jolt := _shake(t-0.26,10)
	_ocean(1.19-0.17*u,jolt)
	water.breaker(self,ART.wave,Rect2(-643+561*leap,341-142*arc,1303,492),clock,0.86)
	var eye := Vector2(283+645*leap,866-505*leap-253*arc)+jolt
	var angle := -0.27+0.53*u
	var span := 0.47+0.26*leap
	_point = Vector2(564,531)
	halo(eye,Vector2(585,350),BLUE,0.57)
	_guardians.breach(self,eye,span,angle,t)
	glint(eye,296,0.9,angle-0.28,ICE)
	water.bubbles(self,eye,clock,0.76)
	water.crown(self,ART.foam,Vector2(486,704),1611,641,(t-0.07)/1.68)
	water.crown(self,ART.foam,Vector2(803,722),1131,262,(t-1.71)/1.13,0.74)
	var foot := Vector2(321-74*u,607)+jolt
	shadow(foot,128)
	halo(foot-Vector2(0,129),Vector2(206,251),INK,0.73)
	var k := 8 if t<1.26 else (7 if t<1.49 else 6)
	var edge := _actors[0].paint(self,Fighter.RAISE+k,foot,0.85-0.13*u,0.0,clock,Vector2(8*u,5*sin(t*5)),0.36)
	glint(edge,155,0.83,-0.3,ICE)
	water.ripple(self,foot,147,0.55*t,0.91)
	_rush_lines(t,1,SURF,0.31*arc)

func _pupil(t: float) -> void:
	var u := smoothstep(0,1.2,t)
	_element_stage(false,1.36,Vector2.ZERO,u)
	var eye := Vector2(778-160*u,303-47*u)
	naga.draw(self,eye,2531-674*u,-0.14+0.12*u,clock,0.1+0.73*u,1.0,true)
	glint(eye,436,0.92,-0.12,GOLD)
	halo(eye,Vector2(246,136),RED,0.49*_decay(t-0.73,0.44))
	motes(86,-439,0.81)

func _coils(t: float) -> void:
	var u := smoothstep(0.0,3.24,t)
	var lift := 1.0-pow(1.0-clampf(t/1.85,0.0,1.0),2.4)
	var jolt := _shake(t-0.49,13)
	var eye := Vector2(426-146*lift+27*sin(t*3.5),242-74*lift+17*sin(t*3.84))+jolt
	_point = eye
	_element_stage(false,1.17-0.14*u,jolt,0.69*_decay(t-0.49,0.85))
	var span := 0.73-0.07*u
	var tilt := -0.067+0.079*lift+0.031*sin(t*4.1)
	halo(eye,Vector2(519,403),RED,0.68)
	var maw := _guardians.coil(self,eye,span,tilt,t)
	glint(eye,223,0.94,-0.2,RED)
	var breath := smoothstep(0.28,0.61,t)*(1.0-smoothstep(1.54,2.22,t))
	halo(maw,Vector2(104,78),RED,0.71*breath)
	# Fire leaves the jaws as a widening cone. The hot core is shorter
	# than the ember trails, so the silhouette reads even in mid-roar.
	for j in 53:
		var life := fposmod(t*1.58+0.618*j,1.0)
		var wing := sin(j*8.35)
		var reach := (355+174*cos(0.67*j))*life
		var offset := Vector2(-reach,reach*(0.27+0.31*wing)-81*life*life+11*sin(10*life+j))
		var radius := 13+38*life
		var tint := WHITE_HOT.lerp(COPPER,life*0.88+0.11)
		halo(maw+offset,Vector2(radius*1.43,radius),tint,breath*(1.0-life)*0.64)
		var speed := Vector2(-11,3+5*wing)
		draw_line(maw+offset,maw+offset+speed,Color(GOLD,breath*sin(PI*life)),1.7,true)
	for j in 3:
		var b := maw+Vector2(-773,-277+168*j)
		thread(maw,maw+Vector2(-189,69+56*j),b+Vector2(236,-122),b,6+j*5,
			GOLD if j==1 else RED,0.85*sin(PI*u),t*8+j,13)
	spray(maw,t-0.49,69,1.34,GOLD)
	var foot := Vector2(922-163*u,639+7*u)+jolt
	halo(foot-Vector2(0,123),Vector2(239,239),INK,0.96)
	shadow(foot,139)
	var edge := _actors[1].paint(self,Fighter.RAISE+8,foot,0.82+0.09*u,0,clock,Vector2(-6*sin(4*t),8*sin(4.2*t)),0.45)
	glint(edge,286,0.85,-0.13)
	for j in 2:
		orbit(foot,Vector2(243+62*j,44+9*j),-0.064,clock*3.8+PI*j,GOLD if j else RED,0.81,6.0+j*3)
	shards(foot,t,53,0.64)
	motes(96,-341,0.87)

func _summoned(side: int, t: float) -> void:
	var u := smoothstep(0.0,1.78,t)
	var jolt := _shake(t-0.06,8)
	var foot := Vector2(299+59*u if side==0 else 963-49*u,633)+jolt
	var tip: Vector2
	if side==0:
		_ocean(1.11+0.06*u,jolt)
		water.breaker(self,ART.wave,Rect2(-470+263*u,308,1493,429),clock,0.82)
		_point = Vector2(811,275)
		_fish(Vector2(935+277*u,272+69*sin(4*t))+jolt,1138+202*u,-0.12+0.17*u)
		water.crown(self,ART.foam,foot,1218,374,t/1.41)
	else:
		plate("kaldera",-1,1.23-0.16*u,jolt,0,0,0,0.24)
		var eye := Vector2(474-143*u,246+27*sin(4.3*t))+jolt
		_point = eye
		naga.draw(self,eye,1039+215*u,-0.24+0.16*u,clock,0.61+0.36*sin(PI*u),1.0,false)
		spray(eye,t-0.06,73,1.21,RED)
	shadow(foot,155)
	halo(foot-Vector2(0,162),Vector2(245,266),INK,0.86)
	if side==0:
		tip = _lontar(2,foot,1.02+0.12*u,-0.08+0.09*u)
		water.ripple(self,foot,182,clock*0.58,0.92)
	else:
		tip = dora.stance(self,5,foot,0.85+0.08*u,clock,0.64+0.29*sin(t*4))
		motes(73,-239,0.81)
	glint(tip,239,0.82,-0.28,ICE if side==0 else GOLD)
	_rush_lines(t,1.0 if side==0 else -1.0,SURF if side==0 else RED,0.57*(1.0-u))

func _rush_lines(t: float, side: float, tint: Color, amount: float) -> void:
	for i in 36:
		var u := fposmod(i*0.618+t*(1.2+0.26*(i%5)),1.0)
		var y := fposmod(i*123.19,774.0)-24
		var pos := Vector2(640+side*(u-0.5)*1700,y)
		var dir := Vector2(side,(y-360)*0.00027)
		var a := sin(PI*u)*amount*smoothstep(86,330,absf(y-360))
		draw_line(pos,pos-dir*(48+31*(i%6)),Color(tint,a),0.8+0.66*(i%3),true)

func _standoff(t: float) -> void:
	var widen := smoothstep(0,1.61,t)
	var sway := sin(t*3.8)
	var left := Vector2(194+102*widen,623-45*widen)
	var right := Vector2(1086-102*widen,left.y)
	var focus := Vector2(640,307)
	var dist := 89+64*widen+13*sway
	var size_guard := 805.0-153*widen
	_fish(focus+Vector2(-dist,sway*19),size_guard*1.21,-0.14+0.07*sway)
	_dragon(focus+Vector2(dist,-sway*15),size_guard,-0.18-0.06*sway,0.77+0.2*sway)
	water.breaker(self,ART.wave,Rect2(-327,330+45*widen,922,257),clock,0.71)
	for i in 3:
		var a := Vector2(1374,412+62*i)
		thread(a,a+Vector2(-316,-66),right+Vector2(10,111),right-Vector2(251,0),
			7+3*i,RED if i%2 else GOLD,0.81,clock*7+i,16)
	shadow(left,165)
	shadow(right,144)
	halo(left-Vector2(0,88),Vector2(209,187),INK,0.89)
	halo(right-Vector2(0,88),Vector2(209,187),INK,0.89)
	# A beat of hesitation. Sembada lets the point drop while Dora raises
	# the keris. Neither crosses the centre until both vows are spoken.
	var linger := smoothstep(0.35,1.16,t)
	var size_actor := 0.79-0.21*widen
	var a := _actors[0].paint(self,0,left,size_actor,-0.095+0.11*linger,clock,
		Vector2(2*sway,4*linger),0.26)
	var b := _actors[1].paint(self,0,right,size_actor*0.91,0.055-0.08*linger,clock,
		Vector2(-2*sway,-5*linger),0.26)
	glint(a,177,0.62-0.38*linger,-0.5,ICE)
	glint(b,223,0.64+0.27*linger,-0.6)
	water.ripple(self,left,139,clock*1.1,0.81)
	water.ripple(self,right,112,clock*0.9,0.45)
	motes(44,-127,0.58)
	if t > 1.14:
		var u := smoothstep(1.14,1.56,t)
		var focus_y := 262.0
		var h := 137*u
		var dst := Rect2(0,focus_y-h,1280,2*h)
		var source := Rect2(4,470+168-89*u,828,178*u)
		draw_rect(dst.grow(4),Color(INK,0.97*u))
		draw_texture_rect_region(ART.tatap,dst,source,Color(1,1,1,u))
		for y in [focus_y-h,focus_y+h]:
			draw_line(Vector2(0,y),Vector2(1280,y),Color(GOLD,u),2.0,true)

func _cry_time(first: bool) -> float:
	return (clock-31.3)*1.28/1.64 if first else (clock-32.94)*1.28/1.61

func _cry() -> void:
	var first := clock < 32.94
	var t := _cry_time(first)
	var u := smoothstep(0.0,1.29,t)
	if first:
		plate("sea",-1,1.09+0.11*u,Vector2(43*u,0),0,0,0,0,0,0.72)
		_rush_lines(t,1,SURF,0.78)
		water.bubbles(self,Vector2(360,266),clock,0.57)
	else:
		plate("kaldera",-1,1.14+0.12*u,Vector2(-47*u,28),0.13,0,0,0.6+u,0,0.78)
		_rush_lines(t,-1,GOLD,0.82)
		motes(105,-799,0.8)
	_caption(2 if first else 3,t,1.28)

func _charge(t: float) -> void:
	var coil := smoothstep(0.0,0.27,t)
	var u := clampf((t-0.27)/1.01,0.0,1.0)
	var rush := u*(0.67+0.33*u)
	var plant := smoothstep(0.82,1.0,u)
	_point = Vector2(640,305)
	for side in 2:
		var dir := 1.0 if side==0 else -1.0
		var cold := side==0
		var tint := SURF if cold else RED
		var line := ICE if cold else GOLD
		var k := 1 if u<0.036 else (2 if u<0.68 else 3)
		var distance := lerpf(406+23*coil,194 if cold else 190,rush)
		# Close the last handspan at impact. The tips project beyond the
		# registered crossing, so keep a blade-width of clearance until then.
		distance += 39.0*smoothstep(0.53,0.83,u)*(1.0-smoothstep(0.945,1.0,u))
		var ground := Vector2(640-dir*distance,558+16*rush)
		var zoom := (0.67+0.33*rush)*(1.0 if cold else 0.94)
		var height := 89*sin(PI*u)
		var foot := ground-Vector2(0,height)
		var shift := Vector2(-dir*12*coil,11*coil)*(1.0-rush)
		var tilt := dir*(0.06-0.16*rush)*sin(PI*u)
		if k==2:
			foot.x += dir*17
			foot.y -= 37.0*(1.0-smoothstep(0.46,0.68,u))
		if k==3:
			var raw: Vector2 = (Fighter.CONTACT[side][0]-Fighter.SOLE[side][3])*Vector2(dir*zoom,zoom)
			shift = (_point-Vector2(dir*(distance-(194 if cold else 190)),0)-foot-raw)*plant
		var anchor := Vector2(640-dir*429,558)
		shadow(ground,104+42*rush,0.91-0.59*sin(PI*u))
		halo(foot-Vector2(0,134),Vector2(198,195),INK,0.76)
		var wake := smoothstep(0.0,0.4,u)
		for i in 3:
			var end := foot+Vector2(-dir*44,-66-62*i)
			var back := end-Vector2(dir*648,95-96*i)
			thread(back,back+Vector2(197*dir,124),end-Vector2(dir*251,12+i*39),end,
				7+5*i,line if i==1 else tint,0.85*wake,11*t+i,9)
		if cold:
			water.crown(self,ART.foam,anchor,580,185,(t-0.24)/0.98)
		else:
			spray(anchor,t-0.28,61,1.21,RED,true)
		var tip := _actors[side].paint(self,k,foot,zoom,tilt,clock,shift,0.19+0.41*rush)
		glint(tip,168,0.86,-0.42*dir,line)
		_rush_lines(t,dir,tint,wake*0.9)

func _steel(t: float, power: float) -> void:
	var a := _decay(t,0.48)
	if a <= 0.0:
		return
	spray(_point,t,48,1.16*power,GOLD)
	spray(_point,t*1.22,27,0.87*power,ICE)
	flare(_point,104*power,a,GOLD)
	glint(_point,386*power,a,-0.44+t*0.61)
	glint(_point,259*power,a,0.91-t*0.4,ICE)

# Feet follow a common camera. Shoulder pressure moves the crossing without
# shifting the boots or separating the spear, keris and their flash.
func _brace(k: int, base: Vector2, z: float, light: float, seconds: float, shade := Color.WHITE) -> void:
	for i in 2:
		var dir := 1 if i==0 else -1
		var reach := 194.0 if i==0 else 190.0
		var foot := base-Vector2(dir*reach*z,0)
		shadow(foot,141*z,0.97)
		halo(foot-Vector2(0,122*z),Vector2(199,193)*z,INK,0.69)
		if i==0:
			water.ripple(self,foot,164*z,seconds*0.86,0.74)
		else:
			halo(foot,Vector2(143,19)*z,RED,0.52)
		var size_cel := z*(1.0 if i==0 else 0.94)
		_actors[i].paint(self,k,foot,size_cel,0,seconds,Vector2.ZERO,light,_point,shade)

func _anticipate(t: float) -> void:
	var u := smoothstep(0,1.57,t)
	var load_up := sin(PI*u)
	for side in 2:
		var dir := 1.0 if side==0 else -1.0
		var foot := Vector2(640-dir*(318+88*u),654-96*u)
		var size_actor := (1.18-0.51*u)*(1.0 if side==0 else 0.94)
		var tone := SURF if side==0 else RED
		halo(foot-Vector2(0,133),Vector2(199,237),INK,0.76)
		shadow(foot,139*size_actor)
		if side==0:
			water.ripple(self,foot,194*size_actor,t*0.69,0.87)
		else:
			motes(53,-172,0.81)
		var tip := _actors[side].paint(self,0 if t<0.47 else 1,foot,size_actor,0.0,clock,
			Vector2(-dir*27*load_up,29*load_up),0.57*load_up)
		glint(tip,190,0.58+0.32*load_up,-dir*0.41,ICE if side==0 else GOLD)
		for j in 3:
			var source := foot+Vector2(-dir*535,-36-80*j)
			thread(source,source+Vector2(dir*188,12),tip+Vector2(-dir*98,-55+54*j),tip,
				5+j*2,tone,0.73*load_up,t*5+j,12)
	draw_rect(Rect2(Vector2.ZERO,SCREEN),Color(INK,0.23*u))

func _exchange(t: float) -> void:
	var plant := smoothstep(0.06,0.71,t)
	var z := 1.0+0.16*plant
	var age := t if t<0.64 else t-0.64
	var base := Vector2(640+7*sin(PI*plant),574+44*plant)+_shake(age,11)
	_point = base+Vector2(sin(PI*plant)*24.0,-(269+14*plant)*z+6*sin(t*12)*sin(PI*plant))
	_brace(3 if t<0.54 else 4,base,z,0.21+0.46*_decay(age,0.34),clock)
	_steel(age,1.13 if t<0.64 else 0.85)
	water.crown(self,ART.foam,Vector2(392,612),723,135,t*1.6,0.79)
	spray(Vector2(864,572),t,59,1.18,RED,true)
	glint(_point,231,0.73,-0.19,WHITE_HOT)
	motes(52,129,0.64)

func _duress(t: float, last: bool) -> void:
	var u := smoothstep(0.0,1.32 if last else 1.23,t)
	var effort := sin(PI*u)
	var k := (3 if last else 0)+(0 if t<0.27 else (1 if t<0.67 else 2))
	var shake := _shake(t if last else t+0.03,9)
	var z := 1.18-0.44*u if last else 0.99+0.21*u
	var floor_y := 642-81*u if last else 618+29*u
	_point = Vector2(640+(-32 if last else 29)*effort,floor_y-(336+(54 if last else 2)*u)*z)+shake
	for side in 2:
		var dir := 1 if side==0 else -1
		var hue := ICE if side==0 else GOLD
		var reg: Array = Fighter.EXTRA[side][k+9]
		var reach: Vector2 = reg[3]-reg[1]
		# Derive scale from the blade-to-floor span. Limit lateral strain
		# at the knees while the pressure passes from one fighter to the other.
		var scale_cel := (floor_y+shake.y-_point.y)/(-reach.y)
		var front := _point.x-dir*reach.x*scale_cel
		var foot := Vector2(front+dir*8*effort,floor_y+shake.y)
		shadow(foot,161*z)
		halo(foot-Vector2(0,146)*z,Vector2(211,228)*z,INK,0.83)
		var back := foot-Vector2(608*dir,150)
		thread(back,back+Vector2(202*dir,-64),foot-Vector2(79*dir,59),foot,12,
			SURF if side==0 else RED,0.79,clock*6,14)
		_actors[side].paint(self,Fighter.PRESS+k,foot,scale_cel,0,clock,Vector2.ZERO,0.26+0.18*effort,_point)
		spray(foot,t-0.28,21,0.63,hue,true)
	_steel(t if last else t+0.03,1.07)
	glint(_point,244+159*effort,0.85,0.1+0.45*u)
	spray(_point,fposmod(t,0.48),25,0.91,ICE if last else GOLD)
	motes(59,-134,0.73)

func _flyby(t: float) -> void:
	var sea := t<1.48
	var u := clampf(t/1.48 if sea else (t-1.48)/1.62,0,1)
	var launch := u*u*u
	var dir := 1.0 if sea else -1.0
	var eye := Vector2(640-dir*(389-639*u-408*launch),303-86*sin(PI*u)+129*launch)
	var width := 1454+413*launch
	var pitch := dir*(-0.08+0.27*u)
	var hue := SURF if sea else RED
	if sea:
		water.breaker(self,ART.wave,Rect2(-557+352*u,291,1517,462),clock,0.81)
		var tip := eye+Vector2(417,-95).rotated(pitch)
		_fish(tip,width,pitch)
		water.bubbles(self,tip,clock,0.92)
		water.crown(self,ART.foam,Vector2(622,734),1774,288,u)
	else:
		naga.draw(self,eye,width,pitch,clock,0.61+0.35*sin(PI*u),1.0,true)
		motes(111,-837,0.94)
	for j in 3:
		var end := eye+Vector2(-dir*189,129+81*j)
		var back := end-Vector2(dir*1390,-91+127*j)
		thread(back,back+Vector2(dir*342,113),end-Vector2(dir*418,141),end,9+j*6,
			hue,0.92,t*12+j,19)
	_rush_lines(t,dir,hue,0.78+0.19*u)

func _crossed_steel(t: float) -> void:
	# Match directly to a frontal close-up. Each pulse now travels from its
	# owner's grip along the painted blade to the one physical crossing.
	var wave := smoothstep(0.10,0.73,t)
	var fire := smoothstep(0.76,1.42,t)
	var joined := smoothstep(1.43,2.41,t)
	var z := 1.06-0.048*wave+0.039*fire+0.059*joined
	var age := clock-39.62
	var tilt := sin(t*3.3)
	var pan := Vector2(30-61*wave+54*fire-12*joined,7+23*joined+5*tilt)+_shake(age,8)
	plate("lock",-1,z,pan)
	_point = MID+(Vector2(616,300)-MID)*z+pan
	var grip_l := _point+Vector2(-386,315)*z
	var grip_r := _point+Vector2(280,264)*z
	var blue := 0.26+0.65*(1.0-fire)+0.65*joined
	var red := 0.24+0.73*wave
	halo(grip_l,Vector2(286,170),BLUE,blue*0.36)
	halo(grip_r,Vector2(266,194),RED,red*0.4)
	for j in 3:
		var ripple := Vector2(0,(j-1)*47)
		var spin := 2.094*j+clock*6.1
		var a := grip_l-Vector2(244,-137)+ripple
		var b := grip_r+Vector2(292,177)+ripple
		thread(a,grip_l+Vector2(-30,-54)+ripple,_point+Vector2(-140,130)+ripple,_point,
			6+j*2,ICE if j==0 else SURF,blue*0.82,spin,17)
		thread(b,grip_r+Vector2(76,-55)+ripple,_point+Vector2(119,122)+ripple,_point,
			6+j*2,GOLD if j==0 else RED,red*0.82,-spin,17)
	var streak := fposmod(t*1.48+0.82,1.0)
	var hue := ICE if t<0.78 else GOLD
	glint(grip_l.lerp(_point,streak),214,blue*sin(PI*streak),-0.67,ICE)
	glint(grip_r.lerp(_point,streak),237,red*sin(PI*streak),0.76,GOLD)
	_steel(age,0.83)
	glint(_point,207+340*joined,0.89,-0.26+0.32*joined,hue)
	spray(_point,fposmod(t,0.49),36,0.81,hue)
	motes(78,211,0.64)
	if t>1.48:
		var top := _point+Vector2(0,-415)
		thread(_point,_point+Vector2(45,-152),top+Vector2(-63,173),top,12+31*joined,ICE,joined,clock*10,23)
		halo(_point,Vector2(84+72*joined,453),GOLD,joined*0.78)
		glint(_point,682,joined,PI*0.5)
		shards(_point,t-1.48,68,0.79)

# A single travelling pamor vein. The crest and sparks trace the same path
# as it unfolds from the crossing, then settles on the five letter positions.
func _vein(u: float, span: float, y: float, bend: float, time: float) -> Vector2:
	var falloff := sin(PI*u)
	var wave := sin(5.0*TAU*u-6.1*time)+0.34*sin(9.0*TAU*u-7.71*time)
	return Vector2(640.0+(2.0*u-1.0)*span,y+falloff*bend*wave+(1.-falloff)*14)

func _pamor_line(span: float, y: float, bend: float, time: float, alpha: float) -> void:
	if alpha<0.003:
		return
	var points := PackedVector2Array()
	for j in 81:
		points.append(_vein(j/80.0,span,y,bend,time))
	ribbon(points,13.0,SURF,0.52*alpha,0.37)
	ribbon(points,5.0,GOLD,alpha,0.89)
	for j in 19:
		var u := fposmod(0.618*j+0.21*time,1.0)
		var p := _vein(u,span,y,bend,time)
		var glow_a := alpha*sin(PI*u)
		if j%4==0:
			glint(p,91,0.72*glow_a,-0.37,ICE if j%3 else WHITE_HOT)
		else:
			draw_circle(p,2.3,Color(WHITE_HOT,glow_a),true,-1,true)

# First the bill slips under the jaw. Both torsos then drive through the
# crossing. Their forward travel continues under the erosion front until
# the last scales and foam disintegrate, even during the fighters' hold.
func _spirit_layers() -> void:
	var active := clock >= 44.8 and clock < BURST+0.26
	for spirit in _spirits:
		spirit.visible = active
	if not active:
		return
	var t := clock-44.8
	var wide := smoothstep(0.0,1.38,t)
	var lean := smoothstep(1.38,3.04,t)
	var hush := smoothstep(2.89,3.08,t)
	var pressure := smoothstep(0.12,0.77,t)*(1.0-smoothstep(1.4,2.34,t))
	_contact_zoom = 0.83-0.19*wide+0.30*lean
	_contact_base = Vector2(640,550-53*wide+90*lean)+_shake(t-1.48,7)+_shake(clock-RAM,8)*(1.0-hush)
	var offset := Vector2(16*pressure-13*sin(PI*lean),(-310+26*pressure)*_contact_zoom+8*sin(PI*lean))
	_point = _contact_base+offset+_shake(clock-BURST-HOLD,11)
	var closing := 0.64*smoothstep(0.0,1.77,t)+0.36*pow(clampf((t-1.77)/0.93,0.0,1.0),2.0)
	var gap := 762.0*(1.0-closing)
	var rise := 168*(1.0-closing)+49*sin(t*4.6)*sin(PI*closing)
	var wave := sin(4.8*t)*(1.0-closing)
	var tackle := smoothstep(47.48,47.71,clock)
	var press := smoothstep(47.68,48.06,clock)
	var through := smoothstep(47.90,48.30,clock)
	_spirit_size = 0.82+0.18*lean+0.09*press
	_crest_left = _point+Vector2(-gap+215*tackle+305*press+217*through,-rise+14*tackle+59*press)
	_crest_right = _point+Vector2(gap-34*tackle-245*press-205*through,-rise-19*tackle+5*press)
	_bill_angle = 0.30+0.09*wave-0.09*tackle-0.18*press
	_face_angle = -0.28-0.07*wave+0.17*tackle+0.12*press
	_jaw = lerpf(0.81+0.15*wave,0.13,tackle)
	for spirit in _spirits:
		spirit.clock = clock
		spirit.material.set_shader_parameter("hub",_point)
		spirit.material.set_shader_parameter("age",clock-BURST)
		spirit.queue_redraw()

func _paint_spirit(side: int) -> void:
	var layer := _spirits[side]
	if side==0:
		water.sail(layer,ART.fin,_crest_left,1086*_spirit_size,_bill_angle,1,clock,Color.WHITE)
		layer.glint(_crest_left,174,1.0-smoothstep(47.43,47.66,clock),_bill_angle,ICE)
	else:
		var size_dragon := 903*_spirit_size
		var eye := _crest_right-(Dragon.NOSE-Dragon.EYE).rotated(_face_angle)*(size_dragon/1672.0)
		naga.draw(layer,eye,size_dragon,_face_angle,clock,_jaw,1.0,true)

func _rupture(t: float) -> void:
	if t<0 or t>0.93:
		return
	# Narrow pressure jets shear off the seam. Their four tips accelerate
	# outwards, then break apart into foam and incandescent fragments.
	var age := maxf(0.0,t-(BURST-RAM))
	var pulse := smoothstep(0.0,0.13,t)
	var energy := pulse*(1.0-smoothstep(0.06,0.5,age))
	var height := 118+111*pulse+617*smoothstep(0.0,0.34,age)
	for side in 2:
		var sign_x := -1.0 if side==0 else 1.0
		var color := ICE if side==0 else GOLD
		var body := SURF if side==0 else RED
		for j in 3:
			var bend := sign_x*(17+j*47+498*smoothstep(0.0,0.42,age))
			var up := height*(1.0-0.073*j)
			var out := _point+Vector2(bend,-up)
			var hook := _point+Vector2(0.11*bend,-0.65*up)
			thread(_point,_point+Vector2(17*sign_x,-54),hook,out,6+j*2,
				color if j==0 else body,0.82*energy,t*14+j,6.0+j)
		spray(_point+Vector2(7*sign_x,-16),t,35,0.79,color)
		spray(_point+Vector2(12*sign_x,-16),t-0.37,47,1.39,body)
	# Ballistic droplets and copper flecks persist after the core clears.
	if age<=0.0:
		return
	for j in 79:
		var life := 0.23+0.41*fposmod(j*0.381966,1.0)
		var p := age-0.093*fposmod(j*0.7492,1.0)
		if p<0 or p>=life:
			continue
		var ray := Vector2.from_angle(TAU*fposmod(j*0.618034,1.0))
		var color := ICE if ray.x<0 else GOLD
		var travel := (1222.0+902*fposmod(j*0.3246,1.0))*p*(1.0-0.58*p)
		var loc := _point+ray*Vector2(1.13,0.76)*travel+Vector2(0,410*p*p)
		var a := 1.0-smoothstep(life*0.23,life,p)
		var tail := ray*(12+91*(1.0-p/life))
		draw_line(loc-tail,loc,Color(color,0.81*a),1.2+1.5*(j%3),true)
		if j%4==0:
			glint(loc,84,a,ray.angle(),color)

func _convergence(t: float) -> void:
	var wide := smoothstep(0.0,1.38,t)
	var lean := smoothstep(1.38,3.04,t)
	var hush := smoothstep(2.89,3.08,t)
	var surge := sin(PI*lean)
	halo(_point,Vector2(772,346),INK,0.18)
	water.breaker(self,ART.wave,Rect2(-522+272*wide,392+85*surge,864,237),clock,0.67*wide)
	for i in 2:
		var side := Vector2(780,143*i-103)
		var pivot := _point+Vector2(0,174-123*i)
		var trail := 1.0-smoothstep(47.36,47.52,clock)
		thread(pivot-side,pivot+Vector2(-458,169),_crest_left+Vector2(-229,125),_crest_left,
			6+i*4,ICE if i else SURF,0.74*wide*trail,clock*8+i,14)
		thread(pivot+side,pivot+Vector2(421,175),_crest_right+Vector2(215,136),_crest_right,
			7+i*4,RED if i else GOLD,0.75*wide*trail,clock*7+i,14)
	_rupture(clock-RAM)
	_brace(4 if t>0.42 and t<1.69 else 5,_contact_base,_contact_zoom,0.25+0.26*lean,clock)
	_steel(t-1.48,0.74)
	shards(_point,t*0.94,64,0.56+0.33*lean,true)
	var shrink := 1.0-smoothstep(2.32,3.18,t)
	_pamor_line(16+132*shrink,_point.y,12*shrink,t,lean*0.93)
	draw_rect(Rect2(Vector2.ZERO,SCREEN),Color(INK,0.22*hush))
	glint(_point,201+286*hush,0.92,0.08*(1.0-hush))
	glint(_point,131+198*hush,0.78,PI*0.5,ICE)

func _recoil(t: float, at: Vector2, unit: float) -> void:
	var kick := 1.0-pow(1.0-clampf(t/0.63,0.0,1.0),2.24)
	var land := smoothstep(0.55,1.15,t)
	var spent := smoothstep(1.01,4.64,t)
	var ebb := smoothstep(0.52,4.75,t)
	for i in 2:
		var dir := 1.0 if i==0 else -1.0
		var offset := t-0.022*i
		var k := 6 if offset<0.57 else (7 if offset<2.23 else 8)
		var foot := Vector2(640-dir*(182+198*kick),587+15*kick)
		var goal := at-Vector2(dir*249*unit,0)
		foot = foot.lerp(goal,ebb)
		var air := sin(PI*clampf(offset/0.66,0.0,1.0))
		var z := lerpf(0.94-0.24*kick,_standing[i]*(unit/_stage_ratio())/(363 if i==0 else 406),ebb)
		var pitch := dir*(-0.23*air+0.058*sin(PI*land))
		var shift := Vector2(dir*4*sin(PI*spent),5*sin(PI*spent))
		var body := foot-Vector2(0,89*air)
		var tint := ICE if i==0 else GOLD
		shadow(foot,147*z,0.93-0.65*air)
		halo(body-Vector2(0,125)*z,Vector2(193,179)*z,INK,0.67)
		var hue := Color("201839").lerp(Color.WHITE,smoothstep(0.04,0.43,t))
		_actors[i].paint(self,k,body,z,pitch,clock,shift,0.48*(1.0-ebb),Vector2.INF,hue)
		if i==0:
			water.crown(self,ART.foam,foot,458,127,(offset-0.49)/0.62,0.78)
		else:
			spray(foot,offset-0.55,32,0.63,tint,true)
		dust(foot,offset-0.54,-dir,87*z)

func _inscription(t: float) -> void:
	var spread := smoothstep(0.04,0.91,t)
	var fade := 1.0-smoothstep(4.15,4.89,t)
	var settle := smoothstep(0.53,1.27,t)
	var descent := smoothstep(3.6,4.99,t)
	var y := 296-93*spread+301*descent
	var span := 51+343*spread+246*descent
	var bend := 36*spread-31*settle
	var intensity := smoothstep(0.0,0.48,t)
	var alpha := intensity*fade
	halo(Vector2(640,y),Vector2(611,154),INK,0.77*alpha)
	_pamor_line(span,y+36*settle,bend,t,intensity*(1.0-smoothstep(4.34,5.0,t)))
	for i in _letters.size():
		var age := t-0.84-i*0.23
		if age < -0.33:
			continue
		var born := smoothstep(-0.33,0.0,age)
		var target := Vector2(640.0+float(i-2)*134.0,195+4*absf(i-2))
		var start := _vein(0.5+(i-2)*0.17,span,y+36*settle,bend,t)
		var pos := start.lerp(target,born)+Vector2(0,-sin(PI*born)*69+28*(1.0-fade))
		var tint := ICE.lerp(GOLD,i/4.0)
		var ink := tint.lerp(WHITE_HOT,0.57)
		var opacity := born*fade
		halo(pos,Vector2(107,89),INK,0.93*opacity)
		halo(pos,Vector2(81,67),tint,0.19*opacity)
		var baseline := pos+Vector2(-79,23+8*_decay(age,0.19))
		draw_string_outline(_script,baseline,_letters[i],HORIZONTAL_ALIGNMENT_CENTER,158,89,8,Color(INK,opacity))
		draw_string(_script,baseline,_letters[i],HORIZONTAL_ALIGNMENT_CENTER,158,89,Color(ink,opacity))
		glint(pos,214,_decay(age,0.36),-0.3,tint)
		spray(pos,age,18,0.39,tint)
	var logo := smoothstep(1.62,2.16,t)*fade
	var text_at := Vector2(0,328-25*logo)
	halo(Vector2(640,286),Vector2(451,108),INK,0.91*logo)
	draw_string_outline(_font,text_at,"Magabathanga",HORIZONTAL_ALIGNMENT_CENTER,1280,58,7,Color(INK,logo))
	draw_string(_font,text_at,"Magabathanga",HORIZONTAL_ALIGNMENT_CENTER,1280,58,Color(WHITE_HOT,logo))

func _five(t: float) -> void:
	var age := maxf(0.0,t-HOLD)
	var u := smoothstep(0.0,0.61,age)
	_point = Vector2(640,295.6)+_shake(age,11)
	var debris_active := age<0.54
	var z := 1.19
	var pan := Vector2(0,-32)
	if clock>=51.2:
		plate("arena",-1,z,pan,0,0.04,0,0,0,0.98)
	var at := MID+((_feet[0]+_feet[1])*0.5-MID)*z+pan
	if debris_active:
		_steel(age,1.71)
		water.crown(self,ART.foam,_point+Vector2(-223,133),759,361,age/0.67,0.79)
		spray(_point+Vector2(152,0),age,85,1.24,RED)
	_rupture(clock-RAM)
	if t<HOLD:
		_brace(5,Vector2(640,587),0.94,0.16,BURST,Color("181427"))
	else:
		_recoil(age,at,z*_stage_ratio())
	var echo := 1.0-smoothstep(0.0,0.31,age)
	halo(_point,Vector2(74-43*u,748),WHITE_HOT,0.66*echo)
	halo(_point,Vector2(765,65-41*u),PEARL,0.63*echo)
	glint(_point,786,echo,-PI/2)
	glint(_point,820,echo)
	shards(_point,age*0.74,88,0.94*(1.0-smoothstep(0.73,2.17,age)))
	motes(79,71,0.7*(1.0-smoothstep(3.8,4.94,t)))
	_inscription(t)

# Crops are specific to the four painted poses. Keep each contact foot on
# Majeti's paving until the character's weight shifts onto hands and knees.
func _fall(side: int, t: float, feet: Vector2, z: float) -> void:
	const Y := [0,509,931,1303,1536]
	const SOLE := [484,899,1256,1484]
	var dir := 1.0 if side==0 else -1.0
	var local := t-side*0.14
	var let_go := 0.51 if side==0 else 0.39
	if t<let_go:
		var bend := smoothstep(0.0,let_go,t)
		var height := _standing[side]*z/_stage_ratio()
		shadow(feet,137*z,0.94)
		_actors[side].paint(self,8,feet,height/(363 if side==0 else 406),0,clock,Vector2(4*dir,9)*bend*z,0)
		return
	var k := 1 if local<1.95 else (2 if local<2.67 else 3)
	var kneel := smoothstep(0.31,0.88,t)
	var tip := smoothstep(1.68,2.21,local)
	var drop := smoothstep(2.41,2.79,local)
	var slide := dir*(13*kneel+29*tip+42*drop)
	var contact := feet+Vector2(slide*z,0)
	# Pivot on the forward hand during the last loss of balance.
	var lean := smoothstep(2.29,2.67,local)
	var tilt := dir*(0.054*kneel+0.032*tip+0.039*sin(local*3.4)*(1-drop))
	if k==1:
		tilt += dir*(-0.11*(1.0-kneel)+0.03*sin(PI*kneel))
	elif k==2:
		var wrist := Vector2(dir*88*z,0)
		tilt = dir*(0.052*lean-0.022*(1.0-tip))
		contact += wrist-wrist.rotated(tilt)
	elif k==3:
		tilt = -dir*(1.0-drop)*0.53
		var toe := Vector2(-dir*116*z,0)
		contact += toe-toe.rotated(tilt)
	var height_scale := _standing[side]/(462.0 if side==0 else 454.0)
	# Cells are drawn at the same height scale. The prone pose does not grow.
	var factor := height_scale*z/_stage_ratio()
	shadow(Vector2(contact.x,feet.y+3), (144+68*drop)*z,0.99)
	for cue in [0.66,2.78]:
		dust(contact,local-float(cue),dir,137*z)
	var src := Rect2(side*512,Y[k],512,Y[k+1]-Y[k])
	var pivot := Vector2(266 if side==0 else 249,SOLE[k]-Y[k])
	if k==2:
		_actors[side].kneel(self,src,pivot,contact,factor,tilt,lean)
	else:
		_image("fall",src,pivot,contact,factor,tilt)

func _fallen_weapon(side: int, t: float, at: Vector2, z: float) -> void:
	var spear := side==0
	var contact := 1.18 if spear else 0.91
	var age := t-contact
	var release := 0.51 if spear else 0.39
	if t<release:
		return
	var u := clampf((t-release)/(contact-release),0,1)
	var weight := 1.0-u*u
	var hop := 0.0 if age<0.0 else absf(sin(age*21))*exp(-age*8)
	var dir := 1 if spear else -1
	var start := Vector2(-174,-46) if spear else Vector2(157,-38)
	var land := Vector2(-91,54) if spear else Vector2(91,82)
	var loc := start.lerp(land,u)
	loc.y = land.y+(start.y-land.y)*weight-9*sin(u*PI)-17*hop
	var p := at+loc*z
	var angle := lerpf(0.29,0.088,u)+0.17*hop if spear else lerpf(-2.26,-1.75,u)-0.22*hop
	shadow(at+Vector2(loc.x,land.y+8)*z,(173 if spear else 79)*z,u)
	if spear:
		_sprite("spear",Vector2(186,23),p,0.72*z,angle)
	else:
		_sprite("pusaka",Vector2(20,131),p,0.41*z,angle)
	var hit := p+Vector2(125*dir if spear else -43,9)*z
	spray(hit,age,18,0.36,GOLD,true)
	glint(hit,146,_decay(age,0.32),0.18)

func _stage_ratio() -> float:
	# Old blocking used 0.60 of a 458 px cel. Physical size now follows the
	# actual gameplay actors, independent of window size and camera zoom.
	return (_standing[0]+_standing[1])/(2.0*458.0*0.60)

func _silence(t: float) -> void:
	# Follow the two blades down to the paving for the two metallic notes.
	# Ease back from the metal and leave both bodies in the wide shot.
	var pull := smoothstep(1.51,4.46,t)
	var focus := smoothstep(0.05,0.89,t)*(1.0-smoothstep(1.29,2.12,t))
	var z := 1.19-0.19*pull+1.04*focus
	var pan := Vector2(0,-32)*(1.0-pull)+Vector2(0,-162)*focus
	pan += _shake(t-0.91,3)+_shake(t-1.18,5)
	plate("arena",-1,z,pan,0,0.04,0,0,0,0.98)
	var at := MID+((_feet[0]+_feet[1])*0.5-MID)*z+pan
	var unit := z*_stage_ratio()
	draw_rect(Rect2(Vector2.ZERO,SCREEN),Color(INK,0.06+0.09*pull))
	halo(at+Vector2(0,-71)*unit,Vector2(514,277)*unit,GOLD,0.32)
	_fall(0,t,at-Vector2(249*unit,0),unit)
	_fall(1,t,at+Vector2(249*unit,0),unit)
	_fallen_weapon(0,t,at,unit)
	_fallen_weapon(1,t,at,unit)
	_leaves(clock,9,0.66-0.48*pull)
	motes(47,28,0.43)
	var u := smoothstep(2.36,4.48,t)
	var leaf := at + Vector2((-258.0+258*u+116*sin(TAU*u*1.6)*(1-u)), -619*(1.0-u)+34*unit)
	if t>2.35:
		_leaf(leaf,(57-26*u)*z,7.0*(u-1)-0.18,1.0)
	glint(leaf,67,0.63*_decay(t-4.34,0.35),-0.24)

# Frame both faces at native scale across the horizon so their gazes meet.
func _last_look(t: float) -> void:
	var u := smoothstep(0.0,2.25,t)
	plate("arena",-1,1.06,Vector2.ZERO,0,0,0,0,0,0.57)
	var open := smoothstep(0.0,0.32,t)*(1.0-smoothstep(1.95,2.25,t))
	var h := 308.0*open
	if h<0.1:
		return
	var strip := Rect2(0,360-h,1280,2*h)
	draw_rect(strip.grow(3),INK)
	for side in 2:
		var index := (0 if t<0.39 else 1) if side==0 else (2 if t<1.69 else 3)
		var left := 272-45*u if side==0 else 65+49*u
		var center := (225 if index==0 else 209) if side==0 else 673
		var src := Rect2((index%2)*836+left,center-h*0.64,409.6,h*1.28)
		var dst := Rect2(640*side,360-h,640,2*h)
		draw_texture_rect_region(ART.tatap_akhir,dst,src)
		if index==1 or index==2:
			var xy := Vector2(513,262) if side==0 else Vector2(368,695)
			var pt := Vector2(640*side,360)+(xy-Vector2(left,center))/0.64
			glint(pt,58,0.79*_decay(t-(0.74 if side==0 else 1.21),0.45),-0.23,WHITE_HOT)
	var line := Vector2(640,360-h)
	draw_line(line,Vector2(640,360+h),Color(GOLD,0.84),1.7,true)
	halo(MID,Vector2(48,459),GOLD,0.19*open)
	motes(29,53,0.49)
	_leaves(clock,6,0.74)

func _transitions() -> void:
	if absf(clock-18.35)<0.6:
		# Carry the crest across the cut with matching phase and position.
		var surge := smoothstep(17.75,18.95,clock)
		var amount := sin(PI*surge)
		var top := 761-938*amount
		water.breaker(self,ART.wave,Rect2(-1124+1973*surge,top,2000,1186),clock,amount)
		water.crown(self,ART.foam,Vector2(432+504*surge,794),2148,946,
			0.03+0.94*surge,amount*0.87)
		halo(Vector2(598,406),Vector2(1078,749),ICE,amount*amount*0.44)
	# Motion wipes for the vows and attack. The floor reveal at 53 s is
	# handled in the eclipse shader, with both actors still on screen.
	for cue in [3.0,5.3,8.05,11.0,13.35,15.65,20.6,21.8,25.0,26.85,28.55,31.3,32.94,34.55,38.07,LOCK_IN,LOCK_OUT,41.7,43.18,44.8,55.0,57.25]:
		var lapse := clock-float(cue)
		var soft: bool = cue<9.0 or cue>=55.0
		var span := 0.21 if soft else 0.135
		if absf(lapse)>span:
			continue
		var a := 1.0-smoothstep(0,span,absf(lapse))
		if soft:
			draw_rect(Rect2(Vector2.ZERO,SCREEN),Color(INK,a*0.73))
			_leaf(Vector2(640+lapse*3200,349+lapse*630),356,0.19+lapse*4,0.91*a)
		else:
			var axis := -1 if cue in [20.6,21.8,26.85,32.94,LOCK_OUT,43.18] else 1
			var tint := ICE if axis>0 else WHITE_HOT
			var p := MID+Vector2(lapse*5289*axis,0)
			halo(p,Vector2(544,915),tint,0.42*a)
			glint(p,1053,0.84*a,PI*0.5+axis*0.44,tint)
