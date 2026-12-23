extends Control
## Sistem Dialog & Narasi Sinematis Modular berbasis JSON.
## Mendukung multi-potret + ekspresi (talk/angry) + lip-sync, latar dinamis,
## atmosfer lokasi, efek kamera, kotak narator puitis, log, autoplay, hide UI, dan skip.

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const CharacterDB = preload("res://scripts/data/character_db.gd")
const PORTRAIT_GRADE_SHADER = preload("res://scripts/shaders/portrait_grade.gdshader")
const ATMOSPHERE_LAYER_SHADER = preload("res://scripts/shaders/atmosphere_layer.gdshader")
const LIGHT_OVERLAY_SHADER = preload("res://scripts/shaders/light_overlay.gdshader")
const STAGE_GRADE_SHADER = preload("res://scripts/shaders/stage_grade.gdshader")
const StageNoteBadge = preload("res://scripts/dialogue/stage_note_badge.gd")

signal dialogue_finished

const UI_DIR := "res://assets/ui/"
const TEX_CHOICE_NORMAL := UI_DIR + "choice_btn_normal.png"
const TEX_CHOICE_HOVER := UI_DIR + "choice_btn_hover.png"
const TEX_CHOICE_WAJIK := UI_DIR + "choice_ornament_wajik.png"
const INK_BROWN := Color(0.19, 0.11, 0.05)
const VO_SYNC_PATH := "res://assets/audio/vo/vo_sync.json"
const DEFAULT_PORTRAIT_LAYOUT := {"h": 680.0, "y": 118.0}
const PORTRAIT_LAYOUT := {
	"aji_saka": {"h": 850.0, "y": 134.0},
	"sembada": {"h": 700.0, "y": 138.0},
	"dora": {"h": 700.0, "y": 68.0},
	"nyai_sengkeran": {"h": 594.0, "y": 142.0},
	"patih_kamulan": {"h": 608.0, "y": 146.0},
	"penyamun": {"h": 760.0, "y": 106.0},
}

class VoRevealEffect extends RichTextEffect:
	var bbcode := "vo"
	var cursor := 99999.0
	var fade_chars := 6.0

	func _process_custom_fx(char_fx: CharFXTransform) -> bool:
		if cursor >= 90000.0:
			return true
		var diff := cursor - float(char_fx.relative_index)
		if diff <= 0.0:
			char_fx.color.a = 0.0
		elif diff < fade_chars:
			var t := diff / fade_chars
			char_fx.color.a *= t * t * (3.0 - 2.0 * t)
		return true

static var _vo_sync_cache: Dictionary = {}
static var _vo_sync_loaded := false
static var _choice_mist_tex: Texture2D
static var _choice_rule_l_tex: GradientTexture2D
static var _choice_rule_r_tex: GradientTexture2D
static var _insert_bg_tex: GradientTexture2D

var dialogue_path := ""
var embedded_mode := false     # true bila dipanggil sebagai overlay di dalam Eksplorasi

var _data: Dictionary = {}
var _lines: Array = []
var _idx := 0
var _typing := false
var _auto := false
var _ui_hidden := false
var _token := 0
var _talk_t := 0.0
var _type_sfx_t := 0.0
var _type_tw: Tween

var _stage: Control
var _bg_rect: TextureRect
var _bg_fade_rect: TextureRect
var _bg_fade_tw: Tween
var _cam_tw: Tween
var _atmo_tw: Tween
var _choice_grade_tw: Tween
var _insert_root: Control
var _insert_tw: Tween
var _breath_tweens := {}
var _tint_rect: ColorRect
var _atmo_mat: ShaderMaterial
var _light_rect: ColorRect
var _light_mat: ShaderMaterial
var _sepia_rect: ColorRect
var _stage_flash_rect: ColorRect
var _flash_rect: ColorRect
var _vignette_rect: TextureRect
var _stage_grade_rect: ColorRect
var _stage_grade_mat: ShaderMaterial
var _particles: CPUParticles2D
var _char_slots := {}          # "left" | "right" | "center" -> TextureRect
var _slot_mats := {}           # side -> ShaderMaterial
var _slot_tweens := {}         # side -> Tween fade guard
var _slot_meta := {}           # side -> {"id": String, "expr": String, "base_y": float, "focus": float}
var _active_speaker_side := ""
var _active_tex_closed: Texture2D = null
var _active_tex_open: Texture2D = null
var _last_mouth_open := false
var _am: Node = null
var _sm: Node = null
var _ghost_nodes: Array = []
var _sepia_active := false
var _cur_atmo := "warm"
var _cur_bg_id := ""
var _base_torch_s := 0.0
var _base_torch_sec_s := 0.0

var _loc_panel: PanelContainer
var _loc_lbl: Label

var _char_box_root: Control
var _name_lbl: Label
var _stage_note: StageNoteBadge
var _text_lbl: RichTextLabel
var _next_ic: TextureRect

var _narrator_root: PanelContainer
var _narrator_lbl: RichTextLabel
var _narrator_next: Label

var _black_root: Control
var _black_bg: ColorRect
var _black_content: Control
var _black_lbl: RichTextLabel
var _black_tw: Tween
var _black_content_tw: Tween
var _in_black_narrator := false
var _has_line_vo := false
var _reveal_fx: VoRevealEffect
var _line_sync: Dictionary = {}
var _line_text_len := 0
var _line_elapsed := 0.0
var _line_reveal_dur := 0.5
var _auto_epoch := 0
var _finished := false

var _ui_nodes: Array = []
var _icons: Array = []
var _auto_btn: Button
var _auto_icon: TextureRect
var _auto_cap: Label
var _hide_btn: Button
var _hide_cap: Label
var _log_btn: Button
var _log_panel: Control = null
var _log_backdrop: Control = null
var _choice_box: Control = null
var _choice_active := false

static func transition_dependencies() -> Array[String]:
	var path: String = Game.pending_dialogue_path
	if path.is_empty():
		path = "res://resources/dialogues/flashback_majeti.json"
	var paths: Array[String] = []
	if not FileAccess.file_exists(path):
		return paths
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		return paths
	paths.append_array(AudioManager.track_dependencies(String(data.get("bgm", "")), String(data.get("ambient", ""))))
	for line: Dictionary in data.get("lines", []):
		var voice := AudioManager.resolve_vo_path(String(line.get("vo", "")))
		if not voice.is_empty():
			paths.append(voice)
			break
	return paths

func _prepare_next_vo(from_index: int) -> void:
	if _am == null:
		return
	var next_voice := ""
	for i in range(from_index + 1, _lines.size()):
		next_voice = String(_lines[i].get("vo", ""))
		if not next_voice.is_empty():
			break
	_am.prepare_vo(get_instance_id(), next_voice)

func _ready() -> void:
	theme = Game.make_theme()
	mouse_filter = Control.MOUSE_FILTER_STOP
	_am = get_node_or_null("/root/AudioManager")
	_sm = get_node_or_null("/root/SaveManager")
	_ensure_vo_sync_loaded()
	_reveal_fx = VoRevealEffect.new()
	set_process(false)
	if dialogue_path.is_empty():
		dialogue_path = Game.pending_dialogue_path
	if dialogue_path.is_empty():
		dialogue_path = "res://resources/dialogues/flashback_majeti.json"

	_load_dialogue(dialogue_path)
	_prepare_next_vo(_idx - 1)
	_build_scene()
	_apply_scene_meta()
	_show_line()

func _load_dialogue(path: String) -> void:
	if not FileAccess.file_exists(path):
		push_error("Dialogue file not found: " + path)
		_lines = [{"who": "NARATOR", "text": "Naskah tidak ditemukan: " + path}]
		return
	var raw := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		_data = parsed
		_lines = parsed.get("lines", [])
	if _lines.is_empty():
		_lines = [{"who": "NARATOR", "text": "..."}]

func _build_scene() -> void:
	# 1. Stage kamera (dapat zoom & shake)
	_stage = Control.new()
	_stage.size = Vector2(1280, 720)
	_stage.pivot_offset = Vector2(640, 360)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	_bg_rect = TextureRect.new()
	_bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.position = Vector2(-24, -14)
	_bg_rect.size = Vector2(1328, 748)
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_bg_rect)

	_bg_fade_rect = TextureRect.new()
	_bg_fade_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_bg_fade_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_fade_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_fade_rect.position = Vector2(-24, -14)
	_bg_fade_rect.size = Vector2(1328, 748)
	_bg_fade_rect.z_index = 1
	_bg_fade_rect.modulate.a = 0.0
	_bg_fade_rect.visible = false
	_bg_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_bg_fade_rect)

	_tint_rect = ColorRect.new()
	_tint_rect.position = Vector2(-24, -14)
	_tint_rect.size = Vector2(1328, 748)
	_tint_rect.color = Color.WHITE
	_tint_rect.z_index = 3
	_tint_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_atmo_mat = ShaderMaterial.new()
	_atmo_mat.shader = ATMOSPHERE_LAYER_SHADER
	_tint_rect.material = _atmo_mat
	_stage.add_child(_tint_rect)

	_light_rect = ColorRect.new()
	_light_rect.position = Vector2(-24, -14)
	_light_rect.size = Vector2(1328, 748)
	_light_rect.color = Color.WHITE
	_light_rect.z_index = 4
	_light_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_light_mat = ShaderMaterial.new()
	_light_mat.shader = LIGHT_OVERLAY_SHADER
	_light_rect.material = _light_mat
	_stage.add_child(_light_rect)

	# 3 slot potret (kiri, kanan, tengah) dengan shader harmonisasi cahaya & rim-light
	for side in ["left", "right", "center"]:
		var tr := TextureRect.new()
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.visible = false
		tr.z_index = 10
		var pmat := ShaderMaterial.new()
		pmat.shader = PORTRAIT_GRADE_SHADER
		pmat.set_shader_parameter("bottom_fade", 0.08)
		tr.material = pmat
		_stage.add_child(tr)
		_char_slots[side] = tr
		_slot_mats[side] = pmat
		_slot_meta[side] = {"id": "", "expr": "talk", "base_y": 140.0, "focus": 1.0}

	# Glaze sepia tipis (warna sepia utama diproses bersih di shader potret & atmosfer)
	_sepia_rect = ColorRect.new()
	_sepia_rect.position = Vector2(-24, -14)
	_sepia_rect.size = Vector2(1328, 748)
	_sepia_rect.color = Color(0.55, 0.36, 0.14, 0.0)
	_sepia_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sepia_rect.z_index = 22
	_stage.add_child(_sepia_rect)

	_vignette_rect = UITheme.add_vignette(_stage, 0.44, 25, Color(0.055, 0.032, 0.018))

	_stage_grade_rect = ColorRect.new()
	_stage_grade_rect.position = Vector2(-24, -14)
	_stage_grade_rect.size = Vector2(1328, 748)
	_stage_grade_rect.color = Color.WHITE
	_stage_grade_rect.z_index = 25
	_stage_grade_rect.visible = false
	_stage_grade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_grade_mat = ShaderMaterial.new()
	_stage_grade_mat.shader = STAGE_GRADE_SHADER
	_stage_grade_rect.material = _stage_grade_mat
	_stage.add_child(_stage_grade_rect)

	_stage_flash_rect = ColorRect.new()
	_stage_flash_rect.position = Vector2(-24, -14)
	_stage_flash_rect.size = Vector2(1328, 748)
	_stage_flash_rect.color = Color(1, 0.96, 0.88, 0.0)
	_stage_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_flash_rect.z_index = 32
	_stage.add_child(_stage_flash_rect)

	_flash_rect = ColorRect.new()
	_flash_rect.size = Vector2(1280, 720)
	_flash_rect.color = Color(1, 0.96, 0.88, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.z_index = 80
	add_child(_flash_rect)

	# 2. Pita Lokasi di kiri atas (di bawah ikon atas)
	_loc_panel = PanelContainer.new()
	_loc_panel.position = Vector2(36, 68)
	_loc_panel.z_index = 35
	_loc_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loc_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.08, 0.065, 0.055, 0.84), UITheme.COL_GOLD_DIM, 1, 4, 8))
	add_child(_loc_panel)
	_loc_lbl = Label.new()
	_loc_lbl.add_theme_font_size_override("font_size", 15)
	_loc_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD_BRIGHT)
	_loc_panel.add_child(_loc_lbl)
	_ui_nodes.append(_loc_panel)

	# 3. Kotak Dialog Karakter (menggunakan aset orisinal dialog_box.png!)
	_char_box_root = Control.new()
	_char_box_root.size = Vector2(1280, 720)
	_char_box_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_char_box_root.z_index = 40
	add_child(_char_box_root)

	var box := TextureRect.new()
	box.texture = load(UI_DIR + "dialog_box.png")
	box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	box.stretch_mode = TextureRect.STRETCH_SCALE
	box.size = Vector2(860, 294)
	box.position = Vector2(210, 412)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_char_box_root.add_child(box)

	_name_lbl = Label.new()
	_name_lbl.position = box.position + Vector2(68, 7)
	_name_lbl.size = Vector2(262, 55)
	_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_lbl.add_theme_font_size_override("font_size", 22)
	_name_lbl.add_theme_color_override("font_color", Color(1.0, 0.93, 0.8))
	_char_box_root.add_child(_name_lbl)

	_stage_note = StageNoteBadge.new()
	_stage_note.set_header_bounds(_name_lbl.get_rect().end.x + 8.0, box.get_rect().end.x - 18.0, box.position.y + 58.0)
	_char_box_root.add_child(_stage_note)

	_text_lbl = RichTextLabel.new()
	_text_lbl.bbcode_enabled = true
	_text_lbl.fit_content = false
	_text_lbl.scroll_active = false
	_text_lbl.position = box.position + Vector2(44, 88)
	_text_lbl.size = Vector2(732, 184)
	_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_lbl.add_theme_font_size_override("normal_font_size", 23)
	_text_lbl.add_theme_color_override("default_color", INK_BROWN)
	_text_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text_lbl.install_effect(_reveal_fx)
	_char_box_root.add_child(_text_lbl)

	_next_ic = TextureRect.new()
	_next_ic.texture = load(UI_DIR + "next.png")
	_next_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_next_ic.stretch_mode = TextureRect.STRETCH_SCALE
	_next_ic.size = Vector2(26, 19)
	_next_ic.position = box.position + Vector2(782, 246)
	_next_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_char_box_root.add_child(_next_ic)
	var tb := create_tween().set_loops()
	tb.tween_property(_next_ic, "position:y", _next_ic.position.y + 5.0, 0.5).set_trans(Tween.TRANS_SINE)
	tb.tween_property(_next_ic, "position:y", _next_ic.position.y, 0.5).set_trans(Tween.TRANS_SINE)
	_ui_nodes.append(_char_box_root)

	# 4. Kartu Narator Sinematis (saat NARATOR berbicara)
	_narrator_root = PanelContainer.new()
	_narrator_root.position = Vector2(180, 448)
	_narrator_root.custom_minimum_size = Vector2(920, 214)
	_narrator_root.z_index = 42
	_narrator_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_narrator_root.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.08, 0.065, 0.055, 0.91), UITheme.COL_GOLD, 2, 6, 26))
	_narrator_root.visible = false
	add_child(_narrator_root)

	var nvb := VBoxContainer.new()
	nvb.add_theme_constant_override("separation", 10)
	_narrator_root.add_child(nvb)

	var n_tag := Label.new()
	n_tag.text = "—  KISAH  —"
	n_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n_tag.add_theme_font_size_override("font_size", 14)
	n_tag.add_theme_color_override("font_color", UITheme.COL_GOLD)
	nvb.add_child(n_tag)

	_narrator_lbl = RichTextLabel.new()
	_narrator_lbl.bbcode_enabled = true
	_narrator_lbl.fit_content = false
	_narrator_lbl.scroll_active = false
	_narrator_lbl.custom_minimum_size = Vector2(860, 118)
	_narrator_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_narrator_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_narrator_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrator_lbl.add_theme_font_size_override("normal_font_size", 22)
	_narrator_lbl.add_theme_color_override("default_color", UITheme.COL_IVORY)
	_narrator_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_narrator_lbl.install_effect(_reveal_fx)
	nvb.add_child(_narrator_lbl)

	_narrator_next = Label.new()
	_narrator_next.text = "▼  Klik atau tekan Spasi untuk melanjutkan"
	_narrator_next.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_narrator_next.add_theme_font_size_override("font_size", 13)
	_narrator_next.add_theme_color_override("font_color", UITheme.COL_GOLD_DIM)
	nvb.add_child(_narrator_next)
	_ui_nodes.append(_narrator_root)

	# 4b. Mode Layar Hitam Sinematis untuk Narasi "KISAH" (aktif saat narrator_mode == "black_screen", siap Voice Over)
	_black_root = Control.new()
	_black_root.size = Vector2(1280, 720)
	_black_root.z_index = 48
	_black_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black_root.visible = false
	add_child(_black_root)

	_black_bg = ColorRect.new()
	_black_bg.size = Vector2(1280, 720)
	_black_bg.color = Color(0.016, 0.013, 0.011, 1.0)
	_black_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black_root.add_child(_black_bg)

	_black_content = Control.new()
	_black_content.size = Vector2(1280, 720)
	_black_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black_root.add_child(_black_content)

	var black_center := CenterContainer.new()
	black_center.size = Vector2(1280, 720)
	black_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black_content.add_child(black_center)

	var bvb := VBoxContainer.new()
	bvb.custom_minimum_size = Vector2(880, 0)
	bvb.alignment = BoxContainer.ALIGNMENT_CENTER
	bvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black_center.add_child(bvb)

	_black_lbl = RichTextLabel.new()
	_black_lbl.bbcode_enabled = true
	_black_lbl.fit_content = true
	_black_lbl.scroll_active = false
	_black_lbl.custom_minimum_size = Vector2(840, 0)
	_black_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_black_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_black_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_black_lbl.add_theme_font_size_override("normal_font_size", 26)
	_black_lbl.add_theme_color_override("default_color", UITheme.COL_IVORY)
	_black_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.78))
	_black_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_black_lbl.add_theme_constant_override("line_separation", 8)
	_black_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black_lbl.install_effect(_reveal_fx)
	bvb.add_child(_black_lbl)

	# 5. Tombol Kontrol Atas (tampilan asli tanpa kotak, namun area klik luas & kebal resolusi)
	_log_btn = _icon("log.png", Vector2(72, 30), 18.0, _toggle_log, "LOG")
	_hide_btn = _icon("hide.png", Vector2(180, 30), 18.0, _toggle_hide, "SEMBUNYI")
	_auto_btn = _icon("auto_off.png", Vector2(1078, 30), 19.0, _toggle_auto, "OTOMATIS")
	var b_skip := _icon("skip.png", Vector2(1190, 30), 18.0, _finish, "LEWATI")
	_hide_cap = _hide_btn.get_meta("cap") as Label
	_auto_icon = _auto_btn.get_meta("icon") as TextureRect
	_auto_cap = _auto_btn.get_meta("cap") as Label
	_ui_nodes.append_array([_log_btn, _auto_btn, b_skip])
	_hide_btn.z_index = 62

