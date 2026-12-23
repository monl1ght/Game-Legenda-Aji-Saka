extends Control
## Kitab Aksara Jawa interaktif bergaya perkamen keraton:
## Tab 1: Aksara Jawa (Nglegena 5x4 interaktif + panel detail + bilah progres)
## Tab 2: Kamus Sabda (sabda pertarungan, filter kategori, & rincian efek)
## Tab 3: Tentang Aksara (sejarah Brahmi->Kawi->abugida, sajak Aji Saka, & Lontar)

const Aksara = preload("res://scripts/aksara.gd")
const UITheme = preload("res://scripts/ui/ui_theme.gd")

signal closed
signal tab_switched(tab_id: String)
signal aksara_selected(syl: String)
signal word_selected(word: String)

const TEX_DIR := "res://assets/ui/kitab/"
const INK_DARK := Color(0.24, 0.12, 0.04)
const INK_MID := Color(0.36, 0.21, 0.08)
const INK_MUTED := Color(0.45, 0.31, 0.16)
const GOLD_ACCENT := Color(0.74, 0.51, 0.16)

const ROW_MEANINGS := [
	"Bait I — “Ada utusan”: datangnya pengembara setia.",
	"Bait II — “Saling berselisih”: teguhnya dua sahabat menjaga janji.",
	"Bait III — “Sama-sama sakti”: seimbangnya kesaktian keduanya.",
	"Bait IV — “Menjadi mayat”: puncak kesetiaan hingga akhir hayat.",
]

const KIND_COLORS := {
	"serang": Color(0.60, 0.17, 0.13),
	"lindung": Color(0.18, 0.36, 0.58),
	"pulih": Color(0.24, 0.45, 0.17),
	"pusaka": Color(0.62, 0.43, 0.09),
}

var _dim: ColorRect
var _panel: Control
var _tab_btns: Dictionary = {}
var _active_tab := "aksara"
var _selected_syl := "ha"
var _selected_word := ""
var _filter_kind := ""

var _center_host: Control
var _right_host: Control
var _tex_cache: Dictionary = {}
var _style_cache: Dictionary = {}
var _flat_cache: Dictionary = {}
var _empty_focus: StyleBoxEmpty = StyleBoxEmpty.new()
var _tab_pages: Dictionary = {}
var _aksara_tiles: Dictionary = {}
var _aksara_unlocked: Dictionary = {}
var _kamus_rows: Array[Dictionary] = []
var _kamus_row_by_word: Dictionary = {}
var _kamus_filter_btns: Array[Dictionary] = []
var _close_btn: TextureButton = null
var _closing := false

func _get_flat_style(key: String, bg: Color, border: Color, bw: int, radius: int, pad_h: int = -1, pad_v: int = -1) -> StyleBoxFlat:
	if _flat_cache.has(key):
		return _flat_cache[key]
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	if pad_h >= 0:
		sb.content_margin_left = pad_h
		sb.content_margin_right = pad_h
	if pad_v >= 0:
		sb.content_margin_top = pad_v
		sb.content_margin_bottom = pad_v
	_flat_cache[key] = sb
	return sb

func _get_btn_states(key: String, bg: Color, border: Color, bw: int, radius: int) -> Dictionary:
	if _style_cache.has(key):
		return _style_cache[key]
	var normal := _get_flat_style(key + "_n", bg, border, bw, radius)
	var hover := _get_flat_style(key + "_h", bg.lightened(0.10), border.lightened(0.12), bw, radius)
	var pressed := _get_flat_style(key + "_p", bg.darkened(0.12), border, bw, radius)
	var d := {"normal": normal, "hover": hover, "pressed": pressed, "disabled": normal}
	_style_cache[key] = d
	return d

