extends Control
## Main Menu sinematis Legenda Aji Saka — latar video hidup Candi Medang Kamulan saat senja
## (Ogg Theora seamless loop + poster fallback bebas kedip), koreografi UI Entrance Animation
## (Direct Cinematic Entrance tahan lonjakan frame awal, mode cepat saat kembali dari submenu,
## & dukungan skip halus), shader sunset backlight Aji Saka, dan kilau emas logo.

const SettingsOverlay = preload("res://scripts/ui/settings_overlay.gd")
const UITheme = preload("res://scripts/ui/ui_theme.gd")
const CharacterDB = preload("res://scripts/data/character_db.gd")
const HERO_BLEND_SHADER = preload("res://scripts/shaders/hero_blend.gdshader")
const SHADOW_BLUR_SHADER = preload("res://scripts/shaders/shadow_blur.gdshader")
const SUNBEAM_SHADER = preload("res://scripts/shaders/sunbeam.gdshader")
const LOGO_SHEEN_SHADER = preload("res://scripts/shaders/logo_sheen.gdshader")

const TEX_BTN_NORMAL := "res://assets/ui/menu_btn_normal.png"
const TEX_BTN_ACTIVE := "res://assets/ui/menu_btn_active.png"
const TEX_LOGO := "res://assets/ui/menu_logo.png"
const VID_BG_CANDI := "res://assets/backgrounds/bg_menu_candi.ogv"
const TEX_BG_POSTER := "res://assets/backgrounds/bg_menu_candi_poster.png"
const TEX_BG_FALLBACK := "res://assets/backgrounds/bg_menu_sunset.png"

const COL_BTN_IDLE := Color(0.86, 0.81, 0.69)
const COL_BTN_ACTIVE := Color(1.0, 0.96, 0.84)

# Melacak apakah intro penuh (cold boot) sudah pernah diputar pada sesi game ini;
# saat kembali dari Bab Cerita / Kredit / Peta otomatis memakai mode cepat (~0,46 detik).
static var _has_played_cold_intro := false
static var _cached_side_grad: GradientTexture2D = null
static var _cached_bot_grad: GradientTexture2D = null
static var _cached_halo_grad: GradientTexture2D = null

var _poster_rect: TextureRect
var _poster_hidden := false
var _am: Node = null
var _bg_video: VideoStreamPlayer
var _hero_shadow: Sprite2D
var _hero_sprite: Sprite2D
var _hero_mat: ShaderMaterial
var _hero_base_pos := Vector2.ZERO
var _hero_base_scale := Vector2.ONE
var _sun_halo: TextureRect
var _ray_overlay: ColorRect
var _ray_mat: ShaderMaterial
var _logo_rect: TextureRect
var _logo_mat: ShaderMaterial
var _logo_base_pos := Vector2.ZERO
var _intro_curtain: ColorRect
var _menu_items: Array[Dictionary] = []
var _active_idx := 0
var _t := 0.0

# Status & timeline koreografi entrance (analitis & tahan lonjakan frame awal startup)
var _warmup_frames := 0
var _intro_active := true
var _intro_cold := true
var _intro_elapsed := 0.0
var _intro_duration := 1.65
var _skip_accelerating := false
var _skip_progress := 0.0
var _intro_light_gain := 0.0
var _hero_enter_t := 0.0
var _hero_slide_px := 40.0
var _logo_enter_t := 0.0
var _logo_drop_px := 18.0
var _btn_slide_px := 32.0
var _active_glow_gain := 0.0
var _intro_sheen_fired := false
var _sheen_running := false
var _sheen_elapsed := 0.0
var _sheen_duration := 0.85
var _sheen_strength := 0.48
var _sheen_idle_timer := 0.0

static func _poster_path() -> String:
	return TEX_BG_POSTER if ResourceLoader.exists(TEX_BG_POSTER) else (
		TEX_BG_FALLBACK if ResourceLoader.exists(TEX_BG_FALLBACK) else CharacterDB.get_background_path("pulau_majeti")
	)

