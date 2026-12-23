extends Control
## Buku aturan di arena, tanpa membocorkan daftar kata yang bisa dirangkai.

const Aksara = preload("res://scripts/aksara.gd")
const UITheme = preload("res://scripts/ui/ui_theme.gd")

const ART := "res://assets/ui/battle/tutorial/"
const KITAB := "res://assets/ui/kitab/"
const PARCHMENT: Texture2D = preload(ART + "parchment.png")
const NAMEPLATE: Texture2D = preload(ART + "nameplate.png")
const CONTINUE: Texture2D = preload(ART + "continue.png")
const FOLIO: Texture2D = preload("res://assets/ui/battle/guide/folio.png")
const TAB: Texture2D = preload("res://assets/ui/battle/guide/tab.png")

const PANEL_SIZE := Vector2(960, 560)
const CONTENT_SIZE := Vector2(868, 366)
const CARD_SIZE := Vector2(428, 114)
const INK := Color("#321c0e")
const BRONZE := Color("#694623")
const IVORY := Color("#fff3cc")
const SERANG := Color("#902c1c")
const LINDUNG := Color("#284f72")
const PULIH := Color("#2f5e38")

signal closed

var _content_host: Control
var _tab_btns: Dictionary = {}
var _bold_font: SystemFont
var _card_style: StyleBoxTexture
var _previous_focus: Control
var _active_char: Dictionary = {}
var _known: Array = []


func _ready() -> void:
	size = Vector2(1280, 720)
	z_index = 690
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hide()

	_bold_font = SystemFont.new()
	_bold_font.font_names = PackedStringArray(["Georgia", "Noto Serif", "Cambria", "serif"])
	_bold_font.font_weight = 700

	_card_style = StyleBoxTexture.new()
	_card_style.texture = FOLIO
	_card_style.set_texture_margin(SIDE_LEFT, 35.0)
	_card_style.set_texture_margin(SIDE_RIGHT, 35.0)
	_card_style.set_texture_margin(SIDE_TOP, 29.0)
	_card_style.set_texture_margin(SIDE_BOTTOM, 29.0)

	var dim := ColorRect.new()
	dim.size = size
	dim.color = Color(0.02, 0.015, 0.01, 0.76)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			close_guide(true)
	)
	add_child(dim)

	var panel := Control.new()
	panel.size = PANEL_SIZE
	panel.position = (size - PANEL_SIZE) * 0.5 + Vector2(0, 12)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)

	var frame := _art(PARCHMENT, panel)
	frame.size = PANEL_SIZE
	var nameplate := _art(NAMEPLATE, panel)
	nameplate.position = Vector2(22, -26)
	nameplate.size = Vector2(390, 74)
	var title := _label("Panduan Pertarungan", 22, IVORY, panel)
	title.position = Vector2(126, 2)
	title.size = Vector2(262, 42)

	var tab_row := HBoxContainer.new()
	tab_row.position = Vector2(46, 55)
	tab_row.size = Vector2(CONTENT_SIZE.x, 42)
	tab_row.add_theme_constant_override("separation", 12)
	panel.add_child(tab_row)

	var focus_style := StyleBoxFlat.new()
	focus_style.draw_center = false
	focus_style.border_color = Color("#fff0ab")
	focus_style.set_border_width_all(2)
	focus_style.set_corner_radius_all(19)

	var muted_tab := StyleBoxTexture.new()
	muted_tab.texture = TAB
	muted_tab.modulate_color = Color("#a7b1b5")
	var selected_tab := muted_tab.duplicate() as StyleBoxTexture
	selected_tab.modulate_color = Color(1.15, 1.07, 1.0)
	var hover_tab := muted_tab.duplicate() as StyleBoxTexture
	hover_tab.modulate_color = Color.WHITE
	var tabs := {
		"skills": "Tingkatan & Sifat Sabda",
		"mechanics": "Mekanik & Kontrol",
		"pusaka": "Pusaka & Aksara",
	}
	for id: String in tabs:
		var button := Button.new()
		button.text = tabs[id]
		button.custom_minimum_size.y = 42
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_override("font", _bold_font)
		button.add_theme_font_size_override("font_size", 16)
		button.add_theme_color_override("font_color", Color("#f4dfb4"))
		button.add_theme_color_override("font_pressed_color", IVORY)
		button.add_theme_color_override("font_hover_color", IVORY)
		button.add_theme_color_override("font_hover_pressed_color", IVORY)
		button.add_theme_stylebox_override("normal", muted_tab)
		button.add_theme_stylebox_override("pressed", selected_tab)
		button.add_theme_stylebox_override("hover", hover_tab)
		button.add_theme_stylebox_override("hover_pressed", selected_tab)
		button.add_theme_stylebox_override("focus", focus_style)
		button.pressed.connect(_switch_tab.bind(id, true))
		UITheme.attach_button_fx(button, 1.03, 0.97, Color(1.08, 1.05, 1.01), false)
		tab_row.add_child(button)
		_tab_btns[id] = button

	_content_host = Control.new()
	_content_host.position = Vector2(46, 107)
	_content_host.size = CONTENT_SIZE
	panel.add_child(_content_host)

	var close_btn := Button.new()
	close_btn.text = "Tutup Panduan"
	close_btn.position = Vector2((PANEL_SIZE.x - 270.0) * 0.5, 483)
	close_btn.size = Vector2(270, 50)
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.add_theme_font_override("font", _bold_font)
	close_btn.add_theme_font_size_override("font_size", 19)
	close_btn.add_theme_color_override("font_color", IVORY)
	close_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	close_btn.add_theme_color_override("font_pressed_color", IVORY)
	close_btn.add_theme_color_override("font_outline_color", Color("#451805"))
	close_btn.add_theme_constant_override("outline_size", 4)
	var normal := StyleBoxTexture.new()
	normal.texture = CONTINUE
	var hover := normal.duplicate() as StyleBoxTexture
	hover.modulate_color = Color(1.15, 1.09, 1.02)
	var pressed := normal.duplicate() as StyleBoxTexture
	pressed.modulate_color = Color("#dbbc97")
	close_btn.add_theme_stylebox_override("normal", normal)
	close_btn.add_theme_stylebox_override("hover", hover)
	close_btn.add_theme_stylebox_override("pressed", pressed)
	close_btn.add_theme_stylebox_override("focus", focus_style)
	close_btn.pressed.connect(close_guide.bind(true))
	UITheme.attach_button_fx(close_btn, 1.04, 0.96, Color(1.14, 1.09, 1.02), false)
	panel.add_child(close_btn)

	var controls := _tab_btns.values()
	controls.append(close_btn)
	for i in controls.size():
		var button: Button = controls[i]
		button.focus_next = button.get_path_to(controls[(i + 1) % controls.size()])
		button.focus_previous = button.get_path_to(controls[posmod(i - 1, controls.size())])


