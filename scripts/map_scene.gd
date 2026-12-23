extends Control
## Peta Perjalanan Nusantara — Living Cartographic World Map menggunakan aset resmi map.zip.
## Fitur visual: laut perkamen berkilau (shader gelombang), pulau berbayangan lembut, kapal &
## naga laut bergoyang, awan + bayangan awan melintas, jalur perjalanan animatif, pion wayang
## Aji Saka, partikel cahaya emas, dan bingkai batik kawung di tepi layar.
## Fitur UX: overview seluruh Nusantara sejak awal (zero blind zoom), semua 8 titik terlihat jelas
## dengan kode level & lencana tipe, kartu detail auto-side agar tidak menutupi node, zoom/pan bebas,
## serta tombol tujuan 1-klik di bagian bawah.

const Aksara = preload("res://scripts/aksara.gd")
const MapNode = preload("res://scripts/map_node.gd")
const UITheme = preload("res://scripts/ui/ui_theme.gd")
const PATH_KITAB := "res://scripts/ui/kitab_overlay.gd"
const PATH_SETTINGS := "res://scripts/ui/settings_overlay.gd"
const PATH_NEW_WORDS := "res://scripts/ui/new_words_modal.gd"
const PATH_MAP_COACH := "res://scripts/ui/map_onboarding_coach.gd"
const NODE_REWARD_TAHAP := {
	"n2_gerbang": 2,
	"n3_istana_cengkar": 3,
	"n5_majeti_reuni": 4,
}
const NODE_REWARD_WORDS := {
	2: ["saka", "tata", "rasa"],
	3: ["jaya", "pada", "nyawa"],
	4: ["jayabaya", "nagara", "raga"],
}
const SEA_SHIMMER_SHADER = preload("res://scripts/shaders/sea_shimmer.gdshader")
const LAND_SHADE_SHADER = preload("res://scripts/shaders/map_land_shade.gdshader")
const SUN_GLAZE_SHADER = preload("res://scripts/shaders/sun_glaze.gdshader")
const MAP_GRADE_SHADER = preload("res://scripts/shaders/map_grade.gdshader")

const TEX_SEA := "res://assets/map/map_sea.png"
const TEX_LAND := "res://assets/map/map_land.png"
const TEX_FRAME := "res://assets/map/map_frame.png"
const TEX_HUD_BANNER := "res://assets/ui/hud_map_banner.png"
const TEX_HUD_OBJECTIVE := "res://assets/ui/hud_map_objective.png"
const TEX_BTN_KITAB := "res://assets/ui/btn_kitab_aksara.png"
const TEX_BTN_PENGATURAN := "res://assets/ui/btn_pengaturan.png"
const TEX_BTN_EXIT := "res://assets/ui/btn_map_exit.png"
const TEX_SHIP := "res://assets/map/kapal.png"
const TEX_CLOUD := "res://assets/map/awan.png"
const TEX_COMPASS := "res://assets/map/kompas.png"
const TEX_GUNUNGAN := "res://assets/map/gunungan.png"
const TEX_SERPENT := "res://assets/map/monster_laut.png"
const AJI_DIR := "res://assets/aji/"

const PS := 0.125
const AJI_PIV := {"front": Vector2(216.4, 129.3), "back": Vector2(90.7, 126.9)}
const FOCUS_ZOOM := 1.32
const MIN_ZOOM := 1.0
const MAX_ZOOM := 1.65

static var _dot_tex_cache: ImageTexture = null

enum PropKind { STATIC, SHIP, SERPENT, COMPASS }

class MapProp:
	var node: Node2D
	var sprite: Sprite2D
	var base_pos: Vector2
	var kind: int = PropKind.STATIC
	var phase: float = 0.0

class DriftingCloud:
	var cloud: Sprite2D
	var shadow: Sprite2D
	var speed: float = 0.0
	var base_y: float = 0.0
	var half_w: float = 0.0

var _world: Control
var _sea_mat: ShaderMaterial
var _land_mat: ShaderMaterial
var _sun_mat: ShaderMaterial
var _grade_mat: ShaderMaterial
var _card_dim: ColorRect
var _card_dim_tw: Tween
var _static_path_layer: Control
var _active_path_layer: Control
var _active_leg_cache: Dictionary = {}
var _active_leg_valid: bool = false
var _active_c0: Vector2 = Vector2.ZERO
var _active_c1: Vector2 = Vector2.ZERO
var _active_c2: Vector2 = Vector2.ZERO
var _active_steps: int = 0
var _active_inv_steps: float = 0.0
var _active_glow_col: Color = Color.WHITE
var _active_dot_col: Color = Color.WHITE
var _label_layer: Control
var _am: Node = null
var _props: Array[MapProp] = []
var _clouds: Array[DriftingCloud] = []
var _views: Dictionary = {}
var _pawn: Control
var _pv: Node2D = null
var _pv_idle: Tween
var _pv_arms: Dictionary[String, Sprite2D] = {}

var _panel: PanelContainer
var _p_chapter: Label
var _p_type_badge: PanelContainer
var _p_type_lbl: Label
var _p_title: Label
var _p_glyph: Label
var _p_body: Label
var _p_buttons: VBoxContainer
var _title_lbl: Label
var _tinta_lbl: Label
var _lontar_lbl: Label
var _aksara_lbl: Label
var _progres_lbl: Label
var _goal_bar_lbl: Label
var _goal_bar_btn: TextureButton
var _btn_kitab: TextureButton
var _last_quiz_btn: Button = null
var _map_coach: Control = null
var _coach_step := ""
const QUIZ_TOTAL := 5
var _quiz_node_id := ""
var _quiz_questions: Array[Dictionary] = []
var _quiz_idx := 0
var _quiz_locked := false
var _quiz_token := 0
var _active_overlay: Control = null
var _toast_panel: PanelContainer
var _toast_lbl: Label
var _toast_tw: Tween

var _moving := false
var _selected_id := ""
var _t := 0.0
var _cam_scale := 1.0
var _cam_pos := Vector2.ZERO
var _cam_target_scale := 1.0
var _cam_target_pos := Vector2.ZERO
var _dragging := false
var _drag_last := Vector2.ZERO

static func transition_dependencies() -> Array[String]:
	return [
		TEX_SEA, TEX_LAND, TEX_FRAME, TEX_SHIP, TEX_CLOUD, TEX_COMPASS, TEX_GUNUNGAN, TEX_SERPENT,
		TEX_HUD_BANNER, TEX_HUD_OBJECTIVE, TEX_BTN_KITAB, TEX_BTN_PENGATURAN, TEX_BTN_EXIT,
		MapNode.TEX_AKTIF, MapNode.TEX_NORMAL, MapNode.TEX_SELESAI, MapNode.TEX_TERKUNCI,
		AJI_DIR + "body.png", AJI_DIR + "arm_back.png", AJI_DIR + "arm_front.png",
	]

func _ready() -> void:
	var gm := get_node_or_null("/root/Game")
	if gm:
		theme = gm.make_theme()
	var scm := get_node_or_null("/root/SceneManager")
	if scm:
		scm.allow_pause = true
	_am = get_node_or_null("/root/AudioManager")

	_play_map_music()

	# 1. Kontainer dunia peta (mendukung zoom & pan bebas tanpa memecah bingkai layar)
	_world = Control.new()
	_world.size = Vector2(1280, 720)
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world)

	# 1a. Layer Laut Perkamen Berkilau (shader gelombang lembut preloaded; tidak perlu backdrop overdraw jika laut tersedia)
	var has_sea := ResourceLoader.exists(TEX_SEA)
	if not has_sea:
		var backdrop := ColorRect.new()
		backdrop.color = Color(0.11, 0.09, 0.07)
		backdrop.size = Vector2(1280, 720)
		backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(backdrop)
		move_child(backdrop, 0)
	var sea := TextureRect.new()
	if has_sea:
		sea.texture = load(TEX_SEA)
	sea.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sea.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sea.stretch_mode = TextureRect.STRETCH_SCALE
	sea.size = Vector2(1280, 720)
	sea.z_index = 0
	sea.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sea_mat = ShaderMaterial.new()
	_sea_mat.shader = SEA_SHIMMER_SHADER
	sea.material = _sea_mat
	_world.add_child(sea)

	# 1b. Layer Daratan, Sungai, Danau, Desa, Pegunungan & Istana Medang Kamulan (relief + bayangan pantai)
	var land := TextureRect.new()
	if ResourceLoader.exists(TEX_LAND):
		land.texture = load(TEX_LAND)
	land.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	land.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	land.stretch_mode = TextureRect.STRETCH_SCALE
	land.size = Vector2(1280, 720)
	land.z_index = 1
	land.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_land_mat = ShaderMaterial.new()
	_land_mat.shader = LAND_SHADE_SHADER
	land.material = _land_mat
	_world.add_child(land)

	# 1c. Properti Hidup di Laut & Tepi Peta (kapal bergoyang, naga laut, kompas, gunungan)
	_build_living_props()

	# 1d. Label Kartografi Wilayah (Tanah Medang Kamulan, Pulau Majeti, Selat Nusantara)
	_label_layer = Control.new()
	_label_layer.size = Vector2(1280, 720)
	_label_layer.z_index = 2
	_label_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label_layer.draw.connect(_draw_region_labels)
	_world.add_child(_label_layer)

	# 1e. Jalur Perjalanan Terpisah: Statis (digambar ulang hanya saat progres berubah) & Aktif (1 leg beranimasi, di-batch via 1 tekstur titik!)
	_static_path_layer = Control.new()
	_static_path_layer.size = Vector2(1280, 720)
	_static_path_layer.z_index = 3
	_static_path_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_static_path_layer.draw.connect(_draw_static_paths)
	_world.add_child(_static_path_layer)

	_active_path_layer = Control.new()
	_active_path_layer.size = Vector2(1280, 720)
	_active_path_layer.z_index = 3
	_active_path_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_active_path_layer.draw.connect(_draw_active_path)
	_world.add_child(_active_path_layer)

	# 1f. Seluruh Titik Level Utama (ikon batik kawung + label permanen)
	for id in Game.get_all_map_node_ids():
		var d: Dictionary = Game.get_node_def(id)
		if d.is_empty():
			continue
		var mn := MapNode.new()
		mn.position = Vector2(d["pos"]) - Vector2(29.0, 29.0)
		mn.z_index = 5
		mn.configure(id, d)
		mn.pressed.connect(_on_node_pressed)
		mn.double_clicked.connect(_on_node_double_clicked)
		mn.locked_clicked.connect(_on_locked_node_clicked)
		_world.add_child(mn)
		_views[id] = mn

	if not Game.has_node_id(Game.current_node):
		Game.current_node = "n1_desa"

	# 1g. Pion Wayang Aji Saka berdiri rapi di samping titik aktif (tidak menutupi ikon!)
	_pawn = Control.new()
	_pawn.size = Vector2(40, 64)
	_pawn.z_index = 7
	_pawn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pawn.draw.connect(_draw_pawn_shadow)
	_pawn.position = _pawn_pos_for_node(Game.current_node)
	_world.add_child(_pawn)
	_build_pawn_sprite()

	# 1h. Awan Lukisan & Bayangan Awan Melintas Pelan di Langit Nusantara
	_build_drifting_clouds()

	# 1i. Bingkai Batik Kawung menempel langsung pada gulungan peta (_world) agar ikut bergerak & memudar saat zoom!
	if ResourceLoader.exists(TEX_FRAME):
		var frame := TextureRect.new()
		frame.texture = load(TEX_FRAME)
		frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.stretch_mode = TextureRect.STRETCH_SCALE
		frame.size = Vector2(1280, 720)
		frame.modulate = Color(0.92, 0.84, 0.68, 0.46)
		frame.z_index = 8
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_world.add_child(frame)

	# 2. Pendar Sinar Matahari di dalam ruang peta (_world z=4) + Partikel Debu Emas + Pass Color Grading & Vignette (z=11)
	var sun_glaze := ColorRect.new()
	sun_glaze.color = Color.WHITE
	sun_glaze.size = Vector2(1280, 720)
	sun_glaze.z_index = 4
	sun_glaze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sun_mat = ShaderMaterial.new()
	_sun_mat.shader = SUN_GLAZE_SHADER
	sun_glaze.material = _sun_mat
	_world.add_child(sun_glaze)

	_add_golden_dust_particles()

	var grade_rect := ColorRect.new()
	grade_rect.color = Color.WHITE
	grade_rect.size = Vector2(1280, 720)
	grade_rect.z_index = 11
	grade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grade_mat = ShaderMaterial.new()
	_grade_mat.shader = MAP_GRADE_SHADER
	grade_rect.material = _grade_mat
	add_child(grade_rect)

	_card_dim = ColorRect.new()
	_card_dim.color = Color(0.06, 0.035, 0.02, 0.24)
	_card_dim.size = Vector2(1280, 720)
	_card_dim.z_index = 21
	_card_dim.modulate.a = 0.0
	_card_dim.visible = false
	_card_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card_dim)

	# 4. Antarmuka HUD yang Ringkas, Bersih & Mudah Dipahami
	_build_top_hud()
	_build_bottom_objective_bar()
	_build_detail_card()
	_build_toast()

	_refresh_nodes()

	# Animasi masuk elegan: kamera membuka lembut dari 1.05x -> 1.0x penuh agar seluruh peta memukau!
	_cam_scale = 1.05
	_cam_pos = Vector2(-32.0, -18.0)
	_cam_target_scale = 1.0
	_cam_target_pos = Vector2.ZERO
	_apply_camera_immediate()

	# Jika baru kembali setelah menyelesaikan satu level -> tampilkan kartu perayaan & aksara baru setelah fade-in peta terbuka!
	if Game.last_result == "node_complete" and not Game.last_completed_node.is_empty():
		var nid := Game.last_completed_node
		Game.last_result = ""
		Game.last_completed_node = ""
		if nid == "n1_desa" and not bool(Game.story_flags.get("ch1_map_tutorial_done", false)):
			# Langsung putar panduan otomatis tanpa menunggu pemain menekan tombol kartu selesai!
			_coach_step = "open_kitab"
			call_deferred("_resume_ch1_tutorial_after_fade", true)
		elif scm != null and bool(scm.get("_busy")):
			call_deferred("_present_completion_after_fade", nid)
		else:
			_show_completion_card(nid)
	elif Game.cleared.has("n1_desa") and not Game.cleared.has("n2_gerbang") and not bool(Game.story_flags.get("ch1_map_tutorial_done", false)):
		_coach_step = "open_kitab"
		call_deferred("_resume_ch1_tutorial_after_fade", false)

