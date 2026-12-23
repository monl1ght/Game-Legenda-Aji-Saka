extends Control
## Menu jeda global dengan konteks bab dan lokasi dari alur cerita aktif.

const SettingsOverlay = preload("res://scripts/ui/settings_overlay.gd")
const UITheme = preload("res://scripts/ui/ui_theme.gd")

const ART := "res://assets/ui/pause/"
const PANEL: Texture2D = preload(ART + "panel.png")
const WOOD_BUTTON: Texture2D = preload(ART + "button.png")
const RED_BUTTON: Texture2D = preload(ART + "resume.png")
const ICON_RESUME: Texture2D = preload(ART + "ic_resume.png")
const ICON_RESTART: Texture2D = preload(ART + "ic_restart.png")
const ICON_MAP: Texture2D = preload(ART + "ic_map.png")
const ICON_SETTINGS: Texture2D = preload(ART + "ic_settings.png")
const ICON_HOME: Texture2D = preload(ART + "ic_home.png")

const PANEL_SIZE := Vector2(550, 616)
const BUTTON_WIDTH := 430.0
const GOLD := Color("#ffdb87")
const IVORY := Color("#ffedc4")

var _actions: VBoxContainer
var _button_font: Font


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.attach_modal_input_shield(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	z_index = 90
	theme = Game.make_theme()

	var dim := ColorRect.new()
	dim.color = Color(0.032, 0.022, 0.015, 0.74)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := Control.new()
	panel.custom_minimum_size = PANEL_SIZE
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(panel)

	var art := TextureRect.new()
	art.texture = PANEL
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var serif_bold := SystemFont.new()
	serif_bold.font_names = PackedStringArray(["Georgia", "Noto Serif", "Cambria", "serif"])
	serif_bold.font_weight = 700
	_button_font = serif_bold
	var title := _add_label(panel, "JEDA PERMAINAN", 37, GOLD, Rect2(42, 63, 466, 53))
	title.add_theme_font_override("font", serif_bold)
	title.add_theme_color_override("font_outline_color", Color("#281105"))
	title.add_theme_constant_override("outline_size", 3)

	_add_label(panel, Game.current_chapter_title, 17, IVORY, Rect2(35, 141, 480, 21))
	_add_label(panel, Game.current_location_name, 16, Color("#eac993"), Rect2(35, 160, 480, 20))

	_actions = VBoxContainer.new()
	_actions.position = Vector2((PANEL_SIZE.x - BUTTON_WIDTH) * 0.5, 216)
	_actions.size = Vector2(BUTTON_WIDTH, 322)
	_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	_actions.add_theme_constant_override("separation", 8)
	panel.add_child(_actions)

	var resume := _add_btn("LANJUTKAN", ICON_RESUME, _resume, true)
	if Game.in_battle or (not Game.current_step_id.is_empty() and Game.current_step_id != "map"):
		_add_btn("ULANGI", ICON_RESTART, func() -> void:
			_resume()
			Game.restart_current_step()
		)
	_add_btn("PETA PERJALANAN", ICON_MAP, func() -> void:
		_resume()
		Game.open_story_map(false)
	)
	_add_btn("PENGATURAN", ICON_SETTINGS, _open_settings)
	_add_btn("KEMBALI KE MENU UTAMA", ICON_HOME, func() -> void:
		_resume()
		Game.go_to_main_menu()
	)

	var buttons := _actions.get_children()
	for i in buttons.size():
		var button := buttons[i] as Button
		var previous := button.get_path_to(buttons[posmod(i - 1, buttons.size())])
		var next := button.get_path_to(buttons[(i + 1) % buttons.size()])
		button.focus_previous = previous
		button.focus_neighbor_top = previous
		button.focus_next = next
		button.focus_neighbor_bottom = next
		button.focus_neighbor_left = NodePath(".")
		button.focus_neighbor_right = NodePath(".")
	resume.grab_focus()


func _resume() -> void:
	get_node("/root/SceneManager").close_pause()


func _open_settings() -> void:
	var active_button := get_viewport().gui_get_focus_owner()
	for button: Button in _actions.get_children():
		button.focus_mode = Control.FOCUS_NONE
	var settings := SettingsOverlay.new()
	settings.closed.connect(func() -> void:
		for button: Button in _actions.get_children():
			button.focus_mode = Control.FOCUS_ALL
		if is_instance_valid(active_button):
			active_button.grab_focus()
	)
	add_child(settings)


func _add_btn(caption: String, icon: Texture2D, action: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(BUTTON_WIDTH, 58 if primary else 54)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", _button_font)
	button.add_theme_font_size_override("font_size", 20 if primary else 18)
	button.add_theme_color_override("font_color", IVORY)
	button.add_theme_color_override("font_focus_color", GOLD)
	button.add_theme_color_override("font_hover_color", Color("#fff6dc"))
	button.add_theme_color_override("font_pressed_color", GOLD)

	var normal := StyleBoxTexture.new()
	normal.texture = RED_BUTTON if primary else WOOD_BUTTON
	normal.content_margin_left = 115
	normal.content_margin_right = 23
	var hover := normal.duplicate() as StyleBoxTexture
	hover.modulate_color = Color(1.21, 1.13, 1.07)
	var pressed := normal.duplicate() as StyleBoxTexture
	pressed.modulate_color = Color("#d8b888")
	var focus := normal.duplicate() as StyleBoxTexture
	focus.modulate_color = Color(1.24, 1.15, 1.07, 0.42)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", focus)

	var pictogram := TextureRect.new()
	pictogram.texture = icon
	pictogram.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pictogram.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pictogram.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(pictogram)
	pictogram.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	pictogram.offset_left = 57
	pictogram.offset_right = 87
	pictogram.offset_top = -15
	pictogram.offset_bottom = 15

	button.pressed.connect(func() -> void:
		UITheme.play_ui_sfx(get_tree(), "ui_click")
		action.call()
	)
	_actions.add_child(button)
	return button


func _add_label(parent: Control, caption: String, points: int, color: Color, rect: Rect2) -> Label:
	var label := Label.new()
	label.text = caption
	label.position = rect.position
	label.size = rect.size
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label
