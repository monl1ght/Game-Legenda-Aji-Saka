extends RefCounted
## Tracks for Medang actors: standalone 244x416 cel textures synced to subpixel Sprite2D motion & shadows.

const ART := "res://assets/cinematics/prolog/acting/"
const CEL_SIZE := Vector2i(244, 416)
const CEL_SIZE_F := Vector2(244.0, 416.0)
const FOOT_ORIGIN := Vector2(122.0, 393.0)
const CEL_SECONDS := 0.110
const WALK_CELS := 8
const MARKS := {
	8: [Vector2(945.0, 796.0), Vector2(1131.0, 809.0)],
	12: [Vector2(486.0, 842.0), Vector2(620.0, 844.0)],
	13: [Vector2(486.0, 842.0), Vector2(620.0, 844.0)],
}
const CAST := ["sembada", "aji"]
const CONTACT_X := [
	[65.0, 126.0, 109.0, 83.0, 50.0, 119.0, 104.0, 76.0],
	[83.0, 132.0, 125.0, 100.0, 87.0, 123.0, 122.0, 129.0],
]
const REST_FEET := {
	8: [Vector2(66.0, 136.0), Vector2(89.0, 158.0)],
	12: [Vector2(68.0, 137.0), Vector2(92.0, 161.0)],
	13: [Vector2(68.0, 137.0), Vector2(92.0, 161.0)],
}

# Pre-sliced standalone textures keep UV 0..1 identical across walk frames and rest plates (no atlas bleed!).
var _walk_frames: Array = []
var _stand: Dictionary = {}
var plates: RefCounted

static func add_paths_for_shot(shot: int, paths: Array[String]) -> void:
	if not MARKS.has(shot):
		return
	var place := "desa" if shot >= 12 else "sawah"
	for actor: String in CAST:
		paths.append(ART + place + "_" + actor + "_rest.png")
		if shot == 8:
			paths.append(ART + actor + "_walk.png")

func retain_shots(sawah: bool, desa: bool) -> void:
	if not sawah:
		_walk_frames.clear()
		_stand.erase("sawah")
	if not desa:
		_stand.erase("desa")

func _ensure_walk() -> void:
	if not _walk_frames.is_empty():
		return
	for actor: String in CAST:
		var sheet_tex := plates.texture(ART + actor + "_walk.png") as Texture2D
		var sheet_img := sheet_tex.get_image()
		var frames: Array[Texture2D] = []
		for i in WALK_CELS:
			@warning_ignore("integer_division")
			var rect := Rect2i(Vector2i((i % 4) * CEL_SIZE.x, (i / 4) * CEL_SIZE.y), CEL_SIZE)
			var sub_img := sheet_img.get_region(rect)
			frames.append(ImageTexture.create_from_image(sub_img))
		_walk_frames.append(frames)

func _ensure_stand(place: String) -> void:
	if _stand.has(place):
		return
	var rest: Array[Texture2D] = []
	for actor: String in CAST:
		rest.append(plates.texture(ART + place + "_" + actor + "_rest.png") as Texture2D)
	_stand[place] = rest

func release() -> void:
	_walk_frames.clear()
	_stand.clear()

func _compute_actor_state(i: int, shot: int, t: float, stage: Rect2) -> Dictionary:
	var dusk := shot >= 12
	var place := "desa" if dusk else "sawah"
	_ensure_stand(place)
	if not dusk:
		_ensure_walk()
	var scale_to_stage := stage.size.x / 1672.0
	var lead := i == 1
	var plate: Texture2D = _stand[place][i]
	var origin: Vector2 = MARKS[shot][i]

	if shot == 12:
		# Shot 12: kedua tokoh berdiri waspada di ambang desa berpintu tertutup.
		var area := Rect2(stage.position + origin * scale_to_stage - FOOT_ORIGIN * scale_to_stage, CEL_SIZE_F * scale_to_stage)
		return {
			"dusk": true,
			"actor_scale": scale_to_stage,
			"plate": plate,
			"moving": false,
			"cel_index": 0,
			"draw_area": area,
			"motion": 7,
			"travel_w": 0.0,
			"steps": Vector2.ZERO,
		}

	if shot == 13:
		# Shot 13: kelanjutan halus langsung dari Shot 12 (tanpa lompatan pose!) — hanya Aji melangkah maju tenang 60 FPS.
		var step_p := smoothstep(0.10, 1.45, t) if lead else 0.0
		var shift := Vector2(36.0, -8.0) * step_p
		var actor_scale := scale_to_stage * lerpf(1.0, 0.976, step_p)
		var area := Rect2(stage.position + (origin + shift) * scale_to_stage - FOOT_ORIGIN * actor_scale, CEL_SIZE_F * actor_scale)
		var l_phase := smoothstep(0.10, 0.82, t) if lead else 0.0
		var r_phase := smoothstep(0.65, 1.42, t) if lead else 0.0
		return {
			"dusk": true,
			"actor_scale": actor_scale,
			"plate": plate,
			"moving": false,
			"cel_index": 0,
			"draw_area": area,
			"motion": 8 if lead else 7,
			"travel_w": 0.0,
			"steps": Vector2(l_phase, r_phase),
		}

	# Shot 8 (Medang Sawah Walk): 4 langkah tenang (3.52s) mengikuti narasi tanpa buru-buru
	var cycles := 4.0
	var start_delay := 0.14 if lead else 0.28
	var elapsed := t - start_delay
	var end := cycles * CEL_SECONDS * WALK_CELS
	var travel := _travel(elapsed, end) * (1.0 if lead else 0.94)
	var center := stage.position + (origin + travel) * scale_to_stage
	var step_shrink := smoothstep(0.0, maxf(end, 0.01), elapsed)
	var actor_scale := scale_to_stage * lerpf(1.0, 0.945, step_shrink)
	var moving := elapsed >= 0.0 and elapsed < end
	var cel_index := posmod(floori(maxf(elapsed, 0.0) / CEL_SECONDS), WALK_CELS)
	if moving:
		plate = _walk_frames[i][cel_index]
		# Walk cels sit slightly lower at crown than rest plate; align smoothly so settling onto rest never pops up!
		actor_scale *= 1.038
	var draw_size := CEL_SIZE_F * actor_scale
	var foot_pt := FOOT_ORIGIN * actor_scale
	var draw_area := Rect2(center - foot_pt, draw_size)
	return {
		"dusk": false,
		"actor_scale": actor_scale,
		"plate": plate,
		"moving": moving,
		"cel_index": cel_index,
		"draw_area": draw_area,
		"motion": 7,
		"travel_w": 1.0 if moving else 0.0,
		"steps": Vector2.ZERO,
	}

