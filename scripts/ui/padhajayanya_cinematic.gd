extends "res://scripts/ui/padhajayanya_light.gd"
## Dora · Padhajayanya. The battle owns HP and shield, this layer owns timing and presentation.
signal impact(index: int)
signal finished

const DIR := "res://assets/ui/battle/padhajayanya/"
const VOICE := preload(DIR + "sumpah.mp3")
const SCORE := preload(DIR + "naga_pamor.ogg")
const Rig = preload("res://scripts/ui/padhajayanya_gerak.gd")
const Serpent = preload("res://scripts/ui/padhajayanya_naga.gd")
const Defender = preload("res://scripts/ui/padhajayanya_target.gd")
const ART := {
	"reaksi": Defender.REACTION,
	"arena": preload("res://assets/backgrounds/bg_majeti_duel.png"),
	"majeti": preload(DIR+"majeti.png"),
	"sumpah": preload(DIR+"sumpah_solo.png"), "seruan": preload(DIR+"seruan.png"),
	"ikrar": preload(DIR+"ikrar.png"), "lompatan": preload(DIR+"lompatan.png"),
	"sambar": preload(DIR+"sambar.png"), "pulih": preload(DIR+"pulih.png"),
	"ukir": preload(DIR+"ukir.png"),
	"nirwarna": preload(DIR+"nirwarna.png"), "pusaka": preload(DIR+"pusaka.png"),
	"naga": preload(DIR+"naga.png"), "sisik": preload(DIR+"sisik.png")
}
var target := Defender.new()
var rig := Rig.new()
var naga := Serpent.new()
const SWING := 12.21
const RELEASE := 12.80
const IMPACT := 15.10
const HIT_TIMES := [IMPACT, IMPACT + 0.15]
const LAND := 16.69
const CAST_HIP := Vector2(-28, -109)
const CAST_SCALE := 0.39
const END := 18.0
const OATH := 2.045
# Both entries fall in the same 404 ms silence in the original take.
const CUT := 2.76
const CRY := 11.13
# Seconds in sumpah.mp3, jaw opening. Wind down before 'p' in sumpahku.
const VOW_KEYS := [
	Vector2(0.04,0), Vector2(0.21,0.79), Vector2(0.32,0.33), Vector2(0.45,0.88),
	Vector2(0.50,0.61), Vector2(0.59,0.21), Vector2(0.65,0.01), Vector2(0.79,0.90),
	Vector2(0.89,0.27), Vector2(0.97,0.58), Vector2(1.025,0.25), Vector2(1.117,0.67),
	Vector2(1.226,0.0), Vector2(1.287,0.0), Vector2(1.389,0.79), Vector2(1.478,0.19),
	Vector2(1.575,0.46), Vector2(1.703,0.24), Vector2(1.8,0.92), Vector2(1.923,0.07),
	Vector2(1.978,0.11), Vector2(2.041,0.37), Vector2(2.108,0), Vector2(2.151,0),
	Vector2(2.212,0.83), Vector2(2.32,0.025), Vector2(2.44,0.31), Vector2(2.555,0)]
var _voice := AudioStreamPlayer.new()
var _score := AudioStreamPlayer.new()
var _am: Node
var _ducked := false
var _font: Font
var _jawa: Font
var _glyphs: PackedStringArray
var _damage := 0
var _down := false
var _follow := 0.0
var _hits := 0
var _nose := Vector2.ZERO
const PULSE := preload(DIR + "pamor.gdshader")
var _shock := ColorRect.new()
var _filter := ShaderMaterial.new()
var _copy := BackBufferCopy.new()

func _build_pulse() -> void:
	# Copy after the defender's recoil has been drawn and before the HUD.
	_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_copy.z_index = 2
	_copy.hide()
	add_child(_copy)
	_filter.shader = PULSE
	_shock.material = _filter
	_shock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shock.size = SCREEN
	_shock.z_index = 3
	_shock.hide()
	add_child(_shock)

func _update_pulse(age: float) -> void:
	_shock.visible = age >= 0.0 and age < 0.69
	_copy.visible = _shock.visible
	if _shock.visible:
		_filter.set_shader_parameter("age", age)
		_filter.set_shader_parameter("contact", target.contact())
		_filter.set_shader_parameter("guarded", _damage == 0)


# Only one Dora is visible. The handoff uses the actual texture, idle shader,
# blink, flip and full canvas transform of the fighter under the cinematic.
var _actor: TextureRect
var _caster_shadow: Control
var _caster_marker: Control
var _shadow_tint: Color
var _marker_tint: Color
var _proxy: Sprite2D
var _was_visible := false
var _sole := Vector2(919,456)
var _point := Vector2(844,351)
var _height := 133.0

func bind_target(unit: Dictionary, data: Dictionary, power: int) -> void:
	target.bind(unit,data,power)

func bind_actor(actor: TextureRect, unit: Dictionary = {}) -> void:
	_actor=actor
	if unit.is_empty(): return
	_caster_shadow=unit.shadow
	_caster_marker=unit.marker
	_shadow_tint=_caster_shadow.self_modulate
	_marker_tint=_caster_marker.self_modulate
	_caster_marker.self_modulate=Color(_marker_tint,0.)

func _release_actor() -> void:
	target.restore()
	if is_instance_valid(_caster_shadow): _caster_shadow.self_modulate=_shadow_tint
	if is_instance_valid(_caster_marker): _caster_marker.self_modulate=_marker_tint
	if is_instance_valid(_proxy):
		_proxy.hide()
		if is_instance_valid(_actor): _actor.visible=_was_visible
		_proxy=null

func _link_actor() -> void:
	if not is_instance_valid(_actor): return
	_was_visible=_actor.visible
	target.register_caster(_actor)
	_proxy=Sprite2D.new()
	_proxy.centered=false
	_proxy.show_behind_parent=true
	_proxy.material=_actor.material
	_proxy.texture_filter=_actor.texture_filter
	add_child(_proxy)
	_actor.hide()
	_follow_actor()