static func transition_dependencies() -> Array[String]:
	var paths: Array[String] = [_poster_path(), VID_BG_CANDI, TEX_LOGO, TEX_BTN_ACTIVE, TEX_BTN_NORMAL, "res://assets/aji/talk0.png"]
	paths.append_array(AudioManager.track_dependencies("menu", ""))
	return paths

func _ready() -> void:
	theme = Game.make_theme()
	var scm := get_node_or_null("/root/SceneManager")
	if scm:
		scm.allow_pause = false
	_am = get_node_or_null("/root/AudioManager")
	if _am:
		_am.play_bgm("menu")
		_am.play_ambient("none")

	# Tentukan mode intro: cold boot (koreografi sinematis penuh) vs fast return (gesit ~0,46 dtk)
	_intro_cold = not _has_played_cold_intro
	_has_played_cold_intro = true
	_intro_duration = 1.65 if _intro_cold else 0.46
	_hero_slide_px = 40.0 if _intro_cold else 16.0
	_logo_drop_px = 18.0 if _intro_cold else 8.0
	_btn_slide_px = 32.0 if _intro_cold else 14.0

	# 1. Latar Poster Frame-0 (mencegah kedipan hitam saat dekoder video memulai frame pertama; disembunyikan otomatis setelah video aktif)
	var poster_path := _poster_path()
	_poster_rect = TextureRect.new()
	_poster_rect.texture = load(poster_path)
	_poster_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_poster_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_poster_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_poster_rect.size = Vector2(1280, 720)
	_poster_rect.z_index = 0
	_poster_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_poster_rect)

	# 1b. Latar Video Hidup Candi Medang Kamulan (Ogg Theora 1280x720 seamless loop)
	if ResourceLoader.exists(VID_BG_CANDI):
		var vstream: VideoStream = load(VID_BG_CANDI)
		if vstream != null:
			_bg_video = VideoStreamPlayer.new()
			_bg_video.stream = vstream
			_bg_video.expand = true
			_bg_video.loop = true
			_bg_video.autoplay = true
			_bg_video.volume_db = -80.0
			_bg_video.size = Vector2(1280, 720)
			_bg_video.position = Vector2.ZERO
			_bg_video.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			_bg_video.z_index = 1
			_bg_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_bg_video.finished.connect(func() -> void:
				if is_instance_valid(_bg_video) and _bg_video.stream != null:
					_bg_video.play()
			)
			add_child(_bg_video)
			_bg_video.play()

	# 1c. Gradien hangat tipis sisi kiri (di-cache lintas kunjungan menu)
	if _cached_side_grad == null:
		var grad := Gradient.new()
		grad.colors = PackedColorArray([
			Color(0.048, 0.028, 0.018, 0.68),
			Color(0.052, 0.032, 0.022, 0.36),
			Color(0.055, 0.036, 0.024, 0.06),
			Color(0.0, 0.0, 0.0, 0.0),
		])
		grad.offsets = PackedFloat32Array([0.0, 0.30, 0.52, 1.0])
		_cached_side_grad = GradientTexture2D.new()
		_cached_side_grad.gradient = grad
		_cached_side_grad.fill = GradientTexture2D.FILL_LINEAR
		_cached_side_grad.fill_from = Vector2(0.0, 0.5)
		_cached_side_grad.fill_to = Vector2(1.0, 0.5)
		_cached_side_grad.width = 64
		_cached_side_grad.height = 4
	var shade := TextureRect.new()
	shade.texture = _cached_side_grad
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.size = Vector2(1280, 720)
	shade.z_index = 2
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	# Gradien tipis di tepi bawah agar pinggang Aji Saka menyatu lembut dengan siluet depan
	if _cached_bot_grad == null:
		var bgrad := Gradient.new()
		bgrad.colors = PackedColorArray([Color(0.04, 0.03, 0.02, 0.0), Color(0.035, 0.025, 0.015, 0.48)])
		bgrad.offsets = PackedFloat32Array([0.0, 1.0])
		_cached_bot_grad = GradientTexture2D.new()
		_cached_bot_grad.gradient = bgrad
		_cached_bot_grad.fill = GradientTexture2D.FILL_LINEAR
		_cached_bot_grad.fill_from = Vector2(0.5, 0.0)
		_cached_bot_grad.fill_to = Vector2(0.5, 1.0)
		_cached_bot_grad.width = 4
		_cached_bot_grad.height = 32
	var bshade := TextureRect.new()
	bshade.texture = _cached_bot_grad
	bshade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bshade.stretch_mode = TextureRect.STRETCH_SCALE
	bshade.position = Vector2(0, 560)
	bshade.size = Vector2(1280, 160)
	bshade.z_index = 7
	bshade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bshade)

	# 2. Pendar matahari senja di belakang Aji Saka + bayangan lembut + potret Aji Saka bershader backlight
	if ResourceLoader.exists("res://assets/aji/talk0.png"):
		var tex: Texture2D = load("res://assets/aji/talk0.png")
		var sc := 696.0 / tex.get_size().y
		var pw := tex.get_size().x * sc
		_hero_base_scale = Vector2(sc, sc)
		_hero_base_pos = Vector2(1280.0 - pw * 0.5 - 32.0, 746.0)

		if _cached_halo_grad == null:
			var halo_g := Gradient.new()
			halo_g.colors = PackedColorArray([
				Color(1.0, 0.88, 0.52, 0.32),
				Color(1.0, 0.70, 0.34, 0.13),
				Color(1.0, 0.54, 0.22, 0.0),
			])
			halo_g.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
			_cached_halo_grad = GradientTexture2D.new()
			_cached_halo_grad.gradient = halo_g
			_cached_halo_grad.fill = GradientTexture2D.FILL_RADIAL
			_cached_halo_grad.fill_from = Vector2(0.5, 0.5)
			_cached_halo_grad.fill_to = Vector2(1.0, 0.5)
			_cached_halo_grad.width = 64
			_cached_halo_grad.height = 64
		_sun_halo = TextureRect.new()
		_sun_halo.texture = _cached_halo_grad
		_sun_halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_sun_halo.stretch_mode = TextureRect.STRETCH_SCALE
		_sun_halo.size = Vector2(540, 540)
		_sun_halo.position = Vector2(1106.0 - 270.0, 258.0 - 270.0)
		_sun_halo.z_index = 4
		_sun_halo.modulate.a = 0.0
		_sun_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var hm := CanvasItemMaterial.new()
		hm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_sun_halo.material = hm
		add_child(_sun_halo)

		_hero_shadow = Sprite2D.new()
		_hero_shadow.texture = tex
		_hero_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_hero_shadow.centered = false
		_hero_shadow.offset = Vector2(-tex.get_size().x * 0.5, -tex.get_size().y)
		_hero_shadow.scale = _hero_base_scale * 1.012
		_hero_shadow.position = _hero_base_pos + Vector2(_hero_slide_px - 9.0, 6.0)
		_hero_shadow.modulate.a = 0.0
		var sh_mat := ShaderMaterial.new()
		sh_mat.shader = SHADOW_BLUR_SHADER
		_hero_shadow.material = sh_mat
		_hero_shadow.z_index = 5
		add_child(_hero_shadow)

		_hero_sprite = Sprite2D.new()
		_hero_sprite.texture = tex
		_hero_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_hero_sprite.centered = false
		_hero_sprite.offset = Vector2(-tex.get_size().x * 0.5, -tex.get_size().y)
		_hero_sprite.scale = _hero_base_scale
		_hero_sprite.position = _hero_base_pos + Vector2(_hero_slide_px, 0.0)
		_hero_sprite.modulate.a = 0.0
		_hero_sprite.z_index = 6
		_hero_mat = ShaderMaterial.new()
		_hero_mat.shader = HERO_BLEND_SHADER
		_hero_sprite.material = _hero_mat
		add_child(_hero_sprite)

	# 3. Berkas cahaya matahari senja volumetrik halus dari titik matahari melintasi bahu Aji Saka
	_build_foreground_sunbeams()

	# Partikel kunang-kunang latar depan (melintas di depan Aji Saka & video agar menyatu kedalaman 3D)
	_add_smooth_fireflies()
	UITheme.add_vignette(self, 0.34, 10, Color(0.055, 0.030, 0.018))

	# 4. Logo Resmi Legenda Aji Saka (kiri atas) dengan shader kilau emas
	if ResourceLoader.exists(TEX_LOGO):
		var ltex: Texture2D = load(TEX_LOGO)
		_logo_rect = TextureRect.new()
		_logo_rect.texture = ltex
		_logo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var lw := 476.0
		var lh := lw * (ltex.get_size().y / ltex.get_size().x)
		_logo_base_pos = Vector2(68.0, 44.0)
		_logo_rect.size = Vector2(lw, lh)
		_logo_rect.pivot_offset = Vector2(lw * 0.5, lh * 0.5)
		_logo_rect.position = _logo_base_pos - Vector2(0.0, _logo_drop_px)
		_logo_rect.scale = Vector2(0.935, 0.935)
		_logo_rect.z_index = 20
		_logo_rect.modulate.a = 0.0
		_logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_logo_mat = ShaderMaterial.new()
		_logo_mat.shader = LOGO_SHEEN_SHADER
		# Hanya pasang material sheen saat sapuan kilau aktif untuk menghemat GPU pass saat idle
		_logo_rect.material = null
		add_child(_logo_rect)

	# 5. Deretan Tombol Menu Berornamen Jawa
	_build_menu_buttons()

	# 6. Tirai pembuka gelap-senja (membuka lembut ke pemandangan Candi Medang Kamulan)
	_intro_curtain = ColorRect.new()
	_intro_curtain.color = Color(0.032, 0.022, 0.014, 1.0 if _intro_cold else 0.52)
	_intro_curtain.size = Vector2(1280, 720)
	_intro_curtain.z_index = 40
	_intro_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_intro_curtain)