func apply_actors(sembada_spr: Sprite2D, sembada_mat: ShaderMaterial,
		aji_spr: Sprite2D, aji_mat: ShaderMaterial,
		shot: int, t: float, stage: Rect2, clock_s: float) -> void:
	var sprs := [sembada_spr, aji_spr]
	var mats := [sembada_mat, aji_mat]
	for i in CAST.size():
		var st := _compute_actor_state(i, shot, t, stage)
		var dusk: bool = st["dusk"]
		var moving: bool = st["moving"]
		var area: Rect2 = st["draw_area"]
		var tex: Texture2D = st["plate"]
		var spr: Sprite2D = sprs[i]
		var mat: ShaderMaterial = mats[i]
		spr.texture = tex
		spr.position = area.position
		spr.scale = area.size / tex.get_size()
		spr.modulate = Color(0.92, 0.94, 0.98) if (dusk and moving) else Color.WHITE
		mat.set_shader_parameter("motion", int(st["motion"]))
		mat.set_shader_parameter("time_in_shot", clock_s + float(i) * 1.15)
		mat.set_shader_parameter("travel", float(st["travel_w"]))
		mat.set_shader_parameter("steps", st["steps"])
		spr.visible = true

func paint_shadows(canvas: CanvasItem, shot: int, t: float, stage: Rect2, camera: Transform2D,
		contact: Texture2D, _clock_s: float = 0.0) -> void:
	for i in CAST.size():
		var st := _compute_actor_state(i, shot, t, stage)
		var dusk: bool = st["dusk"]
		var actor_scale: float = st["actor_scale"]
		var plate: Texture2D = st["plate"]
		var draw_area: Rect2 = st["draw_area"]
		var moving: bool = st["moving"]
		var cel_index: int = st["cel_index"]
		var planted_x := FOOT_ORIGIN.x
		if moving:
			planted_x = CONTACT_X[i][cel_index]
		var planted := draw_area.position + Vector2(planted_x, FOOT_ORIGIN.y - 1.2) * actor_scale
		_draw_moving_shadow(canvas, camera, plate, draw_area, planted, dusk)
		var contact_radius := Vector2(24.0, 10.0) * actor_scale
		if moving:
			canvas.draw_texture_rect(contact, Rect2(planted - contact_radius, contact_radius * 2.0), false)
		else:
			var feet: Vector2 = REST_FEET[shot][i]
			for x in [feet.x, feet.y]:
				var foot := draw_area.position + Vector2(x, FOOT_ORIGIN.y - 1.2) * actor_scale
				canvas.draw_texture_rect(contact, Rect2(foot - contact_radius, contact_radius * 2.0), false)

func _travel(t: float, end: float) -> Vector2:
	if end <= 0.0:
		return Vector2.ZERO
	var distance := clampf(t, 0.0, end)
	var settle_start := maxf(0.0, end - 0.55)
	if distance > settle_start:
		var span := maxf(0.01, end - settle_start)
		var coast := (distance - settle_start) / span
		distance = settle_start + span * (coast - 0.5 * coast * coast)
	return Vector2(62.0, -13.5) * distance

func _draw_moving_shadow(canvas: CanvasItem, camera: Transform2D, plate: Texture2D,
		draw_area: Rect2, center: Vector2, dusk: bool) -> void:
	var axis := Vector2(-0.20, -0.105) if dusk else Vector2(0.97, -0.232)
	var projection := Transform2D(Vector2(0.71, 0.0), axis, Vector2.ZERO)
	projection.origin = center - projection.basis_xform(center)
	canvas.draw_set_transform_matrix(camera * projection)
	canvas.draw_texture_rect(plate, draw_area, false, Color(0.08, 0.09, 0.16, 0.42) if dusk else Color(0.20, 0.15, 0.13, 0.54))
	canvas.draw_set_transform_matrix(camera)
