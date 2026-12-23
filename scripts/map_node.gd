extends Control
## Penanda titik lokasi resmi pada Peta Nusantara — memakai ikon batik kawung dari map.zip
## (node_aktif, node_normal, node_selesai, node_terkunci), cincin suar emas animatif untuk tujuan
## aktif, label permanen yang mudah dibaca, lencana tipe (Cerita/Battle/Bos), dan hover halus.

const UITheme = preload("res://scripts/ui/ui_theme.gd")

const TEX_AKTIF := "res://assets/map/node_aktif.png"
const TEX_NORMAL := "res://assets/map/node_normal.png"
const TEX_SELESAI := "res://assets/map/node_selesai.png"
const TEX_TERKUNCI := "res://assets/map/node_terkunci.png"

static var _style_cache: Dictionary[String, StyleBoxFlat] = {}
static var _goal_style: StyleBoxFlat = null
var _tex_cache: Dictionary[String, Texture2D] = {}
var _am: Node = null
var _goal_pill_x: float = -6.0

signal pressed(node_id: String)
signal double_clicked(node_id: String)
signal locked_clicked(node_id: String)
signal hovered(node_id: String, is_on: bool)

var id := ""
var kind := "story"          # story | battle | boss
var code := "1.1"
var short_title := ""
var state := "locked"        # locked | open | cleared
var is_objective := false    # true bila ini titik tujuan utama berikutnya
var is_selected := false

var _t := 0.0
var _is_hovered := false
var _hover_val := 0.0
var _beacon: Control
var _icon_wrap: Control
var _shadow_tex: TextureRect
var _icon_tex: TextureRect
var _type_pill: PanelContainer
var _type_lbl: Label
var _goal_pill: PanelContainer
var _label_pill: PanelContainer
var _label_code: Label
var _label_name: Label

func _ready() -> void:
	size = Vector2(58, 58)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_am = get_node_or_null("/root/AudioManager")

	# 1. Cincin suar emas & aura di belakang ikon (digambar prosedural halus)
	_beacon = Control.new()
	_beacon.position = Vector2(-23, -23)
	_beacon.size = Vector2(104, 104)
	_beacon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_beacon.draw.connect(_draw_beacon)
	add_child(_beacon)

	# 2. Kontainer ikon kawung berputar/membesar dari titik tengah
	_icon_wrap = Control.new()
	_icon_wrap.position = Vector2(9, 9)
	_icon_wrap.size = Vector2(40, 40)
	_icon_wrap.pivot_offset = Vector2(20, 20)
	_icon_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon_wrap)

	_shadow_tex = TextureRect.new()
	_shadow_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_shadow_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shadow_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_shadow_tex.position = Vector2(0, 2)
	_shadow_tex.size = Vector2(40, 40)
	_shadow_tex.modulate = Color(0.05, 0.03, 0.015, 0.45)
	_shadow_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon_wrap.add_child(_shadow_tex)

	_icon_tex = TextureRect.new()
	_icon_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_icon_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon_tex.size = Vector2(40, 40)
	_icon_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon_wrap.add_child(_icon_tex)

	# 3. Lencana penunjuk "▼ TUJUAN" melayang tepat di atas node tujuan aktif
	_goal_pill = PanelContainer.new()
	_goal_pill.z_index = 6
	_goal_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _goal_style == null:
		_goal_style = StyleBoxFlat.new()
		_goal_style.bg_color = Color(0.56, 0.12, 0.09, 0.96)
		_goal_style.border_color = Color(1.0, 0.86, 0.44, 1.0)
		_goal_style.set_border_width_all(2)
		_goal_style.set_corner_radius_all(8)
		_goal_style.content_margin_left = 8
		_goal_style.content_margin_right = 8
		_goal_style.content_margin_top = 1
		_goal_style.content_margin_bottom = 1
		_goal_style.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
		_goal_style.shadow_size = 4
		_goal_style.shadow_offset = Vector2(0, 2)
	_goal_pill.add_theme_stylebox_override("panel", _goal_style)
	var glbl := Label.new()
	glbl.text = "▼ TUJUAN"
	glbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	glbl.add_theme_font_size_override("font_size", 10)
	glbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.78))
	_goal_pill.add_child(glbl)
	_goal_pill.position = Vector2(-6, -21)
	_goal_pill.visible = false
	add_child(_goal_pill)

	# 4. Label nama & kode level permanen di bawah ikon agar langsung jelas tanpa perlu menebak
	_label_pill = PanelContainer.new()
	_label_pill.z_index = 4
	_label_pill.mouse_filter = Control.MOUSE_FILTER_STOP
	_label_pill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_label_pill.gui_input.connect(_on_input)
	_label_pill.mouse_entered.connect(_on_mouse_enter)
	_label_pill.mouse_exited.connect(_on_mouse_exit)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 5)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label_pill.add_child(hbox)

	_label_code = Label.new()
	_label_code.text = (code + ".") if not code.is_empty() else ""
	_label_code.add_theme_font_size_override("font_size", 11)
	_label_code.add_theme_color_override("font_color", UITheme.COL_GOLD_BRIGHT)
	_label_code.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_label_code)

	_label_name = Label.new()
	_label_name.text = short_title
	_label_name.add_theme_font_size_override("font_size", 11)
	_label_name.add_theme_color_override("font_color", UITheme.COL_IVORY)
	_label_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_label_name)

	# Lencana mini tipe stage (Bos / Battle)
	_type_pill = PanelContainer.new()
	_type_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_type_lbl = Label.new()
	_type_lbl.add_theme_font_size_override("font_size", 10)
	_type_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_type_pill.add_child(_type_lbl)
	hbox.add_child(_type_pill)

	add_child(_label_pill)

	mouse_entered.connect(_on_mouse_enter)
	mouse_exited.connect(_on_mouse_exit)
	gui_input.connect(_on_input)

	_apply_visuals()
	call_deferred("_center_pills")