func _follow_actor() -> void:
	if not is_instance_valid(_actor) or not is_instance_valid(_proxy): return
	_proxy.visible=clock<1.77 or (clock>=LAND + 0.44)
	var live:=get_global_transform_with_canvas().affine_inverse()*_actor.get_global_transform_with_canvas()
	var sole_uv:=Vector2(.55625,.985)
	var tip_uv:=Vector2(.903,.304)
	if _actor.flip_h:
		sole_uv.x=1.-sole_uv.x
		tip_uv.x=1.-tip_uv.x
	var anchor:=live*(sole_uv*_actor.size)
	var weight:=smoothstep(.14,1.77,clock) if clock<1.77 else 0.
	if is_instance_valid(_caster_shadow):
		var alpha:=1.-smoothstep(.06,.22,clock)+smoothstep(LAND,LAND + 0.44,clock)
		_caster_shadow.self_modulate=Color(_shadow_tint,_shadow_tint.a*alpha)
	var mark:=Vector2(799,644)
	var zoom:=1.+weight*2.5
	_sole=anchor.lerp(mark,weight)
	_height=live.y.length()*_actor.size.y*.862*zoom
	var camera:=Transform2D(0.,Vector2.ONE*zoom,0,_sole-anchor*zoom)
	_point=camera*live*(tip_uv*_actor.size)
	_proxy.texture=_actor.texture
	_proxy.flip_h=_actor.flip_h
	_proxy.modulate=_actor.modulate*_actor.self_modulate
	_proxy.transform=camera*live*Transform2D(0.,_actor.size/_actor.texture.get_size(),0,Vector2.ZERO)

static func prewarm(host: Node, face: Font, script: Font, letters: PackedStringArray) -> void:
	# Draw a tiny swatch of the actual sky material before the first camera cut.
	var swatch := ColorRect.new()
	swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	swatch.size = Vector2(4,4)
	swatch.z_index = -3990
	var mat := ShaderMaterial.new()
	mat.shader = SKY
	mat.set_shader_parameter("plate", ART["arena"])
	mat.set_shader_parameter("abyss", ART["nirwarna"])
	swatch.material = mat
	host.add_child(swatch)
	var pulse_preview := ColorRect.new()
	pulse_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pulse_preview.size = swatch.size
	var pulse_mat := ShaderMaterial.new()
	pulse_mat.shader = PULSE
	pulse_preview.material = pulse_mat
	host.add_child(pulse_preview)
	# Measuring alone leaves the outline atlas cold on the first title frame.
	swatch.clip_contents = true
	var proof := Control.new()
	proof.mouse_filter = Control.MOUSE_FILTER_IGNORE
	proof.size = swatch.size
	swatch.add_child(proof)
	var warm_portrait := Rig.OathRig.new()
	proof.draw.connect(func() -> void:
		# Prime the textured mesh used by the first close-up as well as the flat art.
		proof.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * 0.002)
		warm_portrait.show(proof, ART["sumpah"], 0.0, 0.0, 0.0)
		proof.draw_set_transform(Vector2.ZERO)
		for glyph in letters:
			_prime_text(proof, script, glyph, 84, 52)
		_prime_text(proof, face, "Padhajayanya", 572, 65)
		_prime_text(proof, face, "Tertahan", 242, 39)
		_prime_text(proof, face, "−0123456789", 420, 54)
		for key in ART:
			proof.draw_texture_rect(ART[key], Rect2(Vector2.ZERO, proof.size), false))

static func _prime_text(proof: Control, face: Font, line: String, width: int, pixels: int) -> void:
	proof.draw_string_outline(face, Vector2.ZERO, line, HORIZONTAL_ALIGNMENT_CENTER, width, pixels, 6)
	proof.draw_string(face, Vector2.ZERO, line, HORIZONTAL_ALIGNMENT_CENTER, width, pixels)

func play(soft: Texture2D, face: Font, script: Font, letters: PackedStringArray, audio: Node) -> void:
	name = "PadhajayanyaCinematic"
	make_stage(ART, soft)
	_font = face
	_jawa = script
	_glyphs = letters
	_am = audio
	_voice.name = "DoraVoice"
	_voice.stream = VOICE
	add_child(_voice)
	_score.name = "Pamor"
	_score.stream = SCORE
	add_child(_score)
	self_modulate.a = 0.0
	$Majeti.modulate.a = 0.0
	_build_pulse()
	_link_actor()
	_mix()
	_score.play()
	set_process(true)

func resolve_hit(index: int, hp_loss: int, defeated: bool, spent:=0) -> void:
	target.resolve(index,hp_loss,spent)
	_damage += hp_loss
	_down = defeated

func _exit_tree() -> void:
	_release_actor()
	if _ducked and is_instance_valid(_am):
		_am.call("_set_vo_duck", false)

func _mix() -> void:
	var master := float(_am.master_vol) if is_instance_valid(_am) else 1.0
	var speech := float(_am.vo_vol) if is_instance_valid(_am) else 0.5
	var sfx := float(_am.sfx_vol) if is_instance_valid(_am) else 1.0
	var talking := (clock >= OATH-0.19 and clock < OATH+CUT) or (clock >= CRY and clock < 12.79)
	var duck := talking and speech > 0.001
	if _ducked != duck and is_instance_valid(_am):
		_am.call("_set_vo_duck", duck)
		_ducked = duck
	var tail := 1.0-smoothstep(END-0.37, END, clock)
	_voice.volume_db = linear_to_db(maxf(0.00001, master * speech * 1.12))
	_score.volume_db = linear_to_db(maxf(0.00001, master * sfx * tail)) - (5.0 if duck else 0.0)

func _process(delta: float) -> void:
	var before := clock
	clock = minf(clock + delta, END)
	while _hits < HIT_TIMES.size() and clock + 0.000001 >= HIT_TIMES[_hits] and not _down:
		clock = maxf(clock,HIT_TIMES[_hits])
		impact.emit(_hits)
		_hits += 1
	if before < OATH and clock >= OATH:
		_voice.play(clock - OATH)
	if before < OATH+CUT and clock >= OATH+CUT:
		_voice.stop()
	if before < CRY and clock >= CRY:
		_voice.play(CUT + clock - CRY)
	_mix()
	var fade:=smoothstep(0.0,.22,clock)*(1.-smoothstep(END-.55,END,clock))
	self_modulate.a=fade
	# Reveal the real arena continuously while the energy leaves the blade.
	var reveal := smoothstep(13.98, 14.31, clock)
	$Majeti.visible = reveal < 1.0
	$Majeti.modulate.a = fade * (1.0 - reveal)
	if clock >= SWING:
		_follow = 0.78 * smoothstep(RELEASE, 13.49, clock) + 0.22 * smoothstep(13.91, 14.68, clock)
		target.update(clock, clock - IMPACT, _follow, _down)
		_update_pulse(clock - IMPACT)
	_follow_actor()
	queue_redraw()
	if END - clock < 0.000001:
		set_process(false)
		_release_actor()
		finished.emit()