func _apply_cached_btn(btn: Button, key: String, bg: Color, border: Color, bw: int, radius: int) -> void:
	var states := _get_btn_states(key, bg, border, bw, radius)
	for st: String in states:
		btn.add_theme_stylebox_override(st, states[st])
	btn.add_theme_stylebox_override("focus", _empty_focus)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.attach_modal_input_shield(self)
	z_index = 115
	var gm := get_node_or_null("/root/Game")
	if gm:
		theme = gm.make_theme()

	_dim = ColorRect.new()
	_dim.color = Color(0.03, 0.02, 0.015, 0.0)
	_dim.size = size
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_close_kitab()
	)
	UITheme.attach_modal_input_shield(_dim)
	add_child(_dim)

	# Skala presisi agar kitab_frame.png (1065x684) pas elegan di layar 1280x720 (1020x655)
	var pw := 1020.0
	var ph := 655.0
	_panel = Control.new()
	_panel.position = Vector2((1280.0 - pw) * 0.5, 34.0)
	_panel.size = Vector2(pw, ph)
	_panel.pivot_offset = Vector2(pw * 0.5, ph * 0.5)
	_panel.scale = Vector2(0.94, 0.94)
	_panel.modulate.a = 0.0
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.attach_modal_input_shield(_panel)
	add_child(_panel)

	var frame_tex := _tex("kitab_frame.png")
	if frame_tex:
		var sh := TextureRect.new()
		sh.texture = frame_tex
		sh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sh.stretch_mode = TextureRect.STRETCH_SCALE
		sh.position = Vector2(0, 8)
		sh.size = Vector2(pw, ph)
		sh.modulate = Color(0.0, 0.0, 0.0, 0.52)
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.add_child(sh)

		var fr := TextureRect.new()
		fr.texture = frame_tex
		fr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		fr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fr.stretch_mode = TextureRect.STRETCH_SCALE
		fr.size = Vector2(pw, ph)
		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.add_child(fr)
	else:
		var fb := Panel.new()
		fb.size = Vector2(pw, ph)
		fb.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.94, 0.85, 0.68), UITheme.COL_GOLD, 3, 14, 16))
		_panel.add_child(fb)

	# Tombol tutup (X) terpisah dari papan sehingga membesar, berpendar, & menekan saat diinteraksi!
	var close_btn := TextureButton.new()
	var close_tex := _tex("btn_kitab_close.png")
	if close_tex:
		close_btn.texture_normal = close_tex
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	close_btn.ignore_texture_size = true
	close_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	var csz := Vector2(72, 72)
	close_btn.position = Vector2(927, 54)
	close_btn.size = csz
	close_btn.pivot_offset = csz * 0.5
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.tooltip_text = "Tutup Kitab Aksara (Esc)"
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.mouse_entered.connect(func() -> void:
		var tw_h := create_tween().set_parallel(true)
		tw_h.tween_property(close_btn, "scale", Vector2(1.09, 1.09), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw_h.tween_property(close_btn, "modulate", Color(1.20, 1.13, 1.04), 0.10)
	)
	close_btn.mouse_exited.connect(func() -> void:
		var tw_o := create_tween().set_parallel(true)
		tw_o.tween_property(close_btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_o.tween_property(close_btn, "modulate", Color.WHITE, 0.12)
	)
	close_btn.button_down.connect(func() -> void: close_btn.scale = Vector2(0.90, 0.90))
	close_btn.button_up.connect(func() -> void: close_btn.scale = Vector2(1.09, 1.09) if close_btn.is_hovered() else Vector2.ONE)
	close_btn.pressed.connect(_close_kitab)
	_close_btn = close_btn
	_panel.add_child(close_btn)

	# 3 Tab navigasi kolom kiri (Aksara Jawa, Kamus Sabda, Tentang Aksara)
	_build_sidebar_tabs()

	# Area tengah & kolom rincian kanan sejajar presisi dengan garis pemisah frame
	_center_host = Control.new()
	_center_host.position = Vector2(261, 118)
	_center_host.size = Vector2(476, 500)
	_panel.add_child(_center_host)

	_right_host = Control.new()
	_right_host.position = Vector2(762, 144)
	_right_host.size = Vector2(212, 366)
	_panel.add_child(_right_host)

	# Inisialisasi kata terbuka pertama agar Kamus Sabda langsung punya pratinjau
	for w in Aksara.WORDS.keys():
		if Game.word_visible_in_kitab(String(w)):
			_selected_word = String(w)
			break

	_switch_tab("aksara", false)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "color:a", 0.84, 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_panel, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(_panel, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _tex(filename: String) -> Texture2D:
	if _tex_cache.has(filename):
		return _tex_cache[filename]
	var p := TEX_DIR + filename
	var t: Texture2D = load(p) if ResourceLoader.exists(p) else null
	_tex_cache[filename] = t
	return t

func _clear_children(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

func _play_sfx(id: String, pitch := 0.04) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx(id, pitch)

func _build_sidebar_tabs() -> void:
	# Ornamen pemisah tipis di atas tombol navigasi kiri
	var div := UITheme.make_ornament_divider(168.0, Color(0.56, 0.36, 0.14, 0.68))
	div.position = Vector2(48, 140)
	_panel.add_child(div)

	var defs := [
		{"id": "aksara", "label": "Aksara Jawa", "glyph": Aksara.glyph("ha"), "icon": ""},
		{"id": "kamus", "label": "Kamus Sabda", "glyph": "", "icon": "ic_book.png"},
		{"id": "tentang", "label": "Tentang Aksara", "glyph": "", "icon": "ic_info.png"},
	]
	for i in defs.size():
		var d: Dictionary = defs[i]
		var btn := Button.new()
		btn.position = Vector2(38, 166 + i * 64)
		btn.size = Vector2(196, 52)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		var hb := HBoxContainer.new()
		hb.position = Vector2(16, 0)
		hb.size = Vector2(166, 52)
		hb.alignment = BoxContainer.ALIGNMENT_BEGIN
		hb.add_theme_constant_override("separation", 10)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(hb)

		var ic_slot := Control.new()
		ic_slot.custom_minimum_size = Vector2(28, 26)
		ic_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ic_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(ic_slot)

		var ic_glyph: Label = null
		var ic_tex: TextureRect = null
		if not String(d["glyph"]).is_empty():
			ic_glyph = Label.new()
			ic_glyph.text = String(d["glyph"])
			ic_glyph.size = Vector2(28, 49)
			ic_glyph.position = Vector2(0, -6.5)
			ic_glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ic_glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			ic_glyph.add_theme_font_override("font", Game.aksara_font)
			ic_glyph.add_theme_font_size_override("font_size", 24)
			ic_glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ic_slot.add_child(ic_glyph)
		else:
			ic_tex = TextureRect.new()
			ic_tex.texture = _tex(String(d["icon"]))
			ic_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			ic_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic_tex.position = Vector2(1, 0)
			ic_tex.size = Vector2(26, 26)
			ic_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ic_slot.add_child(ic_tex)

		var lbl_slot := Control.new()
		lbl_slot.custom_minimum_size = Vector2(126, 26)
		lbl_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lbl_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(lbl_slot)

		var lbl := Label.new()
		lbl.text = String(d["label"])
		lbl.position = Vector2(0, -1.5)
		lbl.size = Vector2(126, 26)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl_slot.add_child(lbl)

		var tid := String(d["id"])
		btn.pressed.connect(func() -> void: _switch_tab(tid, true))
		UITheme.attach_button_fx(btn, 1.03, 0.97, Color(1.08, 1.05, 1.01), false)
		_panel.add_child(btn)
		_tab_btns[tid] = {"btn": btn, "lbl": lbl, "ic_glyph": ic_glyph, "ic_tex": ic_tex}

func _style_tab_btn(tid: String, active: bool) -> void:
	var item: Dictionary = _tab_btns[tid]
	var btn: Button = item["btn"]
	var key := "tab_" + ("act" if active else "norm")
	if not _style_cache.has(key):
		var tex := _tex("tab_active.png" if active else "tab_normal.png")
		var states := {}
		if tex:
			for st in ["normal", "hover", "pressed"]:
				var s := StyleBoxTexture.new()
				s.texture = tex
				s.texture_margin_left = 18.0
				s.texture_margin_right = 18.0
				s.texture_margin_top = 14.0
				s.texture_margin_bottom = 14.0
				if st == "hover":
					s.modulate_color = Color(1.08, 1.05, 1.0)
				elif st == "pressed":
					s.modulate_color = Color(0.92, 0.88, 0.84)
				states[st] = s
		_style_cache[key] = states
	var cached: Dictionary = _style_cache[key]
	if not cached.is_empty():
		for st in cached:
			btn.add_theme_stylebox_override(st, cached[st])
		btn.add_theme_stylebox_override("focus", _empty_focus)
	else:
		_apply_cached_btn(btn, "tab_fb_%s" % ("on" if active else "off"), Color(0.55, 0.16, 0.10) if active else Color(0.95, 0.85, 0.65), GOLD_ACCENT, 2, 8)
	var lbl: Label = item["lbl"]
	lbl.add_theme_color_override("font_color", Color(0.99, 0.95, 0.84) if active else INK_DARK)
	if item["ic_glyph"] != null:
		(item["ic_glyph"] as Label).add_theme_color_override("font_color", Color(0.99, 0.94, 0.78) if active else INK_DARK)

func _switch_tab(tab_id: String, with_sfx: bool) -> void:
	if with_sfx:
		_play_sfx("ui_click")
	_active_tab = tab_id
	for tid in _tab_btns:
		_style_tab_btn(tid, tid == tab_id)
	if not _tab_pages.has(tab_id):
		var page := Control.new()
		page.size = _center_host.size
		_center_host.add_child(page)
		_tab_pages[tab_id] = page
		match tab_id:
			"aksara":
				_build_tab_aksara(page)
			"kamus":
				_build_tab_kamus(page)
			"tentang":
				_build_tab_tentang(page)
	for tid: String in _tab_pages:
		(_tab_pages[tid] as Control).visible = (tid == tab_id)
	match tab_id:
		"aksara":
			var idx := Aksara.SYLLABLES.find(_selected_syl)
			if idx < 0:
				idx = 0
			var syl: String = Aksara.SYLLABLES[idx]
			_render_aksara_detail(syl, idx + 1, bool(_aksara_unlocked.get(syl, false)))
		"kamus":
			_render_word_detail(_selected_word)
		"tentang":
			_render_tentang_right()
	tab_switched.emit(tab_id)

# ==============================================================================
# TAB 1: AKSARA JAWA (NGLEGENA 5x4 INTERAKTIF)
# ==============================================================================
func _build_tab_aksara(host: Control) -> void:
	_add_center_header("Aksara Jawa (Nglegena)", "20 aksara dasar Jawa yang digunakan untuk menulis suku kata.", host)

	var known: Array = Game.known()
	var grid := GridContainer.new()
	grid.columns = 5
	grid.position = Vector2(5, 72)
	grid.add_theme_constant_override("h_separation", 9)
	grid.add_theme_constant_override("v_separation", 8)
	host.add_child(grid)

	_aksara_tiles.clear()
	_aksara_unlocked.clear()
	for i in Aksara.SYLLABLES.size():
		var syl: String = Aksara.SYLLABLES[i]
		var ok: bool = known.has(syl)
		var is_sel: bool = (syl == _selected_syl)
		var tile := _make_aksara_tile(syl, ok, is_sel)
		_aksara_tiles[syl] = tile
		_aksara_unlocked[syl] = ok
		var idx1 := i + 1
		tile.pressed.connect(func() -> void:
			_play_sfx("card" if ok else "ui_hover", 0.04)
			var prev := _selected_syl
			_selected_syl = syl
			if prev != syl:
				if _aksara_tiles.has(prev):
					_style_aksara_tile(_aksara_tiles[prev], bool(_aksara_unlocked.get(prev, false)), false)
				_style_aksara_tile(tile, ok, true)
			_render_aksara_detail(syl, idx1, ok)
			aksara_selected.emit(syl)
		)
		grid.add_child(tile)

	# Bilah progres perolehan di bawah grid (Aksara Diperoleh: X / 20  [===]  N%)
	_build_aksara_progress_bar(known.size(), host)

func _style_aksara_tile(b: Button, unlocked: bool, selected: bool) -> void:
	var tname := "tile_locked.png" if not unlocked else ("tile_selected.png" if selected else "tile_unlocked.png")
	if not _style_cache.has(tname):
		var tex := _tex(tname)
		var states := {}
		if tex:
			for st in ["normal", "hover", "pressed"]:
				var s := StyleBoxTexture.new()
				s.texture = tex
				if st == "hover":
					s.modulate_color = Color(1.08, 1.05, 1.0)
				elif st == "pressed":
					s.modulate_color = Color(0.93, 0.89, 0.84)
				states[st] = s
		_style_cache[tname] = states
	var cached: Dictionary = _style_cache[tname]
	if not cached.is_empty():
		for st in cached:
			b.add_theme_stylebox_override(st, cached[st])
		b.add_theme_stylebox_override("focus", _empty_focus)
	else:
		_apply_cached_btn(b, "ak_fb_%s_%s" % ["u" if unlocked else "l", "s" if selected else "n"], Color(0.96, 0.86, 0.64) if unlocked else Color(0.54, 0.43, 0.30), GOLD_ACCENT, 2, 8)

func _make_aksara_tile(syl: String, unlocked: bool, selected: bool) -> Button:
	var sz := Vector2(86, 78)
	var b := Button.new()
	b.custom_minimum_size = sz
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_style_aksara_tile(b, unlocked, selected)

	if unlocked:
		var gl := Label.new()
		gl.text = Aksara.glyph(syl)
		# Kompensasi metrik vertikal NotoSansJavanese (dy=-5.0 @28) agar tinta tepat di tengah bidang krem [3..60.75]
		gl.position = Vector2(0, 8.0)
		gl.size = Vector2(sz.x, 58)
		gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		gl.add_theme_font_override("font", Game.aksara_font)
		gl.add_theme_font_size_override("font_size", 28)
		gl.add_theme_color_override("font_color", INK_DARK)
		gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(gl)
	else:
		var lk := TextureRect.new()
		lk.texture = _tex("ic_lock.png")
		lk.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		lk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lk.position = Vector2((sz.x - 24.0) * 0.5, 20.0)
		lk.size = Vector2(24, 24)
		lk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lk)

	# Pita cokelat dalam tile_unlocked/tile_selected terukur presisi; posisi y=55.5 memusatkan huruf Latin termasuk ekor "y" di "Nya"
	var sl := Label.new()
	sl.text = String(syl).capitalize()
	sl.position = Vector2(0, 55.5)
	sl.size = Vector2(sz.x, 16)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sl.add_theme_font_size_override("font_size", 11)
	sl.add_theme_color_override("font_color", Color(0.99, 0.94, 0.82) if unlocked else Color(0.90, 0.82, 0.68))
	sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sl)
	return b

func _build_aksara_progress_bar(count: int, host: Control) -> void:
	var row := Control.new()
	row.position = Vector2(5, 434)
	row.size = Vector2(466, 40)
	host.add_child(row)

	var ic := TextureRect.new()
	ic.texture = _tex("ic_crossed.png")
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.position = Vector2(0, 6)
	ic.size = Vector2(26, 26)
	row.add_child(ic)

	var lbl := Label.new()
	lbl.text = "Aksara Diperoleh: %d / 20" % count
	lbl.position = Vector2(32, 8)
	lbl.size = Vector2(182, 24)
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", INK_DARK)
	row.add_child(lbl)

	var track := Panel.new()
	track.position = Vector2(216, 13)
	track.size = Vector2(196, 14)
	track.add_theme_stylebox_override("panel", _get_flat_style("ak_track", Color(0.28, 0.16, 0.06, 0.95), Color(0.68, 0.46, 0.16), 1, 7))
	row.add_child(track)

	var ratio := clampf(float(count) / 20.0, 0.0, 1.0)
	if ratio > 0.0:
		var fill := Panel.new()
		fill.position = Vector2(2, 2)
		fill.size = Vector2(maxf(8.0, 192.0 * ratio), 10)
		fill.add_theme_stylebox_override("panel", _get_flat_style("ak_fill", Color(0.95, 0.76, 0.24), Color(0.95, 0.76, 0.24), 0, 5))
		track.add_child(fill)

	# Bilah progres perolehan sejajar dengan lebar grid 5 kolom
	var pl_bg := 420
	var pct_box := PanelContainer.new()
	pct_box.position = Vector2(pl_bg, 7)
	pct_box.add_theme_stylebox_override("panel", _get_flat_style("ak_pct", Color(0.35, 0.19, 0.07, 0.96), GOLD_ACCENT, 1, 6, 8, 1))
	row.add_child(pct_box)

	var pl := Label.new()
	pl.text = "%d%%" % int(round(ratio * 100.0))
	pl.add_theme_font_size_override("font_size", 13)
	pl.add_theme_color_override("font_color", Color(0.99, 0.94, 0.80))
	pct_box.add_child(pl)

func _render_aksara_detail(syl: String, order: int, unlocked: bool) -> void:
	_clear_children(_right_host)
	@warning_ignore("integer_division")
	var row_idx := (order - 1) / 5
	var pos_in_row := ((order - 1) % 5) + 1

	var pq := _make_right_plaque(Vector2(40, 6), Vector2(132, 132))
	_right_host.add_child(pq)

	if unlocked:
		var gl := Label.new()
		gl.text = Aksara.glyph(syl)
		# Kompensasi area terbuka di atas pill (120px) + metrik vertikal NotoSansJavanese (dy=-11.0 @58)
		gl.position = Vector2(0, 11.0)
		gl.size = Vector2(pq.size.x, 120.0)
		gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		gl.add_theme_font_override("font", Game.aksara_font)
		gl.add_theme_font_size_override("font_size", 58)
		gl.add_theme_color_override("font_color", INK_DARK)
		pq.add_child(gl)
	else:
		var lk := TextureRect.new()
		lk.texture = _tex("ic_lock.png")
		lk.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		lk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lk.position = Vector2(44, 38)
		lk.size = Vector2(44, 44)
		pq.add_child(lk)

	var pill := _make_right_pill(Vector2(46, 126), Vector2(120, 30), String(syl).capitalize() if unlocked else "Terkunci")
	_right_host.add_child(pill)

	var rows := []
	if unlocked:
		rows = [
			["Bacaan", syl],
			["Urutan", "%d / 20" % order],
			["Baris", "%s (%d/5)" % [Aksara.GROUP_NAMES[row_idx], pos_in_row]],
			["Makna", ROW_MEANINGS[row_idx]],
		]
	else:
		var unlock_note := "Masuk Chapter 3" if row_idx == 1 else ("Selesai Chapter 3" if row_idx == 2 else "Selesai Chapter 6")
		rows = [
			["Aksara", String(syl).capitalize()],
			["Urutan", "%d / 20" % order],
			["Status", "Terkunci — %s untuk membuka baris %s." % [unlock_note, Aksara.GROUP_NAMES[row_idx]]],
		]
	_build_right_info_card(Vector2(4, 168), Vector2(208, 0), rows)

# ==============================================================================
# TAB 2: KAMUS SABDA (SABDA UTAMA + RAHASIA + FILTER KATEGORI + DETAIL)
# ==============================================================================
func _build_tab_kamus(host: Control) -> void:
	_add_center_header("Kamus Sabda", "%d Sabda Utama  •  %d Sabda Rahasia temuan manual." % [Aksara.CORE_WORDS.size(), Aksara.secret_word_count()], host)
	var known: Array = Game.known()

	var counts := {"serang": 0, "lindung": 0, "pulih": 0, "pusaka": 0}
	var core_unlocked := 0
	var secret_unlocked := 0
	var all_words := Aksara.WORDS.keys()
	for w in all_words:
		var ws := String(w)
		var k := String(Aksara.WORDS[ws]["k"])
		counts[k] = counts.get(k, 0) + 1
		if Aksara.is_core(ws) and Game.word_visible_in_kitab(ws):
			core_unlocked += 1
		elif Aksara.is_secret(ws) and Game.discovered_secrets.has(ws):
			secret_unlocked += 1
	var unlocked_total := core_unlocked + secret_unlocked
	var total_words := all_words.size()
	var locked_total := total_words - unlocked_total

	# Panel ringkasan + tombol filter kategori
	var top_bar := Panel.new()
	top_bar.position = Vector2(4, 68)
	top_bar.size = Vector2(468, 52)
	top_bar.add_theme_stylebox_override("panel", _get_flat_style("kamus_top", Color(0.95, 0.85, 0.64, 0.90), Color(0.68, 0.46, 0.18, 0.85), 1, 8))
	host.add_child(top_bar)

	var icb := TextureRect.new()
	icb.texture = _tex("ic_book.png")
	icb.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icb.position = Vector2(10, 15)
	icb.size = Vector2(22, 22)
	top_bar.add_child(icb)

	var st_lbl := Label.new()
	st_lbl.text = "Utama: %d/%d • Rahasia: %d/%d" % [core_unlocked, Aksara.CORE_WORDS.size(), secret_unlocked, Aksara.secret_word_count()]
	st_lbl.position = Vector2(36, 14)
	st_lbl.size = Vector2(188, 24)
	st_lbl.add_theme_font_size_override("font_size", 12)
	st_lbl.add_theme_color_override("font_color", INK_DARK)
	top_bar.add_child(st_lbl)

	# 4 tombol filter kategori (klik untuk saring, klik lagi untuk tampilkan semua)
	var fdefs := [
		["serang", "ic_serang.png", "Serang"],
		["lindung", "ic_lindung.png", "Lindung"],
		["pulih", "ic_pulih.png", "Pulih"],
		["pusaka", "ic_pusaka.png", "Pusaka"],
	]
	_kamus_filter_btns.clear()
	for fi in fdefs.size():
		var fd: Array = fdefs[fi]
		var fk := String(fd[0])
		var active_f := (_filter_kind == fk)
		var fb := Button.new()
		fb.position = Vector2(226 + fi * 59, 6)
		fb.size = Vector2(56, 40)
		fb.focus_mode = Control.FOCUS_NONE
		fb.tooltip_text = "Saring: %s (%d)" % [fd[2], counts[fk]]
		fb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var fbg: Color = KIND_COLORS[fk] if active_f else Color(0.86, 0.72, 0.46, 0.65)
		_apply_cached_btn(fb, "flt_%s_%s" % [fk, "on" if active_f else "off"], fbg, GOLD_ACCENT if active_f else Color(0.62, 0.42, 0.16, 0.65), 1, 6)
		fb.pressed.connect(func() -> void:
			_play_sfx("ui_click")
			_filter_kind = "" if _filter_kind == fk else fk
			_apply_kamus_filter_in_place()
		)
		UITheme.attach_button_fx(fb, 1.04, 0.96, Color(1.10, 1.06, 1.02), false)
		top_bar.add_child(fb)

		var fic := TextureRect.new()
		fic.texture = _tex(String(fd[1]))
		fic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		fic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fic.position = Vector2(19, 3)
		fic.size = Vector2(18, 18)
		fic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fb.add_child(fic)

		var fl := Label.new()
		fl.text = "%s(%d)" % [fd[2].substr(0, 3), counts[fk]]
		fl.position = Vector2(0, 22)
		fl.size = Vector2(56, 16)
		fl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fl.add_theme_font_size_override("font_size", 10)
		fl.add_theme_color_override("font_color", Color.WHITE if active_f else INK_DARK)
		fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fb.add_child(fl)
		_kamus_filter_btns.append({"btn": fb, "lbl": fl, "kind": fk})

	# Daftar kata dapat digulir (build semua baris sekali, saring via visible!)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(4, 128)
	scroll.size = Vector2(468, 304)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_style_scrollbar(scroll)
	host.add_child(scroll)

	var list_vb := VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 6)
	scroll.add_child(list_vb)

	var unlocked_list: Array = []
	var locked_list: Array = []
	for w in all_words:
		var ws := String(w)
		if Game.word_visible_in_kitab(ws):
			unlocked_list.append(ws)
		else:
			locked_list.append(ws)
	var word_order := func(a: String, b: String) -> bool:
		var ac := Aksara.CORE_WORDS.find(a)
		var bc := Aksara.CORE_WORDS.find(b)
		var a_is_core := ac >= 0
		var b_is_core := bc >= 0
		if a_is_core != b_is_core:
			return a_is_core
		if a_is_core:
			return ac < bc
		return all_words.find(a) < all_words.find(b)
	unlocked_list.sort_custom(word_order)
	locked_list.sort_custom(word_order)

	if _selected_word.is_empty() and not unlocked_list.is_empty():
		_selected_word = String(unlocked_list[0])

	_kamus_rows.clear()
	_kamus_row_by_word.clear()
	var locked_style := _get_flat_style("km_locked_row", Color(0.68, 0.56, 0.40, 0.72), Color(0.48, 0.37, 0.24, 0.65), 1, 7)
	var locked_pill := _get_flat_style("km_locked_pill", Color(0.42, 0.28, 0.14), Color(0.42, 0.28, 0.14), 0, 8, 8, 1)

	for w_raw in unlocked_list:
		var w := String(w_raw)
		var info: Dictionary = Aksara.WORDS[w]
		var kind := String(info["k"])
		var is_sel := (w == _selected_word)
		var row_btn := Button.new()
		row_btn.custom_minimum_size = Vector2(444, 42)
		row_btn.focus_mode = Control.FOCUS_NONE
		row_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		row_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_style_kamus_row(row_btn, is_sel)

		var rhb := HBoxContainer.new()
		rhb.position = Vector2(10, 0)
		rhb.size = Vector2(424, 42)
		rhb.add_theme_constant_override("separation", 8)
		rhb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row_btn.add_child(rhb)

		var ric := TextureRect.new()
		ric.texture = _tex("ic_%s.png" % kind)
		ric.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		ric.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ric.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ric.custom_minimum_size = Vector2(20, 20)
		ric.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ric.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rhb.add_child(ric)

		var wn := Label.new()
		wn.text = ("★ " if Aksara.is_secret(w) else "") + String(w).capitalize()
		wn.custom_minimum_size = Vector2(114, 0)
		wn.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		wn.add_theme_font_size_override("font_size", 15)
		wn.add_theme_color_override("font_color", INK_DARK)
		wn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rhb.add_child(wn)

		var kpill := PanelContainer.new()
		kpill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		kpill.custom_minimum_size = Vector2(68, 0)
		kpill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kpill.add_theme_stylebox_override("panel", _get_flat_style("kpill_" + kind, KIND_COLORS[kind], KIND_COLORS[kind], 0, 8, 7, 1))
		var kl := Label.new()
		kl.text = Aksara.KIND_NAMES[kind] if kind != "pusaka" else "Pusaka"
		kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		kl.add_theme_font_size_override("font_size", 11)
		kl.add_theme_color_override("font_color", Color.WHITE)
		kl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kpill.add_child(kl)
		rhb.add_child(kpill)

		var ml := Label.new()
		ml.text = String(info["arti"])
		ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ml.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ml.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		ml.add_theme_font_size_override("font_size", 13)
		ml.add_theme_color_override("font_color", INK_MID)
		ml.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rhb.add_child(ml)

		row_btn.pressed.connect(func() -> void:
			_play_sfx("ui_click")
			var prev := _selected_word
			_selected_word = w
			if prev != w:
				if _kamus_row_by_word.has(prev):
					_style_kamus_row(_kamus_row_by_word[prev], false)
				_style_kamus_row(row_btn, true)
			_render_word_detail(w)
			word_selected.emit(w)
		)
		UITheme.attach_button_fx(row_btn, 1.015, 0.99, Color(1.06, 1.04, 1.01), false)
		row_btn.visible = _filter_kind.is_empty() or kind == _filter_kind
		list_vb.add_child(row_btn)
		_kamus_rows.append({"node": row_btn, "kind": kind})
		_kamus_row_by_word[w] = row_btn

	for w in locked_list:
		var kind := String(Aksara.WORDS[String(w)]["k"])
		var lr := Panel.new()
		lr.custom_minimum_size = Vector2(444, 40)
		lr.mouse_filter = Control.MOUSE_FILTER_PASS
		lr.add_theme_stylebox_override("panel", locked_style)

		var lhb := HBoxContainer.new()
		lhb.position = Vector2(12, 0)
		lhb.size = Vector2(420, 40)
		lhb.add_theme_constant_override("separation", 10)
		lhb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lr.add_child(lhb)

		var lic := TextureRect.new()
		lic.texture = _tex("ic_lock.png")
		lic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		lic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lic.custom_minimum_size = Vector2(18, 18)
		lic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lhb.add_child(lic)

		var ql := Label.new()
		ql.text = "???"
		ql.custom_minimum_size = Vector2(102, 0)
		ql.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ql.add_theme_font_size_override("font_size", 15)
		ql.add_theme_color_override("font_color", INK_DARK)
		lhb.add_child(ql)

		var lpill := PanelContainer.new()
		lpill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lpill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lpill.add_theme_stylebox_override("panel", locked_pill)
		var is_sec_locked := Aksara.is_secret(String(w))
		var lpt := Label.new()
		lpt.text = "Sabda Rahasia" if is_sec_locked else "Terkunci"
		lpt.add_theme_font_size_override("font_size", 11)
		lpt.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56) if is_sec_locked else Color(0.96, 0.90, 0.78))
		lpill.add_child(lpt)
		lhb.add_child(lpill)

		if is_sec_locked:
			var hl := Label.new()
			hl.text = "Temukan manual di battle"
			hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			hl.add_theme_font_size_override("font_size", 11)
			hl.add_theme_color_override("font_color", INK_MUTED)
			lhb.add_child(hl)

		lr.visible = _filter_kind.is_empty() or kind == _filter_kind
		list_vb.add_child(lr)
		_kamus_rows.append({"node": lr, "kind": kind})

	# Bar kaki mahoni gelap (Sabda Utama | Sabda Rahasia | Terkunci)
	var foot := Panel.new()
	foot.position = Vector2(4, 440)
	foot.size = Vector2(468, 36)
	foot.add_theme_stylebox_override("panel", _get_flat_style("km_foot", Color(0.32, 0.17, 0.06, 0.96), GOLD_ACCENT, 1, 8))
	host.add_child(foot)

	var flbl := Label.new()
	flbl.text = "◆  Utama: %d/%d  |  Rahasia: %d/%d  |  Terkunci: %d  ◆" % [core_unlocked, Aksara.CORE_WORDS.size(), secret_unlocked, Aksara.secret_word_count(), locked_total]
	flbl.size = foot.size
	flbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	flbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	flbl.add_theme_font_size_override("font_size", 13)
	flbl.add_theme_color_override("font_color", Color(0.99, 0.93, 0.78))
	foot.add_child(flbl)

