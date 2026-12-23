class_name SemburanMurkaCinematic
extends Node2D
## Kala Sang Pemangsa. Every cue is in seconds of the two 48 kHz stems.
signal finished
const DIR := "res://assets/ui/battle/semburan_murka/"
const HALL := preload(DIR+"istana.png")
const MASK := preload(DIR+"kala_crest.png")
const BEAST := preload(DIR+"raksasa.png")
const KALA := preload(DIR+"rahang.png")
const HERO := preload(DIR+"aji.png")
const Diction := preload("res://scripts/dialogue/amanat_diction.gd")
const SPEECH := preload(DIR+"ucap.json")
const VO := preload(DIR+"sabda.ogg")
const FX := preload(DIR+"gemuruh.ogg")
const STORM := preload("res://scripts/shaders/kala_langit.gdshader")
const BONES := preload("res://scripts/shaders/kala_bara.gdshader")
const CORE := preload("res://scripts/shaders/kala_inti.gdshader")
const BEAM := preload("res://scripts/shaders/cengkar_beam.gdshader")
const Paint := preload("res://scripts/ui/kala_cahaya.gd")
const TITLE := "Semburan Murka"
const JAVA := "ꦱꦼꦩ꧀ꦧꦸꦫꦤ꧀ꦩꦸꦂꦏ"
const END := 20.0
const HIT := 17.15
const IGNITE := 3.72
const FORMED := 4.79
const SLAM := 4.90
const FLOOR_PIN := Vector2(400.,250.)
const TALON := Vector2(.49,.995)
const FIRE := 14.90
const FIRST := [[.08,"X"],[.21,"a"],[.35,"U"],[.43,"N"],[.50,"I"],[.63,"N"],[.74,"I"],[.81,"X"],[.91,"a"],[1.01,"N"],[1.22,"A"],[1.47,"X"],[1.55,"a"],[1.7,"I"],[1.81,"S"],[1.91,"a"],[2.01,"N"],[2.11,"a"],[2.24,"X"]]
const SECOND := [[1.36,"X"],[1.47,"A"],[1.6,"N"],[1.73,"a"],[1.85,"N"],[2.0,"U"],[2.13,"X"],[2.26,"E"],[2.4,"I"],[2.56,"N"],[2.75,"a"],[3.03,"X"],[3.26,"U"],[3.56,"N"],[3.71,"U"],[3.92,"N"],[4.06,"U"],[4.16,"X"],[4.24,"U"],[4.43,"A"],[4.61,"X"],[4.73,"U"],[4.86,"X"]]
static var mesh: ArrayMesh
var hall: Sprite2D
var speaker: MeshInstance2D
var caster: TextureRect
var caster_tint: Color
var beast: MeshInstance2D
var reflection: MeshInstance2D
var mask: MeshInstance2D
var projectile: MeshInstance2D
var orb: ColorRect
var beam: ColorRect
var hero: Sprite2D
var back: Paint
var front: Paint
var stage: Control
var sprite: TextureRect
var foot: Vector2
var stage_home: Array
var sprite_tint: Color
var audio: Node
var voice: AudioStreamPlayer
var effects: AudioStreamPlayer
var time := 0.
var running := false
var struck := false
var loss := 0
var spent := 0
var down := false
var shield := 0
var callback: Callable
var boss_pose: Callable
var last_pose := ""
var origin := Vector2.ZERO
var ignition := Vector2.ZERO
var change := 0.
var speech_power := 0.
var contact := Vector2.ZERO
var claw := Vector2.ZERO
var eye := Vector2.ZERO
var jaw := Vector2.ZERO
var scale_cam := 1.
var flare := 0.
var inhale := 0.
var currents := 0.
var slam_power := 0.
var prev_duck := false

static func _grid() -> ArrayMesh:
	if mesh: return mesh
	var points := PackedVector2Array()
	var indices := PackedInt32Array()
	for y in 37:
		for x in 65:
			var k := points.size()
			points.append(Vector2(x/64.,y/36.))
			if x<64 and y<36:
				indices.append_array([k,k+1,k+65,k+65,k+1,k+66])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_TEX_UV]=points
	arrays[Mesh.ARRAY_INDEX]=indices
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

static func _material(shader: Shader) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader=shader
	return mat

