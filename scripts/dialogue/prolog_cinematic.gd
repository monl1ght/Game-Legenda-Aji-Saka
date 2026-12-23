extends Control
## Native 2.5D 14-shot anime-grade staging for the Majeti & Medang prologue. All editorial timing is in VO seconds.

signal finished

const Assets := preload("res://scripts/dialogue/prolog_assets.gd")
const ART := Assets.ART
const NARRATION := ART + "narration.ogg"
const SFX_DOOR_CLOSE := Assets.SFX_DOOR_CLOSE
const OPENING_PLATES := Assets.OPENING_PLATES
const DURATION := 57.0
const FRAME := Vector2(1280, 720)
const PlateWindow := preload("res://scripts/dialogue/cinematic_plate_window.gd")
const ACTING := preload("res://scripts/dialogue/prolog_acting.gd")
const LAYER_MOTION_SHADER := preload("res://scripts/shaders/prolog_layer_motion.gdshader")
const GRIP_MOTION_SHADER := preload("res://scripts/shaders/prolog_grip_motion.gdshader")
const DOF_SHADER := preload("res://scripts/shaders/prolog_dof.gdshader")
const LIGHT_FX_SHADER := preload("res://scripts/shaders/prolog_light_fx.gdshader")
const GRADE_SHADER := preload("res://scripts/shaders/prolog_grade.gdshader")

# 14 Shot Sinematik diselaraskan tepat ke jeda kata words.json (0.00 -> 57.00s):
# 0: Coast Wide (0.00) | 1: Aji Hero Medium (2.55) | 2: Banyan Trio (6.90) | 3: Offer Two-Shot (11.49)
# 4: Close-Up Contact (14.82) | 5: Close-Up Release (17.22) | 6: Close-Up Dora Vow (19.28)
# 7: Wide Dora Vigil Day->Sunset (25.37) | 8: Medang Sawah Walk (31.86) | 9: Medang Door Closes (37.60)
# 10: Palace Gate Pillar Dolly (41.43) | 11: Prabu Low-Angle Reveal (46.90)
# 12: Desa Threshold Silence (49.50) | 13: Aji Final Resolute Step (53.55)
const CUTS := [
	0.0, 2.55, 6.90, 11.49, 14.82, 17.22, 19.28,
	25.37, 31.86, 37.60, 41.43, 46.90, 49.50, 53.55, DURATION
]

const BACKGROUNDS := [
	"majeti_coast", "majeti_coast", "banyan_day", "banyan_day",
	"banyan_day", "banyan_day", "banyan_day", "banyan_day",
	"acting/sawah_ground", "medang_village", "palace_gate", "palace_throne_dark",
	"acting/desa_ground_closed", "acting/desa_ground_closed",
]

# Full-body wide plates: [plate, floor_point_720p, height_px, max_width_px, shader_motion]
const ACTORS := {
	2: ["arrival_group", Vector2(663, 553), 326.0, 645.0, 2],
	3: ["keris_before", Vector2(655, 556), 375.0, 700.0, 3],
	7: ["dora_vigil", Vector2(643, 539), 306.0, 300.0, 5],
}

# Smooth camera travel offsets across each shot
const CAMERA_TRAVEL := [
	Vector2(26, 2), Vector2(12, -4), Vector2(-22, 0), Vector2(-10, 0),
	Vector2(18, -2), Vector2(8, 0), Vector2(-10, -4), Vector2(-12, 0),
	Vector2(-32, 4), Vector2(-16, 2), Vector2(0, 6), Vector2(0, -10),
	Vector2(-8, 1), Vector2(-16, -2),
]

# Dissolves only across distinct location shifts; cuts inside the same scene (3, 4, 5, 6, 11, 13) stay sharp!
const DISSOLVES := {
	1: 0.44, 2: 0.56,
	7: 0.58, 8: 0.74, 9: 0.54, 10: 0.60, 12: 0.64,
}

# Subtitle frase demi frase dari words.json (maks <= 2 baris, aman dari wajah/tangan/tombol skip)
const SUBTITLES := [
	[0.05, 3.92, "Alkisah, seorang pengelana cakap bernama Aji Saka,"],
	[4.12, 6.84, "datang dari tanah Hindustan menuju Jawa,"],
	[6.94, 11.30, "ditemani dua abdi setianya: Dora dan Sembada."],
	[11.48, 16.74, "Di Pulau Majeti yang tenang, Aji Saka\nmenitipkan keris pusakanya kepada Dora"],
	[16.74, 18.92, "dengan satu amanat mutlak:"],
	[19.26, 22.18, "jangan pernah menyerahkannya kepada siapa pun,"],
	[22.18, 24.90, "hingga ia sendiri yang datang mengambilnya."],
	[25.38, 28.04, "Dora pun tinggal seorang diri,"],
	[28.10, 31.78, "setia menjaga janji itu siang dan malam."],
	[31.90, 37.10, "Sementara itu, Aji Saka dan Sembada\nmelangkah menuju Medang Kamulan,"],
	[37.56, 40.95, "negeri subur yang ternyata tercekam teror."],
	[41.44, 46.76, "Di balik gerbang istananya\nberkuasa seorang raja lalim pemakan manusia:"],
	[46.90, 48.94, "Prabu Dewata Cengkar."],
	[49.52, 53.30, "Di negeri yang tenggelam dalam ketakutan inilah..."],
	[53.56, 55.85, "kisah Aji Saka dimulai."],
]