func _resume_ch1_tutorial_after_fade(from_ch1_clear: bool = false) -> void:
	var scm := get_node_or_null("/root/SceneManager")
	while scm != null and is_instance_valid(scm) and bool(scm.get("_busy")):
		var fade: ColorRect = scm.get("_fade_rect")
		if fade != null and fade.color.a <= 0.14:
			break
		await get_tree().process_frame
		if not is_inside_tree():
			return
	if Game.cleared.has("n1_desa") and not Game.cleared.has("n2_gerbang") and not bool(Game.story_flags.get("ch1_map_tutorial_done", false)):
		_start_ch1_map_tutorial(from_ch1_clear)

func _present_completion_after_fade(nid: String) -> void:
	var scm := get_node_or_null("/root/SceneManager")
	while scm != null and is_instance_valid(scm) and bool(scm.get("_busy")):
		var fade: ColorRect = scm.get("_fade_rect")
		if fade != null and fade.color.a <= 0.14:
			break
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_show_completion_card(nid)

func _show_completion_card(nid: String) -> void:
	var def := Game.get_node_def(nid)
	if def.is_empty():
		return
	var nl: Array = Game.new_letters
	Game.new_letters = []
	var w: String = Game.get_node_win_text(nid)
	_focus_on_node(nid, FOCUS_ZOOM)
	var is_new_unlock := not nl.is_empty()
	var ch4_datasawala := (nid == "n4_istana_ajisaka" and not bool(Game.story_flags.get("shown_ch4_datasawala", false)))
	if ch4_datasawala:
		Game.story_flags["shown_ch4_datasawala"] = true
		Game.save_progress()
		var new_words_script: Script = load(PATH_NEW_WORDS)
		var modal: Control = new_words_script.new()
		modal.name = "NewWordsModal"
		modal.setup(
			String(def["title"]), w, 2, true,
			["datasawala"],
			"Sabda Pusaka Sembada!",
			"Bekal Sembada berlayar ke Pulau Majeti · Tersimpan di Kitab Aksara",
			"Pusaka Baru!",
			false
		)
		modal.closed.connect(func() -> void:
			_active_overlay = null
			_close_card_and_overview()
		)
		modal.open_kitab_requested.connect(func() -> void:
			_active_overlay = null
			var kitab_script: Script = load(PATH_KITAB)
			var kb: Control = kitab_script.new()
			_open_map_overlay(kb)
			kb.call_deferred("_switch_tab", "kamus", false)
		)
		_open_map_overlay(modal)
		return
	if is_new_unlock and NODE_REWARD_TAHAP.has(nid):
		var reward_tahap: int = int(NODE_REWARD_TAHAP[nid])
		var words_list: Array = NODE_REWARD_WORDS.get(reward_tahap, Aksara.core_words_unlocked_at(reward_tahap))
		var new_words_script: Script = load(PATH_NEW_WORDS)
		var modal: Control = new_words_script.new()
		modal.name = "NewWordsModal"
		modal.setup(String(def["title"]), w, reward_tahap, true, words_list)
		modal.closed.connect(func() -> void:
			_active_overlay = null
			_close_card_and_overview()
		)
		modal.open_kitab_requested.connect(func() -> void:
			_active_overlay = null
			var kitab_script: Script = load(PATH_KITAB)
			var kb: Control = kitab_script.new()
			_open_map_overlay(kb)
			kb.call_deferred("_switch_tab", "kamus", false)
		)
		_open_map_overlay(modal)
		return
	if nid == "n1_desa" and not bool(Game.story_flags.get("ch1_map_tutorial_done", false)):
		_start_ch1_map_tutorial(true)
		return
	var btns: Array = [["LANJUTKAN PERJALANAN »", _close_card_and_overview, true]]
	_show_card("CHAPTER SELESAI", "SELESAI", Color(0.20, 0.36, 0.15, 0.96), String(def["title"]), w,
		btns, "", Vector2(def["pos"]).x)

func _play_map_music() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if not am:
		return
	am.play_bgm("world_map")
	var nxt_id := Game.get_next_open_node()
	if nxt_id in ["n5_penyamun", "n5_majeti_reuni", "n6_dua_kesetiaan"]:
		am.play_ambient("ocean")
	else:
		am.play_ambient("wind")

# ==============================================================================
# PROPERTI HIDUP PETA (KAPAL, MONSTER LAUT, KOMPAS, GUNUNGAN, AWAN)
# ==============================================================================
func _build_living_props() -> void:
	var defs := [
		{"tex": TEX_SHIP, "pos": Vector2(416, 378), "sz": Vector2(76, 58), "kind": "ship", "phase": 0.0},
		{"tex": TEX_SHIP, "pos": Vector2(566, 622), "sz": Vector2(62, 47), "kind": "ship", "phase": 2.3},
		{"tex": TEX_SERPENT, "pos": Vector2(362, 138), "sz": Vector2(126, 50), "kind": "serpent", "phase": 1.1},
		{"tex": TEX_COMPASS, "pos": Vector2(126, 602), "sz": Vector2(148, 148), "kind": "compass", "phase": 0.0},
		{"tex": TEX_GUNUNGAN, "pos": Vector2(1184, 632), "sz": Vector2(58, 82), "kind": "static", "phase": 0.0},
	]
	for d in defs:
		if not ResourceLoader.exists(d["tex"]):
			continue
		var tex: Texture2D = load(d["tex"])
		var sz: Vector2 = d["sz"]
		var tsz := tex.get_size()
		var sc := minf(sz.x / maxf(1.0, tsz.x), sz.y / maxf(1.0, tsz.y))
		var holder := Node2D.new()
		holder.position = d["pos"]
		holder.z_index = 2

		var sp := Sprite2D.new()
		sp.texture = tex
		sp.centered = true
		sp.scale = Vector2(sc, sc)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if d["kind"] == "ship" or d["kind"] == "serpent":
			sp.modulate = Color(0.97, 0.94, 0.88, 1.0)
			var wake := Sprite2D.new()
			var dtex := _get_dot_tex()
			wake.texture = dtex
			wake.centered = true
			wake.position = Vector2(-sz.x * 0.02, sz.y * 0.39)
			wake.scale = Vector2(sz.x * 0.86, sz.y * 0.34) / dtex.get_size()
			wake.modulate = Color(0.10, 0.14, 0.13, 0.32)
			wake.z_index = -1
			holder.add_child(wake)
		elif d["kind"] == "compass" or d["kind"] == "static":
			sp.modulate = Color(0.98, 0.94, 0.88, 1.0)
		holder.add_child(sp)
		_world.add_child(holder)
		var prop := MapProp.new()
		prop.node = holder
		prop.sprite = sp
		prop.base_pos = Vector2(d["pos"])
		prop.phase = float(d["phase"])
		match String(d["kind"]):
			"ship":
				prop.kind = PropKind.SHIP
			"serpent":
				prop.kind = PropKind.SERPENT
			"compass":
				prop.kind = PropKind.COMPASS
			_:
				prop.kind = PropKind.STATIC
		_props.append(prop)

