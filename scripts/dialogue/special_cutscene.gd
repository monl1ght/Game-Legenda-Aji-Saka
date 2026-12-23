extends Control
## Pemutar Cutscene Sinematis Khusus:
## 1) "kain_laut_selatan" — Kain Ikat Kepala memanjang hingga Tebing Laut Selatan & Buaya Putih
## 2) "hanacaraka_ending" — Epilog Penciptaan 20 Aksara Jawa (Hanacaraka True Ending)

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const CharacterDB = preload("res://scripts/data/character_db.gd")
const Aksara = preload("res://scripts/aksara.gd")
const PORTRAIT_GRADE_SHADER = preload("res://scripts/shaders/portrait_grade.gdshader")
const ATMOSPHERE_LAYER_SHADER = preload("res://scripts/shaders/atmosphere_layer.gdshader")
const LIGHT_OVERLAY_SHADER = preload("res://scripts/shaders/light_overlay.gdshader")
const FILMS := {
	"kain_laut_selatan": "kain_samudra",
	"majeti_senja": "majeti_senja",
	"hanacaraka_ending": "hanacaraka_senja",
}

signal _clicked
signal _caption_done

var _cutscene_id := ""
var _stage: Control
var _bg: TextureRect
var _atmo_mat: ShaderMaterial
var _light_mat: ShaderMaterial
var _vignette_rect: TextureRect
var _caption_box: PanelContainer
var _speaker_lbl: Label
var _caption_lbl: Label
var _prompt_lbl: Label
var _waiting_click := false
var _caption_typing := false
var _caption_tw: Tween


const HANACARAKA_STANZAS := [
	{"syls": ["ha", "na", "ca", "ra", "ka"], "latin": "Ha  Na  Ca  Ra  Ka", "meaning": "ada utusan"},
	{"syls": ["da", "ta", "sa", "wa", "la"], "latin": "Da  Ta  Sa  Wa  La", "meaning": "saling berselisih pendapat"},
	{"syls": ["pa", "dha", "ja", "ya", "nya"], "latin": "Pa  Dha  Ja  Ya  Nya", "meaning": "sama-sama sakti"},
	{"syls": ["ma", "ga", "ba", "tha", "nga"], "latin": "Ma  Ga  Ba  Tha  Nga", "meaning": "sama-sama menjadi mayat"},
]

static func _film_path(cutscene_id: String) -> String:
	if not FILMS.has(cutscene_id):
		return ""
	return "res://scripts/dialogue/%s.gd" % FILMS[cutscene_id]

static func transition_dependencies() -> Array[String]:
	var cutscene_id := Game.pending_cutscene_id
	if cutscene_id.is_empty():
		cutscene_id = "hanacaraka_ending"
	var path := _film_path(cutscene_id)
	if not path.is_empty():
		return [path]
	return [CharacterDB.get_background_path("hanacaraka")]

func _ready() -> void:
	theme = Game.make_theme()
	mouse_filter = Control.MOUSE_FILTER_STOP
	_cutscene_id = Game.pending_cutscene_id
	if _cutscene_id.is_empty():
		_cutscene_id = "hanacaraka_ending"
	var path := _film_path(_cutscene_id)
	var film_script: Script = load(path) as Script if not path.is_empty() and ResourceLoader.exists(path) else null
	if film_script != null and film_script.can_instantiate():
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.stop_vo()
			am.play_bgm("none", .32)
			am.play_ambient("none")
		var film: Node = film_script.new()
		add_child(film)
		film.finished.connect(Game.advance_story, CONNECT_ONE_SHOT)
		film.play()
		return

	_stage = Control.new()
	_stage.size = Vector2(1280, 720)
	_stage.pivot_offset = Vector2(640, 360)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	_bg = TextureRect.new()
	_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg.size = Vector2(1280, 720)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_bg)

	var atmo_rect := ColorRect.new()
	atmo_rect.color = Color.WHITE
	atmo_rect.size = Vector2(1280, 720)
	atmo_rect.z_index = 2
	atmo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_atmo_mat = ShaderMaterial.new()
	_atmo_mat.shader = ATMOSPHERE_LAYER_SHADER
	atmo_rect.material = _atmo_mat
	_stage.add_child(atmo_rect)

	var light_rect := ColorRect.new()
	light_rect.color = Color.WHITE
	light_rect.size = Vector2(1280, 720)
	light_rect.z_index = 3
	light_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_light_mat = ShaderMaterial.new()
	_light_mat.shader = LIGHT_OVERLAY_SHADER
	light_rect.material = _light_mat
	_stage.add_child(light_rect)

	_vignette_rect = UITheme.add_vignette(self, 0.46, 30, Color(0.055, 0.032, 0.018))

	_caption_box = PanelContainer.new()
	_caption_box.position = Vector2(160, 520)
	_caption_box.custom_minimum_size = Vector2(960, 152)
	_caption_box.z_index = 50
	_caption_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption_box.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.06, 0.05, 0.04, 0.9), UITheme.COL_GOLD, 2, 6, 20))
	add_child(_caption_box)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_caption_box.add_child(vb)

	_speaker_lbl = Label.new()
	_speaker_lbl.visible = false
	_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speaker_lbl.add_theme_font_size_override("font_size", 15)
	_speaker_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	vb.add_child(_speaker_lbl)

	_caption_lbl = Label.new()
	_caption_lbl.custom_minimum_size = Vector2(916, 78)
	_caption_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption_lbl.add_theme_font_size_override("font_size", 22)
	_caption_lbl.add_theme_color_override("font_color", UITheme.COL_IVORY)
	vb.add_child(_caption_lbl)

	_prompt_lbl = Label.new()
	_prompt_lbl.text = "▼  Klik atau tekan Spasi untuk melanjutkan"
	_prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_prompt_lbl.add_theme_font_size_override("font_size", 13)
	_prompt_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD_DIM)
	vb.add_child(_prompt_lbl)

	_play_hanacaraka_ending()

