extends Control
## Layar Kredit Sinematis Penutup — "Purnaning Lelakon" (MONLIGHT STUDIO, 2026).
## Dirancang selaras dengan durasi bgm_hanacaraka.ogg (~142 dtk), full-bleed 1280x720:
## - 6 pelat montase emosional berbasis Sprite2D (Ken Burns sub-pixel bebas getar).
## - Seluruh daftar kredit dirender 1x ke SubViewport lalu digerakkan sebagai Sprite2D
##   dengan filter linear GPU sehingga guliran 100% halus tanpa jitter pixel-snapping.
## - Tombol memakai desain resmi ornamen Jawa milik proyek (choice_btn_normal/hover.png).
## - Tahan [Spasi] / [Panah Bawah] untuk mempercepat, [Esc] / Lewati ke kartu akhir.

const UITheme = preload("res://scripts/ui/ui_theme.gd")

const TEX_LOGO := "res://assets/ui/menu_logo.png"
const TEX_BTN_NORM := "res://assets/ui/choice_btn_normal.png"
const TEX_BTN_HOVER := "res://assets/ui/choice_btn_hover.png"

const SLIDES := [
	{"path": "res://assets/cinematics/hanacaraka_senja/trio.png",      "start": 0.0,  "end": 28.0, "s0": 1.03, "s1": 1.10, "p0": Vector2(-8, 0),  "p1": Vector2(10, -4), "tint": Color(1.0, 0.96, 0.90), "dim": 0.42},
	{"path": "res://assets/cinematics/majeti_senja/kenangan.png",      "start": 25.5, "end": 46.0, "s0": 1.09, "s1": 1.02, "p0": Vector2(10, -4), "p1": Vector2(-8, 4),  "tint": Color(1.0, 0.95, 0.88), "dim": 0.44},
	{"path": "res://assets/cinematics/majeti_senja/senja_akhir.png",   "start": 43.5, "end": 62.5, "s0": 1.02, "s1": 1.09, "p0": Vector2(0, -6),  "p1": Vector2(0, 8),   "tint": Color(0.95, 0.86, 0.84), "dim": 0.50},
	{"path": "res://assets/cinematics/hanacaraka_senja/carve.png",     "start": 60.0, "end": 80.0, "s0": 1.08, "s1": 1.01, "p0": Vector2(-10, 0), "p1": Vector2(8, -2),  "tint": Color(0.92, 0.94, 1.0),  "dim": 0.50},
	{"path": "res://assets/cinematics/hanacaraka_senja/dua_makam.png", "start": 77.5, "end": 97.5, "s0": 1.02, "s1": 1.08, "p0": Vector2(6, 4),   "p1": Vector2(-6, -4), "tint": Color(0.90, 0.93, 1.0),  "dim": 0.48},
	{"path": "res://assets/cinematics/hanacaraka_senja/dawn.png",      "start": 94.5, "end": 160.0,"s0": 1.09, "s1": 1.01, "p0": Vector2(0, 6),   "p1": Vector2(0, -4),  "tint": Color(1.0, 0.96, 0.90), "dim": 0.38},
]

const OPENING_END := 13.5
const SCROLL_START_T := 11.5
const SCROLL_END_T := 109.0
const QUOTE_IN_T := 110.5
const QUOTE_OUT_T := 119.5
const FINAL_IN_T := 120.5

const VIEW_SIZE := Vector2(1280, 720)
const SCROLL_WIDTH := 900.0

const COL_GOLD := Color(0.95, 0.80, 0.44)
const COL_GOLD_SOFT := Color(0.90, 0.74, 0.40)
const COL_IVORY := Color(0.98, 0.94, 0.86)
const COL_MUTED := Color(0.84, 0.78, 0.68, 0.90)
const COL_SHADOW := Color(0.03, 0.02, 0.015, 0.92)
const COL_OUTLINE := Color(0.03, 0.02, 0.015, 0.68)

const HANACARAKA_STANZAS := [
	{"glyph": "ꦲ ꦤ ꦕ ꦫ ꦏ", "latin": "HA  ·  NA  ·  CA  ·  RA  ·  KA", "meaning": "“Ada utusan”"},
	{"glyph": "ꦢ ꦠ ꦱ ꦮ ꦭ", "latin": "DA  ·  TA  ·  SA  ·  WA  ·  LA", "meaning": "“Saling berselisih pendapat”"},
	{"glyph": "ꦥ ꦝ ꦗ ꦪ ꦚ", "latin": "PA  ·  DHA  ·  JA  ·  YA  ·  NYA", "meaning": "“Sama-sama sakti”"},
	{"glyph": "ꦩ ꦒ ꦧ ꦛ ꦔ", "latin": "MA  ·  GA  ·  BA  ·  THA  ·  NGA", "meaning": "“Sama-sama menjadi mayat”"},
]

var _t := 0.0
var _fast_forward := false
var _jumped_to_final := false
var _ui_idle_t := 0.0

var _slide_sprites: Array[Sprite2D] = []
var _slide_base_scales: Array[float] = []
var _slide_dim_rect: ColorRect
var _center_shade: TextureRect
var _opening_layer: Control
var _opening_studio: Label
var _opening_pres: Label
var _opening_logo: Sprite2D
var _opening_sub: Label

