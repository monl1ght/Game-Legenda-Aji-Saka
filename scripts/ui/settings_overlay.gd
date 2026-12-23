extends Control
## Overlay Pengaturan bergaya Jawa Klasik — memakai bingkai ornamen resmi panel_pengaturan.png,
## tombol btn_simpan_tutup.png, slider emas kustom ber-medalion, toggle switch layar penuh animatif,
## animasi masuk/keluar halus, serta berfungsi penuh saat jeda (PROCESS_MODE_ALWAYS).

const UITheme = preload("res://scripts/ui/ui_theme.gd")

const TEX_PANEL := "res://assets/ui/panel_pengaturan.png"
const TEX_BTN_SAVE := "res://assets/ui/btn_simpan_tutup.png"

signal closed

var _dim: ColorRect
var _panel_root: Control
var _panel_base_pos := Vector2.ZERO
var _save_wrap: Control
var _save_img: TextureRect
var _save_hovered := false
var _save_pressed := false
var _save_hover_val := 0.0

var _reset_wrap: Control
var _reset_btn: Button
var _reset_bg_sb: StyleBoxFlat
var _reset_lbl: Label
var _reset_icon_rect: TextureRect
var _reset_hovered := false
var _reset_pressed := false
var _reset_hover_val := 0.0
var _reset_hover_dirty := true
var _reset_enabled := true

var _slider_controls := {}
var _slider_val_labels := {}
var _status_lbl: Label
var _status_tw: Tween

var _fs_on := false
var _fs_anim := 0.0
var _fs_switch: Control
var _fs_val_lbl: Label

var _closing := false
var _sfx_preview_cooldown := 0.0
var _save_hover_dirty := true
var _toggle_track_sb: StyleBoxFlat
var _toggle_glow_sb: StyleBoxFlat