func _style_kamus_row(btn: Button, is_sel: bool) -> void:
	if is_sel:
		_apply_cached_btn(btn, "km_row_sel", Color(0.99, 0.87, 0.45, 0.96), Color(0.82, 0.56, 0.14), 2, 7)
	else:
		_apply_cached_btn(btn, "km_row_n", Color(0.96, 0.88, 0.70, 0.92), Color(0.70, 0.50, 0.24, 0.75), 1, 7)

func _apply_kamus_filter_in_place() -> void:
	for fb_info: Dictionary in _kamus_filter_btns:
		var fk: String = String(fb_info["kind"])
		var active_f := (_filter_kind == fk)
		var fbg: Color = KIND_COLORS[fk] if active_f else Color(0.86, 0.72, 0.46, 0.65)
		_apply_cached_btn(fb_info["btn"], "flt_%s_%s" % [fk, "on" if active_f else "off"], fbg, GOLD_ACCENT if active_f else Color(0.62, 0.42, 0.16, 0.65), 1, 6)
		(fb_info["lbl"] as Label).add_theme_color_override("font_color", Color.WHITE if active_f else INK_DARK)
	for row: Dictionary in _kamus_rows:
		(row["node"] as Control).visible = _filter_kind.is_empty() or String(row["kind"]) == _filter_kind