func _draw() -> void:
	var t:=clock
	if t<1.77:
		_summon(t)
	elif t<4.66:
		_vow(t-1.77)
	elif t<5.78:
		_steel(t-4.66)
	elif t<8.03:
		_awaken(t-5.78)
	elif t<11.33:
		_incarnation(t-8.03)
	elif t < SWING:
		_shout(t - 11.33)
	elif t < IMPACT:
		_release_wave(t)
	else:
		_collision(t - IMPACT)
		if t >= LAND - 0.47:
			_land(t - LAND)
		_damage_readout(t - IMPACT)
	# Blade wipes travel with the hand. Do not dissolve into a double silhouette.
	_pass(1.77,0.16,-0.55,1)
	_pass(4.66,0.14,0.44,-1)
	_pass(5.78,0.13,-0.28,-1)
	_pass(11.33,0.17,0.34,-1)
	_pass(SWING,0.11,-0.42,-1)

func _pass(cue: float, duration: float, tilt: float, side: int) -> void:
	var u:=(clock-cue)/duration
	if absf(u)>=1.0:return
	var x:=640+side*u*1500
	var v:=Vector2(tilt,1)*1120.0
	var at:=Vector2(x,360)
	var a:=1.0-smoothstep(0.32,1.0,absf(u))
	draw_rect(Rect2(Vector2.ZERO,SCREEN),Color(INK,.88*(1.-smoothstep(.05,.43,absf(u)))))
	var face:=at-Vector2(350*side,0)
	draw_set_transform(face,-atan(tilt))
	draw_rect(Rect2(-264,-1140,540,2280),Color(INK,a*0.93))
	draw_set_transform(Vector2.ZERO)
	thread(at-v,at-0.33*v,at+0.31*v,at+v,151,RED,a,clock*13,10)
	draw_line(at-v,at+v,Color(PEARL,a),5,true)
	for i in 6:
		var p:=at+Vector2(side*(i*19-110),0)
		draw_line(p-v,p+v,Color(GOLD,0.61*a),1.8,true)
	halo(at,Vector2(700,760),RED,0.49*a)

func _label(font: Font, words: String, p: Vector2, width: float, pixels: int, col: Color) -> void:
	draw_string_outline(font,p,words,HORIZONTAL_ALIGNMENT_CENTER,width,pixels,6,Color(INK,col.a*0.85))
	draw_string(font,p,words,HORIZONTAL_ALIGNMENT_CENTER,width,pixels,col)

func _summon(t: float) -> void:
	var u:=smoothstep(.14,1.77,t)
	var sweep:=smoothstep(.67,1.57,t)
	plate("arena",-1,1.+.66*u,Vector2(-304*u,128*u),.76*u,.26*u,0,0,0,1.-.36*u)
	var floor_pos:=_sole
	var tip:=_point
	shadow(floor_pos,105+162*u)
	for i in 3:
		orbit(floor_pos,Vector2(242+62*i,30+12*i)*(.44+u),.018,clock*(4.7-i*.41)+i*2.1,GOLD if i==1 else RED,u*.88,4+3*i,3.89)
	# The charge starts below the soles and is wound into Dora's right hand.
	for i in 6:
		var angle:=i*1.047+t*2.4
		var p:=floor_pos+Vector2(324*cos(angle)-208,86*sin(angle))
		var a:=smoothstep(0.24+0.095*i,0.93+0.08*i,t)
		thread(p,p+Vector2(-218,-111),tip+Vector2(-157+107*cos(angle),-81+108*sin(3*angle)),tip,2.6+i*0.78,GOLD if i%3==1 else RED,a*0.79,angle,8)
	flare(tip,144+110*sweep,0.49+0.51*sweep,RED)
	glint(tip,313,sweep,-0.52)
	motes(91,82,u,1.51)

func _speech(time: float) -> float:
	for i in range(1, VOW_KEYS.size()):
		var left: Vector2 = VOW_KEYS[i - 1]
		var right: Vector2 = VOW_KEYS[i]
		if time < right.x:
			return lerpf(left.y, right.y, smoothstep(left.x, right.x, time))
	return 0.0

func _rounding(time: float) -> float:
	# Narrow and advance the lips for the w and u sounds in Dora's oath.
	var amount := 0.0
	for center in [0.314, 0.539, 1.585, 2.045, 2.443]:
		amount = maxf(amount, 1.0 - smoothstep(0.022, 0.105, absf(time - center)))
	return amount

func _vow(t: float) -> void:
	var u:=smoothstep(0,2.89,t)
	var pull:=smoothstep(0.18,0.84,t)
	var lift:=smoothstep(0.68,1.54,t)
	plate("majeti",3,1.52+0.19*u,Vector2(101-72*u,63),0.76,0.85,0.46*u,0,0.11*u,0.61)
	motes(113,134,0.84)
	var face:=Vector2(826+114*pull-62*u,277-57*pull+8*sin(t*4.5))
	var scale_body:=1.05-0.32*pull+0.073*u
	var xf:=Transform2D(-0.052+0.06*pull,Vector2.ONE*scale_body,0,face).translated_local(-Vector2(754,215))
	var speak := _speech(clock - OATH)
	draw_set_transform_matrix(xf)
	rig.portrait.show(self,ART["sumpah"],t,speak,lift,_rounding(clock - OATH))
	draw_set_transform(Vector2.ZERO)
	var blade:=xf*rig.portrait.arm
	var point:=blade*Vector2(234,9)
	var palm:=blade*Vector2(475,422)
	var edge:=palm.lerp(point,smoothstep(0.12,2.02,t))
	glint(edge,238,0.64+0.3*sin(t*7.4),-0.45)
	halo(edge,Vector2(86,198),RED,0.49)
	var alpha:=smoothstep(0.47,0.95,t)*(1.0-smoothstep(2.39,2.76,t))
	var mid:=Vector2(323+19*(1.0-alpha),405-21*u)
	halo(mid,Vector2(492,254),INK,0.98*alpha)
	for i in _glyphs.size():
		var a:=alpha*smoothstep(0.64+i*0.17,1.08+i*0.17,t)
		_label(_jawa,_glyphs[i],mid+Vector2((i-2)*74-42,-49+22*(1.0-a)),84,52,Color(GOLD,a))
	for side in [-1,1]:
		var start:=mid+Vector2(side*14,-19)
		draw_line(start,start+Vector2(217*alpha*side,0),Color(GOLD,alpha),1.1,true)
		var dx:=Vector2(side*234*alpha,0)
		flare(start+dx,28,alpha)
	_label(_font,"Padhajayanya",mid+Vector2(-286,55),572,65,Color(PEARL,alpha))
	glint(mid-Vector2(0,19),147,alpha)
	for i in 4:
		var phase:=clock*3.7+i*1.8
		thread(Vector2(-40,649+i*31),Vector2(392,550+88*sin(phase)),palm+Vector2(-109,389),palm,3+2*i,RED if i%2==0 else GOLD,0.64*lift,phase,8)
	flare(palm,105,0.59*lift,RED)
	var eye:=xf*rig.portrait.head*Vector2(746,216)
	glint(eye,232,sin(PI*smoothstep(1.63,2.37,t))*0.87,-0.18,RED)

