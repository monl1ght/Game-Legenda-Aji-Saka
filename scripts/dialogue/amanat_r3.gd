extends "res://scripts/dialogue/amanat85.gd"
## Tiga Bayang di Majeti. The mix, live game and offline render share a 60 Hz exposure sheet.
const R3Assets := preload("res://scripts/dialogue/prolog_assets.gd")
const R3_ROOT := R3Assets.R3_ROOT
const R3_VOICE := R3Assets.R3_VOICE
const R3_MUSIC := R3Assets.R3_MUSIC
const R3_AMBIENCE := R3Assets.R3_AMBIENCE
const SCORE := preload(R3_ROOT+"timeline.json")
const SubtitleStyle := preload("res://scripts/dialogue/cinematic_subtitles.gd")
const Captions := preload("res://scripts/dialogue/amanat_captions.gd")
const SKY := preload("res://scripts/shaders/majeti_crossing.gdshader")
const Air := preload("res://scripts/dialogue/majeti_air.gd")
const HandoffArt := preload("res://scripts/dialogue/prolog_anime_handoff.gd")
const Hands :=preload("res://scripts/dialogue/majeti_handoff.gd")
const BOW := R3_ROOT+"haluan.png"
const SHADOWS := R3_ROOT+"geladak.png"
const ISLAND := R3_ROOT+"majeti.png"
const SUNSET := MEMORY+"pantai_sunyi.png"
const CAST_R3 := {17:R3_ROOT+"seru.png",18:CAST[14],19:R3_ROOT+"menanti.png",20:R3_ROOT+"raja.png"}
const LINES_R3 := {
	17:[1,Vector4(1130,346.,40,.302),Vector2(1.,28.)],
	18:[2,Vector4(949,529.85,38,.028),Vector2(5.9,20.)],
	19:[8,Vector4(728,369.25,32,-.157),Vector2(1.2,15.5)],
	20:[12,Vector4(838,341.45,63,0.),Vector2(10.,53.)]
}
const DIALOGUE := {
	# R3. Tuanku ... lihatlah, daratan!
	17: [
		[.34,"X"],[.43,"N"],[.49,"U"],[.61,"A"],[.72,"N"],[.86,"U"],[1.04,"U"],[1.23,"X"],
		[1.63,"X"],[1.75,"I"],[1.85,"a"],[1.96,"N"],[2.13,"A"],[2.26,"a"],[2.4,"X"],
		[2.56,"X"],[2.65,"N"],[2.78,"a"],[2.86,"N"],[2.99,"a"],[3.12,"N"],[3.26,"A"],[3.42,"a"],[3.55,"N"],[3.64,"X"]
	],
	# Indah sekali ... Pulau Majeti.
	18: [
		[.33,"X"],[.45,"I"],[.55,"N"],[.66,"a"],[.77,"N"],[.86,"S"],[.95,"E"],[1.05,"N"],[1.16,"a"],[1.27,"N"],[1.37,"I"],[1.55,"X"],
		[2.27,"X"],[2.36,"U"],[2.46,"N"],[2.54,"a"],[2.66,"U"],[2.73,"X"],[2.85,"a"],[2.95,"S"],[3.05,"E"],[3.16,"N"],[3.25,"I"],[3.42,"X"]
	],
	# Jangan lama-lama, ya ... Aku menunggu kalian.
	19: [
		[-.04,"X"],[.03,"S"],[.12,"a"],[.21,"N"],[.30,"a"],[.4,"N"],[.49,"a"],[.57,"X"],[.64,"a"],[.72,"N"],[.82,"a"],[.89,"X"],[.98,"a"],[1.07,"I"],[1.18,"a"],[1.36,"X"],
		[1.81,"X"],[1.95,"a"],[2.01,"N"],[2.11,"U"],[2.18,"X"],[2.27,"E"],[2.34,"N"],[2.43,"U"],[2.51,"N"],[2.59,"U"],[2.68,"N"],[2.76,"a"],[2.86,"I"],[3.0,"a"],[3.12,"N"],[3.23,"X"]
	],
	# Bawa kemari ... santapanku!
	20: [
		[.16,"X"],[.31,"A"],[.43,"U"],[.58,"a"],[.73,"N"],[.83,"E"],[.94,"X"],[1.04,"A"],[1.15,"N"],[1.26,"I"],[1.42,"X"],
		[1.86,"X"],[1.97,"S"],[2.1,"A"],[2.24,"N"],[2.37,"a"],[2.48,"X"],[2.58,"A"],[2.72,"N"],[2.89,"U"],[3.02,"U"],[3.14,"X"]
	],
}
# The second performance continues on the same drawing. Sample the recorded
# breath and laugh peaks independently, with a 2-frame attack and softer decay.
const LAUGH_CUE := 13