func _exit_tree() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am and am.has_method("stop_vo"):
		am.stop_vo()

func _wait_for_click(prompt: String = "▼  Klik atau tekan Spasi untuk melanjutkan") -> void:
	_prompt_lbl.text = prompt
	_prompt_lbl.visible = true
	_waiting_click = true
	await _clicked
	_waiting_click = false
	_prompt_lbl.visible = false

func _show_caption(txt: String, prompt: String = "▼  Klik atau tekan Spasi untuk melanjutkan", vo_key: String = "", play_vo_now: bool = true, speaker: String = "") -> void:
	var am := get_node_or_null("/root/AudioManager")
	var vo_dur := 0.0
	if am and not vo_key.is_empty():
		if play_vo_now:
			am.play_vo(vo_key)
		if am.is_vo_playing():
			var vp: Variant = am.get("_vo_player")
			if vp is AudioStreamPlayer and vp.stream != null:
				vo_dur = vp.stream.get_length()
	_speaker_lbl.text = speaker
	_speaker_lbl.visible = not speaker.is_empty()
	_caption_lbl.text = txt
	_caption_lbl.visible_ratio = 0.0
	_prompt_lbl.text = prompt
	_prompt_lbl.show()
	if _caption_tw and _caption_tw.is_valid():
		_caption_tw.kill()
	var dur := maxf(0.4, vo_dur - 0.16) if vo_dur > 0.25 else maxf(0.4, txt.length() * 0.022)
	_caption_typing = true
	_caption_tw = create_tween()
	_caption_tw.tween_property(_caption_lbl, "visible_ratio", 1.0, dur)
	_caption_tw.finished.connect(func() -> void:
		if _caption_typing:
			_caption_typing = false
			_caption_done.emit()
	)
	await _caption_done
	await _wait_for_click(prompt)
	if am and not vo_key.is_empty():
		am.stop_vo()

func _input(event: InputEvent) -> void:
	if get_tree().paused or (not _waiting_click and not _caption_typing):
		return
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx("ui_click")
		if _caption_typing:
			_caption_typing = false
			if _caption_tw and _caption_tw.is_valid():
				_caption_tw.kill()
			_caption_lbl.visible_ratio = 1.0
			_caption_done.emit()
			return
		_clicked.emit()


