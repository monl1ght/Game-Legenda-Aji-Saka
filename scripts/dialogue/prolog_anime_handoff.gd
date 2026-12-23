extends Node2D
## The hilt and the hand around it always share a drawing and a rigid transform.
## No cross-fade between different sets of fingers.
const START := 14.82
const END := 18.18
const PALM := "res://assets/cinematics/prolog_anime/handoff_open.png"
const CURL := "res://assets/cinematics/prolog_anime/handoff_curl.png"
const GRIP := "res://assets/cinematics/prolog/handoff_contact.png"
const RELEASE := "res://assets/cinematics/prolog/handoff_release.png"
const PLATES := [PALM, CURL, GRIP, RELEASE]
const CENTER := Vector2(640,360)
# Contour runs through transparent space between Aji's sleeve and the gold tip.
const SUPPORT := [Vector2(0,0),Vector2(234,0),Vector2(240,565),
	Vector2(820,631),Vector2(828,941),Vector2(0,941)]
const OBJECT := [Vector2(234,0),Vector2(1672,0),Vector2(1672,941),
	Vector2(828,941),Vector2(820,631),Vector2(240,565)]
# The thumb points toward the camera. Pass it in front of the wood and leave
# the other fingertips on the far side of the scabbard until they drop clear.
const THUMB := [Vector2(402,656),Vector2(633,656),Vector2(631,716),
	Vector2(584,735),Vector2(526,738),Vector2(470,797),Vector2(402,774)]
var plates: RefCounted

var _elapsed := 0.

func compose(clock: float) -> void:
	visible = clock >= START and clock < END
	if visible:
		_elapsed = clock - START
		for path: String in PLATES:
			plates.texture(path)
		queue_redraw()

func _draw() -> void:
	var t := _elapsed
	if t < 0.86:
		# Tight on Dora's thumb. Only the end of the sheath and his forearm fit
		# this lens. Register the three finger positions on the gold ferrule.
		var settle := smoothstep(0.0,0.54,t)
		var lens := 1.318 - 0.078*smoothstep(0.25,0.86,t)
		var anchor := Vector2(1159,489)
		var cel: Texture2D = plates.texture(PALM)
		if t >= 0.53:
			cel = plates.texture(GRIP)
		elif t >= 0.385:
			cel = plates.texture(CURL)
			anchor.x -= 1.
		var take := Vector2(655+54*settle,349+14*settle+4*sin(PI*smoothstep(0.38,0.72,t)))
		draw_set_transform(take-anchor*lens,0.,Vector2.ONE*lens)
		draw_texture(cel,Vector2.ZERO)
		return

	# Release is one illustration with two independent, intact silhouettes.
	# Keep contact until Dora has closed his fingers and levelled the weight.
	var support := smoothstep(0.87,1.36,t)
	var release := smoothstep(1.38,2.32,t)
	var lift := smoothstep(1.71,3.13,t)
	var camera := smoothstep(0.86,3.5,t)
	var scale_px := lerpf(1.025,0.889,camera)
	var framing := Vector2(975.-100.*camera,505.+20.*camera)
	var origin := CENTER-framing*scale_px
	var elbow := Vector2(-55,441)
	var wrist_angle := lerpf(-0.202,-0.197,support)+0.207*release
	var wrist := Vector2(-69.*release,-12.+6.*support+32.*release)
	_piece(SUPPORT,origin,scale_px,elbow,wrist_angle,wrist)
	var grip := Vector2(1310,530)
	var pitch := -0.017+0.014*support+0.061*lift
	_piece(OBJECT,origin,scale_px,grip,pitch,Vector2(78.*lift,7.*support-42.*lift))
	_piece(THUMB,origin,scale_px,elbow,wrist_angle,wrist)

func _piece(outline: Array, origin: Vector2, ratio: float, pivot: Vector2,
		angle: float, offset: Vector2) -> void:
	var release_plate := plates.texture(RELEASE) as Texture2D
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for point: Vector2 in outline:
		points.append(origin+(pivot+(point-pivot).rotated(angle)+offset)*ratio)
		uv.append(point/release_plate.get_size())
	draw_colored_polygon(points,Color.WHITE,uv,release_plate)
