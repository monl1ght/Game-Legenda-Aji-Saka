extends RefCounted
## The camera moves the arena. Sembada stays on his battle mark, even across cuts.
const REACTION := preload("res://assets/ui/battle/padhajayanya/reaksi.png")
const CEL := [
	Rect2(1,1,503,526),Rect2(516,1,507,526),Rect2(4,540,484,483),
	Rect2(491,540,532,483),Rect2(2,1044,506,491),Rect2(513,1044,510,491)]
const FEET := [Vector2(252,506),Vector2(760,504),Vector2(261,1005),
	Vector2(735,1005),Vector2(252,1512),Vector2(751,1512)]
const CAST_MARK := Vector2(840, 638)
const CAST_ZOOM := 2.33
const FRAME := Vector2(1280,720)
var sprite: TextureRect
var stage: Control
var _root: Control
var _marker: Control
var _tint: Color
var _marker_tint: Color
var _initial_pos: Vector2
var _initial_scale: Vector2
var _initial_pivot: Vector2
var _foot: Vector2
var _source: Vector2
var _reaction: Sprite2D
var _playing := false
var _reacting := false
var _push := Vector2.ZERO
var absorbed := [0,0]
var blocked := [false,false]
var struck := [false,false]

func bind(unit: Dictionary, _stats: Dictionary, _power: int) -> void:
	sprite=unit.sprite
	_root=unit.root
	stage=_root.get_parent()
	_marker=unit.marker
	_marker_tint=_marker.self_modulate
	_marker.self_modulate=Color(_marker_tint,0.)
	_initial_pos=stage.position
	_initial_scale=stage.scale
	_initial_pivot=stage.pivot_offset
	_foot=_root.position+Vector2(_root.size.x*.5,_root.size.y)
	_tint=sprite.self_modulate
	_playing=true
	_reaction=Sprite2D.new()
	_reaction.name="ReaksiPamor"
	_reaction.z_as_relative=false
	# The snout, keris trail and contact sparks must overlap the recoil.
	_reaction.z_index=579
	_reaction.texture=REACTION
	_reaction.centered=false
	_reaction.region_enabled=true
	_reaction.region_filter_clip_enabled=true
	_reaction.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_reaction.hide()
	_root.add_child(_reaction)

func register_caster(actor: TextureRect) -> void:
	var local:=stage.get_global_transform_with_canvas().affine_inverse()*actor.get_global_transform_with_canvas()
	_source=local*(Vector2(.44375 if actor.flip_h else .55625,.985)*actor.size)

func resolve(i: int, loss: int, spent: int) -> void:
	struck[i]=true
	blocked[i]=loss==0
	absorbed[i]=spent

func ground() -> Vector2:
	return stage.get_transform()*_foot

func origin() -> Vector2:
	return stage.get_transform()*_source

func contact() -> Vector2:
	return stage.get_transform()*(_foot - Vector2(0, _root.size.y * 0.50) + _push)

func zoom() -> float:
	return stage.scale.x

func _reset_camera() -> void:
	stage.pivot_offset=_initial_pivot
	stage.scale=_initial_scale
	stage.position=_initial_pos

func _end_reaction() -> void:
	if not _reacting: return
	_reacting=false
	_push = Vector2.ZERO
	if is_instance_valid(_reaction): _reaction.hide()
	if is_instance_valid(sprite): sprite.self_modulate=_tint

func restore() -> void:
	if not _playing: return
	if is_instance_valid(sprite) and not _reacting: sprite.self_modulate = _tint
	_playing=false
	_end_reaction()
	if is_instance_valid(stage): _reset_camera()
	if is_instance_valid(_marker): _marker.self_modulate=_marker_tint
	if is_instance_valid(_reaction):
		_reaction.hide()
		_reaction.queue_free()

