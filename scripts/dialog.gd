extends Control
# Dialog bergaya novel visual: latar, potret bicara Aji Saka, kotak dialog bermotif wayang,
# tombol Log / Sembunyikan UI / Autoplay / Lewati.

signal finished

const UI := "res://assets/ui/"
const AJI := "res://assets/aji/"
const BROWN := Color(0.2, 0.11, 0.05)

const DATA := {
	"prolog": [
		{"who": "", "text": "Pulau Majeti, menjelang pagi. Di seberang laut, Tanah Medang Kamulan dikabarkan dipimpin Prabu Dewata Cengkar yang menyantap rakyatnya sendiri."},
		{"who": "Aji Saka", "text": "Dora, aku tidak berniat membawa keris pusaka ini ke Medang Kamulan. Aku ingin kau menjaganya."},
		{"who": "Aji Saka", "text": "Jangan pernah menyerahkan keris ini kepada siapa pun. Tetap tinggal di Pulau Majeti. Tunggu sampai aku sendiri datang untuk mengambilnya."},
		{"who": "Dora", "text": "Aku bersumpah, Tuanku. Selama hidupku, keris ini tidak akan kuserahkan kepada siapa pun selain Paduka."},
		{"who": "Sembada", "text": "Aji Saka, kita harus segera berangkat agar sampai di Medang Kamulan sebelum malam."},
		{"who": "Aji Saka", "text": "Ya. Dora, jagalah dirimu. Kita akan bertemu lagi."},
		{"who": "", "text": "Tinggallah Dora seorang diri di pulau itu, sementara Aji Saka dan Sembada melangkah menuju Medang Kamulan."},
	],
	"tut": [
		{"who": "Dora", "text": "Tuan, ada bayangan menghadang di pantai!"},
		{"who": "Aji Saka", "text": "Tenang. Susun aksara menjadi kata, dan biarkan sabda yang bicara."},
	],
	"c1": [
		{"who": "", "text": "Gapura raksasa menjulang di depan. Sesosok penjaga bergerak dari balik batu."},
		{"who": "Aji Saka", "text": "Penjaga gapura, buka jalan. Atau kupaksa dengan sabda."},
	],
	"boss": [
		{"who": "Dewata Cengkar", "text": "Manusia kecil... berani menginjak tanahku. Kau tampak lezat."},
		{"who": "Aji Saka", "text": "Cukup, Prabu. Sudah terlalu banyak rakyat yang menjadi korbanmu."},
		{"who": "Aji Saka", "text": "Dengan aksara yang kubawa, kuakhiri kelaparanmu."},
	],
}

var lines: Array = []
var use_bg := false
var idx := 0
var typing := false
var auto := false
var ui_hidden := false
var token := 0
var talk_t := 0.0
var tw: Tween
const PORTRAIT_H := 780.0     # tinggi potret (lebih besar = wajah lebih besar)
var portrait_y := 250.0   # posisi y potret (atur di sini)
var portrait2: TextureRect
var portrait2_y := 120.0
var portrait: TextureRect
var talk_tex: Array = []
var speaker_aji := false
var name_lbl: Label
var text_lbl: Label
var next_ic: TextureRect
var ui_nodes: Array = []     # disembunyikan saat tombol mata ditekan
var icons: Array = []        # tombol atas (untuk deteksi klik)
var auto_btn: TextureButton
var hide_btn: TextureButton
var log_panel: Control