func _steel(t: float) -> void:
	var u:=t/1.12
	var k:=smoothstep(0,1.12,t)
	plate("majeti",0,1.64-0.57*k,Vector2(-347.0+361*k,-167+181*k),0.26,0,0,0,0.51+0.53*k,0.84)
	var p:=Vector2(1165-1127*k,576-520*k)
	for i in 5:
		var start:=Vector2(1478,579+i*33)
		thread(start,start-Vector2(471,23),p+Vector2(132,100*sin(i)),p,4.0+2.8*i,RED if i%2==0 else SILVER,0.65,17*u+i*0.63,13)
	spray(p,t-0.15,72,0.53,GOLD)
	glint(p,460,0.94,-0.48)
	motes(72,750,0.81)
	
# This is a summons, not a strike. Unfold Majeti into the same otherworld,
# foot anchor and blade pose that open the dragon shot.
func _awaken(t: float) -> void:
	var pull:=smoothstep(.06,2.25,t)
	var lift:=smoothstep(.18,1.38,t)
	var rip:=smoothstep(1.29,2.25,t)
	var burn:=1.-smoothstep(1.42,2.17,t)
	var foot:=Vector2(859.,677.).lerp(Vector2(765,626),pull)
	var size:=lerpf(1.18,.71,pull)
	plate("arena",-1,1.73-.61*pull,Vector2(-240.,109.)*(1.-pull),.42*burn,.12*burn,rip,.11+.19*burn,0,.92)
	var k:=0 if t<.41 else (1 if t<.84 else (2 if t<1.19 else 3))
	shadow(foot,170.*size/.71)
	for j in 3:
		var ring:=Vector2(283+65*j,51+17*j)
		orbit(foot,ring*(.48+.52*lift),0,(t-2.25)*4.7+j*2.1,GOLD if j==1 else RED,.93*lift,6+3*j)
	var tip:=rig.stance(self,k,foot,size,t-2.25,lift*burn)
	var altar:=Vector2(641,320)
	var trace:=smoothstep(.31,1.44,t)
	for i in 6:
		var phase:=i*TAU/6.+t*2.6
		var end:=tip.lerp(altar,rip)
		var ray:=Vector2(cos(phase),sin(phase))
		var start:=end+ray*(821.-167*lift)
		thread(start,start+ray.orthogonal()*252.,end+ray.orthogonal()*174.,end,4+i,RED if i%2==0 else GOLD,.79*trace*burn,phase+8.*t,9)
	var spark:=tip.lerp(altar,rip)
	flare(spark,112.+129.*lift,.32+trace*.61,GOLD)
	glint(spark,190.+265.*trace,.63,-.41)
	if t>=1.42:
		var age:=t-1.42
		shock_ring(spark,age,GOLD,796,.87)
		spray(spark,age,52,1.23,GOLD)
		shards(altar,age,42,rip*.76,true)
	halo(altar,Vector2(405,325),RED,.46*rip)
	motes(52,64,1.-rip)

func _shake(age: float, a: float) -> Vector2:
	return Vector2(sin(109*age),cos(87*age)*0.68)*a*exp(-8*maxf(0,age-0.04))

func _relic(center: Vector2, height: float, open: float, a: float, birth: float) -> void:
	var pivot:=center+Vector2(0,5*sin(clock*4.43))
	var half:=Vector2(height/3.0,height)
	halo(pivot,Vector2(464,462),RED,0.63*a)
	for side in [-1,1]:
		var edge:=Vector2(0.0 if side<0 else 512.0,0)
		var origin:=Vector2(-half.x if side<0 else 0,-half.y*.50)
		draw_set_transform(pivot+Vector2(side*height*open*.19,0),side*open*0.25)
		draw_texture_rect_region(ART["ukir"],Rect2(origin,half),Rect2(edge,Vector2(512,1536)),Color(1,0.88,0.71,a*0.86))
		draw_set_transform(Vector2.ZERO)
	var tex: Texture2D=ART["pusaka"]
	var w:=height*.36
	var pos:=pivot-Vector2(w*.51,height*0.533)
	var ratio:=clampf(birth,0.01,1.)
	var rect:=Rect2(pos+Vector2(0,height*1.07*(1.-ratio)),Vector2(w,height*1.07*ratio))
	var src:=Rect2(0,tex.get_height()*(1.-ratio),tex.get_width(),tex.get_height()*ratio)
	halo(pivot,Vector2(101,389),INK,a)
	draw_texture_rect_region(tex,rect,src,Color(1.33,1.14,1.10,a))
	var light:=rect.position+Vector2(w*.5,0)
	glint(light,492,a,-.05)
	var burning:=pivot+Vector2(13*sin(clock*21),height*(.29-.70*smoothstep(.0,1.,birth)))
	halo(burning,Vector2(112,125),RED,a*.68)
	flare(burning,109,a,GOLD)

