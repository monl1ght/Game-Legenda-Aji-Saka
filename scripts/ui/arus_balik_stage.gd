extends RefCounted
## One stage transform for feet, the marlin's bill, reactions and the battle HUD.

const FRAME := Vector2(1280, 720)
const LAST_HIT := 12.70
const INTERVAL := 0.35
const BRACE := 10.58
const WASH := preload("res://assets/ui/battle/arus_balik/shore.gdshader")

var stage: Control
var origin: Vector2
var score := {}
var order: Array = []
var _units: Array
var _foes: Array
var _targets: Dictionary
var _floors := {}
var _original := {}
var _wash := ColorRect.new()
var _foam := ShaderMaterial.new()
var _focus := Vector2(760, 456)
var _zoom := 2.16
var _initial: Transform2D

func set_up(art: Dictionary, targets: Dictionary, flow: Texture2D) -> void:
	stage = art.stage
	_initial = stage.get_transform()
	origin = art.origin
	_units = art.units
	_foes = art.foes
	_targets = targets
	order = targets.keys()
	order.sort_custom(func(a, b): return targets[a].x < targets[b].x)
	if not order.is_empty():
		var left: Vector2 = targets[order.front()]
		var right: Vector2 = targets[order.back()]
		_focus = (left + right) * 0.5 + Vector2(0, 52)
		_zoom = minf(2.34, 896.0 / maxf(right.x - left.x, 1.0))
	for j in order.size():
		var key: int = order[j]
		score[key] = LAST_HIT - INTERVAL * (order.size() - 1 - j)
		var u: Dictionary = _units[key]
		_floors[key] = targets[key] + Vector2(0, u.h * 0.5 - 4)
		_original[key] = u.sprite.self_modulate
	_foam.shader = WASH
	_foam.set_shader_parameter("flow", flow)
	_wash.name = "SembadaShore"
	_wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wash.material = _foam
	_wash.z_index = 12
	_wash.position = Vector2(-30, origin.y - 73.0)
	_wash.size = Vector2(1340, 263)
	stage.add_child(_wash)
	update(0.0)

func update(t: float) -> void:
	var intro := smoothstep(0.0, 1.79, t)
	var return_pan := smoothstep(12.94, 13.77, t)
	var settle := smoothstep(14.36, 15.0, t)
	var center := _focus.lerp(origin, return_pan)
	var anchor := Vector2(677, 534).lerp(Vector2(478, 556), return_pan)
	var zoom := lerpf(_zoom + 0.17 * smoothstep(10.2, 12.0, t), 2.16, return_pan)
	if t < 6.0:
		zoom = 1.0 + 1.26 * intro
		center = origin
		anchor = origin.lerp(Vector2(390, 554), intro)
		anchor.y -= 46.0 * sin(PI * intro)
	var kick := Vector2.ZERO
	for i: int in order:
		var age: float = t - score[i]
		if age >= 0.0 and age < 0.31:
			var strength := 14.0 if i == order.back() else 8.0
			kick += Vector2(sin(66.0 * age), -cos(51.0 * age)) * strength * exp(-11.0 * age)
		if is_bandit(i):
			var sprite: Control = _units[i].sprite
			var show_body := 1.0
			if t >= BRACE:
				show_body = smoothstep(14.64, 15.0, t) if _units[i].dead else float(age >= 0.69)
			var tint: Color = _original[i]
			tint.a *= show_body
			sprite.self_modulate = tint
	stage.scale = Vector2.ONE * lerpf(zoom, 1.0, settle)
	stage.position = (anchor - center * zoom + kick).clamp(FRAME * (1.0 - zoom), Vector2.ZERO) * (1.0 - settle)
	_wash.visible = t <= 1.72 or t >= 10.0
	if _wash.visible:
		_foam.set_shader_parameter("sec", t)
		_foam.set_shader_parameter("front", 1.0 - smoothstep(0.0, 1.62, t) if t < 6.0 else 1.0 - smoothstep(13.13, 14.88, t))

func at(world: Vector2) -> Vector2:
	return stage.get_transform() * world

func is_bandit(i: int) -> bool:
	return String(_foes[i].get("bandit_role", "")) in ["leader", "scout", "bruiser"]

func ground(i: int) -> Vector2:
	return at(_floors[i])

func bill(t: float) -> Vector2:
	if order.is_empty():
		return Vector2(900, 430)
	var first: int = order.front()
	var last: int = order.back()
	if t < score[first]:
		return at(_targets[first]) + Vector2(890, -296) * (t - score[first])
	for j in range(1, order.size()):
		var i: int = order[j]
		if t <= score[i]:
			var part := 1.0 - (float(score[i]) - t) / INTERVAL
			return at(_targets[order[j - 1]]).lerp(at(_targets[i]), part) - Vector2(0, 13 * sin(PI * part))
	var dt: float = t - score[last]
	return at(_targets[last]) + Vector2(1020 * dt, -285 * dt + 1560 * dt * dt)

func react(canvas: CanvasItem, art: Dictionary, i: int, t: float) -> void:
	var age: float = t - score[i]
	if not is_bandit(i) or t < BRACE or age >= 0.69:
		return
	var role: String = _foes[i].bandit_role
	var phase_two := role == "leader" and int(_foes[i].get("phase", 1)) == 2
	var row := 1 if role == "bruiser" or phase_two else 0
	var knocked := age >= 0.0
	var dead := int(_foes[i].hp) <= 0
	var pose := Rect2(627 if knocked else 0, row * 627, 627, 627)
	var texture: Texture2D = art.pemimpin if role == "leader" else art.kru
	var pivot := Vector2(312, 573) if knocked else Vector2(350, 602)
	var flight := clampf(age / 0.69, 0.0, 1.0)
	var recoil := sin(PI * flight)
	var shift := Vector2(60 * flight if dead else 21 * recoil, -39 * 4 * flight * (1 - flight))
	var brace := smoothstep(-0.67, -0.03, age) if not knocked else 0.0
	var position := ground(i) + shift * stage.scale
	var size := Vector2(1.0 + 0.024 * brace, 1.0 - 0.058 * brace) * 0.237 * stage.scale
	var tint := Color.WHITE.lerp(Color(1.55, 1.38, 1.05), 1.0 - smoothstep(0.0, 0.14, age)) if knocked else Color.WHITE
	if dead:
		tint.a = 1.0 - smoothstep(0.33, 0.68, age)
	canvas.draw_set_transform(position, 0.14 * recoil - 0.045 * brace, size)
	canvas.draw_texture_rect_region(texture, Rect2(-pivot, pose.size), pose, tint)
	canvas.draw_set_transform(Vector2.ZERO)

func restore() -> void:
	stage.scale = _initial.get_scale()
	stage.position = _initial.origin
	for i: int in order:
		_units[i].sprite.self_modulate = _original[i]
	_wash.queue_free()

