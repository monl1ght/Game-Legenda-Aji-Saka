extends RefCounted
## Local skeletal poses. Coordinates refer to the artwork at 627x456 and 873x760.
## Both palms and the summoned light use the same transforms.

const WING := preload("res://assets/ui/battle/hanacaraka/lar_garuda.png")
const BODY := preload("res://assets/aji/body.png")
const FRONT := preload("res://assets/aji/arm_front.png")
const BACK := preload("res://assets/aji/arm_back.png")
const PRIM := Rect2(0, 0, 1536, 372)
const SEC := Rect2(0, 383, 1536, 343)
const JOINT := Rect2(0, 734, 598, 290)
const RIVET := Color("ffdc83")
const INK := Color("541a0f")

class PoseMesh:
	var uv := PackedVector2Array()
	var base := PackedVector2Array()
	var posed := PackedVector2Array()
	var indices := PackedInt32Array()
	var weights := PackedVector4Array()
	var cloth := PackedVector2Array()
	var colors := PackedColorArray([Color.WHITE])

	func _init(kind: int) -> void:
		# Bind once. Empty margins never need vertices.
		var portrait := kind >= 2
		var bounds := Rect2(0, 0, 873, 760) if portrait else Rect2(212, 0, 300, 456)
		var dim := Vector2(873, 760) if portrait else Vector2(627, 456)
		var nx := 42 if portrait else 25
		var ny := 36 if portrait else 38
		for j in ny + 1:
			for i in nx + 1:
				var p := bounds.position + bounds.size * Vector2(float(i) / nx, float(j) / ny)
				base.append(p)
				uv.append(p / dim)
				var head := 1.0 - smoothstep(119, 158, p.y)
				var top := smoothstep(356, 398, p.x) * (1.0 - smoothstep(155, 185, p.y))
				var low := smoothstep(339, 393, p.x) * smoothstep(158, 184, p.y) * (1.0 - smoothstep(226, 251, p.y))
				var knee := smoothstep(291, 369, p.y)
				var band := (1.0 - smoothstep(261, 301, p.x)) * smoothstep(94, 139, p.y) * (1.0 - smoothstep(169, 204, p.y))
				var fabric := smoothstep(240, 322, p.y) * (1.0 - smoothstep(316, 354, p.y))
				if kind == 1:
					top = smoothstep(376, 419, p.x) * (1.0 - smoothstep(136, 186, p.y))
					low = 0.0
				if portrait:
					head = 1.0 - smoothstep(206, 315, p.y)
					top = smoothstep(438, 642, p.x)
					low = (1.0 - smoothstep(165, 282, p.x)) * smoothstep(320, 395, p.y)
					knee = 0.0
					band = (1.0 - smoothstep(51, 249, p.x)) * (1.0 - smoothstep(276, 372, p.y))
					fabric = smoothstep(543, 740, p.y)
					if kind == 3:
						band = (1.0 - smoothstep(65, 307, p.x)) * (1.0 - smoothstep(245, 315, p.y))
						top = smoothstep(313, 392, p.x) * smoothstep(266, 324, p.y)
						low = (1.0 - smoothstep(176, 282, p.x)) * smoothstep(329, 400, p.y)
				head *= 1.0 - top
				weights.append(Vector4(head, top, low, knee))
				cloth.append(Vector2(band, fabric))
				if i < nx and j < ny:
					var k := j * (nx + 1) + i
					indices.append_array(PackedInt32Array([k, k + 1, k + nx + 1, k + 1, k + nx + 2, k + nx + 1]))
		posed.resize(base.size())

	func render(c: CanvasItem, tex: Texture2D, bones: Array[Transform2D], t: float, wind: float, tint: Color) -> void:
		var neck := bones[0]
		var reach := bones[1]
		var guard := bones[2]
		var leg := bones[3]
		for i in base.size():
			var p := base[i]
			var w := weights[i]
			var f := cloth[i]
			var q := p
			if w.x > 0.0: q += (neck * p - p) * w.x
			if w.y > 0.0: q += (reach * p - p) * w.y
			if w.z > 0.0: q += (guard * p - p) * w.z
			if w.w > 0.0: q += (leg * p - p) * w.w
			if f.x > 0.0:
				# Two free lengths of batik trail the head with a travelling phase delay.
				var beat := t * 9.0 + 0.031 * p.x + 0.009 * p.y
				q += Vector2(-0.38 + 0.25 * cos(beat), sin(beat) - 0.42) * wind * f.x
			if f.y > 0.0:
				q.x += f.y * wind * 0.18 * sin(7.0 * t + 0.047 * p.y)
			posed[i] = q
		colors[0] = tint
		RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), indices, posed, colors, uv,
			PackedInt32Array(), PackedFloat32Array(), tex.get_rid())