func _incarnation(t: float) -> void:
	var arrive:=smoothstep(0,0.76,t)
	var crown:=smoothstep(.08,.88,t)
	var wake:=smoothstep(1.03,1.75,t)
	var coil:=smoothstep(1.22,2.62,t)
	var pull:=smoothstep(2.67,3.3,t)
	var shake:=_shake(maxf(t-1.49,0),10.0*wake)
	plate("arena",-1,1.12-0.1*arrive+0.20*pull,shake+Vector2(46*pull,-6*pull),0,0,1,0.11,0,0.92)
	var altar:=Vector2(641+24*pull,279+41*(1.-arrive))+shake
	var foot:=Vector2(765+47*arrive-121*coil,626+14*pull)
	shadow(foot,170)
	var body:=Vector2.ZERO
	for i in 3:
		orbit(altar,Vector2(378+99*i,163+42*i),-0.48+0.39*i,clock*(3.9-i*0.55)+i*2.6,RED if i!=1 else GOLD,0.63*(1.0-wake),7-i,4.21)
	var gather:=1.-smoothstep(1.42,2.1,t)
	shards(altar,t,92,0.97*gather,true)
	for i in 11:
		var theta:=i*2.4+1.15*t
		var origin:=altar+Vector2(835*cos(theta),582*sin(theta))
		var tip:=altar+Vector2(11*cos(i*4),171-373*crown)
		thread(origin,origin.lerp(altar,0.32)+Vector2(-85,137*sin(theta*3)),tip+Vector2(-351*sin(theta),190*cos(theta)),tip,
			4.2+2.4*sin(i),GOLD if i%3==1 else RED,gather*.6,theta+15*t,13)
	var h:=338+119*arrive+32*crown
	_relic(altar,h,smoothstep(.95,1.68,t),smoothstep(-.04,.27,t)*(1.-smoothstep(1.38,1.92,t)),crown)
	if t>=1.08:
		var eye:=Vector2(644,326).bezier_interpolate(Vector2(735,158),Vector2(384,203),Vector2(316,235),coil)
		eye+=Vector2(27*sin(t*4)+127*pull,31*cos(t*4.3)-51*pull)
		var alpha:=smoothstep(1.08,1.51,t)
		var breadth:=134+651*wake+124*coil+98*pull
		var roar:=smoothstep(1.28,1.86,t)*(1.0-0.42*smoothstep(2.52,3.24,t))
		var tip:=naga.draw(self,eye,breadth,-.36+.26*coil+.17*sin(t*3.4),t,roar,alpha,false)
		spray(tip,t-1.58,67,.85,GOLD)
		glint(altar,502,sin(PI*smoothstep(1.17,1.86,t)),.04,GOLD)
		shock_ring(altar,t-1.39,GOLD,911,.79)
		shards(altar,t*.93,66,alpha*.88)
	for i in 3:
		orbit(foot,Vector2(283+65*i,51+17*i),0,t*4.7+i*2.1,GOLD if i==1 else RED,0.93,6+3*i)
	var brace:=smoothstep(.32,1.05,t)
	var scale_body:=.71-.10*arrive+.16*coil
	var launch:=smoothstep(2.61,3.3,t)
	var veil:=foot-Vector2(0,146+launch*175)
	halo(veil,Vector2(314,310),INK,.83*coil)
	halo(veil,Vector2(202,211),INK,.66*coil)
	halo(veil-Vector2(0,58),Vector2(192,221),COPPER,.21*coil)
	var pos:Vector2
	if t<2.51:
		var pose:=3 if t<.14 else (2 if t<.41 else (4 if t<.76 else 5))
		if t>2.32: pose=4
		pos=rig.stance(self,pose,foot,scale_body,t,brace+.46*sin(4.1*t))
	elif t<2.74:
		var crouch:=sin(PI*(t-2.51)/.23)
		pos=rig.jump(self,0,foot+Vector2(0,-94+10*crouch),.8)
	else:
		var fly:=clampf((t-2.74)/.56,0.,1.)
		var lift:=1.-pow(1.-fly,2)
		body=foot+Vector2(-47*fly,-142-152*lift)
		pos=rig.jump(self,1 if t<3.09 else 2,body,.76+.26*fly,-.076*fly)
		spray(foot,t-2.74,81,1.27,GOLD,true)
	glint(pos,202,.56+.39*brace,-.26)
	motes(89,96,0.77)
	if t<0.28:flare(altar,668,1.-smoothstep(0,.28,t),RED)

func _shout(t: float) -> void:
	var q:=smoothstep(0,0.89,t)
	# Each drawing includes the entire face. Advance on the stressed vowels.
	var k := 0 if t < 0.050 else (1 if t < 0.354 else (2 if t < 0.61 else 3))
	var pan:=Vector2(42+164*q,22+72*q)+_shake(maxf(0,t-.48),6)
	plate("seruan",k,1.14+.27*q,pan,0.14+0.09*q,0,0,.37+q,0,1.02)
	motes(87,970,.83,0.39)
	for i in 4:
		thread(Vector2(-47,461+107*i),Vector2(384,812+i*41),Vector2(926,697+92*sin(i+clock*6)),Vector2(1391,329+i*78),5+i*3,RED if i%2==0 else GOLD,0.69,q*9+i,12)
	halo(Vector2(71,492-q*417),Vector2(387,519),RED,0.69)
	glint(Vector2(151,465-511*q),403,q,-.54)

# One flight from the actual painted blade to the live defender. The dragon
# and the luminous cutting edge share a single moving point throughout.
func _dragon_at(nose: Vector2, breadth: float, angle: float, age: float, alpha: float) -> void:
	var eye := nose - (Serpent.NOSE - Serpent.EYE).rotated(angle) * (breadth / 1672.0)
	naga.draw(self, eye, breadth, angle, age + 6.09, _jaw_open(age), alpha, true)

func _jaw_open(age: float) -> float:
	var inhale := smoothstep(-2.32, -1.80, age) * (1.0 - smoothstep(-1.65, -1.02, age))
	return 1.0 - 0.55 * inhale - 0.78 * smoothstep(0.021, 0.23, age)

func _cast_pose(elapsed: float, hip: Vector2, size: float) -> Vector2:
	# The sword travels overhead and down the left side of the screen.
	var pose := 0
	if elapsed >= 0.67:
		pose = 5
	elif elapsed >= 0.53:
		pose = 4
	elif elapsed >= 0.435:
		pose = 3
	elif elapsed >= 0.33:
		pose = 1
	elif elapsed >= 0.19:
		pose = 2
	var wind := 1.0 - smoothstep(0.0, 0.59, elapsed)
	var follow := smoothstep(0.59, 0.91, elapsed)
	var offset := Vector2(76.0, 54.0) * wind - Vector2(0, 23.0 * sin(PI * wind))
	offset += Vector2(-13, 48) * follow
	var angle := -0.14 * wind + 0.09 * follow
	return rig.dive(self, pose, hip + offset, size * (1.0 + 0.10 * wind), angle)

