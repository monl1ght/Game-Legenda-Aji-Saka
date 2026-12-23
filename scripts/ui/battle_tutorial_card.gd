extends Control

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const ART := "res://assets/ui/battle/tutorial/"
const PARCHMENT_PATH := ART + "parchment.png"
const NAMEPLATE_PATH := ART + "nameplate.png"
const CONTINUE_PATH := ART + "continue.png"
const BRIEF_SIZE := Vector2(830, 366)
const HINT_WIDTH := 436.0
const INK := Color("#321c0e")
const BRONZE := Color("#704219")
const IVORY := Color("#fff0b8")

static var _bold_font: SystemFont = null

var next_button: Button
var _frame: TextureRect
var _nameplate: TextureRect
var _guide_label: Label
var _progress: Label
var _dots: Control
var _heading: Label
var _copy: RichTextLabel
var _example: Panel
var _example_key := ""
var _turn := 0
var _layout_mode := -1
var _brief_key := ""
var _hint_key := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _bold_font == null:
		_bold_font = SystemFont.new()
		_bold_font.font_names = PackedStringArray(["Georgia", "Noto Serif", "Cambria", "serif"])
		_bold_font.font_weight = 700
	var bold := _bold_font
	_frame = _art(ResourceLoader.load(PARCHMENT_PATH) as Texture2D)
	_nameplate = _art(ResourceLoader.load(NAMEPLATE_PATH) as Texture2D)
	_guide_label = _label("Panduan Bertarung", 22, IVORY)
	_guide_label.add_theme_font_override("font", bold)
	_progress = _label("", 16, BRONZE)
	_dots = Control.new()
	_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dots.draw.connect(_draw_progress)
	add_child(_dots)
	_heading = _label("", 31, INK)
	_heading.add_theme_font_override("font", bold)
	_copy = RichTextLabel.new()
	_copy.bbcode_enabled = true
	_copy.scroll_active = false
	_copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_copy.add_theme_color_override("default_color", INK)
	_copy.add_theme_font_override("bold_font", bold)
	_copy.add_theme_constant_override("line_separation", 3)
	add_child(_copy)

	_example = Panel.new()
	_example.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inset := StyleBoxFlat.new()
	inset.bg_color = Color("#432310")
	inset.border_color = Color("#efb94d")
	inset.set_border_width_all(2)
	inset.set_corner_radius_all(12)
	inset.shadow_color = Color(0.28, 0.13, 0.035, 0.32)
	inset.shadow_size = 5
	inset.shadow_offset = Vector2(0, 3)
	_example.add_theme_stylebox_override("panel", inset)
	add_child(_example)

	next_button = Button.new()
	next_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	next_button.add_theme_font_override("font", bold)
	next_button.add_theme_font_size_override("font_size", 22)
	next_button.add_theme_color_override("font_color", IVORY)
	next_button.add_theme_color_override("font_hover_color", Color.WHITE)
	next_button.add_theme_color_override("font_pressed_color", IVORY)
	next_button.add_theme_color_override("font_outline_color", Color("#451805"))
	next_button.add_theme_constant_override("outline_size", 4)
	var normal := StyleBoxTexture.new()
	normal.texture = ResourceLoader.load(CONTINUE_PATH) as Texture2D
	normal.content_margin_left = 32
	normal.content_margin_right = 32
	var hover := normal.duplicate() as StyleBoxTexture
	hover.modulate_color = Color(1.15, 1.09, 1.02)
	var pressed := normal.duplicate() as StyleBoxTexture
	pressed.modulate_color = Color("#dbbc97")
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = IVORY
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(25)
	next_button.add_theme_stylebox_override("normal", normal)
	next_button.add_theme_stylebox_override("hover", hover)
	next_button.add_theme_stylebox_override("pressed", pressed)
	next_button.add_theme_stylebox_override("focus", focus)
	UITheme.attach_button_fx(next_button, 1.04, 0.96, Color(1.14, 1.09, 1.02), false)
	add_child(next_button)

func present_brief(turn: int, title: String, copy: String, action: String, enemy_card: Control, examples: Array[String]) -> void:
	var enter := not next_button.visible or _turn != turn or not next_button.is_visible_in_tree()
	var card_id := enemy_card.get_instance_id() if enemy_card else 0
	var bkey := "%d|%s|%s|%s|%d|%s" % [turn, title, copy, action, card_id, str(examples)]
	if not enter and _brief_key == bkey:
		return
	_brief_key = bkey
	_hint_key = ""
	_turn = turn
	_set_layout(BRIEF_SIZE, true)
	_heading.text = title
	_copy.text = copy
	_layout(_heading, Vector2(38, 58), Vector2(size.x - 76, 42))
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_layout(_copy, Vector2(342, 109), Vector2(440, 165))
	_layout(_example, Vector2(46, 107), Vector2(265, 158))
	_example.show()
	next_button.show()
	next_button.text = action
	_layout(next_button, Vector2((size.x - 310) * 0.5, 283), Vector2(310, 58))
	_show_example(enemy_card, examples)
	if enter:
		next_button.grab_focus()

