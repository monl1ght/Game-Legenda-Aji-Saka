extends Control
## Continuous shot player. Background motion, contact and speech are independent.

const FRAME := Vector2(1280, 720)
const CENTER := FRAME * 0.5
const MATTE := 28.0
const MOTION := preload("res://scripts/shaders/kain_layer_motion.gdshader")
const ROAD_SHADOW := preload("res://scripts/shaders/kain_road_shadow.gdshader")
const OUT := "res://assets/cinematics/kain_laut_selatan/"
const SHOT_ART := [
	"layered/ikat_angkat", "layered/ikat_bebas", "layered/ikat_turun_ramping",
	"closeup/latar_genggaman", "layered/pembuka_ikat_batik", "layered/prabu_bicara",
	"layered/prabu_diam", "layered/prabu_tertawa", "layered/aji_bicara_tanpa_ikat", "layered/aji_diam",
	"layered/lorong", "layered/gerbang", "layered/tebing",
	"layered/kain_melintas", "layered/prabu_berpijak", "layered/prabu_langkah",
	"layered/balik_dataran", "layered/balik_prabu", "layered/tebing_cemas", "layered/tebing_diam",
	"prabu_terjatuh", "layered/prabu_di_udara", "laut_dari_atas", "layered/permukaan", "layered/buaya",
]

var _background: TextureRect
var _figure: TextureRect
var _shadows: Node2D
var _road_shadow: ColorRect
var _road_shadow_mat := ShaderMaterial.new()
var _figure_mat := ShaderMaterial.new()
var _background_mat := ShaderMaterial.new()
var _shot: Tween
var _tension: Tween
var _clock := 0.0
var _vo: AudioStreamPlayer
var _active_cues: Array = []
var _cues: Dictionary = {}
var _textures: Dictionary[String, Texture2D] = {}
var _pending_art: Array[String] = []
var _cue_rate := 50.0
var _mouth := 0.0
var _shadow_mode := 0

func _ready() -> void:
	name = "KainLayeredShots"
	size = FRAME
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 5
	_background = _plate()
	_road_shadow = ColorRect.new()
	_road_shadow.size = FRAME
	_road_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_road_shadow_mat.shader = ROAD_SHADOW
	_road_shadow.material = _road_shadow_mat
	_road_shadow.hide()
	add_child(_road_shadow)
	_shadows = Node2D.new()
	_shadows.draw.connect(_draw_contact_shadows)
	add_child(_shadows)
	_figure = _plate()
	_figure_mat.shader = MOTION
	_background_mat.shader = MOTION
	_figure.material = _figure_mat
	_background.material = _background_mat
	# Load ONLY Shot 1 plates synchronously (~3 PNGs); stream the rest on background worker threads.
	var eager: Array[String] = ["closeup/latar_genggaman", "layered/ikat_angkat", "layered/ikat_bebas"]
	for file: String in eager:
		_textures[file] = load(OUT + file + ".png") as Texture2D
	for file: String in SHOT_ART:
		if not _textures.has(file) and SceneManager.transition_resources.request(get_instance_id(), OUT + file + ".png", "Texture2D"):
			_pending_art.append(file)
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(OUT + "layered/mouth_cues.json"))
	if data is Dictionary:
		_cues = data.get("voices", {})
		_cue_rate = float(data.get("sample_rate", 50))
	var audio := get_node_or_null("/root/AudioManager")
	if audio:
		_vo = audio.get("_vo_player") as AudioStreamPlayer
	for y in [0.0, FRAME.y - MATTE]:
		var bar := ColorRect.new()
		bar.position.y = y
		bar.size = Vector2(FRAME.x, MATTE)
		bar.color = Color(0.025, 0.032, 0.049)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bar)
	set_process(false)
	hide()

func _exit_tree() -> void:
	SceneManager.transition_resources.abandon(get_instance_id())
	_textures.clear()
	_pending_art.clear()