func _center_pills() -> void:
	if is_instance_valid(_label_pill):
		var sz := _label_pill.get_combined_minimum_size()
		_label_pill.size = sz
		_label_pill.position = Vector2(29.0 - sz.x * 0.5, 52.0)
	if is_instance_valid(_goal_pill):
		var gsz := _goal_pill.get_combined_minimum_size()
		_goal_pill.size = gsz
		_goal_pill_x = 29.0 - gsz.x * 0.5
		_goal_pill.position = Vector2(_goal_pill_x, -21.0)

func configure(node_id: String, d: Dictionary) -> void:
	id = node_id
	kind = String(d.get("type", "story"))
	code = String(d.get("code", ""))
	short_title = String(d.get("short_title", d.get("title", "")))
	if is_instance_valid(_label_code):
		_label_code.text = (code + ".") if not code.is_empty() else ""
	if is_instance_valid(_label_name):
		_label_name.text = short_title
	_apply_visuals()
	call_deferred("_center_pills")

func set_status(new_state: String, objective_flag: bool, selected_flag: bool = false) -> void:
	state = new_state
	is_objective = objective_flag
	is_selected = selected_flag
	_apply_visuals()

func set_selected(selected_flag: bool) -> void:
	is_selected = selected_flag
	_apply_visuals()

func _get_node_tex(path: String) -> Texture2D:
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex_cache[path]