func present_hint(turn: int, title: String, copy: String, compact_position: Vector2) -> void:
	var hkey := "%d|%s|%s|%s" % [turn, title, copy, str(compact_position)]
	if _hint_key == hkey and _layout_mode == 0:
		return
	_hint_key = hkey
	_brief_key = ""
	_turn = turn
	_copy.fit_content = true
	_copy.text = copy
	var content_w := HINT_WIDTH - 56.0
	_copy.size = Vector2(content_w, 40.0)
	_heading.add_theme_font_size_override("font_size", 22)
	_copy.add_theme_font_size_override("normal_font_size", 17)
	_copy.add_theme_font_size_override("bold_font_size", 17)
	var text_h := maxf(46.0, float(_copy.get_content_height()))
	var hint_h := clampf(76.0 + text_h + 26.0, 148.0, 214.0)
	_set_layout(Vector2(HINT_WIDTH, hint_h), false)
	position = compact_position
	_heading.text = title
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_layout(_heading, Vector2(28, 39), Vector2(content_w, 32))
	_layout(_copy, Vector2(28, 75), Vector2(content_w, text_h + 6.0))
	next_button.hide()
	_example.hide()

func _set_layout(dimensions: Vector2, brief: bool) -> void:
	var mode := 1 if brief else 0
	var mode_changed := (_layout_mode != mode)
	_layout_mode = mode
	_copy.fit_content = not brief
	size = dimensions
	position = Vector2(640.0, 367.0) - size * 0.5
	_frame.size = size
	_nameplate.visible = brief
	_layout(_nameplate, Vector2(18, -26), Vector2(364, 72))
	_layout(_guide_label, Vector2(121, 1), Vector2(231, 42))
	_guide_label.visible = brief
	_progress.text = "%d / 7" % _turn if brief else "Panduan · %d / 7" % _turn
	_layout(_progress, Vector2(size.x - 175, 43) if brief else Vector2(28, 17), Vector2(50, 26) if brief else Vector2(165, 20))
	_dots.visible = brief
	_dots.position = Vector2(size.x - 118, 56)
	_dots.queue_redraw()
	if mode_changed:
		_heading.add_theme_font_size_override("font_size", 30 if brief else 22)
		_copy.add_theme_font_size_override("normal_font_size", 17)
		_copy.add_theme_font_size_override("bold_font_size", 17)

func _show_example(enemy_card: Control, examples: Array[String]) -> void:
	var key := str(enemy_card.get_instance_id()) if enemy_card else str(examples)
	if _example_key == key:
		return
	_example_key = key
	for child in _example.get_children():
		_example.remove_child(child)
		child.queue_free()
	if enemy_card:
		var copy := enemy_card.duplicate(0) as Control
		copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
		copy.z_index = 0
		copy.position = Vector2(15, 19)
		copy.scale = Vector2(1.22, 1.22)
		for child in copy.get_children():
			if child is Button:
				child.hide()
		_example.add_child(copy)
		return
	var count := examples.size()
	var fsz := 16 if count >= 3 else 19
	var row_h := 38.0 if count >= 3 else 41.0
	var step_y := 44.0 if count >= 3 else 48.0
	var start_y := 15.0 if count >= 3 else 27.0
	for i in count:
		var note := _label(examples[i], fsz, IVORY, _example)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_layout(note, Vector2(12, start_y + step_y * i), Vector2(241, row_h))

func _draw_progress() -> void:
	for i in 7:
		var at := Vector2(i * 11.0, 0)
		var active := i + 1 == _turn
		_dots.draw_circle(at, 4.0 if active else 3.0, BRONZE, true, -1.0, true)
		if i + 1 <= _turn:
			_dots.draw_circle(at, 2.6 if active else 1.7, Color("#e8a92d"), true, -1.0, true)

func _art(texture: Texture2D) -> TextureRect:
	var art := TextureRect.new()
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	return art

func _label(value: String, font_size: int, color: Color, parent: Control = null) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	(parent if parent else self).add_child(label)
	return label

func _layout(node: Control, at: Vector2, dimensions: Vector2) -> void:
	node.position = at
	node.size = dimensions