func _icon(file: String, center: Vector2, h: float, cb: Callable, cap: String) -> Button:
	var tex: Texture2D = load(UI_DIR + file)
	var iw := tex.get_size().x * h / tex.get_size().y
	var b := Button.new()
	b.position = Vector2(center.x - 46.0, center.y - h * 0.5 - 4.0)
	b.size = Vector2(92, 48)
	b.custom_minimum_size = Vector2(92, 48)
	b.flat = true
	b.z_index = 60
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, empty)
	b.pressed.connect(func() -> void:
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx("ui_click")
		cb.call()
	)
	UITheme.attach_button_fx(b, 1.06, 0.94, Color.WHITE, false, false)
	b.mouse_entered.connect(func() -> void: b.modulate = Color(1.3, 1.2, 1.0))
	b.mouse_exited.connect(func() -> void: b.modulate = Color(1.0, 1.0, 1.0, 0.72 if (b == _hide_btn and _ui_hidden) else 1.0))

	var ic := TextureRect.new()
	ic.texture = tex
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.size = Vector2(iw, h)
	ic.position = Vector2(46.0 - iw * 0.5, 4.0)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ic)

	var l := Label.new()
	l.text = cap
	l.position = Vector2(0.0, 4.0 + h + 2.0)
	l.size = Vector2(92, 16)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", UITheme.COL_IVORY)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)

	b.set_meta("icon", ic)
	b.set_meta("cap", l)
	add_child(b)
	_icons.append(b)
	return b

func _resolve_atmosphere_kind(req_atmo: String) -> String:
	if _cur_bg_id == "gerbang_istana" and req_atmo == "crimson":
		return "gerbang_senja"
	if _cur_bg_id == "istana_cengkar" and req_atmo == "crimson":
		return "singgasana_cengkar"
	if _cur_bg_id == "istana_penobatan" or _cur_bg_id == "istana_ajisaka":
		if req_atmo == "warm":
			return "pendopo_ajisaka" if _cur_bg_id == "istana_ajisaka" else "penobatan_siang"
		if req_atmo == "solemn":
			return "pendopo_renung" if _cur_bg_id == "istana_ajisaka" else "penobatan_renung"
	if _cur_bg_id == "pulau_persinggahan" and req_atmo == "warm":
		return "pesisir_senja"
	if _cur_bg_id == "pulau_majeti" and req_atmo == "warm":
		return "majeti_siang"
	if _cur_bg_id == "pulau_majeti" and req_atmo == "sepia":
		return "majeti_kenangan"
	if _cur_bg_id == "majeti_duel" and req_atmo == "twilight":
		return "majeti_duel_senja"
	return req_atmo

func _apply_scene_meta() -> void:
	_cur_bg_id = String(_data.get("bg", "pulau_majeti"))
	_set_background(_cur_bg_id, false)
	var loc := String(_data.get("location", Game.current_location_name))
	_loc_lbl.text = "  ✦  %s  " % loc.to_upper()
	var req_atmo := String(_data.get("atmosphere", "warm"))
	_apply_atmosphere(_resolve_atmosphere_kind(req_atmo))
	var am := get_node_or_null("/root/AudioManager")
	if am:
		var bgm := String(_data.get("bgm", ""))
		if not bgm.is_empty():
			am.play_bgm(bgm)
		var amb := String(_data.get("ambient", ""))
		if not amb.is_empty():
			am.play_ambient(amb)

func _set_background(bg_id: String, animate: bool = true) -> void:
	var path := CharacterDB.get_background_path(bg_id)
	var tex: Texture2D = load(path)
	if _bg_fade_tw and _bg_fade_tw.is_valid():
		_bg_fade_tw.kill()
	if not animate:
		_bg_fade_rect.visible = false
		_bg_fade_rect.modulate.a = 0.0
		_bg_rect.texture = tex
		return
	var tw := create_tween()
	tw.tween_property(_bg_rect, "modulate", Color(0.1, 0.1, 0.1), 0.25)
	tw.tween_callback(func() -> void: _bg_rect.texture = tex)
	tw.tween_property(_bg_rect, "modulate", Color.WHITE, 0.35)

