extends RefCounted
## Sistem VFX 2D Javanese Cel-Fantasy teroptimasi (GPU-Batched ArrayMesh & Single-Atlas Particle Layer).
## Menjaga 100% keindahan visual (tebasan sabit 3-lapis, mandala Surya Majapahit, pilar cahaya Gaussian,
## kubah perisai teratai, kelopak teratai spiral, kilau permata 4/8-sudut, & atmosfer cut-in)
## sembari memangkas draw calls VFX hingga ~90% serta menghilangkan node/tween churn per partikel.

const BattleNodePool = preload("res://scripts/ui/battle_node_pool.gd")
var _node_pool: BattleNodePool
var _particle_pool := ParticlePool.new()

func bind_pool(pool: BattleNodePool) -> void:
	_node_pool = pool

func _pool_for(host: Node) -> BattleNodePool:
	if not is_instance_valid(_node_pool):
		_node_pool = BattleNodePool.new()
		host.add_child(_node_pool)
	return _node_pool

func reserve_bursts(pool: BattleNodePool) -> void:
	pool.reserve(&"flare", StarFlareNode, 4)
	pool.reserve(&"bolt", LightningBoltNode, 4)
	pool.reserve(&"crack", GroundCrackNode, 4)
	pool.reserve(&"ring", RisingRingNode, 4)
	pool.reserve(&"climax", ClimaxScreenNode, 2)
	_particle_pool.reserve(96)

static var _add_mat: CanvasItemMaterial = null
static var _soft_orb_tex: GradientTexture2D = null
static var _ring_tex: GradientTexture2D = null
static var _beam_tex: GradientTexture2D = null
static var _streak_tex: GradientTexture2D = null
static var _atlas_tex: ImageTexture = null
static var _gold_flow_add_shader: Shader = null
static var _gold_flow_mix_shader: Shader = null
static var _climax_screen_shader: Shader = null

const SLASH_ARC_SHADER: Shader = preload("res://scripts/shaders/vfx_slash_arc.gdshader")
const SHIELD_DOME_SHADER: Shader = preload("res://scripts/shaders/vfx_shield_dome.gdshader")
const ENERGY_PILLAR_SHADER: Shader = preload("res://scripts/shaders/vfx_energy_pillar.gdshader")
const WAYANG_BG_SHADER: Shader = preload("res://scripts/shaders/vfx_wayang_backdrop.gdshader")
const GOLD_FLOW_ADD_SHADER: Shader = preload("res://scripts/shaders/vfx_gold_flow_add.gdshader")
const GOLD_FLOW_MIX_SHADER: Shader = preload("res://scripts/shaders/vfx_gold_flow_mix.gdshader")
const CLIMAX_SCREEN_SHADER: Shader = preload("res://scripts/shaders/vfx_climax_screen.gdshader")

# Koordinat sub-region pada VFX Texture Atlas 512x256 (1 tekstur tunggal = 1 GPU batch draw call!)
# [0,0..128,128]:   4-point gem star (outer glow + crisp body, putih -> diwarnai modulate)
# [128,0..256,128]: 4-point gem star hot core (inti putih terang)
# [256,0..384,128]: 8-point gem star diagonal arms (sayap 45 derajat)
# [384,0..512,128]: Lotus petal outer (kelopak teratai halus anti-aliased)
# [0,128..128,256]: Lotus petal inner core + central golden vein
# [128,128..256,256]: Soft radial orb (pendar cahaya)
# [256,128..384,256]: Crisp thin shockwave ring
# [384,128..512,256]: Tapered speed streak (goresan runcing dua ujung)
const REG_STAR4 := Rect2(0, 0, 128, 128)
const REG_STAR_CORE := Rect2(128, 0, 128, 128)
const REG_STAR8_DIAG := Rect2(256, 0, 128, 128)
const REG_PETAL_OUT := Rect2(384, 0, 128, 128)
const REG_PETAL_IN := Rect2(0, 128, 128, 128)
const REG_ORB := Rect2(128, 128, 128, 128)
const REG_RING := Rect2(256, 128, 128, 128)
const REG_STREAK := Rect2(384, 128, 128, 128)

static var _pillar_outer_tex: ImageTexture = null
static var _pillar_core_tex: ImageTexture = null
static var _prewarm_task_id: int = -1
static var _atlas_img_ready: Image = null
static var _pillar_out_img_ready: Image = null
static var _pillar_core_img_ready: Image = null

# ---------------------------------------------------------------- Prewarm & Cached GPU Textures
func prewarm() -> void:
	_get_add_mat()
	_get_atlas_tex()
	_get_pillar_textures()
	get_soft_orb_tex()
	get_ring_tex()
	get_streak_tex()

func prewarm_async() -> void:
	# Bangun piksel atlas 512x256 & pilar Gaussian di background CPU core (0 ms stall di main thread!)
	_get_add_mat()
	get_soft_orb_tex()
	get_ring_tex()
	get_streak_tex()
	if (_atlas_tex == null or _pillar_outer_tex == null) and _prewarm_task_id == -1:
		_prewarm_task_id = WorkerThreadPool.add_task(_build_images_worker, false, "BattleVFXAtlas")

func warmup_shader_pools(parent: Node) -> void:
	if not is_instance_valid(parent):
		return
	var gnode := parent.get_node_or_null("/root/Game")
	var af: Font = gnode.aksara_font if gnode != null else null
	_get_shader_driver(parent).warmup(parent, _get_add_mat(), af, get_soft_orb_tex())
	var layer := _get_particle_layer(parent)
	if is_instance_valid(layer):
		var slot := layer.acquire_item()
		slot.p0 = Vector2(2.0, 2.0)
		slot.p1 = Vector2(2.0, 2.0)
		slot.sz = Vector2(2.0, 2.0)
		slot.col = Color(1.0, 1.0, 1.0)
		slot.base_a = 0.004
		slot.dur = 0.04
		layer.add_item(slot)

func finish_shader_warmup(host: Node) -> void:
	var driver := host.get_node_or_null("__VFXShaderDriver") as VFXShaderDriver
	if driver != null:
		driver.finish_warmup()
	var layer := host.get_node_or_null("__VFXBatchLayer") as VFXParticleLayer
	if layer != null:
		layer.clear_items()

func try_finalize_prewarm() -> bool:
	if _atlas_tex != null and _pillar_outer_tex != null:
		return true
	if _prewarm_task_id != -1 and WorkerThreadPool.is_task_completed(_prewarm_task_id):
		_finish_async_upload()
		return true
	return false

static func _finish_async_upload() -> void:
	if _prewarm_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_prewarm_task_id)
		_prewarm_task_id = -1
	if _atlas_tex == null and _atlas_img_ready != null:
		_atlas_tex = ImageTexture.create_from_image(_atlas_img_ready)
		_atlas_img_ready = null
	if _pillar_outer_tex == null and _pillar_out_img_ready != null:
		_pillar_outer_tex = ImageTexture.create_from_image(_pillar_out_img_ready)
		_pillar_core_tex = ImageTexture.create_from_image(_pillar_core_img_ready)
		_pillar_out_img_ready = null
		_pillar_core_img_ready = null

static func _build_images_worker() -> void:
	if _atlas_tex == null and _atlas_img_ready == null:
		_atlas_img_ready = _build_atlas_image()
	if _pillar_outer_tex == null and _pillar_out_img_ready == null:
		var pair := _build_pillar_images()
		_pillar_out_img_ready = pair[0]
		_pillar_core_img_ready = pair[1]

static func _get_add_mat() -> CanvasItemMaterial:
	if _add_mat == null:
		_add_mat = CanvasItemMaterial.new()
		_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add_mat

static func _get_gold_flow_shader(additive: bool = true) -> Shader:
	return GOLD_FLOW_ADD_SHADER if additive else GOLD_FLOW_MIX_SHADER

static func make_gold_flow_material(additive: bool = true, radial_mode: float = 0.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = GOLD_FLOW_ADD_SHADER if additive else GOLD_FLOW_MIX_SHADER
	mat.set_shader_parameter("radial_mode", radial_mode)
	return mat

static func _get_climax_screen_shader() -> Shader:
	return CLIMAX_SCREEN_SHADER

func spawn_climax_screen_fx(host: Control, center_norm: Vector2, has_sakuga: bool = true) -> void:
	if not is_instance_valid(host):
		return
	var pool := _pool_for(host)
	var fx_rect := pool.acquire(&"climax", ClimaxScreenNode) as ClimaxScreenNode
	fx_rect.name = "HanacarakaScreenFX"
	fx_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_rect.z_as_relative = false
	fx_rect.z_index = 655
	fx_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fx_rect.color = Color.WHITE
	var mat := fx_rect.effect_material
	mat.shader = _get_climax_screen_shader()
	mat.set_shader_parameter("center", center_norm.clamp(Vector2(0.08, 0.08), Vector2(0.92, 0.92)))
	mat.set_shader_parameter("shock_radius", 0.02)
	mat.set_shader_parameter("shock_strength", 0.044)
	mat.set_shader_parameter("chroma_strength", 0.022)
	mat.set_shader_parameter("impact_flash", 0.92 if has_sakuga else 0.0)
	mat.set_shader_parameter("radial_blur", 0.58 if has_sakuga else 0.34)
	fx_rect.material = mat
	pool.show_effect(fx_rect, host)
	# Keep the short impact exposure independent of the combat hitstop.
	var tw := fx_rect.create_tween().set_parallel(true).set_ignore_time_scale(true)
	fx_rect.animation = tw
	if has_sakuga:
		tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("impact_flash", v), 0.96, 0.0, 0.085).set_delay(0.035).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("shock_radius", v), 0.03, 1.05, 0.56).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("shock_strength", v), 0.046, 0.0, 0.54).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("chroma_strength", v), 0.024, 0.0, 0.46).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("radial_blur", v), 0.56 if has_sakuga else 0.32, 0.0, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(pool.queue_recycle.bind(fx_rect, &"climax"))

func get_soft_orb_tex() -> GradientTexture2D:
	if _soft_orb_tex == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([
			Color(1.0, 1.0, 1.0, 1.0),
			Color(1.0, 1.0, 1.0, 0.78),
			Color(1.0, 1.0, 1.0, 0.42),
			Color(1.0, 1.0, 1.0, 0.16),
			Color(1.0, 1.0, 1.0, 0.04),
			Color(1.0, 1.0, 1.0, 0.0),
		])
		g.offsets = PackedFloat32Array([0.0, 0.16, 0.36, 0.58, 0.80, 1.0])
		_soft_orb_tex = GradientTexture2D.new()
		_soft_orb_tex.gradient = g
		_soft_orb_tex.fill = GradientTexture2D.FILL_RADIAL
		_soft_orb_tex.fill_from = Vector2(0.5, 0.5)
		_soft_orb_tex.fill_to = Vector2(1.0, 0.5)
		_soft_orb_tex.width = 128
		_soft_orb_tex.height = 128
	return _soft_orb_tex

func get_ring_tex() -> GradientTexture2D:
	if _ring_tex == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([
			Color(1.0, 1.0, 1.0, 0.0),
			Color(1.0, 1.0, 1.0, 0.0),
			Color(1.0, 1.0, 1.0, 0.18),
			Color(1.0, 1.0, 1.0, 0.68),
			Color(1.0, 1.0, 1.0, 0.96),
			Color(1.0, 1.0, 1.0, 0.52),
			Color(1.0, 1.0, 1.0, 0.10),
			Color(1.0, 1.0, 1.0, 0.0),
		])
		g.offsets = PackedFloat32Array([0.0, 0.72, 0.80, 0.85, 0.89, 0.93, 0.97, 1.0])
		_ring_tex = GradientTexture2D.new()
		_ring_tex.gradient = g
		_ring_tex.fill = GradientTexture2D.FILL_RADIAL
		_ring_tex.fill_from = Vector2(0.5, 0.5)
		_ring_tex.fill_to = Vector2(1.0, 0.5)
		_ring_tex.width = 256
		_ring_tex.height = 256
	return _ring_tex

func get_beam_tex() -> GradientTexture2D:
	if _beam_tex == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([
			Color(1.0, 1.0, 1.0, 0.0),
			Color(1.0, 1.0, 1.0, 0.26),
			Color(1.0, 1.0, 1.0, 0.85),
			Color(1.0, 1.0, 1.0, 1.0),
			Color(1.0, 1.0, 1.0, 0.85),
			Color(1.0, 1.0, 1.0, 0.26),
			Color(1.0, 1.0, 1.0, 0.0),
		])
		g.offsets = PackedFloat32Array([0.0, 0.18, 0.42, 0.50, 0.58, 0.82, 1.0])
		_beam_tex = GradientTexture2D.new()
		_beam_tex.gradient = g
		_beam_tex.fill = GradientTexture2D.FILL_LINEAR
		_beam_tex.fill_from = Vector2(0.0, 0.5)
		_beam_tex.fill_to = Vector2(1.0, 0.5)
		_beam_tex.width = 128
		_beam_tex.height = 16
	return _beam_tex

