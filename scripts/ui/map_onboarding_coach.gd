extends Control
## Panduan interaktif pasca-Chapter 1 di Peta Nusantara (Kitab Aksara -> Kuis Aksara -> Chapter 2).
## Memakai aset perkamen & nameplate keraton yang sama dengan BattleTutorialCard agar serasi 100%.

signal action_pressed
signal skip_pressed

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const ART := "res://assets/ui/battle/tutorial/"
const PARCHMENT_PATH := ART + "parchment.png"
const NAMEPLATE_PATH := ART + "nameplate.png"
const CONTINUE_PATH := ART + "continue.png"

const INK := Color("#321c0e")
const BRONZE := Color("#704219")
const IVORY := Color("#fff0b8")
const CARD_WIDTH := 444.0

static var _bold_font: SystemFont = null

class SpotlightMask extends Control:
	var shade_color := Color(0.02, 0.015, 0.01, 0.64)
	var focus_rect := Rect2()
	var extra_focus_rects: Array[Rect2] = []
	var rim := StyleBoxFlat.new()

	func _ready() -> void:
		rim.draw_center = false
		rim.border_color = Color("#ffdb70")
		rim.set_border_width_all(2)
		rim.set_corner_radius_all(10)
		rim.shadow_color = Color(1.0, 0.68, 0.22, 0.56)
		rim.shadow_size = 7

	func _has_point(point: Vector2) -> bool:
		if focus_rect.size.x > 0.0 and focus_rect.has_point(point):
			return false
		for er in extra_focus_rects:
			if er.size.x > 0.0 and er.has_point(point):
				return false
		return true

	func _draw() -> void:
		var screen := Rect2(Vector2.ZERO, size)
		var holes: Array[Rect2] = []
		var candidates: Array[Rect2] = [focus_rect]
		candidates.append_array(extra_focus_rects)
		for cand in candidates:
			var cl := cand.intersection(screen)
			if cl.size.x > 0.0 and cl.size.y > 0.0:
				holes.append(cl)
		if holes.is_empty():
			draw_rect(screen, shade_color)
			return
		var ys: Array[float] = [0.0, size.y]
		for h in holes:
			ys.append(h.position.y)
			ys.append(h.end.y)
		ys.sort()
		var uy: Array[float] = []
		for y in ys:
			if uy.is_empty() or y - uy[-1] > 0.5:
				uy.append(y)
		for i in uy.size() - 1:
			var y0 := uy[i]
			var y1 := uy[i + 1]
			var yc := (y0 + y1) * 0.5
			var band: Array[Vector2] = []
			for h in holes:
				if h.position.y <= yc and h.end.y >= yc:
					band.append(Vector2(h.position.x, h.end.x))
			if band.is_empty():
				draw_rect(Rect2(0.0, y0, size.x, y1 - y0), shade_color)
				continue
			band.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
			var cx := 0.0
			for sp in band:
				if sp.x > cx:
					draw_rect(Rect2(cx, y0, sp.x - cx, y1 - y0), shade_color)
				cx = maxf(cx, sp.y)
			if cx < size.x:
				draw_rect(Rect2(cx, y0, size.x - cx, y1 - y0), shade_color)
		for h in holes:
			draw_style_box(rim, h)

var _mask: SpotlightMask
var _card: Control
var _frame: TextureRect
var _nameplate: TextureRect
var _guide_lbl: Label
var _progress_lbl: Label
var _dots: Control
var _heading_lbl: Label
var _copy_lbl: RichTextLabel
var _action_btn: Button
var _skip_btn: Button
var _ptr: Label
var _ribbon: PanelContainer
var _ribbon_lbl: RichTextLabel
var _ptr_base := Vector2.ZERO
var _ptr_axis := Vector2(0.0, 1.0)
var _step_num := 1
var _total_steps := 4
var _t := 0.0
var _active := false