func open_guide(active_char: Dictionary, known_syls: Array, start_tab := "skills") -> void:
	_active_char = active_char
	_known = known_syls
	_previous_focus = get_viewport().gui_get_focus_owner()
	show()
	_switch_tab(start_tab, false)
	var active_button: Button = _tab_btns[start_tab]
	active_button.grab_focus()


func close_guide(with_sfx: bool = true) -> void:
	if not visible:
		return
	if with_sfx:
		UITheme.play_ui_sfx(get_tree(), "ui_click", 0.04)
	hide()
	if is_instance_valid(_previous_focus) and _previous_focus.is_visible_in_tree():
		_previous_focus.grab_focus()
	_previous_focus = null
	closed.emit()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close_guide(true)
		get_viewport().set_input_as_handled()


func _switch_tab(tab_id: String, with_sfx: bool = false) -> void:
	if with_sfx:
		UITheme.play_ui_sfx(get_tree(), "ui_click", 0.04)
	for id: String in _tab_btns:
		(_tab_btns[id] as Button).set_pressed_no_signal(id == tab_id)
	for child in _content_host.get_children():
		_content_host.remove_child(child)
		child.queue_free()
	match tab_id:
		"skills":
			_render_skills_tab()
		"mechanics":
			_render_mechanics_tab()
		"pusaka":
			_render_pusaka_tab()


func _calc_pusaka_power() -> int:
	var cname := String(_active_char.get("name", "Aji Saka"))
	var pw := Aksara.pusaka_for_char(cname)
	if pw.is_empty():
		pw = "hanacaraka"
	var affinity: Dictionary = _active_char.get("aff", {})
	return int(round(Aksara.base_power(pw) * float(affinity.get("serang", 1.0))))