var _scroll_vp: SubViewport
var _scroll_box: VBoxContainer
var _scroll_sprite: Sprite2D
var _scroll_baked := false
var _scroll_height := 3000.0
var _scroll_start_y := 744.0
var _scroll_end_y := -3040.0

var _quote_layer: Control
var _final_layer: Control
var _final_btns: HBoxContainer
var _final_btns_enabled := false

var _skip_btn: Button
var _hint_lbl: Label
var _curtain: ColorRect
var _leaf_nodes: Array[Dictionary] = []
var _leaf_layer: Control

var _serif_bold: SystemFont
var _serif_italic: SystemFont
var _btn_norm_tex: Texture2D
var _btn_hover_tex: Texture2D

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	theme = Game.make_theme()
	var scm := get_node_or_null("/root/SceneManager")
	if scm:
		scm.allow_pause = false
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_bgm("hanacaraka", 1.2)
		am.play_ambient("none")

	_serif_bold = SystemFont.new()
	_serif_bold.font_names = PackedStringArray(["Noto Serif", "Georgia", "Cambria", "serif"])
	_serif_bold.font_weight = 700

	_serif_italic = SystemFont.new()
	_serif_italic.font_names = PackedStringArray(["Noto Serif", "Georgia", "Cambria", "serif"])
	_serif_italic.font_italic = true

	_btn_norm_tex = load(TEX_BTN_NORM) as Texture2D
	_btn_hover_tex = load(TEX_BTN_HOVER) as Texture2D

	# 1. Latar dasar hitam hangat + 6 pelat montase Sprite2D (sub-pixel Ken Burns bebas getar)
	var base_bg := ColorRect.new()
	base_bg.color = Color(0.03, 0.022, 0.018)
	base_bg.size = VIEW_SIZE
	base_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base_bg)

	for s: Dictionary in SLIDES:
		var tex := load(String(s["path"])) as Texture2D
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.centered = true
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sp.position = VIEW_SIZE * 0.5
		var cover := maxf(VIEW_SIZE.x / maxf(1.0, float(tex.get_width())), VIEW_SIZE.y / maxf(1.0, float(tex.get_height())))
		_slide_base_scales.append(cover)
		sp.scale = Vector2(cover, cover)
		sp.modulate = s["tint"]
		sp.modulate.a = 0.0
		sp.visible = false
		add_child(sp)
		_slide_sprites.append(sp)

	# 2. Lapisan atmosfer gelap lembut & gradien kolom tengah agar teks tajam terbaca
	_slide_dim_rect = ColorRect.new()
	_slide_dim_rect.color = Color(0.04, 0.028, 0.022, 0.52)
	_slide_dim_rect.size = VIEW_SIZE
	_slide_dim_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_slide_dim_rect)

	_center_shade = TextureRect.new()
	_center_shade.texture = _make_center_scrim()
	_center_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_center_shade.stretch_mode = TextureRect.STRETCH_SCALE
	_center_shade.size = VIEW_SIZE
	_center_shade.modulate.a = 0.0
	_center_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center_shade)

	# 3. Kunang-kunang hangat + kelopak daun gugur lembut + vignette halus
	var motes := UITheme.add_ambient_particles(self, Color(1.0, 0.86, 0.52, 0.55), 28, Vector2(0.06, -1.0), 6.0, 16.0, 4)
	var mote_mat := CanvasItemMaterial.new()
	mote_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	motes.material = mote_mat
	_build_falling_leaves()
	UITheme.add_vignette(self, 0.54, 6, Color(0.03, 0.02, 0.015))

	# 4. Pembuka Sunyi (Monlight Studio + Logo Legenda Aji Saka)
	_build_opening_layer()

	# 5. Guliran Kredit Utama -> di-bake 1x ke SubViewport lalu digerakkan sebagai Sprite2D
	_build_scroll_credits()

	# 6. Kutipan Perpisahan & Kartu Akhir Permanen
	_build_quote_layer()
	_build_final_layer()

	# 7. Kontrol navigasi memakai desain tombol resmi user
	_build_subtle_controls()

	# 8. Tirai pembuka hitam lembut
	_curtain = ColorRect.new()
	_curtain.color = Color(0.02, 0.014, 0.012, 1.0)
	_curtain.size = VIEW_SIZE
	_curtain.z_index = 90
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_curtain)

	_update_visuals(0.0)