func _build_drifting_clouds() -> void:
	if not ResourceLoader.exists(TEX_CLOUD):
		return
	var ctex: Texture2D = load(TEX_CLOUD)
	var tsz := ctex.get_size()
	var cloud_specs := [
		{"pos": Vector2(160, 166), "sz": Vector2(104, 46), "speed": 6.2, "alpha": 0.42},
		{"pos": Vector2(610, 152), "sz": Vector2(96, 44), "speed": 5.2, "alpha": 0.36},
		{"pos": Vector2(1060, 158), "sz": Vector2(114, 52), "speed": 7.0, "alpha": 0.40},
		{"pos": Vector2(360, 525), "sz": Vector2(92, 42), "speed": 4.8, "alpha": 0.32},
	]
	for cs in cloud_specs:
		var sz: Vector2 = cs["sz"]
		var sc := minf(sz.x / maxf(1.0, tsz.x), sz.y / maxf(1.0, tsz.y))
		var center_p := Vector2(cs["pos"]) + sz * 0.5

		var sh := Sprite2D.new()
		sh.texture = ctex
		sh.centered = true
		sh.scale = Vector2(sc, sc)
		sh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sh.position = center_p + Vector2(-12.0, 22.0)
		sh.modulate = Color(0.15, 0.11, 0.06, float(cs["alpha"]) * 0.24)
		sh.z_index = 2
		_world.add_child(sh)

		var cl := Sprite2D.new()
		cl.texture = ctex
		cl.centered = true
		cl.scale = Vector2(sc, sc)
		cl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		cl.position = center_p
		cl.modulate = Color(1.0, 0.96, 0.87, float(cs["alpha"]) * 0.78)
		cl.z_index = 4
		_world.add_child(cl)

		var cloud_item := DriftingCloud.new()
		cloud_item.cloud = cl
		cloud_item.shadow = sh
		cloud_item.speed = float(cs["speed"])
		cloud_item.base_y = center_p.y
		cloud_item.half_w = sz.x * 0.5
		_clouds.append(cloud_item)

func _add_golden_dust_particles() -> void:
	var em := CPUParticles2D.new()
	em.texture = UITheme.get_orb_texture()
	em.color = Color(1.0, 0.88, 0.48, 1.0)
	em.position = Vector2(640, 360)
	em.z_index = 9
	em.amount = 20
	em.lifetime = 10.0
	em.preprocess = 8.0
	em.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	em.emission_rect_extents = Vector2(600, 320)
	em.direction = Vector2(0.18, -1.0).normalized()
	em.spread = 40.0
	em.initial_velocity_min = 6.0
	em.initial_velocity_max = 15.0
	em.gravity = Vector2.ZERO
	em.scale_amount_min = 0.22
	em.scale_amount_max = 0.52
	var fade_grad := Gradient.new()
	fade_grad.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.58), Color(1, 1, 1, 0.58), Color(1, 1, 1, 0)])
	fade_grad.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	em.color_ramp = fade_grad
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	em.material = mat
	add_child(em)

# ==============================================================================
# HUD RINGKAS, TOMBOL TUJUAN 1-KLIK, & KARTU DETAIL AUTO-SIDE
# ==============================================================================
func _build_top_hud() -> void:
	# 1. Banner perkamen resmi kiri atas (907x149 -> 616x101 px, rasio presisi)
	var bw := 616.0
	var bh := 101.0
	var banner := Control.new()
	banner.position = Vector2(22, 16)
	banner.size = Vector2(bw, bh)
	banner.z_index = 16
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner)

	if ResourceLoader.exists(TEX_HUD_BANNER):
		var bg := TextureRect.new()
		bg.texture = load(TEX_HUD_BANNER)
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_SCALE
		bg.size = Vector2(bw, bh)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		banner.add_child(bg)
	else:
		var fb := Panel.new()
		fb.size = Vector2(bw, bh)
		fb.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.92, 0.82, 0.60, 0.94), UITheme.COL_GOLD, 2, 10, 8))
		fb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		banner.add_child(fb)

	var ink_title := Color(0.28, 0.14, 0.03)
	var ink_stat := Color(0.29, 0.15, 0.07)

	_title_lbl = Label.new()
	_title_lbl.position = Vector2(58, 13)
	_title_lbl.size = Vector2(408, 28)
	_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 18)
	_title_lbl.add_theme_color_override("font_color", ink_title)
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(_title_lbl)

	# 4 label statistik sejajar presisi dengan 4 ikon (Tinta, Lontar, Aksara, Progres)
	_tinta_lbl = _make_banner_stat_lbl(banner, Vector2(98, 56), Vector2(62, 28), ink_stat)
	_lontar_lbl = _make_banner_stat_lbl(banner, Vector2(211, 56), Vector2(66, 28), ink_stat)
	_aksara_lbl = _make_banner_stat_lbl(banner, Vector2(324, 56), Vector2(92, 28), ink_stat)
	_progres_lbl = _make_banner_stat_lbl(banner, Vector2(461, 56), Vector2(92, 28), ink_stat)

	# 2. Tombol utilitas ornamen resmi kanan atas (KITAB AKSARA, PENGATURAN, X)
	var top_btns := HBoxContainer.new()
	top_btns.position = Vector2(759, 24)
	top_btns.z_index = 16
	top_btns.add_theme_constant_override("separation", 6)
	add_child(top_btns)

	_btn_kitab = _make_hud_icon_btn(
		TEX_BTN_KITAB, Vector2(210, 56), "Buka Kitab Aksara & Kamus Sabda",
		func() -> void:
			var s: Script = load(PATH_KITAB)
			var kb: Control = s.new()
			if _coach_step == "open_kitab":
				kb.closed.connect(_on_coach_kitab_closed, CONNECT_ONE_SHOT)
			_open_map_overlay(kb)
			if _coach_step == "open_kitab":
				_coach_start_kitab_tour(kb)
	)
	top_btns.add_child(_btn_kitab)
	top_btns.add_child(_make_hud_icon_btn(
		TEX_BTN_PENGATURAN, Vector2(208, 56), "Pengaturan Audio & Tampilan",
		func() -> void:
			var s: Script = load(PATH_SETTINGS)
			_open_map_overlay(s.new())
	))
	top_btns.add_child(_make_hud_icon_btn(
		TEX_BTN_EXIT, Vector2(67, 56), "Kembali ke Menu Utama",
		func() -> void:
			Game.save_progress()
			Game.go_to_main_menu()
	))