static func prewarm(host: Node, font: Font, script_font: Font) -> void:
	var warm:=Node2D.new()
	warm.z_index=-1
	warm.position=Vector2(212,180)
	host.add_child(warm)
	for tex: Texture2D in [HALL,MASK,BEAST,KALA,HERO]:
		var s:=Sprite2D.new()
		s.texture=tex
		s.scale=Vector2.ONE*.003
		s.material=_material(STORM)
		warm.add_child(s)
	for shader: Shader in [CORE,BEAM]:
		var rect:=ColorRect.new()
		rect.size=Vector2(4,4)
		rect.material=_material(shader)
		warm.add_child(rect)
	var rig:=MeshInstance2D.new()
	rig.mesh=_grid()
	rig.texture=BEAST
	rig.scale=Vector2(4,4)
	rig.material=_material(BONES)
	warm.add_child(rig)
	# Measuring text alone does not rasterize the outlined glyphs. Prime the
	# three exact font/outline combinations before the boss takes his turn.
	var lettering:=Node2D.new()
	lettering.scale=Vector2.ONE*.003
	warm.add_child(lettering)
	lettering.draw.connect(func():
		for entry in [[font,TITLE,62],[script_font,JAVA,44],[font,"Tertahan −0123456789",56]]:
			lettering.draw_string_outline(entry[0],Vector2.ZERO,entry[1],HORIZONTAL_ALIGNMENT_LEFT,-1,entry[2],9)
			lettering.draw_string(entry[0],Vector2.ZERO,entry[1],HORIZONTAL_ALIGNMENT_LEFT,-1,entry[2])
	,CONNECT_ONE_SHOT)

func _actor(tex: Texture2D, part: int) -> MeshInstance2D:
	var actor:=MeshInstance2D.new()
	actor.texture=tex
	actor.mesh=_grid()
	actor.material=_material(BONES)
	actor.material.set_shader_parameter("part",part)
	add_child(actor)
	return actor

func _rect(shader: Shader) -> ColorRect:
	var item:=ColorRect.new()
	item.mouse_filter=Control.MOUSE_FILTER_IGNORE
	item.material=_material(shader)
	add_child(item)
	return item

func _channel(stream: AudioStream) -> AudioStreamPlayer:
	var player:=AudioStreamPlayer.new()
	player.stream=stream
	add_child(player)
	return player

func play(arena: Control, target: Dictionary, boss: Dictionary, manager: Node, glow: Texture2D, font: Font, glyph: Font, guard: int, on_hit: Callable, pose: Callable) -> void:
	z_index=600
	process_mode=Node.PROCESS_MODE_PAUSABLE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	stage=arena
	stage_home=[stage.position,stage.scale,stage.pivot_offset]
	sprite=target.sprite
	sprite_tint=sprite.self_modulate
	foot=target.root.get_transform()*Vector2(target.w*.5,target.h)
	callback=on_hit
	boss_pose=pose
	shield=guard
	audio=manager
	hall=Sprite2D.new()
	hall.texture=HALL
	hall.material=_material(STORM)
	add_child(hall)
	back=Paint.new()
	back.setup(self,glow,font,glyph,false)
	add_child(back)
	mask=_actor(MASK,3)
	reflection=_actor(BEAST,5)
	beast=_actor(BEAST,1)
	# Use the current phase's battle drawing, including its HD variant.
	caster=boss.sprite
	caster_tint=caster.self_modulate
	speaker=_actor(boss.poses["idle"],4)
	hero=Sprite2D.new()
	hero.texture=HERO
	hero.region_enabled=true
	hero.region_filter_clip_enabled=true
	hero.centered=false
	add_child(hero)
	beam=_rect(BEAM)
	beam.material.set_shader_parameter("mid_color",Vector3(1.,.095,.21))
	beam.material.set_shader_parameter("outer_color",Vector3(.72,.012,.31))
	projectile=_actor(KALA,2)
	orb=_rect(CORE)
	front=Paint.new()
	front.setup(self,glow,font,glyph,true)
	add_child(front)
	voice=_channel(VO)
	effects=_channel(FX)
	if is_instance_valid(audio):
		prev_duck=audio._vo_duck_active
		audio.call("_set_vo_duck",true)
		voice.bus="DialogVO"
	running=true
	_sound()
	expose(0.)
	voice.play()
	effects.play()
	await finished

func _sound() -> void:
	if not is_instance_valid(audio): return
	voice.volume_linear=clampf(audio.master_vol*audio.vo_vol*1.35,0.,1.)
	effects.volume_linear=clampf(audio.master_vol*audio.sfx_vol*.92,0.,1.)
	# Both room ambience and battle music breathe with the two short silences.
	var hush:=maxf(window(12.65,12.94,13.16,13.44),window(16.91,17.13,17.23,17.53))
	var under:=window(.0,.78,18.66,19.99)
	if is_instance_valid(audio._bgm_player):
		audio._bgm_player.volume_db=audio._bgm_target_db()-under*8.-hush*32.
	if is_instance_valid(audio._amb_player):
		audio._amb_player.volume_db=audio._amb_target_db()-under*6.-hush*30.