func _build_opening_layer() -> void:
	_opening_layer = Control.new()
	_opening_layer.size = VIEW_SIZE
	_opening_layer.z_index = 20
	_opening_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_opening_layer)

	_opening_studio = _make_label("M O N L I G H T   S T U D I O", 24, COL_GOLD, Vector2(140, 294), Vector2(1000, 40), true)
	_opening_studio.modulate.a = 0.0
	_opening_layer.add_child(_opening_studio)

	_opening_pres = _make_label("mempersembahkan", 16, COL_MUTED, Vector2(140, 340), Vector2(1000, 28), false, true)
	_opening_pres.modulate.a = 0.0
	_opening_layer.add_child(_opening_pres)

	if ResourceLoader.exists(TEX_LOGO):
		var ltex: Texture2D = load(TEX_LOGO)
		var lw := 460.0
		var lh := lw * (ltex.get_size().y / ltex.get_size().x)
		var logo_scale := lw / float(ltex.get_width())
		# Keep the opening logo still while its opacity fades.
		_opening_logo = Sprite2D.new()
		_opening_logo.texture = ltex
		_opening_logo.centered = true
		_opening_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_opening_logo.position = Vector2(VIEW_SIZE.x * 0.5, 226.0 + lh * 0.5)
		_opening_logo.scale = Vector2(logo_scale, logo_scale)
		_opening_logo.modulate.a = 0.0
		_opening_layer.add_child(_opening_logo)

	_opening_sub = _make_label("Hikayat Dua Kesetiaan  •  Asal-Usul Aksara Hanacaraka", 18, COL_IVORY, Vector2(140, 430), Vector2(1000, 34), false, true)
	_opening_sub.modulate.a = 0.0
	_opening_layer.add_child(_opening_sub)

func _build_scroll_credits() -> void:
	# SubViewport offscreen untuk mengunci layout teks agar scroll Sprite2D 100% bebas getar
	_scroll_vp = SubViewport.new()
	_scroll_vp.transparent_bg = true
	_scroll_vp.disable_3d = true
	_scroll_vp.snap_2d_transforms_to_pixel = false
	_scroll_vp.snap_2d_vertices_to_pixel = false
	_scroll_vp.size = Vector2i(int(SCROLL_WIDTH), 3100)
	_scroll_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_scroll_vp)

	_scroll_box = VBoxContainer.new()
	_scroll_box.position = Vector2(0, 12)
	_scroll_box.custom_minimum_size = Vector2(SCROLL_WIDTH, 0)
	_scroll_box.size = Vector2(SCROLL_WIDTH, 0)
	_scroll_box.add_theme_constant_override("separation", 10)
	_scroll_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_vp.add_child(_scroll_box)

	# --- Babak I: Tim Pengembang (Monlight Studio) ---
	_add_section_header("TIM PENGEMBANG", "MONLIGHT STUDIO")
	_add_spacer(8)

	# --- Teknologi, Suara & Kualitas (paling atas di bawah judul Tim Pengembang) ---
	_add_section_header("TEKNOLOGI, SUARA & KUALITAS")
	_add_spacer(14)

	_add_role_block("PROGRAMMER", ["Muhammad Bahauddin Najib"])
	_add_spacer(14)
	_add_role_block("TECHNICAL ARCHITECT", ["Muhammad Bahauddin Najib"])
	_add_spacer(14)
	_add_role_block("AUDIO DIRECTOR", ["Muhammad Bahauddin Najib"])
	_add_spacer(14)
	_add_role_block("QA LEAD", [
		"Muhammad Bahauddin Najib",
		"Muhammad Anwarussakhi",
		"Muhammad Hisyam Al Qurtubi",
	])
	_add_spacer(34)

	# --- Arahan Kreatif, Seni & Narasi ---
	_add_role_block("GAME DIRECTOR", [
		"Muhammad Hisyam Al Qurtubi",
		"Muhammad Anwarussakhi",
		"Muhammad Bahauddin Najib",
	])
	_add_spacer(16)

	_add_role_block("ART DIRECTOR", [
		"Muhammad Hisyam Al Qurtubi",
		"Muhammad Bahauddin Najib",
	])
	_add_spacer(16)

	_add_role_block("CHARACTER DESIGNER", [
		"Muhammad Hisyam Al Qurtubi",
		"Muhammad Bahauddin Najib",
	])
	_add_spacer(16)

	_add_role_block("UI / UX DESIGNER", [
		"Muhammad Hisyam Al Qurtubi",
		"Muhammad Bahauddin Najib",
	])
	_add_spacer(16)

	_add_role_block("NARRATIVE DESIGNER", [
		"Muhammad Anwarussakhi",
		"Muhammad Hisyam Al Qurtubi",
		"Muhammad Bahauddin Najib",
	])
	_add_spacer(48)

	# --- Sumber Budaya ---
	_add_section_header("WARISAN BUDAYA")
	_add_spacer(14)
	_add_role_block("SUMBER CERITA RAKYAT JAWA", [
		"Legenda Aji Saka & Asal-Usul Hanacaraka",
		"Tercatat dalam Serat Manik Moyo (Karta Mursadah, 1852)",
	], 18)
	_add_spacer(54)

	# --- Ucapan Terima Kasih & Dedikasi ---
	_add_section_header("DEDIKASI & TERIMA KASIH")
	_add_spacer(14)
	_add_prose(
		"Karya kecil ini kami persembahkan dengan sepenuh hati\n" +
		"kepada orang tua dan keluarga kami yang tak pernah lelah mendoakan,\n" +
		"kepada para sahabat yang setia menemani setiap langkah,\n" +
		"serta kepada para leluhur dan penjaga budaya Jawa\n" +
		"yang mewariskan dua puluh aksara penuh makna."
	)
	_add_spacer(18)
	_add_prose(
		"Dan terima kasih yang paling dalam untuk kamu —\n" +
		"yang telah berjalan bersama Aji Saka, Dora, dan Sembada\n" +
		"hingga daun terakhir jatuh di bawah beringin Pulau Majeti.",
		COL_GOLD
	)
	_add_spacer(64)

	# --- Babak V: Empat Bait Hanacaraka ---
	_add_section_header("EMPAT BAIT HANACARAKA", "Tanda Kasih untuk Dua Kesetiaan")
	_add_spacer(22)
	for st: Dictionary in HANACARAKA_STANZAS:
		_add_hanacaraka_stanza(String(st["glyph"]), String(st["latin"]), String(st["meaning"]))
		_add_spacer(28)

	_add_spacer(36)

	_scroll_sprite = Sprite2D.new()
	_scroll_sprite.centered = false
	_scroll_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_scroll_sprite.texture = _scroll_vp.get_texture()
	_scroll_sprite.position = Vector2((VIEW_SIZE.x - SCROLL_WIDTH) * 0.5, VIEW_SIZE.y + 24.0)
	_scroll_sprite.z_index = 18
	add_child(_scroll_sprite)

	call_deferred("_finalize_scroll_bake")

