extends Control
## Compact acting note attached to the existing dialogue header.

const FONT_SIZE := 16
const MIN_WIDTH := 132.0
const MIN_HEIGHT := 38.0
const PLATE_INSET := 13.0
const LEFT_PADDING := 58.0
const RIGHT_PADDING := 34.0
const VERTICAL_PADDING := 7.0
const LINE_SPACING := 3
const MAX_LINES := 3

var _label := Label.new()
var _italic: Font
var _plate := ColorRect.new()
var _plaque_material := ShaderMaterial.new()
var _edge_x := 0.0
var _edge_bottom := 0.0
var _max_width := 0.0
var _cloud := PackedVector2Array()
var _cloud_colors := PackedColorArray()
var _curls: Array[PackedVector2Array] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_font := get_theme_default_font()
	if base_font is SystemFont:
		var system_italic := base_font.duplicate() as SystemFont
		system_italic.font_italic = true
		_italic = system_italic
	else:
		var slanted := FontVariation.new()
		slanted.base_font = base_font
		slanted.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-0.20, 1.0), Vector2.ZERO)
		_italic = slanted
	_label.add_theme_font_override("font", _italic)
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", Color("fff0c6"))
	_label.add_theme_constant_override("line_spacing", LINE_SPACING)
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.clip_text = true
	_label.max_lines_visible = MAX_LINES
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	clip_contents = true

	_plaque_material.shader = preload("res://scripts/shaders/stage_note_plaque.gdshader")
	_plate.material = _plaque_material
	_plate.position.x = PLATE_INSET
	_plate.show_behind_parent = true
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_plate)
	_build_cloud()
	hide()

func set_header_bounds(left: float, right: float, bottom: float) -> void:
	_edge_x = left
	_edge_bottom = bottom
	_max_width = right - left

func set_note(value: String) -> void:
	var note := value.strip_edges()
	if note.is_empty():
		_label.text = ""
		tooltip_text = ""
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		hide()
		return

	var measured := 0.0
	for paragraph: String in note.split("\n"):
		var line_width := _italic.get_string_size(paragraph, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
		measured = maxf(measured, line_width)
	var width := clampf(ceilf(measured) + LEFT_PADDING + RIGHT_PADDING + 2.0, MIN_WIDTH, _max_width)
	_label.position = Vector2(LEFT_PADDING, VERTICAL_PADDING)
	_label.size.x = width - LEFT_PADDING - RIGHT_PADDING
	_label.text = note
	var line_count := _label.get_line_count()
	var text_height := 0.0
	for index in mini(line_count, MAX_LINES):
		text_height += _label.get_line_height(index)
		if index > 0:
			text_height += LINE_SPACING
	var height := maxf(MIN_HEIGHT, ceilf(text_height) + 2.0 * VERTICAL_PADDING)
	_label.size.y = height - 2.0 * VERTICAL_PADDING
	position = Vector2(_edge_x, _edge_bottom - height)
	size = Vector2(width, height)
	_plate.size = Vector2(width - PLATE_INSET, height)
	_plaque_material.set_shader_parameter("panel_size", _plate.size)
	# Allow the game's default tooltip only for notes exceeding the three-line panel.
	tooltip_text = note if line_count > MAX_LINES else ""
	mouse_filter = Control.MOUSE_FILTER_PASS if not tooltip_text.is_empty() else Control.MOUSE_FILTER_IGNORE
	show()
	queue_redraw()

func _draw() -> void:
	if size.x <= 0.0 or _cloud.is_empty():
		return
	# The fixed ornament overlaps the capsule's left cap as a separate layer.
	draw_set_transform(Vector2(1.0, size.y - 27.8))
	draw_polyline(_cloud, Color(0.27, 0.13, 0.035, 0.54), 4.0, true)
	draw_polygon(_cloud, _cloud_colors)
	draw_polyline(_cloud, Color("96551d"), 1.5, true)
	for curl in _curls:
		draw_polyline(curl, Color("aa7130"), 1.1, true)
	draw_set_transform(Vector2.ZERO)

func _build_cloud() -> void:
	var shape := Curve2D.new()
	shape.add_point(Vector2(2, 19), Vector2(0, 4), Vector2(0, -4))
	shape.add_point(Vector2(9, 12), Vector2(-4, 0), Vector2(-1, -5))
	shape.add_point(Vector2(19, 2), Vector2(-5, -1), Vector2(5, 0))
	shape.add_point(Vector2(29, 9.5), Vector2(-1, -4.5), Vector2(4, -2.7))
	shape.add_point(Vector2(36, 15), Vector2(1, -3.2), Vector2(2.4, -0.7))
	shape.add_point(Vector2(43, 20), Vector2(0, -3), Vector2(0, 4))
	shape.add_point(Vector2(33, 25), Vector2(5, 0), Vector2(-3, 0))
	shape.add_point(Vector2(23, 23), Vector2(2, 2), Vector2(-2, 1.8))
	shape.add_point(Vector2(14, 26), Vector2(3, 0), Vector2(-5, 0))
	shape.add_point(Vector2(2, 19), Vector2(0, 4))
	_cloud = shape.tessellate(4, 6.0)
	for point in _cloud:
		_cloud_colors.append(Color("ffe7a5").lerp(Color("e5ac4e"), clampf((point.y - 2.0) / 24.0, 0.0, 1.0)))
	_curls = [
		_curl(Vector2(13.0, 18.8), 5.4, -1.7),
		_curl(Vector2(22.0, 10.0), 4.8, 3.0),
		_curl(Vector2(33.3, 19.5), 5.0, -1.0),
	]

func _curl(center: Vector2, radius: float, start_angle: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(28):
		var t := float(index) / 27.0
		var angle := start_angle + t * TAU * 0.92
		points.append(center + Vector2.from_angle(angle) * lerpf(radius, 0.6, t))
	return points
