extends Node2D
## One continuous take. All joints are authored in the same 1672 x 941 drawing.
## The receiving palm comes from below. Its thumb passes in front of the sheath.
const Art := preload("res://scripts/dialogue/prolog_anime_handoff.gd")
const PALM := "res://assets/cinematics/amanat_r3/sangga.png"
const ROOT_ANCHOR := Vector2(883,590)
const HAND_BASE := Vector2(497,546)
const TOP_THUMB := [Vector2(391,239),Vector2(948,239),Vector2(948,672),
	Vector2(553,625),Vector2(602,448),Vector2(391,440)]
# The carved crosspiece lies in front of the wrist. Its left edge follows
# the vertical black line along the gold band in the original drawing.
const GUARD := [Vector2(1076,435),Vector2(1230,435),Vector2(1230,733),
	Vector2(1074,733),Vector2(1064,617),Vector2(1067,563),Vector2(1072,512),Vector2(1075,468)]
const JOINTS := preload("res://scripts/shaders/majeti_grip.gdshader")
const PALM_PASS := Color(0.,1.,1.)
var grip_material:=ShaderMaterial.new()
var elapsed := 0.
var sparkle: Texture2D
var plates: RefCounted
var _palm: Texture2D
var _release: Texture2D

func _init() -> void:
	grip_material.shader=JOINTS
	material=grip_material

func sample_at(t: float, glow: Texture2D) -> void:
	elapsed=t
	sparkle=glow
	_palm = plates.texture(PALM)
	_release = plates.texture(Art.RELEASE)
	# The fingers uncurl before contact. Then the thumb presses down before
	# Aji can let go. The same values are used on a seek and during playback.
	var open:=smoothstep(.44,1.88,t)
	var catch:=smoothstep(1.89,2.58,t)
	var tighten:=smoothstep(2.64,3.42,t)
	var seat:=smoothstep(3.52,4.52,t)
	grip_material.set_shader_parameter("finger_angle",.108-.173*open+.157*catch+.034*tighten-.016*seat)
	grip_material.set_shader_parameter("thumb_angle",.051+.079*open-.153*catch-.054*tighten+.012*seat)
	queue_redraw()

func release_plates() -> void:
	_palm = null
	_release = null

func _draw() -> void:
	var t:=elapsed
	# Acceleration, arrest, and the small amount of travel after the weight changes hands.
	var present:=smoothstep(-.34,2.17,t)
	var offer_arc:=sin(PI*present)
	var settle:=smoothstep(2.46,2.97,t)
	var draw_in:=smoothstep(3.36,5.06,t)
	# Clear the guard first, then lift. The supporting thumb never crosses the hilt.
	var reach:=smoothstep(.15,1.57,t)
	var lift:=smoothstep(.74,2.24,t)
	var load_weight:=smoothstep(2.24,2.59,t)
	var release:=smoothstep(2.63,4.37,t)
	var accept:=smoothstep(3.06,5.83,t)
	var pull:=smoothstep(1.81,4.62,t)
	var camera:=Vector2(582.+279.*pull+25.*accept,517.+14.*load_weight-15.*accept)
	var ratio:=lerpf(1.245,.986,pull)
	var origin:=Vector2(640.,360.)-camera*ratio
	var theta:=-.026+.023*present+.054*accept+.018*offer_arc-.012*(load_weight-settle)
	var travel:=Vector2(-83.*(1.-present)+77.*accept,-30.*(1.-present)-19.*offer_arc+14.*load_weight-7.*settle-52.*accept-8.*(draw_in-accept))
	var grip:=Vector2(1310.,530.)
	var contact:=grip+(ROOT_ANCHOR-grip).rotated(theta)+travel
	var arc:=sin(PI*lift)
	var wrist:=contact+Vector2(598.*(1.-reach)-16.*arc,292.*(1.-lift)+13.*arc)
	var angle:=.33-.16*lift+theta-.086*arc+.028*(load_weight-settle)-.042*draw_in
	var size_px:=.404
	var offset:=wrist-HAND_BASE.rotated(angle)*size_px
	var hand_transform:=Transform2D(angle,origin+offset*ratio).scaled_local(Vector2.ONE*ratio*size_px)
	var arm_angle:=-.209+.268*release-.052*sin(PI*release)+.012*offer_arc
	var elbow:=Vector2(-55.,441.)
	var left_anchor:=Vector2(528,731)
	var left_target:=grip+(Vector2(567.,600.)-grip).rotated(theta)+travel
	var left:=left_target-(elbow+(left_anchor-elbow).rotated(arm_angle))
	left+=Vector2(-255.*release-165.*accept,29.*release+52.*accept+41.*sin(PI*release))
	var arm_transform:=Transform2D(arm_angle,origin+(elbow+left-elbow.rotated(arm_angle))*ratio).scaled_local(Vector2.ONE*ratio)
	var prop_transform:=Transform2D(theta,origin+(grip+travel-grip.rotated(theta))*ratio).scaled_local(Vector2.ONE*ratio)
	_piece(Art.SUPPORT,_release,arm_transform)
	draw_set_transform_matrix(hand_transform)
	# Keep the entire palm at one scale. Extend only the sleeve-free forearm
	# beyond the shot edge, preserving the shared UV boundary at the wrist.
	draw_texture_rect_region(_palm,Rect2(0,0,960,941),Rect2(0,0,960,941),PALM_PASS)
	draw_texture_rect_region(_palm,Rect2(960,0,1330,941),Rect2(960,0,712,941))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_piece(Art.OBJECT,_release,prop_transform)
	_piece(TOP_THUMB,_palm,hand_transform)
	_piece(GUARD,_release,prop_transform)
	_piece(Art.THUMB,_release,arm_transform)
	var glint:=sin(PI*smoothstep(1.7,2.98,t))
	if glint>.001:
		var at:=prop_transform*Vector2(1043,477)
		draw_texture_rect(sparkle,Rect2(at-Vector2(71,71),Vector2(142,142)),false,Color(1.,.68,.24,.43*glint))
		draw_texture_rect(sparkle,Rect2(at-Vector2(108,3),Vector2(216,6)),false,Color(1.,.94,.72,.86*glint))

func _piece(outline: Array, tex: Texture2D, xf: Transform2D) -> void:
	var points:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for pt: Vector2 in outline:
		points.append(xf*pt)
		uv.append(pt/tex.get_size())
	draw_colored_polygon(points,PALM_PASS if tex==_palm else Color.WHITE,uv,tex)
