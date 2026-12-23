extends Node2D
## The fixed-camera handoff and the two reverse shots share the narration clock.
const Handoff := preload("res://scripts/dialogue/prolog_anime_handoff.gd")
const AJI := "res://assets/cinematics/prolog/aji_portrait.png"
const AJI_BLINK := "res://assets/cinematics/prolog/aji_portrait_blink.png"
const DORA := "res://assets/cinematics/prolog/dora_reaction.png"
const DORA_BLINK := "res://assets/cinematics/prolog/dora_reaction_blink.png"

var _clock := 0.0
var _handoff: Handoff
var plates: RefCounted

func _ready() -> void:
	_handoff = Handoff.new()
	_handoff.plates = plates
	add_child(_handoff)

static func add_paths(t: float, paths: Array[String]) -> void:
	if t >= Handoff.START and t < Handoff.END:
		paths.append_array(Handoff.PLATES)
	elif t >= Handoff.END and t < 20.62:
		paths.append_array([AJI, AJI_BLINK])
	elif t >= 20.62 and t < 23.66:
		paths.append_array([DORA, DORA_BLINK])

static func add_next_paths(t: float, paths: Array[String]) -> void:
	if t >= 11.49 and t < Handoff.START:
		paths.append_array(Handoff.PLATES)
	elif t >= Handoff.START and t < Handoff.END:
		paths.append_array([AJI, AJI_BLINK])
	elif t >= Handoff.END and t < 20.62:
		paths.append_array([DORA, DORA_BLINK])

func _plate(path: String) -> Texture2D:
	return plates.texture(path) as Texture2D

func compose(t: float) -> bool:
	_clock = t
	visible = t >= Handoff.START and t < 23.66
	_handoff.compose(t)
	if visible:
		if t >= Handoff.END:
			_plate(AJI if t < 20.62 else DORA)
			_plate(AJI_BLINK if t < 20.62 else DORA_BLINK)
		queue_redraw()
	return visible

func _draw() -> void:
	if _clock >= Handoff.END and _clock < 20.62:
		_draw_aji()
	elif _clock >= 20.62:
		_draw_dora()

func _draw_aji() -> void:
	var t := _clock
	var rise := smoothstep(18.40, 19.20, t)
	var breath := sin((t - 18.18) * 2.55)
	var eyes := _plate(AJI_BLINK) if t >= 18.54 and t < 18.66 else _plate(AJI)
	_portrait(_plate(AJI), eyes, Vector2(6, -5), 1.19, Vector2(548, 474),
		457, 559, lerpf(0.103, -0.071, rise), Vector2(6 * rise, -28 * rise + 3 * breath))

func _draw_dora() -> void:
	var t := _clock
	var nod := smoothstep(21.48, 21.81, t) - 0.84 * smoothstep(21.89, 22.28, t)
	var appeal := smoothstep(20.64, 21.08, t)
	var eyes := _plate(DORA_BLINK) if t >= 21.67 and t < 21.80 else _plate(DORA)
	_portrait(_plate(DORA), eyes, Vector2(479, -115), 0.96, Vector2(502, 520),
		520, 602, -0.041 * appeal - nod * 0.087, Vector2(-4 * appeal, -8 * appeal + 14 * nod))

func _portrait(body: Texture2D, head: Texture2D, origin: Vector2, magnification: float,
		pivot: Vector2, base_line: int, head_line: int, angle: float, offset: Vector2) -> void:
	var tint := Color(1.0, 0.98, 0.93)
	# The mesh blends the head joint into the collar, keeping the painted outline continuous.
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	const COLUMNS := 8
	const ROWS := 18
	for y in ROWS + 1:
		for x in COLUMNS + 1:
			var uv := Vector2(float(x) / COLUMNS, float(y) / ROWS)
			var p := uv * body.get_size()
			var neck := 1.0 - smoothstep(float(base_line) - 48.0, float(head_line) + 23.0, p.y)
			var posed := (p - pivot).rotated(angle) + pivot + offset
			points.append(origin + p.lerp(posed, neck) * magnification)
			uvs.append(uv)
			if y < ROWS and x < COLUMNS:
				var a := y * (COLUMNS + 1) + x
				var below := a + COLUMNS + 1
				indices.append_array(PackedInt32Array([a, a + 1, below, a + 1, below + 1, below]))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points,
		PackedColorArray([tint]), uvs, PackedInt32Array(), PackedFloat32Array(), head.get_rid())
