extends RefCounted
## Draw a textured patch with up to four independently weighted offsets.
## Indices, texture coordinates, and influence weights are fixed for a plate.

var _uv := PackedVector2Array()
var _indices := PackedInt32Array()
var _points := PackedVector2Array()
var _influence: Array[Vector4] = []

func _init(area: Rect2, divisions: Vector2i, get_weights: Callable) -> void:
	var columns := divisions.x + 1
	for y in range(divisions.y + 1):
		for x in columns:
			var p := area.position + area.size * Vector2(float(x) / divisions.x, float(y) / divisions.y)
			_uv.append(p)
			_influence.append(get_weights.call(p))
	for y in divisions.y:
		for x in divisions.x:
			var a := y * columns + x
			_indices.append_array(PackedInt32Array([a, a + 1, a + columns, a + 1, a + columns + 1, a + columns]))
	_points.resize(_uv.size())

func paint(item: CanvasItem, texture: Texture2D, window: Rect2, a: Vector2,
		b := Vector2.ZERO, c := Vector2.ZERO, d := Vector2.ZERO, tint := Color.WHITE) -> void:
	for i in _uv.size():
		var w := _influence[i]
		_points[i] = window.position + window.size * _uv[i] + a * w.x + b * w.y + c * w.z + d * w.w
	RenderingServer.canvas_item_add_triangle_array(item.get_canvas_item(), _indices, _points,
		PackedColorArray([tint]), _uv, PackedInt32Array(), PackedFloat32Array(), texture.get_rid())