static var _grabber_norm_cache: ImageTexture = null
static var _grabber_hover_cache: ImageTexture = null
static var _reset_icon_cache: ImageTexture = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.attach_modal_input_shield(self)
	z_index = 120
	var gm := get_node_or_null("/root/Game")
	if gm:
		theme = gm.make_theme()

	if _grabber_norm_cache == null:
		_grabber_norm_cache = _make_gold_grabber(false)
	if _grabber_hover_cache == null:
		_grabber_hover_cache = _make_gold_grabber(true)
	if _reset_icon_cache == null:
		_reset_icon_cache = _make_reset_icon()
	_toggle_track_sb = StyleBoxFlat.new()
	_toggle_track_sb.set_border_width_all(2)
	_toggle_glow_sb = StyleBoxFlat.new()

	# 1. Backdrop gelap hangat (klik area luar untuk simpan & tutup)
	_dim = ColorRect.new()
	_dim.color = Color(0.03, 0.018, 0.014, 0.0)
	_dim.size = size
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_save_and_close()
	)
	UITheme.attach_modal_input_shield(_dim)
	add_child(_dim)

	# 2. Kontainer utama bingkai ornamen PENGATURAN (780 x 520, tepat 3:2 sesuai aset 1008x672)
	var has_panel := ResourceLoader.exists(TEX_PANEL)
	var panel_tex: Texture2D = load(TEX_PANEL) if has_panel else null
	var pw := 780.0
	var ph := pw * (panel_tex.get_size().y / panel_tex.get_size().x) if panel_tex != null else 520.0
	_panel_base_pos = Vector2((1280.0 - pw) * 0.5, (720.0 - ph) * 0.5)

	_panel_root = Control.new()
	_panel_root.size = Vector2(pw, ph)
	_panel_root.position = _panel_base_pos + Vector2(0.0, 14.0)
	_panel_root.pivot_offset = Vector2(pw * 0.5, ph * 0.5)
	_panel_root.scale = Vector2(0.93, 0.93)
	_panel_root.modulate.a = 0.0
	_panel_root.mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.attach_modal_input_shield(_panel_root)
	add_child(_panel_root)

	if panel_tex != null:
		# Bayangan jatuh lembut di belakang bingkai ornamen
		var sh := TextureRect.new()
		sh.texture = panel_tex
		sh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sh.stretch_mode = TextureRect.STRETCH_SCALE
		sh.position = Vector2(0.0, 9.0)
		sh.size = Vector2(pw, ph)
		sh.modulate = Color(0.0, 0.0, 0.0, 0.52)
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel_root.add_child(sh)

		var frame := TextureRect.new()
		frame.texture = panel_tex
		frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.stretch_mode = TextureRect.STRETCH_SCALE
		frame.size = Vector2(pw, ph)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel_root.add_child(frame)
	else:
		var fb := Panel.new()
		fb.size = Vector2(pw, ph)
		fb.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.24, 0.07, 0.07, 0.96), UITheme.COL_GOLD, 3, 12, 20))
		fb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel_root.add_child(fb)

	# 3. Daftar Baris Pengaturan (berada persis di ruang aman di bawah kepala PENGATURAN & bebas ornamen sudut)
	var content := VBoxContainer.new()
	content.position = Vector2(76.0, 118.0)
	content.size = Vector2(pw - 152.0, 246.0)
	content.add_theme_constant_override("separation", 6)
	_panel_root.add_child(content)

	var sm := get_node_or_null("/root/SaveManager")
	var s: Dictionary = sm.settings if sm else {}

	_add_slider_row(content, "master_volume", "Volume Utama", float(s.get("master_volume", 0.85)), 0.0, 1.0, 0.05, func(v: float) -> void:
		if sm:
			sm.settings["master_volume"] = v
			sm.apply_settings()
			_play_preview_click()
		_sync_reset_btn_state()
	, true)

	_add_slider_row(content, "bgm_volume", "Musik Gamelan (BGM)", float(s.get("bgm_volume", 0.75)), 0.0, 1.0, 0.05, func(v: float) -> void:
		if sm:
			sm.settings["bgm_volume"] = v
			sm.apply_settings()
		_sync_reset_btn_state()
	, true)

	_add_slider_row(content, "sfx_volume", "Efek Suara & Ambience", float(s.get("sfx_volume", 0.80)), 0.0, 1.0, 0.05, func(v: float) -> void:
		if sm:
			sm.settings["sfx_volume"] = v
			sm.apply_settings()
			_play_preview_click()
		_sync_reset_btn_state()
	, true)

	_add_slider_row(content, "vo_volume", "Volume Dialog", float(s.get("vo_volume", 0.50)), 0.0, 1.0, 0.05, func(v: float) -> void:
		if sm:
			sm.settings["vo_volume"] = v
			sm.apply_settings()
		_sync_reset_btn_state()
	, true)

	_add_fullscreen_row(content, bool(s.get("fullscreen", true)), sm)

	# 3b. Label umpan balik lembut tepat di tengah celah atas tombol bawah (tidak menggeser layout)
	_status_lbl = Label.new()
	_status_lbl.position = Vector2(76.0, 371.0)
	_status_lbl.size = Vector2(pw - 152.0, 22.0)
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 14)
	_status_lbl.add_theme_color_override("font_color", Color(0.98, 0.86, 0.52))
	_status_lbl.add_theme_color_override("font_shadow_color", Color(0.06, 0.02, 0.02, 0.90))
	_status_lbl.add_theme_constant_override("shadow_offset_x", 1)
	_status_lbl.add_theme_constant_override("shadow_offset_y", 1)
	_status_lbl.modulate.a = 0.0
	_status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel_root.add_child(_status_lbl)

	# 4. Deret Tombol Bawah Profesional: Reset Default (sekunder kiri) + SIMPAN & TUTUP (utama kanan)
	_build_footer_buttons(pw, ph)
	_sync_reset_btn_state()

	# 5. Animasi masuk halus (mengikuti PROCESS_MODE_ALWAYS)
	var tw := create_tween().set_parallel(true)
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_dim, "color:a", 0.74, 0.24).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_panel_root, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_panel_root, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_panel_root, "position", _panel_base_pos, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _play_preview_click() -> void:
	if _sfx_preview_cooldown > 0.0:
		return
	_sfx_preview_cooldown = 0.14
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx("ui_click")