func _finalize_scroll_bake() -> void:
	if not is_instance_valid(_scroll_box) or not is_instance_valid(_scroll_vp):
		return
	var min_sz := _scroll_box.get_combined_minimum_size()
	_scroll_height = maxf(min_sz.y, _scroll_box.size.y) + 28.0
	_scroll_box.size.y = _scroll_height
	_scroll_vp.size = Vector2i(int(SCROLL_WIDTH), int(ceilf(_scroll_height)))
	_scroll_start_y = VIEW_SIZE.y + 24.0
	_scroll_end_y = -_scroll_height - 40.0
	_scroll_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	_scroll_baked = true
	if is_instance_valid(_scroll_sprite):
		_scroll_sprite.texture = _scroll_vp.get_texture()
	_update_visuals(0.0)

func _build_quote_layer() -> void:
	_quote_layer = Control.new()
	_quote_layer.size = VIEW_SIZE
	_quote_layer.z_index = 22
	_quote_layer.modulate.a = 0.0
	_quote_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_quote_layer)

	var line_top := _make_gold_divider(260.0)
	line_top.position = Vector2((VIEW_SIZE.x - 260.0) * 0.5, 272.0)
	_quote_layer.add_child(line_top)

	var q := _make_label(
		"“Dora, Sembada… kesetiaan kalian tidak akan pernah hilang ditelan zaman.\nSelama aksara ini masih dibaca, nama kalian akan selalu hidup.”",
		25, COL_IVORY, Vector2(150, 296), Vector2(980, 112), false, true
	)
	_quote_layer.add_child(q)

	var attr := _make_label("— Aji Saka, di bawah beringin Pulau Majeti", 16, COL_GOLD_SOFT, Vector2(150, 412), Vector2(980, 30), false, true)
	_quote_layer.add_child(attr)

	var line_bot := _make_gold_divider(260.0)
	line_bot.position = Vector2((VIEW_SIZE.x - 260.0) * 0.5, 456.0)
	_quote_layer.add_child(line_bot)

func _build_final_layer() -> void:
	_final_layer = Control.new()
	_final_layer.size = VIEW_SIZE
	_final_layer.z_index = 25
	_final_layer.modulate.a = 0.0
	_final_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_final_layer)

	var glyph_bar := Label.new()
	glyph_bar.text = "ꦲ ꦤ ꦕ ꦫ ꦏ   •   ꦢ ꦠ ꦱ ꦮ ꦭ   •   ꦥ ꦝ ꦗ ꦪ ꦚ   •   ꦩ ꦒ ꦧ ꦛ ꦔ"
	glyph_bar.position = Vector2(80, 214)
	glyph_bar.size = Vector2(1120, 62)
	glyph_bar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	glyph_bar.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	glyph_bar.add_theme_font_override("font", Game.aksara_font)
	glyph_bar.add_theme_font_size_override("font_size", 24)
	glyph_bar.add_theme_color_override("font_color", Color(0.96, 0.82, 0.46, 0.90))
	glyph_bar.add_theme_color_override("font_shadow_color", COL_SHADOW)
	glyph_bar.add_theme_constant_override("shadow_offset_y", 2)
	glyph_bar.add_theme_color_override("font_outline_color", COL_OUTLINE)
	glyph_bar.add_theme_constant_override("outline_size", 3)
	glyph_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_final_layer.add_child(glyph_bar)

	var thanks := _make_label("TERIMA KASIH TELAH BERMAIN", 38, COL_GOLD, Vector2(120, 284), Vector2(1040, 56), true)
	_final_layer.add_child(thanks)

	var div := _make_gold_divider(340.0)
	div.position = Vector2((VIEW_SIZE.x - 340.0) * 0.5, 352.0)
	_final_layer.add_child(div)

	var whisper := _make_label("Untuk setiap kesetiaan yang dijaga hingga akhir.", 18, COL_IVORY, Vector2(140, 372), Vector2(1000, 32), false, true)
	_final_layer.add_child(whisper)

	var copy := _make_label("© 2026  MONLIGHT STUDIO", 15, COL_MUTED, Vector2(140, 412), Vector2(1000, 26), true)
	_final_layer.add_child(copy)

	_final_btns = HBoxContainer.new()
	_final_btns.position = Vector2((VIEW_SIZE.x - 688.0) * 0.5, 476.0)
	_final_btns.size = Vector2(688, 48)
	_final_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	_final_btns.add_theme_constant_override("separation", 28)
	_final_btns.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_final_layer.add_child(_final_btns)

	var to_map := _make_ornate_btn("PETA NUSANTARA", Vector2(330, 46), 16, true, func() -> void:
		if not _final_btns_enabled:
			return
		_play_click()
		Game.open_story_map(false)
	)
	_final_btns.add_child(to_map)

	var back := _make_ornate_btn("MENU UTAMA", Vector2(330, 46), 16, false, func() -> void:
		if not _final_btns_enabled:
			return
		_play_click()
		Game.go_to_main_menu()
	)
	_final_btns.add_child(back)