func _crossfade_background(bg_id: String, dur: float = 1.6) -> void:
	var path := CharacterDB.get_background_path(bg_id)
	if not ResourceLoader.exists(path):
		return
	var tex: Texture2D = load(path)
	if tex == null or _bg_rect.texture == tex:
		return
	if _bg_fade_tw and _bg_fade_tw.is_valid():
		_bg_fade_tw.kill()
	_bg_fade_rect.texture = tex
	_bg_fade_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_bg_fade_rect.visible = true
	_bg_fade_tw = create_tween()
	_bg_fade_tw.tween_property(_bg_fade_rect, "modulate:a", 1.0, maxf(0.25, dur)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_bg_fade_tw.tween_callback(func() -> void:
		_bg_rect.texture = tex
		_bg_fade_rect.visible = false
		_bg_fade_rect.modulate.a = 0.0
	)

const ATMO_PRESETS := {
	"mist": {
		"grade_col": Color(0.14, 0.17, 0.15), "grade_a": 0.10,
		"haze_col": Color(0.62, 0.68, 0.64), "haze_s": 0.18, "haze_top": 0.18, "haze_bot": 0.78,
		"mist_col": Color(0.76, 0.82, 0.77), "mist_s": 0.16, "mist_spd": 0.11,
		"ray_col": Color(0.95, 0.94, 0.82), "ray_s": 0.11, "ray_ori": Vector2(0.76, -0.10),
		"hor_col": Color(0.78, 0.84, 0.76), "hor_s": 0.06, "hor_cen": Vector2(0.56, 0.24), "hor_sc": Vector2(1.15, 2.1),
		"torch_s": 0.0, "vig": 0.92,
		"p_tint": Color(0.92, 0.95, 0.92), "p_gs": 0.24, "p_sh": Color(0.08, 0.095, 0.085), "p_lift": 0.28, "p_pow": 1.04,
		"rim_col": Color(0.88, 0.94, 0.86), "rim_s": 0.28, "rim_wrap": 0.06, "sepia": 0.0,
		"part_col": Color(0.86, 0.91, 0.85, 0.32), "part_n": 22, "part_dir": Vector2(0.85, -0.12), "part_min": 7.0, "part_max": 16.0, "part_add": false,
	},
	"warm": {
		"grade_col": Color(0.24, 0.16, 0.06), "grade_a": 0.06,
		"haze_col": Color(0.92, 0.80, 0.56), "haze_s": 0.10, "haze_top": 0.24, "haze_bot": 0.86,
		"mist_col": Color(0.94, 0.86, 0.66), "mist_s": 0.0, "mist_spd": 0.10,
		"ray_col": Color(1.0, 0.90, 0.58), "ray_s": 0.14, "ray_ori": Vector2(0.74, -0.06),
		"hor_col": Color(1.0, 0.84, 0.48), "hor_s": 0.10, "hor_cen": Vector2(0.62, 0.46), "hor_sc": Vector2(1.15, 2.0),
		"torch_s": 0.0, "vig": 0.80,
		"p_tint": Color(1.0, 0.94, 0.84), "p_gs": 0.22, "p_sh": Color(0.11, 0.075, 0.045), "p_lift": 0.30, "p_pow": 1.03,
		"rim_col": Color(1.0, 0.88, 0.54), "rim_s": 0.40, "rim_wrap": 0.08, "sepia": 0.0,
		"part_col": Color(1.0, 0.90, 0.55, 0.52), "part_n": 24, "part_dir": Vector2(0.25, -0.6), "part_min": 6.0, "part_max": 16.0, "part_add": true,
	},
	"sepia": {
		"grade_col": Color(0.26, 0.17, 0.07), "grade_a": 0.16,
		"haze_col": Color(0.84, 0.68, 0.42), "haze_s": 0.12, "haze_top": 0.22, "haze_bot": 0.88,
		"mist_col": Color(0.86, 0.72, 0.46), "mist_s": 0.05, "mist_spd": 0.09,
		"ray_col": Color(1.0, 0.86, 0.52), "ray_s": 0.14, "ray_ori": Vector2(0.74, -0.06),
		"hor_col": Color(0.98, 0.76, 0.40), "hor_s": 0.12, "hor_cen": Vector2(0.60, 0.48), "hor_sc": Vector2(1.15, 2.0),
		"torch_s": 0.0, "vig": 1.05,
		"p_tint": Color(1.0, 0.90, 0.74), "p_gs": 0.20, "p_sh": Color(0.12, 0.08, 0.045), "p_lift": 0.28, "p_pow": 1.04,
		"rim_col": Color(1.0, 0.86, 0.52), "rim_s": 0.36, "rim_wrap": 0.08, "sepia": 0.42,
		"part_col": Color(1.0, 0.86, 0.50, 0.54), "part_n": 28, "part_dir": Vector2(0.15, -0.8), "part_min": 6.0, "part_max": 16.0, "part_add": true,
	},
	"twilight": {
		"grade_col": Color(0.16, 0.06, 0.08), "grade_a": 0.16,
		"haze_col": Color(0.62, 0.28, 0.20), "haze_s": 0.14, "haze_top": 0.26, "haze_bot": 0.88,
		"mist_col": Color(0.72, 0.36, 0.24), "mist_s": 0.06, "mist_spd": 0.12,
		"ray_col": Color(1.0, 0.60, 0.28), "ray_s": 0.04, "ray_ori": Vector2(0.55, 0.18),
		"hor_col": Color(1.0, 0.46, 0.18), "hor_s": 0.22, "hor_cen": Vector2(0.55, 0.56), "hor_sc": Vector2(1.25, 2.2),
		"torch_s": 0.0, "vig": 1.05,
		"p_tint": Color(0.98, 0.80, 0.72), "p_gs": 0.30, "p_sh": Color(0.11, 0.055, 0.065), "p_lift": 0.32, "p_pow": 1.07,
		"rim_col": Color(1.0, 0.58, 0.26), "rim_s": 0.56, "rim_wrap": 0.11, "sepia": 0.0,
		"part_col": Color(1.0, 0.62, 0.36, 0.46), "part_n": 22, "part_dir": Vector2(-0.5, 0.35), "part_min": 6.0, "part_max": 15.0, "part_add": true,
	},
	"crimson": {
		"grade_col": Color(0.14, 0.035, 0.035), "grade_a": 0.18,
		"haze_col": Color(0.32, 0.10, 0.08), "haze_s": 0.12, "haze_top": 0.28, "haze_bot": 0.92,
		"mist_col": Color(0.45, 0.16, 0.10), "mist_s": 0.04, "mist_spd": 0.16,
		"ray_col": Color(1.0, 0.52, 0.22), "ray_s": 0.0, "ray_ori": Vector2(0.5, -0.1),
		"hor_col": Color(0.92, 0.34, 0.14), "hor_s": 0.08, "hor_cen": Vector2(0.50, 0.34), "hor_sc": Vector2(1.3, 1.8),
		"torch_s": 0.24, "torch_col": Color(1.0, 0.54, 0.20), "torch_a": Vector2(0.28, 0.405), "torch_b": Vector2(0.72, 0.405), "vig": 1.12,
		"p_tint": Color(0.98, 0.84, 0.76), "p_gs": 0.32, "p_sh": Color(0.11, 0.05, 0.045), "p_lift": 0.30, "p_pow": 1.06,
		"rim_col": Color(1.0, 0.62, 0.26), "rim_s": 0.50, "rim_wrap": 0.10, "sepia": 0.0,
		"part_col": Color(1.0, 0.44, 0.18, 0.62), "part_n": 32, "part_dir": Vector2(0.1, -1.0), "part_min": 10.0, "part_max": 25.0, "part_add": true,
	},
	"gerbang_senja": {
		"grade_col": Color(0.06, 0.065, 0.11), "grade_a": 0.14,
		"haze_col": Color(0.24, 0.16, 0.14), "haze_s": 0.09, "haze_top": 0.30, "haze_bot": 0.90,
		"mist_col": Color(0.32, 0.22, 0.18), "mist_s": 0.03, "mist_spd": 0.14,
		"ray_col": Color(0.95, 0.68, 0.42), "ray_s": 0.05, "ray_ori": Vector2(0.50, -0.05),
		"hor_col": Color(0.88, 0.50, 0.28), "hor_s": 0.12, "hor_cen": Vector2(0.50, 0.14), "hor_sc": Vector2(1.4, 2.2),
		"torch_s": 0.24, "torch_col": Color(1.0, 0.56, 0.20), "torch_a": Vector2(0.275, 0.415), "torch_b": Vector2(0.722, 0.425),
		"torch_sec_s": 0.32, "torch_c": Vector2(0.16, 0.43), "torch_d": Vector2(0.840, 0.435), "floor_glow": 0.14,
		"vig": 1.0, "stage_grade": true,
		"p_tint": Color(0.98, 0.87, 0.78), "p_gs": 0.26, "p_sh": Color(0.10, 0.055, 0.05), "p_lift": 0.28, "p_pow": 1.05,
		"rim_col": Color(1.0, 0.66, 0.28), "rim_s": 0.56, "rim_wrap": 0.11, "sepia": 0.0,
		"bounce_col": Color(0.96, 0.56, 0.22), "bounce_s": 0.18,
		"part_col": Color(1.0, 0.50, 0.20, 0.62), "part_n": 30, "part_dir": Vector2(0.08, -1.0), "part_min": 9.0, "part_max": 22.0, "part_add": true,
	},
	"singgasana_cengkar": {
		"grade_col": Color(0.055, 0.04, 0.065), "grade_a": 0.14,
		"haze_col": Color(0.24, 0.12, 0.12), "haze_s": 0.08, "haze_top": 0.26, "haze_bot": 0.90,
		"mist_col": Color(0.36, 0.18, 0.16), "mist_s": 0.03, "mist_spd": 0.15,
		"ray_col": Color(0.92, 0.62, 0.36), "ray_s": 0.0, "ray_ori": Vector2(0.50, -0.10),
		"hor_col": Color(0.95, 0.56, 0.24), "hor_s": 0.05, "hor_cen": Vector2(0.50, 0.44), "hor_sc": Vector2(1.4, 2.2),
		"arch_col": Color(0.32, 0.46, 0.82), "arch_s": 0.15, "arch_pos": Vector2(0.115, 0.34), "arch_sc": Vector2(1.4, 1.3),
		"torch_s": 0.25, "torch_col": Color(1.0, 0.54, 0.19), "torch_a": Vector2(0.278, 0.405), "torch_b": Vector2(0.722, 0.405),
		"torch_sec_s": 0.30, "torch_c": Vector2(0.158, 0.422), "torch_d": Vector2(0.842, 0.422), "torch_decay": 4.2, "floor_glow": 0.15,
		"vig": 1.0, "stage_grade": true,
		"sg_cfg": {
			"exposure": 1.01, "contrast": 1.07, "highlight_roll": 0.32, "saturation": 1.06,
			"shadow_tint": Color(0.86, 0.90, 1.08), "mid_tint": Color(1.02, 0.98, 0.95),
			"high_tint": Color(1.06, 0.95, 0.82), "vignette_amt": 0.38, "vignette_col": Color(0.035, 0.022, 0.028),
		},
		"p_tint": Color(1.0, 0.89, 0.78), "p_gs": 0.26, "p_sh": Color(0.095, 0.05, 0.055), "p_lift": 0.28, "p_pow": 1.06,
		"rim_col": Color(1.0, 0.64, 0.26), "rim_s": 0.54, "rim_wrap": 0.11, "sepia": 0.0,
		"bounce_col": Color(0.98, 0.56, 0.22), "bounce_s": 0.18,
		"part_col": Color(1.0, 0.50, 0.20, 0.58), "part_n": 30, "part_dir": Vector2(0.08, -1.0), "part_min": 9.0, "part_max": 23.0, "part_add": true,
	},
	"penobatan_siang": {
		"grade_col": Color(0.18, 0.14, 0.08), "grade_a": 0.05,
		"haze_col": Color(0.90, 0.82, 0.62), "haze_s": 0.08, "haze_top": 0.22, "haze_bot": 0.86,
		"mist_col": Color(0.95, 0.88, 0.68), "mist_s": 0.0, "mist_spd": 0.10,
		"ray_col": Color(1.0, 0.92, 0.66), "ray_s": 0.18, "ray_ori": Vector2(0.70, -0.08),
		"hor_col": Color(1.0, 0.88, 0.62), "hor_s": 0.13, "hor_cen": Vector2(0.50, 0.40), "hor_sc": Vector2(1.20, 1.8),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 0.80, "stage_grade": true,
		"sg_cfg": {
			"exposure": 1.03, "contrast": 1.04, "highlight_roll": 0.34, "saturation": 1.04,
			"shadow_tint": Color(0.94, 0.95, 1.02), "mid_tint": Color(1.03, 1.01, 0.97),
			"high_tint": Color(1.06, 0.99, 0.89), "vignette_amt": 0.24, "vignette_col": Color(0.055, 0.042, 0.025),
		},
		"p_tint": Color(1.02, 0.96, 0.88), "p_gs": 0.22, "p_sh": Color(0.11, 0.08, 0.05), "p_lift": 0.30, "p_pow": 1.04,
		"rim_col": Color(1.0, 0.90, 0.60), "rim_s": 0.42, "rim_wrap": 0.09, "sepia": 0.0,
		"bounce_col": Color(0.96, 0.82, 0.56), "bounce_s": 0.14,
		"part_col": Color(1.0, 0.92, 0.58, 0.52), "part_n": 24, "part_dir": Vector2(0.22, -0.55), "part_min": 6.0, "part_max": 15.0, "part_add": true,
	},
	"pendopo_ajisaka": {
		"grade_col": Color(0.14, 0.10, 0.06), "grade_a": 0.03, "center_fill": 0.0,
		"haze_col": Color(0.90, 0.84, 0.68), "haze_s": 0.05, "haze_top": 0.28, "haze_bot": 0.82,
		"mist_col": Color(0.95, 0.88, 0.68), "mist_s": 0.0, "mist_spd": 0.10,
		"ray_col": Color(1.0, 0.93, 0.68), "ray_s": 0.13, "ray_ori": Vector2(0.74, -0.06), "ray_y_min": 0.245,
		"hor_col": Color(1.0, 0.89, 0.64), "hor_s": 0.06, "hor_cen": Vector2(0.54, 0.44), "hor_sc": Vector2(1.25, 1.95),
		"sea_glint_s": 0.11, "sea_glint_col": Color(1.0, 0.96, 0.80), "sea_glint_cen": Vector2(0.56, 0.468), "sea_glint_half": Vector2(0.19, 0.036),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 0.80, "stage_grade": true,
		"sg_cfg": {
			"exposure": 0.99, "contrast": 1.05, "highlight_roll": 0.44, "saturation": 1.06,
			"shadow_tint": Color(0.89, 0.94, 1.04), "mid_tint": Color(1.02, 1.00, 0.96),
			"high_tint": Color(1.02, 0.97, 0.89), "vignette_amt": 0.28, "vignette_col": Color(0.048, 0.035, 0.024),
		},
		"p_tint": Color(1.01, 0.94, 0.84), "p_gs": 0.22, "p_sh": Color(0.10, 0.075, 0.055), "p_lift": 0.31, "p_pow": 1.04,
		"rim_col": Color(1.0, 0.91, 0.62), "rim_s": 0.44, "rim_wrap": 0.09, "sepia": 0.0,
		"bounce_col": Color(0.96, 0.80, 0.54), "bounce_s": 0.16,
		"part_col": Color(1.0, 0.94, 0.72, 0.36), "part_n": 20, "part_dir": Vector2(-0.52, 0.18), "part_min": 5.0, "part_max": 12.0, "part_add": true,
	},
	"pendopo_renung": {
		"grade_col": Color(0.06, 0.085, 0.145), "grade_a": 0.23, "center_fill": 0.72,
		"haze_col": Color(0.22, 0.26, 0.34), "haze_s": 0.08, "haze_top": 0.26, "haze_bot": 0.88,
		"mist_col": Color(0.28, 0.32, 0.40), "mist_s": 0.03, "mist_spd": 0.07,
		"ray_col": Color(0.94, 0.84, 0.62), "ray_s": 0.0, "ray_ori": Vector2(0.74, -0.06), "ray_y_min": 0.245,
		"hor_col": Color(0.84, 0.74, 0.62), "hor_s": 0.04, "hor_cen": Vector2(0.52, 0.43), "hor_sc": Vector2(1.3, 1.8),
		"sea_glint_s": 0.04, "sea_glint_col": Color(0.86, 0.88, 0.92), "sea_glint_cen": Vector2(0.56, 0.468), "sea_glint_half": Vector2(0.19, 0.036),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 1.0, "stage_grade": true,
		"sg_cfg": {
			"exposure": 0.88, "contrast": 1.07, "highlight_roll": 0.40, "saturation": 0.86,
			"shadow_tint": Color(0.82, 0.88, 1.08), "mid_tint": Color(0.94, 0.96, 1.00),
			"high_tint": Color(1.04, 0.94, 0.82), "vignette_amt": 0.40, "vignette_col": Color(0.028, 0.032, 0.052),
		},
		"p_tint": Color(0.93, 0.92, 0.92), "p_gs": 0.25, "p_sh": Color(0.075, 0.085, 0.12), "p_lift": 0.29, "p_pow": 1.05,
		"rim_col": Color(0.96, 0.84, 0.58), "rim_s": 0.44, "rim_wrap": 0.08, "sepia": 0.0,
		"bounce_col": Color(0.76, 0.74, 0.72), "bounce_s": 0.12,
		"part_col": Color(0.90, 0.90, 0.92, 0.26), "part_n": 14, "part_dir": Vector2(-0.18, 0.28), "part_min": 4.0, "part_max": 10.0, "part_add": true,
	},
	"penobatan_renung": {
		"grade_col": Color(0.06, 0.055, 0.09), "grade_a": 0.14,
		"haze_col": Color(0.24, 0.22, 0.28), "haze_s": 0.10, "haze_top": 0.22, "haze_bot": 0.88,
		"mist_col": Color(0.30, 0.28, 0.34), "mist_s": 0.04, "mist_spd": 0.08,
		"ray_col": Color(1.0, 0.86, 0.54), "ray_s": 0.06, "ray_ori": Vector2(0.70, -0.08),
		"hor_col": Color(1.0, 0.84, 0.50), "hor_s": 0.11, "hor_cen": Vector2(0.50, 0.42), "hor_sc": Vector2(1.3, 1.6),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 1.0, "stage_grade": true,
		"sg_cfg": {
			"exposure": 0.95, "contrast": 1.05, "highlight_roll": 0.32, "saturation": 0.97,
			"shadow_tint": Color(0.90, 0.93, 1.05), "mid_tint": Color(1.00, 0.98, 0.95),
			"high_tint": Color(1.05, 0.96, 0.84), "vignette_amt": 0.34, "vignette_col": Color(0.035, 0.028, 0.040),
		},
		"p_tint": Color(0.94, 0.90, 0.85), "p_gs": 0.24, "p_sh": Color(0.07, 0.06, 0.09), "p_lift": 0.28, "p_pow": 1.04,
		"rim_col": Color(1.0, 0.84, 0.48), "rim_s": 0.44, "rim_wrap": 0.08, "sepia": 0.0,
		"bounce_col": Color(0.96, 0.76, 0.44), "bounce_s": 0.12,
		"part_col": Color(0.96, 0.84, 0.50, 0.42), "part_n": 20, "part_dir": Vector2(0.0, -1.0), "part_min": 5.0, "part_max": 12.0, "part_add": true,
	},
	"majeti_siang": {
		"grade_col": Color(0.05, 0.09, 0.11), "grade_a": 0.03, "center_fill": 0.0,
		"haze_col": Color(0.88, 0.90, 0.86), "haze_s": 0.035, "haze_top": 0.24, "haze_bot": 0.84,
		"mist_col": Color(0.86, 0.90, 0.88), "mist_s": 0.02, "mist_spd": 0.08,
		"ray_col": Color(1.0, 0.94, 0.72), "ray_s": 0.09, "ray_ori": Vector2(0.76, -0.08), "ray_y_min": 0.0,
		"hor_col": Color(1.0, 0.92, 0.72), "hor_s": 0.04, "hor_cen": Vector2(0.585, 0.450), "hor_sc": Vector2(1.25, 1.95),
		"sea_glint_s": 0.09, "sea_glint_col": Color(1.0, 0.97, 0.86), "sea_glint_cen": Vector2(0.59, 0.468), "sea_glint_half": Vector2(0.14, 0.036),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 0.78, "stage_grade": true,
		"sg_cfg": {
			"exposure": 0.95, "contrast": 1.04, "highlight_roll": 0.48, "saturation": 1.04,
			"shadow_tint": Color(0.85, 0.94, 1.05), "mid_tint": Color(0.99, 1.00, 0.99),
			"high_tint": Color(1.02, 0.98, 0.90), "vignette_amt": 0.24, "vignette_col": Color(0.044, 0.038, 0.026),
		},
		"p_tint": Color(1.00, 0.94, 0.85), "p_gs": 0.21, "p_sh": Color(0.095, 0.08, 0.06), "p_lift": 0.30, "p_pow": 1.03,
		"rim_col": Color(1.0, 0.93, 0.68), "rim_s": 0.40, "rim_wrap": 0.08, "sepia": 0.0,
		"bounce_col": Color(0.94, 0.84, 0.58), "bounce_s": 0.14,
		"part_col": Color(1.0, 0.94, 0.68, 0.44), "part_n": 24, "part_dir": Vector2(0.28, -0.45), "part_min": 5.0, "part_max": 13.0, "part_add": true,
	},
	"majeti_teduh": {
		"grade_col": Color(0.055, 0.08, 0.115), "grade_a": 0.25, "center_fill": 0.56,
		"haze_col": Color(0.24, 0.30, 0.36), "haze_s": 0.09, "haze_top": 0.20, "haze_bot": 0.90,
		"mist_col": Color(0.32, 0.38, 0.42), "mist_s": 0.06, "mist_spd": 0.07,
		"ray_col": Color(0.76, 0.84, 0.84), "ray_s": 0.02, "ray_ori": Vector2(0.76, -0.08), "ray_y_min": 0.0,
		"hor_col": Color(0.68, 0.76, 0.80), "hor_s": 0.03, "hor_cen": Vector2(0.585, 0.450), "hor_sc": Vector2(1.3, 1.75),
		"sea_glint_s": 0.02, "sea_glint_col": Color(0.78, 0.86, 0.90), "sea_glint_cen": Vector2(0.59, 0.468), "sea_glint_half": Vector2(0.14, 0.036),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 1.08, "stage_grade": true,
		"sg_cfg": {
			"exposure": 0.88, "contrast": 1.07, "highlight_roll": 0.42, "saturation": 0.85,
			"shadow_tint": Color(0.80, 0.90, 1.08), "mid_tint": Color(0.94, 0.98, 1.01),
			"high_tint": Color(0.96, 0.96, 0.92), "vignette_amt": 0.39, "vignette_col": Color(0.028, 0.036, 0.048),
		},
		"p_tint": Color(0.92, 0.94, 0.96), "p_gs": 0.25, "p_sh": Color(0.06, 0.075, 0.10), "p_lift": 0.30, "p_pow": 1.05,
		"rim_col": Color(0.76, 0.88, 0.94), "rim_s": 0.38, "rim_wrap": 0.07, "sepia": 0.0,
		"bounce_col": Color(0.58, 0.68, 0.66), "bounce_s": 0.10,
		"part_col": Color(0.82, 0.88, 0.92, 0.24), "part_n": 18, "part_dir": Vector2(-0.22, -0.35), "part_min": 4.0, "part_max": 10.0, "part_add": false,
	},
	"majeti_senja": {
		"grade_col": Color(0.14, 0.055, 0.065), "grade_a": 0.15, "center_fill": 0.18,
		"haze_col": Color(0.58, 0.28, 0.20), "haze_s": 0.08, "haze_top": 0.26, "haze_bot": 0.88,
		"mist_col": Color(0.70, 0.38, 0.24), "mist_s": 0.04, "mist_spd": 0.10,
		"ray_col": Color(1.0, 0.62, 0.30), "ray_s": 0.03, "ray_ori": Vector2(0.62, 0.16), "ray_y_min": 0.0,
		"hor_col": Color(1.0, 0.50, 0.22), "hor_s": 0.11, "hor_cen": Vector2(0.585, 0.450), "hor_sc": Vector2(1.25, 2.0),
		"sea_glint_s": 0.08, "sea_glint_col": Color(1.0, 0.72, 0.42), "sea_glint_cen": Vector2(0.59, 0.468), "sea_glint_half": Vector2(0.14, 0.036),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 1.08, "stage_grade": true,
		"sg_cfg": {
			"exposure": 0.95, "contrast": 1.07, "highlight_roll": 0.42, "saturation": 1.03,
			"shadow_tint": Color(0.84, 0.84, 1.08), "mid_tint": Color(1.02, 0.95, 0.92),
			"high_tint": Color(1.08, 0.89, 0.76), "vignette_amt": 0.38, "vignette_col": Color(0.044, 0.022, 0.030),
		},
		"p_tint": Color(0.99, 0.83, 0.74), "p_gs": 0.26, "p_sh": Color(0.10, 0.055, 0.075), "p_lift": 0.32, "p_pow": 1.06,
		"rim_col": Color(1.0, 0.58, 0.26), "rim_s": 0.56, "rim_wrap": 0.11, "sepia": 0.0,
		"bounce_col": Color(0.96, 0.54, 0.26), "bounce_s": 0.16,
		"part_col": Color(1.0, 0.64, 0.36, 0.46), "part_n": 22, "part_dir": Vector2(-0.48, 0.28), "part_min": 6.0, "part_max": 14.0, "part_add": true,
	},
	"majeti_duel_senja": {
		"grade_col": Color(0.08, 0.045, 0.085), "grade_a": 0.10, "center_fill": 0.0,
		"haze_col": Color(0.58, 0.27, 0.22), "haze_s": 0.065, "haze_top": 0.26, "haze_bot": 0.88,
		"mist_col": Color(0.68, 0.34, 0.24), "mist_s": 0.035, "mist_spd": 0.09,
		"ray_col": Color(1.0, 0.60, 0.28), "ray_s": 0.025, "ray_ori": Vector2(0.506, 0.18), "ray_y_min": 0.0,
		"hor_col": Color(1.0, 0.56, 0.24), "hor_s": 0.14, "hor_cen": Vector2(0.506, 0.410), "hor_sc": Vector2(1.15, 2.05),
		"sea_glint_s": 0.11, "sea_glint_col": Color(1.0, 0.78, 0.46), "sea_glint_cen": Vector2(0.500, 0.486), "sea_glint_half": Vector2(0.095, 0.032),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 1.0, "stage_grade": true,
		"sg_cfg": {
			"exposure": 0.98, "contrast": 1.06, "highlight_roll": 0.44, "saturation": 1.04,
			"shadow_tint": Color(0.84, 0.85, 1.09), "mid_tint": Color(1.01, 0.96, 0.94),
			"high_tint": Color(1.06, 0.91, 0.79), "vignette_amt": 0.35, "vignette_col": Color(0.032, 0.020, 0.032),
		},
		"p_tint": Color(1.00, 0.87, 0.77), "p_gs": 0.23, "p_sh": Color(0.09, 0.055, 0.085), "p_lift": 0.33, "p_pow": 1.04,
		"rim_col": Color(1.0, 0.58, 0.25), "rim_s": 0.56, "rim_wrap": 0.11, "sepia": 0.0,
		"bounce_col": Color(0.98, 0.56, 0.26), "bounce_s": 0.14,
		"part_col": Color(1.0, 0.64, 0.34, 0.44), "part_n": 22, "part_dir": Vector2(-0.42, 0.24), "part_min": 5.0, "part_max": 13.0, "part_add": true,
	},
	"majeti_kenangan": {
		"grade_col": Color(0.20, 0.13, 0.06), "grade_a": 0.08, "center_fill": 0.0,
		"haze_col": Color(0.84, 0.72, 0.50), "haze_s": 0.06, "haze_top": 0.24, "haze_bot": 0.86,
		"mist_col": Color(0.86, 0.76, 0.56), "mist_s": 0.03, "mist_spd": 0.08,
		"ray_col": Color(1.0, 0.89, 0.58), "ray_s": 0.11, "ray_ori": Vector2(0.74, -0.06), "ray_y_min": 0.0,
		"hor_col": Color(0.98, 0.82, 0.52), "hor_s": 0.07, "hor_cen": Vector2(0.585, 0.450), "hor_sc": Vector2(1.20, 1.95),
		"sea_glint_s": 0.08, "sea_glint_col": Color(1.0, 0.92, 0.70), "sea_glint_cen": Vector2(0.59, 0.468), "sea_glint_half": Vector2(0.14, 0.036),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 0.95, "stage_grade": true,
		"sg_cfg": {
			"exposure": 0.95, "contrast": 1.06, "highlight_roll": 0.44, "saturation": 0.90,
			"shadow_tint": Color(0.94, 0.88, 0.82), "mid_tint": Color(1.04, 0.97, 0.86),
			"high_tint": Color(1.06, 0.94, 0.76), "vignette_amt": 0.33, "vignette_col": Color(0.055, 0.035, 0.020),
		},
		"p_tint": Color(1.00, 0.92, 0.80), "p_gs": 0.22, "p_sh": Color(0.11, 0.08, 0.05), "p_lift": 0.31, "p_pow": 1.04,
		"rim_col": Color(1.0, 0.88, 0.56), "rim_s": 0.38, "rim_wrap": 0.08, "sepia": 0.30,
		"bounce_col": Color(0.94, 0.80, 0.52), "bounce_s": 0.12,
		"part_col": Color(1.0, 0.88, 0.56, 0.46), "part_n": 24, "part_dir": Vector2(0.16, -0.65), "part_min": 5.0, "part_max": 14.0, "part_add": true,
	},
	"pesisir_senja": {
		"grade_col": Color(0.05, 0.08, 0.10), "grade_a": 0.04, "center_fill": 0.0,
		"haze_col": Color(0.88, 0.84, 0.76), "haze_s": 0.04, "haze_top": 0.28, "haze_bot": 0.82,
		"mist_col": Color(0.84, 0.88, 0.86), "mist_s": 0.02, "mist_spd": 0.12,
		"ray_col": Color(1.0, 0.91, 0.66), "ray_s": 0.11, "ray_ori": Vector2(0.70, -0.06),
		"hor_col": Color(1.0, 0.87, 0.58), "hor_s": 0.06, "hor_cen": Vector2(0.515, 0.405), "hor_sc": Vector2(1.25, 2.0),
		"sea_glint_s": 0.10, "sea_glint_col": Color(1.0, 0.95, 0.78), "sea_glint_cen": Vector2(0.515, 0.450), "sea_glint_half": Vector2(0.16, 0.044),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 0.80, "stage_grade": true,
		"sg_cfg": {
			"exposure": 0.97, "contrast": 1.05, "highlight_roll": 0.44, "saturation": 1.05,
			"shadow_tint": Color(0.85, 0.93, 1.04), "mid_tint": Color(1.00, 1.00, 0.98),
			"high_tint": Color(1.04, 0.96, 0.86), "vignette_amt": 0.27, "vignette_col": Color(0.042, 0.036, 0.028),
		},
		"p_tint": Color(1.02, 0.95, 0.86), "p_gs": 0.19, "p_sh": Color(0.09, 0.08, 0.065), "p_lift": 0.32, "p_pow": 1.02,
		"rim_col": Color(1.0, 0.90, 0.60), "rim_s": 0.48, "rim_wrap": 0.09, "sepia": 0.0,
		"bounce_col": Color(0.95, 0.78, 0.50), "bounce_s": 0.16,
		"part_col": Color(1.0, 0.92, 0.66, 0.34), "part_n": 20, "part_dir": Vector2(-0.52, 0.14), "part_min": 5.0, "part_max": 12.0, "part_add": true,
	},
	"pesisir_siaga": {
		"grade_col": Color(0.055, 0.065, 0.095), "grade_a": 0.11, "center_fill": 0.28,
		"haze_col": Color(0.82, 0.72, 0.62), "haze_s": 0.05, "haze_top": 0.28, "haze_bot": 0.84,
		"mist_col": Color(0.78, 0.76, 0.74), "mist_s": 0.025, "mist_spd": 0.14,
		"ray_col": Color(1.0, 0.82, 0.54), "ray_s": 0.07, "ray_ori": Vector2(0.70, -0.06),
		"hor_col": Color(1.0, 0.76, 0.44), "hor_s": 0.07, "hor_cen": Vector2(0.515, 0.405), "hor_sc": Vector2(1.25, 2.0),
		"sea_glint_s": 0.06, "sea_glint_col": Color(1.0, 0.88, 0.66), "sea_glint_cen": Vector2(0.515, 0.450), "sea_glint_half": Vector2(0.16, 0.044),
		"torch_s": 0.0, "torch_sec_s": 0.0, "floor_glow": 0.0,
		"vig": 0.96, "stage_grade": true,
		"sg_cfg": {
			"exposure": 0.92, "contrast": 1.07, "highlight_roll": 0.42, "saturation": 0.98,
			"shadow_tint": Color(0.82, 0.90, 1.06), "mid_tint": Color(1.00, 0.98, 0.96),
			"high_tint": Color(1.05, 0.92, 0.80), "vignette_amt": 0.36, "vignette_col": Color(0.036, 0.030, 0.028),
		},
		"p_tint": Color(1.01, 0.92, 0.82), "p_gs": 0.21, "p_sh": Color(0.09, 0.075, 0.07), "p_lift": 0.33, "p_pow": 1.04,
		"rim_col": Color(1.0, 0.82, 0.48), "rim_s": 0.56, "rim_wrap": 0.11, "sepia": 0.0,
		"bounce_col": Color(0.96, 0.72, 0.42), "bounce_s": 0.18,
		"part_col": Color(1.0, 0.84, 0.54, 0.38), "part_n": 22, "part_dir": Vector2(-0.62, 0.10), "part_min": 5.0, "part_max": 13.0, "part_add": true,
	},
	"solemn": {
		"grade_col": Color(0.035, 0.035, 0.065), "grade_a": 0.26,
		"haze_col": Color(0.16, 0.15, 0.20), "haze_s": 0.14, "haze_top": 0.22, "haze_bot": 0.90,
		"mist_col": Color(0.24, 0.22, 0.28), "mist_s": 0.05, "mist_spd": 0.08,
		"ray_col": Color(1.0, 0.82, 0.44), "ray_s": 0.0, "ray_ori": Vector2(0.5, -0.1),
		"hor_col": Color(1.0, 0.82, 0.44), "hor_s": 0.16, "hor_cen": Vector2(0.50, 0.42), "hor_sc": Vector2(1.4, 1.4),
		"torch_s": 0.0, "vig": 1.16,
		"p_tint": Color(0.90, 0.86, 0.82), "p_gs": 0.26, "p_sh": Color(0.06, 0.055, 0.08), "p_lift": 0.28, "p_pow": 1.05,
		"rim_col": Color(1.0, 0.86, 0.50), "rim_s": 0.42, "rim_wrap": 0.08, "sepia": 0.0,
		"part_col": Color(0.96, 0.84, 0.50, 0.40), "part_n": 22, "part_dir": Vector2(0.0, -1.0), "part_min": 5.0, "part_max": 12.0, "part_add": true,
	},
}

func _rim_dir_for(kind: String, side: String) -> Vector2:
	if kind == "majeti_duel_senja":
		return Vector2(0.88, -0.47) if side == "left" else (Vector2(-0.88, -0.47) if side == "right" else Vector2(0.0, -1.0))
	if kind == "twilight" or kind == "majeti_senja":
		return Vector2(0.86, -0.50) if side == "left" else (Vector2(-0.86, -0.50) if side == "right" else Vector2(0.0, -1.0))
	if kind == "majeti_siang" or kind == "majeti_kenangan":
		return Vector2(0.84, -0.54) if side == "left" else (Vector2(-0.76, -0.65) if side == "right" else Vector2(0.32, -0.95))
	if kind == "majeti_teduh":
		return Vector2(0.70, -0.71) if side == "left" else (Vector2(-0.70, -0.71) if side == "right" else Vector2(0.0, -1.0))
	if kind == "gerbang_senja":
		return Vector2(0.84, -0.54) if side == "left" else (Vector2(-0.84, -0.54) if side == "right" else Vector2(0.0, -1.0))
	if kind == "singgasana_cengkar":
		return Vector2(0.82, -0.57) if side == "left" else (Vector2(-0.78, -0.62) if side == "right" else Vector2(0.0, -1.0))
	if kind == "crimson":
		return Vector2(-0.78, -0.62) if side == "left" else (Vector2(-0.68, -0.73) if side == "right" else Vector2(0.0, -1.0))
	if kind == "pendopo_ajisaka":
		return Vector2(0.84, -0.54) if side == "left" else (Vector2(-0.76, -0.65) if side == "right" else Vector2(0.45, -0.89))
	if kind == "pesisir_senja" or kind == "pesisir_siaga":
		return Vector2(0.82, -0.57) if side == "left" else (Vector2(-0.74, -0.67) if side == "right" else Vector2(0.42, -0.91))
	if kind == "solemn" or kind == "penobatan_renung" or kind == "pendopo_renung":
		return Vector2(0.65, -0.76) if side == "left" else (Vector2(-0.65, -0.76) if side == "right" else Vector2(0.18, -0.98))
	return Vector2(0.72, -0.69) if side == "left" else (Vector2(-0.62, -0.78) if side == "right" else Vector2(0.45, -0.89))

func _apply_atmosphere(kind: String, dur: float = 0.0) -> void:
	_cur_atmo = kind if ATMO_PRESETS.has(kind) else "warm"
	var p: Dictionary = ATMO_PRESETS[_cur_atmo]
	_sepia_active = (_cur_atmo == "sepia")
	_sepia_rect.color.a = 0.04 if _sepia_active else 0.0

	if _atmo_tw and _atmo_tw.is_valid():
		_atmo_tw.kill()
		_atmo_tw = null

	var use_grade := bool(p.get("stage_grade", false))
	var sg: Dictionary = p.get("sg_cfg", {})
	var tgt_center_fill := float(p.get("center_fill", 0.0))
	var tgt_ray_y_min := float(p.get("ray_y_min", 0.0))
	var tgt_glint_s := float(p.get("sea_glint_s", 0.0))

	if dur > 0.05 and _atmo_mat != null and _light_mat != null:
		var tw := create_tween().set_parallel(true)
		tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var g_raw: Variant = _atmo_mat.get_shader_parameter("grade_color")
		var h_raw: Variant = _atmo_mat.get_shader_parameter("haze_color")
		var r_raw: Variant = _light_mat.get_shader_parameter("ray_color")
		var hor_raw: Variant = _light_mat.get_shader_parameter("horizon_color")
		var gl_raw: Variant = _light_mat.get_shader_parameter("sea_glint_color")
		var g_col0: Color = g_raw if g_raw is Color else Color(0.06, 0.08, 0.07)
		var h_col0: Color = h_raw if h_raw is Color else Color(0.68, 0.75, 0.70)
		var r_col0: Color = r_raw if r_raw is Color else Color(1.0, 0.92, 0.72)
		var hor_col0: Color = hor_raw if hor_raw is Color else Color(1.0, 0.55, 0.24)
		var gl_col0: Color = gl_raw if gl_raw is Color else Color(1.0, 0.96, 0.80)
		var gl_col1: Color = p.get("sea_glint_col", Color(1.0, 0.96, 0.80))
		var g_a0_v: Variant = _atmo_mat.get_shader_parameter("grade_alpha")
		var cf0_v: Variant = _atmo_mat.get_shader_parameter("center_grade_fill")
		var hs0_v: Variant = _atmo_mat.get_shader_parameter("haze_strength")
		var ms0_v: Variant = _atmo_mat.get_shader_parameter("mist_strength")
		var rs0_v: Variant = _light_mat.get_shader_parameter("ray_strength")
		var hors0_v: Variant = _light_mat.get_shader_parameter("horizon_strength")
		var gls0_v: Variant = _light_mat.get_shader_parameter("sea_glint_strength")
		_light_mat.set_shader_parameter("ray_y_min", tgt_ray_y_min)
		if tgt_glint_s > 0.001:
			_light_mat.set_shader_parameter("sea_glint_center", p.get("sea_glint_cen", Vector2(0.56, 0.468)))
			_light_mat.set_shader_parameter("sea_glint_half", p.get("sea_glint_half", Vector2(0.19, 0.036)))
		tw.tween_method(func(v: float) -> void: _atmo_mat.set_shader_parameter("grade_alpha", v), float(g_a0_v) if g_a0_v != null else 0.0, float(p["grade_a"]), dur)
		tw.tween_method(func(v: float) -> void: _atmo_mat.set_shader_parameter("center_grade_fill", v), float(cf0_v) if cf0_v != null else 0.0, tgt_center_fill, dur)
		tw.tween_method(func(v: float) -> void: _atmo_mat.set_shader_parameter("haze_strength", v), float(hs0_v) if hs0_v != null else 0.0, float(p["haze_s"]), dur)
		tw.tween_method(func(v: float) -> void: _atmo_mat.set_shader_parameter("mist_strength", v), float(ms0_v) if ms0_v != null else 0.0, float(p["mist_s"]), dur)
		tw.tween_method(func(v: float) -> void: _atmo_mat.set_shader_parameter("grade_color", g_col0.lerp(p["grade_col"], v)), 0.0, 1.0, dur)
		tw.tween_method(func(v: float) -> void: _atmo_mat.set_shader_parameter("haze_color", h_col0.lerp(p["haze_col"], v)), 0.0, 1.0, dur)
		tw.tween_method(func(v: float) -> void: _light_mat.set_shader_parameter("ray_strength", v), float(rs0_v) if rs0_v != null else 0.0, float(p["ray_s"]), dur)
		tw.tween_method(func(v: float) -> void: _light_mat.set_shader_parameter("ray_color", r_col0.lerp(p["ray_col"], v)), 0.0, 1.0, dur)
		tw.tween_method(func(v: float) -> void: _light_mat.set_shader_parameter("horizon_strength", v), float(hors0_v) if hors0_v != null else 0.0, float(p["hor_s"]), dur)
		tw.tween_method(func(v: float) -> void: _light_mat.set_shader_parameter("horizon_color", hor_col0.lerp(p["hor_col"], v)), 0.0, 1.0, dur)
		tw.tween_method(func(v: float) -> void: _light_mat.set_shader_parameter("sea_glint_strength", v), float(gls0_v) if gls0_v != null else 0.0, tgt_glint_s, dur)
		tw.tween_method(func(v: float) -> void: _light_mat.set_shader_parameter("sea_glint_color", gl_col0.lerp(gl_col1, v)), 0.0, 1.0, dur)
		if use_grade and is_instance_valid(_stage_grade_rect) and _stage_grade_mat != null:
			_stage_grade_rect.visible = true
			var s_exp_v: Variant = _stage_grade_mat.get_shader_parameter("exposure")
			var s_con_v: Variant = _stage_grade_mat.get_shader_parameter("contrast")
			var s_hl_v: Variant = _stage_grade_mat.get_shader_parameter("highlight_roll")
			var s_sat_v: Variant = _stage_grade_mat.get_shader_parameter("saturation")
			var s_vig_v: Variant = _stage_grade_mat.get_shader_parameter("vignette_amt")
			var s_sh_v: Variant = _stage_grade_mat.get_shader_parameter("shadow_tint")
			var s_md_v: Variant = _stage_grade_mat.get_shader_parameter("mid_tint")
			var s_hi_v: Variant = _stage_grade_mat.get_shader_parameter("high_tint")
			var s_vc_v: Variant = _stage_grade_mat.get_shader_parameter("vignette_col")
			var s_exp0: float = float(s_exp_v) if s_exp_v != null else 1.0
			var s_con0: float = float(s_con_v) if s_con_v != null else 1.06
			var s_hl0: float = float(s_hl_v) if s_hl_v != null else 0.30
			var s_sat0: float = float(s_sat_v) if s_sat_v != null else 1.05
			var s_vig0: float = float(s_vig_v) if s_vig_v != null else 0.34
			var s_sh0: Color = s_sh_v if s_sh_v is Color else Color(0.92, 0.94, 1.04)
			var s_md0: Color = s_md_v if s_md_v is Color else Color(1.03, 0.99, 0.94)
			var s_hi0: Color = s_hi_v if s_hi_v is Color else Color(1.05, 0.96, 0.84)
			var s_vc0: Color = s_vc_v if s_vc_v is Color else Color(0.035, 0.024, 0.030)
			var s_sh1: Color = sg.get("shadow_tint", Color(0.92, 0.94, 1.04))
			var s_md1: Color = sg.get("mid_tint", Color(1.03, 0.99, 0.94))
			var s_hi1: Color = sg.get("high_tint", Color(1.05, 0.96, 0.84))
			var s_vc1: Color = sg.get("vignette_col", Color(0.035, 0.024, 0.030))
			tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("exposure", v), s_exp0, float(sg.get("exposure", 1.0)), dur)
			tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("contrast", v), s_con0, float(sg.get("contrast", 1.06)), dur)
			tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("highlight_roll", v), s_hl0, float(sg.get("highlight_roll", 0.30)), dur)
			tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("saturation", v), s_sat0, float(sg.get("saturation", 1.05)), dur)
			tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("vignette_amt", v), s_vig0, float(sg.get("vignette_amt", 0.34)), dur)
			tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("shadow_tint", s_sh0.lerp(s_sh1, v)), 0.0, 1.0, dur)
			tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("mid_tint", s_md0.lerp(s_md1, v)), 0.0, 1.0, dur)
			tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("high_tint", s_hi0.lerp(s_hi1, v)), 0.0, 1.0, dur)
			tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("vignette_col", s_vc0.lerp(s_vc1, v)), 0.0, 1.0, dur)
		_atmo_tw = tw
	else:
		if _atmo_mat:
			_atmo_mat.set_shader_parameter("grade_color", p["grade_col"])
			_atmo_mat.set_shader_parameter("grade_alpha", p["grade_a"])
			_atmo_mat.set_shader_parameter("center_grade_fill", tgt_center_fill)
			_atmo_mat.set_shader_parameter("haze_color", p["haze_col"])
			_atmo_mat.set_shader_parameter("haze_strength", p["haze_s"])
			_atmo_mat.set_shader_parameter("haze_top", p["haze_top"])
			_atmo_mat.set_shader_parameter("haze_bot", p["haze_bot"])
			_atmo_mat.set_shader_parameter("mist_color", p["mist_col"])
			_atmo_mat.set_shader_parameter("mist_strength", p["mist_s"])
			_atmo_mat.set_shader_parameter("mist_speed", p["mist_spd"])

		if _light_mat:
			_light_mat.set_shader_parameter("ray_color", p["ray_col"])
			_light_mat.set_shader_parameter("ray_strength", p["ray_s"])
			_light_mat.set_shader_parameter("ray_origin", p["ray_ori"])
			_light_mat.set_shader_parameter("ray_y_min", tgt_ray_y_min)
			_light_mat.set_shader_parameter("horizon_color", p["hor_col"])
			_light_mat.set_shader_parameter("horizon_strength", p["hor_s"])
			_light_mat.set_shader_parameter("horizon_center", p["hor_cen"])
			_light_mat.set_shader_parameter("horizon_scale", p["hor_sc"])
			_light_mat.set_shader_parameter("sea_glint_strength", tgt_glint_s)
			_light_mat.set_shader_parameter("sea_glint_color", p.get("sea_glint_col", Color(1.0, 0.96, 0.80)))
			if tgt_glint_s > 0.001:
				_light_mat.set_shader_parameter("sea_glint_center", p.get("sea_glint_cen", Vector2(0.56, 0.468)))
				_light_mat.set_shader_parameter("sea_glint_half", p.get("sea_glint_half", Vector2(0.19, 0.036)))
	if _light_mat:
		var ts: float = float(p.get("torch_s", 0.0))
		var tsec: float = float(p.get("torch_sec_s", 0.0))
		_base_torch_s = ts
		_base_torch_sec_s = tsec
		_light_mat.set_shader_parameter("torch_strength", ts)
		_light_mat.set_shader_parameter("torch_sec_strength", tsec)
		_light_mat.set_shader_parameter("torch_decay", float(p.get("torch_decay", 4.2)))
		_light_mat.set_shader_parameter("floor_glow_strength", float(p.get("floor_glow", 0.0)))
		var arch_s: float = float(p.get("arch_s", 0.0))
		_light_mat.set_shader_parameter("arch_glow_strength", arch_s)
		if arch_s > 0.001:
			_light_mat.set_shader_parameter("arch_glow_color", p.get("arch_col", Color(0.32, 0.46, 0.82)))
			_light_mat.set_shader_parameter("arch_glow_pos", p.get("arch_pos", Vector2(0.115, 0.34)))
			_light_mat.set_shader_parameter("arch_glow_scale", p.get("arch_sc", Vector2(1.4, 1.3)))
		if ts > 0.001 or tsec > 0.001:
			_light_mat.set_shader_parameter("torch_color", p["torch_col"])
			_light_mat.set_shader_parameter("torch_pos_a", p["torch_a"])
			_light_mat.set_shader_parameter("torch_pos_b", p["torch_b"])
		if tsec > 0.001:
			_light_mat.set_shader_parameter("torch_pos_c", p["torch_c"])
			_light_mat.set_shader_parameter("torch_pos_d", p["torch_d"])

	if is_instance_valid(_stage_grade_rect):
		_stage_grade_rect.visible = use_grade
		if use_grade and _stage_grade_mat != null and dur <= 0.05:
			_stage_grade_mat.set_shader_parameter("exposure", float(sg.get("exposure", 1.0)))
			_stage_grade_mat.set_shader_parameter("contrast", float(sg.get("contrast", 1.06)))
			_stage_grade_mat.set_shader_parameter("highlight_roll", float(sg.get("highlight_roll", 0.30)))
			_stage_grade_mat.set_shader_parameter("saturation", float(sg.get("saturation", 1.05)))
			_stage_grade_mat.set_shader_parameter("shadow_tint", sg.get("shadow_tint", Color(0.92, 0.94, 1.04)))
			_stage_grade_mat.set_shader_parameter("mid_tint", sg.get("mid_tint", Color(1.03, 0.99, 0.94)))
			_stage_grade_mat.set_shader_parameter("high_tint", sg.get("high_tint", Color(1.05, 0.96, 0.84)))
			_stage_grade_mat.set_shader_parameter("vignette_amt", float(sg.get("vignette_amt", 0.34)))
			_stage_grade_mat.set_shader_parameter("vignette_col", sg.get("vignette_col", Color(0.035, 0.024, 0.030)))
	if is_instance_valid(_vignette_rect):
		_vignette_rect.visible = not use_grade
		_vignette_rect.modulate.a = clampf(float(p["vig"]), 0.65, 1.3)

	for side in ["left", "right", "center"]:
		var cid: String = String(_slot_meta[side].get("id", ""))
		_apply_slot_grade(side, cid, p)

	if _particles and is_instance_valid(_particles):
		_particles.queue_free()
	_particles = UITheme.add_ambient_particles(
		_stage, p["part_col"], int(p["part_n"]), p["part_dir"],
		float(p["part_min"]), float(p["part_max"]), 20
	)
	if bool(p.get("part_add", false)):
		var pm := CanvasItemMaterial.new()
		pm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_particles.material = pm