func _exit_tree() -> void:
	if is_instance_valid(_bg_video):
		_bg_video.stop()
		_bg_video.stream = null

# ------------------------------------------------ Kurva Easing Analitis
static func _seg(t: float, start: float, dur: float) -> float:
	if dur <= 0.0001:
		return 1.0 if t >= start else 0.0
	return clampf((t - start) / dur, 0.0, 1.0)

static func _ease_out_cubic(x: float) -> float:
	var inv := 1.0 - clampf(x, 0.0, 1.0)
	return 1.0 - inv * inv * inv

static func _ease_out_quint(x: float) -> float:
	var inv := 1.0 - clampf(x, 0.0, 1.0)
	return 1.0 - inv * inv * inv * inv * inv

static func _ease_out_sine(x: float) -> float:
	return sin(clampf(x, 0.0, 1.0) * PI * 0.5)

static func _ease_in_out_sine(x: float) -> float:
	return 0.5 - 0.5 * cos(clampf(x, 0.0, 1.0) * PI)

func _finish_intro() -> void:
	_intro_active = false
	_skip_accelerating = false
	_intro_light_gain = 1.0
	_hero_enter_t = 1.0
	_logo_enter_t = 1.0
	_active_glow_gain = 1.0
	for item in _menu_items:
		item["enter_t"] = 1.0
	if is_instance_valid(_intro_curtain):
		_intro_curtain.color.a = 0.0
		_intro_curtain.visible = false
	if not _intro_sheen_fired:
		_intro_sheen_fired = true
		_trigger_logo_sheen(0.75, 0.45)