func _build_subtle_controls() -> void:
	_hint_lbl = Label.new()
	_hint_lbl.text = "Tahan [Spasi] untuk mempercepat  •  [Esc] Lewati"
	_hint_lbl.position = Vector2(44, 646)
	_hint_lbl.size = Vector2(420, 26)
	_hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_lbl.z_index = 50
	_hint_lbl.modulate.a = 0.0
	_hint_lbl.add_theme_font_size_override("font_size", 13)
	_hint_lbl.add_theme_color_override("font_color", COL_IVORY)
	_hint_lbl.add_theme_color_override("font_shadow_color", COL_SHADOW)
	_hint_lbl.add_theme_constant_override("shadow_offset_y", 1)
	_hint_lbl.add_theme_color_override("font_outline_color", COL_OUTLINE)
	_hint_lbl.add_theme_constant_override("outline_size", 2)
	_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint_lbl)

	# Tombol Lewati dinaikkan lega dari tepi bawah & memakai aset resmi choice_btn_normal/hover.png proporsional
	_skip_btn = _make_ornate_btn("LEWATI  »", Vector2(268, 36), 13, false, func() -> void:
		_play_click()
		_jump_to_final()
	)
	_skip_btn.position = Vector2(VIEW_SIZE.x - 268.0 - 44.0, 640.0)
	_skip_btn.z_index = 50
	_skip_btn.modulate.a = 0.0
	add_child(_skip_btn)

func _make_ornate_btn(caption: String, sz: Vector2, font_sz: int, primary: bool, cb: Callable) -> Button:
	var btn := Button.new()
	btn.text = caption
	btn.custom_minimum_size = sz
	btn.size = sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", _serif_bold)
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", Color(1.0, 0.96, 0.86) if primary else Color(0.95, 0.90, 0.78))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.90))
	btn.add_theme_color_override("font_pressed_color", COL_GOLD)
	btn.add_theme_color_override("font_shadow_color", COL_SHADOW)
	btn.add_theme_constant_override("shadow_offset_y", 1)

	# Tanpa 9-slice margin berlebih agar ornamen bunga emas di kiri/kanan ter-scale proporsional & tidak menabrak teks
	var norm_sb := StyleBoxTexture.new()
	norm_sb.texture = _btn_hover_tex if primary else _btn_norm_tex
	norm_sb.content_margin_left = 44.0
	norm_sb.content_margin_right = 44.0
	norm_sb.content_margin_top = 0.0
	norm_sb.content_margin_bottom = 0.0

	var hov_sb := StyleBoxTexture.new()
	hov_sb.texture = _btn_hover_tex
	hov_sb.content_margin_left = 44.0
	hov_sb.content_margin_right = 44.0
	hov_sb.content_margin_top = 0.0
	hov_sb.content_margin_bottom = 0.0
	if primary:
		hov_sb.modulate_color = Color(1.16, 1.10, 1.03)

	var prs_sb := hov_sb.duplicate() as StyleBoxTexture
	prs_sb.modulate_color = Color(0.88, 0.82, 0.74)

	btn.add_theme_stylebox_override("normal", norm_sb)
	btn.add_theme_stylebox_override("hover", hov_sb)
	btn.add_theme_stylebox_override("pressed", prs_sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.pressed.connect(cb)
	UITheme.attach_button_fx(btn, 1.035, 0.965, Color(1.08, 1.05, 1.01), false)
	return btn

func _build_falling_leaves() -> void:
	_leaf_layer = Control.new()
	_leaf_layer.size = VIEW_SIZE
	_leaf_layer.z_index = 8
	_leaf_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_leaf_layer)

	var leaf_tex := _make_petal_texture()
	var colors := [
		Color(0.86, 0.36, 0.16, 0.78),
		Color(0.92, 0.56, 0.22, 0.72),
		Color(0.72, 0.24, 0.14, 0.72),
		Color(0.96, 0.74, 0.34, 0.65),
	]
	for i in 14:
		var sp := Sprite2D.new()
		sp.texture = leaf_tex
		sp.modulate = colors[i % colors.size()]
		var sc := randf_range(0.55, 1.05)
		sp.scale = Vector2(sc, sc * 0.78)
		sp.position = Vector2(randf_range(0.0, VIEW_SIZE.x), randf_range(0.0, VIEW_SIZE.y))
		sp.rotation = randf_range(0.0, TAU)
		_leaf_layer.add_child(sp)
		_leaf_nodes.append({
			"node": sp,
			"vy": randf_range(20.0, 42.0),
			"vx": randf_range(-14.0, 18.0),
			"sway_amp": randf_range(16.0, 36.0),
			"sway_spd": randf_range(0.65, 1.35),
			"spin": randf_range(-1.1, 1.1),
			"phase": randf_range(0.0, TAU),
		})

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_ui_idle_t = 3.2
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_ui_idle_t = 3.2
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		_ui_idle_t = 3.2
		var kc := (event as InputEventKey).keycode
		if kc == KEY_ESCAPE and not _jumped_to_final and _t < FINAL_IN_T:
			get_viewport().set_input_as_handled()
			_play_click()
			_jump_to_final()