func _add_slider_row(parent: VBoxContainer, key: String, label_text: String, val: float, min_v: float, max_v: float, step_v: float, cb: Callable, with_divider: bool) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 38)
	row.add_theme_constant_override("separation", 18)
	row.alignment = BoxContainer.ALIGNMENT_CENTER

	var l := Label.new()
	l.text = label_text
	l.custom_minimum_size = Vector2(236, 0)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 19)
	l.add_theme_color_override("font_color", Color(0.97, 0.93, 0.83))
	l.add_theme_color_override("font_shadow_color", Color(0.06, 0.02, 0.02, 0.85))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 2)
	row.add_child(l)

	var sl := HSlider.new()
	sl.min_value = min_v
	sl.max_value = max_v
	sl.step = step_v
	sl.value = val
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sl.custom_minimum_size = Vector2(0, 28)
	sl.focus_mode = Control.FOCUS_NONE
	sl.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_style_gold_slider(sl)
	row.add_child(sl)

	var vl := Label.new()
	vl.custom_minimum_size = Vector2(64, 0)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	vl.text = "%d%%" % int(round(val * 100.0)) if max_v <= 1.0 else "%.1fx" % val
	vl.add_theme_font_size_override("font_size", 19)
	vl.add_theme_color_override("font_color", Color(0.98, 0.82, 0.42))
	vl.add_theme_color_override("font_shadow_color", Color(0.06, 0.02, 0.02, 0.85))
	vl.add_theme_constant_override("shadow_offset_x", 1)
	vl.add_theme_constant_override("shadow_offset_y", 2)
	row.add_child(vl)

	sl.value_changed.connect(func(nv: float) -> void:
		vl.text = "%d%%" % int(round(nv * 100.0)) if max_v <= 1.0 else "%.1fx" % nv
		cb.call(nv)
	)
	_slider_controls[key] = sl
	_slider_val_labels[key] = vl
	parent.add_child(row)

	if with_divider:
		var div := ColorRect.new()
		div.custom_minimum_size = Vector2(0, 1)
		div.color = Color(0.86, 0.66, 0.28, 0.14)
		div.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(div)

func _add_fullscreen_row(parent: VBoxContainer, initial_on: bool, sm: Node) -> void:
	_fs_on = initial_on
	_fs_anim = 1.0 if _fs_on else 0.0

	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 42)
	row.add_theme_constant_override("separation", 18)
	row.alignment = BoxContainer.ALIGNMENT_CENTER

	var lbl := Label.new()
	lbl.text = "Mode Layar Penuh"
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 19)
	lbl.add_theme_color_override("font_color", Color(0.97, 0.93, 0.83))
	lbl.add_theme_color_override("font_shadow_color", Color(0.06, 0.02, 0.02, 0.85))
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	row.add_child(lbl)

	# Custom royal gold pill toggle switch (66 x 30 px)
	_fs_switch = Control.new()
	_fs_switch.custom_minimum_size = Vector2(66, 30)
	_fs_switch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fs_switch.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_fs_switch.draw.connect(_draw_gold_toggle)
	_fs_switch.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_fs_on = not _fs_on
			_update_fs_label()
			var am := get_node_or_null("/root/AudioManager")
			if am:
				am.play_sfx("ui_click")
			if sm:
				sm.settings["fullscreen"] = _fs_on
				sm.apply_settings()
			_sync_reset_btn_state()
	)
	row.add_child(_fs_switch)

	_fs_val_lbl = Label.new()
	_fs_val_lbl.custom_minimum_size = Vector2(64, 0)
	_fs_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fs_val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fs_val_lbl.add_theme_font_size_override("font_size", 18)
	_fs_val_lbl.add_theme_color_override("font_shadow_color", Color(0.06, 0.02, 0.02, 0.85))
	_fs_val_lbl.add_theme_constant_override("shadow_offset_x", 1)
	_fs_val_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_update_fs_label()
	row.add_child(_fs_val_lbl)

	parent.add_child(row)

func _update_fs_label() -> void:
	if _fs_val_lbl == null:
		return
	_fs_val_lbl.text = "Aktif" if _fs_on else "Mati"
	_fs_val_lbl.add_theme_color_override(
		"font_color",
		Color(0.98, 0.82, 0.42) if _fs_on else Color(0.76, 0.68, 0.56)
	)