func _release_wave(time: float) -> void:
	var elapsed := time - SWING
	var flight := clampf((time - RELEASE) / (IMPACT - RELEASE), 0.0, 1.0)
	var age := time - IMPACT
	var z := target.zoom()
	var hip := target.origin() + CAST_HIP * z
	var size := z * CAST_SCALE
	var start := hip + rig.dive_offset(4, size, 0.0)
	var end := target.contact()
	var swing := smoothstep(0.15, 0.59, elapsed)
	var charge := smoothstep(0.0, 0.49, elapsed)
	if $Majeti.visible:
		plate("arena", -1, 1.24 - 0.14 * charge, Vector2(66, -8), 0.0, 0.0, 1.0, 0.47 + swing, 0.0, 0.81)
	# Match the head to the keris at release. During the pan the camera
	# briefly leads the projectile so the target is visible before impact.
	var push := smoothstep(12.98, 13.61, time) * (1.0 - smoothstep(13.86, 14.30, time))
	if time <= RELEASE:
		_nose = start + Vector2(362, -69) * (1.0 - swing)
	elif time < 13.72:
		# Keep going left even while the stage pans right behind the blade.
		var launch := Defender.CAST_MARK + CAST_HIP * Defender.CAST_ZOOM
		launch += rig.dive_offset(4, CAST_SCALE * Defender.CAST_ZOOM, 0.0)
		_nose = launch + Vector2(-283, 62) * (time - RELEASE)
	else:
		# Change framing only while the eye completely fills the lens.
		var dive := clampf((time - 14.15) / (IMPACT - 14.15), 0.0, 1.0)
		var travel := 0.49 * dive + 0.51 * pow(dive, 3.8)
		_nose = Vector2(1012, 259).lerp(end, travel) - Vector2(0, 31.0 * sin(PI * travel))
	var angle := lerpf(-0.06, -0.27, swing) + 0.11 * flight
	var breadth := 817.0 + 141.0 * swing + 56.0 * flight
	# A moving close-up on the eye bridges the swing and the wide arena.
	angle += push * (0.09 + 0.13 * sin((time - 13.4) * 4.7))
	breadth += push * 1390.0
	var offset := (Serpent.NOSE - Serpent.EYE).rotated(angle) * (breadth / 1672.0)
	var gaze := Vector2(686 - 372 * (time - 13.56), 282 + 65 * sin((time - 13.3) * 3.7))
	_nose = _nose.lerp(gaze + offset, push)
	var eye := _nose - offset
	var warning := smoothstep(14.12, 14.72, time)
	draw_rect(Rect2(Vector2.ZERO, SCREEN), Color(INK, 0.12 + 0.15 * flight + 0.12 * warning))
	var path_light := Vector2(_nose.x + 91, target.ground().y)
	halo(path_light, Vector2(364, 64), RED, 0.81 * warning)
	halo(path_light, Vector2(191, 24), GOLD, 0.91 * warning)
	if warning > 0.0:
		var floor_pos := target.ground()
		halo(floor_pos, Vector2(214, 26), RED, warning * 0.45)
		orbit(floor_pos, Vector2(84, 14) * z, -0.01, time * 5.3, GOLD, warning * 0.83, 3.0, 4.8)
	# Gold and crimson filaments stream out of the same spiral seen at the seal.
	for i in 3:
		var tail := _nose + Vector2(1070, -238 + 109 * i)
		thread(tail, tail + Vector2(-342, 218), _nose + Vector2(264, -226 + i * 127), _nose,
			11.0 - 3.0 * i, GOLD if i == 1 else RED, 0.70 * charge, time * 8.0 + i, 11.0)
	_dragon_at(_nose, breadth, angle, age, 0.72 + 0.28 * charge)
	# Pan past the glint as the focus racks from the eye to the defender.
	var whip := smoothstep(13.92, 14.32, time)
	if whip > 0.0 and whip < 1.0:
		var pin := Vector2(1370 - 1590 * whip, 396 - 73 * sin(PI * whip))
		var bright := sin(PI * whip)
		for i in 6:
			var band := pin + Vector2(86 * i, -37 * i)
			thread(band + Vector2(1200, -289), band + Vector2(179, -126),
				band - Vector2(140, -111), band - Vector2(1220, -312),
				12 + 34 * (i % 2), GOLD if i == 1 else RED, bright * 0.82)
		glint(pin, 996, bright, -0.28)
	var stream := smoothstep(12.87, 13.17, time) * (1.0 - smoothstep(14.69, IMPACT, time))
	if stream > 0.0:
		_slipstream(eye, time - RELEASE, stream, push)
	if hip.x < SCREEN.x + 356.0:
		halo(hip - Vector2(0, 78), Vector2(226, 253), INK, 0.8)
		var edge := _cast_pose(elapsed, hip, size)
		var trace := smoothstep(0.27, 0.52, elapsed) * (1.0 - smoothstep(0.64, 0.93, elapsed))
		var top := hip + Vector2(62, -286) * size
		var turn := hip + Vector2(-235, -349) * size
		var corner := hip + Vector2(-291, -179) * size
		for i in 3:
			var ofs := Vector2(14, 8) * (i - 1)
			thread(top, turn + ofs, corner + ofs, edge, 17.0 - 6.0 * i,
				RED if i != 1 else GOLD, trace, time + i, 2.0)
		glint(edge, 176 + 199 * swing, 0.81, -0.33)
		if time > RELEASE:
			thread(edge, edge + Vector2(-74, 0), _nose + Vector2(124, 46), _nose,
				14, GOLD, 1.0 - smoothstep(0.1, 0.42, flight), time * 6.0, 4.0)
	# A curved leading edge makes the direction legible against the ornate scales.
	var light := smoothstep(RELEASE - 0.055, RELEASE + 0.04, time)
	_crest(_nose, light * (1.0 - push), RED)
	var spear := smoothstep(14.32, 14.82, time)
	if spear > 0.0:
		_lance(_nose, time, spear)
	glint(_nose, 218.0 + 165.0 * (1.0 - smoothstep(0.0, 0.2, flight)), light, -0.31)
	spray(_nose, time - RELEASE, 41, 0.82, GOLD)
	motes(62, 874, 0.63, -0.32)