func _skip_intro_smooth() -> void:
	if not _intro_active:
		return
	_skip_accelerating = true
	_skip_progress = 0.0

func _trigger_logo_sheen(duration: float = 0.85, strength: float = 0.48) -> void:
	if not _logo_mat or not _logo_rect:
		return
	_sheen_running = true
	_sheen_elapsed = 0.0
	_sheen_duration = duration
	_sheen_strength = strength
	_logo_rect.material = _logo_mat
	_logo_mat.set_shader_parameter("sheen_strength", strength)
	_logo_mat.set_shader_parameter("sheen_pos", -0.45)

func _update_intro_timeline(dt: float) -> void:
	if not _intro_active:
		return
	# Tahan 2 frame warmup awal agar lonjakan kompilasi shader/audio tidak memotong awal intro
	if _warmup_frames < 2:
		_warmup_frames += 1
		return

	if _skip_accelerating:
		_skip_progress = minf(1.0, _skip_progress + dt / 0.14)
		var k := _ease_out_cubic(_skip_progress)
		if is_instance_valid(_intro_curtain):
			_intro_curtain.color.a = lerpf(_intro_curtain.color.a, 0.0, k)
		_hero_enter_t = lerpf(_hero_enter_t, 1.0, k)
		_intro_light_gain = lerpf(_intro_light_gain, 1.0, k)
		_logo_enter_t = lerpf(_logo_enter_t, 1.0, k)
		_active_glow_gain = lerpf(_active_glow_gain, 1.0, k)
		for item in _menu_items:
			item["enter_t"] = lerpf(float(item["enter_t"]), 1.0, k)
		if _skip_progress >= 1.0:
			_finish_intro()
		return

	_intro_elapsed += dt
	var e := _intro_elapsed

	if _intro_cold:
		# Fase 1 (0,00 – 0,52 dtk): Tirai gelap membuka perlahan ke video Candi Medang Kamulan
		if is_instance_valid(_intro_curtain):
			var c_a := 1.0 - _ease_out_cubic(_seg(e, 0.0, 0.52))
			_intro_curtain.color.a = c_a
			_intro_curtain.visible = c_a > 0.005

		# Fase 2 (0,22 – 0,96 dtk): Aji Saka meluncur halus dari kanan + pendar matahari menyala lembut
		_hero_enter_t = _ease_out_quint(_seg(e, 0.22, 0.74))
		_intro_light_gain = _ease_out_sine(_seg(e, 0.26, 0.82))

		# Fase 3 (0,42 – 1,04 dtk): Logo LEGENDA AJI SAKA muncul lembut + sapuan kilau emas (0,82 dtk)
		_logo_enter_t = _ease_out_cubic(_seg(e, 0.42, 0.62))
		if not _intro_sheen_fired and e >= 0.82:
			_intro_sheen_fired = true
			_trigger_logo_sheen(0.84, 0.54)

		# Fase 4 (0,66 – 1,48 dtk): Deretan tombol mega mendung meluncur berurutan dari kiri
		for i in _menu_items.size():
			_menu_items[i]["enter_t"] = _ease_out_cubic(_seg(e, 0.66 + float(i) * 0.072, 0.42))

		# Fase 5 (1,06 – 1,48 dtk): Sorotan merah-emas tombol aktif menyala hangat
		_active_glow_gain = _ease_out_sine(_seg(e, 1.06, 0.42))
	else:
		# Mode cepat (~0,46 dtk) saat kembali dari Bab Cerita / Kredit / Peta
		if is_instance_valid(_intro_curtain):
			var c_a := 0.52 * (1.0 - _ease_out_cubic(_seg(e, 0.0, 0.20)))
			_intro_curtain.color.a = c_a
			_intro_curtain.visible = c_a > 0.005
		_hero_enter_t = _ease_out_cubic(_seg(e, 0.02, 0.34))
		_intro_light_gain = _ease_out_sine(_seg(e, 0.02, 0.36))
		_logo_enter_t = _ease_out_cubic(_seg(e, 0.05, 0.30))
		if not _intro_sheen_fired and e >= 0.22:
			_intro_sheen_fired = true
			_trigger_logo_sheen(0.66, 0.38)
		for i in _menu_items.size():
			_menu_items[i]["enter_t"] = _ease_out_cubic(_seg(e, 0.07 + float(i) * 0.030, 0.26))
		_active_glow_gain = _ease_out_sine(_seg(e, 0.20, 0.22))

	if e >= _intro_duration:
		_finish_intro()