class StageRig extends Node2D:
	var owner_cinematic: Control
	var bg_xform: Node2D
	var bg_sprite: Sprite2D
	var bg_sunset_sprite: Sprite2D
	var bg_overlay: Node2D
	var shadow_layer: Node2D
	var actors_xform: Node2D
	var walker_sembada: Sprite2D
	var walker_aji: Sprite2D
	var actor_hero: Sprite2D
	var grip_rect: Sprite2D
	var fg_xform: Node2D
	var fg_left: Sprite2D
	var fg_right: Sprite2D
	var fg_fx_layer: Node2D

	var bg_dof_mat: ShaderMaterial
	var bg_sunset_mat: ShaderMaterial
	var bg_light_rect: ColorRect
	var bg_light_mat: ShaderMaterial
	var fg_dof_mat: ShaderMaterial
	var fg_light_rect: ColorRect
	var fg_light_mat: ShaderMaterial
	var hero_mat: ShaderMaterial
	var sembada_mat: ShaderMaterial
	var aji_mat: ShaderMaterial
	var grip_mat: ShaderMaterial

	var cur_shot := 0
	var cur_t := 0.0
	var cur_progress := 0.0
	var cur_camera := Transform2D.IDENTITY
	var cur_bg_camera := Transform2D.IDENTITY
	var cur_tone := Color.WHITE
	var cur_dusk := 0.0
	var cur_night := 0.0
	var cur_stage := Rect2(Vector2.ZERO, FRAME)
	var _param_cache: Dictionary = {}
	var _bg_ov_active := true
	var _shadow_active := true

	func _sp(mat: ShaderMaterial, key: String, val: Variant) -> void:
		var mid := mat.get_instance_id()
		var mc: Dictionary
		if _param_cache.has(mid):
			mc = _param_cache[mid]
		else:
			mc = {}
			_param_cache[mid] = mc
		if mc.has(key):
			var prev = mc[key]
			if typeof(prev) == typeof(val) and prev == val:
				return
		mc[key] = val
		mat.set_shader_parameter(key, val)

	func _init(cinematic: Control) -> void:
		owner_cinematic = cinematic
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

		bg_xform = Node2D.new()
		add_child(bg_xform)

		bg_dof_mat = ShaderMaterial.new()
		bg_dof_mat.shader = DOF_SHADER
		bg_dof_mat.set_shader_parameter("premul_alpha", 0)
		bg_sprite = _make_sprite(bg_dof_mat)
		bg_xform.add_child(bg_sprite)

		bg_sunset_mat = ShaderMaterial.new()
		bg_sunset_mat.shader = DOF_SHADER
		bg_sunset_mat.set_shader_parameter("premul_alpha", 0)
		bg_sunset_sprite = _make_sprite(bg_sunset_mat)
		bg_xform.add_child(bg_sunset_sprite)

		bg_overlay = Node2D.new()
		bg_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		bg_overlay.draw.connect(_draw_bg_overlay)
		bg_xform.add_child(bg_overlay)

		bg_light_mat = ShaderMaterial.new()
		bg_light_mat.shader = LIGHT_FX_SHADER
		bg_light_rect = _make_fx_rect(bg_light_mat, FRAME)
		bg_xform.add_child(bg_light_rect)

		shadow_layer = Node2D.new()
		shadow_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		shadow_layer.draw.connect(_draw_shadows)
		add_child(shadow_layer)

		actors_xform = Node2D.new()
		add_child(actors_xform)

		sembada_mat = ShaderMaterial.new()
		sembada_mat.shader = LAYER_MOTION_SHADER
		walker_sembada = _make_sprite(sembada_mat)
		actors_xform.add_child(walker_sembada)

		aji_mat = ShaderMaterial.new()
		aji_mat.shader = LAYER_MOTION_SHADER
		walker_aji = _make_sprite(aji_mat)
		actors_xform.add_child(walker_aji)

		hero_mat = ShaderMaterial.new()
		hero_mat.shader = LAYER_MOTION_SHADER
		actor_hero = _make_sprite(hero_mat)
		actors_xform.add_child(actor_hero)

		grip_mat = ShaderMaterial.new()
		grip_mat.shader = GRIP_MOTION_SHADER
		grip_rect = _make_sprite(grip_mat)
		actors_xform.add_child(grip_rect)

		fg_xform = Node2D.new()
		add_child(fg_xform)

		fg_dof_mat = ShaderMaterial.new()
		fg_dof_mat.shader = DOF_SHADER
		fg_dof_mat.set_shader_parameter("premul_alpha", 1)
		fg_left = _make_sprite(fg_dof_mat)
		fg_right = _make_sprite(fg_dof_mat)
		fg_xform.add_child(fg_left)
		fg_xform.add_child(fg_right)

		fg_light_mat = ShaderMaterial.new()
		fg_light_mat.shader = LIGHT_FX_SHADER
		fg_light_rect = _make_fx_rect(fg_light_mat, FRAME)
		add_child(fg_light_rect)

		fg_fx_layer = Node2D.new()
		fg_fx_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		fg_fx_layer.draw.connect(_draw_fg_fx)
		add_child(fg_fx_layer)

	func _make_fx_rect(mat: ShaderMaterial, sz: Vector2) -> ColorRect:
		var r := ColorRect.new()
		r.size = sz
		r.color = Color.WHITE
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.material = mat
		return r

	func _make_sprite(mat: ShaderMaterial) -> Sprite2D:
		var s := Sprite2D.new()
		s.centered = false
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.material = mat
		s.visible = false
		return s

	func _place_sprite(s: Sprite2D, tex: Texture2D, pos: Vector2, extent: Vector2, col: Color) -> void:
		s.texture = tex
		s.position = pos
		s.scale = extent / tex.get_size()
		s.modulate = col
		s.visible = true

	func render_shot(shot: int, t: float) -> void:
		cur_shot = shot
		cur_t = t
		cur_progress = smoothstep(CUTS[shot], CUTS[shot + 1], t)
		cur_camera = owner_cinematic._camera_for_shot(shot, t)
		cur_bg_camera = cur_camera
		if shot == 1:
			# Lanjutkan zoom latar pantai dari akhir Shot 0 (1.105 -> 1.145) agar kamera tidak pernah loncat!
			var bg_z := lerpf(1.105, 1.145, cur_progress)
			var bg_shift := Vector2(lerpf(13.0, 2.0, cur_progress), lerpf(1.0, -3.0, cur_progress))
			cur_bg_camera = Transform2D(Vector2(bg_z, 0.0), Vector2(0.0, bg_z), FRAME * 0.5 * (1.0 - bg_z) + bg_shift)
		elif shot in [4, 5, 6]:
			var bg_zoom := 1.18 if shot in [4, 5] else 1.14
			var step_delta: Vector2 = CAMERA_TRAVEL[shot]
			var bg_off := FRAME * 0.5 * (1.0 - bg_zoom) + step_delta * (cur_progress - 0.5) * 0.45
			cur_bg_camera = Transform2D(Vector2(bg_zoom, 0.0), Vector2(0.0, bg_zoom), bg_off)

		cur_tone = Color.WHITE
		cur_dusk = 0.0
		cur_night = 0.0
		if shot == 7:
			cur_dusk = smoothstep(25.90, 29.75, t)
			cur_night = smoothstep(29.25, 31.65, t)
		elif shot == 9:
			var terror := smoothstep(38.75, 41.15, t)
			cur_tone = Color("f6e4d0").lerp(Color("666e8d"), terror)
		elif shot in [4, 5, 6]:
			cur_tone = Color(0.68, 0.63, 0.56)
		elif shot == 1:
			cur_tone = Color(0.86, 0.85, 0.83)
		elif shot == 10:
			cur_tone = Color("ebd5c3").lerp(Color("9d776f"), smoothstep(41.43, 46.80, t))
		elif shot == 12:
			cur_tone = Color("6c7592")
		elif shot == 13:
			var dawn_t := smoothstep(53.60, 55.65, t)
			cur_tone = Color("6c7592").lerp(Color(0.98, 0.92, 0.84), dawn_t)

		var bg_id: String = BACKGROUNDS[shot]
		if shot == 9 and t >= 39.20:
			bg_id = "medang_village_closed"
		var bg_tex: Texture2D = owner_cinematic._get_tex(bg_id)
		var sz_bg := bg_tex.get_size() * maxf(FRAME.x / bg_tex.get_width(), FRAME.y / bg_tex.get_height())
		cur_stage = Rect2((FRAME - sz_bg) * 0.5, sz_bg)

		bg_xform.position = cur_bg_camera.origin
		bg_xform.scale = Vector2(cur_bg_camera.x.x, cur_bg_camera.y.y)
		_place_sprite(bg_sprite, bg_tex, cur_stage.position, cur_stage.size, cur_tone)
		bg_light_rect.position = cur_stage.position
		bg_light_rect.size = cur_stage.size

		if shot == 7:
			var sun_tex: Texture2D = owner_cinematic._get_tex("banyan_sunset")
			_place_sprite(bg_sunset_sprite, sun_tex, cur_stage.position, cur_stage.size, Color(1.0, 1.0, 1.0, cur_dusk))
		else:
			bg_sunset_sprite.visible = false

		actors_xform.position = cur_camera.origin
		actors_xform.scale = Vector2(cur_camera.x.x, cur_camera.y.y)

		walker_sembada.visible = false
		walker_aji.visible = false
		actor_hero.visible = false
		grip_rect.visible = false

		_apply_optical_dof(shot, cur_progress, t)
		_apply_shot_lighting(shot, cur_progress, t)

		var local_time := maxf(0.0, t - CUTS[shot])
		if shot == 1:
			_setup_hero_portrait("aji_portrait", "aji_portrait_blink", Vector2(735.0, 745.0), 665.0,
				Color(0.99, 0.96, 0.90), 1, t, cur_progress, _blink_pulse(t, [3.85, 5.75]))
		elif ACTING.MARKS.has(shot):
			owner_cinematic._acting.apply_actors(
				walker_sembada, sembada_mat, walker_aji, aji_mat,
				shot, local_time, cur_stage, t
			)
		elif ACTORS.has(shot):
			var info: Array = ACTORS[shot]
			var tex: Texture2D = owner_cinematic._get_tex(info[0])
			var floor_pt: Vector2 = info[1]
			var factor := minf(float(info[2]) / tex.get_height(), float(info[3]) / tex.get_width())
			var extent := tex.get_size() * factor
			var actor_tint := Color(0.99, 0.95, 0.88)
			if shot == 7:
				var sunset_tint := Color(0.95, 0.84, 0.80)
				var night_tint := Color(0.58, 0.62, 0.82)
				actor_tint = actor_tint.lerp(sunset_tint, cur_dusk).lerp(night_tint, cur_night)
			_place_sprite(actor_hero, tex, floor_pt - Vector2(extent.x * 0.5, extent.y), extent, actor_tint)
			_sp(hero_mat, "motion", int(info[4]))
			_sp(hero_mat, "time_in_shot", t)
			_sp(hero_mat, "blink", 0.0)
			_sp(hero_mat, "travel", cur_dusk if shot == 7 else cur_progress)
		elif shot == 4 or shot == 5:
			var plate_id := "handoff_contact" if shot == 4 else "handoff_release"
			var hc: Texture2D = owner_cinematic._get_tex(plate_id)
			var h_sz := hc.get_size() * maxf(FRAME.x / hc.get_width(), FRAME.y / hc.get_height())
			_place_sprite(grip_rect, hc, (FRAME - h_sz) * 0.5, h_sz, Color.WHITE)
			_sp(grip_mat, "time_in_shot", t)
			_sp(grip_mat, "grip", smoothstep(15.20, 16.55, t) if shot == 4 else 0.0)
			_sp(grip_mat, "release_t", smoothstep(17.25, 18.60, t) if shot == 5 else 0.0)
		elif shot == 6:
			_setup_hero_portrait("dora_reaction", "dora_reaction_blink", Vector2(648.0, 750.0), 705.0,
				Color(1.0, 0.96, 0.89), 4, t, cur_progress, _blink_pulse(t, [20.15, 23.30]))
		elif shot == 11:
			var flicker := 0.95 + 0.05 * sin(t * 3.1) + 0.025 * cos(t * 7.3)
			_sp(hero_mat, "motion", 6)
			_sp(hero_mat, "time_in_shot", t)
			_sp(hero_mat, "blink", 0.0)
			_sp(hero_mat, "flicker", flicker)
			if t < 47.46:
				var p1: Texture2D = owner_cinematic._get_tex("prabu_1")
				var sc1 := 253.0 / p1.get_height()
				var sz1 := p1.get_size() * sc1
				_place_sprite(actor_hero, p1, Vector2(637.0, 495.0) - Vector2(sz1.x * 0.5, sz1.y), sz1, Color(0.84, 0.66, 0.54) * flicker)
			else:
				var reveal := smoothstep(47.46, 48.20, t)
				var p2: Texture2D = owner_cinematic._get_tex("prabu_2")
				var sc2 := 625.0 / p2.get_height()
				var sz2 := p2.get_size() * sc2
				var rise := (1.0 - reveal) * 18.0
				_place_sprite(actor_hero, p2, Vector2(654.0, 742.0 + rise) - Vector2(sz2.x * 0.5, sz2.y), sz2, Color(0.66, 0.50, 0.46).lerp(Color(1.0, 0.91, 0.82), reveal) * flicker)

		var bg_ov_needed := (cur_shot == 7 and cur_t > 29.25) or (cur_shot == 9 and cur_t >= 38.45 and cur_t < 39.22)
		if cur_shot == 9 and cur_t >= 38.45 and cur_t < 39.22:
			for door: String in ["acting/desa_door_left", "acting/desa_door_right", "acting/desa_door_fg"]:
				owner_cinematic._get_tex(door)
		if bg_ov_needed or _bg_ov_active:
			bg_overlay.queue_redraw()
			_bg_ov_active = bg_ov_needed
		var sh_needed := ACTING.MARKS.has(cur_shot) or ACTORS.has(cur_shot)
		if sh_needed or _shadow_active:
			shadow_layer.queue_redraw()
			_shadow_active = sh_needed
		fg_fx_layer.queue_redraw()

	func release_plates(all: bool) -> void:
		for sprite: Sprite2D in [bg_sprite, bg_sunset_sprite, walker_sembada, walker_aji, actor_hero, grip_rect, fg_left, fg_right]:
			if all or not sprite.visible:
				sprite.texture = null
		if all or not actor_hero.visible or cur_shot not in [1, 6]:
			_sp(hero_mat, "aux_pose", null)

	func _apply_optical_dof(shot: int, progress: float, t: float) -> void:
		var blur_px := 0.0
		var depth_mode := 0
		var focus_uv := Vector2(0.50, 0.50)
		var focus_radius := 0.30
		var dim_factor := 1.0
		var vignette_amt := 0.14
		var aerial_wash := 0.0
		var haze_color := Vector3(0.80, 0.74, 0.62)
		var fg_blur := 0.0

		match shot:
			0:
				# Teluk Majeti wide: batu/pohon pantai depan buram lembut, teluk tengah jelas, puncak gunung jauh lembut
				blur_px = 2.4
				depth_mode = 1
				focus_uv = Vector2(0.58, 0.62)
				vignette_amt = 0.16
				aerial_wash = 0.05
				haze_color = Vector3(0.92, 0.80, 0.66)
				fg_blur = 5.4
			1:
				# Aji Hero Medium + Rack Focus: latar laut meluruh jadi bokeh potret agar mata Aji dominan
				blur_px = lerpf(4.8, 6.2, progress)
				focus_uv = Vector2(0.58, 0.36)
				focus_radius = 0.26
				dim_factor = 0.88
				vignette_amt = 0.22
				aerial_wash = 0.10
				haze_color = Vector3(0.86, 0.76, 0.62)
				fg_blur = 6.6
			2:
				# Banyan Trio: sulur depan ber-bokeh, batang beringin meredup tipis agar tiga tokoh menonjol
				blur_px = 2.8
				focus_uv = Vector2(0.52, 0.56)
				dim_factor = 0.91
				vignette_amt = 0.18
				aerial_wash = 0.06
				haze_color = Vector3(0.76, 0.72, 0.54)
				fg_blur = 6.2
			3:
				# Offer Two-Shot + Rack Focus perlahan mengetat ke arah keris di antara Aji dan Dora
				blur_px = lerpf(2.6, 4.2, progress)
				focus_uv = Vector2(0.50, 0.54)
				dim_factor = lerpf(0.90, 0.85, progress)
				vignette_amt = 0.20
				aerial_wash = 0.08
				haze_color = Vector3(0.76, 0.72, 0.54)
				fg_blur = 6.4
			4:
				# Macro Keris Contact f/1.4: bokeh krimi pada beringin agar ukiran keris & jari mencolok tajam
				blur_px = 7.4
				focus_uv = Vector2(0.48, 0.52)
				focus_radius = 0.28
				dim_factor = 0.82
				vignette_amt = 0.26
				aerial_wash = 0.12
				haze_color = Vector3(0.74, 0.66, 0.50)
			5:
				# Macro Keris Release f/1.4: keris & telapak Aji bebas saingan latar
				blur_px = 7.8
				focus_uv = Vector2(0.50, 0.52)
				focus_radius = 0.28
				dim_factor = 0.81
				vignette_amt = 0.28
				aerial_wash = 0.12
				haze_color = Vector3(0.74, 0.66, 0.50)
			6:
				# Close-up Sumpah Dora f/1.8: fokus mutlak ke tatapan Dora & genggaman keris
				blur_px = lerpf(5.6, 6.8, progress)
				focus_uv = Vector2(0.49, 0.36)
				focus_radius = 0.26
				dim_factor = 0.85
				vignette_amt = 0.26
				aerial_wash = 0.11
				haze_color = Vector3(0.78, 0.70, 0.54)
			7:
				# Vigil Siang->Senja->Malam: Dora terkunci tajam di tengah sulur depan buram & senja mendalam
				blur_px = lerpf(2.8, 3.6, cur_dusk)
				focus_uv = Vector2(0.50, 0.54)
				dim_factor = lerpf(0.91, 0.85, cur_dusk)
				vignette_amt = lerpf(0.18, 0.30, cur_dusk)
				aerial_wash = 0.07
				haze_color = Vector3(0.56, 0.42, 0.48)
				fg_blur = 6.2
			8:
				# Medang Sawah: jalan di bawah langkah kaki tetap tajam, pegunungan jauh & sudut depan melunak
				blur_px = 2.8
				depth_mode = 1
				focus_uv = Vector2(0.62, 0.65)
				vignette_amt = 0.16
				aerial_wash = 0.05
				haze_color = Vector3(0.92, 0.82, 0.64)
			9:
				# Desa Pintu Menutup: fokus radial mengarah ke daun pintu jati di kanan (0.83, 0.54)
				blur_px = 2.8
				depth_mode = 2
				focus_uv = Vector2(0.82, 0.54)
				focus_radius = 0.25
				vignette_amt = 0.26
				dim_factor = 0.90
				haze_color = Vector3(0.42, 0.44, 0.56)
			10:
				# Gerbang Istana Dolly: pilar depan ber-bokeh kuat menuntun pandangan lurus ke dalam gerbang
				blur_px = 2.6
				depth_mode = 1
				focus_uv = Vector2(0.50, 0.58)
				vignette_amt = 0.26
				dim_factor = 0.92
				aerial_wash = 0.06
				haze_color = Vector3(0.45, 0.30, 0.28)
				fg_blur = 7.4
			11:
				var beat_b := t >= 47.46
				var reveal := smoothstep(47.46, 48.20, t) if beat_b else 0.0
				blur_px = lerpf(5.0, 6.2, reveal) if beat_b else 3.2
				focus_uv = Vector2(0.51, 0.36) if beat_b else Vector2(0.50, 0.42)
				focus_radius = 0.25
				dim_factor = 0.78 if beat_b else 0.86
				vignette_amt = 0.36 if beat_b else 0.30
				aerial_wash = 0.12 if beat_b else 0.06
				haze_color = Vector3(0.28, 0.14, 0.11)
			12:
				# Ambang Desa Sunyi: fokus ke Sembada, Aji, dan jalan batu menuju pendopo
				blur_px = 2.4
				depth_mode = 2
				focus_uv = Vector2(0.46, 0.64)
				focus_radius = 0.32
				dim_factor = 0.92
				vignette_amt = 0.24
				haze_color = Vector3(0.32, 0.34, 0.44)
			13:
				# Langkah Aji Menuju Fajar: fokus mengencang halus ke Aji & cahaya fajar pendopo
				blur_px = lerpf(2.8, 4.2, progress)
				depth_mode = 2
				focus_uv = Vector2(0.44, 0.56)
				focus_radius = lerpf(0.32, 0.24, progress)
				dim_factor = 0.92
				vignette_amt = lerpf(0.24, 0.32, progress)
				haze_color = Vector3(0.55, 0.44, 0.34)

		var dof_mats: Array = [bg_dof_mat, bg_sunset_mat] if bg_sunset_sprite.visible else [bg_dof_mat]
		var c_pow := 1.04 if shot in [10, 11] else 1.01
		var sh_lift := 0.06 if shot in [0, 1, 2, 3, 8] else 0.02
		var sh_col := Color(0.10, 0.12, 0.16) if shot in [0, 1, 2, 3] else Color(0.08, 0.07, 0.12)
		for m: ShaderMaterial in dof_mats:
			_sp(m, "blur_px", blur_px)
			_sp(m, "depth_mode", depth_mode)
			_sp(m, "focus_uv", focus_uv)
			_sp(m, "focus_radius", focus_radius)
			_sp(m, "dim_factor", dim_factor)
			_sp(m, "vignette_amt", vignette_amt)
			_sp(m, "aerial_wash", aerial_wash)
			_sp(m, "haze_color", haze_color)
			_sp(m, "contrast_pow", c_pow)
			_sp(m, "shadow_lift", sh_lift)
			_sp(m, "shadow_color", sh_col)

		_setup_fg_planes(shot, progress, fg_blur)

	func _apply_shot_lighting(shot: int, _progress: float, t: float) -> void:
		var grade_tint := Color(1.0, 1.0, 1.0)
		var grade_strength := 0.0
		var shadow_tint := Color(0.09, 0.10, 0.14)
		var shadow_lift := 0.05
		var contrast_pow := 1.03
		var rim_color := Color(1.0, 0.86, 0.56)
		var rim_dir := Vector2(-0.85, -0.52)
		var rim_strength := 0.0
		var rim_width := 2.6
		var rim_wrap := 0.0
		var dual_rim := 0.0
		var bounce_col := Color(0.45, 0.42, 0.28)
		var bounce_strength := 0.0

		var bg_ray_s := 0.0
		var bg_ray_o := Vector2(0.18, -0.05)
		var bg_ray_col := Color(1.0, 0.90, 0.66)
		var bg_ray_fmin := 0.35
		var bg_ray_fmax := 1.75
		var bg_ray_fall := 1.35
		var bg_hor_s := 0.0
		var bg_hor_c := Vector2(0.50, 0.45)
		var bg_hor_sc := Vector2(1.2, 2.0)
		var bg_hor_col := Color(1.0, 0.72, 0.34)
		var bg_torch_s := 0.0
		var bg_torch_a := Vector2(0.274, 0.622)
		var bg_torch_b := Vector2(0.727, 0.622)
		var bg_torch_col := Color(1.0, 0.56, 0.18)
		var bg_torch_dec := 4.6

		var fg_ray_s := 0.0
		var fg_ray_o := Vector2(0.20, -0.05)
		var fg_ray_col := Color(1.0, 0.88, 0.60)
		var fg_ray_fmin := 0.45
		var fg_ray_fmax := 1.85
		var fg_hor_s := 0.0
		var fg_hor_c := Vector2(0.20, 0.35)
		var fg_hor_col := Color(1.0, 0.78, 0.42)

		match shot:
			0:
				bg_ray_o = Vector2(0.12, -0.04)
				bg_ray_fmin = 0.22
				bg_ray_fmax = 1.48
				bg_ray_col = Color(1.0, 0.86, 0.56)
				bg_ray_s = 0.14
				bg_hor_c = Vector2(0.16, 0.32)
				bg_hor_sc = Vector2(1.0, 1.7)
				bg_hor_col = Color(1.0, 0.76, 0.40)
				bg_hor_s = 0.22
			1:
				grade_tint = Color(0.98, 0.94, 0.87)
				grade_strength = 0.36
				contrast_pow = 1.05
				shadow_tint = Color(0.10, 0.12, 0.17)
				shadow_lift = 0.06
				rim_dir = Vector2(-0.90, -0.44)
				rim_color = Color(1.0, 0.82, 0.48)
				rim_strength = 0.44
				rim_width = 3.0
				rim_wrap = 0.12
				bounce_col = Color(0.36, 0.42, 0.26)
				bounce_strength = 0.14
				bg_hor_c = Vector2(0.18, 0.34)
				bg_hor_col = Color(1.0, 0.76, 0.40)
				bg_hor_s = 0.20
				fg_hor_c = Vector2(0.16, 0.32)
				fg_hor_col = Color(1.0, 0.80, 0.44)
				fg_hor_s = 0.13
			2, 3:
				grade_tint = Color(0.95, 0.96, 0.88)
				grade_strength = 0.32
				contrast_pow = 1.04
				shadow_tint = Color(0.10, 0.13, 0.10)
				shadow_lift = 0.07
				rim_dir = Vector2(-0.88, -0.48)
				rim_color = Color(1.0, 0.90, 0.62)
				rim_strength = 0.30
				rim_width = 2.6
				rim_wrap = 0.09
				bounce_col = Color(0.46, 0.48, 0.24)
				bounce_strength = 0.22
				bg_ray_o = Vector2(0.24, -0.08)
				bg_ray_fmin = 0.92
				bg_ray_fmax = 2.25
				bg_ray_col = Color(1.0, 0.92, 0.68)
				bg_ray_s = 0.17
				fg_ray_o = Vector2(0.22, -0.06)
				fg_ray_fmin = 0.95
				fg_ray_fmax = 2.15
				fg_ray_s = 0.08
			4, 5:
				grip_mat.set_shader_parameter("grade_tint", Color(0.99, 0.96, 0.89))
				grip_mat.set_shader_parameter("grade_strength", 0.28)
				grip_mat.set_shader_parameter("contrast_pow", 1.05)
				grip_mat.set_shader_parameter("glint_strength", 0.42)
				fg_ray_o = Vector2(0.22, -0.05)
				fg_ray_fmin = 0.90
				fg_ray_fmax = 2.20
				fg_ray_s = 0.10
			6:
				grade_tint = Color(0.99, 0.95, 0.88)
				grade_strength = 0.26
				contrast_pow = 1.05
				shadow_tint = Color(0.11, 0.10, 0.09)
				shadow_lift = 0.05
				rim_dir = Vector2(0.86, -0.50)
				rim_color = Color(1.0, 0.84, 0.50)
				rim_strength = 0.36
				rim_width = 3.0
				rim_wrap = 0.10
				bg_hor_c = Vector2(0.18, 0.42)
				bg_hor_s = 0.14
				fg_hor_c = Vector2(0.70, 0.26)
				fg_hor_s = 0.11
			7:
				var dusk := cur_dusk
				var night := cur_night
				var day_col := Color(0.95, 0.96, 0.88)
				var sunset_col := Color(0.72, 0.50, 0.54)
				var night_col := Color(0.42, 0.48, 0.72)
				grade_tint = day_col.lerp(sunset_col, dusk).lerp(night_col, night)
				grade_strength = lerpf(0.30, 0.74, maxf(dusk * 0.85, night))
				contrast_pow = lerpf(1.04, 1.13, night)
				shadow_tint = Color(0.10, 0.12, 0.10).lerp(Color(0.04, 0.05, 0.12), night)
				shadow_lift = lerpf(0.07, 0.04, night)
				rim_dir = Vector2(-0.92, -0.38)
				rim_color = Color(1.0, 0.90, 0.62).lerp(Color(1.0, 0.54, 0.20), dusk).lerp(Color(0.58, 0.76, 1.0), night)
				rim_strength = lerpf(0.28, 0.58, dusk) * (1.0 - night * 0.15)
				rim_width = lerpf(2.6, 3.2, maxf(dusk, night))
				rim_wrap = lerpf(0.08, 0.16, dusk) * (1.0 - night * 0.35)
				bounce_col = Color(0.46, 0.46, 0.24).lerp(Color(0.38, 0.22, 0.18), dusk).lerp(Color(0.12, 0.15, 0.26), night)
				bounce_strength = lerpf(0.20, 0.14, night)
				bg_ray_o = Vector2(0.16, 0.05)
				bg_ray_fmin = 0.45
				bg_ray_fmax = 1.65
				bg_ray_col = Color(1.0, 0.88, 0.62).lerp(Color(1.0, 0.54, 0.24), dusk)
				bg_ray_s = 0.16 * (1.0 - night * 0.85)
				bg_hor_c = Vector2(0.15, 0.42)
				bg_hor_sc = Vector2(1.0, 1.5)
				bg_hor_col = Color(1.0, 0.46, 0.20).lerp(Color(0.32, 0.42, 0.78), night)
				bg_hor_s = lerpf(0.08, 0.36, dusk) * (1.0 - night * 0.55)
			8:
				grade_tint = Color(1.03, 0.97, 0.88)
				grade_strength = 0.26
				contrast_pow = 1.04
				shadow_tint = Color(0.12, 0.10, 0.08)
				rim_dir = Vector2(0.88, -0.46)
				rim_color = Color(1.0, 0.84, 0.46)
				rim_strength = 0.38
				rim_width = 2.8
				rim_wrap = 0.10
				bounce_col = Color(0.56, 0.44, 0.24)
				bounce_strength = 0.18
				bg_hor_c = Vector2(0.88, 0.26)
				bg_hor_sc = Vector2(1.0, 1.6)
				bg_hor_col = Color(1.0, 0.78, 0.38)
				bg_hor_s = 0.32
				bg_ray_o = Vector2(0.88, 0.26)
				bg_ray_fmin = 2.25
				bg_ray_fmax = 3.12
				bg_ray_col = Color(1.0, 0.86, 0.48)
				bg_ray_s = 0.17
				fg_ray_o = Vector2(0.88, 0.26)
				fg_ray_fmin = 2.30
				fg_ray_fmax = 3.05
				fg_ray_col = Color(1.0, 0.86, 0.48)
				fg_ray_s = 0.09
			9:
				var terror := smoothstep(38.75, 41.15, t)
				bg_torch_a = Vector2(0.17, 0.60)
				bg_torch_b = Vector2(0.48, 0.68)
				bg_torch_col = Color(1.0, 0.58, 0.20)
				bg_torch_dec = 5.4
				bg_torch_s = lerpf(0.24, 0.52, terror)
			10:
				bg_torch_a = Vector2(0.398, 0.604)
				bg_torch_b = Vector2(0.575, 0.604)
				bg_torch_col = Color(1.0, 0.54, 0.18)
				bg_torch_dec = 7.2
				bg_torch_s = 0.36
				bg_hor_c = Vector2(0.50, 0.58)
				bg_hor_col = Color(0.95, 0.38, 0.15)
				bg_hor_s = 0.10
			11:
				var beat_b := t >= 47.46
				var reveal := smoothstep(47.46, 48.20, t) if beat_b else 0.0
				grade_tint = Color(0.84, 0.66, 0.58).lerp(Color(1.0, 0.88, 0.78), reveal) if beat_b else Color(0.84, 0.64, 0.54)
				grade_strength = 0.48 if beat_b else 0.52
				contrast_pow = 1.09
				shadow_tint = Color(0.14, 0.05, 0.04)
				shadow_lift = 0.04
				dual_rim = 1.0
				rim_dir = Vector2(0.92, -0.36)
				rim_color = Color(1.0, 0.56, 0.18)
				rim_strength = lerpf(0.52, 0.82, reveal) if beat_b else 0.64
				rim_width = 3.6 if beat_b else 3.0
				rim_wrap = 0.16 if beat_b else 0.12
				bounce_col = Color(0.82, 0.36, 0.14)
				bounce_strength = 0.20
				bg_torch_a = Vector2(0.148, 0.778) if beat_b else Vector2(0.274, 0.622)
				bg_torch_b = Vector2(0.852, 0.778) if beat_b else Vector2(0.727, 0.622)
				bg_torch_col = Color(1.0, 0.50, 0.16)
				bg_torch_dec = 4.2 if beat_b else 5.4
				bg_torch_s = 0.56 if beat_b else 0.46
				bg_hor_c = Vector2(0.50, 0.52)
				bg_hor_col = Color(0.88, 0.24, 0.10)
				bg_hor_s = (0.18 * reveal) if beat_b else 0.13
			12:
				grade_tint = Color(0.66, 0.72, 0.90)
				grade_strength = 0.64
				contrast_pow = 1.10
				shadow_tint = Color(0.04, 0.05, 0.12)
				shadow_lift = 0.08
				rim_dir = Vector2(-0.85, -0.50)
				rim_color = Color(0.95, 0.64, 0.28)
				rim_strength = 0.34
				rim_width = 2.6
				bounce_col = Color(0.24, 0.26, 0.36)
				bounce_strength = 0.14
				bg_torch_a = Vector2(0.17, 0.60)
				bg_torch_b = Vector2(0.48, 0.68)
				bg_torch_col = Color(1.0, 0.58, 0.20)
				bg_torch_dec = 5.4
				bg_torch_s = 0.44
			13:
				var dawn := smoothstep(53.60, 55.65, t)
				grade_tint = Color(0.66, 0.72, 0.90).lerp(Color(1.02, 0.93, 0.78), dawn)
				grade_strength = lerpf(0.64, 0.38, dawn)
				contrast_pow = lerpf(1.10, 1.05, dawn)
				shadow_tint = Color(0.04, 0.05, 0.12).lerp(Color(0.14, 0.10, 0.06), dawn)
				shadow_lift = 0.07
				rim_dir = Vector2(-0.55, -0.84)
				rim_color = Color(0.95, 0.64, 0.28).lerp(Color(1.0, 0.84, 0.42), dawn)
				rim_strength = lerpf(0.34, 0.78, dawn)
				rim_width = lerpf(2.6, 3.4, dawn)
				rim_wrap = 0.16 * dawn
				bounce_col = Color(0.24, 0.26, 0.36).lerp(Color(0.58, 0.42, 0.22), dawn)
				bounce_strength = 0.16
				bg_torch_a = Vector2(0.17, 0.60)
				bg_torch_b = Vector2(0.48, 0.68)
				bg_torch_col = Color(1.0, 0.58, 0.20)
				bg_torch_dec = 5.4
				bg_torch_s = lerpf(0.44, 0.32, dawn)
				bg_hor_c = Vector2(0.39, 0.42)
				bg_hor_sc = Vector2(0.95, 1.75)
				bg_hor_col = Color(1.0, 0.78, 0.38)
				bg_hor_s = 0.34 * dawn
				bg_ray_o = Vector2(0.39, 0.34)
				bg_ray_fmin = 0.60
				bg_ray_fmax = 2.35
				bg_ray_fall = 1.25
				bg_ray_col = Color(1.0, 0.86, 0.50)
				bg_ray_s = 0.21 * dawn
				fg_hor_c = Vector2(0.39, 0.42)
				fg_hor_col = Color(1.0, 0.82, 0.46)
				fg_hor_s = 0.10 * dawn
				fg_ray_o = Vector2(0.39, 0.32)
				fg_ray_fmin = 0.70
				fg_ray_fmax = 2.25
				fg_ray_col = Color(1.0, 0.86, 0.50)
				fg_ray_s = 0.08 * dawn

		var actor_mats: Array = []
		if shot in [1, 2, 3, 6, 7, 11]:
			actor_mats.append(hero_mat)
		if ACTING.MARKS.has(shot):
			actor_mats.append(sembada_mat)
			actor_mats.append(aji_mat)
		for m: ShaderMaterial in actor_mats:
			_sp(m, "grade_tint", grade_tint)
			_sp(m, "grade_strength", grade_strength)
			_sp(m, "shadow_tint", shadow_tint)
			_sp(m, "shadow_lift", shadow_lift)
			_sp(m, "contrast_pow", contrast_pow)
			_sp(m, "rim_color", rim_color)
			_sp(m, "rim_dir", rim_dir)
			_sp(m, "rim_strength", rim_strength)
			_sp(m, "rim_width", rim_width)
			_sp(m, "rim_wrap", rim_wrap)
			_sp(m, "dual_rim", dual_rim)
			_sp(m, "bounce_col", bounce_col)
			_sp(m, "bounce_strength", bounce_strength)

		bg_light_rect.visible = (bg_ray_s > 0.001 or bg_hor_s > 0.001 or bg_torch_s > 0.001)
		if bg_light_rect.visible:
			_sp(bg_light_mat, "clock_s", t)
			_sp(bg_light_mat, "ray_color", bg_ray_col)
			_sp(bg_light_mat, "ray_strength", bg_ray_s)
			_sp(bg_light_mat, "ray_origin", bg_ray_o)
			_sp(bg_light_mat, "ray_fan_min", bg_ray_fmin)
			_sp(bg_light_mat, "ray_fan_max", bg_ray_fmax)
			_sp(bg_light_mat, "ray_falloff", bg_ray_fall)
			_sp(bg_light_mat, "horizon_color", bg_hor_col)
			_sp(bg_light_mat, "horizon_strength", bg_hor_s)
			_sp(bg_light_mat, "horizon_center", bg_hor_c)
			_sp(bg_light_mat, "horizon_scale", bg_hor_sc)
			_sp(bg_light_mat, "torch_color", bg_torch_col)
			_sp(bg_light_mat, "torch_strength", bg_torch_s)
			_sp(bg_light_mat, "torch_pos_a", bg_torch_a)
			_sp(bg_light_mat, "torch_pos_b", bg_torch_b)
			_sp(bg_light_mat, "torch_decay", bg_torch_dec)

		fg_light_rect.visible = (fg_ray_s > 0.001 or fg_hor_s > 0.001)
		if fg_light_rect.visible:
			_sp(fg_light_mat, "clock_s", t)
			_sp(fg_light_mat, "ray_color", fg_ray_col)
			_sp(fg_light_mat, "ray_strength", fg_ray_s)
			_sp(fg_light_mat, "ray_origin", fg_ray_o)
			_sp(fg_light_mat, "ray_fan_min", fg_ray_fmin)
			_sp(fg_light_mat, "ray_fan_max", fg_ray_fmax)
			_sp(fg_light_mat, "horizon_color", fg_hor_col)
			_sp(fg_light_mat, "horizon_strength", fg_hor_s)
			_sp(fg_light_mat, "horizon_center", fg_hor_c)
			_sp(fg_light_mat, "horizon_scale", Vector2(1.1, 1.8))
			_sp(fg_light_mat, "torch_strength", 0.0)

	func _setup_fg_planes(shot: int, progress: float, fg_blur: float) -> void:
		fg_left.visible = false
		fg_right.visible = false
		if not (shot in [0, 1, 2, 3, 7, 10]):
			return
		var id := "coast_foreground"
		var travel_x := -78.0 if shot == 0 else -42.0
		var zoom_mult := 1.06
		var fg_tint := Color(0.96, 0.93, 0.89)
		var split_sides := false
		if shot in [2, 3, 7]:
			id = "banyan_foreground"
			travel_x = 64.0 if shot == 2 else 36.0
			zoom_mult = 1.12
			fg_tint = Color.WHITE.lerp(Color(0.58, 0.44, 0.52), cur_dusk).lerp(Color(0.32, 0.36, 0.56), cur_night)
			split_sides = true
		elif shot == 10:
			id = "palace_foreground"
			travel_x = -135.0
			zoom_mult = 1.18
			fg_tint = Color(0.78, 0.62, 0.58)
			split_sides = true

		var tex: Texture2D = owner_cinematic._get_tex(id)
		if tex == null:
			return
		fg_xform.position = cur_camera.origin + Vector2(travel_x * (progress - 0.5), 0.0)
		fg_xform.scale = Vector2(cur_camera.x.x * zoom_mult, cur_camera.y.y * zoom_mult)
		_sp(fg_dof_mat, "blur_px", fg_blur)
		_sp(fg_dof_mat, "depth_mode", 0)
		_sp(fg_dof_mat, "dim_factor", 1.0)
		_sp(fg_dof_mat, "vignette_amt", 0.0)
		_sp(fg_dof_mat, "aerial_wash", 0.0)

		if split_sides:
			var h_target := FRAME.y * 1.06
			var w_scaled := tex.get_width() * (h_target / tex.get_height())
			var sz := Vector2(w_scaled, h_target)
			fg_left.flip_h = false
			_place_sprite(fg_left, tex, Vector2(-w_scaled * 0.28, -FRAME.y * 0.03), sz, fg_tint)
			fg_right.flip_h = true
			_place_sprite(fg_right, tex, Vector2(FRAME.x - w_scaled * 0.72, -FRAME.y * 0.03), sz, fg_tint)
		else:
			var sc := FRAME.x * 1.06 / tex.get_width()
			var sz := tex.get_size() * sc
			fg_left.flip_h = false
			_place_sprite(fg_left, tex, Vector2(-FRAME.x * 0.02, FRAME.y - sz.y + 18.0), sz, fg_tint)

	func _setup_hero_portrait(tex_id: String, blink_id: String, bottom_center: Vector2, height_px: float,
			tint: Color, motion_mode: int, t: float, travel_val: float, blink_val: float) -> void:
		var tex: Texture2D = owner_cinematic._get_tex(tex_id)
		var sc := height_px / tex.get_height()
		var sz := tex.get_size() * sc
		_place_sprite(actor_hero, tex, bottom_center - Vector2(sz.x * 0.5, sz.y), sz, tint)
		_sp(hero_mat, "motion", motion_mode)
		_sp(hero_mat, "time_in_shot", t)
		_sp(hero_mat, "travel", travel_val)
		_sp(hero_mat, "blink", blink_val)
		_sp(hero_mat, "aux_pose", owner_cinematic._get_tex(blink_id))

	func _blink_pulse(t: float, centers: Array[float]) -> float:
		var peak := 0.0
		for c: float in centers:
			var dist := absf(t - c)
			if dist < 0.115:
				# Rapid close (~75ms) & smooth open (~115ms)
				var w := 1.0 - smoothstep(0.025, 0.115, dist)
				peak = maxf(peak, w)
		return peak

	func _draw_bg_overlay() -> void:
		if cur_shot == 7:
			var night_fade := smoothstep(29.25, 31.65, cur_t)
			if night_fade > 0.0:
				bg_overlay.draw_rect(cur_stage, Color(0.05, 0.06, 0.16, 0.44 * night_fade))
		if cur_shot == 9 and cur_t >= 38.45 and cur_t < 39.22:
			owner_cinematic._draw_closing_door(bg_overlay, cur_stage, cur_t, cur_tone)

	func _draw_shadows() -> void:
		shadow_layer.draw_set_transform_matrix(cur_camera)
		var local_time := maxf(0.0, cur_t - CUTS[cur_shot])
		if ACTING.MARKS.has(cur_shot):
			owner_cinematic._acting.paint_shadows(shadow_layer, cur_shot, local_time, cur_stage, cur_camera, owner_cinematic._shadow, cur_t)
		elif ACTORS.has(cur_shot):
			var info: Array = ACTORS[cur_shot]
			var tex: Texture2D = owner_cinematic._get_tex(info[0])
			var floor_pt: Vector2 = info[1]
			var factor := minf(float(info[2]) / tex.get_height(), float(info[3]) / tex.get_width())
			var extent := tex.get_size() * factor
			var draw_rect := Rect2(floor_pt - Vector2(extent.x * 0.5, extent.y), extent)
			# Proyeksi bayangan tubuh lembut searah cahaya gapura kiri (+X, sedikit mundur -Y)
			var axis := Vector2(0.74, -0.18)
			var sh_col := Color(0.08, 0.10, 0.08, 0.34)
			if cur_shot == 7:
				axis = Vector2(lerpf(0.74, 1.08, cur_dusk), lerpf(-0.18, -0.13, cur_dusk))
				var sh_a := lerpf(0.34, 0.42, cur_dusk) * (1.0 - cur_night * 0.45)
				sh_col = Color(0.08, 0.09, 0.08, sh_a).lerp(Color(0.05, 0.05, 0.12, sh_a), cur_night)
			var sh_origin := Vector2(floor_pt.x, floor_pt.y - 6.0)
			var proj := Transform2D(Vector2(0.78, 0.0), axis, Vector2.ZERO)
			proj.origin = sh_origin - proj.basis_xform(sh_origin)
			shadow_layer.draw_set_transform_matrix(cur_camera * proj)
			shadow_layer.draw_texture_rect(tex, draw_rect, false, sh_col)
			shadow_layer.draw_set_transform_matrix(cur_camera)

			var left := floor_pt.x - extent.x * 0.5
			var contacts := [0.50] if cur_shot == 7 else [0.24, 0.77]
			if cur_shot == 2:
				contacts = [0.17, 0.51, 0.83]
			for x: float in contacts:
				var sw := clampf(extent.x / float(contacts.size()) * 0.8, 55.0, 126.0)
				var origin := Vector2(left + extent.x * x, floor_pt.y - 8.0)
				shadow_layer.draw_texture_rect(owner_cinematic._shadow, Rect2(origin - Vector2(sw * 0.5, 1.0), Vector2(sw, 19.0)), false)
		elif cur_shot == 11 and cur_t < 47.46:
			shadow_layer.draw_texture_rect(owner_cinematic._shadow_dark, Rect2(Vector2(637.0 - 94.0, 483.0), Vector2(188.0, 26.0)), false)
			shadow_layer.draw_texture_rect(owner_cinematic._shadow, Rect2(Vector2(637.0 - 110.0, 478.0), Vector2(220.0, 32.0)), false)
		shadow_layer.draw_set_transform(Vector2.ZERO)

	func _draw_fg_fx() -> void:
		fg_fx_layer.draw_set_transform_matrix(cur_camera)
		if cur_shot in [0, 1, 2, 3, 4, 5, 6, 7, 8]:
			owner_cinematic._draw_sun_motes(fg_fx_layer, cur_shot, cur_t, cur_dusk)
		if cur_shot in [10, 11, 12, 13]:
			owner_cinematic._draw_embers(fg_fx_layer, cur_shot, cur_t)
		fg_fx_layer.draw_set_transform(Vector2.ZERO)