func _slipstream(eye: Vector2, t: float, alpha: float, push: float) -> void:
	# The flecks drift right as we overtake the dragon. Leave the eye clear.
	for i in 52:
		var f := fposmod(t * (0.91 + 0.16 * (i % 5)) + i * 0.61803, 1.0)
		var side := -1 if i % 2 == 0 else 1
		var h := side * (131 + (i * 73) % 327)
		var ray := Vector2(1.0, h * 0.00054 - 0.13)
		var p := eye + Vector2(0, h) + ray * (1910 * f - 940)
		var span := 36.0 + (i % 6) * 23 + push * 181
		var tone := GOLD if i % 3 == 0 else PEARL
		draw_line(p, p + ray * span, Color(tone, sin(PI * f) * 0.47 * alpha), 0.9 + i % 3, true)
	var peak := exp(-pow((t - 0.78) * 7.0, 2))
	var edge := _nose - eye
	glint(eye, 1040, peak, -0.085, WHITE_HOT)
	var run := smoothstep(0.73, 1.53, t)
	if run > 0.0 and run < 1.0:
		var a := eye + Vector2(edge.x * 0.36, -44)
		var b := _nose - Vector2(edge.x * 0.21, 71)
		var p := eye.bezier_interpolate(a, b, _nose, run)
		thread(eye, a, b, _nose, 12, GOLD, sin(PI * run), 0, 0, run, maxf(0, run - 0.52))
		glint(p, 327, sin(PI * run), -0.19)

func _lance(at: Vector2, time: float, alpha: float) -> void:
	# Three bands of folded steel converge at the same moving blade point.
	for i in 3:
		var bend := sin(9.3 * time + i * TAU / 3.0)
		var root := at + Vector2(1260, -413 + 220 * bend)
		var high := at + Vector2(772, -164 - 282 * bend)
		var low := at + Vector2(350, -116 + 190 * bend)
		var tint := RED if i != 1 else GOLD
		thread(root, high, low, at, 32 - 4 * i, tint, alpha * 0.84, time * 11, 5)
		thread(root, high, low, at, 4, PEARL, alpha, time * 11, 5)
	halo(at, Vector2(128, 103), GOLD, 0.74 * alpha)

func _crest(point: Vector2, alpha: float, hue: Color) -> void:
	if alpha < 0.002:
		return
	for side in [-1.0, 1.0]:
		var tail := point + Vector2(158, 226 * side)
		var bend := point + Vector2(15, 137 * side)
		thread(tail, bend, point + Vector2(0, 42 * side), point, 15, hue, 0.84 * alpha)
		thread(tail, bend, point + Vector2(0, 42 * side), point, 3.5, WHITE_HOT, alpha)

func _fracture(foot: Vector2, age: float, hue: Color) -> void:
	# Forks grow out along the ground plane and stay attached as the shot widens.
	var heat := smoothstep(0.02, 0.16, age) * (1.0 - smoothstep(0.41, 1.59, age))
	if heat < 0.003:
		return
	var zoom := target.zoom()
	halo(foot, Vector2(154, 25) * zoom, hue, 0.67 * heat)
	for i in 13:
		var heading := Vector2.from_angle(i * TAU / 13.0 + 0.17 * sin(i * 23.8))
		var gain := (102 + (i * 71) % 135) * zoom
		var extent := smoothstep(0.02, 0.21 + (i % 4) * 0.071, age)
		var path := PackedVector2Array([foot])
		for k in range(1, 12):
			var u := k / 11.0
			var skew := (sin(10.72 * k + i * 92.0) + 0.52 * cos(k * 7.71 + i)) * 0.053 * sqrt(u)
			var v := (heading * u + heading.orthogonal() * skew) * gain
			var point := foot + v * Vector2(1, 0.235)
			var grow := clampf(11.0 * extent - k + 1, 0.0, 1.0)
			if grow <= 0.0:
				break
			path.append(path[-1].lerp(point, grow))
			if k == 5 or k == 8:
				var arm := Vector2(0.26, 0.059) * heading.rotated(signf(skew) * 0.54) * gain
				var fork := smoothstep(u, u + 0.21, extent)
				draw_line(point, point + arm * fork, Color(hue, heat * fork), zoom, true)
		if path.size() >= 3:
			draw_polyline(path, Color(INK, 0.86 * heat), 3.5 * zoom, true)
			ribbon(path, 3.8 * zoom, hue, heat, 0.71)
			ribbon(path, 0.72 * zoom, WHITE_HOT, heat)

func _cinders(foot: Vector2, age: float, hue: Color) -> void:
	# Individual shards of stone rise then fall back onto the cracked paving.
	for i in 42:
		var seed := fposmod(i * 0.618034, 1.0)
		var t := age - 0.08 - 0.23 * fposmod(i * 0.391, 1.0)
		var duration := 0.46 + seed * 0.52
		if t <= 0.0 or t >= duration:
			continue
		var u := t / duration
		var x := sin(28.43 * i) * (39 + 201 * u) - 44 * u
		var height := u * (1.0 - u) * (86 + 516 * seed)
		var place := foot + target.zoom() * Vector2(x, 17 * cos(7.2 * i) - height)
		var spin := Vector2.from_angle(i + t * (7 + 8 * seed)) * (2 + i % 8)
		var cross := spin.orthogonal() * (0.35 + 0.31 * seed)
		var a := sin(u * PI)
		draw_primitive(PackedVector2Array([place + spin, place - cross, place + cross - spin]),
			PackedColorArray([Color(GOLD, a), Color(INK, a), Color(hue, a)]), PackedVector2Array())
		if i % 3 == 0:
			halo(place, Vector2(14, 17), GOLD, a * 0.6)