func _make_banner_stat_lbl(parent: Control, pos: Vector2, sz: Vector2, col: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = sz
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func _make_hud_icon_btn(tex_path: String, sz: Vector2, tip: String, cb: Callable) -> TextureButton:
	var b := TextureButton.new()
	if ResourceLoader.exists(tex_path):
		b.texture_normal = load(tex_path)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = sz
	b.size = sz
	b.pivot_offset = sz * 0.5
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = tip
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.mouse_entered.connect(func() -> void:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(b, "modulate", Color(1.16, 1.10, 1.02), 0.10)
		tw.tween_property(b, "scale", Vector2(1.03, 1.03), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	b.mouse_exited.connect(func() -> void:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(b, "modulate", Color.WHITE, 0.12)
		tw.tween_property(b, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	b.button_down.connect(func() -> void: b.scale = Vector2(0.97, 0.97))
	b.button_up.connect(func() -> void: b.scale = Vector2(1.03, 1.03) if b.is_hovered() else Vector2.ONE)
	b.pressed.connect(func() -> void:
		if _am:
			_am.play_sfx("ui_click")
		cb.call()
	)
	return b

func _open_map_overlay(ov: Control) -> void:
	if _active_overlay != null and is_instance_valid(_active_overlay):
		ov.queue_free()
		return
	_dragging = false
	_active_overlay = ov
	if ov.has_signal("closed"):
		ov.closed.connect(func() -> void: _active_overlay = null)
	add_child(ov)

func _is_overlay_blocking() -> bool:
	return (_active_overlay != null and is_instance_valid(_active_overlay)) or get_tree().paused

func _build_bottom_objective_bar() -> void:
	# Bar panduan tujuan resmi bersayap emas (1004x61 -> 836x51 px, terpusat di tepi bawah)
	var ow := 836.0
	var oh := 51.0
	var bar_btn := TextureButton.new()
	_goal_bar_btn = bar_btn
	if ResourceLoader.exists(TEX_HUD_OBJECTIVE):
		bar_btn.texture_normal = load(TEX_HUD_OBJECTIVE)
	bar_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bar_btn.ignore_texture_size = true
	bar_btn.stretch_mode = TextureButton.STRETCH_SCALE
	bar_btn.position = Vector2((1280.0 - ow) * 0.5, 651.0)
	bar_btn.size = Vector2(ow, oh)
	bar_btn.pivot_offset = Vector2(ow * 0.5, oh * 0.5)
	bar_btn.z_index = 16
	bar_btn.focus_mode = Control.FOCUS_NONE
	bar_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bar_btn.mouse_entered.connect(func() -> void:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(bar_btn, "modulate", Color(1.14, 1.09, 1.02), 0.12)
		tw.tween_property(bar_btn, "scale", Vector2(1.015, 1.015), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	bar_btn.mouse_exited.connect(func() -> void:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(bar_btn, "modulate", Color.WHITE, 0.12)
		tw.tween_property(bar_btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	bar_btn.button_down.connect(func() -> void: bar_btn.scale = Vector2(0.985, 0.985))
	bar_btn.button_up.connect(func() -> void: bar_btn.scale = Vector2(1.015, 1.015) if bar_btn.is_hovered() else Vector2.ONE)
	bar_btn.pressed.connect(func() -> void:
		if _am:
			_am.play_sfx("ui_click")
		if _coach_step == "go_ch2":
			_finish_ch1_map_tutorial()
		var nxt := Game.get_next_open_node()
		_on_node_pressed(nxt)
	)
	add_child(bar_btn)

	_goal_bar_lbl = Label.new()
	_goal_bar_lbl.position = Vector2(108, 0)
	_goal_bar_lbl.size = Vector2(646, oh)
	_goal_bar_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_goal_bar_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_goal_bar_lbl.add_theme_font_size_override("font_size", 14)
	_goal_bar_lbl.add_theme_color_override("font_color", UITheme.COL_IVORY)
	_goal_bar_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	_goal_bar_lbl.add_theme_constant_override("outline_size", 2)
	_goal_bar_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_btn.add_child(_goal_bar_lbl)

func _build_detail_card() -> void:
	_panel = PanelContainer.new()
	_panel.position = Vector2(46, 160)
	_panel.custom_minimum_size = Vector2(392, 0)
	_panel.size = Vector2(392, 10)
	_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_panel.z_index = 22
	# Latar kayu jati hangat serasi HUD baru (hud_map_objective / btn_kitab_aksara) + bayangan lembut
	var panel_sb := UITheme.make_panel_style(Color(0.175, 0.095, 0.048, 0.95), Color(0.84, 0.63, 0.26, 0.95), 2, 10, 22)
	panel_sb.shadow_color = Color(0.05, 0.02, 0.01, 0.55)
	panel_sb.shadow_size = 14
	panel_sb.shadow_offset = Vector2(0, 6)
	_panel.add_theme_stylebox_override("panel", panel_sb)
	_panel.visible = false
	UITheme.attach_modal_input_shield(_panel)
	add_child(_panel)

	var vb := VBoxContainer.new()
	vb.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	vb.add_theme_constant_override("separation", 10)
	_panel.add_child(vb)

	# Baris header kartu: Bab + Lencana Tipe + Tombol Tutup (X)
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	vb.add_child(top_row)

	_p_chapter = Label.new()
	_p_chapter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_p_chapter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_p_chapter.add_theme_font_size_override("font_size", 12)
	_p_chapter.add_theme_color_override("font_color", Color(0.86, 0.76, 0.58))
	top_row.add_child(_p_chapter)

	_p_type_badge = PanelContainer.new()
	_p_type_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_p_type_lbl = Label.new()
	_p_type_lbl.add_theme_font_size_override("font_size", 11)
	_p_type_lbl.add_theme_color_override("font_color", Color(0.99, 0.94, 0.78))
	_p_type_badge.add_child(_p_type_lbl)
	top_row.add_child(_p_type_badge)

	var close_x := Button.new()
	close_x.text = "✕"
	close_x.custom_minimum_size = Vector2(28, 26)
	close_x.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_x.focus_mode = Control.FOCUS_NONE
	close_x.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UITheme.style_button(close_x, Color(0.22, 0.125, 0.06, 0.94), Color(0.78, 0.58, 0.24, 0.88), 1, 6)
	close_x.add_theme_font_size_override("font_size", 12)
	close_x.pressed.connect(func() -> void:
		if _am:
			_am.play_sfx("ui_click")
		if not _coach_step.is_empty():
			return
		_close_card_and_overview()
	)
	UITheme.attach_button_fx(close_x, 1.06, 0.94, Color(1.16, 1.10, 1.02), false)
	top_row.add_child(close_x)

	_p_title = Label.new()
	_p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_p_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_p_title.add_theme_font_size_override("font_size", 24)
	_p_title.add_theme_color_override("font_color", Color(0.96, 0.82, 0.44))
	vb.add_child(_p_title)

	var div_c := CenterContainer.new()
	div_c.add_child(UITheme.make_ornament_divider(280.0, Color(0.78, 0.58, 0.24)))
	vb.add_child(div_c)

	_p_glyph = Label.new()
	_p_glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_p_glyph.add_theme_font_override("font", Game.aksara_font)
	_p_glyph.add_theme_color_override("font_color", Color(0.96, 0.82, 0.44))
	vb.add_child(_p_glyph)

	_p_body = Label.new()
	_p_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_p_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_p_body.custom_minimum_size = Vector2(342, 0)
	_p_body.add_theme_font_size_override("font_size", 16)
	_p_body.add_theme_color_override("font_color", Color(0.95, 0.91, 0.82))
	vb.add_child(_p_body)

	_p_buttons = VBoxContainer.new()
	_p_buttons.add_theme_constant_override("separation", 8)
	vb.add_child(_p_buttons)

func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.position = Vector2(370, 108)
	_toast_panel.custom_minimum_size = Vector2(540, 38)
	_toast_panel.z_index = 26
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.18, 0.08, 0.06, 0.94), UITheme.COL_GOLD, 2, 8, 10))
	_toast_lbl = Label.new()
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.add_theme_font_size_override("font_size", 15)
	_toast_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD_BRIGHT)
	_toast_panel.add_child(_toast_lbl)
	add_child(_toast_panel)

func _show_toast(msg: String) -> void:
	_toast_lbl.text = msg
	_toast_panel.visible = true
	_toast_panel.modulate.a = 1.0
	if _toast_tw and _toast_tw.is_valid():
		_toast_tw.kill()
	_toast_tw = create_tween()
	_toast_tw.tween_interval(1.8)
	_toast_tw.tween_property(_toast_panel, "modulate:a", 0.0, 0.45)
	_toast_tw.tween_callback(func() -> void: _toast_panel.visible = false)

# ==============================================================================
# KAMERA HALUS (OVERVIEW 1.0x, AUTO-FOCUS, SCROLL ZOOM, & DRAG PAN)
# ==============================================================================
func _clamp_cam_pos(pos: Vector2, sc: float) -> Vector2:
	var min_x := 1280.0 - 1280.0 * sc
	var min_y := 720.0 - 720.0 * sc
	return Vector2(clampf(pos.x, min_x, 0.0), clampf(pos.y, min_y, 0.0))

func _apply_camera_immediate() -> void:
	_world.scale = Vector2(_cam_scale, _cam_scale)
	_world.position = _cam_pos

func _focus_on_node(id: String, sc: float = FOCUS_ZOOM) -> void:
	var def := Game.get_node_def(id)
	if def.is_empty():
		return
	var p: Vector2 = def["pos"]
	# Tempatkan titik terpilih menjauhi sisi kartu detail agar 100% bebas halangan!
	var focus_screen_x := 820.0 if p.x > 640.0 else 440.0
	var target := Vector2(focus_screen_x, 360.0) - p * sc
	_cam_target_scale = clampf(sc, MIN_ZOOM, MAX_ZOOM)
	_cam_target_pos = _clamp_cam_pos(target, _cam_target_scale)

func _reset_overview() -> void:
	_cam_target_scale = 1.0
	_cam_target_pos = Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if _is_overlay_blocking() or (_map_coach != null and is_instance_valid(_map_coach) and _map_coach.is_blocking_map()):
		_dragging = false
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var mpos := get_viewport().get_mouse_position()
		var over_card := _panel != null and _panel.visible and _panel.get_global_rect().has_point(mpos)
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			if over_card or _moving:
				return
			var ns := clampf(_cam_target_scale + 0.14, MIN_ZOOM, MAX_ZOOM)
			var world_pt := (mpos - _cam_target_pos) / _cam_target_scale
			_cam_target_scale = ns
			_cam_target_pos = _clamp_cam_pos(mpos - world_pt * ns, ns)
			return
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			if over_card or _moving:
				return
			var ns := clampf(_cam_target_scale - 0.14, MIN_ZOOM, MAX_ZOOM)
			var world_pt := (mpos - _cam_target_pos) / _cam_target_scale
			_cam_target_scale = ns
			_cam_target_pos = _clamp_cam_pos(mpos - world_pt * ns, ns)
			return
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if _cam_target_scale > 1.02:
					_dragging = true
					_drag_last = mb.position
				if _panel.visible and not _panel.get_global_rect().has_point(mb.position):
					_close_card_and_overview()
			else:
				_dragging = false
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		var delta_m := mm.position - _drag_last
		_drag_last = mm.position
		_cam_target_pos = _clamp_cam_pos(_cam_target_pos + delta_m, _cam_target_scale)
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE and _panel.visible:
			get_viewport().set_input_as_handled()
			_close_card_and_overview()

# ==============================================================================
# INTERAKSI TITIK LEVEL, KARTU DETAIL, & KUIS AKSARA
# ==============================================================================
func _on_node_pressed(id: String) -> void:
	if _moving:
		return
	if not _coach_step.is_empty() and _coach_step != "go_ch2":
		return
	if _coach_step == "go_ch2" and id == "n2_gerbang":
		_finish_ch1_map_tutorial()
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx("ui_click")
	_select_and_open(id, true)

func _on_node_double_clicked(id: String) -> void:
	if _moving or not Game.has_node_id(id):
		return
	if not _coach_step.is_empty() and _coach_step != "go_ch2":
		return
	if Game.unlocked.has(id) or Game.cleared.has(id):
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx("ui_click")
		Game.start_map_node(id)

func _on_locked_node_clicked(id: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx("ui_hover", 0.02)
	var title := String(Game.get_node_def(id).get("short_title", "Lokasi ini"))
	var nxt := Game.get_next_open_node()
	var nxt_def := Game.get_node_def(nxt)
	var nxt_title := String(nxt_def.get("short_title", "")) if not nxt_def.is_empty() else ""
	_show_toast("🔒 %s masih terkunci — selesaikan [%s] terlebih dahulu." % [title, nxt_title])

func _select_and_open(id: String, walk_pawn: bool) -> void:
	if not Game.has_node_id(id):
		return
	_selected_id = id
	_refresh_nodes()
	if walk_pawn and Game.current_node != id:
		_panel.visible = false
		_moving = true
		await _walk_pawn_to(id)
		_moving = false
		Game.current_node = id
	_open_node_card(id)

func _open_node_card(id: String) -> void:
	var d: Dictionary = Game.get_node_def(id)
	if d.is_empty():
		return
	_focus_on_node(id, FOCUS_ZOOM)

	var kind := String(d.get("type", "story"))
	var badge_txt := "CERITA"
	var badge_col := Color(0.42, 0.27, 0.09, 0.96)
	var cta := "MULAI CERITA  »"
	if kind == "battle":
		badge_txt = "PERTARUNGAN"
		badge_col = Color(0.46, 0.22, 0.08, 0.96)
		cta = "MULAI PERTEMPURAN  »"
	elif kind == "boss":
		badge_txt = "PERTARUNGAN BOS"
		badge_col = Color(0.45, 0.10, 0.08, 0.96)
		cta = "HADAPI BOS  »"

	var cleared_flag := Game.cleared.has(id)
	var body_txt := Game.get_node_text(id)
	if cleared_flag:
		cta = "MAINKAN ULANG  »"
		body_txt += "\n\n✓ Chapter ini sudah selesai. Kamu bisa mengulanginya kapan saja."

	var btns: Array = []
	btns.append([cta, func() -> void: Game.start_map_node(id), true])
	if not Game.studied.has(id):
		btns.append(["Kuis Aksara 5 Soal  (+1 Tinta & Lontar)", _start_puzzle.bind(id), false])

	var chap_hdr := "CHAPTER %s / %d" % [String(d.get("code", "")), Game.NODE_ORDER.size()]
	_show_card(chap_hdr, badge_txt, badge_col, String(d["title"]), body_txt, btns, "", Vector2(d["pos"]).x)

func _show_card(chapter_tag: String, badge_txt: String, badge_col: Color, title_text: String, body: String, buttons: Array, glyph := "", node_x := 800.0) -> void:
	_p_chapter.text = chapter_tag
	_p_type_lbl.text = badge_txt
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = badge_col
	bsb.border_color = Color(0.84, 0.64, 0.28, 0.72)
	bsb.set_border_width_all(1)
	bsb.set_corner_radius_all(5)
	bsb.content_margin_left = 9
	bsb.content_margin_right = 9
	bsb.content_margin_top = 3
	bsb.content_margin_bottom = 3
	_p_type_badge.add_theme_stylebox_override("panel", bsb)

	_p_title.text = title_text
	_p_body.text = body
	_p_glyph.text = glyph
	_p_glyph.visible = not glyph.is_empty()
	_p_glyph.add_theme_font_size_override("font_size", 52 if glyph.length() <= 2 else (42 if glyph.length() <= 4 else 32))

	for c in _p_buttons.get_children():
		_p_buttons.remove_child(c)
		c.queue_free()
	_last_quiz_btn = null

	for b in buttons:
		var btn := Button.new()
		btn.text = String(b[0])
		if btn.text.begins_with("Kuis Aksara"):
			_last_quiz_btn = btn
		var is_primary: bool = bool(b[2]) if b.size() > 2 else false
		btn.custom_minimum_size = Vector2(344, 46 if is_primary else 38)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if is_primary:
			# Marun royal selaras panel_pengaturan + bingkai emas hangat HUD
			UITheme.style_button(btn, Color(0.38, 0.08, 0.07, 0.98), Color(0.88, 0.68, 0.28), 2, 7)
			btn.add_theme_font_size_override("font_size", 17)
		else:
			# Cokelat kayu jati hangat selaras hud_map_objective & btn_kitab_aksara
			UITheme.style_button(btn, Color(0.22, 0.125, 0.06, 0.94), Color(0.76, 0.56, 0.24, 0.85), 1, 7)
			btn.add_theme_font_size_override("font_size", 14)
		var cb: Callable = b[1]
		btn.pressed.connect(func() -> void:
			if _am:
				_am.play_sfx("ui_click")
			cb.call()
		)
		UITheme.attach_button_fx(btn, 1.03, 0.97, Color(1.14, 1.09, 1.02), false)
		_p_buttons.add_child(btn)

	# Auto-side placement: node di kanan -> kartu tampil di kiri; node di kiri -> kartu di kanan!
	var target_x := 46.0 if node_x > 640.0 else (1280.0 - 392.0 - 46.0)
	_panel.position.x = target_x + (-18.0 if node_x > 640.0 else 18.0)
	_panel.visible = true
	_panel.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_panel, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(_panel, "position:x", target_x, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_set_card_dim(true)
	call_deferred("_recenter_card")
	_refresh_hud()

func _set_card_dim(on: bool) -> void:
	if _card_dim == null:
		return
	if _card_dim_tw and _card_dim_tw.is_valid():
		_card_dim_tw.kill()
	if on:
		_card_dim.visible = true
	_card_dim_tw = create_tween()
	_card_dim_tw.tween_property(_card_dim, "modulate:a", 1.0 if on else 0.0, 0.20).set_trans(Tween.TRANS_SINE)
	if not on:
		_card_dim_tw.tween_callback(func() -> void:
			if is_instance_valid(_card_dim) and _card_dim.modulate.a <= 0.01:
				_card_dim.visible = false
		)

func _recenter_card() -> void:
	await get_tree().process_frame
	if not is_instance_valid(_panel):
		return
	_panel.size = Vector2(392.0, 0.0)
	await get_tree().process_frame
	if not is_instance_valid(_panel):
		return
	var sz := _panel.get_combined_minimum_size()
	_panel.size = Vector2(maxf(392.0, sz.x), sz.y)
	_panel.position.y = clampf(365.0 - _panel.size.y * 0.5, 110.0, 632.0 - _panel.size.y)

func _close_card_and_overview() -> void:
	_quiz_token += 1
	_quiz_locked = false
	_quiz_node_id = ""
	_quiz_questions.clear()
	_panel.visible = false
	_set_card_dim(false)
	_selected_id = ""
	_refresh_nodes()
	_reset_overview()

func _word_to_jawa(w: String) -> String:
	var out := ""
	for s in Aksara.parse(w):
		out += Aksara.glyph(String(s))
	return out

func _short_arti(w: String) -> String:
	var raw := String(Aksara.WORDS.get(w, {}).get("arti", ""))
	var parts := raw.split(" — ")
	var s := parts[0].strip_edges()
	return s.left(1).to_upper() + s.substr(1) if not s.is_empty() else raw

func _get_unlocked_quiz_words() -> Array[String]:
	var pool: Array[String] = []
	for w_raw in Aksara.WORDS.keys():
		var w := String(w_raw)
		if Game.word_visible_in_kitab(w):
			pool.append(w)
	if pool.size() < QUIZ_TOTAL:
		for w_raw in Aksara.core_words_unlocked_at(1):
			var w := String(w_raw)
			if not pool.has(w):
				pool.append(w)
	return pool

func _build_quiz_questions() -> Array[Dictionary]:
	var pool := _get_unlocked_quiz_words()
	var pick_pool := pool.duplicate()
	pick_pool.shuffle()
	var count := mini(QUIZ_TOTAL, pick_pool.size())
	var out: Array[Dictionary] = []
	for i in count:
		var w: String = pick_pool[i]
		var w_len: int = Aksara.parse(w).size()
		var kind := String(Aksara.WORDS.get(w, {}).get("k", "serang"))
		# Sabda pusaka (5 aksara) diuji maknanya agar tidak tertebak hanya dari panjang huruf.
		var q_mode := "arti" if kind == "pusaka" else "baca"
		var correct_lbl := _short_arti(w) if q_mode == "arti" else w.capitalize()
		var same_len: Array[String] = []
		var other_len: Array[String] = []
		for cand in pool:
			if cand == w:
				continue
			if Aksara.parse(cand).size() == w_len:
				same_len.append(cand)
			else:
				other_len.append(cand)
		same_len.shuffle()
		other_len.shuffle()
		var cands: Array[String] = []
		cands.append_array(same_len)
		cands.append_array(other_len)
		var opts: Array[String] = [correct_lbl]
		for cand in cands:
			if opts.size() >= 3:
				break
			var lbl := _short_arti(cand) if q_mode == "arti" else cand.capitalize()
			if not opts.has(lbl):
				opts.append(lbl)
		opts.shuffle()
		var prompt := ("Apa arti dari sabda “%s” di atas?" % w.capitalize()) if q_mode == "arti" \
			else "Bagaimana sabda aksara Jawa berikut dibaca?"
		out.append({
			"word": w,
			"glyph": _word_to_jawa(w),
			"mode": q_mode,
			"prompt": prompt,
			"correct": correct_lbl,
			"opts": opts,
		})
	return out

func _start_puzzle(id: String) -> void:
	_quiz_token += 1
	_quiz_node_id = id
	_quiz_questions = _build_quiz_questions()
	_quiz_idx = 0
	_quiz_locked = false
	var first_tut := (_coach_step == "quiz_open_btn" and id == "n1_desa")
	if first_tut:
		_coach_step = "quiz_answer"
	_show_quiz_question(not first_tut)
	if first_tut:
		call_deferred("_coach_spotlight_panel", 3, "Kuis Sabda (5 Soal)",
			"Bonus opsional: jawab [b]5 soal acak[/b] dari sabda yang terbuka untuk [b]+1 Tinta & +1 Lontar[/b]. Jika salah, kamu bebas ulang atau lanjut ke Chapter 2!")

func _show_quiz_question(refresh_coach: bool = true) -> void:
	if _quiz_idx >= _quiz_questions.size():
		_show_quiz_victory()
		return
	var q: Dictionary = _quiz_questions[_quiz_idx]
	var total := _quiz_questions.size()
	var opts: Array = q["opts"]
	var tok := _quiz_token
	var q_idx := _quiz_idx
	var btns: Array = []
	for o in opts:
		var lbl := String(o)
		btns.append([lbl, _answer_puzzle.bind(q_idx, lbl, tok), false])
	var def := Game.get_node_def(_quiz_node_id)
	var nx := Vector2(def.get("pos", Vector2(640, 360))).x
	var heading := "TEBAK ARTI SABDA" if String(q["mode"]) == "arti" else "TEBAK BACAAN SABDA"
	var body := "%s\n(Benar %d/%d untuk +1 Tinta & +1 Lontar)" % [String(q["prompt"]), total, total]
	_show_card(
		"KUIS AKSARA  •  SOAL %d/%d" % [q_idx + 1, total],
		"SKOR %d/%d" % [q_idx, total],
		Color(0.44, 0.28, 0.09, 0.96),
		heading,
		body,
		btns,
		String(q["glyph"]),
		nx
	)
	if refresh_coach and _coach_step == "quiz_answer" and _quiz_node_id == "n1_desa":
		call_deferred("_coach_spotlight_panel", 3, "Kuis Sabda (%d/%d)" % [q_idx + 1, total],
			"Bagus! Lanjutkan soal berikutnya hingga [b]%d/%d benar semua[/b]." % [total, total])

func _answer_puzzle(q_idx: int, opt: String, tok: int) -> void:
	if _quiz_locked or tok != _quiz_token or q_idx != _quiz_idx or q_idx >= _quiz_questions.size():
		return
	_quiz_locked = true
	var q: Dictionary = _quiz_questions[q_idx]
	var total := _quiz_questions.size()
	var is_right := (opt == String(q["correct"]))
	for c in _p_buttons.get_children():
		if c is Button:
			var b := c as Button
			b.disabled = true
			if b.text == opt:
				if is_right:
					UITheme.style_button(b, Color(0.20, 0.42, 0.16, 0.98), Color(0.76, 0.94, 0.48), 2, 7)
				else:
					UITheme.style_button(b, Color(0.48, 0.13, 0.11, 0.98), Color(0.96, 0.56, 0.44), 2, 7)
	if is_right:
		_p_type_lbl.text = "TEPAT! (%d/%d)" % [q_idx + 1, total]
	else:
		_p_type_lbl.text = "KURANG TEPAT"
	await get_tree().create_timer(0.40, true).timeout
	if not is_inside_tree() or tok != _quiz_token:
		return
	_quiz_locked = false
	if is_right:
		_quiz_idx += 1
		if _quiz_idx >= total:
			_show_quiz_victory()
		else:
			_show_quiz_question(true)
	else:
		_show_quiz_retry(q)

func _show_quiz_retry(missed_q: Dictionary) -> void:
	var id := _quiz_node_id
	var total := _quiz_questions.size()
	var nx := Vector2(Game.get_node_def(id).get("pos", Vector2(640, 360))).x
	var w := String(missed_q["word"])
	var arti := _short_arti(w).to_lower()
	var in_tut := (_coach_step == "quiz_answer" and id == "n1_desa")
	var btns: Array = [
		["ULANGI KUIS (%d SOAL ACAK)  »" % total, _start_puzzle.bind(id), true],
		["Buka Kitab Aksara", _open_kitab_from_quiz, false],
	]
	if in_tut:
		btns.append(["Nanti Saja • Lanjut ke Chapter 2  »", _skip_tutorial_quiz_to_ch2, false])
	else:
		btns.append(["Nanti Saja", _open_node_card.bind(id), false])
	var body := "Berhasil: %d / %d soal.\nSabda %s dibaca “%s” (%s).\n\nKelima soal harus benar semua — hadiah tidak hangus." % [
		_quiz_idx, total, String(missed_q["glyph"]), w.capitalize(), arti
	]
	_show_card(
		"KUIS AKSARA  •  ULANGI",
		"BELUM SEMPURNA",
		Color(0.44, 0.13, 0.10, 0.96),
		"COBA LAGI",
		body,
		btns,
		String(missed_q["glyph"]),
		nx
	)
	if in_tut:
		call_deferred("_coach_spotlight_panel", 3, "Belum Sempurna — Boleh Lanjut",
			"Tenang, kamu [b]tidak wajib mengulang sekarang[/b]! Bonus tidak hangus — klik [b]Ulangi Kuis[/b] untuk mencoba lagi, atau pilih [b]Nanti Saja • Lanjut ke Chapter 2[/b].")

func _skip_tutorial_quiz_to_ch2() -> void:
	_quiz_token += 1
	_quiz_locked = false
	_quiz_node_id = ""
	_quiz_questions.clear()
	_quiz_idx = 0
	_coach_go_ch2()

func _open_kitab_from_quiz() -> void:
	var in_tut := (_coach_step == "quiz_answer" and _quiz_node_id == "n1_desa")
	if in_tut and _map_coach != null and is_instance_valid(_map_coach):
		_map_coach.hide_all()
	var s: Script = load(PATH_KITAB)
	var kb: Control = s.new()
	kb.closed.connect(func() -> void:
		if not is_inside_tree():
			return
		if in_tut and _coach_step == "quiz_answer" and _quiz_node_id == "n1_desa":
			call_deferred("_coach_spotlight_panel", 3, "Lanjut atau Coba Lagi",
				"Sudah ingat bacaan & artinya? Klik [b]Ulangi Kuis[/b] untuk berburu bonus, atau langsung [b]Nanti Saja • Lanjut ke Chapter 2[/b].")
	, CONNECT_ONE_SHOT)
	_open_map_overlay(kb)
	kb.call_deferred("_switch_tab", "kamus", false)

func _show_quiz_victory() -> void:
	var id := _quiz_node_id
	var total := maxi(QUIZ_TOTAL, _quiz_questions.size())
	var in_tut := (_coach_step == "quiz_answer" and id == "n1_desa")
	Game.studied[id] = true
	Game.tinta += 1
	Game.lontar += 1
	Game.save_progress()
	_quiz_node_id = ""
	_quiz_questions.clear()
	_quiz_idx = 0
	var nx := Vector2(Game.get_node_def(id).get("pos", Vector2(640, 360))).x
	var btn_label := "LANJUT KE CHAPTER 2  »" if in_tut else "KEMBALI KE LOKASI"
	var btn_cb: Callable = _coach_go_ch2 if in_tut else _open_node_card.bind(id)
	_show_card(
		"KUIS AKSARA  •  SELESAI",
		"SEMPURNA %d/%d!" % [total, total],
		Color(0.20, 0.36, 0.15, 0.96),
		"SEMPURNA!",
		"Kelima sabda terjawab benar semua!\nTinta (+1) dan Catatan Lontar (+1) bertambah.",
		[[btn_label, btn_cb, true]],
		"",
		nx
	)
	if in_tut:
		_coach_step = "quiz_result"
		call_deferred("_coach_spotlight_panel", 3, "Sempurna 5/5!",
			"Luar biasa! Kamu menguasai sabda yang sudah terbuka dan meraih [b]+1 Tinta & +1 Lontar[/b]. Klik tombol di kartu untuk melanjutkan!")

# ==============================================================================
# PANDUAN INTERAKTIF PASCA-CHAPTER 1 (KITAB AKSARA -> KUIS -> CHAPTER 2)
# ==============================================================================
func _ensure_map_coach() -> Control:
	if _map_coach != null and is_instance_valid(_map_coach):
		return _map_coach
	var s: Script = load(PATH_MAP_COACH)
	_map_coach = s.new()
	_map_coach.name = "MapOnboardingCoach"
	_map_coach.action_pressed.connect(func() -> void:
		if _am:
			_am.play_sfx("ui_click")
		if _coach_step == "go_ch2":
			_finish_ch1_map_tutorial()
	)
	_map_coach.skip_pressed.connect(func() -> void:
		if _am:
			_am.play_sfx("ui_click")
		_finish_ch1_map_tutorial()
	)
	add_child(_map_coach)
	return _map_coach

func _coach_start_kitab_tour(kb: Control) -> void:
	_coach_step = "kitab_click_na"
	_ensure_map_coach().hide_all()
	kb.aksara_selected.connect(func(syl: String) -> void:
		if _coach_step == "kitab_click_na" and syl == "na":
			_coach_show_kitab_go_kamus(kb)
	)
	kb.tab_switched.connect(func(tid: String) -> void:
		if _coach_step == "kitab_go_kamus" and tid == "kamus":
			_coach_show_kitab_click_word(kb)
		elif _coach_step == "kitab_go_tentang" and tid == "tentang":
			_coach_show_kitab_close(kb)
	)
	kb.word_selected.connect(func(w: String) -> void:
		if _coach_step == "kitab_click_word" and not w.is_empty():
			_coach_show_kitab_go_tentang(kb)
	)
	await get_tree().create_timer(0.32, true).timeout
	if not is_inside_tree() or _coach_step != "kitab_click_na" or kb == null or not is_instance_valid(kb):
		return
	_coach_show_kitab_click_na(kb)

func _coach_show_kitab_click_na(kb: Control) -> void:
	_coach_step = "kitab_click_na"
	var tiles: Dictionary = kb.get("_aksara_tiles")
	var na_btn: Control = tiles.get("na", null) as Control
	var nr := na_btn.get_global_rect().grow(5.0) if na_btn != null else Rect2(486.0, 219.0, 96.0, 88.0)
	var extras: Array[Rect2] = [Rect2(888.0, 174.0, 220.0, 374.0)]
	_ensure_map_coach().show_spotlight_step(
		1, 5,
		"Klik Aksara “Na”",
		"Baris pertama ([b]Ha·Na·Ca·Ra·Ka[/b]) sudah terbuka!\nSekarang [b]klik huruf “Na”[/b] yang disorot untuk melihat bacaan, urutan, & maknanya di kanan.",
		nr,
		Vector2(14.0, 398.0),
		Vector2(nr.get_center().x - 18.0, nr.position.y - 38.0),
		"▼",
		"",
		extras,
		0.60,
		true,
		"Isi Kitab Aksara",
		368.0,
		140
	)

func _coach_show_kitab_go_kamus(kb: Control) -> void:
	if kb == null or not is_instance_valid(kb):
		_on_coach_kitab_closed()
		return
	_coach_step = "kitab_go_kamus"
	await get_tree().process_frame
	if not is_inside_tree() or _coach_step != "kitab_go_kamus":
		return
	var tabs: Dictionary = kb.get("_tab_btns")
	var kbtn: Control = tabs["kamus"]["btn"] as Control
	var kr := kbtn.get_global_rect().grow(5.0)
	var extras: Array[Rect2] = [Rect2(888.0, 174.0, 220.0, 374.0)]
	_ensure_map_coach().show_spotlight_step(
		2, 5,
		"Klik Tab Kamus Sabda",
		"Bagus! Rincian aksara [b]Na[/b] langsung tampil di panel kanan.\nSekarang [b]klik tab Kamus Sabda[/b] di kiri untuk melihat daftar kata pertarungan.",
		kr,
		Vector2(416.0, 206.0),
		Vector2(kr.end.x + 6.0, kr.get_center().y - 18.0),
		"◀",
		"",
		extras,
		0.60,
		true,
		"Isi Kitab Aksara",
		436.0,
		140
	)

func _coach_show_kitab_click_word(kb: Control) -> void:
	if kb == null or not is_instance_valid(kb):
		_on_coach_kitab_closed()
		return
	_coach_step = "kitab_click_word"
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree() or _coach_step != "kitab_click_word":
		return
	var rows: Dictionary = kb.get("_kamus_row_by_word")
	var wbtn: Control = rows.get("caraka", null) as Control
	var wr := wbtn.get_global_rect().grow(4.0) if wbtn != null else Rect2(398.0, 286.0, 446.0, 50.0)
	var extras: Array[Rect2] = [Rect2(888.0, 174.0, 220.0, 374.0)]
	_ensure_map_coach().show_spotlight_step(
		3, 5,
		"Klik Sabda “Caraka”",
		"Di sini ada [b]17 Sabda Utama[/b] & [b]18 Sabda Rahasia[/b] ([b]Serang / Lindung / Pulih / Pusaka[/b]).\n[b]Klik baris “Caraka”[/b] untuk melihat suku kata & efeknya!",
		wr,
		Vector2(14.0, 386.0),
		Vector2(wr.get_center().x - 18.0, wr.end.y + 4.0),
		"▲",
		"",
		extras,
		0.60,
		true,
		"Isi Kitab Aksara",
		368.0,
		140
	)

func _coach_show_kitab_go_tentang(kb: Control) -> void:
	if kb == null or not is_instance_valid(kb):
		_on_coach_kitab_closed()
		return
	_coach_step = "kitab_go_tentang"
	await get_tree().process_frame
	if not is_inside_tree() or _coach_step != "kitab_go_tentang":
		return
	var tabs: Dictionary = kb.get("_tab_btns")
	var tbtn: Control = tabs["tentang"]["btn"] as Control
	var tr := tbtn.get_global_rect().grow(5.0)
	var extras: Array[Rect2] = [Rect2(888.0, 174.0, 220.0, 374.0)]
	_ensure_map_coach().show_spotlight_step(
		4, 5,
		"Klik Tab Tentang Aksara",
		"Mantap! Efek [b]Caraka[/b] kini tampil di kanan.\nSekarang [b]klik tab Tentang Aksara[/b] di kiri untuk melihat sejarah & [b]Catatan Lontar[/b].",
		tr,
		Vector2(416.0, 270.0),
		Vector2(tr.end.x + 6.0, tr.get_center().y - 18.0),
		"◀",
		"",
		extras,
		0.60,
		true,
		"Isi Kitab Aksara",
		436.0,
		140
	)

func _coach_show_kitab_close(kb: Control) -> void:
	if kb == null or not is_instance_valid(kb):
		_on_coach_kitab_closed()
		return
	_coach_step = "kitab_close"
	await get_tree().process_frame
	if not is_inside_tree() or _coach_step != "kitab_close":
		return
	var cb: Control = kb.get("_close_btn") as Control
	var close_r := cb.get_global_rect().grow(4.0) if cb != null else Rect2(1053.0, 84.0, 80.0, 80.0)
	var extras: Array[Rect2] = [Rect2(391.0, 148.0, 478.0, 476.0)]
	_ensure_map_coach().show_spotlight_step(
		5, 5,
		"Tutup Kitab & Lanjut Kuis",
		"Di tab ini tersimpan [b]sejarah Aksara Jawa[/b], sajak Aji Saka, & sumber [b]Serat Manik Moyo[/b].\n[b]Klik tombol ✕[/b] di kanan atas untuk langsung mengerjakan [b]Kuis Aksara[/b]!",
		close_r,
		Vector2(14.0, 386.0),
		Vector2(close_r.position.x - 42.0, close_r.get_center().y - 18.0),
		"▶",
		"",
		extras,
		0.58,
		true,
		"Isi Kitab Aksara",
		368.0,
		140
	)

func _start_ch1_map_tutorial(from_ch1_clear: bool = false) -> void:
	_panel.visible = false
	_set_card_dim(false)
	_selected_id = ""
	_refresh_nodes()
	_reset_overview()
	_cam_scale = 1.0
	_cam_pos = Vector2.ZERO
	_apply_camera_immediate()
	_coach_step = "open_kitab"
	var body_txt := ("[b]Chapter 1 selesai![/b] Aksara pertama ([b]Ha · Na · Ca · Ra · Ka[/b]) telah terbuka.\nKlik tombol [b]KITAB AKSARA[/b] di kanan atas untuk mempelajarinya sebelum bertarung." if from_ch1_clear
		else "Aksara pertama ([b]Ha · Na · Ca · Ra · Ka[/b]) telah terbuka! Klik tombol [b]KITAB AKSARA[/b] di kanan atas untuk mengenali bentuk huruf dan sabda pertamamu.")
	await get_tree().process_frame
	if not is_inside_tree() or _coach_step != "open_kitab":
		return
	var k_rect := _btn_kitab.get_global_rect().grow(6.0)
	_ensure_map_coach().show_spotlight_step(
		1, 4,
		"Buka Kitab Aksara",
		body_txt,
		k_rect,
		Vector2(620.0, 146.0),
		Vector2(k_rect.get_center().x - 18.0, k_rect.end.y + 4.0),
		"▲",
		""
	)

func _on_coach_kitab_closed() -> void:
	if not is_inside_tree() or not _coach_step.begins_with("kitab_"):
		return
	if Game.studied.has("n1_desa"):
		_coach_go_ch2()
	else:
		_coach_show_quiz_btn()

func _coach_show_quiz_btn() -> void:
	_coach_step = "quiz_open_btn"
	_open_node_card("n1_desa")
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree() or _coach_step != "quiz_open_btn":
		return
	if _last_quiz_btn == null or not is_instance_valid(_last_quiz_btn):
		_coach_go_ch2()
		return
	var qr := _last_quiz_btn.get_global_rect().grow(5.0)
	_ensure_map_coach().show_spotlight_step(
		3, 4,
		"Kerjakan Kuis Aksara",
		"Saatnya menguji ingatanmu! Klik tombol [b]Kuis Aksara 5 Soal[/b] yang disorot. Jawab benar semua (boleh ulang jika salah) untuk bonus [b]+1 Tinta & +1 Lontar[/b].",
		qr,
		Vector2(510.0, clampf(qr.get_center().y - 92.0, 150.0, 440.0)),
		Vector2(qr.end.x + 8.0, qr.get_center().y - 18.0),
		"◀",
		""
	)

func _coach_spotlight_panel(step_num: int, heading: String, copy: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree() or _coach_step.is_empty():
		return
	var pr := _panel.get_global_rect().grow(6.0)
	var cx := 512.0 if pr.position.x < 640.0 else 100.0
	var cy := clampf(pr.get_center().y - 92.0, 148.0, 430.0)
	_ensure_map_coach().show_spotlight_step(
		step_num, 4, heading, copy,
		pr,
		Vector2(cx, cy),
		Vector2.ZERO, "", ""
	)

func _coach_go_ch2() -> void:
	_coach_step = "go_ch2"
	_panel.visible = false
	_set_card_dim(false)
	_selected_id = ""
	_refresh_nodes()
	_reset_overview()
	for _i in 36:
		await get_tree().process_frame
		if not is_inside_tree() or _coach_step != "go_ch2":
			return
		if absf(_cam_scale - 1.0) <= 0.015 and _cam_pos.length() <= 4.0:
			break
	_cam_scale = 1.0
	_cam_pos = Vector2.ZERO
	_apply_camera_immediate()
	var n2_ctrl := _views.get("n2_gerbang", null) as Control
	var nc := n2_ctrl.get_global_rect().get_center() if n2_ctrl != null else Vector2(848.0, 396.0)
	var nr := Rect2(nc.x - 86.0, nc.y - 62.0, 178.0, 122.0)
	var extras: Array[Rect2] = []
	if _goal_bar_btn != null:
		extras.append(_goal_bar_btn.get_global_rect().grow(3.0))
	_ensure_map_coach().show_spotlight_step(
		4, 4,
		"Menuju Gerbang Istana",
		"Persiapan selesai! Sekarang klik titik [b]2. Gerbang Istana[/b] atau bilah [b]Tujuan Aktif[/b] di bawah untuk menghadapi pertarungan Sabda Aksara pertamamu.",
		nr,
		Vector2(160.0, 210.0),
		Vector2(nc.x - 18.0, nr.position.y - 40.0),
		"▼",
		"Siap Berangkat  »",
		extras,
		0.60,
		false
	)

func _finish_ch1_map_tutorial() -> void:
	_coach_step = ""
	Game.story_flags["ch1_map_tutorial_done"] = true
	Game.save_progress()
	if _map_coach != null and is_instance_valid(_map_coach):
		_map_coach.hide_all()

# ==============================================================================
# REFRESH STATUS & GAMBAR JALUR + LABEL WILAYAH
# ==============================================================================
func _refresh_hud() -> void:
	var nxt := Game.get_next_open_node()
	var heading := Game.get_active_chapter_heading()
	_title_lbl.text = heading
	_title_lbl.add_theme_font_size_override("font_size", 15 if heading.length() > 30 else 18)
	_tinta_lbl.text = "Tinta: %d" % Game.tinta
	_lontar_lbl.text = "Lontar: %d" % Game.lontar
	_aksara_lbl.text = "Aksara: %d/20" % (Game.tahap * 5)
	var canonical_cleared := 0
	for cid in Game.NODE_ORDER:
		if Game.cleared.has(cid):
			canonical_cleared += 1
	_progres_lbl.text = "Progres: %d/%d" % [canonical_cleared, Game.NODE_ORDER.size()]
	var nd := Game.get_node_def(nxt)
	if not nd.is_empty():
		_goal_bar_lbl.text = "Tujuan Aktif: [Chapter %s • %s]  —  Klik titik atau di sini »" % [
			String(nd.get("code", "")), String(nd.get("short_title", nd.get("title", "")))
		]

func _refresh_nodes() -> void:
	var nxt := Game.get_next_open_node()
	for id in _views.keys():
		var mn := _views[id] as Control
		mn.visible = true
		var s := "locked"
		if id == nxt and Game.unlocked.has(id) and not Game.cleared.has(id):
			s = "open"
		elif Game.cleared.has(id):
			s = "cleared"
		elif Game.unlocked.has(id):
			s = "open"
		mn.call("set_status", s, (id == nxt and s == "open"), id == _selected_id)
	_rebuild_active_leg_cache(nxt)
	_apply_chapter_mood(nxt)
	_static_path_layer.queue_redraw()
	_active_path_layer.queue_redraw()
	_refresh_hud()

func _apply_chapter_mood(nxt: String) -> void:
	# Mood kartografi adaptif sangat halus per babak (menjaga keterbacaan penuh)
	var sea_mood := Color(1.0, 1.0, 1.0)
	var sea_str := 0.0
	var glint_i := 1.0
	var land_mood := Color(1.0, 1.0, 1.0)
	var land_str := 0.0
	var glaze_s := 1.0
	var shaft_s := 0.065
	var sun_col := Color(1.0, 0.87, 0.54)

	var g_exp := 1.01
	var g_con := 1.05
	var g_sat := 1.05
	var g_sh := Vector3(0.98, 0.94, 0.90)
	var g_mid := Vector3(1.02, 1.00, 0.95)
	var g_hi := Vector3(1.03, 0.99, 0.92)
	var g_vig := 0.24
	var g_vcol := Color(0.075, 0.042, 0.018)

	if nxt in ["n2_gerbang", "n3_istana_cengkar"]:
		sea_mood = Color(0.96, 0.94, 0.98)
		sea_str = 0.14
		glint_i = 0.94
		land_mood = Color(1.00, 0.96, 0.92)
		land_str = 0.16
		glaze_s = 0.92
		shaft_s = 0.052
		g_exp = 0.99
		g_con = 1.07
		g_sat = 1.06
		g_sh = Vector3(0.98, 0.90, 0.87)
		g_vig = 0.26
	elif nxt in ["n5_penyamun", "n5_majeti_reuni", "n6_dua_kesetiaan"]:
		# Nuansa senja tembaga lembut saat pelayaran menuju Pulau Majeti & Beringin Senja
		sea_mood = Color(0.93, 0.90, 0.99)
		sea_str = 0.22
		glint_i = 1.15
		land_mood = Color(1.02, 0.91, 0.84)
		land_str = 0.22
		glaze_s = 1.06
		shaft_s = 0.075
		sun_col = Color(1.0, 0.76, 0.44)
		g_exp = 0.98
		g_con = 1.07
		g_sat = 1.08
		g_sh = Vector3(0.94, 0.88, 0.95)
		g_mid = Vector3(1.04, 0.97, 0.90)
		g_hi = Vector3(1.05, 0.94, 0.84)
		g_vig = 0.26
		g_vcol = Color(0.08, 0.036, 0.028)
	elif nxt == "n7_hanacaraka":
		# Cahaya gading keemasan cerah untuk bab penutup Pendopo Hanacaraka
		glint_i = 1.12
		land_mood = Color(1.03, 1.00, 0.92)
		land_str = 0.14
		glaze_s = 1.12
		shaft_s = 0.082
		sun_col = Color(1.0, 0.90, 0.60)
		g_exp = 1.02
		g_con = 1.05
		g_sat = 1.06
		g_mid = Vector3(1.03, 1.01, 0.94)
		g_hi = Vector3(1.05, 1.00, 0.90)
		g_vig = 0.22

	if _sea_mat:
		_sea_mat.set_shader_parameter("sea_mood_tint", sea_mood)
		_sea_mat.set_shader_parameter("mood_strength", sea_str)
		_sea_mat.set_shader_parameter("glint_intensity", glint_i)
	if _land_mat:
		_land_mat.set_shader_parameter("land_mood_tint", land_mood)
		_land_mat.set_shader_parameter("mood_strength", land_str)
	if _sun_mat:
		_sun_mat.set_shader_parameter("glaze_strength", glaze_s)
		_sun_mat.set_shader_parameter("shaft_strength", shaft_s)
		_sun_mat.set_shader_parameter("sun_color", sun_col)
	if _grade_mat:
		_grade_mat.set_shader_parameter("exposure", g_exp)
		_grade_mat.set_shader_parameter("contrast", g_con)
		_grade_mat.set_shader_parameter("saturation", g_sat)
		_grade_mat.set_shader_parameter("shadow_tint", g_sh)
		_grade_mat.set_shader_parameter("mid_tint", g_mid)
		_grade_mat.set_shader_parameter("high_tint", g_hi)
		_grade_mat.set_shader_parameter("vignette_amt", g_vig)
		_grade_mat.set_shader_parameter("vignette_col", g_vcol)

func _draw_region_labels() -> void:
	var f := Game.serif
	var ink := Color(0.24, 0.14, 0.06, 0.94)
	var halo := Color(0.97, 0.92, 0.78, 0.84)
	var regions := [
		{"txt": "TANAH MEDANG KAMULAN", "pos": Vector2(738, 622), "sz": 17, "col": ink},
		{"txt": "PULAU MAJETI", "pos": Vector2(142, 524), "sz": 17, "col": ink},
		{"txt": "~ Selat Nusantara ~", "pos": Vector2(368, 442), "sz": 14, "col": Color(0.18, 0.26, 0.29, 0.88)},
	]
	for r in regions:
		var p: Vector2 = r["pos"]
		var txt: String = r["txt"]
		var sz: int = int(r["sz"])
		for off in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(1, 1)]:
			_label_layer.draw_string(f, p + off, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, halo)
		_label_layer.draw_string(f, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, r["col"])

func _curve_point(a: Vector2, b: Vector2, bend: float, t: float) -> Vector2:
	var mid := (a + b) * 0.5
	var dir := (b - a).normalized()
	var ctrl := mid + dir.orthogonal() * bend
	return a.lerp(ctrl, t).lerp(ctrl.lerp(b, t), t)

static func _get_dot_tex() -> ImageTexture:
	if _dot_tex_cache != null:
		return _dot_tex_cache
	var sz := 16
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c := Vector2(7.5, 7.5)
	for y in sz:
		for x in sz:
			var d := Vector2(x, y).distance_to(c)
			var a := clampf((7.2 - d) * 0.9, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	_dot_tex_cache = ImageTexture.create_from_image(img)
	return _dot_tex_cache

func _draw_batched_dot(canvas: Control, dot_tex: Texture2D, center: Vector2, radius: float, col: Color) -> void:
	var d := radius * 2.0
	canvas.draw_texture_rect(dot_tex, Rect2(center.x - radius, center.y - radius, d, d), false, col)

func _get_map_edges() -> Array:
	var edges: Array = []
	for i in Game.NODE_ORDER.size() - 1:
		edges.append({"a": Game.NODE_ORDER[i], "b": Game.NODE_ORDER[i + 1]})
	return edges

func _edge_params(a_id: String, b_id: String) -> Dictionary:
	var is_sea := (a_id == "n4_istana_ajisaka" and b_id == "n5_penyamun") \
		or (a_id == "n5_penyamun" and b_id == "n5_majeti_reuni") \
		or (a_id == "n6_dua_kesetiaan" and b_id == "n7_hanacaraka")
	var bend := -58.0 if (a_id == "n6_dua_kesetiaan") else (-18.0 if (a_id == "n5_penyamun") else (42.0 if is_sea else 22.0))
	return {"is_sea": is_sea, "bend": bend}

func _is_edge_cleared(a_id: String, b_id: String) -> bool:
	return Game.cleared.has(a_id) and Game.cleared.has(b_id)

func _rebuild_active_leg_cache(nxt: String) -> void:
	_active_leg_cache.clear()
	_active_leg_valid = false
	for ed in _get_map_edges():
		var a_id: String = ed["a"]
		var b_id: String = ed["b"]
		var def_a := Game.get_node_def(a_id)
		var def_b := Game.get_node_def(b_id)
		if def_a.is_empty() or def_b.is_empty():
			continue
		if Game.cleared.has(a_id) and b_id == nxt:
			var a: Vector2 = def_a["pos"]
			var b: Vector2 = def_b["pos"]
			var ep := _edge_params(a_id, b_id)
			var is_sea: bool = ep["is_sea"]
			var bend: float = ep["bend"]
			var dist := a.distance_to(b)
			var steps := maxi(8, int(dist / 14.0))
			var mid := (a + b) * 0.5
			var ctrl := mid + (b - a).normalized().orthogonal() * bend
			var glow := Color(0.18, 0.54, 0.66, 0.56) if is_sea else Color(0.24, 0.12, 0.03, 0.62)
			var dot := Color(0.86, 0.97, 0.99, 0.98) if is_sea else Color(1.0, 0.86, 0.38, 0.98)
			_active_leg_cache = {
				"a": a, "b": b, "ctrl": ctrl, "steps": steps, "is_sea": is_sea,
				"glow_col": glow,
				"dot_col": dot,
			}
			_active_leg_valid = true
			_active_c0 = a
			_active_c1 = (ctrl - a) * 2.0
			_active_c2 = a - ctrl * 2.0 + b
			_active_steps = steps
			_active_inv_steps = 1.0 / float(steps)
			_active_glow_col = glow
			_active_dot_col = dot
			break

func _draw_static_paths() -> void:
	var nxt := Game.get_next_open_node()
	var dot_tex := _get_dot_tex()
	for ed in _get_map_edges():
		var a_id: String = ed["a"]
		var b_id: String = ed["b"]
		var def_a := Game.get_node_def(a_id)
		var def_b := Game.get_node_def(b_id)
		if def_a.is_empty() or def_b.is_empty():
			continue
		var is_active_leg := Game.cleared.has(a_id) and b_id == nxt
		if is_active_leg:
			continue
		var a: Vector2 = def_a["pos"]
		var b: Vector2 = def_b["pos"]
		var ep := _edge_params(a_id, b_id)
		var is_sea: bool = ep["is_sea"]
		var bend: float = ep["bend"]
		var both_cleared := _is_edge_cleared(a_id, b_id)
		var dist := a.distance_to(b)
		var steps := maxi(10, int(dist / 13.0))
		var mid := (a + b) * 0.5
		var ctrl := mid + (b - a).normalized().orthogonal() * bend
		var shadow_col := Color(0.96, 0.90, 0.74, 0.52) if not both_cleared else Color(0.18, 0.10, 0.04, 0.52)
		var dot_col: Color = (Color(0.16, 0.44, 0.54, 0.95) if is_sea else Color(0.76, 0.52, 0.14, 0.96)) if both_cleared \
			else (Color(0.15, 0.36, 0.42, 0.74) if is_sea else Color(0.32, 0.20, 0.09, 0.74))

		for k in range(1, steps):
			var t := float(k) / float(steps)
			if t >= 0.94 or t <= 0.08:
				continue
			var p := a.lerp(ctrl, t).lerp(ctrl.lerp(b, t), t)
			if both_cleared:
				_draw_batched_dot(_static_path_layer, dot_tex, p, 4.6, shadow_col)
				_draw_batched_dot(_static_path_layer, dot_tex, p, 3.1, dot_col)
			else:
				_draw_batched_dot(_static_path_layer, dot_tex, p, 4.2, shadow_col)
				_draw_batched_dot(_static_path_layer, dot_tex, p, 2.8, dot_col)

func _draw_active_path() -> void:
	if not _active_leg_valid:
		return
	var dot_tex := _get_dot_tex()
	var c0 := _active_c0
	var c1 := _active_c1
	var c2 := _active_c2
	var steps := _active_steps
	var inv_steps := _active_inv_steps
	var glow_col := _active_glow_col
	var dot_col := _active_dot_col
	var phase_shift := fmod(_t * 0.75, 1.0) * inv_steps

	for k in range(1, steps):
		var t := float(k) * inv_steps + phase_shift
		if t >= 0.96 or t <= 0.06:
			continue
		var p := c0 + (c1 + c2 * t) * t
		_draw_batched_dot(_active_path_layer, dot_tex, p, 5.6, glow_col)
		_draw_batched_dot(_active_path_layer, dot_tex, p, 3.2, dot_col)

# ==============================================================================
# PION WAYANG AJI SAKA
# ==============================================================================
func _pawn_pos_for_node(id: String) -> Vector2:
	var p: Vector2 = Game.get_node_def(id).get("pos", Vector2(664, 468))
	# Berdiri rapi di sebelah kiri node agar sama sekali tidak bertabrakan dengan lencana "▼ TUJUAN"
	return p + Vector2(-72.0, -52.0)

func _draw_pawn_shadow() -> void:
	var dot := _get_dot_tex()
	_pawn.draw_texture_rect(dot, Rect2(-2.0, 53.0, 34.0, 11.0), false, Color(0.14, 0.08, 0.03, 0.26))
	_pawn.draw_texture_rect(dot, Rect2(6.0, 52.0, 28.0, 12.0), false, Color(0.10, 0.06, 0.02, 0.50))

func _build_pawn_sprite() -> void:
	if not ResourceLoader.exists(AJI_DIR + "body.png"):
		return
	_pv = Node2D.new()
	_pv.position = Vector2(20.0, 64.0)
	_pv.modulate = Color(0.98, 0.94, 0.87, 1.0)
	_pawn.add_child(_pv)
	for part in ["body", "arm_back", "arm_front"]:
		var tex: Texture2D = load(AJI_DIR + part + ".png")
		var tsz := tex.get_size()
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(PS, PS)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var top_left := Vector2(-tsz.x * PS * 0.5, -tsz.y * PS)
		if part != "body":
			var k: String = part.substr(4)
			var piv: Vector2 = AJI_PIV[k]
			sp.offset = -piv
			sp.position = top_left + piv * PS
			_pv_arms[k] = sp
		else:
			sp.position = top_left
		_pv.add_child(sp)
	_pv_idle = create_tween().set_loops()
	_pv_idle.tween_property(_pv, "rotation", 0.04, 1.35).set_trans(Tween.TRANS_SINE)
	_pv_idle.tween_property(_pv, "rotation", -0.04, 1.35).set_trans(Tween.TRANS_SINE)

func _walk_pawn_to(target_id: String) -> void:
	var from := _pawn.position
	var to := _pawn_pos_for_node(target_id)
	var dist := from.distance_to(to)
	var n := clampi(int(dist / 36.0), 4, 14)
	var step_dur := clampf(0.45 / float(n), 0.035, 0.075)
	if _pv:
		_pv_idle.pause()
		if absf(to.x - from.x) > 2.0:
			_pv.scale.x = 1.0 if to.x >= from.x else -1.0
	for i in n:
		var sg := 1.0 if i % 2 == 0 else -1.0
		var t_end := float(i + 1) / float(n)
		var next_p := _curve_point(from, to, -24.0, t_end)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(_pawn, "position", next_p, step_dur)
		if _pv:
			tw.tween_property(_pv, "rotation", 0.09 * sg, step_dur)
			tw.tween_property(_pv, "position:y", 59.0, step_dur)
			_pv_arms["front"].rotation = 0.42 * sg
			_pv_arms["back"].rotation = -0.42 * sg
		await tw.finished
		if _pv:
			var td := create_tween()
			td.tween_property(_pv, "position:y", 64.0, step_dur * 0.45)
			await td.finished
	if _pv:
		_pv.rotation = 0.0
		for k in _pv_arms:
			_pv_arms[k].rotation = 0.0
		_pv_idle.play()

# ==============================================================================
# LOOP ANIMASI 60+ FPS (LAUT, KAPAL, AWAN, JALUR, KAMERA HALUS)
# ==============================================================================
func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	_t += dt

	# 1. Shader laut & pendar hangat matahari
	if _sea_mat:
		_sea_mat.set_shader_parameter("time_sec", _t)
	if _sun_mat:
		_sun_mat.set_shader_parameter("time_sec", _t)

	# 2. Properti hidup (kapal bergoyang, naga laut mengayun, kompas berpendar — sub-pixel Node2D/Sprite2D!)
	for pr: MapProp in _props:
		var ph := pr.phase
		match pr.kind:
			PropKind.SHIP:
				var bp := pr.base_pos
				pr.node.position = Vector2(bp.x + sin(_t * 0.65 + ph) * 2.2, bp.y + cos(_t * 1.45 + ph) * 2.4)
				pr.node.rotation = sin(_t * 1.25 + ph) * 0.065
			PropKind.SERPENT:
				var bp := pr.base_pos
				pr.node.position = Vector2(bp.x, bp.y + sin(_t * 1.35 + ph) * 2.8)
				pr.node.rotation = sin(_t * 0.9 + ph) * 0.032
			PropKind.COMPASS:
				var glow := 0.94 + 0.06 * sin(_t * 1.1)
				pr.sprite.modulate = Color(1.0, glow, glow * 0.96, 1.0)

	# 3. Awan lukisan & bayangan awan melintas pelan sub-pixel (bebas integer-snap Control!)
	for c: DriftingCloud in _clouds:
		var hw := c.half_w
		var nx := c.cloud.position.x + c.speed * dt
		if nx - hw > 1340.0:
			nx = -hw - 40.0
		var ny := c.base_y + sin(_t * 0.4 + (nx - hw) * 0.01) * 3.0
		c.cloud.position = Vector2(nx, ny)
		c.shadow.position = Vector2(nx - 12.0, ny + 22.0)

	# 4. Perbarui hanya 1 jalur tujuan aktif (jalur statis tidak digambar ulang tiap frame!)
	if _active_leg_valid:
		_active_path_layer.queue_redraw()

	# 5. Kamera damping eksponensial (sangat mulus tanpa patah!)
	var damp := 1.0 - exp(-9.5 * dt)
	if absf(_cam_scale - _cam_target_scale) > 0.0005 or _cam_pos.distance_to(_cam_target_pos) > 0.25:
		_cam_scale = lerpf(_cam_scale, _cam_target_scale, damp)
		_cam_pos = _cam_pos.lerp(_cam_target_pos, damp)
		_apply_camera_immediate()