func _apply_slot_grade(side: String, cid: String, p: Dictionary) -> void:
	var mat: ShaderMaterial = _slot_mats.get(side)
	if mat == null:
		return
	var slot_tint: Color = p["p_tint"]
	var slot_gs: float = float(p["p_gs"])
	var slot_pow: float = float(p["p_pow"])
	var slot_lift: float = float(p["p_lift"])
	var slot_rim_s: float = float(p["rim_s"])
	var slot_rim_wrap: float = float(p["rim_wrap"])
	var slot_dim := 0.74
	match _cur_atmo:
		"gerbang_senja":
			if side == "left":
				# Selaraskan kulit pucat Aji Saka ke kehangatan api tungku agar serasi dengan Pengawal Istana
				slot_tint = Color(1.00, 0.85, 0.72)
				slot_gs = 0.30
				slot_dim = 0.82
			elif side == "right":
				slot_tint = Color(0.98, 0.91, 0.85)
				slot_gs = 0.20
				slot_dim = 0.78
		"singgasana_cengkar":
			if side == "left":
				slot_tint = Color(1.00, 0.89, 0.78)
				slot_gs = 0.26
				slot_dim = 0.82
			elif cid == "dewata_cengkar":
				# Angkat wibawa hangat wajah pucat Prabu Dewata Cengkar agar menyatu dengan cahaya obor singgasana
				slot_tint = Color(1.00, 0.90, 0.80)
				slot_gs = 0.26
				slot_pow = 1.07
				slot_dim = 0.80
			elif cid == "pengawal_elit":
				slot_tint = Color(0.98, 0.92, 0.86)
				slot_gs = 0.18
				slot_dim = 0.80
			else:
				slot_dim = 0.80
		"penobatan_siang", "penobatan_renung":
			slot_dim = 0.84
		"pendopo_ajisaka":
			if cid == "aji_saka":
				# Selaraskan kulit gading & beskap dingin Aji Saka ke cahaya pagi hangat pendopo laut
				slot_tint = Color(1.00, 0.91, 0.80)
				slot_gs = 0.25
				slot_pow = 1.05
				slot_dim = 0.82
			elif cid == "sembada":
				# Jaga wajah & lipatan tunik marun Sembada tetap hangat jernih saat menyimak
				slot_tint = Color(1.04, 0.96, 0.87)
				slot_gs = 0.18
				slot_pow = 1.02
				slot_lift = 0.34
				slot_dim = 0.86
			elif cid == "dora":
				slot_tint = Color(0.99, 0.91, 0.82)
				slot_gs = 0.22
				slot_pow = 1.04
				slot_dim = 0.84
			else:
				slot_dim = 0.84
		"pendopo_renung":
			slot_dim = 0.80
			if cid == "aji_saka":
				slot_tint = Color(0.95, 0.91, 0.88)
				slot_gs = 0.24
				slot_pow = 1.06
			elif cid == "sembada":
				slot_tint = Color(0.98, 0.93, 0.90)
				slot_gs = 0.20
				slot_pow = 1.04
				slot_lift = 0.32
			elif cid == "patih_kamulan":
				slot_tint = Color(0.96, 0.94, 0.92)
				slot_gs = 0.20
				slot_pow = 1.03
		"majeti_siang":
			slot_dim = 0.83
			if cid == "dora":
				# Redam sedikit terang kulit bahu/wajah Dora & angkat lurik rompinya di depan karang kanan
				slot_tint = Color(0.97, 0.89, 0.80)
				slot_gs = 0.25
				slot_pow = 1.05
				slot_lift = 0.34
			elif cid == "sembada":
				slot_tint = Color(1.03, 0.95, 0.86)
				slot_gs = 0.19
				slot_pow = 1.02
				slot_lift = 0.31
			elif cid == "aji_saka":
				# Harmonisasi kulit gading Aji Saka pada Chapter 6B (Reuni 3 Sahabat)
				slot_tint = Color(1.01, 0.93, 0.83)
				slot_gs = 0.23
				slot_pow = 1.04
				slot_lift = 0.29
		"majeti_teduh":
			slot_dim = 0.80
			if cid == "dora":
				slot_tint = Color(0.90, 0.92, 0.95)
				slot_gs = 0.27
				slot_pow = 1.06
				slot_lift = 0.34
			elif cid == "sembada":
				slot_tint = Color(0.94, 0.95, 0.97)
				slot_gs = 0.23
				slot_pow = 1.04
				slot_lift = 0.32
		"majeti_senja":
			slot_dim = 0.81
			if cid == "dora":
				slot_tint = Color(0.97, 0.80, 0.71)
				slot_gs = 0.28
				slot_pow = 1.07
				slot_lift = 0.34
			elif cid == "sembada":
				slot_tint = Color(1.02, 0.86, 0.76)
				slot_gs = 0.24
				slot_pow = 1.05
				slot_lift = 0.32
		"majeti_duel_senja":
			slot_dim = 0.82
			if cid == "sembada":
				# Angkat tunik marun & jaga wajah Sembada seimbang terhadap Dora di depan beringin kiri
				slot_tint = Color(1.03, 0.90, 0.80)
				slot_gs = 0.21
				slot_pow = 1.03
				slot_lift = 0.34
				slot_rim_s = 0.58
			elif cid == "dora":
				# Redam sedikit terang bahu/wajah Dora agar menyatu dengan tebing kanan & seimbang dengan Sembada
				slot_tint = Color(0.94, 0.82, 0.73)
				slot_gs = 0.27
				slot_pow = 1.06
				slot_lift = 0.29
				slot_rim_s = 0.50
		"majeti_kenangan":
			slot_dim = 0.82
			if cid == "aji_saka":
				slot_tint = Color(1.02, 0.94, 0.82)
				slot_gs = 0.22
				slot_pow = 1.04
				slot_lift = 0.30
			elif cid == "dora":
				slot_tint = Color(0.98, 0.90, 0.78)
				slot_gs = 0.24
				slot_pow = 1.05
				slot_lift = 0.32
			elif cid == "sembada":
				slot_tint = Color(1.03, 0.95, 0.84)
				slot_gs = 0.19
				slot_pow = 1.02
				slot_lift = 0.32
		"pesisir_senja", "pesisir_siaga":
			var siaga := (_cur_atmo == "pesisir_siaga")
			slot_dim = 0.84
			if cid == "sembada":
				# Hangatkan kulit & jaga lipatan tunik marun Sembada hidup selaras pasir keemasan
				slot_tint = Color(1.02, 0.92, 0.81) if siaga else Color(1.04, 0.95, 0.85)
				slot_gs = 0.22 if siaga else 0.20
				slot_pow = 1.04 if siaga else 1.03
				slot_lift = 0.32 if siaga else 0.31
			elif cid == "penyamun":
				# Angkat ponco arang gelap Penyamun agar terpisah tegas dari batu air terjun belakang
				slot_tint = Color(1.02, 0.93, 0.84) if siaga else Color(1.03, 0.95, 0.86)
				slot_gs = 0.18 if siaga else 0.17
				slot_pow = 1.02 if siaga else 1.01
				slot_lift = 0.35 if siaga else 0.34
				slot_rim_s = 0.58 if siaga else 0.50
				slot_rim_wrap = 0.11 if siaga else 0.10
			elif cid == "aji_saka":
				# Penyesuaian warna potret Aji Saka pada pencahayaan pesisir hangat
				slot_tint = Color(1.00, 0.91, 0.80)
				slot_gs = 0.24
				slot_pow = 1.04
				slot_lift = 0.30
	mat.set_shader_parameter("grade_tint", slot_tint)
	mat.set_shader_parameter("grade_strength", slot_gs)
	mat.set_shader_parameter("listener_dim", slot_dim)
	mat.set_shader_parameter("shadow_tint", p["p_sh"])
	mat.set_shader_parameter("shadow_lift", slot_lift)
	mat.set_shader_parameter("contrast_pow", slot_pow)
	mat.set_shader_parameter("rim_color", p["rim_col"])
	mat.set_shader_parameter("rim_strength", slot_rim_s)
	mat.set_shader_parameter("rim_wrap", slot_rim_wrap)
	mat.set_shader_parameter("rim_dir", _rim_dir_for(_cur_atmo, side))
	mat.set_shader_parameter("sepia_amount", p["sepia"])
	mat.set_shader_parameter("bounce_color", p.get("bounce_col", Color(0.95, 0.56, 0.24)))
	mat.set_shader_parameter("bounce_strength", float(p.get("bounce_s", 0.0)))