func _ready() -> void:
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 200
	if use_bg:
		var bg := TextureRect.new()
		bg.texture = load(UI + "bg_hutan.jpg")
		bg.position = Vector2(0, -52)
		bg.size = Vector2(1280, 825)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
	else:
		var dim := ColorRect.new()
		dim.color = Color(0, 0, 0, 0.55)
		dim.size = size
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dim)

	if ResourceLoader.exists(AJI + "talk0.png"):
		talk_tex = [load(AJI + "talk0.png"), load(AJI + "talk1.png")]
		portrait = TextureRect.new()
		portrait.texture = talk_tex[0]
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_SCALE
		portrait.size = talk_tex[0].get_size() * (PORTRAIT_H / talk_tex[0].get_size().y)
		portrait.position = Vector2(0, portrait_y)
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(portrait)

	if ResourceLoader.exists("res://assets/sembada/portrait.png"):   # Sembada di kanan
		var st: Texture2D = load("res://assets/sembada/portrait.png")
		portrait2 = TextureRect.new()
		portrait2.texture = st
		portrait2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait2.stretch_mode = TextureRect.STRETCH_SCALE
		portrait2.size = st.get_size() * (680.0 / st.get_size().y)
		portrait2.position = Vector2(1280.0 - portrait2.size.x + 40.0, portrait2_y)
		portrait2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait2.visible = false
		add_child(portrait2)

	var box := TextureRect.new()    # kotak 900x314 -> 837x292
	box.texture = load(UI + "dialog_box.png")
	box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	box.stretch_mode = TextureRect.STRETCH_SCALE
	box.size = Vector2(837, 292)
	box.position = Vector2(222, 409)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	ui_nodes.append(box)

	name_lbl = Label.new()          # tepat di atas plat hitam
	name_lbl.position = box.position + Vector2(69, 7)
	name_lbl.size = Vector2(242, 55)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 26)
	name_lbl.add_theme_color_override("font_color", Color(1, 0.93, 0.8))
	add_child(name_lbl)
	ui_nodes.append(name_lbl)

	text_lbl = Label.new()
	text_lbl.position = box.position + Vector2(40, 90)
	text_lbl.size = Vector2(700, 190)
	text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_lbl.add_theme_font_size_override("font_size", 25)
	text_lbl.add_theme_color_override("font_color", BROWN)
	add_child(text_lbl)
	ui_nodes.append(text_lbl)

	next_ic = TextureRect.new()
	next_ic.texture = load(UI + "next.png")
	next_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	next_ic.stretch_mode = TextureRect.STRETCH_SCALE
	next_ic.size = Vector2(26, 19)
	next_ic.position = box.position + Vector2(756, 246)
	next_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(next_ic)
	ui_nodes.append(next_ic)
	var tb := create_tween().set_loops()
	tb.tween_property(next_ic, "position:y", next_ic.position.y + 5.0, 0.5).set_trans(Tween.TRANS_SINE)
	tb.tween_property(next_ic, "position:y", next_ic.position.y, 0.5).set_trans(Tween.TRANS_SINE)

	# tombol atas (posisi mengikuti desain preview)
	var b_log := _icon("log.png", Vector2(61, 34), 17.0, _toggle_log, "LOG")
	hide_btn = _icon("hide.png", Vector2(253, 34), 17.0, _toggle_hide, "SEMBUNYIKAN")
	auto_btn = _icon("auto_off.png", Vector2(938, 34), 19.0, _toggle_auto, "OTOMATIS")
	var b_skip := _icon("skip.png", Vector2(1106, 34), 18.0, _finish, "LEWATI")
	ui_nodes.append_array([b_log, auto_btn, b_skip, b_log.get_meta("cap"), auto_btn.get_meta("cap"), b_skip.get_meta("cap")])
	_show_line()

func _icon(file: String, center: Vector2, h: float, cb: Callable, cap := "") -> TextureButton:
	var tex: Texture2D = load(UI + file)
	var b := TextureButton.new()
	b.texture_normal = tex
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	var w := tex.get_size().x * h / tex.get_size().y
	b.size = Vector2(w, h)
	b.position = center - b.size / 2.0
	b.pressed.connect(cb)
	b.mouse_entered.connect(func(): b.modulate = Color(1.3, 1.2, 1.0))
	b.mouse_exited.connect(func(): b.modulate = Color.WHITE)
	add_child(b)
	icons.append(b)
	if cap != "":
		var l := Label.new()
		l.text = cap
		l.position = Vector2(center.x - 40.0, center.y + h / 2.0 + 1.0)
		l.size = Vector2(80, 16)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 11)
		l.add_theme_color_override("font_color", Color(1, 0.93, 0.8))
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 4)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(l)
		b.set_meta("cap", l)
	return b