func _draw_gold_toggle() -> void:
	if _fs_switch == null:
		return
	var w := _fs_switch.size.x
	var h := _fs_switch.size.y
	var r := h * 0.5
	var t := _fs_anim

	# Latar pill toggle (mahoni gelap -> emas-krimson menyala)
	var track_off := Color(0.11, 0.035, 0.035, 0.96)
	var track_on := Color(0.58, 0.38, 0.11, 0.98)
	var border_off := Color(0.55, 0.39, 0.18, 0.85)
	var border_on := Color(1.0, 0.85, 0.44, 1.0)
	var track_col := track_off.lerp(track_on, t)
	var border_col := border_off.lerp(border_on, t)

	_toggle_track_sb.bg_color = track_col
	_toggle_track_sb.border_color = border_col
	_toggle_track_sb.set_corner_radius_all(int(r))
	_fs_switch.draw_style_box(_toggle_track_sb, Rect2(Vector2.ZERO, Vector2(w, h)))

	# Pendar kilau emas halus di sisi kiri saat Aktif
	if t > 0.02:
		var glow_w := maxf(0.0, (w - 8.0) * t)
		_toggle_glow_sb.bg_color = Color(0.95, 0.74, 0.28, 0.36 * t)
		_toggle_glow_sb.set_corner_radius_all(int(r - 3.0))
		_fs_switch.draw_style_box(_toggle_glow_sb, Rect2(Vector2(3.0, 3.0), Vector2(glow_w, h - 6.0)))

	# Medalion knob emas mengilap yang meluncur mulus
	var knob_x := lerpf(r, w - r, t)
	var center := Vector2(knob_x, r)
	_fs_switch.draw_circle(center + Vector2(0.0, 1.5), 11.2, Color(0.04, 0.015, 0.01, 0.55))
	_fs_switch.draw_circle(center, 10.6, Color(0.58, 0.36, 0.10))
	_fs_switch.draw_circle(center, 9.2, Color(0.92, 0.72, 0.28).lerp(Color(1.0, 0.88, 0.50), t))
	_fs_switch.draw_circle(center + Vector2(-1.4, -1.6), 4.6, Color(1.0, 0.96, 0.78, 0.72))

func _style_gold_slider(sl: HSlider) -> void:
	# Track latar gelap mahoni berbingkai perunggu
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.10, 0.032, 0.032, 0.96)
	bg.border_color = Color(0.52, 0.36, 0.16, 0.80)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(5)
	bg.content_margin_top = 4
	bg.content_margin_bottom = 4
	sl.add_theme_stylebox_override("slider", bg)

	# Area terisi warna emas antik berkilau
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.84, 0.62, 0.20, 0.96)
	fill.border_color = Color(1.0, 0.90, 0.56, 0.88)
	fill.border_width_top = 1
	fill.border_width_bottom = 1
	fill.border_width_left = 1
	fill.set_corner_radius_all(5)
	fill.content_margin_top = 4
	fill.content_margin_bottom = 4
	sl.add_theme_stylebox_override("grabber_area", fill)

	var fill_hi := fill.duplicate() as StyleBoxFlat
	fill_hi.bg_color = Color(0.96, 0.76, 0.30, 1.0)
	fill_hi.border_color = Color(1.0, 0.96, 0.72, 1.0)
	sl.add_theme_stylebox_override("grabber_area_highlight", fill_hi)

	sl.add_theme_icon_override("grabber", _grabber_norm_cache)
	sl.add_theme_icon_override("grabber_highlight", _grabber_hover_cache)
	sl.add_theme_icon_override("grabber_disabled", _grabber_norm_cache)

func _make_gold_grabber(hovered: bool) -> ImageTexture:
	# Buat medalion emas anti-aliased 26x26 secara prosedural agar selaras dengan ornamen emas panel
	var sz := 26
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c := Vector2(sz * 0.5 - 0.5, sz * 0.5 - 0.5)
	for y in sz:
		for x in sz:
			var p := Vector2(x, y) - c
			var d := p.length()
			# Bayangan luar lembut
			if d > 12.2:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var edge_a := clampf((12.0 - d) * 1.15, 0.0, 1.0)
			if d > 10.2:
				img.set_pixel(x, y, Color(0.06, 0.02, 0.015, edge_a * 0.65))
			elif d > 8.6:
				# Pinggiran ukiran perunggu gelap
				img.set_pixel(x, y, Color(0.42, 0.24, 0.07, 1.0))
			else:
				# Permukaan medalion emas dengan gradasi bevel & pantulan cahaya atas-kiri
				var grad := clampf(0.5 - (p.x * 0.35 + p.y * 0.65) / 14.0, 0.0, 1.0)
				var base_lo := Color(0.76, 0.50, 0.14) if not hovered else Color(0.88, 0.62, 0.18)
				var base_hi := Color(1.0, 0.90, 0.52) if not hovered else Color(1.0, 0.96, 0.72)
				var col := base_lo.lerp(base_hi, grad)
				# Inti wajik emas kecil di tengah medalion
				var manhattan := absf(p.x) + absf(p.y)
				if manhattan < 4.4:
					var core_mix := clampf((4.4 - manhattan) * 0.65, 0.0, 1.0)
					var core_col := Color(0.45, 0.12, 0.08) if not hovered else Color(0.62, 0.18, 0.10)
					if manhattan < 2.2:
						core_col = Color(1.0, 0.93, 0.66)
					col = col.lerp(core_col, core_mix)
				img.set_pixel(x, y, Color(col.r, col.g, col.b, 1.0))
	return ImageTexture.create_from_image(img)