func _laugh(t: float) -> Vector4:
	var cue: Dictionary=SCORE.data.lines[LAUGH_CUE]
	var u:=t-float(cue.start)
	var db: Array=cue.rms_db_60hz
	var index:=u*float(SCORE.data.fps)+1.
	var power:=0.
	for i in range(floori(index)-4,floori(index)+4):
		if i<0 or i>=db.size(): continue
		var weight:=maxf(0.,1.-absf(index-i)/4.)*.25
		power+=weight*smoothstep(-39.,-12.,float(db[i]))
	var grin:=smoothstep(.06,.32,u)*(1.-smoothstep(4.42,4.81,u))
	# A low, closed-mouth chuckle separates the two bursts.
	var hum:=smoothstep(2.26,2.49,u)*(1.-smoothstep(3.38,3.60,u))
	var aperture:=minf(1.31,1.22*power+.16*grin)*(1.-hum)
	return Vector4(aperture,1.+.07*grin,.36,0.)

const REEL_EDITS := [
	[0.0, [PLATES[14], BOW]], [3.20, [SHADOWS]], [6.45, [PLATES[14], BOW]],
	[12.08, [PLATES[14], CAST_R3[17]]], [16.28, [PLATES[14], CAST_R3[18]]],
	[18.63, [ISLAND]], [22.55, []], [28.85, [PLATES[15], Hands.PALM, HandoffArt.RELEASE]],
	[34.43, []], [54.30, [SUNSET, CAST_R3[19]]], [58.60, []],
	[86.89, [CAST_R3[20]]], [96.03, []],
]

var _reel: Node2D
var _back: Sprite2D
var _prow: Sprite2D
var _front: Sprite2D
var _speaker: Sprite2D
var _hands: Hands
var _weather: Air
var _captions := Control.new()
var _caption_speaker := Label.new()
var _caption_text := Label.new()
var _captions_enabled := true

func film_duration() -> float:
	return 108.

func _follow_voice(playback: float, delta: float) -> float:
	if position_seconds == 0. and playback <= 0.: return 0.
	var predicted:=position_seconds+delta
	var drift:=playback-predicted
	if absf(drift)>.18: return maxf(position_seconds,playback)
	return minf(predicted+clampf(drift*(1.-exp(-delta*7.)),-delta*.10,delta*.10),film_duration()-.001)

func _soundtrack(master: float, dialogue: float, music: float, sfx: float) -> Array:
	var gain:=master/.85*.84
	return [[R3_VOICE,"VO",gain*dialogue/.5,false],
		[R3_MUSIC,"BGM",gain*music/.72,false],
		[R3_AMBIENCE,"SFX",gain*sfx/.85,false]]

func _surface() -> Sprite2D:
	var sprite:=Sprite2D.new()
	var mat:=ShaderMaterial.new()
	mat.shader=SKY
	sprite.material=mat
	sprite.centered=false
	_reel.add_child(sprite)
	return sprite

func _build_subtitle_overlay() -> void:
	super._build_subtitle_overlay()
	_ink.set_shader_parameter("lock_set",true)
	_reel=Node2D.new()
	_reel.name="TigaBayang"
	add_child(_reel)
	_back=_surface()
	_prow=_surface()
	_front=_surface()
	_speaker=_surface()
	_speaker.material=_ink
	_hands=Hands.new()
	_hands.plates = _plate_window
	_reel.add_child(_hands)
	_weather=Air.new()
	_reel.add_child(_weather)
	for tex: Texture2D in [_plate_at(BOW), Air.FOAM]:
		var sample:=Sprite2D.new()
		sample.texture=tex
		sample.scale=Vector2.ONE*.007
		sample.position=Vector2(105,30)
		sample.material=_back.material
		_warmup_root.add_child(sample)
	add_child(_captions)
	_captions.name = "PrologSubtitles"
	SubtitleStyle.apply_style(_captions, _caption_speaker, _caption_text)
	_caption_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_captions.hide()

func _input(event: InputEvent) -> void:
	if _playing and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C:
		_captions_enabled = not _captions_enabled
		_refresh_captions(position_seconds)
		get_viewport().set_input_as_handled()