func _process(delta: float) -> void:
	if not running: return
	var next:=time+delta
	if voice.playing and time>.12:
		var audible:=voice.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency()
		if audible>0. and absf(audible-next)<.4:
			next+=clampf((audible-next)*.13,-delta*.2,delta*.2)
	expose(next)
	_sound()
	if time>=END:
		_restore()
		finished.emit()

func _exit_tree() -> void:
	_restore()

func _restore() -> void:
	if not running: return
	running=false
	hide()
	voice.stop()
	effects.stop()
	if is_instance_valid(stage):
		stage.pivot_offset=stage_home[2]
		stage.scale=stage_home[1]
		stage.position=stage_home[0]
	if is_instance_valid(sprite): sprite.self_modulate=sprite_tint
	if is_instance_valid(caster): caster.self_modulate=caster_tint
	if is_instance_valid(audio):
		audio.call("_set_vo_duck",prev_duck)
		audio.call("_apply_volumes")

func window(a:float,b:float,c:float,d:float) -> float:
	return smoothstep(a,b,time)*(1.-smoothstep(c,d,time))

func _rig(actor:MeshInstance2D,at:Vector2,span:Vector2,opacity:float,close:float,heat:float,reach:=0.,destroy:=0.) -> void:
	actor.visible=opacity>.001
	if not actor.visible: return
	actor.position=at
	actor.scale=span
	actor.modulate.a=opacity
	actor.material.set_shader_parameter("seconds",time)
	actor.material.set_shader_parameter("closure",close)
	actor.material.set_shader_parameter("heat",heat)
	actor.material.set_shader_parameter("reach",reach)
	actor.material.set_shader_parameter("shatter",destroy)

func _aperture(t:float,second:bool) -> float:
	var u:=t-(7.35 if second else 1.65)
	if second and u<1.36: return speech_power
	var vowel:=Diction.interpolate_keys(SECOND if second else FIRST,u).x
	return clampf(vowel*(.48+.52*speech_power),0.,1.)

func _burn(actor:MeshInstance2D) -> void:
	# Both meshes use the same travelling edge in arena coordinates.
	actor.material.set_shader_parameter("formation",change)
	if change>0. and change<1.:
		actor.material.set_shader_parameter("bounds",Vector4(actor.position.x,actor.position.y,actor.scale.x,actor.scale.y))
		actor.material.set_shader_parameter("spark",ignition)

func _opening(t:float) -> void:
	caster.self_modulate=Color(caster_tint,0.) if t<5. else caster_tint
	speaker.visible=t<FORMED
	if not speaker.visible: return
	var frame:=get_global_transform().affine_inverse()*caster.get_global_transform()
	var span:=caster.size*frame.get_scale()
	var awake:=smoothstep(0.,1.18,t)
	var close:=awake*(.92-.84*_aperture(t,false))
	var heat:=awake*(.56+.32*speech_power)+.62*smoothstep(3.52,4.12,t)
	ignition=frame.origin+span*Vector2(.231,.523)
	_rig(speaker,frame.origin,span,1.,close,heat,.6*speech_power+.37*change)
	_burn(speaker)