func _render_word_detail(w: String) -> void:
	_clear_children(_right_host)
	if w.is_empty() or not Aksara.WORDS.has(w):
		return
	var info: Dictionary = Aksara.WORDS[w]
	var kind := String(info["k"])
	var pq := _make_right_plaque(Vector2(28, 6), Vector2(160, 120))
	_right_host.add_child(pq)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 0)
	vb.position = Vector2(0, 8)
	vb.size = Vector2(pq.size.x, pq.size.y - 16.0)
	pq.add_child(vb)

	var wl := Label.new()
	wl.text = String(w).capitalize()
	wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wl.add_theme_font_size_override("font_size", 24 if w.length() <= 7 else 19)
	wl.add_theme_color_override("font_color", INK_DARK)
	vb.add_child(wl)

	var gs := ""
	var syls: Array = Aksara.parse(w)
	for s in syls:
		gs += Aksara.glyph(s)
	var g_wrap := Control.new()
	g_wrap.custom_minimum_size = Vector2(pq.size.x, 34)
	g_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(g_wrap)
	var gl := Label.new()
	gl.text = gs
	gl.position = Vector2(0, -1.0)
	gl.size = Vector2(pq.size.x, 45)
	gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gl.add_theme_font_override("font", Game.aksara_font)
	gl.add_theme_font_size_override("font_size", 22 if syls.size() <= 4 else 16)
	gl.add_theme_color_override("font_color", INK_MID)
	g_wrap.add_child(gl)

	var pill := _make_right_pill(Vector2(44, 118), Vector2(128, 30), Aksara.KIND_NAMES[kind], KIND_COLORS[kind])
	_right_host.add_child(pill)

	var base_pwr := int(round(Aksara.base_power(w)))
	var efek := "Serangan Dasar 2 aksara (~%d daya)." % base_pwr
	if kind == "serang" and syls.size() >= 3 and syls.size() < 5:
		efek = "Serangan kombo jarak dekat (%d hit, ~%d daya)." % [4 if syls.size() == 3 else 6, base_pwr]
	elif kind == "serang" and syls.size() >= 5:
		efek = "Serangan area (AOE) seluruh musuh (~%d daya)." % base_pwr
	elif kind == "lindung":
		efek = "Perisai seluruh tim (+%d, permanen hingga hancur, pantul %d DMG 1×/serangan)." % [int(round(Aksara.base_shield(w))), Aksara.SHIELD_THORNS_DMG]
	elif kind == "pulih":
		efek = "Memulihkan rekan (%% HP terendah) (+%d HP)." % base_pwr
	elif kind == "pusaka":
		var own := Aksara.pusaka_owner(w)
		var own_txt := ("eksklusif %s " % own) if not own.is_empty() else ""
		efek = "Sabda Pusaka %ske semua musuh (~%d daya). Minimal 1× & maksimal 2×/laga (yang ke-2 sangat langka)." % [own_txt, base_pwr]

	var raw_arti := String(info["arti"])
	var nice_arti := (raw_arti.substr(0, 1).to_upper() + raw_arti.substr(1)) if not raw_arti.is_empty() else ""
	var rows := [
		["Arti", nice_arti + "."],
		["Suku", "-".join(syls)],
		["Efek", efek],
	]
	_build_right_info_card(Vector2(4, 158), Vector2(208, 0), rows)