# ==============================================================================
# CUTSCENE 2: EPILOG — PENCIPTAAN HANACARAKA (TRUE ENDING)
# ==============================================================================
func _play_hanacaraka_ending() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_bgm("hanacaraka")
		am.play_ambient("none")

	_bg.texture = load(CharacterDB.get_background_path("hanacaraka"))
	_apply_cutscene_atmo("solemn")
	var h_motes := UITheme.add_ambient_particles(_stage, Color(0.98, 0.84, 0.45, 0.55), 36, Vector2(0.0, -1.0), 6.0, 18.0, 12)
	var h_mat := CanvasItemMaterial.new()
	h_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	h_motes.material = h_mat

	var heading := Label.new()
	heading.text = "HANACARAKA  •  PERSEMBAHAN UNTUK DORA & SEMBADA"
	heading.position = Vector2(100, 34)
	heading.size = Vector2(1080, 36)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.z_index = 25
	heading.add_theme_font_size_override("font_size", 20)
	heading.add_theme_color_override("font_color", UITheme.COL_GOLD)
	_stage.add_child(heading)

	var stanza_box := VBoxContainer.new()
	stanza_box.position = Vector2(130, 88)
	stanza_box.size = Vector2(1020, 410)
	stanza_box.alignment = BoxContainer.ALIGNMENT_CENTER
	stanza_box.add_theme_constant_override("separation", 18)
	stanza_box.z_index = 25
	_stage.add_child(stanza_box)

	await _show_caption("Untuk mengenang kesetiaan kedua sahabatnya, Aji Saka menulis dan membacakan sebuah karya sajak dengan khidmat — dua puluh aksara Jawa yang kelak dikenal sebagai Hanacaraka.")

	for st in HANACARAKA_STANZAS:
		if am:
			am.play_sfx("gong", 0.02)
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 26)
		row.modulate.a = 0.0
		stanza_box.add_child(row)

		# 5 mini kartu aksara orisinal!
		var cards_row := HBoxContainer.new()
		cards_row.add_theme_constant_override("separation", 8)
		for syl in st["syls"]:
			var cpath := "res://assets/kartu/%s.png" % syl
			if ResourceLoader.exists(cpath):
				var tr := TextureRect.new()
				tr.texture = load(cpath)
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.custom_minimum_size = Vector2(54, 80)
				cards_row.add_child(tr)
		row.add_child(cards_row)

		# Teks aksara Unicode + bacaan latin + makna
		var txt_col := VBoxContainer.new()
		txt_col.custom_minimum_size = Vector2(460, 76)
		txt_col.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(txt_col)

		var glyph_line := ""
		for syl in st["syls"]:
			glyph_line += Aksara.glyph(syl) + " "
		var gl := Label.new()
		gl.text = "%s   —   %s" % [glyph_line.strip_edges(), st["latin"]]
		gl.add_theme_font_override("font", Game.aksara_font)
		gl.add_theme_font_size_override("font_size", 24)
		gl.add_theme_color_override("font_color", UITheme.COL_GOLD_BRIGHT)
		txt_col.add_child(gl)

		var ml := Label.new()
		ml.text = "“%s”" % st["meaning"]
		ml.add_theme_font_size_override("font_size", 20)
		ml.add_theme_color_override("font_color", UITheme.COL_IVORY)
		txt_col.add_child(ml)

		var tw := create_tween()
		tw.tween_property(row, "modulate:a", 1.0, 0.85)
		await tw.finished
		await _show_caption("%s — %s." % [st["latin"], st["meaning"]])

	await _show_caption("AJI SAKA: “Dora, Sembada… kesetiaanmu tidak akan hilang ditelan zaman. Aksara ini akan mengingatkan generasi penerus pada kalian.”")

	await _show_caption("Deretan aksara itu menjadi penghormatan Aji Saka kepada Dora dan Sembada, sekaligus warisan budaya Nusantara yang tercatat dalam Serat Manik Moyo (Karta Mursadah, terbit ulang 1852).")

	await _show_caption("MORAL CERITA:\nTetaplah fokus dan teguh pendirian dalam meraih cita-cita, bersikap baiklah saat menjadi pendatang dengan menghormati budaya setempat, serta junjung tinggi kesetiaan dan keteguhan dalam menepati janji.")

	await _show_caption("Demikianlah kisah Aji Saka (True Ending — Hanacaraka): bukan hanya cerita tentang raja yang menumbangkan tirani, tetapi juga kisah abadi tentang kesetiaan, ketaatan pada pesan, dan lahirnya aksara Jawa.", "▼  Klik untuk melihat Kredit Akhir")

	Game.advance_story()

func _make_sprite(path: String, pos: Vector2, sz: Vector2) -> TextureRect:
	var tr := TextureRect.new()
	if ResourceLoader.exists(path):
		tr.texture = load(path)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.position = pos
	tr.size = sz
	tr.z_index = 18
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(tr)
	return tr