static var _skins: Array[PoseMesh] = []

static func warm() -> void:
	if _skins.is_empty():
		for i in 4:
			_skins.append(PoseMesh.new(i))

static func pivot(at: Vector2, angle: float) -> Transform2D:
	return Transform2D(angle, at - at.rotated(angle))

func summon(c: CanvasItem, tex: Texture2D, raised: bool, t: float, pulse: float, open: float, tint: Color) -> Vector2:
	var breath := sin(3.9 * t)
	var reach := smoothstep(1.37, 3.53, t) * (1.0 - smoothstep(3.64, 4.50, t))
	var neck := pivot(Vector2(333, 139), 0.036 * breath + 0.093 * pulse - 0.081 * open - 0.07 * reach)
	var top := pivot(Vector2(365, 158), -0.092 * breath - 0.22 * pulse - 0.19 * open - 0.09 * reach)
	var low := pivot(Vector2(335, 210), 0.087 * sin(3.9 * t - 0.72) + 0.20 * pulse + 0.14 * open + 0.042 * reach)
	var shin := pivot(Vector2(327, 300), 0.086 * sin(t * 3.4 + 0.13) - 0.09 * open)
	if raised:
		top = pivot(Vector2(385, 148), 0.34 * (1.0 - open) - 0.052 * sin(4.9 * t))
		low = Transform2D.IDENTITY
	_skins[int(raised)].render(c, tex, [neck, top, low, shin], t, 9.0 + open * 7.0, tint)
	if raised:
		return top * Vector2(460, 54)
	return (top * Vector2(424, 140) + low * Vector2(416, 192)) * 0.5

func portrait(c: CanvasItem, tex: Texture2D, t: float, thrust: float, tint: Color) -> Vector2:
	var settle := smoothstep(7.76, 8.41, t)
	var neck := pivot(Vector2(331, 277), 0.052 * thrust - 0.071 * settle)
	var reach := pivot(Vector2(418, 310), lerpf(0.081, -0.049, thrust) + 0.048 * settle)
	var fist := pivot(Vector2(205, 343), lerpf(-0.18, 0.08, thrust))
	_skins[2].render(c, tex, [neck, reach, fist, Transform2D.IDENTITY], t, 22.0 + 21.0 * sin(PI * smoothstep(7.49, 8.38, t)), tint)
	return reach * Vector2(722, 162)

func concentrate(c: CanvasItem, tex: Texture2D, t: float, pull: float, tint: Color) -> Vector2:
	var neck := pivot(Vector2(356, 271), 0.082 * pull)
	var reach := pivot(Vector2(575, 414), 0.17 * pull)
	var fist := pivot(Vector2(220, 337), -0.10 * pull)
	_skins[3].render(c, tex, [neck, reach, fist, Transform2D.IDENTITY], t, 21.0 + 11.0 * pull, tint)
	return reach * Vector2(413, 353)

func _part(c: CanvasItem, tex: Texture2D, src: Rect2, xf: Transform2D, tint: Color) -> void:
	c.draw_set_transform_matrix(xf)
	c.draw_texture_rect_region(tex, src, src, tint)

func _pin(c: CanvasItem, at: Vector2, alpha: float) -> void:
	c.draw_circle(at, 8.2, Color(INK, alpha))
	c.draw_circle(at, 5.4, Color(RIVET, alpha))
	c.draw_circle(at + Vector2(-1, -1), 2.3, Color("fff9cf", alpha))