# ==============================================================================
# TAB 3: TENTANG AKSARA JAWA (SEJARAH & LONTAR)
# ==============================================================================
func _build_tab_tentang(host: Control) -> void:
	_add_center_header("Tentang Aksara Jawa", "Asal-usul sejarah Hanacaraka & falsafah kesetiaan.", host)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(6, 70)
	scroll.size = Vector2(466, 404)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_style_scrollbar(scroll)
	host.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 10)
	scroll.add_child(vb)

	var sections := [
		[
			"Asal-Usul & Rumpun Aksara Nusantara",
			"Aksara Jawa — dikenal pula sebagai Hanacaraka, Carakan, atau Dentawyanjana — merupakan sistem tulisan abugida turunan aksara Brahmi India melalui aksara Kawi. Sejak abad ke-15 hingga ke-20, aksara ini berkerabat erat dengan aksara Bali dan ikut mengakar dalam penulisan Sunda, Madura, Sasak, Melayu, hingga Sanskerta dan Kawi."
		],
		[
			"Empat Bait Sajak Kesetiaan Aji Saka",
			"• Ha Na Ca Ra Ka — Ada utusan (Dora & Sembada)\n• Da Ta Sa Wa La — Saling berselisih pendapat\n• Pa Dha Ja Ya Nya — Sama-sama sakti dalam bertarung\n• Ma Ga Ba Tha Nga — Sama-sama menjadi mayat demi menepati janji"
		],
		[
			"Warisan Budaya & Moral Cerita",
			"Kisah tertua Aji Saka tercantum dalam Serat Manik Moyo karya Karta Mursadah (terbit ulang 1852). Moralnya mengajarkan keteguhan pada cita-cita, hormat terhadap budaya negeri tempat kita berpijak, serta kesetiaan dan kebijaksanaan dalam memegang janji."
		],
	]
	var card_sb := _get_flat_style("tentang_card", Color(0.96, 0.87, 0.68, 0.92), Color(0.68, 0.46, 0.18, 0.80), 1, 8, 14, 10)
	for sec in sections:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(442, 0)
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_theme_stylebox_override("panel", card_sb)

		var cvb := VBoxContainer.new()
		cvb.add_theme_constant_override("separation", 4)
		card.add_child(cvb)

		var ht := Label.new()
		ht.text = String(sec[0])
		ht.add_theme_font_size_override("font_size", 15)
		ht.add_theme_color_override("font_color", Color(0.55, 0.16, 0.10))
		cvb.add_child(ht)

		var bt := Label.new()
		bt.text = String(sec[1])
		bt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bt.add_theme_font_size_override("font_size", 13)
		bt.add_theme_color_override("font_color", INK_DARK)
		cvb.add_child(bt)

		vb.add_child(card)