func _ready() -> void:
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 95
	set_process(false)
	if _bold_font == null:
		_bold_font = SystemFont.new()
		_bold_font.font_names = PackedStringArray(["Georgia", "Noto Serif", "Cambria", "serif"])
		_bold_font.font_weight = 700
	var bold := _bold_font

	_mask = SpotlightMask.new()
	_mask.size = Vector2(1280, 720)
	_mask.z_index = 0
	_mask.visible = false
	add_child(_mask)

	_card = Control.new()
	_card.size = Vector2(CARD_WIDTH, 210)
	_card.z_index = 3
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_card.visible = false
	add_child(_card)

	_frame = _make_art(PARCHMENT_PATH, _card)
	_nameplate = _make_art(NAMEPLATE_PATH, _card)

	_guide_lbl = _make_label("Panduan Perjalanan", 14, IVORY, _card)
	_guide_lbl.add_theme_font_override("font", bold)
	_guide_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_guide_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	_progress_lbl = _make_label("", 12, BRONZE, _card)
	_progress_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_progress_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	_dots = Control.new()
	_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dots.draw.connect(_draw_dots)
	_card.add_child(_dots)

	_heading_lbl = _make_label("", 22, INK, _card)
	_heading_lbl.add_theme_font_override("font", bold)

	_copy_lbl = RichTextLabel.new()
	_copy_lbl.bbcode_enabled = true
	_copy_lbl.scroll_active = false
	_copy_lbl.fit_content = true
	_copy_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_copy_lbl.add_theme_color_override("default_color", INK)
	_copy_lbl.add_theme_font_override("bold_font", bold)
	_copy_lbl.add_theme_font_size_override("normal_font_size", 15)
	_copy_lbl.add_theme_font_size_override("bold_font_size", 15)
	_copy_lbl.add_theme_constant_override("line_separation", 3)
	_card.add_child(_copy_lbl)

	_action_btn = Button.new()
	_action_btn.focus_mode = Control.FOCUS_NONE
	_action_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_action_btn.add_theme_font_override("font", bold)
	_action_btn.add_theme_font_size_override("font_size", 15)
	_action_btn.add_theme_color_override("font_color", IVORY)
	_action_btn.add_theme_color_override("font_hover_color", Color("#fff9d8"))
	_action_btn.add_theme_color_override("font_pressed_color", Color("#f7d680"))
	var cont_tex := ResourceLoader.load(CONTINUE_PATH) as Texture2D
	if cont_tex != null:
		for st in ["normal", "hover", "pressed", "disabled"]:
			var sbt := StyleBoxTexture.new()
			sbt.texture = cont_tex
			if st == "hover":
				sbt.modulate_color = Color(1.14, 1.09, 1.02)
			elif st == "pressed":
				sbt.modulate_color = Color(0.86, 0.80, 0.72)
			_action_btn.add_theme_stylebox_override(st, sbt)
	else:
		UITheme.style_button(_action_btn, Color(0.38, 0.08, 0.07), Color(0.88, 0.68, 0.28), 2, 7)
	_action_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_action_btn.pressed.connect(func() -> void: action_pressed.emit())
	UITheme.attach_button_fx(_action_btn, 1.04, 0.96, Color.WHITE, false)
	_card.add_child(_action_btn)

	_skip_btn = Button.new()
	_skip_btn.text = "Lewati panduan"
	_skip_btn.flat = true
	_skip_btn.focus_mode = Control.FOCUS_NONE
	_skip_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_skip_btn.add_theme_font_size_override("font_size", 12)
	_skip_btn.add_theme_color_override("font_color", Color("#4e2a10"))
	_skip_btn.add_theme_color_override("font_hover_color", Color("#1e0c02"))
	var sk_sb := StyleBoxFlat.new()
	sk_sb.bg_color = Color(0.96, 0.89, 0.72, 0.88)
	sk_sb.border_color = Color(0.68, 0.46, 0.18, 0.75)
	sk_sb.set_border_width_all(1)
	sk_sb.set_corner_radius_all(6)
	sk_sb.content_margin_left = 8
	sk_sb.content_margin_right = 8
	sk_sb.content_margin_top = 2
	sk_sb.content_margin_bottom = 2
	var sk_hb := sk_sb.duplicate() as StyleBoxFlat
	sk_hb.bg_color = Color(1.0, 0.94, 0.78, 0.98)
	_skip_btn.add_theme_stylebox_override("normal", sk_sb)
	_skip_btn.add_theme_stylebox_override("hover", sk_hb)
	_skip_btn.add_theme_stylebox_override("pressed", sk_hb)
	_skip_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_skip_btn.pressed.connect(func() -> void: skip_pressed.emit())
	_card.add_child(_skip_btn)

	_ptr = Label.new()
	_ptr.text = "▲"
	_ptr.size = Vector2(36, 36)
	_ptr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ptr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ptr.z_index = 4
	_ptr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ptr.add_theme_font_size_override("font_size", 28)
	_ptr.add_theme_color_override("font_color", Color("#ffdf73"))
	_ptr.add_theme_color_override("font_outline_color", Color("#2a1204"))
	_ptr.add_theme_constant_override("outline_size", 6)
	_ptr.visible = false
	add_child(_ptr)

	# Pita tipis non-blocking di tepi atas saat Kitab Aksara terbuka (z=140 > Kitab z=115)
	_ribbon = PanelContainer.new()
	_ribbon.position = Vector2(295, 3)
	_ribbon.custom_minimum_size = Vector2(690, 28)
	_ribbon.size = Vector2(690, 28)
	_ribbon.z_index = 45
	_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rsb := StyleBoxFlat.new()
	rsb.bg_color = Color(0.20, 0.095, 0.042, 0.96)
	rsb.border_color = Color("#e8b954")
	rsb.set_border_width_all(1)
	rsb.set_corner_radius_all(8)
	rsb.content_margin_left = 16
	rsb.content_margin_right = 16
	rsb.content_margin_top = 3
	rsb.content_margin_bottom = 3
	rsb.shadow_color = Color(0, 0, 0, 0.5)
	rsb.shadow_size = 6
	_ribbon.add_theme_stylebox_override("panel", rsb)
	_ribbon.visible = false
	add_child(_ribbon)

	_ribbon_lbl = RichTextLabel.new()
	_ribbon_lbl.bbcode_enabled = true
	_ribbon_lbl.scroll_active = false
	_ribbon_lbl.fit_content = true
	_ribbon_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	_ribbon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ribbon_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ribbon_lbl.add_theme_color_override("default_color", IVORY)
	_ribbon_lbl.add_theme_font_override("bold_font", bold)
	_ribbon_lbl.add_theme_font_size_override("normal_font_size", 13)
	_ribbon_lbl.add_theme_font_size_override("bold_font_size", 13)
	_ribbon.add_child(_ribbon_lbl)