func get_streak_tex() -> GradientTexture2D:
	if _streak_tex == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([
			Color(1.0, 1.0, 1.0, 0.0),
			Color(1.0, 1.0, 1.0, 0.65),
			Color(1.0, 1.0, 1.0, 1.0),
			Color(1.0, 1.0, 1.0, 0.55),
			Color(1.0, 1.0, 1.0, 0.0),
		])
		g.offsets = PackedFloat32Array([0.0, 0.24, 0.55, 0.82, 1.0])
		_streak_tex = GradientTexture2D.new()
		_streak_tex.gradient = g
		_streak_tex.fill = GradientTexture2D.FILL_LINEAR
		_streak_tex.fill_from = Vector2(0.0, 0.5)
		_streak_tex.fill_to = Vector2(1.0, 0.5)
		_streak_tex.width = 128
		_streak_tex.height = 8
	return _streak_tex

static func _star_alpha_at(dx: float, dy: float, arm: float, waist: float) -> float:
	# SDF analitik bintang permata 4-sudut tajam (anti-aliased halus tanpa alias tepi)
	var ax := absf(dx)
	var ay := absf(dy)
	if ax > arm or ay > arm:
		return 0.0
	var lim_h := waist * maxf(0.0, 1.0 - ax / arm)
	var lim_v := waist * maxf(0.0, 1.0 - ay / arm)
	var d_h := ay - lim_h
	var d_v := ax - lim_v
	var d := minf(d_h, d_v)
	return clampf(0.5 - d * 0.85, 0.0, 1.0)

static func _put_px(buf: PackedByteArray, stride_w: int, x: int, y: int, r: int, g: int, b: int, a: int) -> void:
	var idx := (y * stride_w + x) << 2
	buf[idx] = r
	buf[idx + 1] = g
	buf[idx + 2] = b
	buf[idx + 3] = a

static func _get_atlas_tex() -> ImageTexture:
	if _atlas_tex != null:
		return _atlas_tex
	if _prewarm_task_id != -1 or _atlas_img_ready != null:
		_finish_async_upload()
		if _atlas_tex != null:
			return _atlas_tex
	_atlas_tex = ImageTexture.create_from_image(_build_atlas_image())
	return _atlas_tex

static func _build_atlas_image() -> Image:
	# Bangun VFX Texture Atlas 512x256 via PackedByteArray + simetri 4-lipat / 2-lipat:
	# 100% piksel identik beresolusi penuh (anti-aliased halus), dijalankan di WorkerThreadPool!
	const W := 512
	const H := 256
	var buf := PackedByteArray()
	buf.resize(W * H * 4)

	# 1. Tile (0,0) Star4, (128,0) StarCore, (256,0) Star8Diag, (128,128) Orb, (256,128) Ring
	#    Semua 5 tile ini simetris 4-lipat (x <-> 127-x, y <-> 127-y) -> hitung 64x64 saja (4x lebih sedikit)!
	for y in 64:
		var dy := float(y) - 63.5
		var dy_n := dy / 62.0
		var dy_n2 := dy_n * dy_n
		var my := 127 - y
		for x in 64:
			var dx := float(x) - 63.5
			var mx := 127 - x

			# Star4: Outer (arm=54, waist=5.2) + Aura (arm=60, waist=8.6)
			var a4 := minf(1.0, _star_alpha_at(dx, dy, 60.0, 8.6) * 0.30 + _star_alpha_at(dx, dy, 54.0, 5.2) * 0.88)
			if a4 > 0.002:
				var a4_i := int(a4 * 255.0 + 0.5)
				_put_px(buf, W, x, y, 255, 255, 255, a4_i)
				_put_px(buf, W, mx, y, 255, 255, 255, a4_i)
				_put_px(buf, W, x, my, 255, 255, 255, a4_i)
				_put_px(buf, W, mx, my, 255, 255, 255, a4_i)

			# StarCore (arm=25, waist=2.8)
			if x >= 38 and y >= 38:
				var ac := _star_alpha_at(dx, dy, 25.0, 2.8) * 0.94
				if ac > 0.002:
					var ac_i := int(ac * 255.0 + 0.5)
					_put_px(buf, W, 128 + x, y, 255, 252, 235, ac_i)
					_put_px(buf, W, 128 + mx, y, 255, 252, 235, ac_i)
					_put_px(buf, W, 128 + x, my, 255, 252, 235, ac_i)
					_put_px(buf, W, 128 + mx, my, 255, 252, 235, ac_i)

			# Star8Diag (45-deg rotated arms, arm=35, waist=3.8 — simetris 4-lipat karena |rx|=|dx-dy|, |ry|=|dx+dy|)
			if x >= 24 and y >= 24:
				var rx := (dx - dy) * 0.70710678
				var ry := (dx + dy) * 0.70710678
				var a8 := _star_alpha_at(rx, ry, 35.0, 3.8) * 0.74
				if a8 > 0.002:
					var a8_i := int(a8 * 255.0 + 0.5)
					_put_px(buf, W, 256 + x, y, 255, 255, 255, a8_i)
					_put_px(buf, W, 256 + mx, y, 255, 255, 255, a8_i)
					_put_px(buf, W, 256 + x, my, 255, 255, 255, a8_i)
					_put_px(buf, W, 256 + mx, my, 255, 255, 255, a8_i)

			# Soft Orb + Thin Shockwave Ring (simetris radial 4-lipat)
			var dx_n := dx / 62.0
			var r2 := dx_n * dx_n + dy_n2
			if r2 < 1.0:
				var r := sqrt(r2)
				var orb_a: float
				if r < 0.26:
					orb_a = lerpf(1.0, 0.62, r / 0.26)
				elif r < 0.64:
					orb_a = lerpf(0.62, 0.14, (r - 0.26) / 0.38)
				else:
					orb_a = lerpf(0.14, 0.0, (r - 0.64) / 0.36)
				var oa_i := int(orb_a * 255.0 + 0.5)
				if oa_i > 0:
					_put_px(buf, W, 128 + x, 128 + y, 255, 255, 255, oa_i)
					_put_px(buf, W, 128 + mx, 128 + y, 255, 255, 255, oa_i)
					_put_px(buf, W, 128 + x, 128 + my, 255, 255, 255, oa_i)
					_put_px(buf, W, 128 + mx, 128 + my, 255, 255, 255, oa_i)

				if r > 0.72:
					var ra := 0.0
					if r <= 0.82:
						ra = lerpf(0.0, 0.24, (r - 0.72) / 0.10)
					elif r <= 0.89:
						ra = lerpf(0.24, 0.92, (r - 0.82) / 0.07)
					elif r <= 0.95:
						ra = lerpf(0.92, 0.32, (r - 0.89) / 0.06)
					else:
						ra = lerpf(0.32, 0.0, (r - 0.95) / 0.05)
					var ra_i := int(ra * 255.0 + 0.5)
					if ra_i > 0:
						_put_px(buf, W, 256 + x, 128 + y, 255, 255, 255, ra_i)
						_put_px(buf, W, 256 + mx, 128 + y, 255, 255, 255, ra_i)
						_put_px(buf, W, 256 + x, 128 + my, 255, 255, 255, ra_i)
						_put_px(buf, W, 256 + mx, 128 + my, 255, 255, 255, ra_i)

	# 2. Tile (384,0): Lotus Petal Outer + Tile (0,128): Lotus Petal Inner & Vein (simetris X 2-lipat!)
	for y in range(7, 114):
		var ny := (float(y) - 63.5) / 56.0
		if ny < -1.0 or ny > 0.88:
			continue
		var half_w: float
		if ny < -0.25:
			half_w = clampf((ny + 1.0) / 0.75, 0.0, 1.0) * 0.92
		elif ny < 0.45:
			half_w = lerpf(0.92, 0.76, (ny + 0.25) / 0.70)
		else:
			half_w = clampf((0.88 - ny) / 0.43, 0.0, 1.0) * 0.76
		var in_w := maxf(0.0, (1.0 - absf(ny + 0.04) / 0.64)) * 0.42
		var has_vein := (ny > -0.82 and ny < 0.74)
		for x in range(30, 64):
			var dist_cx := 63.5 - float(x)
			var nx := dist_cx / 30.0
			var mx := 127 - x
			var a_out := clampf(0.5 - (nx - half_w) * 22.1, 0.0, 1.0)
			if a_out > 0.002:
				var ao_i := int(a_out * 234.6 + 0.5)
				_put_px(buf, W, 384 + x, y, 255, 255, 255, ao_i)
				_put_px(buf, W, 384 + mx, y, 255, 255, 255, ao_i)
			var a_in := clampf(0.5 - (nx - in_w) * 20.4, 0.0, 1.0) * 0.88
			var a_vein := (clampf(1.0 - dist_cx * 0.55, 0.0, 1.0) * 0.85) if has_vein else 0.0
			var ai := maxf(a_in, a_vein)
			if ai > 0.002:
				var ai_i := int(ai * 255.0 + 0.5)
				_put_px(buf, W, x, 128 + y, 245, 255, 219, ai_i)
				_put_px(buf, W, mx, 128 + y, 245, 255, 219, ai_i)

	# 3. Tile (384,128): Tapered Horizontal Speed Streak (separabel X * Y + simetris Y 2-lipat!)
	var env_xs := PackedFloat32Array()
	env_xs.resize(128)
	for x in 128:
		var sx := float(x) / 127.0
		if sx < 0.24:
			env_xs[x] = lerpf(0.0, 0.65, sx / 0.24)
		elif sx < 0.55:
			env_xs[x] = lerpf(0.65, 1.0, (sx - 0.24) / 0.31)
		elif sx < 0.82:
			env_xs[x] = lerpf(1.0, 0.55, (sx - 0.55) / 0.27)
		else:
			env_xs[x] = lerpf(0.55, 0.0, (sx - 0.82) / 0.18)
	for y in range(8, 64):
		var sy := (63.5 - float(y)) / 56.0
		var env_y := maxf(0.0, 1.0 - sy * sy)
		if env_y <= 0.002:
			continue
		var my := 127 - y
		for x in 128:
			var sa_i := int(env_xs[x] * env_y * 255.0 + 0.5)
			if sa_i > 0:
				_put_px(buf, W, 384 + x, 128 + y, 255, 255, 255, sa_i)
				_put_px(buf, W, 384 + x, 128 + my, 255, 255, 255, sa_i)

	return Image.create_from_data(W, H, false, Image.FORMAT_RGBA8, buf)

static func _get_pillar_textures() -> void:
	if _pillar_outer_tex != null:
		return
	if _prewarm_task_id != -1 or _pillar_out_img_ready != null:
		_finish_async_upload()
		if _pillar_outer_tex != null:
			return
	var pair := _build_pillar_images()
	_pillar_outer_tex = ImageTexture.create_from_image(pair[0])
	_pillar_core_tex = ImageTexture.create_from_image(pair[1])

static func _build_pillar_images() -> Array[Image]:
	# Pra-render pilar cahaya Gaussian 2 lapis via PackedByteArray + simetri X 2-lipat
	const W := 128
	const H := 64
	var buf_out := PackedByteArray()
	var buf_core := PackedByteArray()
	buf_out.resize(W * H * 4)
	buf_core.resize(W * H * 4)
	for y in H:
		var t := float(H - 1 - y) / float(H - 1)
		var base_fade := minf(1.0, t / 0.16)
		if base_fade <= 0.001:
			continue
		var w_scale := (1.06 - 0.14 * t) * (0.78 + 0.22 * base_fade)
		var inv_w := 1.0 / (63.5 * maxf(0.05, w_scale))
		for x in 64:
			var nx := (63.5 - float(x)) * inv_w
			if nx >= 1.0:
				continue
			var inv := 1.0 - nx
			var mx := 127 - x
			var out_i := int(clampf((0.18 * inv + 0.58 * inv * inv) * base_fade, 0.0, 1.0) * 255.0 + 0.5)
			var core_i := int(clampf(pow(inv, 3.4) * 0.92 * base_fade, 0.0, 1.0) * 255.0 + 0.5)
			if out_i > 0:
				_put_px(buf_out, W, x, y, 255, 255, 255, out_i)
				_put_px(buf_out, W, mx, y, 255, 255, 255, out_i)
			if core_i > 0:
				_put_px(buf_core, W, x, y, 255, 255, 255, core_i)
				_put_px(buf_core, W, mx, y, 255, 255, 255, core_i)
	return [
		Image.create_from_data(W, H, false, Image.FORMAT_RGBA8, buf_out),
		Image.create_from_data(W, H, false, Image.FORMAT_RGBA8, buf_core),
	]


# ==============================================================================
# 1. BATCHED PARTICLE LAYER (1 Node + 1 Texture Atlas = 1 GPU Draw Call!)
# ==============================================================================

class ParticleSlot extends RefCounted:
	var kind := 0
	var mode := 0
	var p0 := Vector2.ZERO
	var p1 := Vector2.ZERO
	var p2 := Vector2.ZERO
	var has_p2 := false
	var rot0 := 0.0
	var rot1 := 0.0
	var rot2 := 0.0
	var sz := Vector2.ZERO
	var sc0 := 1.0
	var sc1 := 1.0
	var flat_y := 1.0
	var col := Color.WHITE
	var base_a := 0.0
	var delay := 0.0
	var dur := 0.0
	var t := 0.0
	var quad_out := false
	var fade_in := 0.0
	var fade_out := 0.0

	func reset_state() -> void:
		kind = 0
		mode = 0
		p0 = Vector2.ZERO
		p1 = Vector2.ZERO
		p2 = Vector2.ZERO
		has_p2 = false
		rot0 = 0.0
		rot1 = 0.0
		rot2 = 0.0
		sz = Vector2.ZERO
		sc0 = 1.0
		sc1 = 1.0
		flat_y = 1.0
		col = Color.WHITE
		base_a = 0.0
		delay = 0.0
		dur = 0.0
		t = 0.0
		quad_out = false
		fade_in = 0.0
		fade_out = 0.0


