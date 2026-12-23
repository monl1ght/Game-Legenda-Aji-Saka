extends Control
## A reel made of finished illustrations. A cell includes every point of contact.

const FRAME := Vector2(1280, 720)
const MATTE := 28.0
const INK := Color(0.025, 0.032, 0.049)

var _picture: TextureRect
var _atlas := AtlasTexture.new()
var _timeline: Tween
var _camera: Tween

func _ready() -> void:
	name = "KainIllustratedShots"
	size = FRAME
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 5
	_atlas.filter_clip = true
	_picture = TextureRect.new()
	_picture.size = FRAME
	_picture.pivot_offset = FRAME * 0.5
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.texture = _atlas
	add_child(_picture)
	for y in [0.0, FRAME.y - MATTE]:
		var bar := ColorRect.new()
		bar.color = INK
		bar.position.y = y
		bar.size = Vector2(FRAME.x, MATTE)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bar)

func play(beats: Array, push_in := 0.0) -> Tween:
	if _timeline and _timeline.is_valid():
		_timeline.kill()
	if _camera and _camera.is_valid():
		_camera.kill()
	_picture.scale = Vector2.ONE
	var total := 0.0
	for beat: Array in beats:
		total += float(beat[2])
	if push_in > 0.0:
		# The animation is in the drawings. This minimal drift frames the held beat.
		_camera = create_tween()
		_camera.tween_property(_picture, "scale", Vector2.ONE * (1.0 + push_in), total)
	show()
	_set_cell(beats[0][0], beats[0][1])
	_timeline = create_tween().bind_node(self)
	for beat: Array in beats:
		_timeline.tween_callback(_set_cell.bind(beat[0], beat[1]))
		_timeline.tween_interval(beat[2])
	return _timeline

func _set_cell(sheet: Texture2D, index: int) -> void:
	if index < 0:
		_picture.texture = sheet
		return
	var cell := Vector2(floorf(sheet.get_width() / 2.0), floorf(sheet.get_height() / 2.0))
	var origin := Vector2(index % 2, index >> 1) * cell
	# Keep the center seam and the outer canvas bleed out of neighboring shots.
	_atlas.atlas = sheet
	_atlas.region = Rect2(origin + Vector2(3, 3), cell - Vector2(6, 6))
	_picture.texture = _atlas
