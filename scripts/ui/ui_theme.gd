extends RefCounted
## Sistem desain visual Javanese Vintage Fantasy untuk seluruh antarmuka Legenda Aji Saka.

const COL_BG_DARK := Color(0.08, 0.065, 0.055, 1.0)
const COL_PANEL := Color(0.11, 0.09, 0.075, 0.94)
const COL_PANEL_DEEP := Color(0.07, 0.055, 0.048, 0.96)
const COL_PARCHMENT := Color(0.93, 0.87, 0.74, 1.0)
const COL_IVORY := Color(0.96, 0.92, 0.82, 1.0)
const COL_MUTED_TEXT := Color(0.75, 0.68, 0.56, 1.0)
const COL_GOLD := Color(0.84, 0.68, 0.34, 1.0)
const COL_GOLD_BRIGHT := Color(0.98, 0.86, 0.52, 1.0)
const COL_GOLD_DIM := Color(0.55, 0.43, 0.22, 0.85)
const COL_CRIMSON := Color(0.68, 0.16, 0.14, 1.0)
const COL_CRIMSON_DARK := Color(0.32, 0.09, 0.09, 0.95)
const COL_INK := Color(0.18, 0.11, 0.06, 1.0)
const COL_TEAL := Color(0.24, 0.48, 0.46, 1.0)

static var _vignette_cache: Dictionary = {}
static var _orb_tex_cache: GradientTexture2D = null
static var _empty_focus: StyleBoxEmpty = null
static var _btn_style_cache: Dictionary = {}

static func get_orb_texture() -> GradientTexture2D:
	if _orb_tex_cache == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.4), Color(1, 1, 1, 0)])
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		_orb_tex_cache = GradientTexture2D.new()
		_orb_tex_cache.gradient = g
		_orb_tex_cache.fill = GradientTexture2D.FILL_RADIAL
		_orb_tex_cache.fill_from = Vector2(0.5, 0.5)
		_orb_tex_cache.fill_to = Vector2(1.0, 0.5)
		_orb_tex_cache.width = 20
		_orb_tex_cache.height = 20
	return _orb_tex_cache

static func make_panel_style(bg: Color = COL_PANEL, border: Color = COL_GOLD_DIM, border_w: int = 2, radius: int = 6, pad: int = 18) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 4)
	return sb

static func style_button(btn: Button, bg: Color = COL_PANEL, border: Color = COL_GOLD, border_w: int = 2, radius: int = 4) -> void:
	if _empty_focus == null:
		_empty_focus = StyleBoxEmpty.new()
	var cache_key := "%x_%x_%d_%d" % [bg.to_rgba32(), border.to_rgba32(), border_w, radius]
	var states: Dictionary
	if _btn_style_cache.has(cache_key):
		states = _btn_style_cache[cache_key]
	else:
		states = {}
		for state_name in ["normal", "hover", "pressed", "disabled"]:
			var s := StyleBoxFlat.new()
			match state_name:
				"hover":
					s.bg_color = bg.lightened(0.14)
					s.border_color = COL_GOLD_BRIGHT
				"pressed":
					s.bg_color = bg.darkened(0.12)
					s.border_color = COL_GOLD_BRIGHT
				"disabled":
					s.bg_color = bg.darkened(0.45)
					s.border_color = Color(0.35, 0.3, 0.24, 0.5)
				_:
					s.bg_color = bg
					s.border_color = border
			s.set_border_width_all(border_w)
			s.set_corner_radius_all(radius)
			s.set_content_margin_all(10)
			states[state_name] = s
		_btn_style_cache[cache_key] = states
	for state_name in states:
		btn.add_theme_stylebox_override(state_name, states[state_name])
	btn.add_theme_stylebox_override("focus", _empty_focus)
	btn.add_theme_color_override("font_color", COL_IVORY)
	btn.add_theme_color_override("font_hover_color", COL_GOLD_BRIGHT)
	btn.add_theme_color_override("font_pressed_color", COL_GOLD_BRIGHT)
	btn.add_theme_color_override("font_disabled_color", Color(0.48, 0.44, 0.38))
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func play_ui_sfx(tree: SceneTree, sfx_id: String = "ui_click", jitter: float = 0.03) -> void:
	if tree == null or tree.root == null:
		return
	var am := tree.root.get_node_or_null("AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_id, jitter)

static func _run_btn_tween(btn: BaseButton, target_scale: Vector2, target_tint: Color, dur: float, with_tint: bool, trans: Tween.TransitionType = Tween.TRANS_QUAD) -> void:
	var old_tw: Tween = btn.get_meta("_ui_fx_tw") if btn.has_meta("_ui_fx_tw") else null
	if old_tw != null and old_tw.is_valid():
		old_tw.kill()
	if btn.size.x > 0.0 and btn.size.y > 0.0:
		btn.pivot_offset = btn.size * 0.5
	var tw := btn.create_tween().set_parallel(true)
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(btn, "scale", target_scale, dur).set_trans(trans).set_ease(Tween.EASE_OUT)
	if with_tint:
		tw.tween_property(btn, "modulate", target_tint, dur).set_trans(Tween.TRANS_SINE)
	btn.set_meta("_ui_fx_tw", tw)

static func attach_button_fx(btn: BaseButton, hover_scale: float = 1.03, press_scale: float = 0.97, hover_tint: Color = Color(1.14, 1.09, 1.02), with_click_sfx: bool = false, with_tint: bool = true) -> void:
	if btn == null or btn.has_meta("_ui_fx"):
		return
	btn.set_meta("_ui_fx", true)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if btn.size.x > 0.0 and btn.size.y > 0.0:
		btn.pivot_offset = btn.size * 0.5
	btn.resized.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
	)
	btn.mouse_entered.connect(func() -> void:
		if btn.disabled:
			return
		_run_btn_tween(btn, Vector2(hover_scale, hover_scale), hover_tint, 0.10, with_tint, Tween.TRANS_QUAD)
	)
	btn.mouse_exited.connect(func() -> void:
		_run_btn_tween(btn, Vector2.ONE, Color.WHITE, 0.12, with_tint, Tween.TRANS_QUAD)
	)
	btn.button_down.connect(func() -> void:
		if btn.disabled:
			return
		_run_btn_tween(btn, Vector2(press_scale, press_scale), hover_tint, 0.06, with_tint, Tween.TRANS_QUAD)
	)
	btn.button_up.connect(func() -> void:
		var hovered := not btn.disabled and btn.is_hovered()
		var s := hover_scale if hovered else 1.0
		_run_btn_tween(btn, Vector2(s, s), hover_tint if hovered else Color.WHITE, 0.09, with_tint, Tween.TRANS_QUAD)
	)
	if with_click_sfx:
		btn.pressed.connect(func() -> void:
			# Mainkan klik bahkan bila handler tombol langsung menonaktifkannya (mis. Hapus Slot / Akhiri Giliran).
			play_ui_sfx(btn.get_tree(), "ui_click", 0.03)
			if btn.disabled:
				_run_btn_tween(btn, Vector2.ONE, Color.WHITE, 0.09, with_tint, Tween.TRANS_QUAD)
		)