class ParticlePool extends RefCounted:
	var _available: Array[ParticleSlot] = []

	func reserve(count: int) -> void:
		while _available.size() < count:
			_available.append(ParticleSlot.new())

	func acquire() -> ParticleSlot:
		if _available.is_empty():
			return ParticleSlot.new()
		return _available.pop_back()

	func recycle(slot: ParticleSlot) -> void:
		slot.reset_state()
		_available.append(slot)

class VFXParticleLayer extends Control:
	# Jenis partikel: 0=star4, 1=star8, 2=streak, 3=petal, 4=shockwave, 5=orb
	var _items: Array[ParticleSlot] = []
	var _pool: ParticlePool
	var _atlas: Texture2D = null

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_process(false)

	func acquire_item() -> ParticleSlot:
		return _pool.acquire()

	func clear_items() -> void:
		for slot: ParticleSlot in _items:
			_pool.recycle(slot)
		_items.clear()
		hide()
		set_process(false)

	func _exit_tree() -> void:
		clear_items()

	func add_item(slot: ParticleSlot) -> void:
		_items.append(slot)
		if not is_processing():
			set_process(true)
			visible = true

	func _process(delta: float) -> void:
		var dt := minf(delta, 0.05)
		var i := _items.size() - 1
		while i >= 0:
			var it: ParticleSlot = _items[i]
			var t: float = it.t + dt
			it.t = t
			if t >= it.delay + it.dur:
				_items.remove_at(i)
				_pool.recycle(it)
			i -= 1
		if _items.is_empty():
			set_process(false)
			visible = false
		queue_redraw()

	static func _ease_out_expo(x: float) -> float:
		return 1.0 if x >= 1.0 else (1.0 - pow(2.0, -10.0 * x))

	static func _ease_out_quad(x: float) -> float:
		var inv := 1.0 - x
		return 1.0 - inv * inv

	static func _ease_in_quad(x: float) -> float:
		return x * x

	static func _ease_out_back(x: float) -> float:
		var c1 := 1.70158
		var c3 := c1 + 1.0
		var u := x - 1.0
		return 1.0 + c3 * u * u * u + c1 * u * u

	static func _ease_out_sine(x: float) -> float:
		return sin(x * PI * 0.5)

	func _draw() -> void:
		if _items.is_empty() or _atlas == null:
			return
		for it in _items:
			var t: float = it.t - it.delay
			if t < 0.0:
				continue
			var dur: float = it.dur
			var u := clampf(t / maxf(0.001, dur), 0.0, 1.0)
			var kind: int = it.kind

			var pos: Vector2
			var rot: float
			var sc: Vector2
			var alpha: float

			if kind == 3 and it.has_p2:
				# Kelopak Teratai 2-segmen spiral (start -> mid -> end)
				var mid_u := 0.478
				if u < mid_u:
					var su := u / mid_u
					pos = it.p0.lerp(it.p1 as Vector2, _ease_out_sine(su))
					var s_val := lerpf(0.35, 1.06, _ease_out_back(minf(1.0, su * 1.45)))
					sc = Vector2(s_val, s_val)
					rot = lerpf(it.rot0, it.rot1, su)
					alpha = minf(1.0, t / 0.16)
				else:
					var su := (u - mid_u) / (1.0 - mid_u)
					pos = it.p1.lerp(it.p2 as Vector2, 1.0 - cos(su * PI * 0.5))
					var s_val := lerpf(1.06, 0.45, su)
					sc = Vector2(s_val, s_val)
					rot = lerpf(it.rot1, it.rot2, su)
					alpha = clampf(1.0 - su / 0.92, 0.0, 1.0)
			elif kind == 4:
				# Shockwave ring
				pos = it.p0
				rot = 0.0
				var k_sc := lerpf(it.sc0, it.sc1, _ease_out_expo(u))
				sc = Vector2(k_sc, k_sc * it.flat_y)
				alpha = (1.0 - _ease_in_quad(u)) * it.base_a
			elif it.mode == 1:
				# Rise / Cutin drift (fade-in cepat -> tahan -> fade-out halus)
				var move_e := _ease_out_quad(u) if it.quad_out else _ease_out_sine(u)
				pos = it.p0.lerp(it.p1 as Vector2, move_e)
				rot = lerpf(it.rot0, it.rot1, u)
				var s_val := lerpf(it.sc0, it.sc1, u)
				sc = Vector2(s_val, s_val)
				var fin: float = it.fade_in
				var fout: float = it.fade_out
				var a_in := 1.0 if fin <= 0.001 else clampf(t / fin, 0.0, 1.0)
				var rem := dur - t
				var a_out := 1.0 if fout <= 0.001 else clampf(rem / fout, 0.0, 1.0)
				alpha = minf(a_in, a_out) * it.base_a
			else:
				# Burst spark (expo out position, quad shrink, delayed fade out)
				pos = it.p0.lerp(it.p1 as Vector2, _ease_out_expo(u))
				rot = it.rot0
				var s_val := lerpf(it.sc0, it.sc1, _ease_in_quad(u))
				sc = Vector2(s_val, s_val)
				var fa := 1.0 if u < 0.28 else clampf(1.0 - (u - 0.28) / 0.72, 0.0, 1.0)
				alpha = fa * it.base_a

			if alpha <= 0.005:
				continue

			var sz: Vector2 = it.sz
			var col: Color = it.col
			var mod := Color(col.r, col.g, col.b, alpha)
			draw_set_transform(pos, rot, sc)
			var dst := Rect2(-sz * 0.5, sz)

			if kind == 0:
				draw_texture_rect_region(_atlas, dst, REG_STAR4, mod)
				draw_texture_rect_region(_atlas, dst, REG_STAR_CORE, Color(1.0, 0.99, 0.92, alpha * 0.92))
			elif kind == 1:
				draw_texture_rect_region(_atlas, dst, REG_STAR4, mod)
				draw_texture_rect_region(_atlas, dst, REG_STAR8_DIAG, Color(col.r, col.g, col.b, alpha * 0.78))
				draw_texture_rect_region(_atlas, dst, REG_STAR_CORE, Color(1.0, 0.99, 0.92, alpha * 0.94))
			elif kind == 2:
				draw_texture_rect_region(_atlas, dst, REG_STREAK, mod)
			elif kind == 3:
				draw_texture_rect_region(_atlas, dst, REG_PETAL_OUT, mod)
				draw_texture_rect_region(_atlas, dst, REG_PETAL_IN, Color(0.95, 1.0, 0.86, alpha * 0.92))
			elif kind == 4:
				draw_texture_rect_region(_atlas, dst, REG_RING, mod)
			elif kind == 5:
				draw_texture_rect_region(_atlas, dst, REG_ORB, mod)
			elif kind == 3:
				draw_texture_rect_region(_atlas, dst, REG_ORB, mod)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


class _MeshWarmupRect extends Control:
	var _mesh: ArrayMesh = null
	var _font: Font = null

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(2.0, 2.0)
		var verts := PackedVector2Array([Vector2.ZERO, Vector2(2.0, 0.0), Vector2(0.0, 2.0)])
		var cols := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE])
		_mesh = _MeshUtil.build_2d_mesh(verts, cols)

	func _draw() -> void:
		if _mesh != null:
			draw_mesh(_mesh, null)
		if _font != null:
			draw_string(_font, Vector2(0.0, 14.0), "ꦲ", HORIZONTAL_ALIGNMENT_LEFT, 24.0, 16, Color(1.0, 1.0, 1.0, 0.004))