func _make_art(path: String, parent: Control) -> TextureRect:
	var tr := TextureRect.new()
	if ResourceLoader.exists(path):
		tr.texture = load(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tr)
	return tr

func _make_label(txt: String, fs: int, col: Color, parent: Control) -> Label:
	var l := Label.new()
	l.text = txt
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _draw_dots() -> void:
	for i in _total_steps:
		var cx := 6.0 + float(i) * 14.0
		var col := Color("#a86a22") if i < _step_num else Color("#c9b38a")
		if i == _step_num - 1:
			_dots.draw_circle(Vector2(cx, 6.0), 4.6, Color("#53270d"))
			_dots.draw_circle(Vector2(cx, 6.0), 3.3, Color("#f2c24d"))
		else:
			_dots.draw_circle(Vector2(cx, 6.0), 3.2, col)

func show_spotlight_step(step_num: int, total_steps: int, heading: String, copy: String,
		focus_rect: Rect2, card_pos: Vector2, ptr_pos: Vector2, ptr_glyph: String = "▲",
		action_text: String = "", extra_rects: Array[Rect2] = [], shade_alpha: float = 0.64,
		show_skip: bool = true, guide_title: String = "Panduan Perjalanan",
		card_width: float = CARD_WIDTH, layer_z: int = 95) -> void:
	_active = true
	z_index = layer_z
	_step_num = step_num
	_total_steps = total_steps
	_ribbon.hide()

	_mask.shade_color.a = shade_alpha
	_mask.focus_rect = focus_rect
	_mask.extra_focus_rects = extra_rects.duplicate()
	_mask.show()
	_mask.queue_redraw()

	_guide_lbl.text = guide_title
	_heading_lbl.text = heading
	_progress_lbl.text = "%d / %d" % [step_num, total_steps]
	_copy_lbl.text = copy
	_dots.queue_redraw()

	var cw := card_width
	var pad_x := 28.0 if cw < 400.0 else 36.0
	_copy_lbl.position = Vector2(pad_x, 88)
	_copy_lbl.size = Vector2(cw - pad_x * 2.0, 20.0)
	_copy_lbl.custom_minimum_size = Vector2(cw - pad_x * 2.0, 0.0)
	var copy_h := maxf(68.0, _copy_lbl.get_content_height() + 10.0)
	var has_btn := not action_text.is_empty()
	var foot_h := (90.0 if show_skip else 68.0) if has_btn else (54.0 if show_skip else 34.0)
	var ch := 88.0 + copy_h + foot_h
	_layout_card(cw, pad_x, ch, card_pos, copy_h, has_btn, action_text, show_skip, ptr_glyph, ptr_pos)
	call_deferred("_refresh_card_height", step_num, cw, pad_x, card_pos, has_btn, action_text, show_skip, ptr_glyph, ptr_pos)