func _build_foreground_sunbeams() -> void:
	_ray_overlay = ColorRect.new()
	_ray_overlay.color = Color.WHITE
	_ray_overlay.size = Vector2(1280, 720)
	_ray_overlay.z_index = 7
	_ray_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ray_mat = ShaderMaterial.new()
	_ray_mat.shader = SUNBEAM_SHADER
	_ray_mat.set_shader_parameter("intensity", 0.0)
	_ray_overlay.material = _ray_mat
	add_child(_ray_overlay)

func _add_smooth_fireflies() -> void:
	var em := CPUParticles2D.new()
	em.texture = UITheme.get_orb_texture()
	em.color = Color(1.0, 0.86, 0.46, 1.0)
	em.position = Vector2(640, 380)
	em.z_index = 8
	em.amount = 18
	em.lifetime = 9.5
	em.preprocess = 7.5
	em.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	em.emission_rect_extents = Vector2(620, 320)
	em.direction = Vector2(-0.28, -1.0).normalized()
	em.spread = 36.0
	em.initial_velocity_min = 10.0
	em.initial_velocity_max = 22.0
	em.gravity = Vector2.ZERO
	em.scale_amount_min = 0.24
	em.scale_amount_max = 0.56
	var fade_grad := Gradient.new()
	fade_grad.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.68), Color(1, 1, 1, 0.68), Color(1, 1, 1, 0)])
	fade_grad.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	em.color_ramp = fade_grad
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	em.material = mat
	add_child(em)