func _make_reset_icon() -> ImageTexture:
	# Ikon panah melingkar emas 2x supersampled (44x44 -> 22x22) agar tajam & jelas terbaca sebagai Reset
	var sz := 44
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c := Vector2(22.0, 23.0)
	var r_mid := 13.0
	var half_w := 2.45
	# Kepala panah tegas di kiri-atas mengarah berlawanan jarum jam (ke bawah-kiri, tepat di ujung busur)
	var tip := Vector2(9.2, 16.4)
	var p1 := Vector2(8.0, 7.6)
	var p2 := Vector2(17.4, 13.8)
	for y in sz:
		for x in sz:
			var pt := Vector2(x + 0.5, y + 0.5)
			var rel := pt - c
			var d := rel.length()
			var ang := atan2(rel.y, rel.x) # -PI..PI; 0=+X, -PI/2=atas, +-PI=kiri
			# Busur 255 derajat dari sudut atas-kiri (-2.30 rad) memutar searah jarum jam sampai bawah-kiri (+2.55 rad)
			var in_arc := (ang >= -2.18 and ang <= 2.68)
			var a := 0.0
			if in_arc:
				var ring_d := absf(d - r_mid)
				a = clampf((half_w + 1.0 - ring_d) * 0.9, 0.0, 1.0)
			# Ujung membulat halus di ekor busur (+2.68 rad)
			var tail_pt := c + Vector2(cos(2.68), sin(2.68)) * r_mid
			var tail_a := clampf((half_w + 0.9 - pt.distance_to(tail_pt)) * 0.9, 0.0, 1.0)
			a = maxf(a, tail_a)
			# Segitiga kepala panah tegas dengan anti-alias tepi
			var d1 := (pt.x - p1.x) * (tip.y - p1.y) - (pt.y - p1.y) * (tip.x - p1.x)
			var d2 := (pt.x - p2.x) * (p1.y - p2.y) - (pt.y - p2.y) * (p1.x - p2.x)
			var d3 := (pt.x - tip.x) * (p2.y - tip.y) - (pt.y - tip.y) * (p2.x - tip.x)
			var has_neg := (d1 < 0.0) or (d2 < 0.0) or (d3 < 0.0)
			var has_pos := (d1 > 0.0) or (d2 > 0.0) or (d3 > 0.0)
			if not (has_neg and has_pos):
				a = 1.0
			if a > 0.01:
				var grad := clampf(1.0 - float(y) / float(sz), 0.0, 1.0)
				var col := Color(0.84, 0.64, 0.24).lerp(Color(1.0, 0.93, 0.64), grad)
				img.set_pixel(x, y, Color(col.r, col.g, col.b, a))
	img.resize(22, 22, Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)