static func _get_pill_style(style_key: String) -> StyleBoxFlat:
	if _style_cache.has(style_key):
		return _style_cache[style_key]
	var sb := StyleBoxFlat.new()
	match style_key:
		"locked":
			sb.set_corner_radius_all(6)
			sb.content_margin_left = 7; sb.content_margin_right = 7; sb.content_margin_top = 2; sb.content_margin_bottom = 2
			sb.bg_color = Color(0.14, 0.11, 0.085, 0.62)
			sb.border_color = Color(0.45, 0.37, 0.25, 0.45)
			sb.set_border_width_all(1)
		"objective":
			sb.set_corner_radius_all(6)
			sb.content_margin_left = 7; sb.content_margin_right = 7; sb.content_margin_top = 2; sb.content_margin_bottom = 2
			sb.bg_color = Color(0.14, 0.06, 0.045, 0.94)
			sb.border_color = Color(0.98, 0.82, 0.38, 1.0)
			sb.set_border_width_all(2)
			sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
			sb.shadow_size = 4
			sb.shadow_offset = Vector2(0, 2)
		"cleared":
			sb.set_corner_radius_all(6)
			sb.content_margin_left = 7; sb.content_margin_right = 7; sb.content_margin_top = 2; sb.content_margin_bottom = 2
			sb.bg_color = Color(0.10, 0.13, 0.08, 0.88)
			sb.border_color = Color(0.58, 0.68, 0.40, 0.82)
			sb.set_border_width_all(1)
		"open":
			sb.set_corner_radius_all(6)
			sb.content_margin_left = 7; sb.content_margin_right = 7; sb.content_margin_top = 2; sb.content_margin_bottom = 2
			sb.bg_color = Color(0.10, 0.075, 0.055, 0.90)
			sb.border_color = UITheme.COL_GOLD
			sb.set_border_width_all(1)
		"boss_open", "boss_locked":
			sb.set_corner_radius_all(4)
			sb.content_margin_left = 4; sb.content_margin_right = 4; sb.content_margin_top = 0; sb.content_margin_bottom = 0
			sb.bg_color = Color(0.62, 0.12, 0.10, 0.95 if style_key == "boss_open" else 0.55)
		"battle_open", "battle_locked":
			sb.set_corner_radius_all(4)
			sb.content_margin_left = 4; sb.content_margin_right = 4; sb.content_margin_top = 0; sb.content_margin_bottom = 0
			sb.bg_color = Color(0.55, 0.30, 0.09, 0.92 if style_key == "battle_open" else 0.55)
	_style_cache[style_key] = sb
	return sb

func _update_process_state() -> void:
	var needs_proc := (is_objective and state == "open") or (_is_hovered and state != "locked") or (_hover_val > 0.002)
	set_process(needs_proc)

func _apply_visuals() -> void:
	if not is_instance_valid(_icon_tex):
		return
	var tex_path := TEX_TERKUNCI
	if state == "cleared":
		tex_path = TEX_SELESAI
	elif state == "open":
		tex_path = TEX_AKTIF if (is_objective or is_selected) else TEX_NORMAL
	var t := _get_node_tex(tex_path)
	if t != null:
		_icon_tex.texture = t
		_shadow_tex.texture = t

	_icon_tex.modulate = Color(0.88, 0.85, 0.80, 0.84) if state == "locked" else Color.WHITE
	_goal_pill.visible = (state == "open" and is_objective)
	z_index = 6 if (is_objective or is_selected) else (4 if state != "locked" else 2)

	# Gaya pill label di bawah ikon (memakai StyleBoxFlat yang di-cache bersama)
	if state == "locked":
		_label_pill.add_theme_stylebox_override("panel", _get_pill_style("locked"))
		_label_code.add_theme_color_override("font_color", Color(0.76, 0.68, 0.54, 0.82))
		_label_name.add_theme_color_override("font_color", Color(0.84, 0.78, 0.66, 0.82))
	elif is_objective or is_selected:
		_label_pill.add_theme_stylebox_override("panel", _get_pill_style("objective"))
		_label_code.add_theme_color_override("font_color", Color(1.0, 0.88, 0.46))
		_label_name.add_theme_color_override("font_color", Color(1.0, 0.96, 0.88))
	elif state == "cleared":
		_label_pill.add_theme_stylebox_override("panel", _get_pill_style("cleared"))
		_label_code.add_theme_color_override("font_color", Color(0.76, 0.90, 0.56))
		_label_name.add_theme_color_override("font_color", Color(0.92, 0.94, 0.84))
	else:
		_label_pill.add_theme_stylebox_override("panel", _get_pill_style("open"))
		_label_code.add_theme_color_override("font_color", UITheme.COL_GOLD_BRIGHT)
		_label_name.add_theme_color_override("font_color", UITheme.COL_IVORY)

	# Lencana tipe khusus (Bos / Battle) agar pemain tahu sebelum klik
	if kind == "boss" or kind == "battle":
		_type_pill.visible = true
		var unlocked_suf := "open" if state != "locked" else "locked"
		if kind == "boss":
			_type_pill.add_theme_stylebox_override("panel", _get_pill_style("boss_" + unlocked_suf))
			_type_lbl.text = "BOS"
			_type_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.66))
		else:
			_type_pill.add_theme_stylebox_override("panel", _get_pill_style("battle_" + unlocked_suf))
			_type_lbl.text = "DUEL"
			_type_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.80))
	else:
		_type_pill.visible = false

	var base_sc := 1.10 if (is_objective or is_selected) else (0.86 if state == "locked" else 1.0)
	var sc := base_sc + 0.11 * _hover_val
	_icon_wrap.scale = Vector2(sc, sc)
	_beacon.queue_redraw()
	_update_process_state()
	call_deferred("_center_pills")