class VFXShaderDriver extends Node:
	# Pool ColorRect + ShaderMaterial & animator terpusat: 0 alloc berulang & 0 Tween lambda churn per efek!
	var _pools: Dictionary = {0: [], 1: [], 2: []}
	var _active: Array[Dictionary] = []
	var _warmup_items: Array[Dictionary] = []
	var _warmup_nodes: Array[Node] = []

	func _init() -> void:
		set_process(false)

	func warmup(parent: Node, add_mat: CanvasItemMaterial = null, glyph_font: Font = null, soft_tex: Texture2D = null) -> void:
		if not is_instance_valid(parent):
			return
		var specs := [
			[0, SLASH_ARC_SHADER],
			[1, ENERGY_PILLAR_SHADER],
			[2, SHIELD_DOME_SHADER],
		]
		for sp in specs:
			var k: int = int(sp[0])
			var pool: Array = _pools[k]
			if not pool.is_empty():
				continue
			var e := _acquire(parent, k, sp[1] as Shader)
			var r: ColorRect = e["rect"]
			r.size = Vector2(16.0, 16.0)
			r.position = Vector2(200.0, 200.0)
			r.modulate = Color.WHITE
			r.z_index = -1
			_warmup_items.append(e)
		if _warmup_nodes.is_empty():
			var mw_add := _MeshWarmupRect.new()
			mw_add._font = glyph_font
			mw_add.position = Vector2(200.0, 200.0)
			mw_add.size = Vector2(16.0, 16.0)
			mw_add.modulate = Color.WHITE
			mw_add.z_index = -1
			if add_mat != null:
				mw_add.material = add_mat
			parent.add_child(mw_add)
			_warmup_nodes.append(mw_add)

			var mw_mix := _MeshWarmupRect.new()
			mw_mix.position = Vector2(200.0, 200.0)
			mw_mix.size = Vector2(16.0, 16.0)
			mw_mix.modulate = Color.WHITE
			mw_mix.z_index = -1
			parent.add_child(mw_mix)
			_warmup_nodes.append(mw_mix)

			if soft_tex != null:
				var tr := TextureRect.new()
				tr.texture = soft_tex
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.position = Vector2(200.0, 200.0)
				tr.size = Vector2(16.0, 16.0)
				tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tr.modulate = Color.WHITE
				tr.z_index = -1
				if add_mat != null:
					tr.material = add_mat
				parent.add_child(tr)
				_warmup_nodes.append(tr)

			var way := ColorRect.new()
			way.position = Vector2(200.0, 200.0)
			way.size = Vector2(16.0, 16.0)
			way.mouse_filter = Control.MOUSE_FILTER_IGNORE
			way.modulate = Color.WHITE
			way.z_index = -1
			var wmat := ShaderMaterial.new()
			wmat.shader = WAYANG_BG_SHADER
			way.material = wmat
			parent.add_child(way)
			_warmup_nodes.append(way)

	func _acquire(parent: Node, kind: int, shader: Shader) -> Dictionary:
		var pool: Array = _pools[kind]
		var entry: Dictionary
		while not pool.is_empty():
			var cand: Dictionary = pool.pop_back()
			if is_instance_valid(cand["rect"]):
				entry = cand
				break
		if entry.is_empty():
			var rect := ColorRect.new()
			rect.color = Color.WHITE
			rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var mat := ShaderMaterial.new()
			mat.shader = shader
			rect.material = mat
			parent.add_child(rect)
			entry = {"rect": rect, "mat": mat, "kind": kind}
		else:
			var r: ColorRect = entry["rect"]
			if r.get_parent() != parent:
				r.reparent(parent, false)
			r.visible = true
		return entry

	func spawn_slash(parent: Node, pos: Vector2, angle: float, radius: float, col: Color, thickness: float, dur: float, arc_span: float, bloom_boost: float) -> void:
		var e := _acquire(parent, 0, SLASH_ARC_SHADER)
		var sl: ColorRect = e["rect"]
		sl.modulate = Color.WHITE
		var mat: ShaderMaterial = e["mat"]
		var side := maxf(48.0, (radius / 0.68) * 2.0)
		sl.size = Vector2(side, side)
		sl.position = pos - Vector2(side * 0.5, side * 0.5)
		sl.pivot_offset = Vector2(side * 0.5, side * 0.5)
		sl.rotation = angle - 0.16
		sl.scale = Vector2(0.84, 0.84)
		sl.z_index = 0
		mat.set_shader_parameter("arc_span", arc_span)
		mat.set_shader_parameter("thickness_norm", clampf(thickness / (side * 0.90), 0.012, 0.19))
		mat.set_shader_parameter("sweep_u", 0.12)
		mat.set_shader_parameter("tail_fade", 0.0)
		mat.set_shader_parameter("bloom_boost", bloom_boost)
		mat.set_shader_parameter("outer_color", Vector3(col.r, col.g, col.b))
		var hi := col.lightened(0.65)
		mat.set_shader_parameter("core_color", Vector3(hi.r, hi.g, hi.b))
		mat.set_shader_parameter("alpha_mult", 1.0)
		var sweep_dur := clampf(dur * 0.42, 0.08, 0.18)
		var fade_dur := maxf(0.10, dur - sweep_dur * 0.55)
		var life := maxf(dur, maxf(dur * 0.24 + fade_dur, dur * 0.36 + fade_dur * 0.85))
		_active.append({
			"entry": e, "rect": sl, "mat": mat, "kind": 0, "t": 0.0, "life": life,
			"dur": dur, "sweep_dur": sweep_dur, "fade_dur": fade_dur,
			"a0": angle - 0.16, "a1": angle + 0.14,
		})
		if not is_processing():
			set_process(true)

	func spawn_beam(parent: Node, from_pt: Vector2, to_pt: Vector2, width: float, outer_col: Color, core_col: Color, dur: float, intensity: float, z: int, immediate: bool, top_fade: float, bottom_fade: float, taper_tip: float) -> void:
		var e := _acquire(parent, 1, ENERGY_PILLAR_SHADER)
		var pillar: ColorRect = e["rect"]
		pillar.modulate = Color.WHITE
		var mat: ShaderMaterial = e["mat"]
		var vec := from_pt - to_pt
		var length := maxf(24.0, vec.length())
		var full_w := width * 2.48
		pillar.size = Vector2(full_w, length)
		pillar.position = to_pt - Vector2(full_w * 0.5, length)
		pillar.pivot_offset = Vector2(full_w * 0.5, length)
		pillar.rotation = vec.angle() + PI * 0.5
		pillar.z_index = z
		pillar.scale = Vector2(1.06 if immediate else 0.12, 1.0)
		mat.set_shader_parameter("beam_time", 0.0)
		mat.set_shader_parameter("intensity", intensity if immediate else 0.0)
		mat.set_shader_parameter("outer_color", Vector3(outer_col.r, outer_col.g, outer_col.b))
		mat.set_shader_parameter("core_color", Vector3(core_col.r, core_col.g, core_col.b))
		mat.set_shader_parameter("top_fade", top_fade)
		mat.set_shader_parameter("bottom_fade", bottom_fade)
		mat.set_shader_parameter("taper_tip", taper_tip)
		_active.append({
			"entry": e, "rect": pillar, "mat": mat, "kind": 1, "t": 0.0, "life": dur,
			"dur": dur, "intensity": intensity, "imm": immediate,
		})
		if not is_processing():
			set_process(true)

	func spawn_dome(parent: Node, pos: Vector2, sap: Color, gold: Color) -> void:
		var e := _acquire(parent, 2, SHIELD_DOME_SHADER)
		var dome: ColorRect = e["rect"]
		dome.modulate = Color.WHITE
		var mat: ShaderMaterial = e["mat"]
		var dome_sz := Vector2(182.0, 204.0)
		dome.size = dome_sz
		dome.position = pos - dome_sz * 0.5
		dome.pivot_offset = dome_sz * 0.5
		dome.rotation = 0.0
		dome.scale = Vector2(0.32, 0.32)
		dome.z_index = 0
		mat.set_shader_parameter("shield_time", 0.0)
		mat.set_shader_parameter("alpha_mult", 0.0)
		mat.set_shader_parameter("ripple_u", 0.20)
		mat.set_shader_parameter("primary_color", Vector3(sap.r, sap.g, sap.b))
		mat.set_shader_parameter("accent_color", Vector3(gold.r, gold.g, gold.b))
		_active.append({
			"entry": e, "rect": dome, "mat": mat, "kind": 2, "t": 0.0, "life": 1.15,
		})
		if not is_processing():
			set_process(true)

	func finish_warmup() -> void:
		for entry: Dictionary in _warmup_items:
			var rect: ColorRect = entry["rect"]
			if is_instance_valid(rect):
				rect.hide()
				rect.modulate = Color.WHITE
				rect.z_index = 0
				var pool: Array = _pools[int(entry["kind"])]
				pool.append(entry)
		_warmup_items.clear()
		for sample: Node in _warmup_nodes:
			if is_instance_valid(sample):
				(sample as CanvasItem).hide()
				sample.queue_free()
		_warmup_nodes.clear()

	func _process(delta: float) -> void:
		var dt := minf(delta, 0.05)
		var i := _active.size() - 1
		while i >= 0:
			var it: Dictionary = _active[i]
			var rect: ColorRect = it["rect"]
			if not is_instance_valid(rect):
				_active.remove_at(i)
				i -= 1
				continue
			var mat: ShaderMaterial = it["mat"]
			var t: float = float(it["t"]) + dt
			it["t"] = t
			var life: float = float(it["life"])
			var kind: int = int(it["kind"])
			if kind == 0:
				var dur: float = float(it["dur"])
				var sw_u := clampf(t / float(it["sweep_dur"]), 0.0, 1.0)
				mat.set_shader_parameter("sweep_u", lerpf(0.12, 1.0, VFXParticleLayer._ease_out_expo(sw_u)))
				var sc_u := clampf(t / (dur * 0.45), 0.0, 1.0)
				var sc_v := lerpf(0.84, 1.05, VFXParticleLayer._ease_out_quad(sc_u))
				rect.scale = Vector2(sc_v, sc_v)
				var rot_u := clampf(t / dur, 0.0, 1.0)
				rect.rotation = lerpf(float(it["a0"]), float(it["a1"]), VFXParticleLayer._ease_out_quad(rot_u))
				var fdur: float = float(it["fade_dur"])
				var td := clampf((t - dur * 0.24) / fdur, 0.0, 1.0)
				mat.set_shader_parameter("tail_fade", lerpf(0.0, 0.92, td * td))
				var au := clampf((t - dur * 0.36) / (fdur * 0.85), 0.0, 1.0)
				var aq := (2.0 * au * au) if au < 0.5 else (1.0 - pow(-2.0 * au + 2.0, 2.0) * 0.5)
				mat.set_shader_parameter("alpha_mult", 1.0 - aq)
			elif kind == 1:
				var dur: float = float(it["dur"])
				var inten: float = float(it["intensity"])
				mat.set_shader_parameter("beam_time", clampf(t / dur, 0.0, 1.0) * dur * 2.4)
				var sx := 1.0
				var cur_i := inten
				var t1 := dur * 0.16
				var t2 := dur * 0.52
				if t < t1:
					var u1 := clampf(t / t1, 0.0, 1.0)
					sx = lerpf(1.06 if bool(it["imm"]) else 0.12, 1.12, VFXParticleLayer._ease_out_expo(u1))
					var iu := clampf(t / (dur * 0.14), 0.0, 1.0)
					cur_i = lerpf(inten if bool(it["imm"]) else inten * 0.65, inten * 1.12, iu)
				elif t < t2:
					var u2 := clampf((t - t1) / (dur * 0.36), 0.0, 1.0)
					sx = lerpf(1.12, 0.94, 0.5 - 0.5 * cos(u2 * PI))
					cur_i = inten * 1.12
				else:
					var u3 := clampf((t - t2) / (dur * 0.48), 0.0, 1.0)
					sx = lerpf(0.94, 0.06, u3 * u3)
					cur_i = lerpf(inten * 1.12, 0.0, u3)
				rect.scale = Vector2(sx, 1.0)
				mat.set_shader_parameter("intensity", cur_i)
			elif kind == 2:
				mat.set_shader_parameter("shield_time", clampf(t / 1.15, 0.0, 1.0) * 1.8)
				if t >= 0.14:
					var ru := clampf((t - 0.14) / 0.62, 0.0, 1.0)
					var inv_r := 1.0 - ru
					mat.set_shader_parameter("ripple_u", lerpf(0.25, 1.35, 1.0 - inv_r * inv_r * inv_r))
				var sv := 1.0
				var av := 1.05
				if t < 0.20:
					sv = lerpf(0.32, 1.06, VFXParticleLayer._ease_out_back(t / 0.20))
					av = lerpf(0.0, 1.05, clampf(t / 0.16, 0.0, 1.0))
				elif t < 0.34:
					var su := (t - 0.20) / 0.14
					sv = lerpf(1.06, 1.0, 0.5 - 0.5 * cos(su * PI))
				elif t < 0.80:
					sv = 1.0
				else:
					var eu := clampf((t - 0.80) / 0.30, 0.0, 1.0)
					sv = lerpf(1.0, 1.16, eu * eu)
					av = lerpf(1.05, 0.0, eu)
				rect.scale = Vector2(sv, sv)
				mat.set_shader_parameter("alpha_mult", av)
			if t >= life:
				rect.visible = false
				var pool: Array = _pools[kind]
				if pool.size() < 12:
					pool.append(it["entry"])
				else:
					rect.queue_free()
				_active.remove_at(i)
			i -= 1
		if _active.is_empty():
			set_process(false)


func _get_shader_driver(parent: Node) -> VFXShaderDriver:
	var existing := parent.get_node_or_null("__VFXShaderDriver") as VFXShaderDriver
	if existing != null and is_instance_valid(existing):
		return existing
	var drv := VFXShaderDriver.new()
	drv.name = "__VFXShaderDriver"
	parent.add_child(drv)
	return drv


func _get_particle_layer(parent: Node) -> VFXParticleLayer:
	var existing := parent.get_node_or_null("__VFXBatchLayer") as VFXParticleLayer
	if existing != null and is_instance_valid(existing):
		return existing
	var layer := VFXParticleLayer.new()
	layer.name = "__VFXBatchLayer"
	layer.material = _get_add_mat()
	layer._atlas = _get_atlas_tex()
	layer._pool = _particle_pool
	layer.z_index = 2
	parent.add_child(layer)
	return layer


# ==============================================================================
# 2. GEOMETRI VEKTOR SINGLE-DRAW-CALL (ArrayMesh — 100% Tajam di 1920x1080!)
# ==============================================================================

class _MeshUtil:
	static var mesh_cache: Dictionary = {}

	static func get_cached(key: String) -> ArrayMesh:
		return mesh_cache.get(key, null)

	static func put_cached(key: String, m: ArrayMesh) -> void:
		if mesh_cache.size() >= 64:
			mesh_cache.clear()
		mesh_cache[key] = m

	static func append_quad(verts: PackedVector2Array, cols: PackedColorArray, p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, c0: Color, c1: Color) -> void:
		verts.append(p0); cols.append(c0)
		verts.append(p1); cols.append(c0)
		verts.append(p2); cols.append(c1)
		verts.append(p0); cols.append(c0)
		verts.append(p2); cols.append(c1)
		verts.append(p3); cols.append(c1)

	static func append_taper_seg(verts: PackedVector2Array, cols: PackedColorArray, a: Vector2, b: Vector2, hw0: float, hw1: float, c0: Color, c1: Color) -> void:
		var dir := (b - a)
		var len_sq := dir.length_squared()
		if len_sq < 0.0001:
			return
		var perp := Vector2(-dir.y, dir.x) / sqrt(len_sq)
		append_quad(verts, cols, a - perp * hw0, a + perp * hw0, b + perp * hw1, b - perp * hw1, c0, c1)

	static func append_line_quad(verts: PackedVector2Array, cols: PackedColorArray, a: Vector2, b: Vector2, half_w: float, col: Color) -> void:
		var dir := (b - a)
		var len_sq := dir.length_squared()
		if len_sq < 0.0001:
			return
		var perp := Vector2(-dir.y, dir.x) * (half_w / sqrt(len_sq))
		append_quad(verts, cols, a - perp, a + perp, b + perp, b - perp, col, col)

	static func append_miter_chain(verts: PackedVector2Array, cols: PackedColorArray, pts: PackedVector2Array, half_widths: PackedFloat32Array, col_list: PackedColorArray) -> void:
		# Sambungan miter menerus di setiap tikungan agar petir/ribbon bebas celah siku
		var count := pts.size()
		if count < 2:
			return
		var l_pts := PackedVector2Array()
		var r_pts := PackedVector2Array()
		l_pts.resize(count)
		r_pts.resize(count)
		for i in count:
			var n: Vector2
			if i == 0:
				var d := (pts[1] - pts[0]).normalized()
				n = Vector2(-d.y, d.x)
			elif i == count - 1:
				var d := (pts[i] - pts[i - 1]).normalized()
				n = Vector2(-d.y, d.x)
			else:
				var d0 := (pts[i] - pts[i - 1]).normalized()
				var d1 := (pts[i + 1] - pts[i]).normalized()
				var p0 := Vector2(-d0.y, d0.x)
				var p1 := Vector2(-d1.y, d1.x)
				var m := p0 + p1
				if m.length_squared() < 0.04:
					n = p1
				else:
					m = m.normalized()
					var scale_m := minf(1.65, 1.0 / maxf(0.42, absf(m.dot(p1))))
					n = m * scale_m
			var hw := half_widths[i]
			l_pts[i] = pts[i] - n * hw
			r_pts[i] = pts[i] + n * hw
		for i in count - 1:
			append_quad(verts, cols, l_pts[i], r_pts[i], r_pts[i + 1], l_pts[i + 1], col_list[i], col_list[i + 1])

	static func append_ring_mesh(verts: PackedVector2Array, cols: PackedColorArray, r: float, half_w: float, segs: int, col: Color) -> void:
		var r_out := r + half_w
		var r_in := maxf(0.5, r - half_w)
		var step := TAU / float(segs)
		var base_v := verts.size()
		verts.resize(base_v + segs * 6)
		cols.resize(base_v + segs * 6)
		var prev_c := 1.0
		var prev_s := 0.0
		var w := base_v
		for i in range(1, segs + 1):
			var a := float(i) * step
			var ca := cos(a)
			var sa := sin(a)
			var p0 := Vector2(prev_c * r_out, prev_s * r_out)
			var p1 := Vector2(ca * r_out, sa * r_out)
			var p2 := Vector2(ca * r_in, sa * r_in)
			var p3 := Vector2(prev_c * r_in, prev_s * r_in)
			verts[w] = p0; cols[w] = col
			verts[w + 1] = p1; cols[w + 1] = col
			verts[w + 2] = p2; cols[w + 2] = col
			verts[w + 3] = p0; cols[w + 3] = col
			verts[w + 4] = p2; cols[w + 4] = col
			verts[w + 5] = p3; cols[w + 5] = col
			w += 6
			prev_c = ca
			prev_s = sa

	static func append_diamond(verts: PackedVector2Array, cols: PackedColorArray, p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, col: Color) -> void:
		append_quad(verts, cols, p0, p1, p2, p3, col, col)

	static func build_2d_mesh(verts: PackedVector2Array, cols: PackedColorArray) -> ArrayMesh:
		var mesh := ArrayMesh.new()
		if verts.is_empty():
			return mesh
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_COLOR] = cols
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return mesh