func _get_tex(id: String) -> Texture2D:
	if _textures.has(id):
		return _textures[id]
	var path: String = OUT + id + ".png"
	var idx := _pending_art.find(id)
	if idx >= 0:
		_pending_art.remove_at(idx)
	var texture := SceneManager.transition_resources.take(get_instance_id(), path) as Texture2D
	if texture == null:
		texture = ResourceLoader.load(path) as Texture2D
	if texture != null:
		_textures[id] = texture
	return texture

func _pump_pending_art() -> void:
	if _pending_art.is_empty():
		return
	var loaded := 0
	for _i in range(_pending_art.size()):
		var id: String = _pending_art[0]
		var path: String = OUT + id + ".png"
		if SceneManager.transition_resources.status(get_instance_id(), path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_pending_art.remove_at(0)
			var t := SceneManager.transition_resources.take(get_instance_id(), path) as Texture2D
			if t != null:
				_textures[id] = t
			loaded += 1
			if loaded >= 2:
				break
		else:
			break

func play_untie() -> void:
	_set_shot("closeup/latar_genggaman", "layered/ikat_angkat", 9)
	_figure_mat.set_shader_parameter("closed_mouth", _get_tex("layered/ikat_bebas"))
	_background.scale = Vector2.ONE * 1.12
	_travel(-0.16)
	_shot = create_tween()
	_shot.tween_interval(0.30)
	_shot.tween_method(_travel, -0.16, 0.12, 0.40).set_trans(Tween.TRANS_SINE)
	_shot.tween_method(_travel, 0.12, 1.0, 0.53).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await _shot.finished

	_set_shot("closeup/latar_genggaman", "layered/ikat_bebas", 9)
	_background.scale = Vector2.ONE * 1.12
	_shot = create_tween()
	_shot.tween_method(_travel, 0.48, 0.35, 0.39).set_trans(Tween.TRANS_SINE)
	await _shot.finished

	_set_shot("closeup/latar_genggaman", "layered/ikat_turun_ramping", 10)
	_background.scale = Vector2.ONE * 1.18
	_figure.pivot_offset = Vector2(1010, 720)
	_figure.scale = Vector2.ONE * 1.14
	_figure.position.y = -38.0
	_travel(-0.52)
	_shot = create_tween()
	_shot.tween_method(_travel, -0.52, 0.82, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_shot.tween_method(_travel, 0.82, 0.68, 0.31).set_trans(Tween.TRANS_SINE)
	_shot.tween_interval(0.29)
	await _shot.finished

func show_opening() -> void:
	_set_shot("closeup/latar_genggaman", "layered/pembuka_ikat_batik", 1)
	_shadow_mode = 1
	_background_mat.set_shader_parameter("motion", 5)
	_shot = create_tween().set_parallel()
	_shot.tween_property(_background, "scale", Vector2.ONE * 1.09, 4.15).from(Vector2.ONE * 1.03)
	_shot.tween_property(_figure, "scale", Vector2.ONE * 0.95, 4.15).from(Vector2.ONE * 0.915)
	_shot.tween_method(_travel, 0.0, 0.018, 4.15).set_trans(Tween.TRANS_SINE)

func show_speaker(aji: bool, sea := false) -> void:
	var location := "layered/tebing" if sea else "closeup/latar_genggaman"
	var cel := "layered/aji_bicara_tanpa_ikat" if aji else ("layered/tebing_cemas" if sea else "layered/prabu_bicara")
	_set_shot(location, cel, 8 if sea else (2 if aji else 13), sea)
	if aji:
		_figure_mat.set_shader_parameter("lips", Vector2(0.405, 0.372))
		_figure_mat.set_shader_parameter("mouth_size", Vector2(0.022, 0.027))
	elif sea:
		_figure.position.y = 23.0
		_figure_mat.set_shader_parameter("lips", Vector2(0.710, 0.353))
		_figure_mat.set_shader_parameter("mouth_size", Vector2(0.025, 0.021))
	else:
		_figure_mat.set_shader_parameter("lips", Vector2(0.762, 0.259))
		_figure_mat.set_shader_parameter("mouth_size", Vector2(0.039, 0.031))
		_figure_mat.set_shader_parameter("laugh_pose", _get_tex("layered/prabu_tertawa"))
	var rest := _get_tex("layered/aji_diam" if aji else ("layered/tebing_diam" if sea else "layered/prabu_diam"))
	_figure_mat.set_shader_parameter("closed_mouth", rest)
	_active_cues = _cues.get("cs_kain_03_aji" if aji else ("cs_kain_02_cengkar" if sea else "cs_kain_01_cengkar"), [])
	_shot = create_tween().set_parallel()
	_shot.tween_property(_background, "scale", Vector2.ONE * 1.12, 6.0).from(Vector2.ONE * 1.05)
	_shot.tween_property(_figure, "scale", Vector2.ONE * (1.016 if sea else 1.029), 6.0)

func show_retreat() -> void:
	_set_shot("layered/lorong", "layered/prabu_berpijak", 3)
	_shadow_mode = 2
	_figure.pivot_offset = Vector2(0, FRAME.y * 0.6)
	_figure.scale = Vector2.ONE * 0.74
	_figure.position.y = -48.0
	var peak := 0.035
	_tension = create_tween()
	_tension.tween_method(_travel, 0.0, -0.012, 0.32).set_trans(Tween.TRANS_SINE)
	_tension.tween_method(_travel, -0.012, peak, 0.43).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tension.tween_method(_travel, peak, 0.014, 0.71).set_trans(Tween.TRANS_SINE)
	_shot = create_tween().set_parallel()
	_shot.tween_property(_background, "scale", Vector2.ONE * 1.075, 5.0)

func show_distant_retreat() -> void:
	_set_shot("layered/balik_dataran", "layered/balik_prabu", 7)
	_shadow_mode = 3
	# Keep both ends of the cloth aligned as the camera closes in on the road.
	var cloth_end := Vector2(0.422, 0.495) * FRAME
	var doorway := Vector2(0.426, 0.504) * FRAME
	_figure.pivot_offset = cloth_end
	_figure.position = doorway - cloth_end
	_figure.scale = Vector2.ONE * 0.52
	_background.pivot_offset = doorway
	_road_shadow_mat.set_shader_parameter("silhouette", _figure.texture)
	_road_shadow.show()
	_shot = create_tween().set_parallel()
	_shot.tween_property(_background, "scale", Vector2.ONE * 1.044, 6.2)
	_shot.tween_property(_figure, "scale", Vector2.ONE * (0.52 * 1.044), 6.2)
	_tension = create_tween()
	_tension.tween_method(_travel, 0.0, -0.009, 0.55).set_trans(Tween.TRANS_SINE)
	_tension.tween_method(_travel, -0.009, 0.022, 0.62).set_trans(Tween.TRANS_SINE)
	_tension.tween_method(_travel, 0.022, 0.003, 1.12).set_trans(Tween.TRANS_SINE)

func show_gate() -> void:
	_set_shot("layered/gerbang", "layered/kain_melintas", 6)
	_shot = create_tween().set_parallel()
	_shot.tween_property(_background, "scale", Vector2.ONE * 1.048, 3.4)
	_shot.tween_method(_travel, -0.05, 0.075, 3.4)

func show_backward_steps(on_footfall: Callable) -> void:
	_set_shot("layered/lorong", "layered/prabu_langkah", 11)
	_background.pivot_offset = Vector2(750, 558)
	_background.scale = Vector2.ONE * 1.34
	_shadow_mode = 4
	_set_steps(Vector2.ZERO)
	_shot = create_tween()
	_shot.tween_interval(0.14)
	_shot.tween_method(_set_steps, Vector2.ZERO, Vector2(0.0, 1.0), 0.49).set_trans(Tween.TRANS_SINE)
	if on_footfall.is_valid():
		_shot.tween_callback(on_footfall)
	_shot.tween_interval(0.10)
	_shot.tween_method(_set_steps, Vector2(0.0, 1.0), Vector2.ONE, 0.43).set_trans(Tween.TRANS_SINE)
	if on_footfall.is_valid():
		_shot.tween_callback(on_footfall)

func play_fall(hold_at_edge: float) -> Tween:
	_set_shot("layered/tebing", "prabu_terjatuh", 0)
	_fit_fall_cel(true)
	_apply_fall(0.0, false)
	_shot = create_tween()
	_shot.tween_method(_apply_edge_lean, 0.0, 1.0, hold_at_edge).set_trans(Tween.TRANS_SINE)
	_shot.tween_method(_apply_fall.bind(false), 0.045, 1.0, 0.70).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_shot.tween_callback(_overhead)
	_shot.tween_method(_apply_fall.bind(true), 0.0, 1.0, 0.89).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return _shot

func play_crocodile(reveal_at: float) -> void:
	_set_shot("layered/permukaan", "layered/buaya", 4, true)
	_shot = create_tween().set_parallel()
	_shot.tween_method(_swim, 0.0, 1.0, 7.15).set_delay(reveal_at)
	_shot.tween_property(_background, "scale", Vector2.ONE * 1.04, 11.8)
	_swim(0.0)

func _set_shot(background: String, actor: String, mode: int, water := false) -> void:
	if _shot and _shot.is_valid():
		_shot.kill()
	if _tension and _tension.is_valid():
		_tension.kill()
	_clock = 0.0
	_mouth = 0.0
	_shadow_mode = 0
	_road_shadow.hide()
	_shadows.queue_redraw()
	_active_cues = []
	_background.texture = _get_tex(background)
	_background.position = Vector2.ZERO
	_background.pivot_offset = CENTER
	_background.scale = Vector2.ONE
	_background.flip_h = false
	_background_mat.set_shader_parameter("motion", 4 if water else 0)
	_figure.texture = _get_tex(actor)
	_figure.position = Vector2.ZERO
	_figure.size = FRAME
	_figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_figure.pivot_offset = CENTER
	_figure.scale = Vector2.ONE
	_figure.rotation = 0.0
	_figure.flip_h = false
	_figure.modulate = Color.WHITE
	_figure_mat.set_shader_parameter("motion", mode)
	_figure_mat.set_shader_parameter("surf", 0.0)
	_figure_mat.set_shader_parameter("voice", 0.0)
	_travel(0.0)
	set_process(true)
	show()

func _process(delta: float) -> void:
	_pump_pending_art()
	if not visible:
		set_process(false)
		return
	_clock += delta
	if _shadow_mode > 0:
		_shadows.queue_redraw()
	if _road_shadow.visible:
		var contact := _figure.get_transform() * (Vector2(0.645, 0.930) * FRAME)
		_road_shadow_mat.set_shader_parameter("origin", contact / FRAME)
		_road_shadow_mat.set_shader_parameter("actor_scale", _figure.scale.x)
	_background_mat.set_shader_parameter("time_in_shot", _clock)
	_figure_mat.set_shader_parameter("time_in_shot", _clock)
	if _active_cues.is_empty():
		return
	var strength := 0.0
	if is_instance_valid(_vo) and _vo.playing:
		var frame := clampf((_vo.get_playback_position() + AudioServer.get_time_since_last_mix()
			- AudioServer.get_output_latency()) * _cue_rate, 0.0, _active_cues.size() - 1)
		var a := floori(frame)
		var b := mini(a + 1, _active_cues.size() - 1)
		strength = lerpf(float(_active_cues[a]), float(_active_cues[b]), frame - a) / 255.0
	_mouth = lerpf(_mouth, strength, 1.0 - exp(-delta * (39.0 if strength > _mouth else 26.0)))
	_figure_mat.set_shader_parameter("voice", _mouth)

func _overhead() -> void:
	_background.texture = _get_tex("laut_dari_atas")
	_background.flip_h = true
	_background_mat.set_shader_parameter("motion", 4)
	_figure.texture = _get_tex("layered/prabu_di_udara")
	_fit_fall_cel(false)
	_apply_fall(0.0, true)

func _fit_fall_cel(mirror: bool) -> void:
	var source_size := _figure.texture.get_size()
	_figure.size = source_size * (FRAME.y / source_size.y)
	_figure.pivot_offset = _figure.size * 0.5
	_figure.stretch_mode = TextureRect.STRETCH_SCALE
	_figure.flip_h = mirror

func _apply_edge_lean(weight: float) -> void:
	# A small lean builds into free fall after his protest.
	_apply_fall(0.045 * weight, false)

func _apply_fall(weight: float, overhead: bool) -> void:
	var size_factor := lerpf(0.32, 0.08, weight) if overhead else lerpf(0.49, 0.45, weight)
	var start := Vector2(815, 296) if overhead else Vector2(852, 396)
	var finish := Vector2(774, 344) if overhead else Vector2(1232, 740)
	_figure.position = start.lerp(finish, weight) - _figure.pivot_offset
	_figure.scale = Vector2.ONE * size_factor
	_figure.rotation = lerpf(0.18, 0.58, weight) if overhead else lerpf(-0.07, 0.92, weight)
	_figure.modulate = Color(0.83, 0.90, 1.0, 1.0 - smoothstep(0.81, 1.0, weight) if overhead else 1.0)

func _swim(weight: float) -> void:
	var emerge := smoothstep(0.0, 0.26, weight)
	_figure.position = Vector2(550.0 + weight * 470.0, 462.0 + (1.0 - emerge) * 22.0 + sin(weight * TAU * 1.6) * 5.0) - CENTER
	_figure.scale = Vector2.ONE * lerpf(0.70, 0.48, weight)
	_figure.modulate = Color(0.75, 0.86, 0.94, smoothstep(0.03, 0.18, weight) * (1.0 - smoothstep(0.76, 0.99, weight)))
	_figure_mat.set_shader_parameter("surf", lerpf(0.37, 0.54, emerge) + sin(weight * PI) * 0.032)

func _set_steps(progress: Vector2) -> void:
	_figure_mat.set_shader_parameter("steps", progress)

func _travel(value: float) -> void:
	_figure_mat.set_shader_parameter("travel", value)

func _draw_contact_shadows() -> void:
	if _shadow_mode == 1:
		_shadow(Vector2(382, 658), Vector2(121, 15))
		_shadow(Vector2(911, 661), Vector2(142, 16))
	elif _shadow_mode == 2:
		var foot_y := 432.0 + _figure.position.y + 258.0 * _figure.scale.y
		_shadow(Vector2(0.63 * FRAME.x * _figure.scale.x, foot_y), Vector2(147, 14) * _figure.scale)
	elif _shadow_mode == 3:
		var transform := _figure.get_transform()
		_shadow(transform * (Vector2(0.569, 0.929) * FRAME), Vector2(49, 9) * _figure.scale, 0.15)
		_shadow(transform * (Vector2(0.730, 0.930) * FRAME), Vector2(42, 8) * _figure.scale, 0.15)
	elif _shadow_mode == 4:
		var steps: Vector2 = _figure_mat.get_shader_parameter("steps")
		_shadow(Vector2(251.0 + steps.x * 93.0, 604.0), Vector2(151, 15), 0.13 - 0.07 * sin(steps.x * PI))
		_shadow(Vector2(985.0 + steps.y * 121.0, 604.0), Vector2(140, 15), 0.13 - 0.07 * sin(steps.y * PI))

func _shadow(center: Vector2, extents: Vector2, opacity := 0.076) -> void:
	_shadows.draw_set_transform(center, 0.04, extents)
	for band in 5:
		_shadows.draw_circle(Vector2.ZERO, 1.0 - band * 0.12, Color(0.025, 0.018, 0.023, opacity), true, -1.0, true)
	_shadows.draw_set_transform(Vector2.ZERO)

func _plate() -> TextureRect:
	var plate := TextureRect.new()
	plate.size = FRAME
	plate.pivot_offset = CENTER
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(plate)
	return plate
