extends Control
## Modal Perkamen Ringkas: Pemberitahuan Kata Baru setiap selesai chapter milestone.
## Didesain super simpel agar dalam 1 detik pemain langsung paham mendapat kata baru beserta fungsinya.

const Aksara = preload("res://scripts/aksara.gd")
const UITheme = preload("res://scripts/ui/ui_theme.gd")

const ART := "res://assets/ui/battle/tutorial/"
const KITAB := "res://assets/ui/kitab/"
const PARCHMENT: Texture2D = preload(ART + "parchment.png")
const NAMEPLATE: Texture2D = preload(ART + "nameplate.png")
const CONTINUE: Texture2D = preload(ART + "continue.png")
const REWARD_CARD: Texture2D = preload(ART + "reward_card.png")
const SECONDARY: Texture2D = preload("res://assets/ui/battle/btn_pill_wood.png")
const SECONDARY_HOVER: Texture2D = preload("res://assets/ui/battle/btn_pill_wood_hover.png")

const PANEL_SIZE := Vector2(860, 444)
const INK := Color("#321c0e")
const INK_MID := Color("#5b371b")
const BRONZE := Color("#704219")
const IVORY := Color("#fff0b8")

signal closed
signal open_kitab_requested

var _bold_font: SystemFont
var _chapter_title := ""
var _win_text := ""
var _reward_tahap := 2
var _is_new_unlock := true
var _words_override: Array = []
var _header_override := ""
var _sub_override := ""
var _ribbon_override := ""
var _show_aksara_row := true
var _dim: ColorRect
var _panel: Control
var _base_panel_pos := Vector2.ZERO
var _closing := false

func setup(chapter_title: String, win_text: String, reward_tahap: int, is_new_unlock: bool = true,
		words_override: Array = [], header_override: String = "", sub_override: String = "",
		ribbon_override: String = "", show_aksara_row: bool = true) -> void:
	_chapter_title = chapter_title
	_win_text = win_text
	_reward_tahap = clampi(reward_tahap, 1, 4)
	_is_new_unlock = is_new_unlock
	_words_override = words_override.duplicate()
	_header_override = header_override
	_sub_override = sub_override
	_ribbon_override = ribbon_override
	_show_aksara_row = show_aksara_row

