extends CanvasLayer
## Autoload SceneManager: transisi scene sinematis, kartu judul babak, dan pengendali Pause Menu global.

const PauseMenuScript = preload("res://scripts/ui/pause_menu.gd")
const UITheme = preload("res://scripts/ui/ui_theme.gd")
const TransitionResourceLoader = preload("res://scripts/managers/transition_resource_loader.gd")

class ScenePreparation:
	var packed: PackedScene
	var resources: Array[Resource] = []
	var done := false

var _fade_rect: ColorRect
var _card_root: Control
var _card_title: Label
var _card_sub: Label
var _card_line: Control
var _busy := false
var _pause_menu: Control = null
var allow_pause := false
var transition_resources := TransitionResourceLoader.new()

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(transition_resources)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.04, 0.03, 0.025, 0.0)
	_fade_rect.size = Vector2(1280, 720)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)

	_card_root = Control.new()
	_card_root.size = Vector2(1280, 720)
	_card_root.visible = false
	_card_root.modulate.a = 0.0
	_card_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_card_root)

	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.04, 0.035, 0.96)
	bg.size = Vector2(1280, 720)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_root.add_child(bg)

	var vb := VBoxContainer.new()
	vb.position = Vector2(140, 265)
	vb.size = Vector2(1000, 190)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	_card_root.add_child(vb)

	_card_title = Label.new()
	_card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_title.add_theme_font_size_override("font_size", 24)
	_card_title.add_theme_color_override("font_color", UITheme.COL_GOLD)
	vb.add_child(_card_title)

	var div_center := CenterContainer.new()
	_card_line = UITheme.make_ornament_divider(340.0, UITheme.COL_GOLD_DIM)
	div_center.add_child(_card_line)
	vb.add_child(div_center)

	_card_sub = Label.new()
	_card_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_sub.add_theme_font_size_override("font_size", 46)
	_card_sub.add_theme_color_override("font_color", UITheme.COL_IVORY)
	vb.add_child(_card_sub)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		get_viewport().set_input_as_handled()
		var sm := get_node_or_null("/root/SaveManager")
		if sm:
			sm.settings["fullscreen"] = not bool(sm.settings.get("fullscreen", true))
			sm.save_settings()
		return
	if event.is_action_pressed("ui_cancel") and allow_pause and not _busy:
		get_viewport().set_input_as_handled()
		toggle_pause()

func toggle_pause() -> void:
	if _pause_menu != null and is_instance_valid(_pause_menu):
		close_pause()
		return
	get_tree().paused = true
	_pause_menu = PauseMenuScript.new()
	add_child(_pause_menu)

func close_pause() -> void:
	if _pause_menu != null and is_instance_valid(_pause_menu):
		_pause_menu.queue_free()
		_pause_menu = null
	get_tree().paused = false

func is_transitioning() -> bool:
	return _busy

func _prepare_scene(scene_path: String, preparation: ScenePreparation) -> void:
	var request_owner_id := preparation.get_instance_id()
	if ResourceLoader.exists(scene_path) and transition_resources.request(request_owner_id, scene_path, "PackedScene"):
		while transition_resources.status(request_owner_id, scene_path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
		preparation.packed = transition_resources.take(request_owner_id, scene_path) as PackedScene
	if preparation.packed != null:
		var state := preparation.packed.get_state()
		var paths: Array[String] = []
		var property_count := state.get_node_property_count(0) if state.get_node_count() > 0 else 0
		for index in property_count:
			if state.get_node_property_name(0, index) == &"script":
				var script := state.get_node_property_value(0, index) as Script
				if script != null and script.has_method("transition_dependencies"):
					for path: String in script.call("transition_dependencies"):
						if not paths.has(path) and ResourceLoader.exists(path) and transition_resources.request(request_owner_id, path):
							paths.append(path)
				break
		while not paths.is_empty():
			for index in range(paths.size() - 1, -1, -1):
				var path := paths[index]
				if transition_resources.status(request_owner_id, path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
					var resource := transition_resources.take(request_owner_id, path)
					if resource != null:
						preparation.resources.append(resource)
					paths.remove_at(index)
			if not paths.is_empty():
				await get_tree().process_frame
	preparation.done = true

func transition_to(scene_path: String, card_title: String = "", card_sub: String = "", pauseable: bool = true, instant_fade: bool = false) -> void:
	if _busy:
		return
	_busy = true
	close_pause()

	var preparation := ScenePreparation.new()
	_prepare_scene(scene_path, preparation)

	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	if instant_fade:
		_fade_rect.color.a = 1.0
	else:
		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.32).set_trans(Tween.TRANS_SINE)
		await tw.finished

	if not card_title.is_empty():
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx("gong", 0.0)
		_card_title.text = card_title
		_card_sub.text = card_sub
		_card_root.visible = true
		_card_root.modulate.a = 0.0
		_card_root.pivot_offset = Vector2(640, 360)
		_card_root.scale = Vector2(0.97, 0.97)
		var tc_in := create_tween().set_parallel(true)
		tc_in.tween_property(_card_root, "modulate:a", 1.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tc_in.tween_property(_card_root, "scale", Vector2.ONE, 2.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await get_tree().create_timer(2.10, true).timeout
		var tc_out := create_tween()
		tc_out.tween_property(_card_root, "modulate:a", 0.0, 0.42).set_trans(Tween.TRANS_SINE)
		await tc_out.finished
		_card_root.visible = false

	while not preparation.done:
		await get_tree().process_frame
	var previous_allow_pause := allow_pause
	allow_pause = pauseable
	var error := ERR_CANT_OPEN
	if preparation.packed != null:
		error = get_tree().change_scene_to_packed(preparation.packed)
	if error != OK and ResourceLoader.exists(scene_path):
		error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		allow_pause = previous_allow_pause
		push_warning("SceneManager: %s (%s)" % [scene_path, error_string(error)])

	await get_tree().process_frame
	await get_tree().process_frame
	var destination := get_tree().current_scene
	if error == OK and destination != null and destination.scene_file_path == scene_path and destination.has_method("prepare_before_reveal"):
		destination.call("prepare_before_reveal")
		while is_instance_valid(destination) and destination.is_inside_tree() and not bool(destination.call("is_ready_for_reveal")):
			await get_tree().process_frame
	preparation.resources.clear()
	preparation.packed = null

	var tw2 := create_tween()
	tw2.tween_property(_fade_rect, "color:a", 0.0, 0.38).set_trans(Tween.TRANS_SINE)
	await tw2.finished
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