func _defender(t:float) -> void:
	var age:=t-HIT
	var follow:=smoothstep(15.49,16.83,t)
	var settle:=smoothstep(18.03,19.89,t)
	var strength:=0. if age<0. else (7. if loss==0 else 18.)*exp(-6.2*age)
	var recoil:=Vector2(sin(age*81.),sin(age*64.))*strength
	var opening:=smoothstep(.0,1.78,t)*(1.-smoothstep(4.98,5.75,t))
	scale_cam=1.+1.60*opening+1.68*follow*(1.-settle)
	var mark:=Vector2(405,543).lerp(foot,settle)
	stage.pivot_offset=Vector2.ZERO
	stage.scale=Vector2.ONE*scale_cam
	stage.position=(Vector2(662,366)-Vector2(865,356)*2.60)*opening
	if t>14.:
		stage.position=foot.lerp(mark,follow)-foot*scale_cam+recoil
		# Avoid revealing the left edge of the arena during the track.
		stage.position.x=minf(0.,stage.position.x)
	var ground:=stage.get_transform()*foot
	var blocked:=age>=0. and loss==0
	var kick:=smoothstep(.11,.35,age)*(1.-smoothstep(.51,1.26,age))
	var lift:=0. if blocked else 39.*sin(PI*smoothstep(.11,.64,age))
	var push:=Vector2((-7. if blocked else -36.)*kick,-lift)*scale_cam
	contact=ground+Vector2(14,-68)*scale_cam
	if shield>0: contact.x+=49.*scale_cam
	# Switch drawings underneath the camera wipe and the final glint.
	# Two outlines must never be visible on the same frame.
	var opacity:=1. if t>=16.10 and t<19.25 else 0.
	if down: opacity*=1.-smoothstep(.50,.81,age)
	hero.visible=opacity>.0
	sprite.self_modulate=Color(sprite_tint,0. if opacity>0. else sprite_tint.a)
	if not hero.visible: return
	var pose:=0
	if t>=16.68 and age<.85: pose=1
	if age>=.12 and not blocked:
		pose=2 if age<.61 or down else (3 if age<1.1 else 0)
	var cell:=Vector2(pose%2,pose>>1)*627.
	hero.region_rect=Rect2(cell,Vector2(627,627))
	hero.offset=-[Vector2(326,582),Vector2(313,582),Vector2(333,549),Vector2(312,577)][pose]
	hero.scale=Vector2.ONE*(scale_cam*.245)
	var brace:=window(16.52,16.72,16.79,17.05)+window(17.70,17.80,17.88,18.22)
	hero.scale.y*=1.-.066*brace
	hero.position=ground+push
	hero.rotation=-.18*kick if not blocked else -.032*kick
	hero.modulate=Color(Color.WHITE.lerp(Color(1.7,1.27,.97),window(16.55,17.16,17.34,17.83)),opacity)

func expose(t:float) -> void:
	time=t
	var stance:="idle" if t<5. or t>=16. else "ult_roar"
	if stance!=last_pose:
		last_pose=stance
		boss_pose.call(stance)
	if t>=HIT and not struck:
		struck=true
		var result:Vector3i=callback.call()
		loss=result.x
		spent=result.y
		down=result.z>0
	_defender(t)
	var reveal:=smoothstep(4.96,6.50,t)
	var brace:=window(4.24,4.70,4.72,SLAM)
	slam_power=exp(-7.*maxf(0.,t-SLAM)) if t>=SLAM else 0.
	var tremor:=Vector2(sin(61.*(t-SLAM)),sin(89.*(t-SLAM)))*slam_power*10.
	var mood:=window(12.04,12.78,15.16,15.66)
	var track:=smoothstep(14.92,16.45,t)
	var address:=window(6.83,8.58,11.79,13.12)
	var threat:=smoothstep(10.37,11.86,t)*address
	# Camera and floor share a pivot. The monster grows up from the same
	# tile, even during the shake and the push in for the second line.
	var lens:=lerpf(1.37,1.,reveal)+.39*address+.11*threat+.335*mood
	var pin:=Vector2(778,589).lerp(Vector2(940,615),reveal)
	pin+=Vector2(-113,21)*address+Vector2(-14,9)*threat+Vector2(168,27)*mood
	pin+=tremor+Vector2(1050.*track,0.)
	var realm:=window(3.67,4.83,15.99,16.23)
	hall.visible=realm>.0
	hall.modulate.a=realm
	hall.scale=Vector2.ONE*lens
	hall.position=pin-FLOOR_PIN*lens
	# Once the camera follows the projectile, keep the far wall in frame.
	hall.position.x=minf(hall.position.x,HALL.get_width()*.5*lens-3.)
	hall.material.set_shader_parameter("seconds",t)
	hall.material.set_shader_parameter("fever",reveal*.65+mood*.28)
	speech_power=float(SPEECH.data[clampi(roundi(t*60.),0,1199)])
	change=clampf((t-IGNITE)/(FORMED-IGNITE),0.,1.)
	_opening(t)
	var awake:=smoothstep(5.48,6.64,t)
	var width:=310.+408.*awake+44.*sin(t*2.1)+190.*mood
	var crown:=Vector2(507+105.*awake,351.-50.*mood+16.*sin(t*2.4))+tremor
	_rig(mask,crown-Vector2.ONE*width*.5,Vector2.ONE*width,window(5.08,5.98,7.42,7.73)+.74*window(12.15,12.44,14.8,15.2),1.-awake,awake*(1.+.22*sin(t*7.)))
	var grow:=smoothstep(4.10,4.90,t)
	var width_beast:=lerpf(960./1.37,890.,grow)*lens
	var span:=Vector2(width_beast,width_beast*.50*(1.-.059*slam_power))
	var close:=.55*(1.-reveal)+.25*brace+.63*window(12.10,12.76,12.96,13.48)
	var speaking:=window(7.04,7.36,12.16,12.64)
	if speaking>0.: close=lerpf(close,.84-.8*_aperture(t,true),speaking)
	if t>=13.2 and t<FIRE: close=.55*(1.-speech_power)
	var heat:=.48+.5*mood+speaking*(.18+.32*speech_power)+.43*window(3.8,4.32,4.68,5.16)
	_rig(beast,pin-span*TALON,span,1.-smoothstep(15.15,15.64,t) if t>IGNITE else 0.,close,heat,brace)
	if beast.visible: _burn(beast)
	# Reflect only the grounded tips on the polished stone. Fade the reflection
	# in after the last claw forms, and take it away with the camera pan.
	var sheen:=window(4.52,4.83,15.08,15.53)
	_rig(reflection,pin-Vector2(TALON.x*span.x,.018*span.y),Vector2(span.x,.18*span.y),sheen,0.,slam_power)
	claw=pin
	eye=beast.position+span*Vector2(.12,.325)
	# Carry the same ember inside the jaw until it feeds the beam. Ease
	# the surrounding trails away during speech, never the core itself.
	var throat:=.598-.043*close-.014*sin(3.8*t)-.013*sin(3.9*t)
	origin=beast.position+span*Vector2(.14-.022*speaking,throat)
	var final_charge:=smoothstep(12.08,13.94,t)
	inhale=window(5.34,6.95,14.93,15.32)*(.74+.26*final_charge)
	currents=inhale*(1.-.88*window(7.03,7.88,12.08,12.80))
	var compress:=window(12.65,13.03,13.10,13.4)
	flare=window(14.71,14.90,14.93,15.18)
	var pulse:=1.+.038*sin(7.*t)+.073*speaking*speech_power
	var size:=(107.+202.*inhale+48.*final_charge)*pulse*(1.-.45*compress)+flare*320.
	orb.visible=inhale>.0
	orb.size=Vector2.ONE*size
	orb.position=origin-orb.size*.5
	orb.modulate.a=inhale
	orb.material.set_shader_parameter("seconds",t)
	orb.material.set_shader_parameter("burst",flare)
	_flight(t)
	back.queue_redraw()
	front.queue_redraw()