func _layout_card(cw: float, pad_x: float, ch: float, card_pos: Vector2, copy_h: float, has_btn: bool, action_text: String, show_skip: bool, ptr_glyph: String, ptr_pos: Vector2) -> void:
	_card.position = card_pos
	_card.size = Vector2(cw, ch)
	_frame.position = Vector2.ZERO
	_frame.size = Vector2(cw, ch)
	if cw < 400.0:
		_nameplate.position = Vector2(14.0, -21.0)
		_nameplate.size = Vector2(264.0, 52.0)
		_guide_lbl.position = Vector2(88.0, -1.0)
		_guide_lbl.size = Vector2(168.0, 31.0)
		_guide_lbl.add_theme_font_size_override("font_size", 13)
	else:
		_nameplate.position = Vector2(18.0, -22.0)
		_nameplate.size = Vector2(280.0, 56.0)
		_guide_lbl.position = Vector2(97.0, -1.0)
		_guide_lbl.size = Vector2(174.0, 32.0)
		_guide_lbl.add_theme_font_size_override("font_size", 14)
	var prog_y := 38.0 if cw < 400.0 else 32.0
	_progress_lbl.position = Vector2(cw - (82.0 if cw < 400.0 else 86.0), prog_y)
	_progress_lbl.size = Vector2(46.0, 18.0)
	_progress_lbl.add_theme_color_override("font_color", Color("#5d3312"))
	_dots.position = Vector2(cw - (84.0 if cw < 400.0 else 88.0) - float(_total_steps) * 13.0, prog_y + 3.0)
	_dots.size = Vector2(float(_total_steps) * 13.0 + 4.0, 14.0)
	_heading_lbl.position = Vector2(pad_x, 54.0 if cw < 400.0 else 50.0)
	_heading_lbl.size = Vector2(cw - pad_x * 2.0, 30.0)
	_heading_lbl.add_theme_font_size_override("font_size", 20 if cw < 400.0 else 22)
	_copy_lbl.position = Vector2(pad_x, 88.0 if cw < 400.0 else 86.0)
	_copy_lbl.size = Vector2(cw - pad_x * 2.0, copy_h)

	_action_btn.visible = has_btn
	if has_btn:
		var bw := 272.0 if cw < 400.0 else 236.0
		_action_btn.text = action_text
		_action_btn.add_theme_font_size_override("font_size", 13 if cw < 400.0 else 15)
		_action_btn.size = Vector2(bw, 42.0)
		_action_btn.position = Vector2((cw - bw) * 0.5, ch - (84.0 if show_skip else 62.0))
	_skip_btn.visible = show_skip
	_skip_btn.size = Vector2(108.0, 24.0)
	_skip_btn.position = Vector2((cw - 108.0) * 0.5, ch - (40.0 if has_btn else 44.0))
	_card.show()

	if not ptr_glyph.is_empty():
		_ptr.text = ptr_glyph
		_ptr_base = ptr_pos
		_ptr_axis = Vector2(0.0, 1.0) if (ptr_glyph == "▲" or ptr_glyph == "▼") else Vector2(1.0, 0.0)
		_ptr.position = ptr_pos
		_ptr.show()
		set_process(true)
	else:
		_ptr.hide()
		set_process(false)

func _refresh_card_height(expected_step: int, cw: float, pad_x: float, card_pos: Vector2, has_btn: bool, action_text: String, show_skip: bool, ptr_glyph: String, ptr_pos: Vector2) -> void:
	if not _active or not _card.visible or _step_num != expected_step:
		return
	var copy_h := maxf(54.0, _copy_lbl.get_content_height() + 10.0)
	var foot_h := (90.0 if show_skip else 68.0) if has_btn else (54.0 if show_skip else 34.0)
	var ch := 88.0 + copy_h + foot_h
	if absf(_card.size.y - ch) > 2.0:
		_layout_card(cw, pad_x, ch, card_pos, copy_h, has_btn, action_text, show_skip, ptr_glyph, ptr_pos)

func show_kitab_ribbon(copy: String) -> void:
	_active = true
	z_index = 140
	_mask.hide()
	_card.hide()
	_ptr.hide()
	set_process(false)
	_ribbon_lbl.text = copy
	_ribbon.show()

func hide_all() -> void:
	_active = false
	_mask.hide()
	_card.hide()
	_ptr.hide()
	set_process(false)
	_ribbon.hide()

func is_active() -> bool:
	return _active

func is_blocking_map() -> bool:
	return _active and _mask.visible

func _process(delta: float) -> void:
	if not _ptr.visible:
		return
	_t += minf(delta, 0.05)
	_ptr.position = _ptr_base + _ptr_axis * (sin(_t * 4.8) * 6.0)