# Latar wayang atmosfer shader halus untuk Sabda Pusaka non-Hanacaraka & Serang 5-aksara.
func create_wayang_backdrop(parent: Control) -> Control:
	var backdrop := ColorRect.new()
	backdrop.name = "LayarWayang"
	backdrop.position = Vector2(-240, -180)
	backdrop.size = Vector2(1760, 1080)
	backdrop.color = Color.WHITE
	backdrop.z_index = 1
	backdrop.modulate.a = 0.0
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = WAYANG_BG_SHADER
	mat.set_shader_parameter("sky_time", 0.0)
	mat.set_shader_parameter("alpha_mult", 1.0)
	backdrop.material = mat
	parent.add_child(backdrop)
	var tw := backdrop.create_tween()
	tw.tween_method(func(v: float) -> void:
		if is_instance_valid(backdrop):
			mat.set_shader_parameter("sky_time", v)
	, 0.0, 3.6, 3.6)
	return backdrop


class CrescentSlashNode extends Control:
	# Seluruh 3 lapis sabit (aura + bilah + inti) dibangun menjadi 1 ArrayMesh -> 1 SINGLE DRAW CALL (sebelumnya 84!)
	var _mesh: ArrayMesh = null

	func build(radius: float, arc_span: float, thickness: float, primary_col: Color, core_col: Color = Color(1.0, 0.96, 0.80)) -> void:
		var ckey := "cf_%d_%d_%d_%x_%x" % [int(round(radius)), int(round(arc_span * 100.0)), int(round(thickness)), primary_col.to_rgba32(), core_col.to_rgba32()]
		var cached := _MeshUtil.get_cached(ckey)
		if cached != null:
			_mesh = cached
			return
		var verts := PackedVector2Array()
		var cols := PackedColorArray()
		var segs := 28
		var half := arc_span * 0.5
		var p_hi := primary_col.lightened(0.18)
		_add_crescent_pass(verts, cols, radius, segs, half, thickness * 1.48, Color(primary_col.r, primary_col.g, primary_col.b, 0.34), 0.0)
		_add_crescent_pass(verts, cols, radius, segs, half, thickness * 0.90, Color(p_hi.r, p_hi.g, p_hi.b, 0.88), 0.0)
		_add_crescent_pass(verts, cols, radius, segs, half * 0.88, thickness * 0.30, Color(core_col.r, core_col.g, core_col.b, 0.96), 0.08)
		_mesh = _MeshUtil.build_2d_mesh(verts, cols)
		_MeshUtil.put_cached(ckey, _mesh)

	static func _add_crescent_pass(verts: PackedVector2Array, cols: PackedColorArray, radius: float, segs: int, half: float, max_thick: float, col: Color, edge_alpha: float = 0.0) -> void:
		var c_edge := Color(col.r, col.g, col.b, edge_alpha)
		for i in segs:
			var t0 := float(i) / float(segs)
			var t1 := float(i + 1) / float(segs)
			var w0 := pow(sin(t0 * PI), 1.4) * max_thick
			var w1 := pow(sin(t1 * PI), 1.4) * max_thick
			if w0 < 0.35 and w1 < 0.35:
				continue
			var a0 := lerpf(-half, half, t0)
			var a1 := lerpf(-half, half, t1)
			var d0 := Vector2(cos(a0), sin(a0))
			var d1 := Vector2(cos(a1), sin(a1))
			var r_out0 := radius + w0 * 0.34
			var r_out1 := radius + w1 * 0.34
			var r_in0 := maxf(4.0, radius - w0 * 0.66)
			var r_in1 := maxf(4.0, radius - w1 * 0.66)
			_MeshUtil.append_quad(verts, cols, d0 * r_out0, d1 * r_out1, d1 * radius, d0 * radius, c_edge, col)
			_MeshUtil.append_quad(verts, cols, d0 * radius, d1 * radius, d1 * r_in1, d0 * r_in0, col, c_edge)

	func _draw() -> void:
		if _mesh != null:
			draw_mesh(_mesh, null)


class MandalaNode extends Control:
	# Seluruh geometri mandala (4 cincin + 2 persegi bintang + 8 berlian + 8 jari + pusat) -> 1 ArrayMesh (1 draw call!)
	var radius: float = 110.0
	var glyphs: PackedStringArray = PackedStringArray()
	var glyph_font: Font = null
	var spin_speed: float = 0.85
	var _col_hi: Color = Color(1.0, 0.95, 0.74, 0.90)
	var _mesh: ArrayMesh = null

	func build(r: float, col_primary: Color, col_accent: Color, g: PackedStringArray, font: Font, spin: float) -> void:
		radius = r
		glyphs = g
		glyph_font = font
		spin_speed = spin
		var c_out := Color(col_primary.r, col_primary.g, col_primary.b, 0.82)
		var c_soft := Color(col_primary.r, col_primary.g, col_primary.b, 0.28)
		_col_hi = Color(col_accent.r, col_accent.g, col_accent.b, 0.90)
		var mkey := "m_%d_%x_%x" % [int(round(radius)), col_primary.to_rgba32(), col_accent.to_rgba32()]
		var cached := _MeshUtil.get_cached(mkey)
		if cached != null:
			_mesh = cached
			return

		var verts := PackedVector2Array()
		var cols := PackedColorArray()
		_MeshUtil.append_ring_mesh(verts, cols, radius, 3.0, 64, c_soft)
		_MeshUtil.append_ring_mesh(verts, cols, radius, 1.15, 64, c_out)
		_MeshUtil.append_ring_mesh(verts, cols, radius * 0.84, 0.78, 64, _col_hi)
		_MeshUtil.append_ring_mesh(verts, cols, radius * 0.56, 0.78, 48, c_out)

		# Bintang Surya Majapahit 8-sudut
		for sq in 2:
			var base_a := float(sq) * (PI * 0.25)
			var prev_p := Vector2(cos(base_a), sin(base_a)) * (radius * 0.83)
			for k in range(1, 5):
				var a := base_a + float(k) * (PI * 0.5)
				var cur_p := Vector2(cos(a), sin(a)) * (radius * 0.83)
				_MeshUtil.append_line_quad(verts, cols, prev_p, cur_p, 0.88, c_out)
				prev_p = cur_p

		# 8 berlian sudut + 8 jari-jari
		for k in 8:
			var a := float(k) * (TAU / 8.0)
			var d := Vector2(cos(a), sin(a))
			var p := Vector2(-d.y, d.x)
			var center_d := d * (radius * 0.92)
			_MeshUtil.append_diamond(
				verts, cols,
				center_d + d * (radius * 0.072),
				center_d + p * (radius * 0.045),
				center_d - d * (radius * 0.072),
				center_d - p * (radius * 0.045),
				_col_hi
			)
			_MeshUtil.append_line_quad(verts, cols, d * (radius * 0.24), d * (radius * 0.55), 0.65, c_soft)

		var cr := radius * 0.14
		_MeshUtil.append_diamond(
			verts, cols,
			Vector2(0, -cr), Vector2(cr * 0.72, 0), Vector2(0, cr), Vector2(-cr * 0.72, 0),
			_col_hi
		)
		_mesh = _MeshUtil.build_2d_mesh(verts, cols)
		_MeshUtil.put_cached(mkey, _mesh)

	func _process(delta: float) -> void:
		rotation += spin_speed * delta

	func _draw() -> void:
		if _mesh != null:
			draw_mesh(_mesh, null)
		if glyph_font != null and glyphs.size() > 0:
			var gcount := glyphs.size()
			var fsz := maxi(14, int(radius * 0.18))
			var gr := radius * 0.69
			for i in gcount:
				var ga := float(i) * (TAU / float(gcount)) - PI * 0.5
				var gp := Vector2(cos(ga), sin(ga)) * gr
				draw_string(glyph_font, gp + Vector2(-float(fsz) * 0.55, float(fsz) * 0.35), glyphs[i], HORIZONTAL_ALIGNMENT_CENTER, float(fsz) * 1.2, fsz, _col_hi)


class ShieldDomeNode extends Control:
	# Seluruh kubah oktagon + 3 outline + 4 berlian sudut + salib -> 1 SINGLE ArrayMesh (1 draw call!)
	var _mesh: ArrayMesh = null

	func build(radius: float, primary_col: Color, gold_col: Color) -> void:
		var skey := "s_%d_%x_%x" % [int(round(radius)), primary_col.to_rgba32(), gold_col.to_rgba32()]
		var cached := _MeshUtil.get_cached(skey)
		if cached != null:
			_mesh = cached
			return
		var verts := PackedVector2Array()
		var cols := PackedColorArray()
		var oct := PackedVector2Array()
		var oct_inner := PackedVector2Array()
		for k in 9:
			var a := -PI * 0.5 + float(k) * (TAU / 8.0)
			oct.append(Vector2(cos(a) * radius * 0.94, sin(a) * radius * 1.08))
			oct_inner.append(Vector2(cos(a) * radius * 0.78, sin(a) * radius * 0.90))

		# Triangle fan isi kubah
		var fill_col := Color(primary_col.r, primary_col.g, primary_col.b, 0.15)
		for k in 8:
			verts.append(Vector2.ZERO); cols.append(fill_col)
			verts.append(oct[k]); cols.append(fill_col)
			verts.append(oct[k + 1]); cols.append(fill_col)

		var c_glow := Color(primary_col.r, primary_col.g, primary_col.b, 0.44)
		var c_hi := Color(0.76, 0.94, 1.0, 0.92)
		var c_gold := Color(gold_col.r, gold_col.g, gold_col.b, 0.74)
		for k in 8:
			_MeshUtil.append_line_quad(verts, cols, oct[k], oct[k + 1], 3.5, c_glow)
			_MeshUtil.append_line_quad(verts, cols, oct[k], oct[k + 1], 1.15, c_hi)
			_MeshUtil.append_line_quad(verts, cols, oct_inner[k], oct_inner[k + 1], 0.80, c_gold)

		for k in 4:
			var a := -PI * 0.5 + float(k) * (PI * 0.5)
			var p := Vector2(cos(a) * radius * 0.94, sin(a) * radius * 1.08)
			_MeshUtil.append_diamond(verts, cols, p + Vector2(0, -8), p + Vector2(6, 0), p + Vector2(0, 8), p + Vector2(-6, 0), gold_col)

		var c_axis := Color(primary_col.r, primary_col.g, primary_col.b, 0.24)
		_MeshUtil.append_line_quad(verts, cols, Vector2(-radius * 0.74, 0), Vector2(radius * 0.74, 0), 0.65, c_axis)
		_MeshUtil.append_line_quad(verts, cols, Vector2(0, -radius * 0.86), Vector2(0, radius * 0.86), 0.65, c_axis)
		_mesh = _MeshUtil.build_2d_mesh(verts, cols)
		_MeshUtil.put_cached(skey, _mesh)

	func _draw() -> void:
		if _mesh != null:
			draw_mesh(_mesh, null)


class SoftPillarNode extends Control:
	# Pilar cahaya vertikal volumetrik Gaussian halus — 2 textured quads (sebelumnya 140 draw_polygon!)
	var width: float = 72.0
	var length: float = 420.0
	var outer_col: Color = Color(0.32, 0.95, 0.56)
	var core_col: Color = Color(0.95, 1.0, 0.90)
	var intensity: float = 0.82
	var _tex_out: Texture2D = null
	var _tex_core: Texture2D = null

	func _draw() -> void:
		if _tex_out == null or _tex_core == null:
			return
		var half_w := width * 1.24
		var rect := Rect2(-half_w, -length, half_w * 2.0, length)
		draw_texture_rect(_tex_out, rect, false, Color(outer_col.r, outer_col.g, outer_col.b, minf(1.0, 0.88 * intensity)))
		draw_texture_rect(_tex_core, rect, false, Color(core_col.r, core_col.g, core_col.b, minf(1.0, 0.94 * intensity)))


class PooledBurst extends Control:
	var animation: Tween

	func reset_state() -> void:
		BattleNodePool.reset_control(self, animation)
		animation = null