func _render_tentang_right() -> void:
	_clear_children(_right_host)
	# Panel kanan ringkasan warisan & progres Lontar
	var pq := _make_right_plaque(Vector2(34, 6), Vector2(148, 120))
	_right_host.add_child(pq)
	var bimg := TextureRect.new()
	bimg.texture = _tex("ic_book.png")
	bimg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bimg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bimg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bimg.position = Vector2(44, 30)
	bimg.size = Vector2(60, 60)
	pq.add_child(bimg)

	_right_host.add_child(_make_right_pill(Vector2(34, 118), Vector2(148, 30), "Serat Manik Moyo"))
	_build_right_info_card(Vector2(4, 158), Vector2(208, 0), [
		["Aksara", "%d / 20" % Game.known().size()],
		["Lontar", "%d terkumpul" % Game.lontar],
		["Progres", "%d / %d chapter" % [Game.cleared.size(), Game.NODE_ORDER.size()]],
		["Sumber", "Karta Mursadah (1852)"],
	])

# ==============================================================================
# KOMPONEN BERSAMA PANEL TENGAH & KANAN
# ==============================================================================
func _add_center_header(title: String, sub: String, host: Control) -> void:
	var hdr_row := Control.new()
	hdr_row.position = Vector2(8, 6)
	hdr_row.size = Vector2(460, 32)
	host.add_child(hdr_row)

	var hl := Label.new()
	hl.text = title
	hl.size = hdr_row.size
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hl.add_theme_font_size_override("font_size", 23)
	hl.add_theme_color_override("font_color", INK_DARK)
	hdr_row.add_child(hl)

	# Hiasan garis ornamen tipis mengapit judul (lebih bersih dari tanda ~)
	var line_w := 74.0 if title.length() > 14 else 112.0
	for lx: float in [12.0, 460.0 - 12.0 - line_w]:
		var ln := ColorRect.new()
		ln.color = Color(0.60, 0.39, 0.16, 0.72)
		ln.position = Vector2(lx, 15.0)
		ln.size = Vector2(line_w, 2.0)
		ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr_row.add_child(ln)

	var sl := Label.new()
	sl.text = sub
	sl.position = Vector2(8, 40)
	sl.size = Vector2(460, 22)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.add_theme_font_size_override("font_size", 13)
	sl.add_theme_color_override("font_color", INK_MID)
	host.add_child(sl)