func _flight(t:float) -> void:
	var age:=t-HIT
	var travel:=clampf((t-14.93)/1.17,0.,1.)
	var launch:=smoothstep(14.87,15.16,t)
	# Cut on the passing mane. Both lenses see Kala travel right to left.
	var size:=260.+1570.*travel
	var point:=Vector2(724.-335.*travel-968.*travel*travel*travel,398.-69.*sin(travel*PI))
	if t>=16.10:
		var u:=clampf((t-16.10)/(HIT-16.10),0.,1.)
		size=926.+307.*smoothstep(0.,1.,u)
		var endpoint:=contact+Vector2(110. if shield>0 else 12.,0.)
		point=Vector2(1560.,292.).lerp(endpoint,1.-pow(1.-u,1.34))
		point.y+=26.*sin(PI*u)
		if age>=0.:
			var depth:=(-73. if loss>0 else 127.)
			point=endpoint.lerp(contact+Vector2(depth,0.),smoothstep(.006,.136,age))
	jaw=point
	var span:=Vector2(size,size*.5)
	var opacity:=window(15.04,15.37,17.39,17.65)
	var clamp_jaw:=smoothstep(-.115,.055,age)
	_rig(projectile,point-span*Vector2(.173,.606),span,opacity,clamp_jaw,.75+.25*sin(t*10.),0.,smoothstep(.135,.492,age))
	beam.visible=t>=14.85 and t<17.55
	if beam.visible:
		var tip:=origin.lerp(point+Vector2(.113*size,0.),launch)
		var tail:=maxf(tip.x+2.,lerpf(origin.x+85.,1620.,smoothstep(15.06,15.63,t)))
		var h:=launch*(265.+35.*sin(t*23.)+66.*travel)+1.
		beam.position=Vector2(tip.x,tip.y-.5*h)
		beam.size=Vector2(tail-tip.x,h)
		beam.material.set_shader_parameter("beam_time",t-FIRE)
		beam.material.set_shader_parameter("beam_progress",1.)
		beam.material.set_shader_parameter("intensity",1.28*launch*(1.-smoothstep(.07,.39,age)))