func _render_skills_tab() -> void:
	var s2 := int(round(Aksara.base_shield("cara")))
	var sn := int(round(Aksara.base_shield("nagara")))
	var h2 := int(round(Aksara.base_power("hana")))
	var h3 := int(round(Aksara.base_power("karana")))
	_render_cards([
		["ic_serang.png", "Serang Dasar", SERANG, "2 aksara · 1,0×",
			"Tebasan singkat ke [b]satu musuh[/b] yang kamu bidik."],
		["ic_serang.png", "Serang Kuat", SERANG, "3 aksara · 1,5×",
			"Kombo ke [b]satu musuh[/b] dengan daya lebih besar dari Serang Dasar."],
		["ic_serang.png", "Serang Dahsyat", SERANG, "4 aksara · 2,0×",
			"Serangan [b]satu sasaran[/b] terkuat. Terbuka saat aksara yang dibutuhkan sudah kamu kuasai."],
		["ic_lindung.png", "Lindung", LINDUNG, "Perisai tim",
			"Melindungi [b]seluruh tim[/b] +%d (Nagara +%d), [b]permanen[/b] hingga hancur, pantul [b]%d DMG[/b] 1×/serangan." % [s2, sn, Aksara.SHIELD_THORNS_DMG]],
		["ic_pulih.png", "Pulih", PULIH, "Pemulihan HP",
			"Pulihkan rekan (%% HP terendah) [b]+%d HP[/b] (3 aksara +%d)." % [h2, h3]],
		["ic_pusaka.png", "Sabda Pusaka", BRONZE, "5 aksara",
			"Eksklusif tiap tokoh ([b]Aji Saka[/b]: Hanacaraka · [b]Sembada[/b]: Datasawala) ke [b]semua musuh[/b]."],
	])


func _render_mechanics_tab() -> void:
	_render_cards([
		["ic_book.png", "Rangkai & Batalkan Kartu", BRONZE, "",
			"Pilih 2–5 kartu, lalu tekan [b]Ucapkan[/b]. Ketuk slot untuk batal satu, atau [b]Hapus Slot[/b] untuk batal semua."],
		["ic_serang.png", "Bidik Musuh & Baca Niatnya", SERANG, "",
			"Klik musuh atau panel HP-nya. [b]Serang 2×6[/b] berarti dua pukulan, masing-masing 6 poin."],
		["ic_info.png", "Kocok Tinta & Akhiri Giliran", LINDUNG, "",
			"Pakai [b]1 Tinta[/b] untuk mengacak ulang rak. Tekan [b]Akhiri Giliran[/b] saat siap memberi giliran pada musuh."],
		["ic_pusaka.png", "Petunjuk Sabda (Lontar)", BRONZE, "",
			"Tekan [b]Petunjuk[/b] di kiri bawah untuk menyalakan kartu terbaik (1× gratis total, lalu 1 Lontar)."],
		["ic_lindung.png", "Daya Tokoh Setara", PULIH, "",
			"Semua tokoh ([b]Aji Saka[/b] & [b]Sembada[/b]) memakai daya [b]Serang, Lindung, dan Pulih[/b] yang sama persis."],
		["ic_pulih.png", "Sabda Utama & Sabda Rahasia", BRONZE, "",
			"Kitab Aksara memuat [b]%d Sabda Utama[/b]. Temukan %d Sabda Rahasia dengan merangkai kata ([b]+1 Lontar[/b])." %
				[Aksara.CORE_WORDS.size(), Aksara.secret_word_count()]],
	])


func _render_cards(cards: Array) -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size = CONTENT_SIZE
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	_content_host.add_child(grid)

	for entry: Array in cards:
		var card := _folio(grid, CARD_SIZE)
		var icon := _art(load(KITAB + str(entry[0])), card)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.position = Vector2(33, 13)
		icon.size = Vector2(24, 24)

		var heading := _label(entry[1], 17, entry[2], card)
		heading.position = Vector2(65, 12)
		heading.size = Vector2(330, 28)
		if not String(entry[3]).is_empty():
			var detail := _label(entry[3], 13, entry[2], card)
			detail.position = Vector2(228, 12)
			detail.size = Vector2(167, 28)
			detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_rule(card, 29, 44, 370)
		_paragraph(entry[4], card, Rect2(30, 51, 368, 52))