func _build_footer_buttons(pw: float, ph: float) -> void:
	var has_tex := ResourceLoader.exists(TEX_BTN_SAVE)
	var btex: Texture2D = load(TEX_BTN_SAVE) if has_tex else null
	var save_w := 276.0
	var save_h := save_w * (btex.get_size().y / btex.get_size().x) if btex != null else 58.0
	var reset_w := 214.0
	var reset_h := 48.0
	var gap := 20.0
	var total_w := reset_w + gap + save_w
	var start_x := (pw - total_w) * 0.5
	var save_y := ph - save_h - 62.0
	var reset_y := save_y + (save_h - reset_h) * 0.5

	# --- Tombol Sekunder: Reset Default (kiri) ---
	_reset_wrap = Control.new()
	_reset_wrap.position = Vector2(start_x, reset_y)
	_reset_wrap.size = Vector2(reset_w, reset_h)
	_reset_wrap.pivot_offset = Vector2(reset_w * 0.5, reset_h * 0.5)
	_panel_root.add_child(_reset_wrap)

	var reset_panel := Panel.new()
	reset_panel.size = Vector2(reset_w, reset_h)
	reset_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reset_bg_sb = StyleBoxFlat.new()
	_reset_bg_sb.bg_color = Color(0.15, 0.048, 0.042, 0.96)
	_reset_bg_sb.border_color = Color(0.76, 0.56, 0.24, 0.92)
	_reset_bg_sb.set_border_width_all(2)
	_reset_bg_sb.set_corner_radius_all(10)
	_reset_bg_sb.shadow_color = Color(0.02, 0.008, 0.006, 0.45)
	_reset_bg_sb.shadow_size = 5
	_reset_bg_sb.shadow_offset = Vector2(0.0, 3.0)
	reset_panel.add_theme_stylebox_override("panel", _reset_bg_sb)
	_reset_wrap.add_child(reset_panel)

	var inner_frame := Panel.new()
	inner_frame.position = Vector2(4.0, 4.0)
	inner_frame.size = Vector2(reset_w - 8.0, reset_h - 8.0)
	inner_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner_sb := StyleBoxFlat.new()
	inner_sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	inner_sb.border_color = Color(0.95, 0.78, 0.42, 0.24)
	inner_sb.set_border_width_all(1)
	inner_sb.set_corner_radius_all(7)
	inner_frame.add_theme_stylebox_override("panel", inner_sb)
	_reset_wrap.add_child(inner_frame)

	# Aksen wajik emas mini di sisi kiri & kanan agar menyatu dengan ornamen keraton tombol SIMPAN & TUTUP
	var ornament := Control.new()
	ornament.size = Vector2(reset_w, reset_h)
	ornament.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ornament.draw.connect(func() -> void:
		var dc := Color(0.95, 0.78, 0.38, 0.78)
		var cy := reset_h * 0.5
		for dx: float in [13.0, reset_w - 13.0]:
			var pts := PackedVector2Array([
				Vector2(dx, cy - 3.6), Vector2(dx + 3.6, cy),
				Vector2(dx, cy + 3.6), Vector2(dx - 3.6, cy),
			])
			ornament.draw_colored_polygon(pts, dc)
	)
	_reset_wrap.add_child(ornament)

	var rhb := HBoxContainer.new()
	rhb.size = Vector2(reset_w, reset_h)
	rhb.alignment = BoxContainer.ALIGNMENT_CENTER
	rhb.add_theme_constant_override("separation", 8)
	rhb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reset_wrap.add_child(rhb)

	_reset_icon_rect = TextureRect.new()
	_reset_icon_rect.texture = _reset_icon_cache
	_reset_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_reset_icon_rect.custom_minimum_size = Vector2(21.0, 21.0)
	_reset_icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_reset_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_reset_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_reset_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rhb.add_child(_reset_icon_rect)

	_reset_lbl = Label.new()
	_reset_lbl.text = "Reset Default"
	_reset_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_reset_lbl.add_theme_font_size_override("font_size", 16)
	_reset_lbl.add_theme_color_override("font_color", Color(0.95, 0.89, 0.76))
	_reset_lbl.add_theme_color_override("font_shadow_color", Color(0.05, 0.015, 0.012, 0.88))
	_reset_lbl.add_theme_constant_override("shadow_offset_x", 1)
	_reset_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_reset_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rhb.add_child(_reset_lbl)

	_reset_btn = Button.new()
	_reset_btn.size = Vector2(reset_w, reset_h)
	_reset_btn.flat = true
	_reset_btn.text = ""
	_reset_btn.focus_mode = Control.FOCUS_NONE
	_reset_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_reset_btn.mouse_entered.connect(func() -> void:
		if _reset_enabled:
			_reset_hovered = true
			_reset_hover_dirty = true
	)
	_reset_btn.mouse_exited.connect(func() -> void:
		_reset_hovered = false
		_reset_pressed = false
		_reset_hover_dirty = true
	)
	_reset_btn.button_down.connect(func() -> void:
		if _reset_enabled:
			_reset_pressed = true
			_reset_hover_dirty = true
	)
	_reset_btn.button_up.connect(func() -> void:
		_reset_pressed = false
		_reset_hover_dirty = true
	)
	_reset_btn.pressed.connect(_on_reset_default)
	_reset_wrap.add_child(_reset_btn)

	# --- Tombol Utama: SIMPAN & TUTUP (kanan) ---
	_save_wrap = Control.new()
	_save_wrap.position = Vector2(start_x + reset_w + gap, save_y)
	_save_wrap.size = Vector2(save_w, save_h)
	_save_wrap.pivot_offset = Vector2(save_w * 0.5, save_h * 0.5)
	_panel_root.add_child(_save_wrap)

	if btex != null:
		var bsh := TextureRect.new()
		bsh.texture = btex
		bsh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		bsh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bsh.stretch_mode = TextureRect.STRETCH_SCALE
		bsh.position = Vector2(0.0, 4.0)
		bsh.size = Vector2(save_w, save_h)
		bsh.modulate = Color(0.0, 0.0, 0.0, 0.45)
		bsh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_save_wrap.add_child(bsh)

		_save_img = TextureRect.new()
		_save_img.texture = btex
		_save_img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_save_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_save_img.stretch_mode = TextureRect.STRETCH_SCALE
		_save_img.size = Vector2(save_w, save_h)
		_save_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_save_wrap.add_child(_save_img)

	var btn := Button.new()
	btn.size = Vector2(save_w, save_h)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if btex != null:
		btn.flat = true
		btn.text = ""
	else:
		btn.text = "SIMPAN & TUTUP"
		UITheme.style_button(btn, UITheme.COL_CRIMSON_DARK, UITheme.COL_GOLD, 2)

	btn.mouse_entered.connect(func() -> void:
		_save_hovered = true
		_save_hover_dirty = true
	)
	btn.mouse_exited.connect(func() -> void:
		_save_hovered = false
		_save_pressed = false
		_save_hover_dirty = true
	)
	btn.button_down.connect(func() -> void:
		_save_pressed = true
		_save_hover_dirty = true
	)
	btn.button_up.connect(func() -> void:
		_save_pressed = false
		_save_hover_dirty = true
	)
	btn.pressed.connect(_save_and_close)
	_save_wrap.add_child(btn)

