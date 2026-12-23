extends Control
## High-resolution close-up with a fixed plate and an illustrated contact layer.

const FRAME := Vector2(1280, 720)
const MATTE := 28.0
const MOTION := preload("res://scripts/shaders/kain_grip_motion.gdshader")

var _world: Control
var _background: TextureRect
var _contact: TextureRect
var _motion := ShaderMaterial.new()
var _animation: Tween
var _idle := 0.0
var _wave := 0.0

func _ready() -> void:
	name = "KainPalaceGrip"
	size = FRAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	z_index = 6
	_world = Control.new()
	_world.size = FRAME
	_world.pivot_offset = FRAME * 0.5
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world)
	_background = _new_plate()
	_contact = _new_plate()
	_motion.shader = MOTION
	_contact.material = _motion
	for y in [0.0, FRAME.y - MATTE]:
		var bar := ColorRect.new()
		bar.position.y = y
		bar.size = Vector2(FRAME.x, MATTE)
		bar.color = Color(0.025, 0.032, 0.049)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bar)
	set_process(false)
	hide()

func play_grab(background: Texture2D, reach: Texture2D, pinch: Texture2D, held: Texture2D) -> Tween:
	_background.texture = background
	_contact.texture = held
	_motion.set_shader_parameter("reach_pose", reach)
	_motion.set_shader_parameter("pinch_pose", pinch)
	_motion.set_shader_parameter("closure", 0.0)
	_motion.set_shader_parameter("pull", -0.065)
	_idle = 0.0
	_wave = 0.0
	_world.scale = Vector2.ONE
	set_process(true)
	show()
	_animation = create_tween()
	_animation.tween_method(_close_hand, 0.0, 0.57, 0.29).set_trans(Tween.TRANS_SINE)
	_animation.tween_interval(0.075)
	_animation.tween_method(_close_hand, 0.57, 1.0, 0.145).set_trans(Tween.TRANS_SINE)
	_animation.tween_method(_draw_cloth, -0.065, 0.18, 0.32).set_trans(Tween.TRANS_CUBIC)
	_animation.tween_method(_draw_cloth, 0.18, 0.12, 0.36).set_trans(Tween.TRANS_SINE)
	return _animation

func wait_until_still() -> void:
	if _animation and _animation.is_running():
		await _animation.finished

func play_pull(at_tension: Callable) -> Tween:
	_animation = create_tween()
	# Brief anticipation before the abrupt draw and the damped settle.
	_animation.tween_method(_draw_cloth, 0.12, -0.14, 0.34).set_trans(Tween.TRANS_SINE)
	if at_tension.is_valid():
		_animation.tween_callback(at_tension)
	_animation.tween_callback(_snap)
	_animation.tween_method(_draw_cloth, -0.14, 1.0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_animation.tween_method(_draw_cloth, 1.0, 0.72, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_animation.tween_method(_draw_cloth, 0.72, 0.79, 0.43).set_trans(Tween.TRANS_SINE)
	return _animation

func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	_idle += delta
	_wave = move_toward(_wave, 0.0, delta * 1.55)
	_motion.set_shader_parameter("idle_phase", _idle)
	_motion.set_shader_parameter("snap", _wave)

func _snap() -> void:
	_wave = 1.0

func _new_plate() -> TextureRect:
	var plate := TextureRect.new()
	plate.size = FRAME
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(plate)
	return plate

func _close_hand(value: float) -> void:
	_motion.set_shader_parameter("closure", value)

func _draw_cloth(value: float) -> void:
	_motion.set_shader_parameter("pull", value)
	_world.scale = Vector2.ONE * (1.0 + maxf(0.0, value) * 0.016)