func _ready() -> void:
	size = Vector2(1280, 720)
	z_index = 95
	mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.attach_modal_input_shield(self)

	_bold_font = SystemFont.new()
	_bold_font.font_names = PackedStringArray(["Georgia", "Noto Serif", "Cambria", "serif"])
	_bold_font.font_weight = 700

	_dim = ColorRect.new()
	_dim.size = size
	_dim.color = Color(0.02, 0.015, 0.01, 0.0)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.attach_modal_input_shield(_dim)
	add_child(_dim)

	_panel = Control.new()
	_panel.size = PANEL_SIZE
	_base_panel_pos = (size - PANEL_SIZE) * 0.5 + Vector2(0, 8)
	_panel.position = _base_panel_pos + Vector2(0, 34)
	_panel.pivot_offset = PANEL_SIZE * 0.5
	_panel.scale = Vector2(0.84, 0.84)
	_panel.modulate.a = 0.0
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.attach_modal_input_shield(_panel)
	add_child(_panel)
	var panel := _panel

	var frame := _art(PARCHMENT, panel)
	frame.size = PANEL_SIZE

	var nameplate := _art(NAMEPLATE, panel)
	nameplate.position = Vector2(20, -26)
	nameplate.size = Vector2(360, 72)

	var rib_lbl := _label(_ribbon_override if not _ribbon_override.is_empty() else "Kata Baru Terbuka!", 21, IVORY, panel)
	rib_lbl.add_theme_font_override("font", _bold_font)
	rib_lbl.position = Vector2(122, 1)
	rib_lbl.size = Vector2(236, 42)

	var words: Array = _words_override if not _words_override.is_empty() else Aksara.core_words_unlocked_at(_reward_tahap)
	var start_idx := (_reward_tahap - 1) * 5
	var syls: Array = Aksara.SYLLABLES.slice(start_idx, start_idx + 5)
	var latins := PackedStringArray()
	for s in syls:
		latins.append(String(s).capitalize())

	# Judul besar langsung to-the-point + 1 baris aksara/konteks baru
	var head_txt := _header_override if not _header_override.is_empty() else ("Dapat %d Kata Baru!" % words.size())
	var head_lbl := _label(head_txt, 30, INK, panel)
	head_lbl.add_theme_font_override("font", _bold_font)
	head_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head_lbl.position = Vector2(40, 50)
	head_lbl.size = Vector2(PANEL_SIZE.x - 80.0, 38)

	var sub_txt := _sub_override
	if sub_txt.is_empty():
		sub_txt = ("Aksara baru: %s  ·  Hafalkan fungsinya untuk pertarungan berikutnya" % " · ".join(latins)) if _show_aksara_row \
			else "Hafalkan fungsinya untuk pertarungan berikutnya"
	var sub_lbl := _label(sub_txt, 15, INK_MID, panel)
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.position = Vector2(40, 92)
	sub_lbl.size = Vector2(PANEL_SIZE.x - 80.0, 24)

	# Deretan kartu kata super bersih & mudah ditangkap sekilas
	var row := HBoxContainer.new()
	row.position = Vector2(44, 130)
	row.size = Vector2(PANEL_SIZE.x - 88.0, 204)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)

	var card_w := 284.0 if words.size() == 1 else (240.0 if words.size() <= 3 else 180.0)
	var cards: Array[Control] = []
	for w_raw in words:
		var card := _build_word_card(String(w_raw), Vector2(card_w, 198))
		card.pivot_offset = Vector2(card_w * 0.5, 99.0)
		card.scale = Vector2(0.84, 0.84)
		card.modulate.a = 0.0
		row.add_child(card)
		cards.append(card)

	# Baris tombol bawah ringkas
	var btn_row := HBoxContainer.new()
	btn_row.position = Vector2(44, 354)
	btn_row.size = Vector2(PANEL_SIZE.x - 88.0, 56)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 16)
	btn_row.modulate.a = 0.0
	panel.add_child(btn_row)

	var kitab_btn := Button.new()
	kitab_btn.text = "Lihat di Kitab"
	kitab_btn.custom_minimum_size = Vector2(204, 48)
	kitab_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	kitab_btn.add_theme_font_override("font", _bold_font)
	kitab_btn.add_theme_font_size_override("font_size", 17)
	kitab_btn.add_theme_color_override("font_color", IVORY)
	kitab_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	var ksb := StyleBoxTexture.new()
	ksb.texture = SECONDARY
	ksb.content_margin_left = 22
	ksb.content_margin_right = 22
	var khb := ksb.duplicate() as StyleBoxTexture
	khb.texture = SECONDARY_HOVER
	kitab_btn.add_theme_stylebox_override("normal", ksb)
	kitab_btn.add_theme_stylebox_override("hover", khb)
	kitab_btn.add_theme_stylebox_override("pressed", ksb)
	kitab_btn.pressed.connect(func() -> void:
		_dismiss(true)
	)
	UITheme.attach_button_fx(kitab_btn, 1.04, 0.96, Color(1.14, 1.09, 1.02), false)
	btn_row.add_child(kitab_btn)

	var cont_btn := Button.new()
	cont_btn.text = "Lanjutkan →"
	cont_btn.custom_minimum_size = Vector2(276, 54)
	cont_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	cont_btn.add_theme_font_override("font", _bold_font)
	cont_btn.add_theme_font_size_override("font_size", 20)
	cont_btn.add_theme_color_override("font_color", IVORY)
	cont_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	cont_btn.add_theme_color_override("font_pressed_color", IVORY)
	cont_btn.add_theme_color_override("font_outline_color", Color("#451805"))
	cont_btn.add_theme_constant_override("outline_size", 4)
	var normal := StyleBoxTexture.new()
	normal.texture = CONTINUE
	normal.content_margin_left = 42
	normal.content_margin_right = 42
	var hover := normal.duplicate() as StyleBoxTexture
	hover.modulate_color = Color(1.15, 1.09, 1.02)
	var pressed := normal.duplicate() as StyleBoxTexture
	pressed.modulate_color = Color("#dbbc97")
	cont_btn.add_theme_stylebox_override("normal", normal)
	cont_btn.add_theme_stylebox_override("hover", hover)
	cont_btn.add_theme_stylebox_override("pressed", pressed)
	cont_btn.pressed.connect(func() -> void:
		_dismiss(false)
	)
	UITheme.attach_button_fx(cont_btn, 1.04, 0.96, Color(1.14, 1.09, 1.02), false)
	btn_row.add_child(cont_btn)

	UITheme.play_ui_sfx(get_tree(), "card", 0.03)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "color:a", 0.76, 0.24).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_panel, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(_panel, "position", _base_panel_pos, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_panel, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in cards.size():
		var c := cards[i]
		var dly := 0.12 + float(i) * 0.07
		tw.tween_property(c, "modulate:a", 1.0, 0.20).set_delay(dly).set_trans(Tween.TRANS_CUBIC)
		tw.tween_property(c, "scale", Vector2.ONE, 0.26).set_delay(dly).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn_row, "modulate:a", 1.0, 0.20).set_delay(0.22).set_trans(Tween.TRANS_SINE)