func _sync_reset_btn_state() -> void:
	var sm := get_node_or_null("/root/SaveManager")
	var at_default := true
	if sm and sm.has_method("is_default_settings"):
		at_default = bool(sm.is_default_settings())
	_reset_enabled = not at_default
	if _reset_btn:
		_reset_btn.disabled = at_default
		_reset_btn.mouse_default_cursor_shape = Control.CURSOR_ARROW if at_default else Control.CURSOR_POINTING_HAND
		_reset_btn.tooltip_text = "Pengaturan sudah sesuai setelan default" if at_default else "Kembalikan seluruh pengaturan ke setelan default yang seimbang"
	if at_default:
		_reset_hovered = false
		_reset_pressed = false
	_reset_hover_dirty = true

func _on_reset_default() -> void:
	if _closing or not _reset_enabled:
		return
	var sm := get_node_or_null("/root/SaveManager")
	if sm and sm.has_method("reset_to_defaults"):
		sm.reset_to_defaults(false)
	var defs: Dictionary = sm.DEFAULT_SETTINGS if sm else {
		"master_volume": 0.85, "bgm_volume": 0.75, "sfx_volume": 0.80, "vo_volume": 0.50, "fullscreen": true
	}
	for k: String in ["master_volume", "bgm_volume", "sfx_volume", "vo_volume"]:
		var dv := float(defs.get(k, 0.80))
		var sl: HSlider = _slider_controls.get(k, null) as HSlider
		if sl:
			sl.set_value_no_signal(dv)
		var vl: Label = _slider_val_labels.get(k, null) as Label
		if vl:
			vl.text = "%d%%" % int(round(dv * 100.0))
	_fs_on = bool(defs.get("fullscreen", true))
	_update_fs_label()
	if _fs_switch:
		_fs_switch.queue_redraw()
	_sync_reset_btn_state()
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx("ui_click")
	_show_status_whisper("Pengaturan dikembalikan ke setelan default")

func _show_status_whisper(msg: String) -> void:
	if _status_lbl == null:
		return
	_status_lbl.text = msg
	if _status_tw != null and _status_tw.is_valid():
		_status_tw.kill()
	_status_lbl.modulate.a = 0.0
	_status_tw = create_tween()
	_status_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_status_tw.tween_property(_status_lbl, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE)
	_status_tw.tween_interval(1.9)
	_status_tw.tween_property(_status_lbl, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE)