func _clear_ghosts() -> void:
	for g in _ghost_nodes:
		if is_instance_valid(g):
			g.queue_free()
	_ghost_nodes.clear()

func _spawn_echo_ghosts() -> void:
	_clear_ghosts()
	for pair in [["dora", 130.0, Vector2(0.75, -0.66)], ["sembada", 860.0, Vector2(-0.75, -0.66)]]:
		var p := CharacterDB.get_portrait_path(pair[0], "talk", false)
		if p.is_empty():
			continue
		var tex: Texture2D = load(p)
		var tr := TextureRect.new()
		tr.texture = tex
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		var h := 580.0
		var w := tex.get_size().x * (h / tex.get_size().y)
		tr.size = Vector2(w, h)
		tr.position = Vector2(float(pair[1]), 110.0)
		tr.modulate = Color(1.0, 0.96, 0.84, 0.0)
		tr.z_index = 8
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var gmat := ShaderMaterial.new()
		gmat.shader = PORTRAIT_GRADE_SHADER
		gmat.set_shader_parameter("ghost_amount", 0.72)
		gmat.set_shader_parameter("rim_color", Color(1.0, 0.90, 0.58))
		gmat.set_shader_parameter("rim_strength", 0.58)
		gmat.set_shader_parameter("rim_dir", pair[2])
		gmat.set_shader_parameter("bottom_fade", 0.16)
		tr.material = gmat
		_stage.add_child(tr)
		_ghost_nodes.append(tr)
		create_tween().tween_property(tr, "modulate:a", 0.48, 0.9)