func _refresh_captions(t: float) -> void:
	if _captions_enabled:
		for cue: Array in Captions.LINES:
			var onset: float = cue[0]
			var finish: float = cue[1]
			if t < onset:
				break
			if t >= finish:
				continue
			_caption_speaker.text = cue[2]
			_caption_text.text = cue[3]
			_captions.position.y = 575.0 if onset >= 103.50 else 538.0
			_captions.modulate.a = smoothstep(onset, onset + .095, t) * (1.0 - smoothstep(finish - .095, finish, t))
			_captions.show()
			return
	_captions.hide()

func _place(sprite: Sprite2D, tex: Texture2D, mode: int, t: float, lens:=1., focus:=Vector2(.5,.5)) -> void:
	sprite.show()
	sprite.texture=tex
	var px:=tex.get_size()
	sprite.scale=Vector2.ONE*maxf(FRAME.x/px.x,FRAME.y/px.y)*lens
	var extent:=px*sprite.scale
	sprite.position=(FRAME*.5-extent*focus).clamp(FRAME-extent,Vector2.ZERO)
	sprite.material.set_shader_parameter("layer",mode)
	sprite.material.set_shader_parameter("seconds",t)

func _line(id: int, t: float, at: Vector2, size_px: float, glance: float, blink: float) -> void:
	var row: Array=LINES_R3[id]
	var line: Dictionary=SCORE.data.lines[row[0]]
	var pose:=Diction.interpolate_keys(DIALOGUE[id],t-float(line.start)+.018)
	if id==20 and t>=float(SCORE.data.lines[LAUGH_CUE].start):
		pose=_laugh(t)
	_bind_ink_plates(id)
	_speaker.texture=_plate_at(CAST_R3[id])
	_speaker.position=at
	_speaker.scale=Vector2.ONE*size_px
	_speaker.show()
	_ink.set_shader_parameter("shot",id)
	_ink.set_shader_parameter("clock_s",t)
	_ink.set_shader_parameter("glance",glance)
	_ink.set_shader_parameter("blink",blink)
	_ink.set_shader_parameter("lip",row[1])
	_ink.set_shader_parameter("arc",row[2])
	_ink.set_shader_parameter("jaw",pose.x)
	_ink.set_shader_parameter("diction",Vector3(pose.y,pose.z,pose.w))

func _crossing(t: float) -> void:
	_weather.mode=1
	var close:=t<3.2
	var pass_time:=smoothstep(-.3,3.94,t) if close else smoothstep(5.52,13.37,t)
	_place(_back,_plate_at(PLATES[14]),1,t,1.035,Vector2(.497,.5))
	_place(_prow,_plate_at(BOW),4,t)
	var pitch:=.013*sin(2.24*t-.72)+.004*cos(3.86*t)
	var ratio:=lerpf(1.13,1.015,pass_time) if close else lerpf(.804,.788,pass_time)
	var heel:=Vector2(1210.,820.)
	var waterline:=Vector2(-417.+598.*pass_time if close else 682.+101.*pass_time,607.+5.5*sin(2.24*t)+2.4*cos(4.65*t))
	_prow.scale=Vector2.ONE*ratio
	_prow.rotation=pitch
	_prow.position=waterline-heel.rotated(pitch)*ratio
	_place(_front,_plate_at(PLATES[14]),3,t)
	_front.material.set_shader_parameter("bow_x",waterline.x/1280.)
	_weather.bow=waterline+Vector2(5.,-18.)

func _old_clock(t: float) -> float:
	var old:=-1.
	if t>=22.55 and t<28.85: old=lerpf(8.55,16.09,(t-22.55)/6.30)
	elif t>=34.43 and t<54.30: old=t-14.60
	elif t>=58.60 and t<86.89: old=t-18.90
	elif t>=96.03: old=t-23.
	return old

func _lookahead_paths(clock: float, paths: Array[String]) -> void:
	var old := _old_clock(clock)
	var limit := 16.09 if clock < 28.85 else (39.70 if clock < 54.30 else (67.99 if clock < 86.89 else LENGTH))
	if old >= 0. and _lookahead_before_r3(old, paths, limit):
		return
	for edit: Array in REEL_EDITS:
		if edit[0] > clock:
			paths.append_array(edit[1])
			if edit[1].is_empty():
				var next := _old_clock(edit[0] + .000001)
				if next >= 0.:
					_amanat_paths(next, _amanat_art(next), paths)
			break

func _release_reel_plates() -> void:
	for sprite: Sprite2D in [_back, _prow, _front, _speaker]:
		if not _reel.visible or not sprite.visible:
			sprite.texture = null
	if not _reel.visible or not _hands.visible:
		_hands.release_plates()