class StarFlareNode extends PooledBurst:
	var atlas: Texture2D
	var dst := Rect2()
	var tint := Color.WHITE
	var eight_point := false

	func reset_state() -> void:
		super.reset_state()
		atlas = null
		dst = Rect2()
		tint = Color.WHITE
		eight_point = false

	func _draw() -> void:
		if atlas == null:
			return
		var hi := tint.lightened(0.18)
		draw_texture_rect_region(atlas, dst, REG_STAR4, Color(hi.r, hi.g, hi.b, 0.92))
		if eight_point:
			draw_texture_rect_region(atlas, dst, REG_STAR8_DIAG, Color(tint.r, tint.g, tint.b, 0.76))
		draw_texture_rect_region(atlas, dst, REG_STAR_CORE, Color(1.0, 0.99, 0.92, 0.94))

class RisingRingNode extends TextureRect:
	var animation: Tween

	func reset_state() -> void:
		texture = null
		BattleNodePool.reset_control(self, animation)
		animation = null

class ClimaxScreenNode extends ColorRect:
	var animation: Tween
	var effect_material := ShaderMaterial.new()

	func reset_state() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		z_as_relative = true
		color = Color.WHITE
		BattleNodePool.reset_control(self, animation)
		animation = null

class LightningBoltNode extends PooledBurst:
	# Sambaran petir surgawi bercabang — dibangun sebagai 1 ArrayMesh tunggal (1 GPU draw call!)
	var _mesh: ArrayMesh = null

	func reset_state() -> void:
		super.reset_state()
		_mesh = null

	func build(from_pt: Vector2, to_pt: Vector2, outer_col: Color, core_col: Color = Color(1.0, 0.99, 0.90), half_w: float = 8.0, seed_idx: int = 0) -> void:
		var delta := to_pt - from_pt
		var total_len := maxf(24.0, delta.length())
		var dir := delta / total_len
		var perp := Vector2(-dir.y, dir.x)
		var rng := RandomNumberGenerator.new()
		rng.seed = int(from_pt.x * 13.0 + to_pt.x * 7.0) + seed_idx * 97 + 19

		var pts := PackedVector2Array()
		var segs := 11
		pts.append(from_pt)
		for i in range(1, segs):
			var t := float(i) / float(segs)
			var env := sin(t * PI)
			var jitter := rng.randf_range(-28.0, 28.0) * env
			pts.append(from_pt + dir * (total_len * t) + perp * jitter)
		pts.append(to_pt)

		var verts := PackedVector2Array()
		var cols := PackedColorArray()
		var c_glow := Color(outer_col.r, outer_col.g, outer_col.b, 0.42)
		var c_mid := Color(outer_col.lightened(0.28).r, outer_col.lightened(0.28).g, outer_col.lightened(0.28).b, 0.88)
		var c_core := Color(core_col.r, core_col.g, core_col.b, 0.98)

		var hw_glow := PackedFloat32Array()
		var hw_mid := PackedFloat32Array()
		var hw_core := PackedFloat32Array()
		var cols_glow := PackedColorArray()
		var cols_mid := PackedColorArray()
		var cols_core := PackedColorArray()
		for i in pts.size():
			var taper := lerpf(1.0, 0.48, float(i) / float(segs))
			hw_glow.append(half_w * 2.1 * taper)
			hw_mid.append(half_w * 1.05 * taper)
			hw_core.append(maxf(1.3, half_w * 0.40 * taper))
			cols_glow.append(c_glow)
			cols_mid.append(c_mid)
			cols_core.append(c_core)

		_MeshUtil.append_miter_chain(verts, cols, pts, hw_glow, cols_glow)
		_MeshUtil.append_miter_chain(verts, cols, pts, hw_mid, cols_mid)
		_MeshUtil.append_miter_chain(verts, cols, pts, hw_core, cols_core)

		for i in [3, 6, 8]:
			if i < pts.size():
				var a := pts[i]
				var side := 1.0 if (i % 2 == 0) else -1.0
				var b_dir := (dir * 0.72 + perp * (0.68 * side)).normalized()
				var b_mid := a + b_dir * rng.randf_range(34.0, 58.0)
				var b_end := b_mid + (dir * 0.60 + perp * (0.80 * side + rng.randf_range(-0.2, 0.2))).normalized() * rng.randf_range(26.0, 48.0)
				var b_pts := PackedVector2Array([a, b_mid, b_end])
				_MeshUtil.append_miter_chain(verts, cols, b_pts, PackedFloat32Array([half_w * 0.62, half_w * 0.36, 0.5]), PackedColorArray([c_mid, c_mid, Color(c_mid.r, c_mid.g, c_mid.b, 0.15)]))
				_MeshUtil.append_miter_chain(verts, cols, b_pts, PackedFloat32Array([maxf(1.1, half_w * 0.24), maxf(0.8, half_w * 0.14), 0.2]), PackedColorArray([c_core, c_core, Color(c_core.r, c_core.g, c_core.b, 0.1)]))

		_mesh = _MeshUtil.build_2d_mesh(verts, cols)

	func _draw() -> void:
		if _mesh != null:
			draw_mesh(_mesh, null)


class GroundCrackNode extends PooledBurst:
	# Retakan tanah bercahaya meruncing halus — 1 ArrayMesh ter-cache (1 GPU draw call!)
	var _mesh: ArrayMesh = null

	func reset_state() -> void:
		super.reset_state()
		_mesh = null

	func build(radius: float, outer_col: Color, core_col: Color = Color(1.0, 0.94, 0.68)) -> void:
		var ckey := "gc2_%d_%x_%x" % [int(round(radius)), outer_col.to_rgba32(), core_col.to_rgba32()]
		var cached := _MeshUtil.get_cached(ckey)
		if cached != null:
			_mesh = cached
			return
		var rng := RandomNumberGenerator.new()
		rng.seed = 4271
		var verts := PackedVector2Array()
		var cols := PackedColorArray()
		var warm_core := outer_col.lerp(core_col, 0.68)
		var rays := 9
		for r_i in rays:
			var ang := float(r_i) * (TAU / float(rays)) + rng.randf_range(-0.16, 0.16)
			var pts: Array[Vector2] = []
			var fracs := [0.06, 0.28, 0.54, 0.78, 1.02]
			var a_cur := ang
			for f_i in fracs.size():
				a_cur += rng.randf_range(-0.18, 0.18) if f_i > 0 else 0.0
				var rad: float = radius * float(fracs[f_i]) * (rng.randf_range(0.92, 1.08) if f_i > 0 else 1.0)
				pts.append(Vector2(cos(a_cur), sin(a_cur) * 0.34) * rad)
			for s in pts.size() - 1:
				var u0 := float(s) / float(pts.size() - 1)
				var u1 := float(s + 1) / float(pts.size() - 1)
				var ga0 := lerpf(0.46, 0.0, u0 * u0)
				var ga1 := lerpf(0.46, 0.0, u1 * u1)
				var ca0 := lerpf(0.76, 0.0, u0)
				var ca1 := lerpf(0.76, 0.0, u1)
				_MeshUtil.append_taper_seg(verts, cols, pts[s], pts[s + 1], lerpf(3.4, 0.45, u0), lerpf(3.4, 0.45, u1), Color(outer_col.r, outer_col.g, outer_col.b, ga0), Color(outer_col.r, outer_col.g, outer_col.b, ga1))
				_MeshUtil.append_taper_seg(verts, cols, pts[s], pts[s + 1], lerpf(1.35, 0.16, u0), lerpf(1.35, 0.16, u1), Color(warm_core.r, warm_core.g, warm_core.b, ca0), Color(warm_core.r, warm_core.g, warm_core.b, ca1))
			if r_i % 2 == 0:
				var fork_ang := ang + (0.46 if r_i % 4 == 0 else -0.46)
				var pf1 := pts[1] + Vector2(cos(fork_ang), sin(fork_ang) * 0.34) * (radius * 0.18)
				var pf2 := pf1 + Vector2(cos(fork_ang + rng.randf_range(-0.22, 0.22)), sin(fork_ang) * 0.34) * (radius * 0.18)
				_MeshUtil.append_taper_seg(verts, cols, pts[1], pf1, 1.9, 1.0, Color(outer_col.r, outer_col.g, outer_col.b, 0.30), Color(outer_col.r, outer_col.g, outer_col.b, 0.16))
				_MeshUtil.append_taper_seg(verts, cols, pf1, pf2, 1.0, 0.2, Color(outer_col.r, outer_col.g, outer_col.b, 0.16), Color(outer_col.r, outer_col.g, outer_col.b, 0.0))
				_MeshUtil.append_taper_seg(verts, cols, pts[1], pf1, 0.72, 0.38, Color(warm_core.r, warm_core.g, warm_core.b, 0.48), Color(warm_core.r, warm_core.g, warm_core.b, 0.22))
				_MeshUtil.append_taper_seg(verts, cols, pf1, pf2, 0.38, 0.08, Color(warm_core.r, warm_core.g, warm_core.b, 0.22), Color(warm_core.r, warm_core.g, warm_core.b, 0.0))
		_mesh = _MeshUtil.build_2d_mesh(verts, cols)
		_MeshUtil.put_cached(ckey, _mesh)

	func _draw() -> void:
		if _mesh != null:
			draw_mesh(_mesh, null)


# ==============================================================================
# 3. GENERATOR EFEK KOMPOSIT SIAP PAKAI (API 100% Kompatibel, Draw Calls -90%!)
# ==============================================================================

func spawn_shockwave(parent: Node, pos: Vector2, radius: float, col: Color, dur: float = 0.42, flat_y: float = 1.0, start_scale: float = 0.18, end_scale: float = 2.5, alpha: float = 0.78) -> void:
	var layer := _get_particle_layer(parent)
	var slot := layer.acquire_item()
	slot.kind = 4
	slot.p0 = pos
	slot.sz = Vector2(radius * 2.0, radius * 2.0)
	slot.sc0 = start_scale
	slot.sc1 = end_scale
	slot.flat_y = flat_y
	slot.col = col
	slot.base_a = alpha
	slot.dur = dur
	layer.add_item(slot)