func _build_menu_buttons() -> void:
	var sm := get_node_or_null("/root/SaveManager")
	var summary: Dictionary = sm.get_save_summary() if sm != null else {}
	var has_save: bool = not summary.is_empty()
	var entries: Array[Dictionary] = []

	if has_save:
		entries.append({
			"label": "LANJUTKAN",
			"tooltip": "%s — %s" % [summary.get("chapter_title", ""), summary.get("location_name", "")],
			"cb": func() -> void: Game.continue_saved_story(),
		})
	entries.append({
		"label": "MULAI BARU",
		"tooltip": "Saksikan video prolog sinematis dan mulai kisah Legenda Aji Saka dari awal",
		"cb": func() -> void: Game.start_new_campaign(),
	})
	entries.append({
		"label": "PENGATURAN",
		"tooltip": "Atur volume gamelan, SFX, dialog, dan layar penuh",
		"cb": func() -> void: add_child(SettingsOverlay.new()),
	})
	entries.append({
		"label": "KREDIT",
		"tooltip": "Penghormatan budaya Jawa & tim pengembang",
		"cb": func() -> void:
			var sc := get_node_or_null("/root/SceneManager")
			if sc:
				sc.transition_to("res://scenes/menus/credits.tscn", "", "", false)
	})
	entries.append({
		"label": "KELUAR",
		"tooltip": "Keluar dari permainan",
		"cb": func() -> void: get_tree().quit(),
	})

	var tex_norm: Texture2D = load(TEX_BTN_NORMAL)
	var tex_act: Texture2D = load(TEX_BTN_ACTIVE)

	var has_six := entries.size() > 5
	var btn_w := 430.0 if has_six else 460.0
	var btn_h := btn_w * (192.0 / 980.0)
	var step_y := 67.0 if has_six else 75.0
	var start_y := 272.0 if has_six else 286.0
	var base_x := 90.0 if has_six else 76.0

	for i in entries.size():
		var e: Dictionary = entries[i]
		var target_pos := Vector2(base_x, start_y + float(i) * step_y)
		var slot := Control.new()
		slot.position = target_pos - Vector2(_btn_slide_px, 0.0)
		slot.size = Vector2(btn_w, btn_h)
		slot.pivot_offset = Vector2(btn_w * 0.5, btn_h * 0.5)
		slot.z_index = 24 if i == 0 else 20
		slot.modulate.a = 0.0
		add_child(slot)

		var img_norm := TextureRect.new()
		img_norm.texture = tex_norm
		img_norm.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		img_norm.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img_norm.stretch_mode = TextureRect.STRETCH_SCALE
		img_norm.size = slot.size
		img_norm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(img_norm)

		var img_act := TextureRect.new()
		img_act.texture = tex_act
		img_act.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		img_act.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img_act.stretch_mode = TextureRect.STRETCH_SCALE
		img_act.size = slot.size
		img_act.modulate.a = 0.0
		img_act.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(img_act)

		var lbl := Label.new()
		lbl.text = String(e["label"])
		var text_left := btn_w * 0.24
		lbl.position = Vector2(text_left, 0.0)
		lbl.size = Vector2(btn_w - text_left - 84.0, btn_h)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 19 if has_six else 21)
		lbl.add_theme_color_override("font_color", Color(0.86, 0.81, 0.69))
		lbl.add_theme_color_override("font_shadow_color", Color(0.05, 0.03, 0.02, 0.9))
		lbl.add_theme_constant_override("shadow_offset_x", 1)
		lbl.add_theme_constant_override("shadow_offset_y", 2)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(lbl)

		var hit := Button.new()
		hit.flat = true
		hit.position = Vector2(14.0, btn_h * 0.17)
		hit.size = Vector2(btn_w - 28.0, btn_h * 0.66)
		hit.focus_mode = Control.FOCUS_NONE
		hit.tooltip_text = String(e.get("tooltip", ""))
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var idx_capture := i
		var cb: Callable = e["cb"]
		hit.mouse_entered.connect(func() -> void:
			if float(_menu_items[idx_capture]["enter_t"]) >= 0.35:
				_set_active_button(idx_capture, false)
		)
		hit.pressed.connect(func() -> void:
			if _intro_active and float(_menu_items[idx_capture]["enter_t"]) < 0.65:
				_skip_intro_smooth()
				return
			if _intro_active:
				_finish_intro()
			var am := get_node_or_null("/root/AudioManager")
			if am:
				am.play_sfx("ui_click")
			cb.call()
		)
		slot.add_child(hit)

		_menu_items.append({
			"slot": slot,
			"act": img_act,
			"lbl": lbl,
			"cb": cb,
			"base_pos": target_pos,
			"enter_t": 0.0,
			"val": 1.0 if i == 0 else 0.0,
			"last_et": -1.0,
			"last_vis": -1.0,
		})

	_active_idx = 0