func _input(event: InputEvent) -> void:
	if _closing:
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_save_and_close()

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	if _sfx_preview_cooldown > 0.0:
		_sfx_preview_cooldown = maxf(0.0, _sfx_preview_cooldown - dt)

	# Animasi halus toggle switch layar penuh
	var fs_target := 1.0 if _fs_on else 0.0
	if absf(_fs_anim - fs_target) > 0.002:
		_fs_anim = lerpf(_fs_anim, fs_target, 1.0 - exp(-16.0 * dt))
		if absf(_fs_anim - fs_target) <= 0.002:
			_fs_anim = fs_target
		if _fs_switch:
			_fs_switch.queue_redraw()

	# Animasi hover & tekan tombol Reset Default
	var r_target := 1.0 if (_reset_hovered and _reset_enabled) else 0.0
	if _reset_hover_dirty or absf(_reset_hover_val - r_target) > 0.002:
		_reset_hover_val = lerpf(_reset_hover_val, r_target, 1.0 - exp(-16.0 * dt))
		if absf(_reset_hover_val - r_target) <= 0.002:
			_reset_hover_val = r_target
			_reset_hover_dirty = false
		if _reset_wrap:
			if not _reset_enabled:
				_reset_wrap.scale = Vector2.ONE
				_reset_wrap.modulate = Color(0.76, 0.70, 0.62, 0.56)
			else:
				var rsc := 0.975 if _reset_pressed else lerpf(1.0, 1.035, _reset_hover_val)
				_reset_wrap.scale = Vector2(rsc, rsc)
				_reset_wrap.modulate = Color.WHITE
		if _reset_bg_sb:
			if not _reset_enabled:
				_reset_bg_sb.bg_color = Color(0.13, 0.045, 0.040, 0.88)
				_reset_bg_sb.border_color = Color(0.56, 0.42, 0.22, 0.65)
			else:
				var base_bg := Color(0.16, 0.052, 0.044, 0.96)
				var hov_bg := Color(0.26, 0.085, 0.062, 0.98)
				_reset_bg_sb.bg_color = Color(0.12, 0.038, 0.032, 0.98) if _reset_pressed else base_bg.lerp(hov_bg, _reset_hover_val)
				_reset_bg_sb.border_color = Color(0.78, 0.58, 0.25, 0.92).lerp(Color(1.0, 0.88, 0.50, 1.0), _reset_hover_val)
		if _reset_lbl:
			_reset_lbl.add_theme_color_override(
				"font_color",
				Color(0.76, 0.70, 0.60) if not _reset_enabled else Color(0.95, 0.89, 0.76).lerp(Color(1.0, 0.90, 0.56), _reset_hover_val)
			)

	# Animasi hover & tekan tombol SIMPAN & TUTUP (hanya tulis properti saat berubah)
	var target_h := 1.0 if _save_hovered else 0.0
	if _save_hover_dirty or absf(_save_hover_val - target_h) > 0.002:
		_save_hover_val = lerpf(_save_hover_val, target_h, 1.0 - exp(-16.0 * dt))
		if absf(_save_hover_val - target_h) <= 0.002:
			_save_hover_val = target_h
			_save_hover_dirty = false
		if _save_wrap:
			var sc := 0.975 if _save_pressed else lerpf(1.0, 1.042, _save_hover_val)
			_save_wrap.scale = Vector2(sc, sc)
		if _save_img:
			var glow := 0.94 if _save_pressed else lerpf(1.0, 1.11, _save_hover_val)
			_save_img.modulate = Color(glow, lerpf(1.0, 1.06, _save_hover_val) if not _save_pressed else 0.92, lerpf(1.0, 0.98, _save_hover_val) if not _save_pressed else 0.90, 1.0)

func _save_and_close() -> void:
	if _closing:
		return
	_closing = true
	var sm := get_node_or_null("/root/SaveManager")
	if sm:
		sm.save_settings()
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx("ui_click")

	var tw := create_tween().set_parallel(true)
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_dim, "color:a", 0.0, 0.16).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_panel_root, "modulate:a", 0.0, 0.16).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(_panel_root, "scale", Vector2(0.95, 0.95), 0.16).set_trans(Tween.TRANS_CUBIC)
	await tw.finished
	closed.emit()
	queue_free()