func _update_portraits(line: Dictionary) -> void:
	var appeared := {}
	if line.has("chars"):
		var wanted := {}
		for c in line["chars"]:
			wanted[String(c.get("side", "left"))] = c
		for side in ["left", "right", "center"]:
			var tr: TextureRect = _char_slots[side]
			if not wanted.has(side):
				if tr.visible:
					var old_out: Tween = _slot_tweens.get(side)
					if old_out and old_out.is_valid():
						old_out.kill()
					var to := create_tween()
					to.tween_property(tr, "modulate:a", 0.0, 0.22)
					to.tween_callback(tr.hide)
					_slot_tweens[side] = to
				_slot_meta[side]["id"] = ""
			else:
				var info: Dictionary = wanted[side]
				var cid := String(info.get("id", ""))
				var expr := String(info.get("expr", "talk"))
				var tex_path := CharacterDB.get_portrait_path(cid, expr, false)
				if tex_path.is_empty():
					tr.visible = false
					continue
				var tex: Texture2D = load(tex_path)
				var changed_char: bool = _slot_meta[side]["id"] != cid
				_slot_meta[side]["id"] = cid
				_slot_meta[side]["expr"] = expr
				if changed_char:
					_apply_slot_grade(side, cid, ATMO_PRESETS[_cur_atmo])
				var layout: Dictionary = PORTRAIT_LAYOUT.get(cid, DEFAULT_PORTRAIT_LAYOUT)
				var ph := float(layout.get("h", 680.0))
				var pw := tex.get_size().x * (ph / tex.get_size().y)
				tr.texture = tex
				tr.size = Vector2(pw, ph)
				tr.pivot_offset = Vector2(pw * 0.5, ph)
				var base_y := float(layout.get("y", 118.0))
				_slot_meta[side]["base_y"] = base_y
				var x_pos := 32.0
				if side == "right":
					x_pos = 1280.0 - pw - 36.0
				elif side == "center":
					x_pos = (1280.0 - pw) * 0.5
				tr.position = Vector2(x_pos, base_y)
				if bool(_data.get("portrait_breath", false)):
					_ensure_portrait_breath(side, tr)
				var was_visible := tr.visible
				if not was_visible or changed_char or tr.modulate.a < 0.99:
					var old_in: Tween = _slot_tweens.get(side)
					if old_in and old_in.is_valid():
						old_in.kill()
					tr.visible = true
					if changed_char or not was_visible:
						tr.modulate = Color(1.0, 1.0, 1.0, 0.0)
					appeared[side] = true
					var ti := create_tween()
					ti.tween_property(tr, "modulate:a", 1.0, 0.28)
					_slot_tweens[side] = ti

	var spk_id := String(line.get("speaker", ""))
	_active_speaker_side = ""
	_active_tex_closed = null
	_active_tex_open = null
	_last_mouth_open = false
	for side in ["left", "right", "center"]:
		var tr: TextureRect = _char_slots[side]
		if not tr.visible:
			continue
		var cid: String = _slot_meta[side]["id"]
		var is_spk := (not spk_id.is_empty()) and (cid == spk_id)
		if is_spk:
			_active_speaker_side = side
			var expr_s: String = _slot_meta[side]["expr"]
			var p_closed := CharacterDB.get_portrait_path(cid, expr_s, false)
			var p_open := CharacterDB.get_portrait_path(cid, expr_s, true)
			_active_tex_closed = load(p_closed) if not p_closed.is_empty() else null
			_active_tex_open = load(p_open) if not p_open.is_empty() else _active_tex_closed
		var target_focus := 1.0 if (is_spk or spk_id.is_empty()) else 0.0
		var prev_focus: float = float(_slot_meta[side].get("focus", 1.0))
		_slot_meta[side]["focus"] = target_focus
		var mat: ShaderMaterial = _slot_mats.get(side)
		if mat:
			if appeared.has(side) or absf(prev_focus - target_focus) < 0.01:
				mat.set_shader_parameter("focus_weight", target_focus)
			else:
				var ftw := create_tween()
				ftw.tween_method(func(v: float) -> void: mat.set_shader_parameter("focus_weight", v), prev_focus, target_focus, 0.18)
		var base_y: float = float(_slot_meta[side]["base_y"])
		var target_y := base_y if (is_spk or spk_id.is_empty()) else base_y + 14.0
		var tw := create_tween()
		tw.tween_property(tr, "position:y", target_y, 0.18)
		tr.z_index = 14 if (is_spk or spk_id.is_empty()) else 10

func _set_all_slots_sepia(val: float) -> void:
	for side in _slot_mats:
		var m: ShaderMaterial = _slot_mats[side]
		if m:
			m.set_shader_parameter("sepia_amount", val)

func _run_effect(eff: String) -> void:
	match eff:
		"shake":
			var tw := create_tween()
			for i in 6:
				tw.tween_property(_stage, "position", Vector2(randf_range(-10, 10), randf_range(-6, 6)), 0.04)
			tw.tween_property(_stage, "position", Vector2.ZERO, 0.05)
			if (_cur_atmo == "gerbang_senja" or _cur_atmo == "singgasana_cengkar") and _light_mat != null:
				_light_mat.set_shader_parameter("torch_strength", _base_torch_s + 0.16)
				_light_mat.set_shader_parameter("torch_sec_strength", _base_torch_sec_s + 0.18)
				var ttw := create_tween().set_parallel(true)
				ttw.tween_method(func(v: float) -> void: _light_mat.set_shader_parameter("torch_strength", v), _base_torch_s + 0.16, _base_torch_s, 0.42)
				ttw.tween_method(func(v: float) -> void: _light_mat.set_shader_parameter("torch_sec_strength", v), _base_torch_sec_s + 0.18, _base_torch_sec_s, 0.42)
		"flash":
			_stage_flash_rect.color = Color(1.0, 0.96, 0.85, 0.72)
			create_tween().tween_property(_stage_flash_rect, "color:a", 0.0, 0.45)
		"fade_black":
			_flash_rect.color = Color(0.03, 0.025, 0.02, 0.95)
			create_tween().tween_property(_flash_rect, "color:a", 0.0, 0.85)
		"zoom_in":
			if _cam_tw and _cam_tw.is_valid():
				_cam_tw.kill()
			_cam_tw = create_tween()
			_cam_tw.tween_property(_stage, "scale", Vector2(1.08, 1.08), 0.7).set_trans(Tween.TRANS_SINE)
		"zoom_reset":
			if _cam_tw and _cam_tw.is_valid():
				_cam_tw.kill()
			_cam_tw = create_tween()
			_cam_tw.tween_property(_stage, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)
		"sepia_on":
			var cur_s := 0.42 if _sepia_active else 0.0
			_sepia_active = true
			create_tween().tween_property(_sepia_rect, "color:a", 0.05, 0.6)
			create_tween().tween_method(_set_all_slots_sepia, cur_s, 0.42, 0.6)
		"sepia_off":
			var cur_s := 0.42 if _sepia_active else 0.0
			_sepia_active = false
			create_tween().tween_property(_sepia_rect, "color:a", 0.0, 0.6)
			create_tween().tween_method(_set_all_slots_sepia, cur_s, 0.0, 0.6)
		"echo_ghosts":
			_spawn_echo_ghosts()
		"clear_ghosts":
			_clear_ghosts()
		"clear_insert":
			_clear_memory_insert()

func _ensure_portrait_breath(side: String, tr: TextureRect) -> void:
	if _breath_tweens.has(side):
		var old_bt: Tween = _breath_tweens[side]
		if old_bt != null and old_bt.is_valid():
			return
	var dur := 2.35 if side == "left" else 2.05
	var delay := 0.0 if side == "left" else 0.90
	var tw := create_tween().set_loops()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(tr, "scale", Vector2(1.002, 1.007), dur)
	tw.tween_property(tr, "scale", Vector2.ONE, dur)
	_breath_tweens[side] = tw

func _apply_camera(preset: String, dur: float = 0.85) -> void:
	var t_scale := Vector2.ONE
	var t_pos := Vector2.ZERO
	match preset:
		"two_shot":
			t_scale = Vector2(1.032, 1.032)
			t_pos = Vector2(0.0, -6.0)
		"focus_left":
			t_scale = Vector2(1.056, 1.056)
			t_pos = Vector2(26.0, -8.0)
		"focus_right":
			t_scale = Vector2(1.056, 1.056)
			t_pos = Vector2(-26.0, -8.0)
		"close_tension":
			t_scale = Vector2(1.078, 1.078)
			t_pos = Vector2(0.0, -12.0)
		_:
			t_scale = Vector2.ONE
			t_pos = Vector2.ZERO
	if _cam_tw and _cam_tw.is_valid():
		_cam_tw.kill()
	_cam_tw = create_tween().set_parallel(true)
	_cam_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tw.tween_property(_stage, "scale", t_scale, dur)
	_cam_tw.tween_property(_stage, "position", t_pos, dur)

const PATH_MEMORY_BACKDROP := "res://assets/cinematics/prolog/banyan_sunset.png"

func _show_memory_insert(img_path: String, _caption: String = "") -> void:
	if not ResourceLoader.exists(img_path):
		return
	_clear_memory_insert(true)
	var tex: Texture2D = load(img_path)
	if tex == null:
		return

	var root_in := Control.new()
	root_in.name = "MemoryCutaway"
	root_in.size = Vector2(1280, 720)
	root_in.clip_contents = true
	root_in.modulate.a = 0.0
	root_in.z_index = 36
	root_in.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 1. Dasar gelap hangat agar tidak pernah bocor tepi pantai terang saat parallax
	var base := ColorRect.new()
	base.color = Color(0.055, 0.032, 0.02, 1.0)
	base.size = Vector2(1280, 720)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_in.add_child(base)

	# 2. Latar kilas balik beringin senja Pulau Majeti (harmoni penuh dengan bayangan emas di tangan)
	var bg_tex: Texture2D = load(PATH_MEMORY_BACKDROP) if ResourceLoader.exists(PATH_MEMORY_BACKDROP) else null
	var bg_pic: TextureRect = null
	if bg_tex != null:
		bg_pic = TextureRect.new()
		bg_pic.texture = bg_tex
		bg_pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		bg_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_pic.size = Vector2(1280, 720)
		bg_pic.pivot_offset = Vector2(640, 320)
		bg_pic.scale = Vector2(1.04, 1.04)
		bg_pic.modulate = Color(0.76, 0.65, 0.54, 1.0)
		bg_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bmat := ShaderMaterial.new()
		bmat.shader = PORTRAIT_GRADE_SHADER
		bmat.set_shader_parameter("sepia_amount", 0.28)
		bmat.set_shader_parameter("grade_tint", Color(1.0, 0.84, 0.62))
		bmat.set_shader_parameter("grade_strength", 0.30)
		bmat.set_shader_parameter("contrast_pow", 1.08)
		bg_pic.material = bmat
		root_in.add_child(bg_pic)

	# 3. Pendar hangat halus di belakang keris agar ukiran emas terpisah anggun dari latar
	if _insert_bg_tex == null:
		var grad := Gradient.new()
		grad.colors = PackedColorArray([Color(1.0, 0.78, 0.42, 0.34), Color(0.62, 0.36, 0.16, 0.14), Color(0.08, 0.04, 0.02, 0.0)])
		grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		_insert_bg_tex = GradientTexture2D.new()
		_insert_bg_tex.width = 256
		_insert_bg_tex.height = 144
		_insert_bg_tex.fill = GradientTexture2D.FILL_RADIAL
		_insert_bg_tex.fill_from = Vector2(0.50, 0.42)
		_insert_bg_tex.fill_to = Vector2(0.50, 0.96)
		_insert_bg_tex.gradient = grad

	var halo := TextureRect.new()
	halo.texture = _insert_bg_tex
	halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	halo.stretch_mode = TextureRect.STRETCH_SCALE
	halo.size = Vector2(1280, 720)
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_in.add_child(halo)

	# 4. Ilustrasi utama (tangan & keris) terangkat pas di jendela sinematik di atas kotak dialog
	var pic := TextureRect.new()
	pic.texture = tex
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.position = Vector2(0, -104)
	pic.size = Vector2(1280, 720)
	pic.pivot_offset = Vector2(640, 360)
	pic.scale = Vector2(1.00, 1.00)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pmat := ShaderMaterial.new()
	pmat.shader = PORTRAIT_GRADE_SHADER
	pmat.set_shader_parameter("sepia_amount", 0.14)
	pmat.set_shader_parameter("grade_tint", Color(1.0, 0.92, 0.76))
	pmat.set_shader_parameter("grade_strength", 0.10)
	pmat.set_shader_parameter("contrast_pow", 1.05)
	pic.material = pmat
	root_in.add_child(pic)

	# 5. Debu emas tipis mengambang perlahan (atmosfer ingatan sinematik)
	var motes := CPUParticles2D.new()
	motes.texture = UITheme.get_orb_texture()
	motes.color = Color(1.0, 0.86, 0.52, 0.72)
	motes.position = Vector2(640, 290)
	motes.amount = 14
	motes.lifetime = 6.5
	motes.preprocess = 5.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(560, 220)
	motes.direction = Vector2(0.14, -1.0).normalized()
	motes.spread = 38.0
	motes.initial_velocity_min = 8.0
	motes.initial_velocity_max = 18.0
	motes.gravity = Vector2.ZERO
	motes.scale_amount_min = 0.22
	motes.scale_amount_max = 0.48
	var mg := Gradient.new()
	mg.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.65), Color(1, 1, 1, 0.65), Color(1, 1, 1, 0)])
	mg.offsets = PackedFloat32Array([0.0, 0.25, 0.78, 1.0])
	motes.color_ramp = mg
	var mmat := CanvasItemMaterial.new()
	mmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	motes.material = mmat
	root_in.add_child(motes)

	# 6. Vignette tepi hangat + gradasi bawah halus di balik kotak dialog
	UITheme.add_vignette(root_in, 0.52, 4, Color(0.05, 0.025, 0.015))
	var bot_grad := Gradient.new()
	bot_grad.colors = PackedColorArray([
		Color(0.04, 0.022, 0.014, 0.0),
		Color(0.04, 0.022, 0.014, 0.58),
		Color(0.035, 0.020, 0.013, 0.95),
		Color(0.030, 0.017, 0.011, 0.98),
	])
	bot_grad.offsets = PackedFloat32Array([0.0, 0.36, 0.62, 1.0])
	var bot_tex := GradientTexture2D.new()
	bot_tex.width = 4
	bot_tex.height = 128
	bot_tex.fill = GradientTexture2D.FILL_LINEAR
	bot_tex.fill_from = Vector2(0.5, 0.0)
	bot_tex.fill_to = Vector2(0.5, 1.0)
	bot_tex.gradient = bot_grad
	var bot_fade := TextureRect.new()
	bot_fade.texture = bot_tex
	bot_fade.position = Vector2(0, 440)
	bot_fade.size = Vector2(1280, 280)
	bot_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bot_fade.stretch_mode = TextureRect.STRETCH_SCALE
	bot_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_in.add_child(bot_fade)

	# 7. Pita letterbox tipis di tepi atas (bingkai ikon HUD tanpa teks caption tambahan)
	var top_bar := ColorRect.new()
	top_bar.color = Color(0.035, 0.020, 0.014, 0.72)
	top_bar.position = Vector2.ZERO
	top_bar.size = Vector2(1280, 60)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_in.add_child(top_bar)

	var hairline := ColorRect.new()
	hairline.color = Color(0.90, 0.72, 0.36, 0.34)
	hairline.position = Vector2(0, 60)
	hairline.size = Vector2(1280, 1)
	hairline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_in.add_child(hairline)

	add_child(root_in)
	_insert_root = root_in
	_insert_tw = create_tween().set_parallel(true)
	_insert_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_insert_tw.tween_property(root_in, "modulate:a", 1.0, 0.62)
	_insert_tw.tween_property(pic, "scale", Vector2(1.045, 1.045), 9.5)
	if bg_pic != null:
		_insert_tw.tween_property(bg_pic, "scale", Vector2(1.08, 1.08), 9.5)