func _apply_unit_grade(tr: TextureRect, mode: String, rim_dir: Vector2, b_fade: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = PORTRAIT_GRADE_SHADER
	mat.set_shader_parameter("focus_weight", 1.0)
	mat.set_shader_parameter("bottom_fade", b_fade)
	mat.set_shader_parameter("rim_dir", rim_dir)
	if mode == "crimson":
		mat.set_shader_parameter("grade_tint", Color(0.98, 0.84, 0.76))
		mat.set_shader_parameter("grade_strength", 0.30)
		mat.set_shader_parameter("shadow_tint", Color(0.11, 0.05, 0.045))
		mat.set_shader_parameter("shadow_lift", 0.28)
		mat.set_shader_parameter("rim_color", Color(1.0, 0.60, 0.24))
		mat.set_shader_parameter("rim_strength", 0.48)
		mat.set_shader_parameter("rim_wrap", 0.09)
	else:
		mat.set_shader_parameter("grade_tint", Color(1.0, 0.94, 0.84))
		mat.set_shader_parameter("grade_strength", 0.22)
		mat.set_shader_parameter("shadow_tint", Color(0.11, 0.075, 0.045))
		mat.set_shader_parameter("shadow_lift", 0.28)
		mat.set_shader_parameter("rim_color", Color(1.0, 0.88, 0.54))
		mat.set_shader_parameter("rim_strength", 0.38)
		mat.set_shader_parameter("rim_wrap", 0.08)
	tr.material = mat
	return mat

func _apply_cutscene_atmo(kind: String) -> void:
	if _atmo_mat == null or _light_mat == null:
		return
	_atmo_mat.set_shader_parameter("mist_strength", 0.0)
	_light_mat.set_shader_parameter("ray_strength", 0.0)
	_light_mat.set_shader_parameter("horizon_strength", 0.0)
	_light_mat.set_shader_parameter("torch_strength", 0.0)
	match kind:
		"crimson":
			_atmo_mat.set_shader_parameter("grade_color", Color(0.12, 0.04, 0.035))
			_atmo_mat.set_shader_parameter("grade_alpha", 0.16)
			_atmo_mat.set_shader_parameter("haze_color", Color(0.28, 0.10, 0.08))
			_atmo_mat.set_shader_parameter("haze_strength", 0.12)
			_light_mat.set_shader_parameter("torch_color", Color(1.0, 0.54, 0.20))
			_light_mat.set_shader_parameter("torch_strength", 0.24)
			_light_mat.set_shader_parameter("torch_pos_a", Vector2(0.28, 0.405))
			_light_mat.set_shader_parameter("torch_pos_b", Vector2(0.72, 0.405))
		"storm":
			_atmo_mat.set_shader_parameter("grade_color", Color(0.05, 0.09, 0.14))
			_atmo_mat.set_shader_parameter("grade_alpha", 0.16)
			_atmo_mat.set_shader_parameter("haze_color", Color(0.45, 0.58, 0.68))
			_atmo_mat.set_shader_parameter("haze_strength", 0.18)
			_atmo_mat.set_shader_parameter("mist_color", Color(0.70, 0.80, 0.88))
			_atmo_mat.set_shader_parameter("mist_strength", 0.16)
			_atmo_mat.set_shader_parameter("mist_speed", 0.22)
			_light_mat.set_shader_parameter("horizon_color", Color(0.55, 0.74, 0.90))
			_light_mat.set_shader_parameter("horizon_strength", 0.14)
			_light_mat.set_shader_parameter("horizon_center", Vector2(0.24, 0.42))
			_light_mat.set_shader_parameter("horizon_scale", Vector2(1.1, 1.8))
		"solemn":
			_atmo_mat.set_shader_parameter("grade_color", Color(0.03, 0.03, 0.055))
			_atmo_mat.set_shader_parameter("grade_alpha", 0.22)
			_atmo_mat.set_shader_parameter("haze_color", Color(0.16, 0.14, 0.18))
			_atmo_mat.set_shader_parameter("haze_strength", 0.10)
			_light_mat.set_shader_parameter("horizon_color", Color(1.0, 0.82, 0.42))
			_light_mat.set_shader_parameter("horizon_strength", 0.20)
			_light_mat.set_shader_parameter("horizon_center", Vector2(0.50, 0.36))
			_light_mat.set_shader_parameter("horizon_scale", Vector2(1.3, 1.3))
		"warm":
			_atmo_mat.set_shader_parameter("grade_color", Color(0.24, 0.16, 0.06))
			_atmo_mat.set_shader_parameter("grade_alpha", 0.06)
			_atmo_mat.set_shader_parameter("haze_color", Color(0.92, 0.80, 0.56))
			_atmo_mat.set_shader_parameter("haze_strength", 0.10)
			_light_mat.set_shader_parameter("ray_color", Color(1.0, 0.90, 0.58))
			_light_mat.set_shader_parameter("ray_strength", 0.16)
			_light_mat.set_shader_parameter("ray_origin", Vector2(0.74, -0.06))
			_light_mat.set_shader_parameter("horizon_color", Color(1.0, 0.86, 0.50))
			_light_mat.set_shader_parameter("horizon_strength", 0.14)
			_light_mat.set_shader_parameter("horizon_center", Vector2(0.50, 0.44))
			_light_mat.set_shader_parameter("horizon_scale", Vector2(1.1, 1.6))