static func make_ornament_divider(width: float = 280.0, col: Color = COL_GOLD_DIM) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(width, 14)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var mid := Vector2(c.size.x * 0.5, c.size.y * 0.5)
		c.draw_line(Vector2(0, mid.y), Vector2(mid.x - 14.0, mid.y), col, 1.5)
		c.draw_line(Vector2(mid.x + 14.0, mid.y), Vector2(c.size.x, mid.y), col, 1.5)
		var diamond := PackedVector2Array([
			mid + Vector2(0, -5), mid + Vector2(7, 0), mid + Vector2(0, 5), mid + Vector2(-7, 0)
		])
		c.draw_colored_polygon(diamond, COL_GOLD)
	)
	return c

static func add_vignette(parent: Node, strength: float = 0.52, z: int = 30, tint: Color = Color(0.05, 0.03, 0.015)) -> TextureRect:
	var key := "%d_%x" % [int(round(strength * 100.0)), tint.to_rgba32()]
	var vg: GradientTexture2D
	if _vignette_cache.has(key):
		vg = _vignette_cache[key]
	else:
		vg = GradientTexture2D.new()
		var gr := Gradient.new()
		gr.colors = PackedColorArray([Color(tint.r, tint.g, tint.b, 0.0), Color(tint.r, tint.g, tint.b, strength * 0.42), Color(tint.r, tint.g, tint.b, strength)])
		gr.offsets = PackedFloat32Array([0.40, 0.78, 1.0])
		vg.gradient = gr
		vg.fill = GradientTexture2D.FILL_RADIAL
		vg.fill_from = Vector2(0.5, 0.5)
		vg.fill_to = Vector2(1.0, 0.5)
		vg.width = 64
		vg.height = 64
		_vignette_cache[key] = vg
	var vr := TextureRect.new()
	vr.texture = vg
	vr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vr.stretch_mode = TextureRect.STRETCH_SCALE
	vr.size = Vector2(1280, 720)
	vr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vr.z_index = z
	parent.add_child(vr)
	return vr

static func add_ambient_particles(parent: Node, col: Color, amount: int = 32, dir: Vector2 = Vector2(0.2, -1.0), speed_min: float = 8.0, speed_max: float = 22.0, z: int = 20) -> CPUParticles2D:
	var em := CPUParticles2D.new()
	em.texture = get_orb_texture()
	em.position = Vector2(640, 360)
	em.z_index = z
	em.amount = amount
	em.lifetime = 8.5
	em.preprocess = 6.0
	em.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	em.emission_rect_extents = Vector2(650, 370)
	em.direction = dir.normalized()
	em.spread = 35.0
	em.initial_velocity_min = maxf(12.0, speed_min)
	em.initial_velocity_max = maxf(24.0, speed_max)
	em.gravity = Vector2.ZERO
	em.scale_amount_min = 0.22
	em.scale_amount_max = 0.58
	em.color = col
	parent.add_child(em)
	return em

static func attach_modal_input_shield(ctrl: Control) -> void:
	## Menahan roda mouse & gestur touchpad (Pan/Magnify) pada overlay agar tidak bocor ke _unhandled_input scene di bawahnya.
	if ctrl == null:
		return
	ctrl.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
				ctrl.accept_event()
		elif ev is InputEventPanGesture or ev is InputEventMagnifyGesture:
			ctrl.accept_event()
	)