func _set_active_button(idx: int, play_sound: bool) -> void:
	if idx < 0 or idx >= _menu_items.size():
		return
	var changed := idx != _active_idx
	_active_idx = idx
	if play_sound and changed:
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx("ui_hover", 0.03)
	for i in _menu_items.size():
		var item: Dictionary = _menu_items[i]
		(item["slot"] as Control).z_index = 24 if i == _active_idx else 20

func _unhandled_input(event: InputEvent) -> void:
	if _intro_active and _intro_cold and _intro_elapsed < 0.95:
		if (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) \
			or (event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo):
			get_viewport().set_input_as_handled()
			_skip_intro_smooth()
			return

	if event.is_action_pressed("ui_down"):
		get_viewport().set_input_as_handled()
		if _intro_active:
			_skip_intro_smooth()
		_set_active_button((_active_idx + 1) % _menu_items.size(), true)
	elif event.is_action_pressed("ui_up"):
		get_viewport().set_input_as_handled()
		if _intro_active:
			_skip_intro_smooth()
		_set_active_button((_active_idx - 1 + _menu_items.size()) % _menu_items.size(), true)
	elif event.is_action_pressed("ui_accept") and _active_idx >= 0 and _active_idx < _menu_items.size():
		get_viewport().set_input_as_handled()
		if _intro_active:
			_finish_intro()
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx("ui_click")
		(_menu_items[_active_idx]["cb"] as Callable).call()