func _on_mouse_enter() -> void:
	_is_hovered = true
	_update_process_state()
	hovered.emit(id, true)
	if state != "locked" and _am != null:
		_am.play_sfx("ui_hover", 0.03)

func _on_mouse_exit() -> void:
	_is_hovered = false
	_update_process_state()
	hovered.emit(id, false)

func _on_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			if state == "locked":
				locked_clicked.emit(id)
			elif mb.double_click:
				double_clicked.emit(id)
			else:
				pressed.emit(id)

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	_t += dt

	var prev_h := _hover_val
	var target_h := 1.0 if (_is_hovered and state != "locked") else 0.0
	if absf(_hover_val - target_h) > 0.002:
		_hover_val = lerpf(_hover_val, target_h, 1.0 - exp(-15.0 * dt))
		if absf(_hover_val - target_h) <= 0.002:
			_hover_val = target_h
	else:
		_hover_val = target_h

	var anim_obj := (is_objective and state == "open")
	var base_sc := 1.10 if (is_objective or is_selected) else (0.86 if state == "locked" else 1.0)
	var pulse := (0.045 * sin(_t * 3.1)) if anim_obj else 0.0
	var sc := base_sc + pulse + 0.11 * _hover_val
	_icon_wrap.scale = Vector2(sc, sc)

	if _goal_pill.visible:
		_goal_pill.position = Vector2(_goal_pill_x, -21.0 + sin(_t * 3.8) * 3.0)

	# Hanya redraw beacon saat animasi objektif berjalan atau hover berubah (bukan saat static selected!)
	if anim_obj or absf(_hover_val - prev_h) > 0.001:
		_beacon.queue_redraw()

	if not anim_obj and not _is_hovered and _hover_val <= 0.002:
		set_process(false)

func _draw_beacon() -> void:
	var c := Vector2(52.0, 52.0)
	var ring_col := Color(1.0, 0.82, 0.34)
	var glow_col := Color(1.0, 0.72, 0.22)
	if is_objective and state == "open":
		# 2 gelombang suar + halo lembut luar agar menonjol bersih tanpa mencolok kasar
		_beacon.draw_circle(c, 32.0 + 3.0 * sin(_t * 3.1), Color(glow_col.r, glow_col.g, glow_col.b, 0.13))
		for k in 2:
			var phase := fmod(_t * 0.62 + float(k) * 0.5, 1.0)
			var r := lerpf(18.0, 46.0, phase)
			var a := (1.0 - phase) * (1.0 - phase) * 0.74
			_beacon.draw_arc(c, r, 0.0, TAU, 40, Color(ring_col.r, ring_col.g, ring_col.b, a), 2.2)
		_beacon.draw_circle(c, 26.0 + 2.5 * sin(_t * 3.1), Color(ring_col.r, ring_col.g, ring_col.b, 0.24))
	elif is_selected:
		_beacon.draw_circle(c, 27.0, Color(ring_col.r, ring_col.g, ring_col.b, 0.24))
		_beacon.draw_arc(c, 28.0, 0.0, TAU, 36, Color(ring_col.r, ring_col.g, ring_col.b, 0.85), 2.0)
	elif _hover_val > 0.02:
		_beacon.draw_circle(c, 25.0, Color(ring_col.r, ring_col.g, ring_col.b, 0.22 * _hover_val))
		_beacon.draw_arc(c, 26.0, 0.0, TAU, 36, Color(ring_col.r, ring_col.g, ring_col.b, 0.75 * _hover_val), 1.6)