func _make_right_plaque(pos: Vector2, sz: Vector2) -> Control:
	var c := Control.new()
	c.position = pos
	c.size = sz
	var tr := TextureRect.new()
	tr.texture = _tex("plaque_detail.png")
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.size = sz
	c.add_child(tr)
	return c

func _make_right_pill(pos: Vector2, sz: Vector2, txt: String, bg: Color = Color(0.36, 0.20, 0.07)) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = pos
	p.size = sz
	p.add_theme_stylebox_override("panel", _get_flat_style("rpill_" + bg.to_html(false), bg, Color(0.90, 0.72, 0.34), 2, 12))
	var l := Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", Color(0.99, 0.95, 0.84))
	p.add_child(l)
	return p

func _style_scrollbar(scroll: ScrollContainer) -> void:
	var vb := scroll.get_v_scroll_bar()
	if vb == null:
		return
	vb.custom_minimum_size = Vector2(10, 0)
	vb.add_theme_stylebox_override("scroll", _get_flat_style("sb_track", Color(0.76, 0.62, 0.38, 0.55), Color.TRANSPARENT, 0, 5))
	var g_norm := _get_flat_style("sb_grab", Color(0.45, 0.25, 0.08), Color.TRANSPARENT, 0, 5)
	var g_hi := _get_flat_style("sb_grab_hi", Color(0.58, 0.34, 0.12), Color.TRANSPARENT, 0, 5)
	vb.add_theme_stylebox_override("grabber", g_norm)
	vb.add_theme_stylebox_override("grabber_highlight", g_hi)
	vb.add_theme_stylebox_override("grabber_pressed", g_hi)