func spawn_star_flare(parent: Node, pos: Vector2, arm: float, col: Color, dur: float = 0.34, eight_point: bool = true) -> void:
	var pool := _pool_for(parent)
	var s := pool.acquire(&"flare", StarFlareNode) as StarFlareNode
	s.position = pos
	s.scale = Vector2(0.18, 0.18)
	s.rotation = randf_range(-0.22, 0.22)
	s.material = _get_add_mat()
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.atlas = _get_atlas_tex()
	var sz := Vector2(arm * 2.35, arm * 2.35)
	s.dst = Rect2(-sz * 0.5, sz)
	s.tint = col
	s.eight_point = eight_point
	pool.show_effect(s, parent)
	s.queue_redraw()
	var t := s.create_tween()
	s.animation = t
	t.tween_property(s, "scale", Vector2(1.15, 1.15), dur * 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(s, "rotation", s.rotation + 0.30, dur * 0.30)
	t.tween_property(s, "scale", Vector2(0.35, 0.35), dur * 0.70).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(s, "rotation", s.rotation + 0.65, dur * 0.70)
	t.parallel().tween_property(s, "modulate:a", 0.0, dur * 0.65)
	t.tween_callback(pool.queue_recycle.bind(s, &"flare"))


func spawn_crescent_slash(parent: Node, pos: Vector2, angle: float, radius: float, col: Color, thickness: float = 28.0, dur: float = 0.32, arc_span: float = 2.45, bloom_boost: float = 1.0) -> void:
	# Sabit SDF GPU-shader halus anti-aliased — pooled node + batched shader driver
	_get_shader_driver(parent).spawn_slash(parent, pos, angle, radius, col, thickness, dur, arc_span, bloom_boost)
	var tip_pt := pos + Vector2(cos(angle), sin(angle)) * (radius * 0.92)
	spawn_star_flare(parent, tip_pt, clampf(thickness * 0.85, 10.0, 22.0), col.lightened(0.32), dur * 0.72, false)


func spawn_lightning_bolt(parent: Node, from_pt: Vector2, to_pt: Vector2, outer_col: Color, core_col: Color = Color(1.0, 0.99, 0.90), half_w: float = 7.5, dur: float = 0.28, seed_idx: int = 0) -> void:
	var pool := _pool_for(parent)
	var bolt := pool.acquire(&"bolt", LightningBoltNode) as LightningBoltNode
	bolt.build(from_pt, to_pt, outer_col, core_col, half_w, seed_idx)
	bolt.material = _get_add_mat()
	bolt.modulate.a = 0.0
	bolt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pool.show_effect(bolt, parent)
	bolt.queue_redraw()
	var t := bolt.create_tween()
	bolt.animation = t
	t.tween_property(bolt, "modulate:a", 1.0, 0.03)
	t.tween_interval(dur * 0.28)
	t.tween_property(bolt, "modulate:a", 0.0, dur * 0.68).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(pool.queue_recycle.bind(bolt, &"bolt"))


func spawn_ground_crack(parent: Node, gpos: Vector2, radius: float, outer_col: Color, core_col: Color = Color(1.0, 0.94, 0.68), dur: float = 0.78, z: int = 0) -> void:
	var pool := _pool_for(parent)
	var cr := pool.acquire(&"crack", GroundCrackNode) as GroundCrackNode
	cr.build(radius, outer_col, core_col)
	cr.position = gpos
	cr.z_index = z
	cr.scale = Vector2(0.28, 0.28)
	cr.material = _get_add_mat()
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pool.show_effect(cr, parent)
	cr.queue_redraw()
	var t := cr.create_tween()
	cr.animation = t
	t.tween_property(cr, "scale", Vector2(1.06, 1.06), 0.10).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.tween_property(cr, "scale", Vector2.ONE, 0.12)
	t.tween_interval(maxf(0.10, dur - 0.50))
	t.tween_property(cr, "modulate:a", 0.0, 0.28).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(pool.queue_recycle.bind(cr, &"crack"))


func spawn_rising_ring(parent: Node, ground_pt: Vector2, rise_h: float, radius: float, col: Color, dur: float = 0.72, delay_sec: float = 0.0) -> void:
	var pool := _pool_for(parent)
	var ring := pool.acquire(&"ring", RisingRingNode) as RisingRingNode
	ring.texture = get_ring_tex()
	ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ring.stretch_mode = TextureRect.STRETCH_SCALE
	ring.size = Vector2(radius * 2.0, radius * 2.0)
	ring.pivot_offset = Vector2(radius, radius)
	ring.position = ground_pt - Vector2(radius, radius)
	ring.scale = Vector2(0.70, 0.24)
	ring.self_modulate = Color(col.r, col.g, col.b, 0.0)
	ring.material = _get_add_mat()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pool.show_effect(ring, parent)
	var t := ring.create_tween()
	ring.animation = t
	if delay_sec > 0.0:
		t.tween_interval(delay_sec)
	t.tween_property(ring, "self_modulate:a", 0.88, dur * 0.18)
	t.parallel().tween_property(ring, "position:y", ground_pt.y - radius - rise_h, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(ring, "scale", Vector2(1.18, 0.36), dur * 0.45).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(ring, "self_modulate:a", 0.0, dur * 0.36).set_delay(dur * 0.64)
	t.tween_callback(pool.queue_recycle.bind(ring, &"ring"))


func spawn_cross_crescent(parent: Node, pos: Vector2, radius: float, primary: Color, accent: Color = Color(1.0, 0.84, 0.34), dir_left: bool = false) -> void:
	if dir_left:
		spawn_crescent_slash(parent, pos, 2.56, radius, primary, radius * 0.20, 0.40)
		spawn_crescent_slash(parent, pos, -2.52, radius * 0.94, accent, radius * 0.17, 0.42)
		spawn_crescent_slash(parent, pos, 2.18, radius * 0.72, accent.lightened(0.18), radius * 0.13, 0.34)
	else:
		spawn_crescent_slash(parent, pos, -0.58, radius, primary, radius * 0.20, 0.40)
		spawn_crescent_slash(parent, pos, 2.52, radius * 0.94, accent, radius * 0.17, 0.42)
		spawn_crescent_slash(parent, pos, 0.96, radius * 0.72, accent.lightened(0.18), radius * 0.13, 0.34)
	spawn_shockwave(parent, pos, radius * 0.56, accent, 0.42, 1.0, 0.16, 2.3, 0.80)
	spawn_shockwave(parent, pos, radius * 0.36, primary, 0.32, 1.0, 0.22, 1.8, 0.68)
	spawn_star_flare(parent, pos + Vector2(0.0, 10.0), clampf(radius * 0.32, 22.0, 38.0), Color(1.0, 0.95, 0.72), 0.36, true)


func spawn_sparks(parent: Node, pos: Vector2, col: Color, count: int = 16, speed_min: float = 65.0, speed_max: float = 195.0, dir_angle: float = 0.0, spread: float = TAU, dur: float = 0.46, size_mult: float = 1.0) -> void:
	var layer := _get_particle_layer(parent)
	var streak_col := col.lightened(0.22)
	for i in count:
		var use_star := (i % 3 == 0)
		var ang := dir_angle + randf_range(-spread * 0.5, spread * 0.5)
		var dist := randf_range(speed_min, speed_max)
		var target := pos + Vector2(cos(ang), sin(ang)) * dist
		if use_star:
			var arm := randf_range(8.0, 15.0)
			var slot := layer.acquire_item()
			slot.p0 = pos
			slot.p1 = target
			slot.rot0 = ang
			slot.sz = Vector2.ONE * arm * 2.4 * size_mult
			slot.sc1 = 0.18
			slot.col = col.lightened(randf_range(0.12, 0.35))
			slot.base_a = 0.92
			slot.dur = randf_range(dur * 0.75, dur * 1.15)
			layer.add_item(slot)
		else:
			var slot := layer.acquire_item()
			slot.kind = 2
			slot.p0 = pos
			slot.p1 = target
			slot.rot0 = ang
			slot.sz = Vector2(randf_range(18.0, 38.0), randf_range(3.0, 6.0)) * size_mult
			slot.sc1 = 0.25
			slot.col = streak_col
			slot.base_a = 0.88
			slot.dur = randf_range(dur * 0.65, dur * 1.05)
			layer.add_item(slot)


func spawn_mandala(parent: Node, pos: Vector2, radius: float, primary: Color, accent: Color, duration: float, flat_y: float = 1.0, spin: float = 0.9, glyphs: PackedStringArray = PackedStringArray(), font: Font = null, z: int = 0) -> Control:
	var m_wrap := Control.new()
	m_wrap.position = pos
	m_wrap.scale = Vector2(0.15, 0.15 * flat_y)
	m_wrap.modulate.a = 0.0
	m_wrap.z_index = z
	m_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(m_wrap)

	var halo := TextureRect.new()
	halo.texture = get_soft_orb_tex()
	halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	halo.stretch_mode = TextureRect.STRETCH_SCALE
	halo.size = Vector2(radius * 2.3, radius * 2.3)
	halo.position = Vector2(-radius * 1.15, -radius * 1.15)
	halo.self_modulate = Color(primary.r, primary.g, primary.b, 0.30)
	halo.material = _get_add_mat()
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m_wrap.add_child(halo)

	var m := MandalaNode.new()
	m.build(radius, primary, accent, glyphs, font, spin)
	m.material = _get_add_mat()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m_wrap.add_child(m)

	var in_dur := minf(0.24, duration * 0.26)
	var out_dur := minf(0.30, duration * 0.28)
	var hold := maxf(0.10, duration - in_dur - out_dur)
	var t := m_wrap.create_tween()
	t.tween_property(m_wrap, "scale", Vector2(1.0, flat_y), in_dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(m_wrap, "modulate:a", 1.0, in_dur * 0.8)
	t.tween_interval(hold)
	t.tween_property(m_wrap, "scale", Vector2(1.16, 1.16 * flat_y), out_dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(m_wrap, "modulate:a", 0.0, out_dur)
	t.tween_callback(m_wrap.queue_free)
	return m_wrap


func spawn_celestial_beam(parent: Node, from_pt: Vector2, to_pt: Vector2, width: float, outer_col: Color, core_col: Color = Color(1.0, 0.98, 0.86), dur: float = 0.62, intensity: float = 0.78, z: int = 0, immediate: bool = false, top_fade: float = 0.14, bottom_fade: float = 0.16, taper_tip: float = 0.0) -> void:
	_get_shader_driver(parent).spawn_beam(parent, from_pt, to_pt, width, outer_col, core_col, dur, intensity, z, immediate, top_fade, bottom_fade, taper_tip)


func spawn_shield_dome(parent: Node, pos: Vector2, ground_y: float, glyphs: PackedStringArray, font: Font) -> void:
	var sap := Color(0.28, 0.76, 1.0)
	var gold := Color(1.0, 0.88, 0.46)
	# 1. Mandala proteksi + cincin pantulan safir ganda di lantai
	spawn_mandala(parent, Vector2(pos.x, ground_y), 96.0, sap, gold, 1.24, 0.34, 1.35, glyphs, font)
	spawn_shockwave(parent, Vector2(pos.x, ground_y), 70.0, sap, 0.52, 0.34, 0.16, 2.5, 0.86)
	spawn_shockwave(parent, Vector2(pos.x, ground_y), 52.0, gold, 0.62, 0.34, 0.18, 2.1, 0.74)

	# 2. Kubah perisai Fresnel halus (pooled node + single driver)
	_get_shader_driver(parent).spawn_dome(parent, pos, sap, gold)

	# 3. Cincin orbit ganda miring + cincin gelombang naik safir
	spawn_rising_ring(parent, Vector2(pos.x, ground_y), 118.0, 74.0, sap, 0.68, 0.06)
	for k in 2:
		var ring := TextureRect.new()
		ring.texture = get_ring_tex()
		ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ring.stretch_mode = TextureRect.STRETCH_SCALE
		ring.size = Vector2(174, 174)
		ring.pivot_offset = Vector2(87, 87)
		ring.position = pos - Vector2(87, 87)
		ring.rotation = -0.34 if k == 0 else 0.34
		ring.scale = Vector2(0.24, 0.08)
		ring.self_modulate = Color(sap.r, sap.g, sap.b, 0.90) if k == 0 else Color(gold.r, gold.g, gold.b, 0.90)
		ring.material = _get_add_mat()
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(ring)
		var t_ring := ring.create_tween()
		t_ring.tween_interval(float(k) * 0.06)
		t_ring.tween_property(ring, "scale", Vector2(1.22, 0.34), 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t_ring.parallel().tween_property(ring, "rotation", ring.rotation + (0.28 if k == 0 else -0.28), 0.26)
		t_ring.tween_property(ring, "rotation", ring.rotation + (0.76 if k == 0 else -0.76), 0.46).set_trans(Tween.TRANS_SINE)
		t_ring.tween_property(ring, "modulate:a", 0.0, 0.30)
		t_ring.tween_callback(ring.queue_free)

	# 4. 18 Kilau bintang pelindung naik (di-batch dalam 1 VFXParticleLayer!)
	var layer := _get_particle_layer(parent)
	for i in 18:
		var arm := randf_range(8.0, 15.0)
		var sx := pos.x + randf_range(-68.0, 68.0)
		var sy := ground_y - randf_range(4.0, 48.0)
		var slot := layer.acquire_item()
		slot.kind = 1 if i % 5 == 0 else 0
		slot.mode = 1
		slot.p0 = Vector2(sx, sy)
		slot.p1 = Vector2(sx, sy - randf_range(82.0, 136.0))
		slot.rot1 = randf_range(-0.6, 0.6)
		slot.sz = Vector2(arm * 2.4, arm * 2.4)
		slot.sc1 = 0.7
		slot.col = gold if i % 3 == 0 else Color(0.68, 0.94, 1.0)
		slot.base_a = 0.96
		slot.delay = randf_range(0.0, 0.24)
		slot.dur = randf_range(0.56, 0.86)
		slot.fade_in = 0.14
		slot.fade_out = 0.28
		layer.add_item(slot)

	spawn_star_flare(parent, pos + Vector2(0, -104), 24.0, Color(0.76, 0.95, 1.0), 0.42, true)


func spawn_heal_lotus(parent: Node, pos: Vector2, ground_y: float, glyphs: PackedStringArray, font: Font, bg_parent: Node = null, bg_z: int = 0) -> void:
	var jade := Color(0.28, 0.94, 0.56)
	var gold := Color(0.98, 0.92, 0.52)

	# 1. Pilar cahaya surgawi zamrud-emas lembut tepat di belakang karakter
	var beam_host: Node = bg_parent if bg_parent != null else parent
	spawn_celestial_beam(beam_host, Vector2(pos.x, -40.0), Vector2(pos.x, ground_y + 18.0), 74.0, jade, Color(0.92, 1.0, 0.88), 1.04, 0.72, bg_z, false, 0.14, 0.22)

	# 2. Mandala teratai ganda + 2 cincin pemulihan naik mengalir melewati tubuh
	spawn_mandala(parent, Vector2(pos.x, ground_y), 102.0, jade, gold, 1.24, 0.34, -0.95, glyphs, font)
	spawn_mandala(parent, Vector2(pos.x, ground_y - 2.0), 56.0, gold, Color(0.88, 1.0, 0.78), 1.12, 0.34, 1.45)
	spawn_shockwave(parent, Vector2(pos.x, ground_y), 62.0, jade, 0.58, 0.34, 0.15, 2.6, 0.82)
	spawn_shockwave(parent, Vector2(pos.x, ground_y), 48.0, gold, 0.72, 0.34, 0.12, 2.2, 0.76)
	spawn_rising_ring(parent, Vector2(pos.x, ground_y), 132.0, 72.0, jade, 0.76, 0.04)
	spawn_rising_ring(parent, Vector2(pos.x, ground_y), 146.0, 62.0, gold, 0.84, 0.18)

	# 3. 14 Kelopak Teratai spiral + 26 Kunang-kunang bintang zamrud-emas (SEMUA di-batch dalam 1 draw call!)
	var layer := _get_particle_layer(parent)
	for i in 14:
		var plen := randf_range(22.0, 32.0)
		var pw := randf_range(9.5, 14.0)
		var ang0 := float(i) * (TAU / 14.0)
		var rx := 68.0 + randf_range(-10.0, 16.0)
		var rot0 := ang0 * 0.4
		var rot1 := rot0 + randf_range(0.5, 1.1)
		var slot := layer.acquire_item()
		slot.kind = 3
		slot.p0 = Vector2(pos.x + cos(ang0) * rx * 0.45, ground_y - randf_range(0.0, 20.0))
		slot.p1 = Vector2(pos.x + cos(ang0 + 1.2) * rx, pos.y - randf_range(12.0, 52.0))
		slot.p2 = Vector2(pos.x + cos(ang0 + 2.4) * rx * 0.78, pos.y - randf_range(104.0, 158.0))
		slot.has_p2 = true
		slot.rot0 = rot0
		slot.rot1 = rot1
		slot.rot2 = rot1 + randf_range(1.2, 2.2)
		slot.sz = Vector2(pw * 2.2, plen * 1.25)
		slot.col = Color(0.38, 0.96, 0.62) if i % 2 == 0 else Color(0.84, 1.0, 0.66)
		slot.base_a = 0.94
		slot.delay = float(i) * 0.028
		slot.dur = 0.94
		layer.add_item(slot)

	for j in 26:
		var arm := randf_range(7.0, 15.0)
		var sx := pos.x + randf_range(-74.0, 74.0)
		var sy := ground_y - randf_range(0.0, 54.0)
		var slot := layer.acquire_item()
		slot.kind = 1 if j % 6 == 0 else 0
		slot.mode = 1
		slot.p0 = Vector2(sx, sy)
		slot.p1 = Vector2(sx + randf_range(-26.0, 26.0), sy - randf_range(98.0, 174.0))
		slot.rot1 = randf_range(-0.8, 0.8)
		slot.sz = Vector2(arm * 2.4, arm * 2.4)
		slot.sc1 = 0.75
		slot.col = gold if j % 2 == 0 else Color(0.56, 1.0, 0.72)
		slot.base_a = 0.96
		slot.delay = randf_range(0.0, 0.32)
		slot.dur = randf_range(0.64, 0.98)
		slot.fade_in = 0.16
		slot.fade_out = 0.34
		layer.add_item(slot)

	spawn_star_flare(parent, Vector2(pos.x, ground_y - 6.0), 26.0, Color(0.86, 1.0, 0.76), 0.46, true)


func spawn_cutin_atmosphere(layer_host: Node, angle: float, ribbon_cy: float, vkey: String, accent_col: Color) -> void:
	# Seluruh 12 garis kecepatan + 14 partikel elemen cut-in di-batch ke 1 VFXParticleLayer (1 draw call!)
	var layer := _get_particle_layer(layer_host)
	var dir := Vector2(cos(angle), sin(angle))

	for i in 12:
		var lw := randf_range(210.0, 460.0)
		var lh := randf_range(2.5, 6.0)
		var start_p := Vector2(randf_range(-380.0, 240.0) + lw * 0.5, ribbon_cy + randf_range(-132.0, 132.0))
		var travel := dir * randf_range(920.0, 1460.0)
		var dur := randf_range(0.34, 0.54)
		var slot := layer.acquire_item()
		slot.kind = 2
		slot.mode = 1
		slot.quad_out = true
		slot.p0 = start_p
		slot.p1 = start_p + travel
		slot.rot0 = angle
		slot.rot1 = angle
		slot.sz = Vector2(lw, lh)
		slot.col = accent_col
		slot.base_a = randf_range(0.32, 0.68)
		slot.delay = randf_range(0.0, 0.22)
		slot.dur = dur
		slot.fade_out = dur * 0.45
		layer.add_item(slot)

	var hi_col := accent_col.lightened(0.20)
	for j in 14:
		var dly := randf_range(0.04, 0.34)
		var dur := randf_range(0.46, 0.66)
		var start_p := Vector2(randf_range(120.0, 680.0), ribbon_cy + randf_range(-108.0, 108.0))
		var end_p := start_p + dir * randf_range(360.0, 740.0) + Vector2(0.0, randf_range(-26.0, 26.0))
		if vkey == "pulih" and j % 2 == 0:
			var r0 := randf_range(-0.8, 0.8)
			var slot := layer.acquire_item()
			slot.kind = 3
			slot.p0 = start_p
			slot.p1 = start_p.lerp(end_p, 0.5)
			slot.p2 = end_p
			slot.has_p2 = true
			slot.rot0 = r0
			slot.rot1 = r0 + randf_range(0.6, 1.2)
			slot.rot2 = r0 + randf_range(1.2, 2.4)
			slot.sz = Vector2(randf_range(15.0, 22.0), randf_range(20.0, 30.0))
			slot.col = Color(0.50, 1.0, 0.70)
			slot.base_a = 0.90
			slot.delay = dly
			slot.dur = dur
			layer.add_item(slot)
		else:
			var arm := randf_range(8.0, 16.0) if vkey != "pusaka" else randf_range(10.0, 20.0)
			var is8 := (vkey == "pusaka" and j % 3 == 0)
			var slot := layer.acquire_item()
			slot.kind = 1 if is8 else 0
			slot.mode = 1
			slot.quad_out = true
			slot.p0 = start_p
			slot.p1 = end_p
			slot.rot1 = randf_range(-1.0, 1.0)
			slot.sz = Vector2(arm * 2.4, arm * 2.4)
			slot.col = hi_col
			slot.base_a = 0.94
			slot.delay = dly
			slot.dur = dur
			slot.fade_in = 0.10
			slot.fade_out = 0.22
			layer.add_item(slot)


func spawn_pierce_thrust(parent: Node, from_pt: Vector2, to_pt: Vector2, primary: Color, accent: Color = Color(1.0, 0.96, 0.78), width: float = 28.0, dur: float = 0.24) -> void:
	# Kilasan tusukan tombak meruncing tajam seperti mata tombak (taper_tip=0.92, tanpa sabit/silang pedang!)
	var dir_v := to_pt - from_pt
	var ang := dir_v.angle() if dir_v.length_squared() > 1.0 else PI
	spawn_celestial_beam(parent, from_pt, to_pt, width * 0.72, primary, accent, dur, 0.94, 0, true, 0.12, 0.08, 0.92)
	spawn_star_flare(parent, to_pt, clampf(width * 0.46, 10.0, 17.0), accent, dur * 0.95, false)
	spawn_shockwave(parent, to_pt, width * 1.25, primary, dur * 1.15, 1.0, 0.22, 2.1, 0.78)
	spawn_sparks(parent, to_pt, accent, 14, 72.0, 215.0, ang, 0.75, 0.34)


func spawn_claw_rip(parent: Node, pos: Vector2, primary: Color, accent: Color = Color(1.0, 0.72, 0.42), radius: float = 96.0, dir_left: bool = true) -> void:
	# Tiga goresan cakar paralel ganas memakai sabit SDF halus (tajam tanpa membengkak!)
	var base_ang := 2.45 if dir_left else -0.62
	var perp := Vector2(-sin(base_ang), cos(base_ang))
	for idx in [-1, 0, 1]:
		var off := perp * float(idx) * 20.0
		var r_i := radius * (1.06 if idx == 0 else 0.92)
		var col_i := primary if idx == 0 else primary.lerp(accent, 0.35)
		spawn_crescent_slash(parent, pos + off, base_ang + float(idx) * 0.08, r_i, col_i, 20.0 if idx == 0 else 15.0, 0.32)
	spawn_sparks(parent, pos, primary.lightened(0.24), 22, 75.0, 235.0, base_ang, 1.35, 0.44)


func create_sigil_orb(glyph: String, pos: Vector2, col: Color, font: Font, ink_col: Color = Color(0.06, 0.03, 0.01)) -> Control:
	# Sigil aksara bercahaya elegan menggantikan kotak ColorRect polos yang kasar
	var sz := Vector2(56.0, 56.0)
	var holder := Control.new()
	holder.size = sz
	holder.pivot_offset = sz * 0.5
	holder.position = pos - sz * 0.5
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var halo := TextureRect.new()
	halo.texture = get_soft_orb_tex()
	halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	halo.stretch_mode = TextureRect.STRETCH_SCALE
	halo.size = Vector2(92.0, 92.0)
	halo.position = (sz - halo.size) * 0.5
	halo.self_modulate = Color(col.r, col.g, col.b, 0.74)
	halo.material = _get_add_mat()
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(halo)

	var ring := TextureRect.new()
	ring.texture = get_ring_tex()
	ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ring.stretch_mode = TextureRect.STRETCH_SCALE
	ring.size = Vector2(62.0, 62.0)
	ring.position = (sz - ring.size) * 0.5
	ring.self_modulate = Color(col.lightened(0.42).r, col.lightened(0.42).g, col.lightened(0.42).b, 0.90)
	ring.material = _get_add_mat()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(ring)

	var lbl := Label.new()
	lbl.text = glyph
	lbl.size = sz
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if font != null:
		lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", 28)
	lbl.add_theme_color_override("font_color", col.lightened(0.55))
	lbl.add_theme_color_override("font_outline_color", ink_col)
	lbl.add_theme_constant_override("outline_size", 6)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(lbl)
	return holder


func spawn_telegraph_glint(parent: Node, pos: Vector2, col: Color = Color(1.0, 0.26, 0.22), dur: float = 0.26) -> void:
	# Penanda aura bahaya di tubuh target sesaat sebelum serangan berat musuh (ala Reverse: 1999)
	var hi := col.lightened(0.32)
	spawn_celestial_beam(parent, pos + Vector2(0.0, -96.0), pos + Vector2(0.0, 74.0), 54.0, col, hi, dur, 0.52, 0, false)
	spawn_shockwave(parent, pos, 54.0, col, dur * 1.1, 1.0, 1.25, 0.32, 0.72)
	spawn_star_flare(parent, pos + Vector2(0.0, -16.0), 34.0, hi, dur * 1.05, false)
	var layer := _get_particle_layer(parent)
	for i in 8:
		var sx := pos.x + randf_range(-34.0, 34.0)
		var sy := pos.y + randf_range(12.0, 56.0)
		var slot := layer.acquire_item()
		slot.kind = 2
		slot.mode = 1
		slot.quad_out = true
		slot.p0 = Vector2(sx, sy)
		slot.p1 = Vector2(sx, sy - randf_range(58.0, 108.0))
		slot.rot0 = -PI * 0.5
		slot.rot1 = -PI * 0.5
		slot.sz = Vector2(randf_range(24.0, 44.0), randf_range(2.6, 4.5))
		slot.sc1 = 0.7
		slot.col = hi if i % 2 == 0 else col
		slot.base_a = 0.85
		slot.delay = randf_range(0.0, 0.06)
		slot.dur = dur
		slot.fade_in = 0.05
		slot.fade_out = dur * 0.45
		layer.add_item(slot)

func spawn_radial_speedlines(parent: Node, center: Vector2, col: Color, count: int = 34, r_in: float = 210.0, r_out: float = 760.0, dur: float = 0.55) -> void:
	# Goresan kecepatan anime radial dari titik fokus (Cut-In & Impact HANACARAKA, 1 GPU draw call!)
	var layer := _get_particle_layer(parent)
	var core_c := Color(1.0, 0.96, 0.80)
	for i in count:
		var ang := (float(i) / float(maxi(1, count))) * TAU + randf_range(-0.07, 0.07)
		var dir := Vector2.from_angle(ang)
		var start_r := randf_range(r_in * 0.82, r_in * 1.18)
		var end_r := randf_range(r_out * 0.85, r_out * 1.12)
		var d_i := randf_range(dur * 0.72, dur * 1.10)
		var slot := layer.acquire_item()
		slot.kind = 2
		slot.mode = 1
		slot.quad_out = true
		slot.p0 = center + dir * start_r
		slot.p1 = center + dir * end_r
		slot.rot0 = ang
		slot.rot1 = ang
		slot.sz = Vector2(randf_range(85.0, 210.0), randf_range(2.2, 6.2))
		slot.sc0 = 0.85
		slot.sc1 = 1.35
		slot.col = core_c if i % 4 == 0 else col
		slot.base_a = randf_range(0.55, 0.92)
		slot.delay = randf_range(0.0, 0.08)
		slot.dur = d_i
		slot.fade_in = 0.04
		slot.fade_out = d_i * 0.52
		layer.add_item(slot)

func spawn_rising_embers(parent: Node, x_min: float, x_max: float, y_base: float, col: Color, count: int = 26, rise_h: float = 340.0, dur: float = 1.65) -> void:
	# Bara cahaya keemasan yang melayang naik lembut di sepanjang kelir gerhana & pascabenturan
	var layer := _get_particle_layer(parent)
	var hi := Color(1.0, 0.95, 0.72)
	for i in count:
		var sx := randf_range(x_min, x_max)
		var sy := y_base + randf_range(-28.0, 32.0)
		var drift := randf_range(-46.0, 46.0)
		var d_i := randf_range(dur * 0.75, dur * 1.25)
		var is_petal := (i % 5 == 0)
		var slot := layer.acquire_item()
		slot.kind = 1 if is_petal else 0
		slot.mode = 1
		slot.p0 = Vector2(sx, sy)
		slot.p1 = Vector2(sx + drift, sy - randf_range(rise_h * 0.55, rise_h))
		slot.rot0 = randf_range(-0.6, 0.6)
		slot.rot1 = randf_range(-2.2, 2.2)
		slot.sz = Vector2.ONE * randf_range(12.0, 24.0)
		slot.sc0 = randf_range(0.65, 1.05)
		slot.sc1 = 0.25
		slot.col = hi if i % 3 == 0 else col
		slot.base_a = randf_range(0.50, 0.88)
		slot.delay = randf_range(0.0, 0.28)
		slot.dur = d_i
		slot.fade_in = 0.16
		slot.fade_out = d_i * 0.48
		layer.add_item(slot)