func _dismiss(open_kitab: bool) -> void:
	if _closing:
		return
	_closing = true
	_play_click()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "color:a", 0.0, 0.14).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(_panel, "modulate:a", 0.0, 0.14).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(_panel, "scale", Vector2(0.90, 0.90), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(_panel, "position", _base_panel_pos + Vector2(0, 18), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void:
		if open_kitab:
			open_kitab_requested.emit()
		else:
			closed.emit()
		queue_free()
	)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _closing:
		get_viewport().set_input_as_handled()
		_dismiss(false)

func _build_word_card(w: String, card_sz: Vector2) -> Panel:
	var info: Dictionary = Aksara.WORDS[w]
	var kind: String = String(info["k"])
	var syls: Array = Aksara.parse(w)
	var accent := _kind_accent(kind)

	var p := Panel.new()
	p.custom_minimum_size = card_sz
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var backdrop := _art(REWARD_CARD, p)
	backdrop.size = card_sz

	var ic_path := KITAB + "ic_%s.png" % kind
	if ResourceLoader.exists(ic_path):
		var ic := _art(load(ic_path), p)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.position = Vector2(22, 21)
		ic.size = Vector2(18, 18)

	var role_lbl := "SABDA PUSAKA" if kind == "pusaka" else String(Aksara.KIND_NAMES.get(kind, "SABDA")).to_upper()
	var kl := _label(role_lbl, 13 if kind == "pusaka" else 14, accent, p)
	kl.add_theme_font_override("font", _bold_font)
	kl.position = Vector2(48, 17)
	kl.size = Vector2(card_sz.x - 62.0, 26)

	var wl := _label(w.to_upper(), 26 if w.length() <= 7 else (20 if w.length() <= 9 else 16), INK, p)
	wl.add_theme_font_override("font", _bold_font)
	wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wl.position = Vector2(10, 60)
	wl.size = Vector2(card_sz.x - 16.0, 34)

	var gs := ""
	for s in syls:
		gs += Aksara.glyph(String(s))
	var gl := _label(gs, 24 if syls.size() <= 3 else 17, BRONZE, p)
	gl.add_theme_font_override("font", Game.aksara_font)
	gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gl.position = Vector2(8, 94)
	gl.size = Vector2(card_sz.x - 16.0, 36)

	var fn_lbl := _label(_short_function(w, kind, syls.size()), 14, accent, p)
	fn_lbl.add_theme_font_override("font", _bold_font)
	fn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fn_lbl.position = Vector2(8, 142)
	fn_lbl.size = Vector2(card_sz.x - 16.0, 24)

	var sl := _label("-".join(PackedStringArray(syls)), 12, INK_MID, p)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.position = Vector2(8, 164)
	sl.size = Vector2(card_sz.x - 16.0, 20)
	return p

func _short_function(w: String, kind: String, n: int) -> String:
	var pwr := int(round(Aksara.base_power(w)))
	match kind:
		"serang":
			if n >= 5:
				return "Serang AOE (%d DMG)" % pwr
			if n >= 4:
				return "Serang 6-Hit (%d DMG)" % pwr
			if n == 3:
				return "Serang 4-Hit (%d DMG)" % pwr
			return "Serang %d DMG" % pwr
		"lindung":
			return "Perisai +%d · Pantul %d" % [int(round(Aksara.base_shield(w))), Aksara.SHIELD_THORNS_DMG]
		"pulih":
			return "Pulih +%d HP" % pwr
		"pusaka":
			var own := Aksara.pusaka_owner(w)
			if w == "magabathanga":
				return "Klimaks · %s" % (own if not own.is_empty() else "Duel")
			if not own.is_empty():
				return "%d DMG AOE · %s" % [pwr, own]
			return "%d DMG AOE" % pwr
		_:
			return "Sabda Aksara"

func _kind_accent(kind: String) -> Color:
	match kind:
		"lindung": return Color("#1e4a7a")
		"pulih": return Color("#266024")
		"pusaka": return Color("#8b5a10")
		_: return Color("#8e271a")

func _play_click() -> void:
	UITheme.play_ui_sfx(get_tree(), "ui_click", 0.04)

func _art(texture: Texture2D, parent: Control) -> TextureRect:
	var art := TextureRect.new()
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(art)
	return art

func _label(value: String, font_size: int, color: Color, parent: Control) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label
