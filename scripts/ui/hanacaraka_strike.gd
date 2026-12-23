extends RefCounted
## The camera, the reaction sprites and the returning floor share stage coordinates.

const REACTION_LIGHT := preload("res://assets/ui/battle/hanacaraka/cahaya_sabda.gdshader")
const FOOT_PINS := [Vector2(330, 709), Vector2(241, 709), Vector2(341, 709)]
const CELL := Vector2(724, 724)

class Target:
	var root: Control
	var body: Control
	var foot: Vector2
	var contact: Vector2
	var incoming: Vector2
	var hit: float
	var rest_rotation: float
	var tint: Color
	var drawing: Sprite2D
	var light: ShaderMaterial
	var airborne := false

	func _init(unit: Dictionary, impact_time: float, atlas: Texture2D, ray: Vector2) -> void:
		root = unit["root"]
		body = unit["sprite"]
		foot = root.position + Vector2(root.size.x * 0.5, root.size.y)
		contact = foot - Vector2(8.0, root.size.y * 0.59)
		incoming = ray
		hit = impact_time
		rest_rotation = body.rotation
		tint = body.self_modulate
		if not atlas or unit["style"] != "dewata_boss":
			return
		airborne = unit["poses"]["idle"] == unit["poses"]["s2"]
		if airborne:
			contact.y -= 24.0
		drawing = Sprite2D.new()
		drawing.name = "PrabuMenangkis"
		drawing.visible = false
		drawing.texture = atlas
		drawing.region_enabled = true
		drawing.region_filter_clip_enabled = true
		drawing.centered = false
		drawing.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		light = ShaderMaterial.new()
		light.shader = REACTION_LIGHT
		drawing.material = light
		root.add_child(drawing)

	func animate(t: float) -> void:
		var age := t - hit
		var brace := smoothstep(-1.14, -0.36, age)
		var recoil := smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(0.19, 0.54, age))
		var settle := smoothstep(0.22, 0.43, age) * (1.0 - smoothstep(0.52, 0.86, age))
		var beam := smoothstep(-0.57, -0.08, age) * (1.0 - smoothstep(0.05, 0.43, age))
		if not drawing:
			body.rotation = rest_rotation + 0.055 * brace * (1.0 - smoothstep(-0.02, 0.1, age)) + 0.20 * recoil - 0.08 * settle
			body.self_modulate = tint * Color(1.0 + beam * 0.62, 1.0 + beam * 0.28, 1.0 - beam * 0.24)
			return
		var shown := age >= -0.93 and age < 0.77
		drawing.visible = shown
		body.self_modulate = Color(tint, 0.0) if shown else tint
		if not shown: return
		var pose := 0 if age < 0.0 else (1 if age < 0.34 else 2)
		drawing.region_rect = Rect2(Vector2(CELL.x * pose, 0), CELL)
		drawing.offset = -FOOT_PINS[pose]
		var height := 133.0 + 5.0 * brace - 9.0 * settle
		var lift := 24.0 if airborne else 0.0
		# The boss may have entered the airborne state as a result of the hit.
		if not airborne and body.get_parent().position.y < -1.0:
			lift = smoothstep(0.41, 0.80, age) * 25.0
		drawing.scale = Vector2.ONE * height / 694.0
		drawing.position = foot - root.position + Vector2(17.0 * recoil + 7.0 * settle, -2.0 - lift)
		drawing.rotation = -0.072 * (1.0 - brace) + 0.085 * recoil - 0.058 * settle
		light.set_shader_parameter("light_amount", beam)
		light.set_shader_parameter("sweep", smoothstep(-0.64, 0.12, age))

	func restore() -> void:
		if is_instance_valid(body):
			body.rotation = rest_rotation
			body.self_modulate = tint
		if is_instance_valid(drawing):
			drawing.hide()
			drawing.queue_free()

var targets: Array[Target] = []
var center := Vector2.ZERO
var follow := 0.0
var pan := 0.0
var shake := Vector2.ZERO

func add_target(unit: Dictionary, hit: float, atlas: Texture2D, ray: Vector2) -> void:
	var target := Target.new(unit, hit, atlas, ray)
	targets.append(target)
	center += (target.foot - center) / float(targets.size())

func animate(stage: Control, t: float, shift: float) -> void:
	follow = smoothstep(13.42, 14.24, t) * (1.0 - smoothstep(14.95, 15.55, t))
	pan = smoothstep(15.36, 15.90, t)
	var zoom := 1.0 + (1.68 if targets.size() == 1 else 1.06) * follow
	var focus := Vector2(846 if targets.size() == 1 else 714, 611)
	shake = Vector2.ZERO
	for target in targets:
		target.animate(t)
		var age := t - target.hit
		if age >= 0.0 and age < 0.38:
			var force := exp(-9.7 * age) * (1.0 - smoothstep(0.26, 0.38, age))
			shake += Vector2(14.0 * sin(74.0 * age), 10.0 * sin(109.0 * age)) * force
			zoom += 0.15 * force * sin(18.0 * age)
	var ground := center + Vector2(0, shift * (1.0 - pan))
	stage.scale = Vector2.ONE * zoom
	stage.position = ground.lerp(focus, follow) - center * zoom + shake

func restore() -> void:
	for target in targets:
		target.restore()
	targets.clear()