var position_seconds := 0.0
var _plate_window: PlateWindow
var _grade_cache: Dictionary = {}
var _warmup_root: Node2D
var _audio: Array[AudioStreamPlayer] = []
var _door_sfx: AudioStreamPlayer
var _door_sfx_played := false
var _shot := 0
var _playing := false
var _paused := false
var _end_clock := 0.0
var _voice_ended := false
var _shadow: GradientTexture2D
var _shadow_dark: GradientTexture2D
var _sub_scrim: GradientTexture2D
var _mote_tex: GradientTexture2D
var _stage_main: StageRig
var _stage_incoming: StageRig
var _incoming_group: CanvasGroup
var _incoming_shot := -1
var _transition_mix := 0.0
var _grade_rect: ColorRect
var _grade_mat: ShaderMaterial
var _acting: RefCounted
var _sub_scrim_rect: TextureRect
var _sub_label: Label
var _sub_font: Font
var _curtain_rect: ColorRect

func _ready() -> void:
	size = FRAME
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_shadow = _make_radial_tex(128, 32, Color(0.08, 0.05, 0.035, 0.62))
	_shadow_dark = _make_radial_tex(128, 32, Color(0.02, 0.012, 0.01, 0.84))
	_mote_tex = _make_radial_tex(64, 64, Color(1.0, 0.94, 0.78, 0.85))
	_sub_scrim = _make_vgrad_tex(8, 128, Color(0.03, 0.024, 0.02, 0.0), Color(0.03, 0.024, 0.02, 0.68))
	_plate_window = PlateWindow.new(SceneManager.transition_resources)
	_acting = ACTING.new()
	_acting.plates = _plate_window

	_stage_main = StageRig.new(self)
	add_child(_stage_main)
	_build_transition_view()
	_build_warmup_node()

	_grade_mat = ShaderMaterial.new()
	_grade_mat.shader = GRADE_SHADER
	_grade_rect = ColorRect.new()
	_grade_rect.size = FRAME
	_grade_rect.color = Color.WHITE
	_grade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grade_rect.material = _grade_mat
	add_child(_grade_rect)

	_build_subtitle_overlay()

	_curtain_rect = ColorRect.new()
	_curtain_rect.size = FRAME
	_curtain_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_curtain_rect.color = Color(0.039, 0.028, 0.024, 1.0)
	add_child(_curtain_rect)

	var am := get_node_or_null("/root/AudioManager")
	var master := float(am.master_vol) if am else 0.85
	master = minf(master, 0.85) + maxf(master - 0.85, 0.0) * 0.2
	var dialogue := float(am.vo_vol) if am else 0.5
	var music := float(am.bgm_vol) if am else 0.72
	var sfx := float(am.sfx_vol) if am else 0.85
	for item: Array in _soundtrack(master, dialogue, music, sfx):
		var player := AudioStreamPlayer.new()
		player.stream = load(item[0]) as AudioStream
		if item[3] and player.stream is AudioStreamOggVorbis:
			(player.stream as AudioStreamOggVorbis).loop = true
		player.bus = _audio_bus(item[1])
		player.volume_db = linear_to_db(maxf(item[2], 0.0001)) if item[2] > 0.0 else -80.0
		add_child(player)
		_audio.append(player)
	_audio[0].finished.connect(_on_voice_finished)

	_door_sfx = AudioStreamPlayer.new()
	_door_sfx.stream = load(SFX_DOOR_CLOSE) as AudioStream
	_door_sfx.bus = _audio_bus("SFX")
	var sfx_lin := master * sfx * 1.15
	_door_sfx.volume_db = linear_to_db(maxf(sfx_lin, 0.0001)) if sfx_lin > 0.0 else -80.0
	add_child(_door_sfx)

	set_process(false)
	_update_timeline(0.0)