func _clear_memory_insert(immediate: bool = false) -> void:
	if _insert_tw and _insert_tw.is_valid():
		_insert_tw.kill()
		_insert_tw = null
	if _insert_root == null or not is_instance_valid(_insert_root):
		_insert_root = null
		return
	var node := _insert_root
	_insert_root = null
	if immediate:
		node.queue_free()
		return
	var tw := create_tween()
	tw.tween_property(node, "modulate:a", 0.0, 0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(node.queue_free)

func _uses_black_narrator() -> bool:
	return String(_data.get("narrator_mode", "card")) == "black_screen"

func _set_black_narrator_active(active: bool, immediate: bool = false) -> void:
	var was_active := _in_black_narrator
	_in_black_narrator = active
	if _black_tw and _black_tw.is_valid():
		_black_tw.kill()
	if _black_content_tw and _black_content_tw.is_valid():
		_black_content_tw.kill()
	if active:
		_loc_panel.visible = false
		_black_root.visible = true
		_black_content.visible = not _ui_hidden
		if immediate or was_active:
			_black_bg.modulate.a = 1.0
		else:
			_black_bg.modulate.a = 0.0
			_black_tw = create_tween()
			_black_tw.tween_property(_black_bg, "modulate:a", 1.0, 0.40).set_trans(Tween.TRANS_SINE)
		if immediate or not was_active:
			_black_content.modulate.a = 0.0
			_black_content_tw = create_tween()
			if not immediate and not was_active:
				_black_content_tw.tween_interval(0.18)
			_black_content_tw.tween_property(_black_content, "modulate:a", 1.0, 0.34).set_trans(Tween.TRANS_SINE)
		else:
			_black_content.modulate.a = 1.0
	else:
		_loc_panel.visible = not _ui_hidden
		if was_active and not immediate:
			_loc_panel.modulate.a = 0.0
			create_tween().tween_property(_loc_panel, "modulate:a", 1.0, 0.50).set_trans(Tween.TRANS_SINE)
			_black_root.visible = true
			_black_content_tw = create_tween()
			_black_content_tw.tween_property(_black_content, "modulate:a", 0.0, 0.16).set_trans(Tween.TRANS_SINE)
			_black_tw = create_tween()
			_black_tw.tween_interval(0.10)
			_black_tw.tween_property(_black_bg, "modulate:a", 0.0, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_black_tw.tween_callback(_black_root.hide)
		else:
			_black_bg.modulate.a = 0.0
			_black_content.modulate.a = 0.0
			_black_root.visible = false

func _show_line() -> void:
	_token += 1
	var line: Dictionary = _lines[_idx]
	if line.has("bg_fade") and line["bg_fade"] is Dictionary:
		var bf: Dictionary = line["bg_fade"]
		_cur_bg_id = String(bf.get("bg", _cur_bg_id))
		_crossfade_background(_cur_bg_id, float(bf.get("dur", 1.6)))
	elif line.has("bg"):
		_cur_bg_id = String(line["bg"])
		_set_background(_cur_bg_id, true)
	if line.has("location"):
		_loc_lbl.text = "  ✦  %s  " % String(line["location"]).to_upper()
	if line.has("atmosphere"):
		var next_atmo := _resolve_atmosphere_kind(String(line["atmosphere"]))
		var atmo_dur := float(line.get("atmosphere_dur", 0.0))
		if atmo_dur <= 0.0 and ((_cur_atmo == "pendopo_ajisaka" and next_atmo == "pendopo_renung") or (_cur_atmo == "pendopo_renung" and next_atmo == "pendopo_ajisaka")):
			atmo_dur = 0.90
		_apply_atmosphere(next_atmo, atmo_dur)
	elif _cur_bg_id == "pulau_persinggahan" and _cur_atmo == "pesisir_senja" and String(line.get("effect", "")) == "shake":
		var has_angry := false
		for ch in line.get("chars", []):
			if ch is Dictionary and String(ch.get("expr", "")) == "angry":
				has_angry = true
				break
		if has_angry:
			_apply_atmosphere("pesisir_siaga", 0.85)
	if line.has("cam"):
		_apply_camera(String(line["cam"]), float(line.get("cam_dur", 0.85)))
	if line.has("insert"):
		var ins: Variant = line["insert"]
		if ins is Dictionary:
			_show_memory_insert(String(ins.get("path", "")), String(ins.get("caption", "")))
		elif String(ins).is_empty():
			_clear_memory_insert()
		else:
			_show_memory_insert(String(ins))
	var am := get_node_or_null("/root/AudioManager")
	_has_line_vo = false
	if am:
		if am.has_method("stop_vo"):
			am.stop_vo()
		if line.has("bgm"):
			am.play_bgm(String(line["bgm"]))
		if line.has("ambient"):
			am.play_ambient(String(line["ambient"]))
		if line.has("sfx"):
			am.play_sfx(String(line["sfx"]))
		if line.has("vo") and am.has_method("play_vo"):
			_has_line_vo = am.play_vo(String(line["vo"]), get_instance_id())
		_prepare_next_vo(_idx)
	if line.has("effect"):
		var eff_name := String(line["effect"])
		if not (eff_name == "zoom_in" and line.has("cam_zoom")):
			_run_effect(eff_name)
	if line.has("cam_zoom"):
		var cz := clampf(float(line["cam_zoom"]), 1.0, 1.18)
		if _cam_tw and _cam_tw.is_valid():
			_cam_tw.kill()
		_cam_tw = create_tween().set_parallel(true)
		_cam_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_cam_tw.tween_property(_stage, "scale", Vector2(cz, cz), float(line.get("cam_dur", 0.65)))
		_cam_tw.tween_property(_stage, "position", Vector2.ZERO, float(line.get("cam_dur", 0.65)))

	_update_portraits(line)

	var who := String(line.get("who", ""))
	var is_narrator := who.is_empty() or who.to_upper() == "NARATOR"
	var use_black := is_narrator and _uses_black_narrator()
	var text := String(line.get("text", ""))
	var stage_dir := String(line.get("stage", ""))
	var bb := "[vo]%s[/vo]" % text.replace("[", "[lb]")
	_stage_note.set_note("" if is_narrator else stage_dir)

	if use_black:
		var was_black := _in_black_narrator
		_char_box_root.visible = false
		_narrator_root.visible = false
		_set_black_narrator_active(true, _idx == 0 and not was_black)
		_black_lbl.text = bb
		_black_lbl.visible_ratio = 1.0
	elif is_narrator:
		_set_black_narrator_active(false, _idx == 0)
		_char_box_root.visible = false
		_narrator_root.visible = not _ui_hidden
		_narrator_lbl.text = bb
		_narrator_lbl.visible_ratio = 1.0
	else:
		var came_from_black := _in_black_narrator
		_set_black_narrator_active(false, _idx == 0 and not came_from_black)
		_narrator_root.visible = false
		_char_box_root.visible = not _ui_hidden
		if came_from_black and _char_box_root.visible:
			_char_box_root.modulate.a = 0.0
			create_tween().tween_property(_char_box_root, "modulate:a", 1.0, 0.42).set_trans(Tween.TRANS_SINE)
		else:
			_char_box_root.modulate.a = 1.0
		_name_lbl.text = who.to_upper()
		_name_lbl.add_theme_font_size_override("font_size", 17 if who.length() > 14 else 22)
		_text_lbl.text = bb
		_text_lbl.visible_ratio = 1.0

	if _type_tw and _type_tw.is_running():
		_type_tw.kill()

	var vo_key := String(line.get("vo", "")).strip_edges()
	_line_sync = _vo_sync_cache.get(vo_key, {}) if _has_line_vo and not vo_key.is_empty() else {}
	_last_sync_ref = _line_sync
	var init_cues: Variant = _line_sync.get("cues")
	_cached_cues = init_cues as Array if init_cues is Array else []
	_cached_cues_size = _cached_cues.size()
	_cue_idx = 1
	_line_text_len = text.length()
	_line_elapsed = 0.0
	_reveal_fx.cursor = 0.0

	var spd: float = float(_sm.settings.get("text_speed", 1.0)) if _sm else 1.0
	_line_reveal_dur = maxf(0.28, (_line_text_len * 0.022) / maxf(0.4, spd))
	var vo_dur := _get_active_vo_duration()
	if not _line_sync.is_empty() and _line_sync.has("cues"):
		var cues: Array = _line_sync["cues"]
		if not cues.is_empty():
			var cue_end := float(cues[cues.size() - 1][0]) + 0.14
			_line_reveal_dur = minf(cue_end, maxf(0.30, vo_dur - 0.04)) if vo_dur > 0.0 else cue_end
	elif vo_dur > 0.0:
		_line_reveal_dur = maxf(0.35, vo_dur - 0.14)

	_typing = true
	_talk_t = 0.0
	_type_sfx_t = 0.0
	_last_mouth_open = false
	set_process(true)

func _ensure_vo_sync_loaded() -> void:
	if _vo_sync_loaded:
		return
	_vo_sync_loaded = true
	if not FileAccess.file_exists(VO_SYNC_PATH):
		return
	var raw := FileAccess.get_file_as_string(VO_SYNC_PATH)
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		_vo_sync_cache = parsed

var _vo_player: AudioStreamPlayer = null
var _last_sync_ref: Dictionary = {}
var _cue_idx: int = 1
var _cached_cues: Array = []
var _cached_cues_size: int = 0

func _get_vo_player() -> AudioStreamPlayer:
	if is_instance_valid(_vo_player):
		return _vo_player
	if _am == null or not is_instance_valid(_am):
		return null
	var vp: Variant = _am.get("_vo_player")
	_vo_player = vp as AudioStreamPlayer if vp is AudioStreamPlayer else null
	return _vo_player

func _is_vo_speaking() -> bool:
	return _has_line_vo and _am != null and _am.has_method("is_vo_playing") and bool(_am.is_vo_playing())

func _get_active_vo_duration() -> float:
	if not _has_line_vo:
		return 0.0
	var vp := _get_vo_player()
	if vp != null and vp.stream != null:
		return maxf(0.0, vp.stream.get_length())
	return 0.0

func _eval_vo_cursor(t: float) -> float:
	if not is_same(_line_sync, _last_sync_ref):
		_last_sync_ref = _line_sync
		_cached_cues = _line_sync.get("cues", []) as Array if _line_sync.get("cues") is Array else []
		_cached_cues_size = _cached_cues.size()
		_cue_idx = 1
	elif _cached_cues_size == 0 and _line_sync.has("cues"):
		var raw_cues: Variant = _line_sync.get("cues")
		if raw_cues is Array and not raw_cues.is_empty():
			_cached_cues = raw_cues
			_cached_cues_size = _cached_cues.size()
			_cue_idx = 1
	var cues := _cached_cues
	var n := _cached_cues_size
	if n == 0:
		return float(_line_text_len) + _reveal_fx.fade_chars
	if t <= float(cues[0][0]):
		_cue_idx = 1
		return float(cues[0][1])
	var last_t := float(cues[n - 1][0])
	if t > last_t:
		_cue_idx = maxi(1, n - 1)
		var tail_u := clampf((t - last_t) / 0.14, 0.0, 1.0)
		return float(_line_text_len) + tail_u * _reveal_fx.fade_chars
	var idx := clampi(_cue_idx, 1, maxi(1, n - 1))
	while idx > 1 and t < float(cues[idx - 1][0]):
		idx -= 1
	while idx < n - 1 and t > float(cues[idx][0]):
		idx += 1
	_cue_idx = idx
	var t0 := float(cues[idx - 1][0])
	var t1 := float(cues[idx][0])
	var c0 := float(cues[idx - 1][1])
	var c1 := float(cues[idx][1])
	var u := clampf((t - t0) / maxf(0.001, t1 - t0), 0.0, 1.0)
	return lerpf(c0, c1, u)

func _eval_vo_mouth(t: float) -> bool:
	var mouth_bits := String(_line_sync.get("mouth", ""))
	if mouth_bits.is_empty():
		var phase := fmod(t, 0.56)
		return (phase < 0.11) or (phase >= 0.20 and phase < 0.32) or (phase >= 0.40 and phase < 0.50)
	var step: float = float(_line_sync.get("step", 0.04))
	var idx := int(floor(t / maxf(0.01, step)))
	if idx < 0 or idx >= mouth_bits.length():
		return false
	return mouth_bits.unicode_at(idx) == 49

func _complete_typing() -> void:
	_typing = false
	_reveal_fx.cursor = 99999.0
	if not _is_vo_speaking():
		set_process(false)
		_reset_speaker_mouth()
	var cur_line: Dictionary = _lines[_idx]
	if cur_line.has("choices") and cur_line["choices"] is Array and not cur_line["choices"].is_empty():
		_show_choices(cur_line["choices"])
	elif _auto:
		_auto_next(_token)

func _reset_speaker_mouth() -> void:
	_last_mouth_open = false
	if _active_speaker_side.is_empty() or _active_tex_closed == null:
		return
	var tr: TextureRect = _char_slots[_active_speaker_side]
	if tr.texture != _active_tex_closed:
		tr.texture = _active_tex_closed

func _process(dt: float) -> void:
	var vo_speaking := _is_vo_speaking()
	if not _typing and not vo_speaking:
		_reset_speaker_mouth()
		set_process(false)
		return

	_line_elapsed += dt
	var audio_t := _line_elapsed
	var vp := _get_vo_player()
	if vo_speaking and vp != null:
		var hw_t := vp.get_playback_position()
		# Pertahankan jam frame halus sambil mengoreksi drift > 70ms terhadap audio asli
		if hw_t > 0.001 and absf(_line_elapsed - hw_t) > 0.07:
			_line_elapsed = lerpf(_line_elapsed, hw_t, 0.35)
			audio_t = _line_elapsed

	if _typing:
		if not _has_line_vo:
			_type_sfx_t += dt
			if _type_sfx_t >= 0.085:
				_type_sfx_t = 0.0
				if _am:
					_am.play_sfx("type", 0.12)
		var target_c := 0.0
		if not _line_sync.is_empty() and _line_sync.has("cues"):
			target_c = _eval_vo_cursor(audio_t)
			_reveal_fx.cursor = lerpf(_reveal_fx.cursor, target_c, minf(1.0, dt * 18.0))
			if (audio_t >= _line_reveal_dur and _reveal_fx.cursor >= float(_line_text_len) + _reveal_fx.fade_chars - 0.15) or (_has_line_vo and not vo_speaking and audio_t >= _line_reveal_dur - 0.25):
				_complete_typing()
		else:
			var u := clampf(_line_elapsed / maxf(0.1, _line_reveal_dur), 0.0, 1.0)
			_reveal_fx.cursor = u * (float(_line_text_len) + _reveal_fx.fade_chars)
			if u >= 1.0:
				_complete_typing()

	if not _active_speaker_side.is_empty() and _active_tex_open != _active_tex_closed:
		var open_mouth := false
		if vo_speaking:
			open_mouth = _eval_vo_mouth(audio_t)
		elif _typing and not _has_line_vo:
			_talk_t += dt
			var phase := fmod(_talk_t, 0.56)
			open_mouth = (phase < 0.11) or (phase >= 0.20 and phase < 0.32) or (phase >= 0.40 and phase < 0.50)
		if open_mouth != _last_mouth_open:
			_last_mouth_open = open_mouth
			(_char_slots[_active_speaker_side] as TextureRect).texture = _active_tex_open if open_mouth else _active_tex_closed

func _auto_next(my_token: int) -> void:
	_auto_epoch += 1
	var my_epoch := _auto_epoch
	while _auto and my_token == _token and my_epoch == _auto_epoch and _am != null and _am.has_method("is_vo_playing") and _am.is_vo_playing():
		await get_tree().create_timer(0.15).timeout
		if not is_inside_tree():
			return
	if not _auto or my_token != _token or my_epoch != _auto_epoch:
		return
	var sm := get_node_or_null("/root/SaveManager")
	var delay: float = float(sm.settings.get("auto_delay", 1.4)) if sm else 1.4
	await get_tree().create_timer(delay).timeout
	if _auto and my_token == _token and my_epoch == _auto_epoch and not _typing and not _ui_hidden and _log_panel == null:
		_advance()

func _advance() -> void:
	if _choice_active:
		return
	if _typing:
		_complete_typing()
		return
	_idx += 1
	if _idx >= _lines.size():
		_finish()
	else:
		_show_line()

func _apply_choice_focus_grade(active: bool) -> void:
	if _choice_grade_tw and _choice_grade_tw.is_valid():
		_choice_grade_tw.kill()
		_choice_grade_tw = null
	if _cur_atmo != "pendopo_ajisaka" or _stage_grade_mat == null or not is_instance_valid(_stage_grade_rect) or not _stage_grade_rect.visible:
		return
	var sg: Dictionary = ATMO_PRESETS[_cur_atmo].get("sg_cfg", {})
	var tgt_exp := 0.93 if active else float(sg.get("exposure", 0.99))
	var tgt_vig := 0.36 if active else float(sg.get("vignette_amt", 0.28))
	var cur_exp: float = float(_stage_grade_mat.get_shader_parameter("exposure"))
	var cur_vig: float = float(_stage_grade_mat.get_shader_parameter("vignette_amt"))
	_choice_grade_tw = create_tween().set_parallel(true)
	_choice_grade_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_choice_grade_tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("exposure", v), cur_exp, tgt_exp, 0.28)
	_choice_grade_tw.tween_method(func(v: float) -> void: _stage_grade_mat.set_shader_parameter("vignette_amt", v), cur_vig, tgt_vig, 0.28)

func _clear_choices() -> void:
	var was_active := _choice_active
	_choice_active = false
	if _choice_box and is_instance_valid(_choice_box):
		_choice_box.queue_free()
	_choice_box = null
	if was_active:
		_apply_choice_focus_grade(false)

static func _ensure_choice_fx_textures() -> void:
	if _choice_mist_tex != null:
		return
	var mw := 128
	var mh := 32
	var img := Image.create(mw, mh, false, Image.FORMAT_RGBA8)
	for py in mh:
		var ny := (float(py) + 0.5) / float(mh) * 2.0 - 1.0
		for px in mw:
			var nx := (float(px) + 0.5) / float(mw) * 2.0 - 1.0
			var d := nx * nx * 1.9 + ny * ny * 2.2
			var a := clampf(exp(-d * 1.32) * 0.78, 0.0, 0.78)
			img.set_pixel(px, py, Color(0.035, 0.022, 0.015, a))
	_choice_mist_tex = ImageTexture.create_from_image(img)

	var rule_l_g := Gradient.new()
	rule_l_g.colors = PackedColorArray([
		Color(0.95, 0.76, 0.34, 0.0),
		Color(1.0, 0.84, 0.44, 0.94),
	])
	rule_l_g.offsets = PackedFloat32Array([0.0, 1.0])
	_choice_rule_l_tex = GradientTexture2D.new()
	_choice_rule_l_tex.gradient = rule_l_g
	_choice_rule_l_tex.fill = GradientTexture2D.FILL_LINEAR
	_choice_rule_l_tex.fill_from = Vector2(0.0, 0.5)
	_choice_rule_l_tex.fill_to = Vector2(1.0, 0.5)
	_choice_rule_l_tex.width = 48
	_choice_rule_l_tex.height = 2

	var rule_r_g := Gradient.new()
	rule_r_g.colors = PackedColorArray([
		Color(1.0, 0.84, 0.44, 0.94),
		Color(0.95, 0.76, 0.34, 0.0),
	])
	rule_r_g.offsets = PackedFloat32Array([0.0, 1.0])
	_choice_rule_r_tex = GradientTexture2D.new()
	_choice_rule_r_tex.gradient = rule_r_g
	_choice_rule_r_tex.fill = GradientTexture2D.FILL_LINEAR
	_choice_rule_r_tex.fill_from = Vector2(0.0, 0.5)
	_choice_rule_r_tex.fill_to = Vector2(1.0, 0.5)
	_choice_rule_r_tex.width = 48
	_choice_rule_r_tex.height = 2


func _build_choice_header(note_txt: String, wajik_tex: Texture2D, box_w: float) -> Control:
	_ensure_choice_fx_textures()
	var hdr := Control.new()
	hdr.custom_minimum_size = Vector2(box_w, 32)
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var mist := TextureRect.new()
	mist.texture = _choice_mist_tex
	mist.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mist.stretch_mode = TextureRect.STRETCH_SCALE
	mist.position = Vector2((box_w - 452.0) * 0.5, 0.0)
	mist.size = Vector2(452.0, 32.0)
	mist.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(mist)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hdr.add_child(row)

	var line_l := TextureRect.new()
	line_l.texture = _choice_rule_l_tex
	line_l.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	line_l.stretch_mode = TextureRect.STRETCH_SCALE
	line_l.custom_minimum_size = Vector2(56, 2)
	line_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line_l)

	if wajik_tex != null:
		var gem_l := TextureRect.new()
		gem_l.texture = wajik_tex
		gem_l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		gem_l.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gem_l.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gem_l.custom_minimum_size = Vector2(14, 14)
		gem_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		gem_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(gem_l)

	var note_lbl := Label.new()
	note_lbl.text = note_txt
	note_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	note_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note_lbl.add_theme_font_size_override("font_size", 13)
	note_lbl.add_theme_color_override("font_color", Color(1.0, 0.93, 0.70, 1.0))
	note_lbl.add_theme_color_override("font_outline_color", Color(0.045, 0.025, 0.012, 0.96))
	note_lbl.add_theme_constant_override("outline_size", 4)
	note_lbl.add_theme_color_override("font_shadow_color", Color(0.02, 0.012, 0.006, 0.94))
	note_lbl.add_theme_constant_override("shadow_offset_x", 0)
	note_lbl.add_theme_constant_override("shadow_offset_y", 1)
	row.add_child(note_lbl)

	if wajik_tex != null:
		var gem_r := TextureRect.new()
		gem_r.texture = wajik_tex
		gem_r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		gem_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gem_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gem_r.custom_minimum_size = Vector2(14, 14)
		gem_r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		gem_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(gem_r)

	var line_r := TextureRect.new()
	line_r.texture = _choice_rule_r_tex
	line_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	line_r.stretch_mode = TextureRect.STRETCH_SCALE
	line_r.custom_minimum_size = Vector2(56, 2)
	line_r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line_r)

	return hdr