func _jump_to_final() -> void:
	if _jumped_to_final or _t >= FINAL_IN_T + 1.0:
		return
	_jumped_to_final = true
	_t = FINAL_IN_T
	_update_visuals(0.0)

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	_fast_forward = (not _jumped_to_final) and _t < FINAL_IN_T and (Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_DOWN))
	if _t < FINAL_IN_T + 6.0:
		_t += dt * (3.5 if _fast_forward else 1.0)
	else:
		_t += dt
	if _ui_idle_t > 0.0:
		_ui_idle_t = maxf(0.0, _ui_idle_t - dt)
	_update_visuals(dt)

func _update_visuals(dt: float) -> void:
	# 1. Tirai pembuka lembut (0 -> 1.8 dtk)
	var curt_a := 1.0 - smoothstep(0.0, 1.8, _t)
	_curtain.color.a = curt_a
	_curtain.visible = curt_a > 0.005

	# 2. Montase 6 pelat gambar Sprite2D (Ken Burns sub-pixel murni tanpa getar)
	var dim_target := 0.44
	for i in SLIDES.size():
		var s: Dictionary = SLIDES[i]
		var sp: Sprite2D = _slide_sprites[i]
		var st := float(s["start"])
		var en := float(s["end"])
		var fade_in := 1.0 if i == 0 else smoothstep(st, st + 2.6, _t)
		var fade_out := 1.0 - smoothstep(en - 2.6, en, _t)
		var alpha := clampf(fade_in * fade_out, 0.0, 1.0)
		sp.modulate.a = alpha
		sp.visible = alpha > 0.004
		if sp.visible:
			var u := clampf((_t - st) / maxf(1.0, minf(en, 142.0) - st), 0.0, 1.0)
			var sc := _slide_base_scales[i] * lerpf(float(s["s0"]), float(s["s1"]), u)
			sp.scale = Vector2(sc, sc)
			sp.position = VIEW_SIZE * 0.5 + (s["p0"] as Vector2).lerp(s["p1"] as Vector2, u)
			if alpha > 0.5:
				dim_target = float(s["dim"])

	if _t >= FINAL_IN_T:
		dim_target = 0.52
	elif _t >= QUOTE_IN_T - 1.0:
		dim_target = 0.58
	_slide_dim_rect.color.a = lerpf(_slide_dim_rect.color.a, dim_target, 1.0 - exp(-2.5 * maxf(dt, 0.016)))

	# 3. Kelopak daun gugur
	var wind_mult := 1.25 if (_t >= 44.0 and _t <= 64.0) else 0.90
	for item: Dictionary in _leaf_nodes:
		var sp: Sprite2D = item["node"]
		if dt > 0.0:
			item["phase"] = float(item["phase"]) + dt * float(item["sway_spd"])
			sp.position.y += float(item["vy"]) * wind_mult * dt
			sp.position.x += (float(item["vx"]) + sin(float(item["phase"])) * float(item["sway_amp"]) * 0.55) * dt
			sp.rotation += float(item["spin"]) * dt
			if sp.position.y > VIEW_SIZE.y + 24.0:
				sp.position.y = -24.0
				sp.position.x = randf_range(0.0, VIEW_SIZE.x)
			if sp.position.x < -32.0:
				sp.position.x = VIEW_SIZE.x + 24.0
			elif sp.position.x > VIEW_SIZE.x + 32.0:
				sp.position.x = -24.0

	# 4. Pembuka Sunyi (0 -> 13.5 dtk)
	_opening_layer.visible = _t < OPENING_END + 0.5
	if _opening_layer.visible:
		_opening_studio.modulate.a = smoothstep(0.9, 2.4, _t) * (1.0 - smoothstep(4.6, 5.8, _t))
		_opening_pres.modulate.a = smoothstep(1.8, 3.0, _t) * (1.0 - smoothstep(4.6, 5.8, _t))
		if _opening_logo != null:
			_opening_logo.modulate.a = smoothstep(5.6, 7.6, _t) * (1.0 - smoothstep(11.6, 13.2, _t))
		_opening_sub.modulate.a = smoothstep(6.8, 8.6, _t) * (1.0 - smoothstep(11.6, 13.2, _t))

	# 5. Guliran Kredit Utama (Sprite2D dari SubViewport -> 100% halus sub-pixel!)
	var scroll_u := clampf((_t - SCROLL_START_T) / maxf(1.0, SCROLL_END_T - SCROLL_START_T), 0.0, 1.0)
	var scroll_vis := smoothstep(SCROLL_START_T, SCROLL_START_T + 1.2, _t) * (1.0 - smoothstep(SCROLL_END_T - 1.5, SCROLL_END_T + 0.5, _t))
	_scroll_sprite.position = Vector2((VIEW_SIZE.x - SCROLL_WIDTH) * 0.5, lerpf(_scroll_start_y, _scroll_end_y, scroll_u))
	_scroll_sprite.modulate.a = scroll_vis if _scroll_baked else 0.0
	_scroll_sprite.visible = _scroll_baked and scroll_vis > 0.004
	_center_shade.modulate.a = scroll_vis * 0.92

	# 6. Kutipan Perpisahan Aji Saka (110.5 -> 119.5 dtk)
	var qa := smoothstep(QUOTE_IN_T, QUOTE_IN_T + 1.8, _t) * (1.0 - smoothstep(QUOTE_OUT_T - 1.8, QUOTE_OUT_T, _t))
	_quote_layer.modulate.a = qa
	_quote_layer.visible = qa > 0.004

	# 7. Kartu Akhir Permanen (120.5 dtk -> seterusnya)
	var fa := smoothstep(FINAL_IN_T, FINAL_IN_T + 2.2, _t)
	_final_layer.modulate.a = fa
	_final_layer.visible = fa > 0.004
	var btn_ready := _t >= FINAL_IN_T + 1.6
	if btn_ready != _final_btns_enabled:
		_final_btns_enabled = btn_ready
		_final_btns.mouse_filter = Control.MOUSE_FILTER_PASS if btn_ready else Control.MOUSE_FILTER_IGNORE
	_final_btns.modulate.a = smoothstep(FINAL_IN_T + 1.5, FINAL_IN_T + 2.9, _t)

	# 8. Kontrol Lewati & hint tahan Spasi (auto-hide halus)
	var show_skip := (_t < FINAL_IN_T - 0.5) and (_ui_idle_t > 0.0 or _fast_forward)
	var skip_target := 0.94 if show_skip else 0.0
	_skip_btn.modulate.a = lerpf(_skip_btn.modulate.a, skip_target, 1.0 - exp(-8.0 * maxf(dt, 0.016)))
	_skip_btn.visible = _skip_btn.modulate.a > 0.02
	var hint_target := 0.86 if (_t >= SCROLL_START_T and _t < FINAL_IN_T - 1.0 and (_ui_idle_t > 0.0 or _fast_forward)) else 0.0
	_hint_lbl.text = "Mempercepat (3.5×)…" if _fast_forward else "Tahan [Spasi] untuk mempercepat  •  [Esc] Lewati"
	_hint_lbl.modulate.a = lerpf(_hint_lbl.modulate.a, hint_target, 1.0 - exp(-8.0 * maxf(dt, 0.016)))