func _soundtrack(master: float, dialogue: float, music: float, sfx: float) -> Array:
	return [
		[NARRATION, "VO", master * dialogue * 2.0, false],
		[ART + "music.ogg", "BGM", master * music, false],
		[ART + "ambience_recut.ogg", "SFX", master * sfx, false],
	]

func film_duration() -> float:
	return DURATION

func _build_subtitle_overlay() -> void:
	_sub_scrim_rect = TextureRect.new()
	_sub_scrim_rect.texture = _sub_scrim
	_sub_scrim_rect.position = Vector2(0.0, 578.0)
	_sub_scrim_rect.size = Vector2(FRAME.x, 142.0)
	_sub_scrim_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sub_scrim_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_sub_scrim_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_scrim_rect.modulate.a = 0.0
	add_child(_sub_scrim_rect)

	_sub_label = Label.new()
	_sub_label.position = Vector2(210.0, 622.0)
	_sub_label.size = Vector2(750.0, 74.0)
	_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var game_node := get_node_or_null("/root/Game")
	if game_node != null and game_node.get("serif") is Font:
		_sub_font = game_node.get("serif") as Font
	if _sub_font != null:
		_sub_label.add_theme_font_override("font", _sub_font)
	_sub_label.add_theme_font_size_override("font_size", 24)
	_sub_label.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88, 1.0))
	_sub_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.015, 0.96))
	_sub_label.add_theme_constant_override("outline_size", 5)
	_sub_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.72))
	_sub_label.add_theme_constant_override("shadow_offset_x", 0)
	_sub_label.add_theme_constant_override("shadow_offset_y", 2)
	_sub_label.modulate.a = 0.0
	add_child(_sub_label)

