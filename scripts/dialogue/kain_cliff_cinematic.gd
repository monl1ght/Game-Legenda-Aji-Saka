extends Node2D
## Water and stone effects for two dedicated illustrated plates.

const FRAME := Vector2(1280, 720)
const HEEL_PATH := "res://assets/cinematics/kain_laut_selatan/tumit_tebing.png"
const SEA_PATH := "res://assets/cinematics/kain_laut_selatan/laut_dari_atas.png"
const COAST_SHADER := preload("res://scripts/shaders/kain_cliff_coast.gdshader")
const IMPACT := Vector2(774, 344)
const MATTE := 28.0

var _plate: Sprite2D
var _overlay: Node2D
var _water: ShaderMaterial
var _heel_tex: Texture2D
var _sea_tex: Texture2D
var _clock := 0.0
var _shot := ""

func _ready() -> void:
	name = "KainCliffEffects"
	z_index = 6
	_plate = Sprite2D.new()
	_plate.centered = false
	_plate.flip_h = true
	_plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_plate)

	_water = ShaderMaterial.new()
	_water.shader = COAST_SHADER
	_water.set_shader_parameter("overhead", true)
	# The plate is mirrored to keep the coast on the left after the overhead cut.
	_water.set_shader_parameter("impact_center", Vector2(1.0 - IMPACT.x / FRAME.x, IMPACT.y / FRAME.y))

	_overlay = Node2D.new()
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	set_process(false)
	hide()

func prefetch() -> void:
	SceneManager.transition_resources.request(get_instance_id(), HEEL_PATH, "Texture2D")
	SceneManager.transition_resources.request(get_instance_id(), SEA_PATH, "Texture2D")

func _exit_tree() -> void:
	SceneManager.transition_resources.abandon(get_instance_id())

func _get_tex(path: String, cached: Texture2D) -> Texture2D:
	if cached != null:
		return cached
	var texture := SceneManager.transition_resources.take(get_instance_id(), path) as Texture2D
	return texture if texture != null else ResourceLoader.load(path) as Texture2D

func _get_heel() -> Texture2D:
	_heel_tex = _get_tex(HEEL_PATH, _heel_tex)
	return _heel_tex

func _get_sea() -> Texture2D:
	_sea_tex = _get_tex(SEA_PATH, _sea_tex)
	return _sea_tex

func play_heel() -> Tween:
	var heel := _get_heel()
	_set_plate(heel, "heel")
	var drift := create_tween().set_parallel(true)
	drift.tween_property(_plate, "position", Vector2(-52, -38), 1.23).from(Vector2(-16, -14))
	drift.tween_property(_plate, "scale", FRAME / heel.get_size() * 1.101, 1.23).from(FRAME / heel.get_size() * 1.033)
	return drift

func play_impact() -> void:
	_set_plate(_get_sea(), "impact")
	_plate.material = _water
	_plate.position = Vector2.ZERO
	_water.set_shader_parameter("impact_age", 0.0)

func impact_time_left() -> float:
	return maxf(0.0, 1.22 - _clock)

func _set_plate(texture: Texture2D, shot: String) -> void:
	_clock = 0.0
	_shot = shot
	_plate.material = null
	_plate.texture = texture
	_plate.scale = FRAME / texture.get_size()
	set_process(true)
	show()

func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	_clock += delta
	if _shot == "impact":
		_water.set_shader_parameter("impact_age", _clock)
	_overlay.queue_redraw()

func _draw_overlay() -> void:
	if _shot == "heel":
		_draw_stones()
	elif _shot == "impact":
		_draw_spray()
	var ink := Color(0.025, 0.032, 0.049)
	_overlay.draw_rect(Rect2(0, 0, FRAME.x, MATTE), ink)
	_overlay.draw_rect(Rect2(0, FRAME.y - MATTE, FRAME.x, MATTE), ink)

func _draw_stones() -> void:
	var heel := _get_heel()
	var origin := _plate.position + _plate.scale * heel.get_size() * Vector2(0.588, 0.676)
	for i in 14:
		var age := _clock - i * 0.029
		if age <= 0.0:
			continue
		var speed := 32.0 + fposmod(i * 27.7, 119.0)
		var p := origin + Vector2(speed * age + sin(i * 9.0) * 29.0, age * age * (205.0 + i * 22.0))
		var stone := PackedVector2Array()
		for corner in 5:
			stone.append(p + Vector2.from_angle(corner * TAU / 5.0 + age * i) * (2.1 + fposmod(i * 6.7 + corner, 5.2)))
		_overlay.draw_colored_polygon(stone, Color(0.27, 0.31, 0.37, maxf(0.0, 1.0 - age * 0.52)))

func _draw_spray() -> void:
	if _clock > 0.9:
		return
	for i in 48:
		var angle := i * 2.39996
		var speed := 45.0 + fposmod(i * 78.31, 198.0)
		var direction := Vector2(cos(angle), sin(angle) * 0.68)
		var p := IMPACT + direction * speed * _clock * 0.75
		p.y -= sin(minf(1.0, _clock * 1.38) * PI) * (21.0 + fposmod(i * 12.7, 59.0))
		var alpha := clampf(0.83 - _clock * (1.1 + fposmod(i * 0.171, 0.8)), 0.0, 1.0)
		var radius := 0.65 + fposmod(i * 2.83, 2.5) * alpha
		_overlay.draw_circle(p, radius, Color(0.76, 0.90, 0.97, alpha * 0.73), true, -1.0, true)