func _render_pusaka_tab() -> void:
	var rules := _folio(_content_host, Vector2(CARD_SIZE.x, CONTENT_SIZE.y))
	var progress := _folio(_content_host, rules.size)
	progress.position.x = CARD_SIZE.x + 12

	var title := _label("Peluang Sabda Pusaka", 19, INK, rules)
	title.position = Vector2(33, 14)
	title.size = Vector2(388, 30)
	var sections := [
		["Serangan ke semua musuh", "Memberi [b]%d kerusakan[/b] per musuh yang masih hidup, sesuai daya serang tokoh aktif." % _calc_pusaka_power()],
		["Minimal 1× tiap laga", "Dijamin muncul [b]1 kali[/b] per pertarungan (peluang [b]5%[/b]/giliran, saat terdesak, musuh melemah, atau giliran 6–9)."],
		["Kemunculan ke-2 sangat langka", "Hanya [b]0,3%[/b]/giliran (Kocok Tinta [b]0,15%[/b]) setelah jeda [b]10 giliran[/b] dari yang pertama — tanpa jaminan."],
		["Batas per pertarungan", "Sabda Pusaka muncul paling banyak [b]2 kali[/b] dalam satu pertarungan."],
	]
	for i in sections.size():
		var top := 53 + i * 74
		_rule(rules, 20, top, 388)
		var section := _label(sections[i][0], 15, BRONZE, rules)
		section.position = Vector2(20, top + 5)
		section.size = Vector2(388, 23)
		_paragraph(sections[i][1], rules, Rect2(20, top + 30, 388, 43))

	var heading := _label("Progres Aksara", 19, INK, progress)
	heading.position = Vector2(33, 14)
	heading.size = Vector2(246, 30)
	var count := _label("%d / %d aksara" % [_known.size(), Aksara.SYLLABLES.size()], 13, BRONZE, progress)
	count.position = Vector2(276, 14)
	count.size = Vector2(119, 30)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	for i in Aksara.GROUP_NAMES.size():
		var top := 53 + i * 49
		_rule(progress, 20, top, 388)
		var names := PackedStringArray()
		var unlocked := true
		for syllable: String in Aksara.SYLLABLES.slice(i * 5, (i + 1) * 5):
			names.append(syllable.capitalize())
			unlocked = unlocked and _known.has(syllable)
		var row := _label("Baris %d  ·  %s" % [i + 1, " · ".join(names)], 14, INK if unlocked else BRONZE, progress)
		row.position = Vector2(20, top + 9)
		row.size = Vector2(285, 31)

		var status := _label("Terbuka" if unlocked else "Terkunci", 13, PULIH if unlocked else BRONZE, progress)
		status.position = Vector2(313, top + 9)
		status.size = Vector2(95, 31)
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_rule(progress, 20, 249, 388)
	var found := _label("Sabda Rahasia Ditemukan", 15, BRONZE, progress)
	found.position = Vector2(20, 257)
	found.size = Vector2(290, 25)
	var total := _label("%d / %d" % [Game.discovered_secrets.size(), Aksara.secret_word_count()], 15, BRONZE, progress)
	total.position = Vector2(313, 257)
	total.size = Vector2(95, 25)
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_paragraph("Pelajari %d Sabda Utama di [b]Kitab Aksara[/b] pada peta perjalanan." % Aksara.CORE_WORDS.size(),
		progress, Rect2(20, 288, 388, 55))


func _folio(parent: Control, dimensions: Vector2) -> Panel:
	var card := Panel.new()
	card.custom_minimum_size = dimensions
	card.size = dimensions
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override("panel", _card_style)
	parent.add_child(card)
	return card


func _rule(parent: Control, x: float, y: float, width: float) -> void:
	var rule := ColorRect.new()
	rule.color = Color("#b1844970")
	rule.position = Vector2(x, y)
	rule.size = Vector2(width, 1)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rule)


func _paragraph(value: String, parent: Control, rect: Rect2) -> void:
	var paragraph := RichTextLabel.new()
	paragraph.bbcode_enabled = true
	paragraph.scroll_active = false
	paragraph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paragraph.position = rect.position
	paragraph.size = rect.size
	paragraph.add_theme_font_override("bold_font", _bold_font)
	paragraph.add_theme_font_size_override("normal_font_size", 14)
	paragraph.add_theme_font_size_override("bold_font_size", 14)
	paragraph.add_theme_color_override("default_color", INK)
	paragraph.add_theme_constant_override("line_separation", 1)
	paragraph.text = value
	parent.add_child(paragraph)


func _art(texture: Texture2D, parent: Control) -> TextureRect:
	var art := TextureRect.new()
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(art)
	return art


func _label(value: String, font_size: int, color: Color, parent: Control) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", _bold_font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label