# ---------------------------------------------------------------- Helper Komponen Tipografi
func _add_section_header(title: String, sub: String = "") -> void:
	var wrap := VBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	wrap.add_theme_constant_override("separation", 6)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_box.add_child(wrap)

	var top_div_c := CenterContainer.new()
	top_div_c.add_child(_make_gold_divider(280.0))
	wrap.add_child(top_div_c)

	var l := Label.new()
	l.text = title
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", _serif_bold)
	l.add_theme_font_size_override("font_size", 26)
	l.add_theme_color_override("font_color", COL_GOLD)
	l.add_theme_color_override("font_shadow_color", COL_SHADOW)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_color_override("font_outline_color", COL_OUTLINE)
	l.add_theme_constant_override("outline_size", 3)
	wrap.add_child(l)

	if not sub.is_empty():
		var sl := Label.new()
		sl.text = sub
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.add_theme_font_override("font", _serif_italic)
		sl.add_theme_font_size_override("font_size", 16)
		sl.add_theme_color_override("font_color", COL_MUTED)
		sl.add_theme_color_override("font_shadow_color", COL_SHADOW)
		sl.add_theme_constant_override("shadow_offset_y", 1)
		sl.add_theme_color_override("font_outline_color", COL_OUTLINE)
		sl.add_theme_constant_override("outline_size", 2)
		wrap.add_child(sl)

func _add_role_block(role_title: String, names: Array, name_size: int = 21) -> void:
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 4)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_box.add_child(vb)

	var rl := Label.new()
	rl.text = role_title
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rl.add_theme_font_override("font", _serif_bold)
	rl.add_theme_font_size_override("font_size", 13)
	rl.add_theme_color_override("font_color", COL_GOLD_SOFT)
	rl.add_theme_color_override("font_shadow_color", COL_SHADOW)
	rl.add_theme_constant_override("shadow_offset_y", 1)
	rl.add_theme_color_override("font_outline_color", COL_OUTLINE)
	rl.add_theme_constant_override("outline_size", 2)
	vb.add_child(rl)

	for nm in names:
		var nl := Label.new()
		nl.text = String(nm)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.add_theme_font_size_override("font_size", name_size)
		nl.add_theme_color_override("font_color", COL_IVORY)
		nl.add_theme_color_override("font_shadow_color", COL_SHADOW)
		nl.add_theme_constant_override("shadow_offset_y", 2)
		nl.add_theme_color_override("font_outline_color", COL_OUTLINE)
		nl.add_theme_constant_override("outline_size", 3)
		vb.add_child(nl)