func _process(dt: float) -> void:
	if portrait == null:
		set_process(false)
		return
	var want_tex: Texture2D = talk_tex[1] if (typing and speaker_aji) else talk_tex[0]
	if typing and speaker_aji:      # mulut bergerak saat bicara
		talk_t += dt
	if portrait.texture != want_tex:
		portrait.texture = want_tex
	if not typing:
		set_process(false)

func _show_line() -> void:
	token += 1
	var l: Dictionary = lines[idx]
	var who: String = l["who"]
	name_lbl.text = who.to_upper()
	speaker_aji = who == "Aji Saka"
	if portrait:
		var t := create_tween().set_parallel(true)
		t.tween_property(portrait, "modulate", Color.WHITE if speaker_aji else Color(0.45, 0.42, 0.45), 0.15)
		t.tween_property(portrait, "position:y", portrait_y if speaker_aji else portrait_y + 16.0, 0.15)
	if portrait2:
		var sem := who == "Sembada"
		if sem:
			portrait2.visible = true
		var t2 := create_tween().set_parallel(true)
		t2.tween_property(portrait2, "modulate", Color.WHITE if sem else Color(0.45, 0.42, 0.45), 0.15)
		t2.tween_property(portrait2, "position:y", portrait2_y if sem else portrait2_y + 16.0, 0.15)
	text_lbl.text = l["text"]
	text_lbl.visible_ratio = 0.0
	typing = true
	set_process(true)
	var my := token
	tw = create_tween()
	tw.tween_property(text_lbl, "visible_ratio", 1.0, maxf(0.3, text_lbl.text.length() * 0.02))
	tw.finished.connect(func():
		typing = false
		if auto:
			_auto_next(my))

func _auto_next(my: int) -> void:
	await get_tree().create_timer(1.3).timeout
	if auto and my == token and not typing and not ui_hidden and log_panel == null:
		_advance()

func _advance() -> void:
	if typing:
		tw.kill()
		text_lbl.visible_ratio = 1.0
		typing = false
		if auto:
			_auto_next(token)
		return
	idx += 1
	if idx >= lines.size():
		_finish()
	else:
		_show_line()

func _toggle_auto() -> void:
	auto = not auto
	auto_btn.texture_normal = load(UI + ("auto_on.png" if auto else "auto_off.png"))
	if auto and not typing:
		_auto_next(token)

func _toggle_hide() -> void:
	ui_hidden = not ui_hidden
	for n in ui_nodes:
		n.visible = not ui_hidden

func _toggle_log() -> void:
	if log_panel:
		log_panel.queue_free()
		log_panel = null
		return
	log_panel = ColorRect.new()
	log_panel.color = Color(0.04, 0.03, 0.04, 0.92)
	log_panel.position = Vector2(220, 90)
	log_panel.size = Vector2(840, 540)
	log_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.position = Vector2(24, 20)
	rt.size = Vector2(792, 500)
	rt.add_theme_font_size_override("normal_font_size", 22)
	rt.add_theme_font_size_override("bold_font_size", 22)
	var txt := ""
	for i in idx + 1:
		var who: String = lines[i]["who"]
		txt += ("[b][color=#e6a640]%s[/color][/b]\n" % who if who != "" else "") + "%s\n\n" % lines[i]["text"]
	rt.text = txt
	log_panel.add_child(rt)
	add_child(log_panel)

func _finish() -> void:
	finished.emit()
	queue_free()

func _on_icon(pos: Vector2) -> bool:
	for b in icons:
		if b.visible and b.get_global_rect().has_point(pos):
			return true
	return false

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _on_icon(event.position):
			return
		get_viewport().set_input_as_handled()
		if log_panel:
			_toggle_log()
		elif ui_hidden:
			_toggle_hide()
		else:
			_advance()
	elif event.is_action_pressed("ui_accept") and log_panel == null:
		get_viewport().set_input_as_handled()
		_advance()