func _exit_tree() -> void:
	release_playback()

func release_playback() -> void:
	stop()
	for player in _audio:
		player.stream = null
	if is_instance_valid(_door_sfx):
		_door_sfx.stream = null
	if _plate_window != null:
		_plate_window.clear()
	_grade_cache.clear()
	if _acting != null:
		_acting.release()
	if is_instance_valid(_stage_main):
		_stage_main.release_plates(true)
	if is_instance_valid(_stage_incoming):
		_stage_incoming.release_plates(true)

func _build_warmup_node() -> void:
	# Compiles every CanvasItem + CanvasGroup shader pipeline on Frame 0 under the opaque curtain.
	var dummy := PlaceholderTexture2D.new()
	dummy.size = Vector2(2, 2)
	_warmup_root = Node2D.new()
	var cg := CanvasGroup.new()
	cg.fit_margin = 0.0
	cg.self_modulate.a = 0.004

	var s_plain := Sprite2D.new()
	s_plain.texture = dummy
	s_plain.modulate.a = 0.004
	cg.add_child(s_plain)

	for sh_item in [
		[_stage_main.hero_mat, true],
		[_stage_main.bg_dof_mat, true],
		[_stage_main.fg_dof_mat, true],
		[_stage_main.grip_mat, false],
	]:
		var s := Sprite2D.new()
		s.texture = dummy
		s.modulate.a = 0.004
		s.material = sh_item[0]
		if bool(sh_item[1]):
			cg.add_child(s)
		else:
			_warmup_root.add_child(s)

	for lm: ShaderMaterial in [_stage_main.bg_light_mat, _stage_main.fg_light_mat]:
		var r := ColorRect.new()
		r.size = Vector2(2, 2)
		r.color = Color(1.0, 1.0, 1.0, 0.004)
		r.material = lm
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cg.add_child(r)

	var r_light_root := ColorRect.new()
	r_light_root.size = Vector2(2, 2)
	r_light_root.color = Color(1.0, 1.0, 1.0, 0.004)
	r_light_root.material = _stage_main.bg_light_mat
	r_light_root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_warmup_root.add_child(cg)
	_warmup_root.add_child(r_light_root)
	add_child(_warmup_root)