func _contact_bloom(at: Vector2, hue: Color, age: float) -> void:
	if age > 0.64:
		return
	var pressure := smoothstep(0.0, 0.09, age) * (1.0 - smoothstep(0.19, 0.45, age))
	var break_up := smoothstep(0.11, 0.57, age)
	var energy := 1.0 - smoothstep(0.16, 0.435, age)
	halo(at, Vector2(148, 126), hue, energy)
	halo(at, Vector2(81, 73), WHITE_HOT, 0.96 * energy)
	glint(at, 433, pressure, -0.31)
	# White-hot point in front of the tunic. The lines fold in toward that
	# point first, then erupt outward as flakes, instead of crossing the body.
	for i in 9:
		var s := i - 4
		var source := at + Vector2(1220, -211 + 158 * s)
		var arc := at + Vector2(476, s * 135 - 96)
		var near := at + Vector2(112, -34 + s * 21)
		thread(source, arc, near, at, 5 + (i % 3) * 4, GOLD if i % 2 else hue,
			energy * 0.64, i + age * 12, 5, 1.0, 0.98 * break_up)
	for i in 19:
		var phase := i * 2.39996
		var axis := Vector2.from_angle(phase)
		var reach := (74 + (i * 107) % 269) * (0.25 + 1.25 * break_up)
		var a := at + axis * reach * break_up
		var b := at + axis * reach
		var edge := axis.orthogonal() * (1.8 + (i % 4) * 1.8) * energy
		var mid := a.lerp(b, 0.31)
		draw_primitive(PackedVector2Array([a, mid - edge, b, mid + edge]),
			PackedColorArray([Color(PEARL, energy), Color(GOLD, energy), Color(hue, 0), Color(hue, energy)]), PackedVector2Array())
		draw_line(a, b, Color(WHITE_HOT, energy * 0.74), 1.35, true)

func _collision(age: float) -> void:
	var at := target.contact()
	var foot := target.ground()
	var hue := ICE if _damage == 0 else RED
	var burst := 1.0 - smoothstep(0.018, 0.135, age)
	# Stop against the defender. Only light and fragments spread past the
	# contact point. A full block redirects the head back up the launch side.
	var guard := 0.0
	if target.blocked[0]:
		guard = 1.0 if _damage == 0 else 1.0 - smoothstep(0.15, 0.26, age)
	var compression := smoothstep(0.006, 0.153, age)
	var scatter := smoothstep(0.143, 0.42, age)
	var deflect := smoothstep(0.15, 0.53, age) * guard
	_nose = at + Vector2(-32, 9) * compression * (1.0 - guard) + Vector2(211, -618) * deflect
	var shade := 1.0 - smoothstep(0.38, 1.31, age)
	if shade > 0.0:
		draw_rect(Rect2(Vector2.ZERO, SCREEN), Color(INK, 0.14 * shade))
	_fracture(foot, age, hue)
	var mass := lerpf(1.0 - scatter, 1.0 - smoothstep(0.27, 0.54, age), guard)
	if mass > 0.001:
		var breadth := 1014.0 - 123.0 * compression - 370.0 * scatter * (1.0 - guard)
		_dragon_at(_nose, breadth, -0.16 + 0.13 * compression + 0.93 * deflect, age, mass)
		_lance(_nose, clock, mass * (1.0 - 0.92 * compression))
	_contact_bloom(at, hue, age)
	_crest(at, 1.0 - smoothstep(0.0, 0.18, age), hue)
	draw_rect(Rect2(Vector2.ZERO, SCREEN), Color(PEARL, 0.22 * burst))
	flare(at, 196, burst, hue)
	glint(at, 535, 1.0 - smoothstep(0.05, 0.22, age), -0.32)
	shock_ring(at, age, hue, 826, 0.91)
	shock_ring(foot, age - 0.06, GOLD, 630, 0.17)
	spray(at, age, 83, 1.35, GOLD)
	spray(foot, age - 0.025, 54, 1.12, hue, true)
	var pulse := age - (HIT_TIMES[1] - IMPACT)
	if pulse >= 0.0 and target.struck[1]:
		shock_ring(foot, pulse, hue, 614, 0.24)
		spray(at, pulse, 52, 1.57, WHITE_HOT)
		glint(at, 291, 0.9 * (1.0 - smoothstep(0.0, 0.15, pulse)), 0.65)
	if age < 1.32:
		_cinders(foot, age, hue)
	if age < 0.83:
		shards(at, age, 54, 0.71 * sin(PI * age / 0.83))
	# A spark leaves the dissipating scales and guides the eye back to Dora.
	var back := smoothstep(0.83, 1.59, age)
	if back > 0.0 and back < 1.0:
		var source := target.origin() - Vector2(0, 70)
		var lift := Vector2(0, -278)
		var from := at + Vector2(106, 22)
		var tip := from.bezier_interpolate(from + lift, source + lift, source, back)
		var light := sin(PI * back)
		for i in 2:
			var arc := lift - Vector2(0, 23 * i)
			thread(from, from + arc, source + arc, source, 8.0 + 3 * i, GOLD if i == 1 else RED,
				0.71 * light, age * 7 + i, 9, back, maxf(0, back - 0.39))
		glint(tip, 224, light, -0.58)

func _land(age: float) -> void:
	var foot := _sole
	var size := _height / 418.0
	var tip := _point
	var drop := clampf((age + 0.47) / 0.47, 0.0, 1.0)
	shadow(foot, 77.0 * target.zoom(), 0.73 * drop * (1.0 - smoothstep(0.0, 0.44, age)))
	if age < 0.09:
		var air := 1.0 - drop * drop
		var waist := foot - Vector2(8 + 47 * air, 117 * size + 239 * air)
		tip = rig.jump(self, 5, waist, size, 0.08 * air)
	elif clock < LAND + 0.44:
		var pose := clampi(int((age - 0.09) * 17.2), 0, 5)
		tip = rig.recover(self, pose, foot, size)
	var glow_level := 1.0 - smoothstep(0.0, 0.58, age)
	glint(tip, 247, 0.76 * glow_level, -0.64)
	if age >= 0.0:
		flare(tip, 124, glow_level, GOLD)
		shock_ring(foot, age, GOLD, 579, 0.15)
		spray(foot, age, 49, 0.72, GOLD, true)
		dust(foot, age, 1, 267)

func _damage_readout(age: float) -> void:
	if age < 0.15 or age >= 1.08:
		return
	var alpha := smoothstep(0.20, 0.30, age) * (1.0 - smoothstep(0.72, 1.04, age))
	var pos := target.ground() - Vector2(110, 142.0 * target.zoom() + 30.0 + 32.0 * smoothstep(0.15, 0.71, age))
	var msg := "Tertahan" if _damage == 0 else "−%d" % _damage
	_label(_font, msg, pos, 219, 39 if _damage == 0 else 54, Color(ICE if _damage == 0 else PEARL, alpha))