func _render_timeline(clock: float) -> void:
	var t:=clampf(clock,0.,film_duration())
	_refresh_captions(t)
	_wind_time=t
	if t < 12.08: _breeze.apply(_prow.material,t)
	var old := _old_clock(t)
	_reel.visible=old<0.
	_light.visible=old>=0.
	if old>=0.:
		_release_reel_plates()
		super._render_timeline(old+.0000001)
		if old>=39.70 and old<43.66:
			# His last promise is already in warm sunset light.
			_stage_main.bg_sunset_sprite.modulate.a=.64+.36*smoothstep(39.7,43.66,old)
			_stage_main.actor_hero.modulate=Color("ffd5ab").lerp(Color("e8aea0"),smoothstep(39.7,43.66,old))
		position_seconds=t
		return
	_breeze.apply(_ink,t)
	if is_instance_valid(_warmup_root) and t>.05:
		_warmup_root.queue_free()
		_warmup_root=null
	position_seconds=t
	_stage_main.hide()
	_incoming_group.hide()
	_grade_rect.hide()
	_inserts.hide()
	_performance.hide()
	_plate.hide()
	_cast.hide()
	_front.hide()
	_prow.hide()
	_back.hide()
	_back.modulate=Color.WHITE
	_back.flip_h=false
	_speaker.hide()
	_speaker.modulate=Color.WHITE
	_hands.hide()
	_performance.material = null
	if t<3.20 or (t>=6.45 and t<12.08):
		_crossing(t)
	elif t<6.45:
		_weather.mode=2
		var rise:=smoothstep(2.69,6.93,t)
		_place(_back,_plate_at(SHADOWS),5,t,1.113-.084*rise,Vector2(.501,.545-.059*rise))
	elif t<16.28:
		_weather.mode=3
		_place(_back,_plate_at(PLATES[14]),1,t,1.027)
		var pivot:=smoothstep(12.13,13.07,t)-.48*smoothstep(13.36,13.93,t)+.44*smoothstep(14.18,14.64,t)
		_line(17,t,Vector2(-63.+15.*pivot,-6.+4.*sin(t*2.24)),.798,pivot,_blink(t,13.79))
	elif t<18.63:
		_weather.mode=3
		_place(_back,_plate_at(PLATES[14]),1,t,1.04)
		var nod:=smoothstep(16.34,17.11,t)-.72*smoothstep(17.63,18.54,t)
		_line(18,t,Vector2(-101.-10.*nod,-24.+4.*sin(t*2.24)),.821,nod,_blink(t,18.04))
	elif t<22.55:
		_weather.mode=4
		var land:=smoothstep(18.15,23.,t)
		_place(_back,_plate_at(ISLAND),2,t,1.012+.068*land,Vector2(.50+.028*land,.499-.014*land))
	elif t<34.43:
		_weather.mode=5
		_place(_back,_plate_at(PLATES[15]),0,t,1.045)
		_back.modulate=Color(.64,.62,.59)
		_hands.show()
		_hands.sample_at(t-28.85,_mote_tex)
	elif t<58.60:
		_weather.mode=6
		_place(_back,_plate_at(SUNSET),6,t,1.012)
		_back.flip_h=true
		var glance:=smoothstep(54.38,55.46,t)-.66*smoothstep(55.99,56.76,t)+.31*smoothstep(57.43,58.47,t)
		_line(19,t,Vector2(128.+7.*glance,-4.),.783,glance,_blink(t,56.43))
	else:
		_weather.mode=7
		var menace:=smoothstep(87.51,89.88,t)
		var inhale:=smoothstep(90.24,91.44,t)
		# Ease back on the inhale, then close in across the pause between laughs.
		var approach:=smoothstep(91.07,94.32,t)
		var final_beat:=smoothstep(94.28,95.59,t)
		var zoom:=.773+.078*menace-.056*inhale+.242*approach+.172*final_beat
		_line(20,t,Vector2(640.,205.+2.*inhale+53.*approach+38.*final_beat)-Vector2(836.,268.)*zoom,zoom,menace,0.)
		_speaker.modulate=Color.WHITE.lerp(Color("672a35"),smoothstep(95.55,96.03,t))
	_release_covered_plates()
	_release_reel_plates()
	_weather.expose(t,_mote_tex)
	var fade:=1.-smoothstep(.0,.6,t)
	_curtain_rect.color=Color(.007,.016,.034,fade)
	_curtain_rect.visible=fade>.001