func _build_right_info_card(pos: Vector2, sz: Vector2, rows: Array) -> void:
	var p := PanelContainer.new()
	p.position = pos
	p.custom_minimum_size = Vector2(sz.x, 0)
	p.size = Vector2(sz.x, 0)
	p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	p.add_theme_stylebox_override("panel", _get_flat_style("rcard", Color(0.96, 0.87, 0.68, 0.92), Color(0.68, 0.46, 0.18, 0.85), 1, 8, 10, 10))
	_right_host.add_child(p)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	p.add_child(vb)

	for r in rows:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 5)
		var kl := Label.new()
		kl.text = "%s :" % String(r[0])
		kl.custom_minimum_size = Vector2(52, 0)
		kl.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		kl.add_theme_font_size_override("font_size", 13)
		kl.add_theme_color_override("font_color", INK_MID)
		hb.add_child(kl)

		var vl := Label.new()
		vl.text = String(r[1])
		vl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vl.add_theme_font_size_override("font_size", 13)
		vl.add_theme_color_override("font_color", INK_DARK)
		hb.add_child(vl)
		vb.add_child(hb)

func _close_kitab() -> void:
	if _closing:
		return
	_closing = true
	_play_sfx("ui_click")
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "color:a", 0.0, 0.18)
	tw.tween_property(_panel, "modulate:a", 0.0, 0.18)
	tw.tween_property(_panel, "scale", Vector2(0.94, 0.94), 0.18).set_trans(Tween.TRANS_QUAD)
	tw.chain().tween_callback(func() -> void:
		closed.emit()
		queue_free()
	)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close_kitab()