func _show_choices(choices: Array) -> void:
	_clear_choices()
	_choice_active = true
	var box_w := 504.0
	var wrap := VBoxContainer.new()
	wrap.position = Vector2((1280.0 - box_w) * 0.5, 222.0)
	wrap.custom_minimum_size = Vector2(box_w, 0)
	wrap.z_index = 65
	wrap.modulate.a = 0.0
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_theme_constant_override("separation", 11)
	add_child(wrap)
	_choice_box = wrap

	var norm_tex: Texture2D = load(TEX_CHOICE_NORMAL) if ResourceLoader.exists(TEX_CHOICE_NORMAL) else null
	var hov_tex: Texture2D = load(TEX_CHOICE_HOVER) if ResourceLoader.exists(TEX_CHOICE_HOVER) else norm_tex
	var wajik_tex: Texture2D = load(TEX_CHOICE_WAJIK) if ResourceLoader.exists(TEX_CHOICE_WAJIK) else null

	var line_dict: Dictionary = _lines[_idx] if _idx >= 0 and _idx < _lines.size() else {}
	var note_txt := String(line_dict.get("choice_note", "Pilihan ini menentukan akhir cerita"))
	if not note_txt.is_empty():
		wrap.add_child(_build_choice_header(note_txt, wajik_tex, box_w))

	for ci in choices.size():
		var ch: Dictionary = choices[ci]
		var has_sub := not String(ch.get("sub", "")).is_empty()
		var btn_size := Vector2(540, 60) if has_sub else Vector2(box_w, 56)
		var btn := Button.new()
		btn.custom_minimum_size = btn_size
		btn.pivot_offset = btn_size * 0.5
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

		if norm_tex != null:
			var norm_sb := StyleBoxTexture.new()
			norm_sb.texture = norm_tex
			var hov_sb := StyleBoxTexture.new()
			hov_sb.texture = hov_tex if hov_tex != null else norm_tex
			hov_sb.modulate_color = Color(1.06, 1.03, 1.0)
			var prs_sb := StyleBoxTexture.new()
			prs_sb.texture = hov_tex if hov_tex != null else norm_tex
			prs_sb.modulate_color = Color(0.86, 0.78, 0.70)
			btn.add_theme_stylebox_override("normal", norm_sb)
			btn.add_theme_stylebox_override("hover", hov_sb)
			btn.add_theme_stylebox_override("pressed", prs_sb)

		var bvb := VBoxContainer.new()
		bvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bvb.alignment = BoxContainer.ALIGNMENT_CENTER
		bvb.add_theme_constant_override("separation", 1)
		btn.add_child(bvb)
		bvb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bvb.offset_left = 72.0
		bvb.offset_right = -72.0

		var lbl := Label.new()
		lbl.text = String(ch.get("label", "Lanjutkan"))
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_font_size_override("font_size", 17)
		lbl.add_theme_color_override("font_color", UITheme.COL_IVORY)
		lbl.add_theme_color_override("font_shadow_color", Color(0.05, 0.025, 0.015, 0.90))
		lbl.add_theme_constant_override("shadow_offset_x", 0)
		lbl.add_theme_constant_override("shadow_offset_y", 1)
		bvb.add_child(lbl)

		if has_sub:
			var sub := Label.new()
			sub.text = String(ch.get("sub", ""))
			sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sub.add_theme_font_size_override("font_size", 12)
			sub.add_theme_color_override("font_color", Color(0.92, 0.82, 0.56))
			bvb.add_child(sub)

		btn.mouse_entered.connect(func() -> void:
			lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.72))
		)
		btn.mouse_exited.connect(func() -> void:
			lbl.add_theme_color_override("font_color", UITheme.COL_IVORY)
		)
		btn.pressed.connect(_on_choice_picked.bind(ch))
		UITheme.attach_button_fx(btn, 1.022, 0.978, Color(1.06, 1.03, 1.0), false, false)
		wrap.add_child(btn)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(wrap, "modulate:a", 1.0, 0.24)
	tw.tween_property(wrap, "position:y", 198.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_apply_choice_focus_grade(true)

func _on_choice_picked(choice: Dictionary) -> void:
	if _am:
		if _am.has_method("stop_vo"):
			_am.stop_vo()
		_am.play_sfx("ui_click")
	_clear_choices()
	var clear_flags: Variant = choice.get("clear_flags", [])
	if clear_flags is Array:
		for cf in clear_flags:
			Game.story_flags.erase(String(cf))
	var flag := String(choice.get("flag", ""))
	if not flag.is_empty():
		Game.set_story_route(flag)
	var next_step := String(choice.get("next_step", ""))
	if not next_step.is_empty() and not embedded_mode:
		dialogue_finished.emit()
		Game.run_story_step(next_step, true)
	else:
		_finish()

func _toggle_auto() -> void:
	_auto = not _auto
	_auto_epoch += 1
	if is_instance_valid(_auto_icon):
		_auto_icon.texture = load(UI_DIR + ("auto_on.png" if _auto else "auto_off.png"))
	if is_instance_valid(_auto_cap):
		_auto_cap.add_theme_color_override("font_color", UITheme.COL_GOLD_BRIGHT if _auto else UITheme.COL_IVORY)
	if _auto and not _typing and not _ui_hidden and _log_panel == null and not _choice_active:
		_auto_next(_token)

func _toggle_hide() -> void:
	if _log_panel != null and not _ui_hidden:
		_close_log()
	_ui_hidden = not _ui_hidden
	for n in _ui_nodes:
		if n == _char_box_root or n == _narrator_root or n == _loc_panel:
			continue
		n.visible = not _ui_hidden
	if is_instance_valid(_hide_cap):
		_hide_cap.text = "TAMPIL" if _ui_hidden else "SEMBUNYI"
	if is_instance_valid(_hide_btn):
		_hide_btn.modulate.a = 0.72 if _ui_hidden else 1.0
	if _ui_hidden:
		_loc_panel.visible = false
		_char_box_root.visible = false
		_narrator_root.visible = false
		_black_content.visible = false
	else:
		_loc_panel.visible = not _in_black_narrator
		_black_content.visible = true
		var line: Dictionary = _lines[_idx]
		var who := String(line.get("who", ""))
		var is_n := who.is_empty() or who.to_upper() == "NARATOR"
		var use_b := is_n and _uses_black_narrator()
		_narrator_root.visible = is_n and not use_b
		_char_box_root.visible = not is_n
		if _auto and not _typing and _log_panel == null and not _choice_active:
			_auto_next(_token)

func _close_log() -> void:
	if _log_panel and is_instance_valid(_log_panel):
		_log_panel.queue_free()
	_log_panel = null
	if _log_backdrop and is_instance_valid(_log_backdrop):
		_log_backdrop.queue_free()
	_log_backdrop = null

func _toggle_log() -> void:
	if _log_panel != null:
		_close_log()
		return
	var bd := Control.new()
	bd.size = Vector2(1280, 720)
	bd.z_index = 59
	bd.mouse_filter = Control.MOUSE_FILTER_STOP
	bd.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_close_log()
	)
	var bd_dim := ColorRect.new()
	bd_dim.size = Vector2(1280, 720)
	bd_dim.color = Color(0.0, 0.0, 0.0, 0.46)
	bd_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bd.add_child(bd_dim)
	add_child(bd)
	_log_backdrop = bd

	var pc := PanelContainer.new()
	pc.position = Vector2(200, 82)
	pc.custom_minimum_size = Vector2(880, 556)
	pc.z_index = 70
	pc.mouse_filter = Control.MOUSE_FILTER_STOP
	pc.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_PANEL_DEEP, UITheme.COL_GOLD, 2, 8, 22))

	var outer_vb := VBoxContainer.new()
	outer_vb.add_theme_constant_override("separation", 10)
	pc.add_child(outer_vb)

	var hdr_hb := HBoxContainer.new()
	outer_vb.add_child(hdr_hb)
	var hdr_lbl := Label.new()
	hdr_lbl.text = "RIWAYAT PERCAKAPAN"
	hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_lbl.add_theme_font_size_override("font_size", 20)
	hdr_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD_BRIGHT)
	hdr_hb.add_child(hdr_lbl)

	var btn_close := Button.new()
	btn_close.text = "✕ TUTUP"
	btn_close.focus_mode = Control.FOCUS_NONE
	btn_close.custom_minimum_size = Vector2(96, 30)
	UITheme.style_button(btn_close, UITheme.COL_CRIMSON_DARK, UITheme.COL_GOLD, 1, 6)
	btn_close.pressed.connect(func() -> void:
		if _am:
			_am.play_sfx("ui_click")
		_close_log()
	)
	UITheme.attach_button_fx(btn_close, 1.05, 0.95, Color(1.14, 1.09, 1.02), false)
	hdr_hb.add_child(btn_close)

	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.custom_minimum_size = Vector2(832, 466)
	rt.add_theme_font_size_override("normal_font_size", 19)
	rt.add_theme_font_size_override("bold_font_size", 19)
	var txt := ""
	for i in _idx + 1:
		var l: Dictionary = _lines[i]
		var w := String(l.get("who", ""))
		if not w.is_empty() and w.to_upper() != "NARATOR":
			txt += "[b][color=#e6b85c]%s[/color][/b]\n" % w
		else:
			txt += "[b][color=#a88952]— KISAH —[/color][/b]\n"
		txt += "%s\n\n" % String(l.get("text", ""))
	rt.text = txt
	rt.scroll_following = true
	outer_vb.add_child(rt)
	add_child(pc)
	_log_panel = pc

func _finish() -> void:
	if _finished:
		return
	_finished = true
	_typing = false
	set_process(false)
	_reset_speaker_mouth()
	if _type_tw and _type_tw.is_running():
		_type_tw.kill()
	if _black_tw and _black_tw.is_running():
		_black_tw.kill()
	if _black_content_tw and _black_content_tw.is_running():
		_black_content_tw.kill()
	if _bg_fade_tw and _bg_fade_tw.is_valid():
		_bg_fade_tw.kill()
	if _cam_tw and _cam_tw.is_valid():
		_cam_tw.kill()
	if _atmo_tw and _atmo_tw.is_valid():
		_atmo_tw.kill()
	if _choice_grade_tw and _choice_grade_tw.is_valid():
		_choice_grade_tw.kill()
	_clear_memory_insert(true)
	if _am:
		_am.release_vo(get_instance_id())
	dialogue_finished.emit()
	if embedded_mode:
		queue_free()
	else:
		Game.advance_story()

func _exit_tree() -> void:
	if is_instance_valid(_am):
		_am.release_vo(get_instance_id())

func _gui_input(event: InputEvent) -> void:
	if get_tree().paused or _finished or _choice_active:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if _log_panel != null:
			_close_log()
		elif _ui_hidden:
			_toggle_hide()
		else:
			_advance()

func _input(event: InputEvent) -> void:
	if get_tree().paused or _finished or _choice_active:
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _log_panel != null:
			_close_log()
		elif _ui_hidden:
			_toggle_hide()
		else:
			_advance()
