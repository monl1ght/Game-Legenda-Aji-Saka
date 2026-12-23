extends "res://scripts/dialogue/prolog_cinematic.gd"
## Alternate edit. The original narration clock drives both the stage and the new cuts.

const Inserts := preload("res://scripts/dialogue/prolog_anime_inserts.gd")
const Acting := preload("res://scripts/dialogue/prolog_anime_acting.gd")
var _inserts: Inserts
var _performance: Acting

func _build_subtitle_overlay() -> void:
	_inserts = Inserts.new()
	_inserts.plates = _plate_window
	add_child(_inserts)
	_performance = Acting.new()
	_performance.plates = _plate_window
	add_child(_performance)
	super._build_subtitle_overlay()
	_sub_label.size.x = 648.0
	_sub_label.position.x = (FRAME.x - _sub_label.size.x) * 0.5
	_sub_label.add_theme_font_size_override("font_size", 25)

func _update_transition() -> void:
	# The anime reverse shots and the eye-line match at the door need clean cuts.
	super._update_transition()
	if _incoming_shot not in [9, 10]:
		_incoming_shot = -1

func _render_timeline(clock: float) -> void:
	super._render_timeline(clock)
	var t := position_seconds
	var stage_needed := _inserts.compose(t, _mote_tex, _shadow_dark)
	_stage_main.visible = stage_needed
	_grade_rect.visible = stage_needed
	_incoming_group.visible = stage_needed and _incoming_shot >= 0
	if _performance.compose(t):
		_inserts.hide()
		_stage_main.show()
		if t < Acting.Handoff.END:
			_stage_main.render_shot(4, Acting.Handoff.START)
		_stage_main.grip_rect.hide()
		_stage_main.actor_hero.hide()
		_stage_main.fg_fx_layer.hide()
		return
	_inserts.show()
	_stage_main.fg_fx_layer.show()
	if not stage_needed:
		return
	if t >= 4.30 and t < 6.90:
		_stage_main.render_shot(0, t)
	elif t >= 11.49 and t < 14.82:
		if t >= 13.64:
			_pair_pose("acting/keris_reach" if t < 13.81 else "keris_gift")
	elif t >= 23.66 and t < 25.37:
		_stage_main.render_shot(3, t)
		_pair_pose("acting/keris_withdraw" if t < 24.13 else "keris_after")
	elif t >= 45.24 and t < 46.90:
		_stage_main.render_shot(11, t)

func _lookahead_paths(clock: float, paths: Array[String]) -> void:
	super._lookahead_paths(clock, paths)
	_anime_paths_after(clock, paths)

func _anime_paths_after(clock: float, paths: Array[String]) -> void:
	Inserts.add_next_paths(clock, paths)
	Acting.add_next_paths(clock, paths)
	if clock >= 11.49 and clock < 13.64:
		paths.append(ART + "acting/keris_reach.png")
	elif clock >= 13.64 and clock < 13.81:
		paths.append(ART + "keris_gift.png")
	elif clock >= 20.62 and clock < 23.66:
		paths.append(ART + "acting/keris_withdraw.png")
	elif clock >= 23.66 and clock < 24.13:
		paths.append(ART + "keris_after.png")

func _pair_pose(id: String) -> void:
	# All four cels share a floor mark. Preserve the height of the actors as their arms move.
	var actor := _stage_main.actor_hero
	actor.texture = _get_tex(id)
	var unit := 375.0 / actor.texture.get_height()
	actor.scale = Vector2.ONE * unit
	actor.position = Vector2(655.0 - actor.texture.get_width() * unit * 0.5, 181.0)

func _camera_for_shot(shot: int, t: float) -> Transform2D:
	# Pin a point in stage space to the composition while changing the lens.
	var focus := FRAME * 0.5
	var lens: float
	match shot:
		0:
			focus = Vector2(602, 367)
			lens = 1.23
		2:
			focus = Vector2(637, 330)
			lens = 1.46
		3:
			focus = Vector2(656, 328)
			lens = 1.84
			if t > 20.0:
				focus = Vector2(660, 309)
				lens = 1.88
		4, 5, 6:
			lens = 1.13
		7:
			focus = Vector2(644, 370)
			lens = 1.15
		8:
			focus = Vector2(770, 433)
			lens = 1.41
		9:
			var recoil := maxf(0.0, t - 39.04)
			var impact := sin(recoil * 63.0) * exp(-recoil * 12.0)
			focus = Vector2(839, 380 + 6.0 * impact)
			lens = 1.51
		10:
			focus = Vector2(640, 380)
			lens = lerpf(1.08, 1.65, pow(smoothstep(41.43, 45.24, t), 1.65))
		11:
			focus = Vector2(638, 362)
			lens = 1.39
		12:
			focus = Vector2(552, 439)
			lens = 1.42
		_:
			return super._camera_for_shot(shot, t)
	return Transform2D(Vector2(lens, 0), Vector2(0, lens), FRAME * 0.5 - focus * lens)