func puppet(c: CanvasItem, anchor: Vector2, scale_factor: float, t: float, bow: float, reach: float, slam: float, alpha: float) -> void:
	# Separate cut-leather plates pivot on the original shoulder and elbow pins.
	var roll := 0.024 * sin(t * 3.9) + 0.135 * bow - 0.12 * reach + 0.32 * slam
	var root := Transform2D(roll, Vector2.ONE * scale_factor, 0.0, anchor).translated_local(Vector2(-155, -151))
	var shade := Color(0.23, 0.075, 0.046, alpha).lerp(Color(1.1, 0.83, 0.46, alpha), smoothstep(0.03, 0.94, reach))
	var rear := root * pivot(Vector2(94, 122), 0.22 + 0.82 * reach - 0.62 * slam + 0.1 * sin(5.0 * t))
	var rear_arm := rear * pivot(Vector2(36, 214), 0.51 * reach + 0.24 * cos(4.6 * t))
	_part(c, BACK, Rect2(0, 100, 100, 119), rear, shade)
	_part(c, BACK, Rect2(0, 210, 60, 162), rear_arm, shade)
	c.draw_set_transform_matrix(rear)
	_pin(c, Vector2(36, 214), alpha)
	# Exclude detached pixels left by the source puppet's old wrist and hem.
	_part(c, BODY, Rect2(61, 0, 234, 420), root, shade)
	_part(c, BODY, Rect2(43, 297, 18, 39), root, shade)
	c.draw_set_transform_matrix(root)
	_pin(c, Vector2(95, 122), alpha)
	var upper := root * pivot(Vector2(216, 129), -0.42 - 0.93 * reach + 0.24 * slam + 0.096 * sin(t * 4.0))
	var lower := upper * pivot(Vector2(241, 215), -0.47 - 0.79 * reach + 1.03 * slam + 0.14 * sin(t * 4.7))
	_part(c, FRONT, Rect2(201, 112, 62, 108), upper, shade)
	_part(c, FRONT, Rect2(227, 210, 92, 155), lower, shade)
	c.draw_set_transform_matrix(upper)
	_pin(c, Vector2(216, 129), alpha)
	_pin(c, Vector2(241, 215), alpha)
	c.draw_set_transform(Vector2.ZERO)

func wings(c: CanvasItem, center: Vector2, t: float, spread: float, beat: float, alpha: float) -> void:
	if alpha <= 0.001: return
	# Two linked bones per wing. Primaries fan out from the wrist, coverts from the elbow.
	for side in [-1.0, 1.0]:
		var shoulder := center + Vector2(side * 17.0, 9)
		var mirror := Transform2D(0.0, Vector2(side, 1), 0.0, shoulder)
		var arch := 0.69 - 1.14 * spread + 0.12 * sin(4.8 * t) + 0.45 * beat
		var elbow := Vector2.from_angle(arch) * (90.0 + 54.0 * spread)
		var wrist := elbow + Vector2.from_angle(arch + 0.17 + 0.43 * beat) * 78.0
		for k in range(9, -1, -1):
			var lane := float(k) / 9.0
			var delay := smoothstep(lane * 0.34, 0.65 + lane * 0.35, spread)
			var angle := lerpf(1.32 + lane * 0.31, -0.37 + lane * 1.51, delay)
			angle += 0.095 * sin(5.1 * t - 2.6 * lane) + 0.73 * beat * (1.0 - 0.54 * lane)
			var length := (375.0 - 119.0 * lane) * (0.29 + 0.71 * spread)
			var org := wrist.lerp(elbow, lane * 0.87)
			var bone := mirror * Transform2D(angle, org)
			var color := Color(1.22 - 0.36 * lane, 1.03 - 0.41 * lane, 0.84 - 0.37 * lane, alpha)
			var ratio := length / 1474.0
			c.draw_set_transform_matrix(bone)
			c.draw_texture_rect_region(WING, Rect2(-Vector2(57, 245) * ratio, PRIM.size * ratio), PRIM, color)
		for k in range(5, -1, -1):
			var lane := k / 5.0
			var angle := arch + 0.17 + lane * (0.42 + 1.30 * spread) + 0.095 * sin(t * 5.1 - lane * 2.4)
			var bone := mirror * Transform2D(angle, elbow * (0.39 + 0.32 * (1.0 - lane)))
			var ratio := (146.0 + spread * (170 - 65 * lane)) / 1474.0
			c.draw_set_transform_matrix(bone)
			c.draw_texture_rect_region(WING, Rect2(-Vector2(57, 187) * ratio, SEC.size * ratio), SEC, Color(1.1, 0.92, 0.76, alpha))
		c.draw_set_transform_matrix(mirror * Transform2D(arch + 0.32, Vector2.ZERO))
		c.draw_texture_rect_region(WING, Rect2(-19, -55, 223, 109), JOINT, Color(1, 1, 1, alpha))
	c.draw_set_transform(Vector2.ZERO)