func _process(delta: float) -> void:
	var dt := minf(delta, 0.033)
	_t += dt

	# 0. Perbarui timeline koreografi entrance yang tahan lonjakan frame awal
	_update_intro_timeline(dt)

	# Sembunyikan poster fallback setelah video loop aktif agar tidak terjadi 100% overdraw 1280x720
	if not _poster_hidden and _bg_video != null and _bg_video.is_playing() and _t > 0.12:
		_poster_hidden = true
		if is_instance_valid(_poster_rect):
			_poster_rect.visible = false

	# 1. Animasi napas + masuk halus Aji Saka & bayangannya
	if _hero_sprite:
		var breath := sin(_t * 1.12)
		var rot := sin(_t * 0.62) * 0.0042 * _hero_enter_t
		var h_slide := (1.0 - _hero_enter_t) * _hero_slide_px
		_hero_sprite.position = _hero_base_pos + Vector2(h_slide, 0.0)
		_hero_sprite.modulate.a = clampf(_hero_enter_t * 1.18, 0.0, 1.0)
		_hero_sprite.scale = Vector2(_hero_base_scale.x * (1.0 - breath * 0.0028), _hero_base_scale.y * (1.0 + breath * 0.0075))
		_hero_sprite.rotation = rot
		if _hero_shadow:
			_hero_shadow.position = _hero_base_pos + Vector2(h_slide - 9.0, 6.0)
			_hero_shadow.modulate.a = _hero_sprite.modulate.a
			_hero_shadow.scale = _hero_sprite.scale * 1.016
			_hero_shadow.rotation = rot
		if _hero_mat:
			_hero_mat.set_shader_parameter("sun_pulse", (0.94 + 0.08 * sin(_t * 0.72)) * lerpf(0.55, 1.0, _intro_light_gain))

	# 2. Pendar matahari & berkas volumetrik senja
	if _sun_halo:
		_sun_halo.modulate.a = (0.88 + 0.12 * sin(_t * 0.65)) * _intro_light_gain

	if _ray_mat:
		_ray_mat.set_shader_parameter("time_sec", _t)
		_ray_mat.set_shader_parameter("intensity", (0.145 + 0.02 * sin(_t * 0.65)) * _intro_light_gain)

	# 3. Logo LEGENDA AJI SAKA — posisi, skala, shimmer halus, & kilau emas (intro + berkala tiap 8,5 dtk)
	if _logo_rect:
		var l_drop := (1.0 - _logo_enter_t) * _logo_drop_px
		var l_sc := lerpf(0.935, 1.0, _logo_enter_t)
		_logo_rect.position = _logo_base_pos - Vector2(0.0, l_drop)
		_logo_rect.scale = Vector2(l_sc, l_sc)
		var shimmer := 0.5 + 0.5 * sin(_t * 1.3)
		_logo_rect.modulate = Color(
			1.0,
			0.97 + 0.03 * shimmer,
			0.93 + 0.05 * shimmer,
			clampf(_logo_enter_t * 1.15, 0.0, 1.0)
		)
	if _sheen_running and _logo_mat:
		_sheen_elapsed += dt
		var sp := clampf(_sheen_elapsed / _sheen_duration, 0.0, 1.0)
		var pos := lerpf(-0.45, 1.55, _ease_in_out_sine(sp))
		_logo_mat.set_shader_parameter("sheen_pos", pos)
		if sp >= 1.0:
			_sheen_running = false
			_logo_mat.set_shader_parameter("sheen_pos", -0.5)
			if _logo_rect:
				_logo_rect.material = null
	elif not _intro_active:
		_sheen_idle_timer += dt
		if _sheen_idle_timer >= 8.5:
			_sheen_idle_timer = 0.0
			_trigger_logo_sheen(0.95, 0.40)

	# 4. Deretan tombol mega mendung — hanya perbarui properti & warna label saat nilai berubah (hindari invalidasi tema tiap frame!)
	var damp := 1.0 - exp(-15.0 * dt)
	for i in _menu_items.size():
		var item: Dictionary = _menu_items[i]
		var et: float = float(item["enter_t"])
		var target := 1.0 if i == _active_idx else 0.0
		var v: float = float(item["val"])
		if v != target:
			v = lerpf(v, target, damp)
			if absf(v - target) < 0.001:
				v = target
			item["val"] = v

		var active_vis := v * _active_glow_gain * et
		var last_et: float = float(item["last_et"])
		var last_vis: float = float(item["last_vis"])
		if absf(et - last_et) < 0.0001 and absf(active_vis - last_vis) < 0.0005:
			continue

		item["last_et"] = et
		item["last_vis"] = active_vis
		var slot: Control = item["slot"] as Control
		var base_pos: Vector2 = item["base_pos"] as Vector2
		slot.position = base_pos - Vector2((1.0 - et) * _btn_slide_px, 0.0)
		slot.modulate.a = clampf(et * 1.12, 0.0, 1.0)

		(item["act"] as TextureRect).modulate.a = active_vis
		var enter_sc := lerpf(0.965, 1.0, et)
		var hover_sc := lerpf(1.0, 1.032, active_vis)
		slot.scale = Vector2(enter_sc * hover_sc, enter_sc * hover_sc)
		(item["lbl"] as Label).add_theme_color_override("font_color", COL_BTN_IDLE.lerp(COL_BTN_ACTIVE, active_vis))