func _add_prose(txt: String, col: Color = COL_IVORY) -> void:
	var l := Label.new()
	l.text = txt
	l.custom_minimum_size = Vector2(SCROLL_WIDTH, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", _serif_italic)
	l.add_theme_font_size_override("font_size", 19)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", COL_SHADOW)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.015, 0.60))
	l.add_theme_constant_override("outline_size", 2)
	_scroll_box.add_child(l)

func _add_hanacaraka_stanza(glyph_txt: String, latin_txt: String, meaning_txt: String) -> void:
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 4)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_box.add_child(vb)

	var gl := Label.new()
	gl.text = glyph_txt
	gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gl.add_theme_font_override("font", Game.aksara_font)
	gl.add_theme_font_size_override("font_size", 36)
	gl.add_theme_color_override("font_color", COL_GOLD)
	gl.add_theme_color_override("font_shadow_color", COL_SHADOW)
	gl.add_theme_constant_override("shadow_offset_y", 2)
	gl.add_theme_color_override("font_outline_color", COL_OUTLINE)
	gl.add_theme_constant_override("outline_size", 3)
	vb.add_child(gl)

	var ll := Label.new()
	ll.text = latin_txt
	ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ll.add_theme_font_override("font", _serif_bold)
	ll.add_theme_font_size_override("font_size", 13)
	ll.add_theme_color_override("font_color", COL_MUTED)
	ll.add_theme_color_override("font_shadow_color", COL_SHADOW)
	ll.add_theme_constant_override("shadow_offset_y", 1)
	ll.add_theme_color_override("font_outline_color", COL_OUTLINE)
	ll.add_theme_constant_override("outline_size", 2)
	vb.add_child(ll)

	var ml := Label.new()
	ml.text = meaning_txt
	ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ml.add_theme_font_override("font", _serif_italic)
	ml.add_theme_font_size_override("font_size", 19)
	ml.add_theme_color_override("font_color", COL_IVORY)
	ml.add_theme_color_override("font_shadow_color", COL_SHADOW)
	ml.add_theme_constant_override("shadow_offset_y", 2)
	ml.add_theme_color_override("font_outline_color", COL_OUTLINE)
	ml.add_theme_constant_override("outline_size", 3)
	vb.add_child(ml)

func _add_spacer(h: float) -> void:
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, h)
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_box.add_child(sp)

func _make_label(txt: String, sz: int, col: Color, pos: Vector2, box_sz: Vector2, bold: bool = false, italic: bool = false) -> Label:
	var l := Label.new()
	l.text = txt
	l.position = pos
	l.size = box_sz
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if bold:
		l.add_theme_font_override("font", _serif_bold)
	elif italic:
		l.add_theme_font_override("font", _serif_italic)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", COL_SHADOW)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_color_override("font_outline_color", COL_OUTLINE)
	l.add_theme_constant_override("outline_size", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _make_gold_divider(w: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, 8)
	c.size = Vector2(w, 8)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var half := (w - 14.0) * 0.5
	var left := ColorRect.new()
	left.color = Color(0.92, 0.76, 0.40, 0.65)
	left.position = Vector2(0, 3.5)
	left.size = Vector2(half, 1.0)
	c.add_child(left)
	var dia := ColorRect.new()
	dia.color = COL_GOLD
	dia.size = Vector2(6, 6)
	dia.pivot_offset = Vector2(3, 3)
	dia.position = Vector2(w * 0.5 - 3.0, 1.0)
	dia.rotation = PI * 0.25
	c.add_child(dia)
	var right := ColorRect.new()
	right.color = Color(0.92, 0.76, 0.40, 0.65)
	right.position = Vector2(w * 0.5 + 7.0, 3.5)
	right.size = Vector2(half, 1.0)
	c.add_child(right)
	return c

func _make_center_scrim() -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.0),
		Color(0.03, 0.02, 0.015, 0.46),
		Color(0.03, 0.02, 0.015, 0.58),
		Color(0.03, 0.02, 0.015, 0.46),
		Color(0.0, 0.0, 0.0, 0.0),
	])
	g.offsets = PackedFloat32Array([0.0, 0.20, 0.50, 0.80, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_LINEAR
	gt.fill_from = Vector2(0.0, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 4
	return gt

func _make_petal_texture() -> ImageTexture:
	var img := Image.create(24, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 16:
		for x in 24:
			var nx := (float(x) - 11.5) / 10.5
			var ny := (float(y) - 7.5) / 6.0
			var taper := 1.0 - 0.55 * absf(nx)
			var d := (nx * nx) + (ny / maxf(0.15, taper)) * (ny / maxf(0.15, taper))
			if d < 1.0:
				var a := smoothstep(1.0, 0.45, d)
				var vein := 0.88 + 0.12 * (1.0 - minf(1.0, absf(ny) * 3.0))
				img.set_pixel(x, y, Color(vein, vein * 0.94, vein * 0.88, a))
	return ImageTexture.create_from_image(img)

func _play_click() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx("ui_click")