func _get_tex(id: String) -> Texture2D:
	return _plate_window.texture(ART + id + ".png")

func _plate_at(path: String) -> Texture2D:
	return _plate_window.texture(path)

func _pump_pending_plates() -> void:
	_plate_window.collect()

func _stage_paths(shot: int, paths: Array[String]) -> void:
	if shot < 0 or shot >= BACKGROUNDS.size():
		return
	var ids: Array[String] = [BACKGROUNDS[shot]]
	if ACTORS.has(shot):
		ids.append(ACTORS[shot][0])
	match shot:
		0: ids.append("coast_foreground")
		1: ids.append_array(["coast_foreground", "aji_portrait", "aji_portrait_blink"])
		2, 3: ids.append("banyan_foreground")
		4: ids.append("handoff_contact")
		5: ids.append("handoff_release")
		6: ids.append_array(["dora_reaction", "dora_reaction_blink"])
		7: ids.append_array(["banyan_foreground", "banyan_sunset"])
		9: ids.append_array(["medang_village_closed", "acting/desa_door_left", "acting/desa_door_right", "acting/desa_door_fg"])
		10: ids.append("palace_foreground")
		11: ids.append_array(["prabu_1", "prabu_2"])
	for id: String in ids:
		paths.append(ART + id + ".png")
	ACTING.add_paths_for_shot(shot, paths)

