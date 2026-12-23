extends Control
## Layar Pemilihan Bab Cerita (Kilas Balik) termasuk Vertical Slice Prolog Pulau Majeti.

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const CharacterDB = preload("res://scripts/data/character_db.gd")
const StoryFlow = preload("res://scripts/data/story_flow.gd")

func _ready() -> void:
	theme = Game.make_theme()
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_bgm("menu")

	var bg := TextureRect.new()
	bg.texture = load(CharacterDB.get_background_path("istana_ajisaka"))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.size = size
	bg.modulate = Color(0.32, 0.28, 0.24)
	add_child(bg)

	UITheme.add_vignette(self, 0.65, 5)

	var header := Label.new()
	header.text = "PILIH CHAPTER  •  KILAS BALIK"
	header.position = Vector2(96, 36)
	header.add_theme_font_size_override("font_size", 36)
	header.add_theme_color_override("font_color", UITheme.COL_GOLD_BRIGHT)
	header.z_index = 10
	add_child(header)

	var note := Label.new()
	note.text = "Pilih Chapter cerita untuk dimainkan ulang, tonton kembali Video Prolog Sinematis, atau buka Vertical Slice Pulau Majeti."
	note.position = Vector2(98, 82)
	note.add_theme_font_size_override("font_size", 16)
	note.add_theme_color_override("font_color", UITheme.COL_MUTED_TEXT)
	note.z_index = 10
	add_child(note)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(96, 124)
	scroll.size = Vector2(1088, 506)
	scroll.z_index = 10
	add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 12)
	scroll.add_child(list)

	for ch in StoryFlow.CHAPTER_SELECT:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(1060, 74)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.11, 0.09, 0.075, 0.92), UITheme.COL_GOLD_DIM, 2, 6, 14))
		list.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		card.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var t := Label.new()
		t.text = String(ch["title"])
		t.add_theme_font_size_override("font_size", 21)
		t.add_theme_color_override("font_color", UITheme.COL_GOLD_BRIGHT)
		info.add_child(t)

		var s := Label.new()
		s.text = String(ch["subtitle"])
		s.add_theme_font_size_override("font_size", 15)
		s.add_theme_color_override("font_color", UITheme.COL_IVORY)
		info.add_child(s)

		var play_btn := Button.new()
		play_btn.custom_minimum_size = Vector2(150, 44)
		play_btn.text = "MAINKAN"
		UITheme.style_button(play_btn, UITheme.COL_CRIMSON_DARK, UITheme.COL_GOLD, 2)
		var node_id: String = String(ch.get("node_id", ""))
		var step_id: String = String(ch["step_id"])
		var thp: int = int(ch["tahap"])
		play_btn.pressed.connect(func() -> void:
			var am2 := get_node_or_null("/root/AudioManager")
			if am2:
				am2.play_sfx("ui_click")
			Game.start_chapter_from_select(node_id, step_id, thp)
		)
		UITheme.attach_button_fx(play_btn, 1.04, 0.96, Color(1.14, 1.09, 1.02), false)
		row.add_child(play_btn)

	var back := Button.new()
	back.text = "← KEMBALI KE MENU UTAMA"
	back.position = Vector2(96, 646)
	back.size = Vector2(270, 44)
	back.z_index = 10
	UITheme.style_button(back, UITheme.COL_PANEL, UITheme.COL_GOLD, 2)
	back.pressed.connect(func() -> void:
		var am3 := get_node_or_null("/root/AudioManager")
		if am3:
			am3.play_sfx("ui_click")
		Game.go_to_main_menu()
	)
	UITheme.attach_button_fx(back, 1.04, 0.96, Color(1.14, 1.09, 1.02), false)
	add_child(back)