# Only replace the idle drawing AFTER contact. Recoil is local to the unit's
# own feet. Neither the battle root nor the target's home position ever moves.
func _react(age: float, down: bool) -> void:
	if age < 0.0 or age >= 1.04 or not struck[0]:
		_end_reaction()
		return
	if not _reacting:
		_tint = sprite.self_modulate
		_reacting = true
	sprite.self_modulate = Color(_tint, 0.0)
	# Both damage ticks belong to the same recoil. A partial shield can
	# absorb the wavefront and then break under the dragon's momentum.
	var guard: bool = blocked[0] and (not struck[1] or blocked[1])
	var recoil_age := age - 0.15 if blocked[0] and not guard else age
	var k := 1
	if guard:
		k = 1 if age < 0.52 else 0
	elif recoil_age < 0.19:
		k = 2
	elif recoil_age < 0.45:
		k = 3
	elif recoil_age < 0.68 or down:
		k = 4
	else:
		k = 5
	var weight := smoothstep(0.046, 0.22, recoil_age) * (1.0 - smoothstep(0.32, 0.92, recoil_age))
	var lift := 0.0 if guard else 23.0 * sin(PI * smoothstep(0.05, 0.56, recoil_age))
	var flash := 1.0 - smoothstep(0.0, 0.16, recoil_age)
	_reaction.region_rect = CEL[k]
	_reaction.offset = CEL[k].position - FEET[k]
	_reaction.scale = Vector2.ONE * (_root.size.y / 438.0)
	_reaction.position = _foot - _root.position - Vector2((4.0 if guard else 22.0) * weight, 1.0 + lift)
	_reaction.rotation = -0.095 * weight
	# The pressure point rides the chest and the spear, including the secondary lift.
	var carry := smoothstep(0.0, 0.11, age)
	var settle := 1.0 - smoothstep(0.36, 0.60, age)
	_push = Vector2(-36.0 * weight, -lift - 9.0 * carry) * settle
	if guard:
		_push = Vector2(2.0, -5.0) * carry * settle
	var tint := Color(1.28, 1.95, 2.58) if guard else Color(1.71, 1.24, 1.02)
	var opacity := 1.0 - smoothstep(0.42, 0.77, age) if down else 1.0
	_reaction.self_modulate = Color(Color.WHITE.lerp(tint, flash), opacity)
	_reaction.show()

# Move the entire arena. The leading edge of the cut and both characters
# use this transform, so the defender can enter frame through camera motion.
func update(time: float, age: float, follow: float, down: bool) -> void:
	if not _playing:
		return
	# Catch the light from the moving blade on the original idle sprite.
	if age < 0.0:
		var glow := smoothstep(-0.89, -0.04, age)
		sprite.self_modulate = _tint * Color.WHITE.lerp(Color(1.74, 1.40, 1.21), glow)
	elif not _reacting and age < 1.04:
		sprite.self_modulate = _tint
	_react(age, down)
	if time >= 17.74:
		_reset_camera()
		return
	var focus := _source.lerp(_foot, follow)
	var mark := CAST_MARK.lerp(Vector2(425, 562), follow)
	var magnification := lerpf(CAST_ZOOM, 2.63, follow)
	var recoil := Vector2.ZERO
	if age >= 0.0 and age < 0.44:
		var strength := 10.0 if blocked[0] else 17.0
		recoil = Vector2(sin(74.0 * age), -sin(57.0 * age)) * strength * exp(-9.6 * age)
		magnification += 0.21 * sin(16.0 * age) * exp(-7.2 * age)
	# The same shot widens to catch Dora's landing on his original side.
	var wide := smoothstep(0.91, 1.67, age)
	var settle := smoothstep(16.76, 17.74, time)
	magnification = lerpf(lerpf(magnification, 1.46, wide), 1.0, settle)
	mark = mark.lerp(Vector2(205, 518), wide).lerp(_foot, settle)
	stage.pivot_offset = Vector2.ZERO
	stage.scale = Vector2.ONE * magnification
	var corner := mark - focus * magnification + recoil
	stage.position = corner.clamp(FRAME * (1.0 - magnification), Vector2.ZERO)