func _lookahead_paths(_clock: float, paths: Array[String]) -> void:
	_stage_paths(maxi(_shot, _incoming_shot) + 1, paths)

func _make_radial_tex(w: int, h: int, tint: Color) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([tint, Color(tint.r, tint.g, tint.b, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = w
	tex.height = h
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	return tex

func _make_vgrad_tex(w: int, h: int, top_col: Color, bot_col: Color) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([top_col, bot_col])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = w
	tex.height = h
	tex.fill = GradientTexture2D.FILL_LINEAR
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	return tex

func _audio_bus(preferred: String) -> String:
	return preferred if AudioServer.get_bus_index(preferred) >= 0 else "Master"

func start() -> void:
	position_seconds = 0.0
	_end_clock = 0.0
	_voice_ended = false
	_door_sfx_played = false
	_playing = true
	_paused = false
	for player in _audio:
		player.stream_paused = false
		player.play(0.0)
	if is_instance_valid(_door_sfx):
		_door_sfx.stop()
		_door_sfx.stream_paused = false
	_update_timeline(0.0)
	set_process(true)

func pause(hold: bool) -> void:
	if not _playing:
		return
	_paused = hold
	for player in _audio:
		player.stream_paused = hold
	if is_instance_valid(_door_sfx):
		_door_sfx.stream_paused = hold
	set_process(not hold)

func set_paused(hold: bool) -> void:
	pause(hold)

func fade_audio(tween: Tween, duration: float) -> void:
	for player in _audio:
		if is_instance_valid(player) and player.playing and not player.stream_paused:
			tween.tween_property(player, "volume_db", -65.0, duration)
	if is_instance_valid(_door_sfx) and _door_sfx.playing and not _door_sfx.stream_paused:
		tween.tween_property(_door_sfx, "volume_db", -65.0, duration)

func stop() -> void:
	_playing = false
	set_process(false)
	for player in _audio:
		player.stop()
	if is_instance_valid(_door_sfx):
		_door_sfx.stop()

func _on_voice_finished() -> void:
	_voice_ended = true

func _follow_voice(playback: float, _delta: float) -> float:
	return maxf(position_seconds, playback)

func _process(delta: float) -> void:
	_pump_pending_plates()
	if _voice_ended:
		_end_clock += delta
		position_seconds = maxf(position_seconds, _audio[0].stream.get_length() + _end_clock)
	else:
		var playback := _audio[0].get_playback_position()
		playback += AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
		position_seconds = _follow_voice(playback, delta)
	_update_timeline(position_seconds)
	if _playing and not _paused and not _door_sfx_played and position_seconds >= 39.04:
		_door_sfx_played = true
		if is_instance_valid(_door_sfx):
			_door_sfx.play()
	if position_seconds >= film_duration():
		stop()
		finished.emit()

func _update_timeline(clock: float) -> void:
	_plate_window.begin_frame()
	_render_timeline(clock)
	_stage_main.release_plates(not _stage_main.visible)
	_stage_incoming.release_plates(not _incoming_group.visible)
	var active := _stage_main.cur_shot if _stage_main.visible else -1
	var incoming := _stage_incoming.cur_shot if _incoming_group.visible else -1
	_acting.retain_shots(active == 8 or incoming == 8, active >= 12 or incoming >= 12)
	var paths: Array[String] = []
	_lookahead_paths(clock, paths)
	_plate_window.end_frame(paths)

func _render_timeline(clock: float) -> void:
	if is_instance_valid(_warmup_root) and clock > 0.05:
		_warmup_root.queue_free()
		_warmup_root = null
	position_seconds = clampf(clock, 0.0, DURATION)
	_shot = mini(CUTS.bsearch(position_seconds, false) - 1, BACKGROUNDS.size() - 1)
	_update_transition()
	if _incoming_shot >= 0:
		_stage_main.render_shot(_incoming_shot - 1, position_seconds)
		_stage_incoming.render_shot(_incoming_shot, position_seconds)
		_incoming_group.self_modulate.a = _transition_mix
		_incoming_group.visible = true
		_update_global_grade(_lerp_grade_dicts(_grade_profile(_incoming_shot - 1, position_seconds), _grade_profile(_incoming_shot, position_seconds), _transition_mix))
	else:
		_stage_main.render_shot(_shot, position_seconds)
		_incoming_group.visible = false
		_update_global_grade(_grade_profile(_shot, position_seconds))
	_update_subtitle(position_seconds)
	if _curtain_rect != null:
		var darkness := maxf(1.0 - smoothstep(0.0, 0.85, position_seconds), smoothstep(55.76, 57.0, position_seconds))
		_curtain_rect.color.a = darkness
		_curtain_rect.visible = darkness > 0.002

func _update_global_grade(g: Dictionary) -> void:
	if _grade_mat == null:
		return
	var map := {
		"exposure": g["exp"], "contrast": g["con"], "highlight_roll": g["roll"],
		"saturation": g["sat"], "shadow_tint": g["sh"], "mid_tint": g["mid"],
		"high_tint": g["hi"], "vignette_amt": g["vig"], "vignette_col": g["vcol"],
	}
	for k: String in map:
		var v = map[k]
		if _grade_cache.has(k) and typeof(_grade_cache[k]) == typeof(v) and _grade_cache[k] == v:
			continue
		_grade_cache[k] = v
		_grade_mat.set_shader_parameter(k, v)

func _grade_profile(shot: int, t: float) -> Dictionary:
	var g := {
		"exp": 1.00, "con": 1.05, "roll": 0.34, "sat": 1.05,
		"sh": Vector3(0.94, 0.96, 1.05), "mid": Vector3(1.03, 1.00, 0.95), "hi": Vector3(1.04, 0.98, 0.90),
		"vig": 0.14, "vcol": Color(0.03, 0.025, 0.035),
	}
	match shot:
		0, 1:
			g["exp"] = 1.01
			g["con"] = 1.05
			g["sat"] = 1.06
			g["vig"] = 0.15
		2, 3, 4, 5, 6:
			g["exp"] = 1.00
			g["con"] = 1.06
			g["sat"] = 1.05
			g["sh"] = Vector3(0.95, 0.98, 0.96)
			g["mid"] = Vector3(1.03, 1.01, 0.94)
			g["hi"] = Vector3(1.04, 0.99, 0.90)
			g["vig"] = 0.17 if shot in [4, 5, 6] else 0.14
		7:
			var dusk := smoothstep(25.90, 29.75, t)
			var night := smoothstep(29.25, 31.65, t)
			var d_g := {"exp": 1.00, "con": 1.05, "roll": 0.32, "sat": 1.05, "sh": Vector3(0.95, 0.98, 0.96), "mid": Vector3(1.03, 1.01, 0.94), "hi": Vector3(1.04, 0.99, 0.90), "vig": 0.14, "vcol": Color(0.03, 0.025, 0.035)}
			var s_g := {"exp": 0.92, "con": 1.09, "roll": 0.36, "sat": 1.12, "sh": Vector3(0.88, 0.80, 1.06), "mid": Vector3(1.08, 0.88, 0.82), "hi": Vector3(1.10, 0.88, 0.74), "vig": 0.22, "vcol": Color(0.05, 0.02, 0.04)}
			var n_g := {"exp": 0.74, "con": 1.13, "roll": 0.24, "sat": 0.86, "sh": Vector3(0.72, 0.82, 1.14), "mid": Vector3(0.80, 0.86, 1.04), "hi": Vector3(0.86, 0.92, 1.08), "vig": 0.27, "vcol": Color(0.02, 0.025, 0.06)}
			return _lerp_grade_dicts(_lerp_grade_dicts(d_g, s_g, dusk), n_g, night)
		8:
			g["exp"] = 1.02
			g["con"] = 1.06
			g["sat"] = 1.08
			g["sh"] = Vector3(0.95, 0.96, 1.04)
			g["mid"] = Vector3(1.05, 1.00, 0.90)
			g["hi"] = Vector3(1.06, 0.98, 0.86)
			g["vig"] = 0.13
		9:
			var terror := smoothstep(38.75, 41.15, t)
			var a := {"exp": 0.97, "con": 1.06, "roll": 0.30, "sat": 1.03, "sh": Vector3(0.94, 0.92, 0.98), "mid": Vector3(1.02, 0.98, 0.93), "hi": Vector3(1.04, 0.96, 0.88), "vig": 0.17, "vcol": Color(0.03, 0.025, 0.035)}
			var b := {"exp": 0.78, "con": 1.13, "roll": 0.25, "sat": 0.88, "sh": Vector3(0.76, 0.82, 1.10), "mid": Vector3(0.84, 0.86, 0.98), "hi": Vector3(0.90, 0.90, 1.00), "vig": 0.26, "vcol": Color(0.02, 0.024, 0.05)}
			return _lerp_grade_dicts(a, b, terror)
		10, 11:
			g["exp"] = 0.96 if shot == 10 else 1.00
			g["con"] = 1.10
			g["roll"] = 0.38
			g["sat"] = 1.09
			g["sh"] = Vector3(0.96, 0.82, 0.80)
			g["mid"] = Vector3(1.05, 0.94, 0.84)
			g["hi"] = Vector3(1.08, 0.94, 0.78)
			g["vig"] = 0.24 if shot == 11 else 0.20
			g["vcol"] = Color(0.05, 0.018, 0.015)
		12:
			g["exp"] = 0.75
			g["con"] = 1.13
			g["roll"] = 0.24
			g["sat"] = 0.84
			g["sh"] = Vector3(0.72, 0.80, 1.10)
			g["mid"] = Vector3(0.80, 0.84, 0.99)
			g["hi"] = Vector3(0.88, 0.90, 1.02)
			g["vig"] = 0.26
			g["vcol"] = Color(0.02, 0.024, 0.05)
		13:
			var dawn := smoothstep(53.60, 55.65, t)
			var a := {"exp": 0.75, "con": 1.13, "roll": 0.24, "sat": 0.84, "sh": Vector3(0.72, 0.80, 1.10), "mid": Vector3(0.80, 0.84, 0.99), "hi": Vector3(0.88, 0.90, 1.02), "vig": 0.26, "vcol": Color(0.02, 0.024, 0.05)}
			var b := {"exp": 1.02, "con": 1.06, "roll": 0.42, "sat": 1.06, "sh": Vector3(0.94, 0.91, 0.98), "mid": Vector3(1.03, 0.99, 0.91), "hi": Vector3(1.06, 0.97, 0.86), "vig": 0.17, "vcol": Color(0.035, 0.024, 0.02)}
			return _lerp_grade_dicts(a, b, dawn)
	return g

func _lerp_grade_dicts(a: Dictionary, b: Dictionary, w: float) -> Dictionary:
	return {
		"exp": lerpf(a["exp"], b["exp"], w),
		"con": lerpf(a["con"], b["con"], w),
		"roll": lerpf(a["roll"], b["roll"], w),
		"sat": lerpf(a["sat"], b["sat"], w),
		"sh": (a["sh"] as Vector3).lerp(b["sh"] as Vector3, w),
		"mid": (a["mid"] as Vector3).lerp(b["mid"] as Vector3, w),
		"hi": (a["hi"] as Vector3).lerp(b["hi"] as Vector3, w),
		"vig": lerpf(a["vig"], b["vig"], w),
		"vcol": (a["vcol"] as Color).lerp(b["vcol"] as Color, w),
	}

func _update_subtitle(t: float) -> void:
	if _sub_label == null:
		return
	var line := ""
	var alpha := 0.0
	for item: Array in SUBTITLES:
		var t0: float = item[0]
		var t1: float = item[1]
		if t >= t0 and t <= t1:
			line = item[2]
			var fin := smoothstep(t0, minf(t0 + 0.14, t1), t)
			var fout := 1.0 - smoothstep(maxf(t0, t1 - 0.16), t1, t)
			alpha = fin * fout
			break
	if _sub_label.text != line:
		_sub_label.text = line
	_sub_label.modulate.a = alpha
	if _sub_scrim_rect != null:
		_sub_scrim_rect.modulate.a = alpha

func _build_transition_view() -> void:
	_incoming_group = CanvasGroup.new()
	_incoming_group.fit_margin = 0.0
	_incoming_group.visible = false
	add_child(_incoming_group)

	_stage_incoming = StageRig.new(self)
	_incoming_group.add_child(_stage_incoming)

func _update_transition() -> void:
	_incoming_shot = -1
	var t := position_seconds
	for next: int in DISSOLVES:
		var cut: float = CUTS[next]
		var half: float = DISSOLVES[next] * 0.5
		if t > cut - half and t < cut + half:
			_incoming_shot = next
			_transition_mix = smoothstep(cut - half, cut + half, t)
			break

func _camera_for_shot(shot: int, t: float) -> Transform2D:
	var progress := smoothstep(CUTS[shot], CUTS[shot + 1], t)
	var zoom := lerpf(1.055, 1.105, progress)
	var shift: Vector2 = CAMERA_TRAVEL[shot] * (progress - 0.5)
	if shot == 1:
		zoom = lerpf(1.105, 1.165, progress)
		shift = Vector2(lerpf(-6.0, 6.0, progress), lerpf(3.0, -3.0, progress))
	elif shot == 2:
		zoom = lerpf(1.045, 1.095, progress)
	elif shot == 3:
		zoom = lerpf(1.095, 1.135, progress)
	elif shot == 4 or shot == 5:
		var hand_p := smoothstep(CUTS[4], CUTS[6], t)
		zoom = lerpf(1.04, 1.10, hand_p)
		shift = Vector2(lerpf(10.0, -14.0, hand_p), lerpf(3.0, -2.0, hand_p))
	elif shot == 6:
		zoom = lerpf(1.04, 1.11, progress)
		shift = Vector2(lerpf(-6.0, 6.0, progress), lerpf(8.0, -6.0, progress))
	elif shot == 7:
		zoom = lerpf(1.055, 1.095, progress)
	elif shot == 10:
		zoom = lerpf(1.05, 1.13, progress)
		shift = Vector2(0.0, lerpf(10.0, -4.0, progress))
	elif shot == 11:
		if t < 47.46:
			var p1 := smoothstep(46.90, 47.46, t)
			zoom = lerpf(1.04, 1.09, p1)
			shift = Vector2(0.0, lerpf(5.0, -2.0, p1))
		else:
			var p2 := smoothstep(47.46, 49.50, t)
			zoom = lerpf(1.09, 1.14, p2)
			shift = Vector2(0.0, lerpf(10.0, -4.0, p2))
	elif shot == 12:
		zoom = lerpf(1.05, 1.08, progress)
		shift = Vector2(lerpf(6.0, 0.0, progress), lerpf(4.0, 0.0, progress))
	elif shot == 13:
		zoom = lerpf(1.08, 1.15, progress)
		shift = Vector2(lerpf(0.0, -18.0, progress), lerpf(0.0, -10.0, progress))
	var offset := FRAME * 0.5 * (1.0 - zoom) + shift
	return Transform2D(Vector2(zoom, 0.0), Vector2(0.0, zoom), offset)

func _draw_closing_door(canvas: CanvasItem, stage: Rect2, t: float, tone: Color) -> void:
	var p := smoothstep(38.48, 39.18, t)
	var swing := p * p * (1.28 - 0.28 * p)
	swing = clampf(swing, 0.0, 1.0)
	var sc := stage.size.x / 1672.0
	var gap_pos := stage.position + Vector2(1426.0, 274.0) * sc
	var gap_sz := Vector2(68.0, 466.0) * sc
	canvas.draw_rect(Rect2(gap_pos, gap_sz), Color(0.03, 0.02, 0.02, 0.94 * clampf(swing * 1.15, 0.0, 1.0)))
	var dl := _get_tex("acting/desa_door_left")
	var dr := _get_tex("acting/desa_door_right")
	var l_x := lerpf(1276.0, 1300.0, swing)
	var r_x := lerpf(1482.0, 1458.0, swing)
	canvas.draw_texture_rect(dl, Rect2(stage.position + Vector2(l_x, 274.0) * sc, dl.get_size() * sc), false, tone)
	canvas.draw_texture_rect(dr, Rect2(stage.position + Vector2(r_x, 274.0) * sc, dr.get_size() * sc), false, tone)
	var fg := _get_tex("acting/desa_door_fg")
	canvas.draw_texture_rect(fg, Rect2(stage.position + Vector2(1270.0, 265.0) * sc, fg.get_size() * sc), false, tone)

func _draw_sun_motes(canvas: CanvasItem, shot: int, t: float, dusk: float) -> void:
	var count := 8 if shot in [4, 5, 6] else 11
	var col_base := Color(1.0, 0.90, 0.62) if shot != 7 else Color(1.0, 0.88, 0.60).lerp(Color(0.98, 0.56, 0.36), dusk)
	for i in count:
		var seed := float(i) * 1.73 + float(shot) * 0.91
		var phase := fposmod(t * 0.14 + float(i) / float(count), 1.0)
		var x := fposmod(sin(seed * 4.3) * 0.5 + 0.5 + phase * 0.18, 1.0) * FRAME.x
		var y := FRAME.y * (0.14 + 0.72 * fposmod(cos(seed * 3.1) * 0.5 + 0.5 - phase * 0.22, 1.0))
		var r := lerpf(8.0, 20.0, fposmod(sin(seed * 9.7), 1.0))
		var a := sin(phase * PI) * (0.20 if shot in [4, 5, 6] else 0.15)
		canvas.draw_texture_rect(_mote_tex, Rect2(Vector2(x - r, y - r), Vector2(r * 2.0, r * 2.0)), false, Color(col_base.r, col_base.g, col_base.b, a))

func _draw_embers(canvas: CanvasItem, shot: int, t: float) -> void:
	var torches: Array = []
	var count := 8
	var rise := 78.0
	if shot == 10:
		torches = [Vector2(154, 449), Vector2(1132, 451)]
	elif shot == 11:
		torches = [Vector2(351, 448), Vector2(930, 448)] if t < 47.46 else [Vector2(190, 560), Vector2(1090, 560)]
		count = 10
		rise = 128.0 if t >= 47.46 else 86.0
	else:
		torches = [Vector2(215, 435), Vector2(612, 494)]
		count = 5
		rise = 48.0
	for origin: Vector2 in torches:
		for i in count:
			var age := fposmod(t * 0.45 + float(i) / float(count), 1.0)
			var point := origin + Vector2(sin(age * 7.1 + i) * age * 20.0, -age * rise)
			var r := lerpf(2.2, 0.7, age)
			canvas.draw_circle(point, r, Color(0.99, 0.62, 0.26, sin(age * PI) * 0.38), true, -1.0, true)
