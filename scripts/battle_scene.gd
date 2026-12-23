extends Control
# Pertempuran bergilir. Susun aksara menjadi sabda (kata) lalu rapalkan.
# Karakter & musuh berupa persegi panjang; saat merapal, ubin aksara melesat sebagai proyektil.

const Aksara = preload("res://scripts/aksara.gd")
const CharacterDB = preload("res://scripts/data/character_db.gd")
const UITheme = preload("res://scripts/ui/ui_theme.gd")
const BattleVFX = preload("res://scripts/ui/battle_vfx.gd")
const BattleNodePool = preload("res://scripts/ui/battle_node_pool.gd")

class FloatingDamageLabel extends Label:
	var animation: Tween

	func reset_state() -> void:
		text = ""
		remove_theme_font_size_override("font_size")
		remove_theme_color_override("font_color")
		remove_theme_color_override("font_outline_color")
		remove_theme_constant_override("outline_size")
		BattleNodePool.reset_control(self, animation)
		animation = null

var _battle_effect_pool := BattleNodePool.new()
const PATH_TUTORIAL_CARD := "res://scripts/ui/battle_tutorial_card.gd"
const PATH_GUIDE_OVERLAY := "res://scripts/ui/battle_guide_overlay.gd"
const PATH_HANACARAKA := "res://scripts/ui/hanacaraka_cinematic.gd"
const PATH_SEMBURAN_MURKA := "res://scripts/ui/semburan_murka_cinematic.gd"
const PATH_ARUS_BALIK := "res://scripts/ui/arus_balik_cinematic.gd"
const PATH_PADHAJAYANYA := "res://scripts/ui/padhajayanya_cinematic.gd"
const PATH_MAGABATHANGA := "res://scripts/ui/magabathanga_cinematic.gd"
const ARUS_DIR := "res://assets/ui/battle/arus_balik/"
const ARUS_ART := ["sea", "wave", "marlin", "throw", "lontar", "tangkap", "siaga", "layar", "buih", "kru", "pemimpin"]
const PRABU_REACTION := "res://assets/ui/battle/hanacaraka/prabu_tangkis.png"
const HANACARAKA_ART := {
	"kelir": "res://assets/ui/battle/hanacaraka/langit_surya.png",
	"sprite": "res://assets/aji/hanacaraka.png",
	"lift": "res://assets/aji/hanacaraka_angkat.png",
	"surya": "res://assets/ui/battle/hanacaraka/surya_seal_ring.png",
	"climax": "res://assets/ui/battle/hanacaraka/aji_ult_climax.png",
	"hening": "res://assets/ui/battle/hanacaraka/aji_hening.png",
	"thrust": "res://assets/ui/battle/hanacaraka/aji_dorong.png",
	"cutin": "res://assets/ui/battle/hanacaraka/aji_cutin_bg.png",
}
const SEMBURAN_ART := {
	"charge": "res://assets/dewata/cengkar_ult_charge.png",
	"roar": "res://assets/dewata/cengkar_ult_roar.png",
}
const PORTRAIT_GRADE_SHADER = preload("res://scripts/shaders/portrait_grade.gdshader")
const ATMOSPHERE_LAYER_SHADER = preload("res://scripts/shaders/atmosphere_layer.gdshader")
const LIGHT_OVERLAY_SHADER = preload("res://scripts/shaders/light_overlay.gdshader")
const STAGE_GRADE_SHADER = preload("res://scripts/shaders/stage_grade.gdshader")

const RACK_SIZE := 8
const MAX_WORD := 5
const GOLD := Color(0.86, 0.69, 0.35)
const INK := Color(0.1, 0.07, 0.04)
const GROUND_Y := 330.0
const KIND_COL := {
	"serang": Color(0.95, 0.55, 0.3),
	"lindung": Color(0.45, 0.72, 0.95),
	"pulih": Color(0.5, 0.9, 0.55),
	"pusaka": Color(1.0, 0.85, 0.35),
}
const CRIMSON := Color(0.78, 0.1, 0.1)
const ACCENT := Color(0.9, 0.35, 0.15)
const AJI_DIR := "res://assets/aji/"
const AJI_SCALE := 0.34   # pose 247x400 -> ~84x136 (tinggi unit mengikuti)
const AJI_SLASH_TIP := {
	"slash_low": Vector2(576, 318),
	"slash_rise": Vector2(566, 130),
}
const SEM_DIR := "res://assets/sembada/"
const DORA_DIR := "res://assets/dora/"
const DORA_PHASE_TWO_IDLE := DORA_DIR + "idle_p2_refined_hd.png"
const DORA_PHASE_TWO_KERIS_TIP := Vector2(0.666, 0.376)
const DORA_P1_ULT_RATIO := 0.25
const DORA_P2_ULT_RATIO := 0.50
const DORA_MAX_ULTS := 2
const CH7_SEMBADA_HP := 180
const CH7_BUFFED_WORDS := {"rana": 15, "kara": 15, "saka": 15}
const DEWATA_DIR := "res://assets/dewata/"
const DEWATA_FLY_Y := -36.0
const DEWATA_P2_SIZE := Vector2(420.0, 262.0)
const DEWATA_ULT_DMG := 43
const DEWATA_MAX_ULTS := 2
const DEWATA_P2_FOOT := Vector2(886.0, 448.0)
const SHIELD_THORNS_DMG := Aksara.SHIELD_THORNS_DMG
const ELITE_DIR := "res://assets/enemies/pengawal_elit/"
const BANDIT_DIRS := {
	"scout": "res://assets/enemies/penyamun_pengintai/",
	"leader": "res://assets/enemies/penyamun_pimpinan/",
	"bruiser": "res://assets/enemies/penyamun_perompak/",
}
const ALLY_POSES := {
	"aji": ["idle", "heal", "hit", "atk2a", "atk2b", "charge", "atk", "fly", "slash_low", "slash_rise"],
	"sembada": ["idle", "heal", "atk2a", "atk2b", "charge", "atk", "atk_b"],
	"dora": ["idle", "hit", "atk2a", "atk2b", "charge", "atk"],
}
const SHORE_ARENAS := ["pulau_persinggahan", "pulau_majeti_senja", "majeti_duel"]
const SPEAR_POSES := ["brace", "rush", "leap", "pierce", "land"]
const GATE_GUARD_SPRITE := "res://assets/enemies/pengawal.png"
const GATE_GUARD_DIR := "res://assets/enemies/pengawal_istana/"
const GATE_GUARD_TIP := Vector2(70.0 / 1280.0, 505.0 / 912.0)
const BATTLE_UI_DIR := "res://assets/ui/battle/"
const SPRITE_TINT := Color(0.96, 0.97, 0.91)   # menyelaraskan warna sprite dengan latar
const AOE_MULT := 0.8     # pengali damage serangan spesial 5 aksara (AOE)
const USE_3D := false     # true = latar 3D lama, false = latar 2D painterly
const AJI_PIV := {"front": Vector2(216.4, 129.3), "back": Vector2(90.7, 126.9)}   # bahu (px sprite)
const PARTY_COLORS := [Color(0.28, 0.5, 0.72), Color(0.78, 0.5, 0.2), Color(0.35, 0.6, 0.38)]
const AJI_CUTIN_META := {
	"serang": {
		"file": "cutin_aji_serang.png",
		"cx": 838.1,
		"cy": 187.5,
		"cw": 576.2,
		"angle": -0.07983,
		"gleam": Color(1.0, 0.88, 0.46),
		"outline": Color(0.24, 0.03, 0.02, 0.96),
		"text_col": Color(1.0, 0.90, 0.54),
	},
	"lindung": {
		"file": "cutin_aji_lindung.png",
		"cx": 838.1,
		"cy": 197.1,
		"cw": 578.8,
		"angle": -0.07817,
		"gleam": Color(0.55, 0.85, 1.0),
		"outline": Color(0.03, 0.09, 0.24, 0.96),
		"text_col": Color(0.98, 0.92, 0.62),
	},
	"pulih": {
		"file": "cutin_aji_pulih.png",
		"cx": 836.9,
		"cy": 207.5,
		"cw": 583.8,
		"angle": -0.07320,
		"gleam": Color(0.65, 1.0, 0.72),
		"outline": Color(0.03, 0.14, 0.07, 0.96),
		"text_col": Color(0.98, 0.93, 0.64),
	},
	"pusaka": {
		"file": "cutin_aji_pusaka.png",
		"cx": 838.8,
		"cy": 190.2,
		"cw": 577.5,
		"angle": -0.08480,
		"gleam": Color(1.0, 0.94, 0.56),
		"outline": Color(0.05, 0.03, 0.02, 0.98),
		"text_col": Color(1.0, 0.94, 0.62),
	},
}

var enc: Dictionary
var tutorial := false
var tragic_duel := false
var known: Array = []
var party: Array = []
var enemies: Array = []
var party_units: Array = []
var enemy_units: Array = []
var rack: Array = []
var selected: Array = []
var active_char := 0
var target := 0
var turn := 1
var busy := false
var over := false
var phase := "Fase Sabda"
var _active_attacker_idx := -1
var _thorns_done_this_attack := false

var stage: Control
var cam3d: Camera3D
var fx: Control
var _pause_button: Button
var _arena_vignette: TextureRect
var _stage_grade: ColorRect
var _arena_light_rect: ColorRect
var _arena_light_mat: ShaderMaterial
var _arena_fog_mat: ShaderMaterial
var _arena_particles: CPUParticles2D
var banner: Label
var banner_title_lbl: Label
var banner_plaque: TextureRect
var turn_lbl: Label
var log_lbl: RichTextLabel
var slot_row: HBoxContainer
var rack_row: HBoxContainer
var suggest_row: HBoxContainer
var preview_lbl: Label
var cast_btn: TextureButton
var cast_lbl: Label
var ink_btn: TextureButton
var ink_lbl: Label
var log_nodes: Array = []
var pause_ov: ColorRect
var clear_btn: Button
var end_btn: Button
var _action_timers: Dictionary[SceneTreeTimer, Node] = {}
var _unit_timers: Dictionary[Node, Array] = {}
var _am: Node = null
var _card_tex_cache: Dictionary = {}
var _kind_icon_cache: Dictionary = {}
var _ui_tex_cache: Dictionary = {}
var _arena_bg_id := "hutan"
var _ally_unit_mat: ShaderMaterial = null
var _enemy_unit_mat: ShaderMaterial = null
var _vfx: BattleVFX = null
var _slot_pool: Array[Dictionary] = []
var _rack_pool: Array[Dictionary] = []
var _suggest_pool: Array[Dictionary] = []
var _suggest_empty_lbl: Label = null
var _hint_btn: Button = null
var _tut_practice_hint := false
var _hint_word_this_turn := ""
var _hint_reason_this_turn := ""
var _threaded_reqs: Dictionary = {}
var _threaded_scripts: Dictionary = {}
var _prewarmed_tex: Dictionary = {}
var _prewarmed_scripts: Dictionary = {}
var _prewarmed_voice: AudioStream
var _warmup_started := false
var _warmup_done := false
var _tex_btn_style_cache: Dictionary = {}
var _last_cast_valid: int = -1
var _last_preview_state: int = -1
var _stage_dim: ColorRect = null
var _cam_rest_pos := Vector2.ZERO
var _cam_tw: Tween = null
var _dim_tw: Tween = null
var _guide_tw: Tween = null
var _shake_tw: Tween = null
var _rumble_seq := 0
var _action_hud_nodes: Array[CanvasItem] = []
var _action_hud_self_nodes: Array[CanvasItem] = []
var _float_stack: Dictionary = {}
var _tut_brief_turn := 0
var _tut_rerolled := false
var _tut_layer: Control = null
var _tut_mask: TutorialSpotlightMask = null
var _tut_card: Control = null
var _tut_ptr: Label = null
var _tut_layout_queued := false
var _guide_button: Button = null
var _log_button: Button = null
var _guide_ov: Control = null

# Sistem Peluang Langka Sabda Pusaka:
# - Minimal 1x tiap battle (terjamin lewat pity giliran, HP musuh <= 45%, atau saat terdesak sebelum gugur)
# - Maksimal 2x tiap battle; kemunculan ke-2 SANGAT LANGKA (tanpa pity paksa, jeda >= 10 giliran usai ke-1, peluang 0.3%/giliran)
const PUSAKA_MAX_SPAWNS := 2
const PUSAKA_CHANCE_1ST := 0.05
const PUSAKA_CHANCE_2ND := 0.003
const PUSAKA_REROLL_MULT := 0.50
const PUSAKA_2ND_COOLDOWN := 10
const PUSAKA_RESPAWN_COOLDOWN := 3
var _pusaka_spawns := 0
var _pusaka_cast_count := 0
var _pusaka_last_cast_turn := -99
var _pusaka_last_offer_turn := -99
var _pusaka_2nd_spawned := false
var _pusaka_armed := false
var _pusaka_pity_turn := 6
var _battle_enemy_total_max := 0

class TutorialSpotlightMask extends Control:
	var shade_color := Color(0.02, 0.015, 0.01, 0.60)
	var focus_rect := Rect2()
	var extra_focus_rects: Array[Rect2] = []
	var allow_rects: Array[Rect2] = []
	var rim := StyleBoxFlat.new()

	func _ready() -> void:
		rim.draw_center = false
		rim.border_color = Color("#ffdb70")
		rim.set_border_width_all(2)
		rim.set_corner_radius_all(8)
		rim.shadow_color = Color(1.0, 0.65, 0.22, 0.50)
		rim.shadow_size = 6

	func _has_point(point: Vector2) -> bool:
		if focus_rect.size.x > 0.0 and focus_rect.has_point(point):
			return false
		for er in extra_focus_rects:
			if er.size.x > 0.0 and er.has_point(point):
				return false
		for ar in allow_rects:
			if ar.has_point(point):
				return false
		return true

	func _draw() -> void:
		var screen := Rect2(Vector2.ZERO, size)
		var holes: Array[Rect2] = []
		var all_candidates: Array[Rect2] = [focus_rect]
		all_candidates.append_array(extra_focus_rects)
		for candidate: Rect2 in all_candidates:
			if candidate.size.x > 0.0 and candidate.size.y > 0.0:
				var clipped: Rect2 = candidate.intersection(screen)
				if clipped.size.x > 0.0 and clipped.size.y > 0.0:
					holes.append(clipped)
		if holes.is_empty():
			draw_rect(screen, shade_color)
			return
		if holes.size() == 1:
			var r := holes[0]
			if r.position.y > 0.0:
				draw_rect(Rect2(0.0, 0.0, size.x, r.position.y), shade_color)
			if r.end.y < size.y:
				draw_rect(Rect2(0.0, r.end.y, size.x, size.y - r.end.y), shade_color)
			if r.position.x > 0.0:
				draw_rect(Rect2(0.0, r.position.y, r.position.x, r.size.y), shade_color)
			if r.end.x < size.x:
				draw_rect(Rect2(r.end.x, r.position.y, size.x - r.end.x, r.size.y), shade_color)
			draw_style_box(rim, r.grow(2.0))
			return
		var ys: Array[float] = [0.0, size.y]
		for h in holes:
			ys.append(h.position.y)
			ys.append(h.end.y)
		ys.sort()
		for yi in ys.size() - 1:
			var y0 := ys[yi]
			var y1 := ys[yi + 1]
			if y1 - y0 <= 0.5:
				continue
			var ym := (y0 + y1) * 0.5
			var spans: Array[Vector2] = []
			for h in holes:
				if ym >= h.position.y and ym <= h.end.y:
					spans.append(Vector2(h.position.x, h.end.x))
			spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
			var cx := 0.0
			for sp in spans:
				if sp.x > cx:
					draw_rect(Rect2(cx, y0, sp.x - cx, y1 - y0), shade_color)
				cx = maxf(cx, sp.y)
			if cx < size.x:
				draw_rect(Rect2(cx, y0, size.x - cx, y1 - y0), shade_color)
		for h in holes:
			draw_style_box(rim, h.grow(2.0))

static var _btn_style_cache: Dictionary = {}
static var _empty_focus: StyleBoxEmpty = null
static var _orb_tex_cache: GradientTexture2D = null
static var _add_mat_cache: CanvasItemMaterial = null
static var _cutin_font_cache: Font = null
static var _glow_cache: GradientTexture2D = null
static var _shadow_cache: GradientTexture2D = null
static var _hp_bg_style: StyleBoxFlat = null
static var _hp_ally_style: StyleBoxFlat = null
static var _hp_enemy_style: StyleBoxFlat = null
static var _def_fill_style: StyleBoxFlat = null
static var _hint_border_style: StyleBoxFlat = null

static func _encounter_party(encounter: Dictionary) -> Array[Dictionary]:
	var members: Array[Dictionary] = []
	var wanted_names: Array = Game.get_encounter_party_names(encounter)
	for p: Dictionary in Game.PARTY:
		if not wanted_names.is_empty() and not wanted_names.has(p["name"]):
			continue
		if wanted_names.is_empty() and encounter.get("solo", false) and not members.is_empty():
			break
		members.append(p)
	return members

static func _battle_background(encounter: Dictionary) -> String:
	return String(encounter.get("bg_id", Game.pending_battle_bg if Game.mode == "story" else "hutan"))

static func _get_unit_style(d: Dictionary, is_enemy: bool) -> String:
	if not is_enemy and d["name"] == "Aji Saka" and ResourceLoader.exists(AJI_DIR + "idle.png"):
		return "aji"
	elif not is_enemy and d["name"] == "Sembada" and ResourceLoader.exists(SEM_DIR + "idle.png"):
		return "sembada"
	elif not is_enemy and d["name"] == "Dora" and ResourceLoader.exists(DORA_DIR + "idle.png"):
		return "dora"
	elif is_enemy and bool(d.get("dewata_boss", false)) and ResourceLoader.exists(DEWATA_DIR + "s4.png"):
		return "dewata_boss"
	elif is_enemy and bool(d.get("dora_duel", false)) and ResourceLoader.exists(DORA_DIR + "idle.png"):
		return "dora_enemy"
	elif is_enemy and bool(d.get("elite_guard", false)) and ResourceLoader.exists(ELITE_DIR + "idle.png"):
		return "elite_guard"
	elif is_enemy and not String(d.get("bandit_role", "")).is_empty() and BANDIT_DIRS.has(String(d.get("bandit_role", ""))):
		return "bandit_" + String(d.get("bandit_role", ""))
	elif is_enemy and not String(d.get("sprite", "")).is_empty() and ResourceLoader.exists(String(d.get("sprite", ""))):
		return "enemy_sprite"
	return ""

static func _append_pose_paths(paths: Array[String], directory: String, poses: Array) -> void:
	for pose: String in poses:
		paths.append(directory + pose + ".png")

static func _battle_bgm(encounter: Dictionary) -> String:
	return String(encounter.get("bgm", Game.pending_battle_bgm if not Game.pending_battle_bgm.is_empty() else "battle"))

static func _battle_ambient(encounter: Dictionary) -> String:
	var bg_id := String(encounter.get("bg_id", ""))
	if bool(encounter.get("tragic_duel", false)) or bg_id in ["pulau_persinggahan", "tebing_laut"]:
		return "ocean"
	return "palace" if bg_id in ["gerbang_istana", "istana_cengkar"] else "none"

static func transition_dependencies() -> Array[String]:
	var encounter: Dictionary = Game.ENCOUNTERS.get(Game.pending_battle, Game.ENCOUNTERS["gerbang_istana"])
	var arena := _battle_background(encounter)
	var paths: Array[String] = []
	paths.append_array(AudioManager.track_dependencies(_battle_bgm(encounter), _battle_ambient(encounter)))
	if not USE_3D:
		paths.append(CharacterDB.get_background_path(arena))
	for member: Dictionary in _encounter_party(encounter):
		match _get_unit_style(member, false):
			"aji":
				_append_pose_paths(paths, AJI_DIR, ALLY_POSES["aji"])
				_append_pose_paths(paths, AJI_DIR, ["idle_battle", "idle_battle_hd", "idle_battle_hd_blink"])
			"sembada":
				_append_pose_paths(paths, SEM_DIR, ALLY_POSES["sembada"])
				_append_pose_paths(paths, ARUS_DIR, ["guard", "guard_blink"])
				if arena in SHORE_ARENAS:
					_append_pose_paths(paths, ARUS_DIR, SPEAR_POSES)
			"dora":
				_append_pose_paths(paths, DORA_DIR, ALLY_POSES["dora"])
				_append_pose_paths(paths, DORA_DIR, ["idle_battle", "idle_battle_hd", "idle_battle_hd_blink"])
	for enemy: Dictionary in encounter["enemies"]:
		var style := _get_unit_style(enemy, true)
		match style:
			"dewata_boss":
				_append_pose_paths(paths, DEWATA_DIR, ["s1", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s4_hd", "s4_hd_blink"])
				paths.append(String(SEMBURAN_ART["charge"]))
				paths.append(String(SEMBURAN_ART["roar"]))
			"dora_enemy":
				_append_pose_paths(paths, DORA_DIR, ALLY_POSES["dora"])
				_append_pose_paths(paths, DORA_DIR, ["idle_battle", "idle_battle_hd", "idle_battle_hd_blink", "idle_p2"])
				paths.append(DORA_PHASE_TWO_IDLE)
			"elite_guard":
				_append_pose_paths(paths, ELITE_DIR, ["idle", "ready", "ready_hd", "ready_hd_blink", "windup", "atk"])
			"enemy_sprite":
				var sprite := String(enemy["sprite"])
				paths.append(sprite)
				if sprite == GATE_GUARD_SPRITE:
					_append_pose_paths(paths, GATE_GUARD_DIR, ["idle_v2", "windup_v2", "thrust_v2", "recover_v2"])
			_:
				var role := String(enemy.get("bandit_role", ""))
				if BANDIT_DIRS.has(role):
					var poses := ["idle", "idle_hd", "idle_hd_blink", "windup", "atk"]
					if role == "leader":
						poses.append_array(["ready", "p2_idle", "p2_ready", "p2_windup", "p2_atk"])
					_append_pose_paths(paths, BANDIT_DIRS[role], poses)
	return paths

func _ready() -> void:
	Game.in_battle = true
	_vfx = BattleVFX.new()
	add_child(_battle_effect_pool)
	_vfx.bind_pool(_battle_effect_pool)
	_vfx.prewarm_async()
	theme = Game.make_theme()
	if Game.pending_battle == "":
		Game.pending_battle = "gerbang_istana"   # agar scene bisa dijalankan langsung (F6)
	enc = Game.ENCOUNTERS[Game.pending_battle]
	tutorial = enc.get("tutorial", false)
	tragic_duel = enc.get("tragic_duel", false)
	known = Game.known()
	_am = get_node_or_null("/root/AudioManager")
	if _am:
		_am.play_bgm(_battle_bgm(enc))
		_am.play_ambient(_battle_ambient(enc))
	for p: Dictionary in _encounter_party(enc):
		var base_hp: int = CH7_SEMBADA_HP if (tragic_duel and String(p["name"]) == "Sembada") else int(p["hp"])
		party.append({"name": p["name"], "title": p["title"], "hp": base_hp, "max": base_hp,
			"shield": 0, "aff": p["aff"], "acted": false})
	for e in enc["enemies"]:
		enemies.append({"name": e["name"], "hp": e["hp"], "max": e["hp"], "hits": e["hits"],
			"dmg": e["dmg"], "boss": e.get("boss", false), "sprite": e.get("sprite", ""),
			"dora_duel": e.get("dora_duel", false), "dewata_boss": e.get("dewata_boss", false),
			"elite_guard": e.get("elite_guard", false), "bandit_role": String(e.get("bandit_role", "")),
			"rallied": false, "last_stand": false, "wave": 1,
			"phase": 1, "phase2_hp": int(e.get("phase2_hp", 140 if bool(e.get("dewata_boss", false)) else 0)), "flying": false,
			"pending_phase2": false, "intent_skill": "", "intent_label": "", "skill_cycle": 0, "ult_casts": 0,
			"dora_p1_ult_done": false, "dora_p2_ult_done": false,
			"dora_p1_ult_pending": false, "dora_p2_ult_pending": false,
			"dora_p1_lethal_held": false, "dora_ult_charged": false,
			"i_hits": e["hits"], "i_dmg": e["dmg"]})
	_battle_enemy_total_max = 0
	for e in enemies:
		_battle_enemy_total_max += int(e["max"])
		if bool(e.get("dewata_boss", false)):
			_battle_enemy_total_max += int(e.get("phase2_hp", 140))
		elif String(e.get("bandit_role", "")) == "leader" and int(e.get("phase2_hp", 0)) > 0:
			_battle_enemy_total_max += int(e.get("phase2_hp", 160))
		elif bool(e.get("dora_duel", false)) and int(e.get("phase2_hp", 0)) > 0:
			_battle_enemy_total_max += int(e.get("phase2_hp", 380))
	if tragic_duel and Game.tinta < 2:
		Game.tinta = 2
	_pusaka_spawns = 0
	_pusaka_cast_count = 0
	_pusaka_last_cast_turn = -99
	_pusaka_last_offer_turn = -99
	_pusaka_2nd_spawned = false
	_pusaka_armed = false
	_tut_practice_hint = false
	_hint_word_this_turn = ""
	_hint_reason_this_turn = ""
	_pusaka_pity_turn = 4 if tragic_duel else randi_range(6, 9)
	_queue_battle_prewarm()
	_build_ui()
	if tutorial:
		_setup_tutorial_rack()
	else:
		_fill_rack()
	_roll_intents()
	if not tutorial:
		_maybe_spawn_pusaka(false)
	_refresh_all()
	_log("[b]%s[/b]" % enc["title"])
	if tutorial:
		_log("Ketuk sabda di papan kiri-bawah, atau susun ubin sendiri, lalu UCAPKAN.")
	else:
		_log("Susun ubin aksara menjadi sabda lalu tekan UCAPKAN. Gunakan tombol Petunjuk bila buntu.")
	if not SceneManager.is_transitioning():
		call_deferred("prepare_before_reveal", true)

func _queue_battle_prewarm() -> void:
	var paths: Array[String] = []
	for p in party:
		var pname: String = String(p["name"])
		if pname == "Aji Saka":
			for meta in AJI_CUTIN_META.values():
				paths.append(BATTLE_UI_DIR + String(meta["file"]))
			paths.append("res://assets/ui/keris.png")
			paths.append("res://assets/ui/wayang_fill.png")
			paths.append("res://assets/ui/wayang_line.png")
			for key in HANACARAKA_ART:
				paths.append(HANACARAKA_ART[key])
			_request_threaded_script(PATH_HANACARAKA)
		elif pname == "Sembada":
			paths.append(SEM_DIR + "spear.png")
			if _battle_background(enc) in SHORE_ARENAS or Aksara.word_ok("datasawala", known):
				_request_threaded_script(PATH_ARUS_BALIK)
				for key in ARUS_ART:
					paths.append(ARUS_DIR + key + ".png")
				for pkey in ["guard", "guard_blink", "brace", "rush", "leap", "pierce", "land"]:
					paths.append(ARUS_DIR + pkey + ".png")
		elif pname == "Dora":
			paths.append("res://assets/ui/keris.png")
	for e in enemies:
		if bool(e.get("elite_guard", false)):
			for pn in ["ready", "windup", "atk"]:
				paths.append(ELITE_DIR + pn + ".png")
		var brole: String = String(e.get("bandit_role", ""))
		if not brole.is_empty() and BANDIT_DIRS.has(brole):
			var bdir: String = BANDIT_DIRS[brole]
			var pnames := ["ready", "windup", "atk", "p2_idle_hd", "p2_idle_hd_blink", "p2_ready", "p2_windup", "p2_atk"] if brole == "leader" else ["windup", "atk"]
			for pn in pnames:
				if ResourceLoader.exists(bdir + pn + ".png"):
					paths.append(bdir + pn + ".png")
		if bool(e.get("dora_duel", false)):
			_request_threaded_script(PATH_PADHAJAYANYA)
			if tragic_duel:
				_request_threaded_script(PATH_MAGABATHANGA)
			for dp_path: String in [DORA_PHASE_TWO_IDLE, DORA_PHASE_TWO_IDLE.get_basename() + "_blink.png"]:
				if ResourceLoader.exists(dp_path):
					paths.append(dp_path)
		if bool(e.get("dewata_boss", false)):
			for frame in ["s2_hd", "s2_hd_blink", "s6_hd"]:
				paths.append(DEWATA_DIR + frame + ".png")
			paths.append(PRABU_REACTION)
			paths.append(SEMBURAN_ART["charge"])
			paths.append(SEMBURAN_ART["roar"])
			_request_threaded_script(PATH_SEMBURAN_MURKA)
	for path: String in paths:
		if not _threaded_reqs.has(path) and ResourceLoader.exists(path):
			if SceneManager.transition_resources.request(get_instance_id(), path, "Texture2D"):
				_threaded_reqs[path] = true

func prepare_before_reveal(standalone: bool = false) -> void:
	if not is_inside_tree() or _warmup_started:
		return
	_warmup_started = true
	var warm_layer := CanvasLayer.new()
	warm_layer.name = "BattleWarmup"
	warm_layer.layer = 99
	add_child(warm_layer)
	if standalone:
		var curtain := ColorRect.new()
		curtain.color = Color(0.04, 0.03, 0.025, 1.0)
		curtain.size = get_viewport_rect().size
		curtain.z_index = 4096
		curtain.mouse_filter = Control.MOUSE_FILTER_STOP
		warm_layer.add_child(curtain)

	while is_inside_tree() and (not _vfx.try_finalize_prewarm() or not _threaded_reqs.is_empty() or not _threaded_scripts.is_empty()):
		for p: String in _threaded_reqs.keys():
			if SceneManager.transition_resources.status(get_instance_id(), p) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				var texture := SceneManager.transition_resources.take(get_instance_id(), p) as Texture2D
				if texture != null:
					_prewarmed_tex[p] = texture
				_threaded_reqs.erase(p)
		for sp: String in _threaded_scripts.keys():
			if SceneManager.transition_resources.status(get_instance_id(), sp) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				var script := SceneManager.transition_resources.take(get_instance_id(), sp) as Script
				if script != null:
					_prewarmed_scripts[sp] = script
				_threaded_scripts.erase(sp)
		await get_tree().process_frame
	if not is_inside_tree():
		return
	var hana_script := _prewarmed_scripts.get(PATH_HANACARAKA) as Script
	if hana_script != null and _am != null:
		var voice_path: String = hana_script.call("resolve_voice_path", _am)
		var loader := SceneManager.transition_resources
		if not voice_path.is_empty() and loader.request(get_instance_id(), voice_path, "AudioStream"):
			while loader.status(get_instance_id(), voice_path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				await get_tree().process_frame
				if not is_inside_tree():
					return
			_prewarmed_voice = loader.take(get_instance_id(), voice_path) as AudioStream
	_battle_effect_pool.reserve(&"damage", FloatingDamageLabel, 8)
	_vfx.reserve_bursts(_battle_effect_pool)
	if DisplayServer.get_name() != "headless":
		var proof_host := Control.new()
		proof_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
		warm_layer.add_child(proof_host)
		_add_damage_warmup(proof_host)
		_vfx.warmup_shader_pools(stage)
		_warmup_skill_materials(proof_host)
		# A real rendered frame is required for Canvas pipelines. Remove the samples
		# while the opaque transition still covers them, including on battle retry.
		await RenderingServer.frame_post_draw
		if not is_inside_tree():
			return
		proof_host.hide()
		_vfx.finish_shader_warmup(stage)
		proof_host.queue_free()
		await get_tree().process_frame
		if not is_inside_tree():
			return
	warm_layer.hide()
	warm_layer.queue_free()
	_warmup_done = true

func is_ready_for_reveal() -> bool:
	return _warmup_done

func _add_damage_warmup(host: Control) -> void:
	for pixels: int in [24, 30, 38]:
		var sample := Label.new()
		sample.theme = theme
		sample.text = "-0123456789 Tertahan"
		sample.add_theme_font_size_override("font_size", pixels)
		sample.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.01))
		sample.add_theme_constant_override("outline_size", 7 if pixels == 38 else 6)
		host.add_child(sample)

func _warmup_skill_materials(host: Control) -> void:
	var cf := _get_cutin_font()
	cf.get_string_size("HANACARAKA // SABDA PUSAKA", HORIZONTAL_ALIGNMENT_CENTER, -1, 44)
	cf.get_string_size("HANACARAKA // SABDA PUSAKA", HORIZONTAL_ALIGNMENT_CENTER, -1, 34)
	for path: String in [PATH_HANACARAKA, PATH_ARUS_BALIK, PATH_PADHAJAYANYA, PATH_MAGABATHANGA, PATH_SEMBURAN_MURKA]:
		var skill := _prewarmed_scripts.get(path) as Script
		if skill == null or not skill.can_instantiate():
			continue
		if path == PATH_SEMBURAN_MURKA:
			skill.call("prewarm", host, cf, Game.aksara_font)
			continue
		var glyphs := PackedStringArray()
		match path:
			PATH_ARUS_BALIK:
				for word: String in Aksara.WORDS:
					if Aksara.WORDS[word]["k"] == "pusaka":
						glyphs.append_array(_syl_glyphs(Aksara.parse(word)))
			PATH_HANACARAKA:
				glyphs = _syl_glyphs(Aksara.parse("hanacaraka"))
			PATH_PADHAJAYANYA:
				glyphs = _syl_glyphs(Aksara.parse("padhajayanya"))
			PATH_MAGABATHANGA:
				glyphs = _syl_glyphs(Aksara.parse("magabathanga"))
		skill.call("prewarm", host, cf, Game.aksara_font, glyphs)

func _request_threaded_script(path: String) -> void:
	if _prewarmed_scripts.has(path) or _threaded_scripts.has(path):
		return
	if ResourceLoader.exists(path) and SceneManager.transition_resources.request(get_instance_id(), path, "Script"):
		_threaded_scripts[path] = true

func _load_script_fast(path: String) -> Script:
	if _prewarmed_scripts.has(path):
		return _prewarmed_scripts[path]
	_threaded_scripts.erase(path)
	var loaded := SceneManager.transition_resources.take(get_instance_id(), path) as Script
	if loaded == null:
		loaded = ResourceLoader.load(path) as Script
	if loaded != null:
		_prewarmed_scripts[path] = loaded
	return loaded

func _cleanup_battle_caches() -> void:
	SceneManager.transition_resources.abandon(get_instance_id())
	_threaded_reqs.clear()
	_threaded_scripts.clear()
	_prewarmed_tex.clear()
	_prewarmed_scripts.clear()
	_prewarmed_voice = null
	_ui_tex_cache.clear()
	_card_tex_cache.clear()
	_kind_icon_cache.clear()
	_tex_btn_style_cache.clear()

func _load_tex_fast(path: String) -> Texture2D:
	if _prewarmed_tex.has(path):
		return _prewarmed_tex[path]
	if _threaded_reqs.erase(path):
		var texture := SceneManager.transition_resources.take(get_instance_id(), path) as Texture2D
		if texture == null and ResourceLoader.exists(path):
			texture = load(path) as Texture2D
		if texture != null:
			_prewarmed_tex[path] = texture
		return texture
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


# ---------------------------------------------------------------- Membangun UI
static func _get_add_mat() -> CanvasItemMaterial:
	if _add_mat_cache == null:
		_add_mat_cache = CanvasItemMaterial.new()
		_add_mat_cache.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add_mat_cache

func _get_card_tex(syl: String) -> Texture2D:
	if _card_tex_cache.has(syl):
		return _card_tex_cache[syl]
	var card := "res://assets/kartu/%s.png" % syl
	var tex: Texture2D = load(card) if ResourceLoader.exists(card) else null
	_card_tex_cache[syl] = tex
	return tex

func _get_kind_icon(k: String) -> Texture2D:
	if _kind_icon_cache.has(k):
		return _kind_icon_cache[k]
	var kicon := "res://assets/ui/kitab/ic_%s.png" % k
	var tex: Texture2D = load(kicon) if ResourceLoader.exists(kicon) else null
	_kind_icon_cache[k] = tex
	return tex

func _bui(fname: String) -> Texture2D:
	if _ui_tex_cache.has(fname):
		return _ui_tex_cache[fname]
	var p := BATTLE_UI_DIR + fname
	var tex: Texture2D = _load_tex_fast(p)
	_ui_tex_cache[fname] = tex
	return tex

func _ensure_bar_styles() -> void:
	if _hp_bg_style != null:
		return
	_hp_bg_style = StyleBoxFlat.new()
	_hp_bg_style.bg_color = Color(0.11, 0.06, 0.03, 0.96)
	_hp_bg_style.border_color = Color(0.68, 0.50, 0.22, 0.85)
	_hp_bg_style.set_border_width_all(1)
	_hp_bg_style.set_corner_radius_all(5)

	_hp_ally_style = StyleBoxFlat.new()
	_hp_ally_style.bg_color = Color(0.32, 0.78, 0.26, 1.0)
	_hp_ally_style.set_corner_radius_all(4)

	_hp_enemy_style = StyleBoxFlat.new()
	_hp_enemy_style.bg_color = Color(0.84, 0.26, 0.20, 1.0)
	_hp_enemy_style.set_corner_radius_all(4)

	_def_fill_style = StyleBoxFlat.new()
	_def_fill_style.bg_color = Color(0.40, 0.76, 0.98, 0.96)
	_def_fill_style.set_corner_radius_all(2)

	_hint_border_style = StyleBoxFlat.new()
	_hint_border_style.bg_color = Color(1.0, 0.88, 0.36, 0.14)
	_hint_border_style.border_color = Color(1.0, 0.92, 0.44, 1.0)
	_hint_border_style.set_border_width_all(4)
	_hint_border_style.set_corner_radius_all(4)

func _style_tex_button(b: Button, tex_norm: Texture2D, tex_hov: Texture2D = null, pad_x := 8, pad_y := 4, tex_margin := 0) -> void:
	if _empty_focus == null:
		_empty_focus = StyleBoxEmpty.new()
	var n_id := tex_norm.get_instance_id() if tex_norm != null else 0
	var h_id := tex_hov.get_instance_id() if tex_hov != null else 0
	var key := "%d_%d_%d_%d_%d" % [n_id, h_id, pad_x, pad_y, tex_margin]
	var states: Dictionary
	if _tex_btn_style_cache.has(key):
		states = _tex_btn_style_cache[key]
	else:
		var sn := StyleBoxTexture.new()
		sn.texture = tex_norm
		if tex_margin > 0:
			sn.set_texture_margin_all(float(tex_margin))
		sn.content_margin_left = pad_x; sn.content_margin_right = pad_x
		sn.content_margin_top = pad_y; sn.content_margin_bottom = pad_y
		var sh := StyleBoxTexture.new()
		sh.texture = tex_hov if tex_hov != null else tex_norm
		sh.modulate_color = Color(1.14, 1.08, 0.98) if tex_hov == null else Color.WHITE
		if tex_margin > 0:
			sh.set_texture_margin_all(float(tex_margin))
		sh.content_margin_left = pad_x; sh.content_margin_right = pad_x
		sh.content_margin_top = pad_y; sh.content_margin_bottom = pad_y
		var sp := StyleBoxTexture.new()
		sp.texture = tex_norm
		sp.modulate_color = Color(0.88, 0.84, 0.78)
		if tex_margin > 0:
			sp.set_texture_margin_all(float(tex_margin))
		sp.content_margin_left = pad_x; sp.content_margin_right = pad_x
		sp.content_margin_top = pad_y; sp.content_margin_bottom = pad_y
		var sd := StyleBoxTexture.new()
		sd.texture = tex_norm
		sd.modulate_color = Color(0.55, 0.50, 0.45, 0.75)
		if tex_margin > 0:
			sd.set_texture_margin_all(float(tex_margin))
		sd.content_margin_left = pad_x; sd.content_margin_right = pad_x
		sd.content_margin_top = pad_y; sd.content_margin_bottom = pad_y
		states = {"normal": sn, "hover": sh, "pressed": sp, "disabled": sd}
		_tex_btn_style_cache[key] = states
	for st in states:
		b.add_theme_stylebox_override(st, states[st])
	b.add_theme_stylebox_override("focus", _empty_focus)
	b.focus_mode = Control.FOCUS_NONE

func _tex_rect(parent: Node, tex: Texture2D, pos: Vector2, sz: Vector2) -> TextureRect:
	var trect := TextureRect.new()
	trect.texture = tex
	trect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	trect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	trect.stretch_mode = TextureRect.STRETCH_SCALE
	trect.position = pos
	trect.size = sz
	trect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(trect)
	return trect

func _style_button(b: Button, bg: Color, border: Color, bw := 1) -> void:
	if _empty_focus == null:
		_empty_focus = StyleBoxEmpty.new()
	var key := "%x_%x_%d" % [bg.to_rgba32(), border.to_rgba32(), bw]
	var states: Dictionary
	if _btn_style_cache.has(key):
		states = _btn_style_cache[key]
	else:
		states = {}
		for st in ["normal", "hover", "pressed", "disabled"]:
			var s := StyleBoxFlat.new()
			s.bg_color = bg.lightened(0.12) if st == "hover" else bg
			if st == "disabled":
				s.bg_color = bg.darkened(0.4)
			s.border_color = border
			s.set_border_width_all(bw)
			s.set_corner_radius_all(0)
			s.set_content_margin_all(6)
			states[st] = s
		_btn_style_cache[key] = states
	for st in states:
		b.add_theme_stylebox_override(st, states[st])
	b.add_theme_stylebox_override("focus", _empty_focus)

func _label(text: String, fsize: int, col: Color, pos: Vector2, sz: Vector2) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = sz
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", col)
	add_child(l)
	return l

func _btn(text: String, pos: Vector2, sz: Vector2, cb: Callable, bg: Color, fsize := 17) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = sz
	b.add_theme_font_size_override("font_size", fsize)
	_style_button(b, bg, ACCENT, 2)
	b.pressed.connect(cb)
	add_child(b)
	return b

func _rect(parent: Node, pos: Vector2, sz: Vector2, col: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = sz
	r.color = col
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

func _build_ui() -> void:
	# ---- Panggung (bisa bergetar; bgt 1320x768 sudah buram penuh sehingga tidak perlu ColorRect overdraw di bawahnya)
	stage = Control.new()
	stage.size = Vector2(1280, 720)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	if USE_3D:
		_build_bg3d()
	else:
		_build_bg2d()

	var xs := [120.0, 290.0, 420.0]
	if party.size() == 1:
		xs = [200.0]
	for i in party.size():
		var has_sp: bool = (party[i]["name"] == "Aji Saka" and ResourceLoader.exists(AJI_DIR + "idle.png")) or (party[i]["name"] == "Sembada" and ResourceLoader.exists(SEM_DIR + "idle.png")) or (party[i]["name"] == "Dora" and ResourceLoader.exists(DORA_DIR + "idle.png"))
		var u := _make_unit(party[i], xs[i], 96.0, 400.0 * AJI_SCALE if has_sp else 130.0, PARTY_COLORS[i], false, i)
		party_units.append(u)
		_place(u, "P%d" % i)
	for i in enemies.size():
		var boss: bool = enemies[i]["boss"]
		var is_dewata: bool = bool(enemies[i].get("dewata_boss", false))
		var is_bandit: bool = not String(enemies[i].get("bandit_role", "")).is_empty()
		var has_esp: bool = is_dewata or is_bandit or bool(enemies[i].get("dora_duel", false)) or (not String(enemies[i].get("sprite", "")).is_empty() and ResourceLoader.exists(String(enemies[i].get("sprite", ""))))
		var w: float = 134.0 if is_dewata else (106.0 if is_bandit else (128.0 if (boss and has_esp) else (104.0 if has_esp else (150.0 if boss else 110.0))))
		var h: float = 148.0 if is_dewata else (400.0 * AJI_SCALE * (1.16 if (boss and not is_bandit and not bool(enemies[i].get("dora_duel", false))) else 1.0) if has_esp else (190.0 if boss else 140.0))
		var col := Color(0.42, 0.12, 0.4) if boss else Color(0.6, 0.22, 0.2)
		var u := _make_unit(enemies[i], _enemy_x(i, enemies.size()), w, h, col, true, i)
		enemy_units.append(u)
		var slots := {1: ["E1"], 2: ["E0", "E2"], 3: ["E0", "E1", "E2"]}
		_place(u, slots[mini(enemies.size(), 3)][i])
	_arena_vignette = UITheme.add_vignette(stage, 0.44, 350, Color(0.055, 0.030, 0.018))
	if _arena_bg_id in ["gerbang_istana", "istana_cengkar", "pulau_persinggahan", "pulau_majeti_senja", "majeti_duel"]:
		_arena_vignette.visible = false
		_stage_grade = ColorRect.new()
		_stage_grade.name = "StageGradeIstana" if _arena_bg_id == "istana_cengkar" else ("StageGradePesisir" if _arena_bg_id == "pulau_persinggahan" else ("StageGradeMajeti" if _arena_bg_id in ["pulau_majeti_senja", "majeti_duel"] else "StageGradeGerbang"))
		_stage_grade.size = Vector2(1280, 720)
		_stage_grade.color = Color.WHITE
		_stage_grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sg_mat := ShaderMaterial.new()
		sg_mat.shader = STAGE_GRADE_SHADER
		if _arena_bg_id == "istana_cengkar":
			_apply_stage_grade_cfg(sg_mat, {
				"exposure": 1.01, "contrast": 1.07, "highlight_roll": 0.32, "saturation": 1.06,
				"shadow_tint": Color(0.86, 0.90, 1.08), "mid_tint": Color(1.02, 0.98, 0.95),
				"high_tint": Color(1.06, 0.95, 0.82), "vignette_amt": 0.38, "vignette_col": Color(0.035, 0.022, 0.028),
			})
		elif _arena_bg_id == "pulau_persinggahan":
			_apply_stage_grade_cfg(sg_mat, {
				"exposure": 0.99, "contrast": 1.05, "highlight_roll": 0.42, "saturation": 1.06,
				"shadow_tint": Color(0.85, 0.93, 1.05), "mid_tint": Color(1.00, 1.00, 0.97),
				"high_tint": Color(1.04, 0.96, 0.86), "vignette_amt": 0.27, "vignette_col": Color(0.042, 0.036, 0.028),
			})
		elif _arena_bg_id == "majeti_duel":
			_apply_stage_grade_cfg(sg_mat, {
				"exposure": 1.01, "contrast": 1.05, "highlight_roll": 0.44, "saturation": 1.05,
				"shadow_tint": Color(0.84, 0.86, 1.08), "mid_tint": Color(1.01, 0.97, 0.94),
				"high_tint": Color(1.06, 0.92, 0.80), "vignette_amt": 0.31, "vignette_col": Color(0.034, 0.022, 0.032),
			})
		elif _arena_bg_id == "pulau_majeti_senja":
			_apply_stage_grade_cfg(sg_mat, {
				"exposure": 1.00, "contrast": 1.06, "highlight_roll": 0.30, "saturation": 1.07,
				"shadow_tint": Color(0.84, 0.84, 1.04), "mid_tint": Color(1.04, 0.96, 0.90),
				"high_tint": Color(1.10, 0.90, 0.72), "vignette_amt": 0.34, "vignette_col": Color(0.052, 0.024, 0.028),
			})
		_stage_grade.material = sg_mat
		add_child(_stage_grade)
		move_child(_stage_grade, stage.get_index() + 1)
	fx = Control.new()
	fx.size = Vector2(1280, 720)
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.z_index = 500
	stage.add_child(fx)

	# ---- HUD Atas Kiri: Giliran + Tombol Hapus Slot / Akhiri Giliran
	var plaque_turn := _tex_rect(self, _bui("plaque_turn.png"), Vector2(14, 10), Vector2(308, 46))
	turn_lbl = _label("", 17, Color(1.0, 0.95, 0.82), Vector2(48, 10), Vector2(256, 46))
	turn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	turn_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	turn_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.05, 0.02))
	turn_lbl.add_theme_constant_override("outline_size", 4)

	clear_btn = Button.new()
	clear_btn.text = "Hapus Slot"
	clear_btn.tooltip_text = "Kosongkan aksara di Rangkaian Sabda"
	clear_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	clear_btn.position = Vector2(20, 60)
	clear_btn.size = Vector2(144, 35)
	clear_btn.add_theme_font_size_override("font_size", 14)
	clear_btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.80))
	clear_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.90))
	clear_btn.add_theme_color_override("font_disabled_color", Color(0.72, 0.64, 0.52, 0.68))
	_style_tex_button(clear_btn, _bui("btn_pill_wood.png"), _bui("btn_pill_wood_hover.png"), 10, 2)
	clear_btn.pressed.connect(_on_clear)
	UITheme.attach_button_fx(clear_btn, 1.04, 0.96, Color(1.14, 1.09, 1.02), true)
	add_child(clear_btn)

	end_btn = Button.new()
	end_btn.text = "Akhiri Giliran"
	end_btn.tooltip_text = "Lewati giliran dan masuk ke fase musuh"
	end_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	end_btn.position = Vector2(168, 60)
	end_btn.size = Vector2(148, 35)
	end_btn.add_theme_font_size_override("font_size", 13)
	end_btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.80))
	end_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.90))
	end_btn.add_theme_color_override("font_disabled_color", Color(0.72, 0.64, 0.52, 0.68))
	_style_tex_button(end_btn, _bui("btn_pill_wood.png"), _bui("btn_pill_wood_hover.png"), 10, 2)
	end_btn.pressed.connect(_on_end_turn)
	UITheme.attach_button_fx(end_btn, 1.04, 0.96, Color(1.14, 1.09, 1.02), true)
	add_child(end_btn)

	if tutorial:
		end_btn.visible = false

	# ---- Papan Rangkaian Sabda (Atas Tengah — 5 Slot Perkamen Lega)
	var board_sabda := _tex_rect(self, _bui("board_sabda.png"), Vector2(352, 4), Vector2(576, 188))
	var sabda_hdr := _label("Rangkaian Sabda", 21, Color(1.0, 0.95, 0.80), Vector2(476, 14), Vector2(328, 36))
	sabda_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sabda_hdr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sabda_hdr.add_theme_color_override("font_outline_color", Color(0.12, 0.06, 0.02))
	sabda_hdr.add_theme_constant_override("outline_size", 4)

	slot_row = HBoxContainer.new()
	slot_row.position = Vector2(384, 57)
	slot_row.size = Vector2(512, 92)
	slot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slot_row.add_theme_constant_override("separation", 8)
	add_child(slot_row)
	_init_slot_pool()

	preview_lbl = _label("", 14, Color(0.98, 0.92, 0.76), Vector2(384, 154), Vector2(512, 24))
	preview_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	preview_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	preview_lbl.add_theme_constant_override("outline_size", 3)

	# ---- Plakat Petunjuk Tengah-Bawah (hanya tampil pada bab tutorial bila kartu panduan tidak aktif)
	banner_plaque = _tex_rect(self, _bui("plaque_banner.png"), Vector2(390, 396), Vector2(516, 90))
	banner_title_lbl = _label("LATIHAN SABDA", 14, Color(1.0, 0.92, 0.60), Vector2(534, 400), Vector2(228, 22))
	banner_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner_title_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.05, 0.02))
	banner_title_lbl.add_theme_constant_override("outline_size", 3)

	banner = _label("", 13, Color(1.0, 0.95, 0.84), Vector2(414, 424), Vector2(468, 52))
	banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	banner.add_theme_constant_override("outline_size", 3)
	banner_plaque.visible = tutorial
	banner_title_lbl.visible = tutorial
	banner.visible = tutorial

	# ---- Tombol Petunjuk Berbatas (aktif mulai Giliran 4 di tutorial & penuh di laga biasa; tab saran lama dinonaktifkan)
	suggest_row = HBoxContainer.new()
	suggest_row.position = Vector2(48, 491)
	suggest_row.size = Vector2(430, 38)
	suggest_row.add_theme_constant_override("separation", 6)
	suggest_row.visible = false
	add_child(suggest_row)
	_init_suggest_pool()

	_hint_btn = Button.new()
	_hint_btn.text = "Petunjuk · Gratis (1)"
	_hint_btn.position = Vector2(48, 487)
	_hint_btn.size = Vector2(238, 38)
	_hint_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_hint_btn.add_theme_font_size_override("font_size", 14)
	_hint_btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.74))
	_hint_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.99, 0.88))
	_hint_btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.92, 0.64))
	_hint_btn.add_theme_color_override("font_disabled_color", Color(0.68, 0.62, 0.54, 0.85))
	_hint_btn.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	_hint_btn.add_theme_constant_override("outline_size", 3)
	var hint_ic := _get_kind_icon("pusaka")
	if hint_ic != null:
		_hint_btn.icon = hint_ic
		_hint_btn.expand_icon = true
		_hint_btn.add_theme_constant_override("icon_max_width", 18)
		_hint_btn.add_theme_constant_override("h_separation", 8)
	_style_tex_button(_hint_btn, _bui("btn_pill_wood.png"), _bui("btn_pill_wood_hover.png"), 14, 4, 16)
	_hint_btn.pressed.connect(_on_hint_pressed)
	UITheme.attach_button_fx(_hint_btn, 1.04, 0.96, Color(1.12, 1.07, 1.01), false)
	_hint_btn.visible = (not tutorial) or (turn >= 4)
	add_child(_hint_btn)

	# ---- Baki Kayu Ukir Emas + 8 Kartu Aksara Utuh (di-pool 8 kartu permanen -> 0 node churn tiap klik!)
	var tray_cards := _tex_rect(self, _bui("tray_cards.png"), Vector2(24, 526), Vector2(1040, 182))
	rack_row = HBoxContainer.new()
	rack_row.position = Vector2(82, 548)
	rack_row.size = Vector2(924, 140)
	rack_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rack_row.add_theme_constant_override("separation", 12)
	add_child(rack_row)
	_init_rack_pool()

	# ---- Tombol Aksi Kanan-Bawah Orisinal: Ucapkan (Pedang) & Kocok Ulang (Tinta)
	cast_lbl = _label("Ucapkan", 14, Color(1.0, 0.93, 0.68), Vector2(1092, 474), Vector2(124, 22))
	cast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cast_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	cast_lbl.add_theme_constant_override("outline_size", 5)
	cast_btn = _tbtn("btn_cast.png", Vector2(1154, 554), Vector2(122, 122), _on_cast)
	cast_btn.tooltip_text = "Ucapkan Sabda yang tersusun di 5 slot atas"
	cast_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ink_btn = _tbtn("btn_reroll.png", Vector2(1208, 636), Vector2(108, 108), _on_reroll)
	ink_btn.tooltip_text = "Kocok Ulang 8 Ubin Aksara (1 Tinta)"
	ink_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ink_lbl = _label("", 15, Color(1.0, 0.92, 0.60), Vector2(1144, 692), Vector2(128, 22))
	ink_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ink_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	ink_lbl.add_theme_constant_override("outline_size", 5)
	if tutorial:
		ink_btn.disabled = true
		ink_btn.modulate = Color(1, 1, 1, 0.45)

	# Daftarkan HUD non-HP yang ikut meredup halus saat serangan/skill agar mata fokus penuh ke panggung & petarung
	_action_hud_nodes = [
		plaque_turn, turn_lbl, clear_btn, end_btn,
		board_sabda, sabda_hdr, slot_row, preview_lbl,
		suggest_row, _hint_btn, tray_cards, rack_row, cast_lbl, ink_lbl,
	]
	_action_hud_self_nodes = [cast_btn, ink_btn]

	# ---- Panel Log & Tombol Kotak Ukir Kanan-Atas (Log & Jeda)
	var log_bg := Panel.new()
	var ls := StyleBoxFlat.new()
	ls.bg_color = Color(0.14, 0.08, 0.04, 0.93)
	ls.border_color = Color(0.90, 0.68, 0.30, 0.95)
	ls.set_border_width_all(2)
	ls.set_corner_radius_all(10)
	log_bg.add_theme_stylebox_override("panel", ls)
	log_bg.position = Vector2(886, 82)
	log_bg.size = Vector2(376, 200)
	log_bg.z_index = 670
	add_child(log_bg)
	log_lbl = RichTextLabel.new()
	log_lbl.bbcode_enabled = true
	log_lbl.scroll_following = true
	log_lbl.position = Vector2(898, 90)
	log_lbl.size = Vector2(352, 184)
	log_lbl.z_index = 671
	log_lbl.add_theme_font_size_override("normal_font_size", 14)
	log_lbl.add_theme_font_size_override("bold_font_size", 14)
	add_child(log_lbl)
	log_nodes = [log_bg, log_lbl]
	for n in log_nodes:
		n.visible = false

	_guide_button = _make_top_square_btn("Panduan", "ic_book.png", Vector2(1032, 10), func(): _toggle_guide(), Vector2(86, 66))
	_guide_button.z_index = 680
	_log_button = _make_top_square_btn("Log", "ic_log.png", Vector2(1126, 10), func(): _toggle_log(), Vector2(66, 66))
	_log_button.z_index = 680
	pause_ov = ColorRect.new()
	pause_ov.color = Color(0, 0, 0, 0.64)
	pause_ov.size = Vector2(1280, 720)
	pause_ov.z_index = 700
	pause_ov.visible = false
	pause_ov.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_ov)
	var pl := _label("JEDA", 48, Color(1, 0.9, 0.7), Vector2(0, 300), Vector2(1280, 70))
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pl.reparent(pause_ov)
	_pause_button = _make_top_square_btn("Jeda", "ic_pause.png", Vector2(1200, 10), func(): _toggle_pause(), Vector2(66, 66))
	# Sejajarkan z_index 680 bersama Panduan & Log agar tidak menembus terang di atas overlay Panduan (z=690).
	_pause_button.z_index = 680
	_pause_button.process_mode = Node.PROCESS_MODE_ALWAYS
	if tutorial:
		_build_tutorial_coach()

func _make_top_square_btn(cap: String, ic_file: String, pos: Vector2, cb: Callable, btn_size := Vector2(66, 66)) -> Button:
	var b := Button.new()
	b.position = pos
	b.size = btn_size
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if cap == "Panduan":
		b.tooltip_text = "Panduan Skill, Mekanik & Peluang Hanacaraka"
	elif cap == "Log":
		b.tooltip_text = "Riwayat Pertarungan"
	else:
		b.tooltip_text = "Jeda Pertarungan"
	_style_tex_button(b, _bui("btn_top_square.png"), _bui("btn_top_square_hover.png"), 0, 0, 14)
	b.pressed.connect(cb)
	UITheme.attach_button_fx(b, 1.05, 0.95, Color(1.15, 1.09, 1.02), false)
	add_child(b)
	var ic_tex := _bui(ic_file)
	if ic_tex == null:
		var kpath := "res://assets/ui/kitab/" + ic_file
		if ResourceLoader.exists(kpath):
			ic_tex = load(kpath)
	# Samakan tinggi optik ikon agar sejajar rapi di atas label tiap tombol.
	var ic_dim := Vector2(24, 24)
	var ic_y := 11.0
	if ic_file == "ic_log.png":
		ic_dim = Vector2(18, 18)
		ic_y = 14.0
	elif ic_file == "ic_pause.png":
		ic_dim = Vector2(20, 20)
		ic_y = 13.0
	_tex_rect(b, ic_tex, Vector2((btn_size.x - ic_dim.x) * 0.5, ic_y), ic_dim)
	var l := Label.new()
	l.text = cap
	l.position = Vector2(6.0, 35.0)
	l.size = Vector2(btn_size.x - 12.0, 19.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color(1.0, 0.94, 0.72))
	l.add_theme_color_override("font_outline_color", Color(0.11, 0.06, 0.02))
	l.add_theme_constant_override("outline_size", 3)
	b.add_child(l)
	return b

# Formasi dibaca dari node Formasi/P0..P2 dan E0..E2 di battle.tscn (dengan penyelarasan ruang kartu status sisi kiri/kanan).
func _place(u: Dictionary, slot: String) -> void:
	var m := get_node_or_null("Formasi/" + slot) as Marker2D
	if m == null:
		return
	m.hide()
	var pos := m.position
	var sc := m.scale
	if slot == "P0" and party.size() == 1 and _arena_bg_id == "pulau_persinggahan":
		pos = Vector2(304.0, 456.0)
	elif slot == "P0" and party.size() == 1 and _arena_bg_id in ["pulau_majeti_senja", "majeti_duel"]:
		pos = Vector2(344.0, 458.0)
	elif slot == "E1" and enemies.size() == 1 and _arena_bg_id in ["pulau_majeti_senja", "majeti_duel"]:
		pos = Vector2(932.0, 458.0)
	elif slot == "E1" and enemies.size() == 1:
		pos = Vector2(990.0, 420.0)
	elif slot == "E0" and enemies.size() == 2:
		pos = Vector2(804.0, 414.0)
		sc = Vector2(0.98, 0.98)
	elif slot == "E2" and enemies.size() == 2:
		pos = Vector2(998.0, 404.0)
		sc = Vector2(0.98, 0.98)
	elif enemies.size() == 3:
		sc = Vector2.ONE
		if slot == "E0":
			pos = Vector2(634.0, 446.0)
		elif slot == "E1":
			pos = Vector2(760.0, 464.0)
		elif slot == "E2":
			pos = Vector2(880.0, 468.0)
	var r: Control = u["root"]
	r.position = Vector2(pos.x - float(u["w"]) / 2.0, pos.y - float(u["h"]))
	u["home"] = r.position
	u["visual"].scale = sc
	if String(u["style"]).begins_with("bandit_"):
		u["formation_scale"] = sc
	r.z_index = int(pos.y)

func _build_bg3d() -> void:
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.size = Vector2(1280, 430)
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(svc)
	stage.move_child(svc, 0)
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 430)
	svc.add_child(vp)

	cam3d = Camera3D.new()
	cam3d.position = Vector3(-2.0, 1.3, 6.0)
	cam3d.rotation_degrees = Vector3(-7, -9, 0)
	cam3d.fov = 45
	vp.add_child(cam3d)

	var flr := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	flr.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.07, 0.06, 0.07)
	fm.metallic = 0.6
	fm.roughness = 0.35
	flr.material_override = fm
	vp.add_child(flr)

	for i in 6:   # candi berundak
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(10 - i * 1.4, 0.7, 6 - i * 0.8)
		b.mesh = bm
		b.position = Vector3(4, 0.35 + i * 0.7, -14)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.05, 0.04, 0.05)
		b.material_override = m
		vp.add_child(b)

	var light := OmniLight3D.new()
	light.light_color = Color(0.9, 0.12, 0.1)
	light.light_energy = 6.0
	light.omni_range = 30.0
	light.position = Vector3(2, 4, -8)
	vp.add_child(light)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.02, 0.03)
	env.fog_enabled = true
	env.fog_light_color = Color(0.35, 0.04, 0.05)
	env.fog_density = 0.04
	env.glow_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)

func _cam_push(z: float, dur: float) -> void:
	if cam3d:
		create_tween().tween_property(cam3d, "position:z", z, dur).set_trans(Tween.TRANS_SINE)

func _enemy_x(i: int, n: int) -> float:
	var table := {1: [980.0], 2: [860.0, 1060.0], 3: [800.0, 950.0, 1100.0]}
	return table[n][i]

func _make_unit(d: Dictionary, x: float, w: float, h: float, col: Color, is_enemy: bool, idx: int) -> Dictionary:
	var root := Control.new()
	root.position = Vector2(x, GROUND_Y - h)
	root.size = Vector2(w, h)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(root)
	var sh := TextureRect.new()   # bayangan lembut di tanah
	sh.texture = _shadow_tex()
	sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sh.stretch_mode = TextureRect.STRETCH_SCALE
	sh.size = Vector2(w + 90.0, 26.0)
	sh.position = Vector2(-45.0, h - 15.0)
	sh.pivot_offset = sh.size * 0.5
	sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(sh)
	var sh_cast: TextureRect = null
	if _arena_bg_id == "gerbang_istana" or _arena_bg_id == "istana_cengkar" or _arena_bg_id == "pulau_persinggahan" or _arena_bg_id == "majeti_duel":
		sh_cast = TextureRect.new()
		sh_cast.texture = _shadow_tex()
		sh_cast.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sh_cast.stretch_mode = TextureRect.STRETCH_SCALE
		sh_cast.size = Vector2(w + 110.0, 20.0)
		if _arena_bg_id == "majeti_duel":
			sh_cast.position = Vector2(-72.0 if not is_enemy else -38.0, h - 11.0)
			sh_cast.modulate = Color(0.08, 0.04, 0.05, 0.38)
		else:
			sh_cast.position = Vector2(-62.0 if _arena_bg_id == "pulau_persinggahan" else (-70.0 if not is_enemy else -40.0), h - 11.0)
			sh_cast.modulate = Color(0.20, 0.13, 0.08, 0.30) if _arena_bg_id == "pulau_persinggahan" else Color(0.06, 0.04, 0.05, 0.42)
		sh_cast.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(sh_cast)

	var visual := Control.new()
	visual.size = Vector2(w, h)
	visual.pivot_offset = Vector2(w / 2.0, h)
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(visual)
	var body: Control
	var dim_nodes: Array = []
	var arms := {}
	var poses := {}
	var style := _get_unit_style(d, is_enemy)
	if style == "dewata_boss":
		body = _aji_part(visual, DEWATA_DIR + "s4.png", w, h, 1.04)
		body.modulate = Color.WHITE
		body.material = _get_unit_mat(is_enemy, false)
		dim_nodes.append(body)
		for k in range(1, 9):
			var spath := "%ss%d.png" % [DEWATA_DIR, k]
			if ResourceLoader.exists(spath):
				poses["s%d" % k] = load(spath)
		if ResourceLoader.exists(SEMBURAN_ART["charge"]):
			poses["ult_charge"] = load(SEMBURAN_ART["charge"])
		if ResourceLoader.exists(SEMBURAN_ART["roar"]):
			poses["ult_roar"] = load(SEMBURAN_ART["roar"])
		poses["idle"] = poses.get("s4", (body as TextureRect).texture)
		poses["hit"] = poses.get("s3", poses["idle"])
		body.pivot_offset = Vector2(body.size.x / 2.0, body.size.y)
	elif style == "aji" or style == "sembada" or style == "dora" or style == "dora_enemy":
		var dp := AJI_DIR if style == "aji" else (SEM_DIR if style == "sembada" else DORA_DIR)
		body = _aji_part(visual, dp + "idle.png", w, h)
		body.modulate = Color.WHITE
		if style == "dora_enemy":
			(body as TextureRect).flip_h = true
		body.material = _get_unit_mat(is_enemy, style == "dora_enemy")
		dim_nodes.append(body)
		var plist: Array = ALLY_POSES["dora" if style == "dora_enemy" else style]
		poses["idle"] = (body as TextureRect).texture
		for pn in plist:
			if pn == "idle":
				continue
			poses[pn] = load(dp + pn + ".png")
		if style == "aji" and ResourceLoader.exists(AJI_DIR + "idle_battle.png"):
			poses["idle"] = load(AJI_DIR + "idle_battle.png")
		elif style == "sembada":
			poses["hit"] = poses["charge"]
			if ResourceLoader.exists(ARUS_DIR + "guard.png"):
				poses["guard"] = load(ARUS_DIR + "guard.png")
				poses["idle"] = poses["guard"]
			if _arena_bg_id in SHORE_ARENAS:
				for key: String in SPEAR_POSES:
					poses[key] = load(ARUS_DIR + key + ".png")
				poses["hit"] = poses["brace"]
		elif style == "dora" or style == "dora_enemy":
			poses["heal"] = poses["atk2a"]
			if ResourceLoader.exists(DORA_DIR + "idle_battle.png"):
				poses["idle"] = load(DORA_DIR + "idle_battle.png")
			if style == "dora_enemy":
				var phase_two_idle := _load_tex_fast(DORA_PHASE_TWO_IDLE)
				if phase_two_idle == null:
					phase_two_idle = _load_tex_fast(DORA_DIR + "idle_p2.png")
				if phase_two_idle != null:
					poses["p2_idle"] = phase_two_idle
		body.pivot_offset = Vector2(body.size.x / 2.0, body.size.y)
	elif style == "elite_guard":
		body = _aji_part(visual, ELITE_DIR + "idle.png", w, h)
		body.modulate = Color.WHITE
		body.material = _get_unit_mat(is_enemy, false)
		dim_nodes.append(body)
		poses["idle"] = (body as TextureRect).texture
		for pn in ["ready", "windup", "atk"]:
			var ep := "%s%s.png" % [ELITE_DIR, pn]
			if ResourceLoader.exists(ep):
				poses[pn] = load(ep)
		if poses.has("ready"):
			poses["idle"] = poses["ready"]
		poses["hit"] = poses.get("ready", poses["idle"])
		body.pivot_offset = Vector2(body.size.x / 2.0, body.size.y)
	elif style.begins_with("bandit_"):
		var brole := String(d.get("bandit_role", "scout"))
		var bdir: String = BANDIT_DIRS[brole]
		body = _aji_part(visual, bdir + "idle.png", w, h, 1.0)
		body.modulate = Color.WHITE
		var b_mat := _get_unit_mat(is_enemy, false)
		_apply_bandit_unit_grade(b_mat, brole)
		body.material = b_mat
		dim_nodes.append(body)
		poses["idle"] = (body as TextureRect).texture
		var b_pnames := ["ready", "windup", "atk", "p2_idle", "p2_ready", "p2_windup", "p2_atk"] if brole == "leader" else ["windup", "atk"]
		for pn in b_pnames:
			var bp := "%s%s.png" % [bdir, pn]
			if ResourceLoader.exists(bp):
				poses[pn] = load(bp)
		poses["hit"] = poses.get("ready", poses.get("windup", poses["idle"]))
		body.pivot_offset = Vector2(body.size.x / 2.0, body.size.y)
	elif style == "enemy_sprite":
		var idle_path := String(d["sprite"])
		if idle_path == GATE_GUARD_SPRITE and ResourceLoader.exists(GATE_GUARD_DIR + "idle_v2.png"):
			idle_path = GATE_GUARD_DIR + "idle_v2.png"
		body = _aji_part(visual, idle_path, w, h, 1.18 if d["boss"] else 1.0)
		if idle_path != String(d["sprite"]):
			body.size *= 0.5
			body.position = Vector2((w - body.size.x) / 2.0, h - body.size.y)
		body.modulate = Color.WHITE
		body.material = _get_unit_mat(is_enemy, false)
		dim_nodes.append(body)
		body.pivot_offset = Vector2(body.size.x / 2.0, body.size.y)
		poses["idle"] = (body as TextureRect).texture
		if d["sprite"] == GATE_GUARD_SPRITE:
			for frame: String in ["windup", "thrust", "recover"]:
				var path := GATE_GUARD_DIR + frame + "_v2.png"
				if ResourceLoader.exists(path):
					poses[frame] = load(path)
	else:
		body = _rect(visual, Vector2.ZERO, Vector2(w, h), col)
		dim_nodes.append(body)
		_rect(visual, Vector2(0, h * 0.55), Vector2(w, h * 0.12), col.darkened(0.35))
		var eye_col := Color(1, 0.9, 0.4) if is_enemy else Color(1, 1, 1)
		for ex in [0.18, 0.58]:
			_rect(visual, Vector2(w * float(ex), h * 0.18), Vector2(w * 0.16, h * 0.07), eye_col)

	if poses.has("idle"):
		_prepare_idle_art(poses)
		(body as TextureRect).texture = poses["idle"]
	var use_live_idle := poses.has("idle") and body is TextureRect and body.material is ShaderMaterial
	var idle := root.create_tween().set_loops()
	var dur := randf_range(0.8, 1.2)
	if poses.is_empty() and style != "enemy_sprite":
		idle.tween_property(visual, "position:y", -4.0, dur).set_trans(Tween.TRANS_SINE)
		idle.tween_property(visual, "position:y", 0.0, dur).set_trans(Tween.TRANS_SINE)
	elif use_live_idle:
		# Gerak tubuh di shader menjaga pijakan. Tween hanya menghidupkan bayangan.
		idle.tween_property(sh, "scale", Vector2(1.018, 1.022), dur * 1.45).set_trans(Tween.TRANS_SINE)
		idle.tween_property(sh, "scale", Vector2(0.992, 0.994), dur * 1.45).set_trans(Tween.TRANS_SINE)
	else:   # napas halus + goyang tipis, satu gambar saja
		idle.tween_property(body, "scale", Vector2(1.0, 1.012), dur * 2.0).set_trans(Tween.TRANS_SINE)
		idle.parallel().tween_property(visual, "rotation", 0.006, dur * 2.0).set_trans(Tween.TRANS_SINE)
		idle.tween_property(body, "scale", Vector2(1.0, 0.998), dur * 2.0).set_trans(Tween.TRANS_SINE)
		idle.parallel().tween_property(visual, "rotation", -0.006, dur * 2.0).set_trans(Tween.TRANS_SINE)

	var marker := Label.new()
	marker.text = "▼"
	marker.position = Vector2(0, -34)
	marker.size = Vector2(w, 22)
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker.add_theme_color_override("font_color", GOLD)
	marker.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.01))
	marker.add_theme_constant_override("outline_size", 4)
	marker.add_theme_font_size_override("font_size", 18)
	marker.visible = false
	marker.z_index = 4
	root.add_child(marker)

	var shield := _rect(root, Vector2(w + 6, 8), Vector2(10, h - 16), Color(0.45, 0.75, 1.0, 0.0))
	shield.visible = false

	var btn := Button.new()
	btn.flat = true
	btn.position = Vector2.ZERO
	btn.size = Vector2(w, h)
	btn.focus_mode = Control.FOCUS_NONE
	root.add_child(btn)
	if is_enemy:
		btn.pressed.connect(func(): _on_enemy_clicked(idx))
	else:
		btn.pressed.connect(func(): _on_party_clicked(idx))

	var card := _build_unit_card(d, is_enemy, idx, enemies.size() if is_enemy else party.size())
	var u := {"root": root, "visual": visual, "body": body, "shadow": sh, "shadow_cast": sh_cast, "name": card["name"], "marker": marker,
		"bar": card["bar"], "defbar": card["defbar"], "hp_lbl": card["hp_lbl"], "shield_lbl": card["shield_lbl"],
		"info": card["info"], "pips": card["pips"], "pip_nodes": card["pip_nodes"],
		"card_bg": card["card_bg"], "card_root": card["card_root"],
		"hp_target": float(d["hp"]), "hp_tw": null, "def_target": 0.0, "def_tw": null,
		"shield": shield, "btn": btn, "idle": idle, "home": root.position,
		"w": w, "h": h, "dead": false, "arms": arms, "dim": dim_nodes, "poses": poses, "sprite": body, "style": style,
		"cur_pose": "idle", "_pose_seq": 0, "has_live_idle": use_live_idle, "blink_timer": null, "idle_motion_tw": null,
		"dewata_orbit_back": null, "dewata_orbit_front": null, "dewata_orbit_state": {}, "dewata_hover_tw": null,
		"dewata_giant_back": null, "dewata_giant_front": null, "marker_y": -34.0}
	if use_live_idle:
		_configure_unit_live_idle(u, is_enemy, idx, d)
	if poses.has("idle_blink"):
		_start_unit_blink(u)
	return u

func _build_unit_card(d: Dictionary, is_enemy: bool, idx: int, total_count: int) -> Dictionary:
	_ensure_bar_styles()
	var cw := 196.0
	var ch := 98.0
	var cx := 1076.0 if is_enemy else 8.0
	var cy := 286.0
	if total_count == 2:
		cy = 198.0 + float(idx) * 106.0
	elif total_count >= 3:
		cy = 148.0 + float(idx) * 100.0

	var card_root := Control.new()
	card_root.position = Vector2(cx, cy)
	card_root.size = Vector2(cw, ch)
	card_root.z_index = 25
	add_child(card_root)

	var bg_tex := _bui("unit_card_enemy.png" if is_enemy else "unit_card_ally.png")
	var card_bg := _tex_rect(card_root, bg_tex, Vector2.ZERO, Vector2(cw, ch))

	var lx := 14.0 if is_enemy else 34.0
	var inner_w := 148.0 if is_enemy else 150.0

	var nl := Label.new()
	nl.text = d["name"]
	nl.position = Vector2(lx, 10)
	nl.size = Vector2(inner_w, 24)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nl.clip_text = true
	var nlen := String(d["name"]).length()
	nl.add_theme_font_size_override("font_size", 11 if nlen >= 22 else (12 if nlen >= 16 else 15))
	nl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
	nl.add_theme_color_override("font_outline_color", Color(0.10, 0.05, 0.02))
	nl.add_theme_constant_override("outline_size", 3)
	nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_root.add_child(nl)

	_tex_rect(card_root, _bui("ic_heart.png"), Vector2(lx + 2.0, 37.0), Vector2(16, 16))
	var hp_lbl := Label.new()
	hp_lbl.text = "%d / %d" % [int(d["hp"]), int(d["max"])]
	hp_lbl.position = Vector2(lx + 23.0, 35.0)
	hp_lbl.size = Vector2(88, 20)
	hp_lbl.add_theme_font_size_override("font_size", 14)
	hp_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.86))
	hp_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	hp_lbl.add_theme_constant_override("outline_size", 4)
	hp_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_root.add_child(hp_lbl)

	var shield_lbl := Label.new()
	shield_lbl.text = ""
	shield_lbl.position = Vector2(lx + 100.0, 36.0)
	shield_lbl.size = Vector2(48, 18)
	shield_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	shield_lbl.add_theme_font_size_override("font_size", 12)
	shield_lbl.add_theme_color_override("font_color", Color(0.58, 0.88, 1.0))
	shield_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.08, 0.14))
	shield_lbl.add_theme_constant_override("outline_size", 3)
	shield_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_root.add_child(shield_lbl)

	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = d["max"]
	bar.value = d["hp"]
	bar.position = Vector2(lx + 2.0, 57.0)
	bar.size = Vector2(inner_w - 4.0, 11.0)
	bar.add_theme_stylebox_override("background", _hp_bg_style)
	bar.add_theme_stylebox_override("fill", _hp_enemy_style if is_enemy else _hp_ally_style)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_root.add_child(bar)

	var defbar := ProgressBar.new()
	defbar.show_percentage = false
	defbar.max_value = maxf(1.0, float(d["max"]) * 0.5)
	defbar.value = 0.0
	defbar.position = Vector2(lx + 3.0, 65.0)
	defbar.size = Vector2(inner_w - 6.0, 4.0)
	if _empty_focus == null:
		_empty_focus = StyleBoxEmpty.new()
	defbar.add_theme_stylebox_override("background", _empty_focus)
	defbar.add_theme_stylebox_override("fill", _def_fill_style)
	defbar.visible = not is_enemy
	defbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_root.add_child(defbar)

	_tex_rect(card_root, _bui("ic_bolt.png"), Vector2(lx + 3.0, 72.0), Vector2(13, 15))
	var info := Label.new()
	info.position = Vector2(lx + 20.0, 71.0)
	info.size = Vector2(82, 18)
	info.clip_text = true
	info.add_theme_font_size_override("font_size", 12)
	info.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
	info.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	info.add_theme_constant_override("outline_size", 4)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_root.add_child(info)

	var pips := HBoxContainer.new()
	pips.position = Vector2(lx + 100.0, 73.0)
	pips.size = Vector2(48, 14)
	pips.alignment = BoxContainer.ALIGNMENT_END
	pips.add_theme_constant_override("separation", 3)
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_root.add_child(pips)
	# Pre-alokasi 4 ikon berlian pip permanen -> 0 node create/destroy setiap kali HP atau giliran diperbarui
	var pip_nodes: Array[TextureRect] = []
	var ptex := _bui("ic_pip.png")
	for _p in 4:
		var pr := TextureRect.new()
		pr.texture = ptex
		pr.custom_minimum_size = Vector2(11, 11)
		pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pr.visible = false
		pips.add_child(pr)
		pip_nodes.append(pr)

	var card_btn := Button.new()
	card_btn.flat = true
	card_btn.position = Vector2.ZERO
	card_btn.size = Vector2(cw, ch)
	card_btn.focus_mode = Control.FOCUS_NONE
	card_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if is_enemy:
		card_btn.pressed.connect(func(): _on_enemy_clicked(idx))
	else:
		card_btn.pressed.connect(func(): _on_party_clicked(idx))
	card_root.add_child(card_btn)

	return {"card_root": card_root, "card_bg": card_bg, "name": nl, "hp_lbl": hp_lbl,
		"shield_lbl": shield_lbl, "bar": bar, "defbar": defbar, "info": info, "pips": pips, "pip_nodes": pip_nodes}

# ---------------------------------------------------------------- Pool Widget UI Permanen (Zero Node Churn)
func _create_pooled_card_btn(sz: Vector2, is_rack: bool) -> Dictionary:
	if _empty_focus == null:
		_empty_focus = StyleBoxEmpty.new()
	var b := Button.new()
	b.flat = true
	b.custom_minimum_size = sz
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("focus", _empty_focus)

	var trect := TextureRect.new()
	trect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	trect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	trect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(trect)
	trect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var cl := Label.new()
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_theme_font_size_override("font_size", 14 if is_rack else 11)
	cl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.76))
	cl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	cl.add_theme_constant_override("outline_size", 6)
	b.add_child(cl)
	cl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	cl.offset_top = -25 if is_rack else -18
	cl.offset_bottom = -4 if is_rack else -2

	var gl: Control = null
	var halo: TextureRect = null
	if is_rack:
		_ensure_bar_styles()
		gl = Control.new()
		gl.name = "glow"
		gl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gl.visible = false
		halo = TextureRect.new()
		halo.texture = _glow_tex()
		halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		halo.stretch_mode = TextureRect.STRETCH_SCALE
		halo.size = sz * Vector2(1.58, 1.36)
		halo.position = (sz - halo.size) / 2.0
		halo.modulate = Color(1.0, 0.94, 0.60, 0.95)
		halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		halo.material = _get_add_mat()
		gl.add_child(halo)
		var rim := Panel.new()
		rim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rim.add_theme_stylebox_override("panel", _hint_border_style)
		gl.add_child(rim)
		b.add_child(gl)

	return {"btn": b, "tex": trect, "lbl": cl, "glow": gl, "halo": halo, "rack_idx": -1}

func _init_slot_pool() -> void:
	var slot_tex := _bui("slot_empty.png")
	_slot_pool.clear()
	for k in MAX_WORD:
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(96, 92)
		_tex_rect(holder, slot_tex, Vector2.ZERO, Vector2(96, 92))
		var tile := _create_pooled_card_btn(Vector2(62, 82), false)
		var b: Button = tile["btn"]
		b.position = Vector2(17, 5)
		b.size = Vector2(62, 82)
		b.visible = false
		var slot_k := k
		b.pressed.connect(func() -> void:
			var ridx: int = int(_slot_pool[slot_k]["rack_idx"])
			if ridx >= 0:
				_on_tile(ridx)
		)
		UITheme.attach_button_fx(b, 1.08, 0.94, Color(1.12, 1.08, 1.02), false)
		holder.add_child(b)
		slot_row.add_child(holder)
		tile["holder"] = holder
		_slot_pool.append(tile)

func _init_rack_pool() -> void:
	_rack_pool.clear()
	var init_sz := Vector2(96, 138)
	for i in RACK_SIZE:
		var tile := _create_pooled_card_btn(init_sz, true)
		var b: Button = tile["btn"]
		b.visible = false
		var idx_i := i
		b.pressed.connect(func() -> void:
			if idx_i < rack.size():
				_on_tile(idx_i)
		)
		b.mouse_entered.connect(_tile_hover.bind(b, true))
		b.mouse_exited.connect(_tile_hover.bind(b, false))
		rack_row.add_child(b)
		_rack_pool.append(tile)

func _init_suggest_pool() -> void:
	_suggest_pool.clear()
	for i in 3:
		var b := Button.new()
		b.add_theme_font_size_override("font_size", 14)
		b.custom_minimum_size = Vector2(118, 38)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.visible = false
		var idx_i := i
		b.pressed.connect(func() -> void:
			var w: String = String(_suggest_pool[idx_i]["word"])
			if not w.is_empty():
				_play_sfx("card", 0.04)
				_select_word(w)
		)
		UITheme.attach_button_fx(b, 1.04, 0.96, Color(1.12, 1.07, 1.02), false)
		suggest_row.add_child(b)
		_suggest_pool.append({"btn": b, "word": "", "kind": ""})
	_suggest_empty_lbl = Label.new()
	_suggest_empty_lbl.text = "  Belum ada sabda — kocok ubin dengan Tinta"
	_suggest_empty_lbl.add_theme_font_size_override("font_size", 13)
	_suggest_empty_lbl.add_theme_color_override("font_color", Color(0.95, 0.84, 0.62))
	_suggest_empty_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	_suggest_empty_lbl.add_theme_constant_override("outline_size", 3)
	_suggest_empty_lbl.visible = false
	suggest_row.add_child(_suggest_empty_lbl)

func _make_tile(syl: String, sz: Vector2, gsize: int, hint := false, allow_hint_glow := false) -> Button:
	var b := Button.new()
	b.custom_minimum_size = sz
	var card_tex := _get_card_tex(syl)
	if card_tex != null:   # kartu aksara bergambar
		_style_button(b, Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0)
		b.tooltip_text = syl
		var card_tr := TextureRect.new()
		card_tr.texture = card_tex
		card_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		card_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		card_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(card_tr)
		card_tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var cl := Label.new()   # latin jelas di dasar kartu (tanpa mengubah desain kartu asli)
		cl.text = syl.capitalize()
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cl.add_theme_font_size_override("font_size", 14 if sz.y >= 110.0 else 11)
		cl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.76))
		cl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
		cl.add_theme_constant_override("outline_size", 6)
		b.add_child(cl)
		cl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		cl.offset_top = -25 if sz.y >= 110.0 else -18
		cl.offset_bottom = -4 if sz.y >= 110.0 else -2
		# Hanya buat overlay glow & tween berulang bila mode tutorial aktif (hindari 13+ tween tersembunyi di setiap pertarungan!)
		if hint or allow_hint_glow:
			_ensure_bar_styles()
			var gl := Control.new()   # bingkai emas menyala terang + aura hangat untuk petunjuk tutorial
			gl.name = "glow"
			gl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gl.visible = hint
			var halo := TextureRect.new()
			halo.texture = _glow_tex()
			halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			halo.stretch_mode = TextureRect.STRETCH_SCALE
			halo.size = sz * Vector2(1.58, 1.36)
			halo.position = (sz - halo.size) / 2.0
			halo.modulate = Color(1.0, 0.94, 0.60, 0.95)
			halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			halo.material = _get_add_mat()
			gl.add_child(halo)
			var rim := Panel.new()
			rim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rim.add_theme_stylebox_override("panel", _hint_border_style)
			gl.add_child(rim)
			b.add_child(gl)
			if hint:
				var pt := gl.create_tween().set_loops()
				pt.tween_property(gl, "modulate:a", 0.58, 0.60).set_trans(Tween.TRANS_SINE)
				pt.tween_property(gl, "modulate:a", 1.0, 0.60).set_trans(Tween.TRANS_SINE)
				gl.set_meta("pulse_tw", pt)
		return b
	if hint:
		_style_button(b, Color(0.9, 0.8, 0.5), Color(1.0, 0.85, 0.2), 4)
	else:
		_style_button(b, Color(0.82, 0.72, 0.52), Color(0.35, 0.25, 0.12), 2)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", -2)
	b.add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var g := Label.new()
	g.text = Aksara.glyph(syl)
	g.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.add_theme_font_override("font", Game.aksara_font)
	g.add_theme_font_size_override("font_size", gsize)
	g.add_theme_color_override("font_color", INK)
	vb.add_child(g)
	var l := Label.new()
	l.text = syl
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color(0.25, 0.16, 0.08))
	vb.add_child(l)
	return b

# ---------------------------------------------------------------- Refresh tampilan
func _clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

func _refresh_all() -> void:
	_fix_target()
	_update_all_units()
	_refresh_rack()
	_refresh_slots()
	_refresh_hud()
	_sync_tutorial_coach()

func _active_char_name() -> String:
	if active_char >= 0 and active_char < party.size():
		return String(party[active_char].get("name", ""))
	return ""

func _update_cast_ready_state() -> void:
	var w := _current_word()
	var valid := (not busy) and (not over) and Aksara.WORDS.has(w) and Aksara.word_usable_by(w, _active_char_name())
	var state_i := 1 if valid else 0
	if _last_cast_valid == state_i:
		return
	_last_cast_valid = state_i
	if cast_btn:
		cast_btn.modulate = Color(1.16, 1.10, 0.96, 1.0) if valid else Color(0.92, 0.90, 0.86, 0.92)
	if cast_lbl:
		cast_lbl.text = "Ucapkan!" if valid else "Ucapkan"
		cast_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.56) if valid else Color(1.0, 0.94, 0.76, 0.95))

func _refresh_hud() -> void:
	turn_lbl.text = "Giliran %d · %s" % [turn, phase]
	ink_lbl.text = "Tinta latihan" if _tut_free_reroll() else "Tinta %d" % Game.tinta
	if clear_btn:
		clear_btn.disabled = selected.is_empty() or busy or over
	if end_btn:
		if tutorial:
			end_btn.visible = turn >= 5
		end_btn.disabled = busy or over
	if ink_btn:
		var ink_locked := tutorial and (turn < 3 or turn == 4 or turn == 7)
		var has_ink := Game.tinta > 0 or _tut_free_reroll()
		ink_btn.disabled = ink_locked or busy or over or not has_ink
		ink_btn.modulate = Color(1, 1, 1, 0.45) if ink_locked or not has_ink else Color.WHITE
		if tutorial:
			ink_btn.tooltip_text = "Kocok dengan Tinta latihan" if _tut_free_reroll() else "Kocok ulang rak (1 Tinta)"
	_update_cast_ready_state()
	_refresh_hint_btn()
	var show_guide_banner := tutorial and not (_tut_layer != null and _tut_layer.visible and _tut_card != null and _tut_card.visible)
	if banner_plaque:
		banner_plaque.visible = show_guide_banner
	if banner_title_lbl:
		banner_title_lbl.visible = show_guide_banner
		banner_title_lbl.text = _banner_title()
	if banner:
		banner.visible = show_guide_banner
		banner.text = _banner_text()

func _fix_target() -> void:
	if enemies[target]["hp"] <= 0 and _first_alive_enemy() >= 0:
		target = _first_alive_enemy()

func _update_all_units() -> void:
	for i in enemies.size():
		_update_unit(enemy_units[i], enemies[i], true, i)
	for i in party.size():
		_update_unit(party_units[i], party[i], false, i)

func _update_unit(u: Dictionary, d: Dictionary, is_enemy: bool, idx: int) -> void:
	var bar: Range = u["bar"]
	var max_hp := float(d["max"])
	if absf(bar.max_value - max_hp) > 0.01:
		bar.max_value = max_hp
	var target_hp := float(d["hp"])
	if absf(target_hp - float(u.get("hp_target", -1.0))) > 0.01:
		u["hp_target"] = target_hp
		var old_hp_tw: Tween = u.get("hp_tw", null)
		if old_hp_tw != null and old_hp_tw.is_valid():
			old_hp_tw.kill()
		var hp_tw := create_tween()
		hp_tw.tween_property(bar, "value", target_hp, 0.25)
		u["hp_tw"] = hp_tw
	var alive: bool = d["hp"] > 0
	# On Majeti the last lethal hit starts the joint finale. The two
	# fighters only fall together, once the crossed blades separate.
	if tragic_duel and is_enemy and bool(d.get("dora_duel", false)) and not over:
		alive = true
	if u.has("hp_lbl"):
		var hp_str := "%d / %d" % [maxi(0, int(d["hp"])), int(d["max"])]
		if String(u.get("_hp_str", "")) != hp_str:
			u["_hp_str"] = hp_str
			u["hp_lbl"].text = hp_str
	var pip_count := 0
	var txt := ""
	var info_col := Color(1.0, 0.92, 0.72)
	var sh_str := ""
	if not alive:
		txt = "Tumbang"
		sh_str = ""
	elif is_enemy:
		var sk_lbl: String = String(d.get("intent_label", ""))
		var sk_id: String = String(d.get("intent_skill", ""))
		pip_count = mini(4, maxi(0, int(d["i_hits"])))
		if sk_id == "himpun":
			txt = sk_lbl if not sk_lbl.is_empty() else "Himpun · Celah!"
			pip_count = 0
			info_col = Color(1.0, 0.88, 0.40)
		elif not sk_lbl.is_empty():
			if int(d["i_hits"]) > 1:
				txt = "%s %d×%d" % [sk_lbl.split(" ")[0], int(d["i_hits"]), int(d["i_dmg"])]
			else:
				txt = "%s · %d" % [sk_lbl.split(" ")[0], int(d["i_dmg"])]
			if sk_id == "energi" or sk_id == "amuk":
				info_col = Color(1.0, 0.54, 0.40)
			elif bool(d.get("rallied", false)):
				info_col = Color(1.0, 0.78, 0.44)
		else:
			txt = ("Serang %d×%d" % [int(d["i_hits"]), int(d["i_dmg"])]) if int(d["i_hits"]) > 1 else ("Serang %d" % int(d["i_dmg"]))
		sh_str = "Fase II" if int(d.get("phase", 1)) == 2 else ""
	else:
		var sh_val := int(d.get("shield", 0))
		sh_str = "+%d" % sh_val if sh_val > 0 else ""
		txt = "Selesai" if d["acted"] else "Siap"
		pip_count = 0 if d["acted"] else mini(3, maxi(1, Game.tinta))
	if u.has("shield_lbl") and String(u.get("_sh_str", "<unset>")) != sh_str:
		u["_sh_str"] = sh_str
		u["shield_lbl"].text = sh_str
	var info_lbl: Label = u["info"]
	if String(u.get("_info_txt", "")) != txt:
		u["_info_txt"] = txt
		info_lbl.text = txt
	var fsz := 11 if txt.length() >= 12 else 12
	if int(u.get("_info_fsz", -1)) != fsz:
		u["_info_fsz"] = fsz
		info_lbl.add_theme_font_size_override("font_size", fsz)
	var iw := 126.0 if pip_count == 0 else (110.0 if pip_count == 1 else (98.0 if pip_count == 2 else 84.0))
	if absf(float(u.get("_info_w", -1.0)) - iw) > 0.1:
		u["_info_w"] = iw
		info_lbl.size.x = iw
	if not u.has("_info_col") or (u["_info_col"] as Color) != info_col:
		u["_info_col"] = info_col
		info_lbl.add_theme_color_override("font_color", info_col)
	if u.has("pip_nodes") and int(u.get("_pips_n", -1)) != pip_count:
		u["_pips_n"] = pip_count
		var pip_nodes: Array = u["pip_nodes"]
		for p_i in pip_nodes.size():
			(pip_nodes[p_i] as TextureRect).visible = p_i < pip_count

	var is_sel := false
	if is_enemy:
		is_sel = alive and idx == target
	else:
		is_sel = alive and idx == active_char and not d["acted"] and not over
	var sel_i := 1 if is_sel else 0
	if int(u.get("_sel_i", -1)) != sel_i:
		u["_sel_i"] = sel_i
		u["marker"].visible = is_sel
		if u.has("card_bg"):
			if is_enemy:
				u["card_bg"].texture = _bui("unit_card_enemy_sel.png" if is_sel else "unit_card_enemy.png")
			else:
				u["card_bg"].texture = _bui("unit_card_ally_sel.png" if is_sel else "unit_card_ally.png")
	_sync_unit_marker(u, d)
	if not is_enemy:
		var db: Range = u["defbar"]
		var db_max := maxf(1.0, float(d["max"]) * 0.5)
		if absf(db.max_value - db_max) > 0.01:
			db.max_value = db_max
		var target_def := float(d.get("shield", 0))
		var db_vis := alive and target_def > 0.0
		if db.visible != db_vis:
			db.visible = db_vis
		if absf(target_def - float(u.get("def_target", -1.0))) > 0.01:
			u["def_target"] = target_def
			var old_def_tw: Tween = u.get("def_tw", null)
			if old_def_tw != null and old_def_tw.is_valid():
				old_def_tw.kill()
			var def_tw := create_tween()
			def_tw.tween_property(db, "value", target_def, 0.25)
			u["def_tw"] = def_tw
		var dim_i := 1 if (alive and d["acted"]) else 0
		if int(u.get("_dim_i", -1)) != dim_i:
			u["_dim_i"] = dim_i
			var dim_col := Color(0.55, 0.55, 0.55) if dim_i == 1 else Color.WHITE
			for n in u["dim"]:
				n.self_modulate = dim_col
	if u.has("card_root"):
		var dead_i := 1 if not alive else 0
		if int(u.get("_dead_mod_i", -1)) != dead_i:
			u["_dead_mod_i"] = dead_i
			u["card_root"].modulate = Color(0.60, 0.56, 0.54, 0.72) if not alive else Color.WHITE
	if not alive and not u["dead"]:
		u["dead"] = true
		u["idle"].kill()
		_set_unit_idle_motion(u, false)
		_stop_dewata_flying_fx(u)
		_stop_dewata_giant_fx(u)
		var btm: Timer = u.get("blink_timer", null)
		if btm != null and is_instance_valid(btm):
			btm.stop()
			btm.queue_free()
		u["blink_timer"] = null
		if u["poses"].has("idle") and String(u.get("cur_pose", "idle")) == "idle" and u["sprite"] is TextureRect:
			(u["sprite"] as TextureRect).texture = u["poses"]["idle"]
		u["btn"].disabled = true
		u["marker"].visible = false
		var tw := create_tween().set_parallel(true)
		tw.tween_property(u["visual"], "rotation", 1.3 if is_enemy else -1.3, 0.4)
		tw.tween_property(u["visual"], "modulate:a", 0.35, 0.4)

func _tutorial_word() -> String:
	if not tutorial:
		return ""
	match turn:
		1: return "rana"
		2: return "cara"
		3: return "hana" if _tut_rerolled else ""
		4: return "caraka" if _hint_word_this_turn == "caraka" else ""
		7: return "hanacaraka"
	return ""

func _setup_tutorial_rack() -> void:
	match turn:
		1:
			# Giliran 1: Serang Dasar (RANA); tanpa 'ka' agar HANACARAKA tersimpan untuk klimaks
			rack = ["ha", "ca", "ra", "na", "ha", "ca", "ra", "na"]
		2:
			# Giliran 2: Lindung (CARA) menahan serangan ganda musuh
			rack = ["ca", "ra", "ha", "na", "ca", "ha", "ra", "na"]
		3:
			# Giliran 3 Awal: sengaja tanpa 'ha' agar pemain menekan Kocok Tinta untuk menyelamatkan rak buntu!
			_tut_rerolled = false
			rack = ["ca", "ra", "ca", "ra", "ka", "na", "ca", "ra"]
		4:
			# Giliran 4: Target musuh belakang + Latihan Tombol Petunjuk -> CARAKA (3 aksara, 1.5x)
			_tut_practice_hint = (Game.free_hints <= 0 and Game.lontar <= 0)
			if enemies.size() >= 2 and enemies[0]["hp"] > 0:
				target = 0
			rack = ["ca", "ra", "ka", "ha", "ca", "ra", "ka", "ha"]
		5, 6:
			# Giliran 5-6: Babak Taktik Mandiri! Banyak pilihan kata Serang/Lindung/Pulih (termasuk KARANA +35!), tanpa 'ha' agar HANACARAKA tetap untuk Giliran 7
			rack = ["ca", "ra", "ka", "na", "ka", "ra", "ca", "na"]
		7:
			# Giliran 7: Klimaks Sabda Pusaka HANACARAKA!
			rack = ["ha", "na", "ca", "ra", "ka", "ha", "ra", "na"]
		_:
			_fill_rack()

func _banner_title() -> String:
	if phase == "Fase Musuh":
		return "GILIRAN MUSUH"
	if tragic_duel:
		return "DUA KESETIAAN"
	if tutorial:
		return "LATIHAN SABDA (%d/7)" % mini(turn, 7) if turn <= 7 else "FASE SABDA"
	return "FASE SABDA"

func _banner_text() -> String:
	if tragic_duel:
		return "Sembada & Dora sama-sama sakti dan terikat sumpah kepada Aji Saka.\nSusun sabda aksara untuk menghadapi benturan dua kesetiaan."
	if not tutorial:
		return "Susun ubin aksara di rak bawah (atau tekan Petunjuk), lalu tekan Ucapkan.\nSerang = luka · Lindung = perisai · Pulih = sembuh"
	var w := _current_word()
	match turn:
		1:
			if w == "rana":
				return "Kata RANA siap! Tekan tombol pedang Ucapkan di kanan-bawah."
			return "Giliran 1 — Serang Dasar: ketuk ubin Ra lalu Na (RANA) ke Rangkaian Sabda."
		2:
			if w == "cara":
				return "Perisai siap! Tekan Ucapkan untuk merapal CARA sebelum serangan ganda musuh!"
			return "Giliran 2 — Lindung: ketuk ubin Ca lalu Ra (CARA) untuk memasang perisai."
		3:
			if not _tut_rerolled:
				return "Giliran 3 — Rak buntu (tak ada Ha)! Tekan tombol Tinta di kanan-bawah untuk mengacak ubin."
			if w == "hana":
				return "Pulih siap! Tekan Ucapkan untuk menyembuhkan luka dengan HANA."
			return "Bagus! Kartu Ha muncul — ketuk Ha lalu Na (HANA) untuk memulihkan HP."
		4:
			if enemies.size() >= 2 and enemies[1]["hp"] > 0 and target != 1:
				return "Giliran 4 — Ketuk Pengawal Istana di belakang (atau kartunya di kanan) untuk pindah target!"
			if w == "caraka":
				return "Kombo 3-aksara CARAKA siap! Tekan Ucapkan untuk melancarkan serangan 1,5×!"
			if _hint_word_this_turn == "caraka":
				return "Kartu Ca · Ra · Ka menyala! Susun kartunya atau ketuk Petunjuk · Caraka lagi."
			return "Giliran 4 — Tekan tombol Petunjuk di kiri-bawah untuk menyalakan kartu sabda terbaik!"
		5:
			return "Taktik Mandiri (5/7): Fokus kalahkan Pengawal Gerbang atau pulihkan HP (KARANA +35 / CARAKA 28)!"
		6:
			return "Taktik Mandiri (6/7): Awas tusukan ganda 2×7! Bertahan 1 giliran lagi menuju Sabda Pusaka!"
		7:
			if w == "hanacaraka":
				return "Sabda Pusaka HANACARAKA siap! Tekan Ucapkan untuk menyapu seluruh musuh!"
			return "Klimaks (7/7) — Gabungkan 5 aksara emas Ha → Na → Ca → Ra → Ka di rak bawah!"
	return "Bebas! Susun sabda apa saja atau gunakan Tinta untuk mengalahkan Pengawal Istana."

func _hint_indices() -> Array:
	if over:
		return []
	var w := _tutorial_word()
	if w == "" and tutorial and not _hint_word_this_turn.is_empty() and _possible_words().has(_hint_word_this_turn):
		w = _hint_word_this_turn
	if w == "":
		return []
	var out: Array = []
	for i in _indices_for(w):
		if not selected.has(i):
			out.append(i)
	return out

func _set_glow_state(g: Control, show_g: bool) -> void:
	if g == null:
		return
	g.visible = show_g
	var pt: Tween = g.get_meta("pulse_tw") if g.has_meta("pulse_tw") else null
	if show_g and (pt == null or not pt.is_valid()):
		g.modulate.a = 1.0
		pt = g.create_tween().set_loops()
		pt.tween_property(g, "modulate:a", 0.54, 0.62).set_trans(Tween.TRANS_SINE)
		pt.tween_property(g, "modulate:a", 1.0, 0.62).set_trans(Tween.TRANS_SINE)
		g.set_meta("pulse_tw", pt)
	elif not show_g and pt != null and pt.is_valid():
		pt.kill()
		g.remove_meta("pulse_tw")

func _rack_pusaka_indices() -> Array:
	if tutorial or over:
		return []
	# Di luar tutorial, kartu rak TIDAK otomatis bersinar — kilau hanya muncul setelah pemain menekan tombol Petunjuk!
	if not _hint_word_this_turn.is_empty() and _possible_words().has(_hint_word_this_turn):
		var hout: Array = []
		for idx in _indices_for(_hint_word_this_turn):
			if not selected.has(idx):
				hout.append(idx)
		return hout
	return []

func _refresh_rack() -> void:
	var hints := _hint_indices()
	var pusaka_hints := _rack_pusaka_indices()
	var rcount := rack.size()
	var cw := clampf(924.0 / maxf(1.0, float(rcount)) - 12.0, 74.0, 96.0)
	var ch := minf(138.0, cw * 1.44)
	var sz := Vector2(cw, ch)
	for i in _rack_pool.size():
		var tile: Dictionary = _rack_pool[i]
		var b: Button = tile["btn"]
		if i < rcount:
			var syl: String = String(rack[i])
			b.visible = true
			b.custom_minimum_size = sz
			b.pivot_offset = Vector2(cw * 0.5, ch)
			b.tooltip_text = syl
			b.modulate = Color(1, 1, 1, 0.30) if selected.has(i) else Color(1, 1, 1, 1)
			(tile["tex"] as TextureRect).texture = _get_card_tex(syl)
			(tile["lbl"] as Label).text = syl.capitalize()
			var halo: TextureRect = tile["halo"]
			if halo != null:
				halo.size = sz * Vector2(1.58, 1.36)
				halo.position = (sz - halo.size) * 0.5
			var show_tile_glow := (tutorial and hints.has(i)) or ((not tutorial) and pusaka_hints.has(i))
			_set_glow_state(tile["glow"], show_tile_glow)
		else:
			b.visible = false
			_set_glow_state(tile["glow"], false)
	_refresh_suggest()

func _refresh_slots() -> void:
	var sel_n := selected.size()
	for k in _slot_pool.size():
		var tile: Dictionary = _slot_pool[k]
		var b: Button = tile["btn"]
		if k < sel_n:
			var ridx: int = int(selected[k])
			var syl: String = String(rack[ridx])
			tile["rack_idx"] = ridx
			if String(tile.get("syl", "")) != syl:
				tile["syl"] = syl
				(tile["tex"] as TextureRect).texture = _get_card_tex(syl)
				(tile["lbl"] as Label).text = syl.capitalize()
				b.tooltip_text = syl
			if not b.visible:
				b.visible = true
		else:
			tile["rack_idx"] = -1
			if b.visible:
				b.visible = false
	var w := _current_word()
	if selected.is_empty():
		if not _hint_word_this_turn.is_empty() and _possible_words().has(_hint_word_this_turn):
			preview_lbl.text = "Petunjuk: %s — %s" % [_hint_word_this_turn.capitalize(), _hint_effect_text(_hint_word_this_turn)]
			if _last_preview_state != 4:
				_last_preview_state = 4
				preview_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.48))
		else:
			preview_lbl.text = "Pilih aksara untuk membentuk sabda (2–5 suku kata)."
			if _last_preview_state != 0:
				_last_preview_state = 0
				preview_lbl.add_theme_color_override("font_color", Color(0.98, 0.92, 0.76))
	elif Aksara.WORDS.has(w):
		if not Aksara.word_usable_by(w, _active_char_name()):
			var own := Aksara.pusaka_owner(w)
			preview_lbl.text = "“%s” — Sabda Pusaka eksklusif %s" % [String(w).capitalize(), own if not own.is_empty() else "tokoh lain"]
			if _last_preview_state != 5:
				_last_preview_state = 5
				preview_lbl.add_theme_color_override("font_color", Color(0.98, 0.64, 0.42))
		elif tutorial:
			preview_lbl.text = "%s — %s" % [String(w).capitalize(), _hint_effect_text(w)]
			if _last_preview_state != 1:
				_last_preview_state = 1
				preview_lbl.add_theme_color_override("font_color", Color(0.66, 0.96, 0.58))
		elif Aksara.is_secret(w) and not Game.discovered_secrets.has(w):
			preview_lbl.text = "“%s” — ★ Sabda Rahasia terdeteksi!" % String(w).capitalize()
			if _last_preview_state != 3:
				_last_preview_state = 3
				preview_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.44))
		elif not _hint_word_this_turn.is_empty() and w == _hint_word_this_turn:
			preview_lbl.text = "%s — %s" % [String(w).capitalize(), _hint_effect_text(w)]
			if _last_preview_state != 1:
				_last_preview_state = 1
				preview_lbl.add_theme_color_override("font_color", Color(0.66, 0.96, 0.58))
		else:
			preview_lbl.text = "“%s” — Sabda valid (siap dirapal)" % String(w).capitalize()
			if _last_preview_state != 1:
				_last_preview_state = 1
				preview_lbl.add_theme_color_override("font_color", Color(0.66, 0.96, 0.58))
	else:
		preview_lbl.text = "“%s” — belum dikenal sebagai sabda" % w
		if _last_preview_state != 2:
			_last_preview_state = 2
			preview_lbl.add_theme_color_override("font_color", Color(0.98, 0.58, 0.48))
	if _last_preview_state == -1:
		preview_lbl.add_theme_font_size_override("font_size", 14)
	if clear_btn:
		clear_btn.disabled = selected.is_empty() or busy or over
	_update_cast_ready_state()
	_refresh_rack_hint_only()
	_sync_tutorial_coach()
	if banner_title_lbl and banner_title_lbl.visible:
		banner_title_lbl.text = _banner_title()
	if banner and banner.visible:
		banner.text = _banner_text()

func _refresh_rack_hint_only() -> void:
	# perbarui bingkai petunjuk & peredupan ubin tanpa membangun ulang daftar sabda
	var hints := _hint_indices() if tutorial else []
	var pusaka_hints := _rack_pusaka_indices()
	var rcount := rack.size()
	for i in mini(rcount, _rack_pool.size()):
		var tile: Dictionary = _rack_pool[i]
		(tile["btn"] as Button).modulate = Color(1, 1, 1, 0.30) if selected.has(i) else Color(1, 1, 1, 1)
		if tutorial:
			_set_glow_state(tile["glow"], hints.has(i))
		else:
			_set_glow_state(tile["glow"], pusaka_hints.has(i))

func _hint_effect_text(w: String) -> String:
	if not Aksara.WORDS.has(w) or party.is_empty():
		return ""
	var ch: Dictionary = party[active_char]
	var k: String = String(Aksara.WORDS[w]["k"])
	var pwr := _power(ch, w)
	match k:
		"serang":
			var ti: int = target if (target >= 0 and target < enemies.size() and int(enemies[target]["hp"]) > 0) else _first_alive_enemy()
			var celah: bool = ti >= 0 and String(enemies[ti].get("intent_skill", "")) == "himpun"
			var dmg := int(round(float(pwr) * 1.35)) if celah else pwr
			return "Serang %d DMG" % dmg
		"lindung":
			return "Lindung +%d · Pantul %d" % [_shield_amount(ch, w), SHIELD_THORNS_DMG]
		"pulih":
			return "Pulih +%d HP" % pwr
		"pusaka":
			return "Pusaka %d DMG" % pwr
	return "%s %d" % [_kind_label(k, w), pwr]

func _unlocked_rack_words() -> Array:
	return _possible_words().filter(func(w): return Aksara.is_core(String(w)) or Game.discovered_secrets.has(String(w)))

func _hint_eff_serang_dmg(ch: Dictionary, w: String, target_himpun: bool) -> int:
	var p := _power(ch, w)
	return int(round(float(p) * 1.35)) if target_himpun else p

func _pick_best_heal_word(ch: Dictionary, pulih_list: Array, missing_hp: int) -> String:
	if pulih_list.is_empty():
		return ""
	# Pilih pulih paling efisien: hindari overheal besar bila kata pulih 2-aksara sudah cukup menutup luka
	if missing_hp < 26 and pulih_list.size() > 1:
		for i in range(pulih_list.size() - 1, -1, -1):
			var w: String = String(pulih_list[i])
			if _power(ch, w) >= missing_hp:
				return w
	return String(pulih_list[0])

func _pick_smart_hint() -> Dictionary:
	var words := _unlocked_rack_words()
	if words.is_empty():
		return {"word": "", "reason": ""}
	var ch: Dictionary = party[active_char]
	var ti: int = target if (target >= 0 and target < enemies.size() and int(enemies[target]["hp"]) > 0) else _first_alive_enemy()
	var target_e: Dictionary = enemies[ti] if ti >= 0 else {}
	var target_hp: int = int(target_e.get("hp", 0)) if ti >= 0 else 0
	var is_dewata_p1: bool = ti >= 0 and int(target_e.get("phase", 1)) == 1 and int(target_e.get("phase2_hp", 0)) > 0 and (bool(target_e.get("dewata_boss", false)) or String(target_e.get("bandit_role", "")) == "leader")
	var target_himpun: bool = ti >= 0 and String(target_e.get("intent_skill", "")) == "himpun"
	var alive_enemies: Array = []
	for e in enemies:
		if int(e["hp"]) > 0:
			alive_enemies.append(e)

	var incoming := _incoming_enemy_damage()
	var hp := int(ch["hp"])
	var max_hp := int(ch["max"])
	var cur_shield := int(ch.get("shield", 0))

	# Cari rekan hidup dengan rasio HP terendah (sasaran asli Sabda Pulih)
	var low_hp := hp
	var low_max := max_hp
	var low_ratio := float(hp) / maxf(1.0, float(max_hp))
	for c in party:
		if int(c["hp"]) > 0:
			var r := float(c["hp"]) / maxf(1.0, float(c["max"]))
			if r < low_ratio:
				low_ratio = r
				low_hp = int(c["hp"])
				low_max = int(c["max"])
	var low_missing := maxi(0, low_max - low_hp)

	# Kelompokkan kata valid yang benar-benar ada di rak bawah
	var pusaka_list: Array = []
	var serang_list: Array = []
	var pulih_list: Array = []
	var lindung_list: Array = []
	for w in words:
		var ws := String(w)
		match String(Aksara.WORDS[ws]["k"]):
			"pusaka": pusaka_list.append(ws)
			"serang": serang_list.append(ws)
			"pulih": pulih_list.append(ws)
			"lindung": lindung_list.append(ws)
	pusaka_list.sort_custom(func(a, b): return _power(ch, String(a)) > _power(ch, String(b)))
	serang_list.sort_custom(func(a, b): return _hint_eff_serang_dmg(ch, String(a), target_himpun) > _hint_eff_serang_dmg(ch, String(b), target_himpun))
	pulih_list.sort_custom(func(a, b): return _power(ch, String(a)) > _power(ch, String(b)))
	lindung_list.sort_custom(func(a, b): return _shield_amount(ch, String(a)) > _shield_amount(ch, String(b)))

	# 1. CEK EKSEKUSI (LETHAL) — Menang langsung giliran ini tanpa boros Pusaka/kartu besar!
	if not tragic_duel and alive_enemies.size() == 1 and not is_dewata_p1 and target_hp > 0:
		var cheapest_kill := ""
		var cheapest_dmg := 999999
		for w in serang_list:
			var d := _hint_eff_serang_dmg(ch, String(w), target_himpun)
			if d >= target_hp and d < cheapest_dmg:
				cheapest_dmg = d
				cheapest_kill = String(w)
		if not cheapest_kill.is_empty():
			return {"word": cheapest_kill, "reason": "Habisi musuh!"}
		if not pusaka_list.is_empty() and _power(ch, String(pusaka_list[0])) >= target_hp:
			return {"word": String(pusaka_list[0]), "reason": "Habisi dengan Pusaka!"}
	elif not tragic_duel and alive_enemies.size() >= 2 and not pusaka_list.is_empty():
		var p_dmg := _power(ch, String(pusaka_list[0]))
		var kills_all := true
		for e in alive_enemies:
			if int(e.get("phase", 1)) == 1 and int(e.get("phase2_hp", 0)) > 0 and (bool(e.get("dewata_boss", false)) or String(e.get("bandit_role", "")) == "leader"):
				kills_all = false
				break
			if p_dmg < int(e["hp"]):
				kills_all = false
				break
		if kills_all:
			return {"word": String(pusaka_list[0]), "reason": "Sapu seluruh musuh!"}

	# 2. PENYELAMATAN DARURAT (SURVIVAL FIRST) — Jika musuh berpotensi membunuh giliran ini!
	if incoming > 0 and hp + cur_shield <= incoming:
		# Khusus Dewata Fase I: menembus ke Fase II membatalkan serangan bos giliran ini!
		if is_dewata_p1 and alive_enemies.size() == 1:
			for i in range(serang_list.size() - 1, -1, -1):
				var sw: String = String(serang_list[i])
				if _hint_eff_serang_dmg(ch, sw, false) >= target_hp:
					return {"word": sw, "reason": "Tembus Fase II!"}
		if not pulih_list.is_empty():
			return {"word": _pick_best_heal_word(ch, pulih_list, low_missing), "reason": "Selamatkan nyawa!"}
		if not lindung_list.is_empty():
			var lw: String = String(lindung_list[0])
			var sh_gain := _shield_amount(ch, lw)
			if hp + cur_shield + sh_gain > incoming:
				return {"word": lw, "reason": "Tahan serangan maut!"}
			return {"word": lw, "reason": "Kurangi kerusakan!"}

	# 3. ANTI-BOROS HANACARAKA PADA DEWATA FASE I TIPIS — Simpan Pusaka untuk Fase II!
	var p1_thin: bool = is_dewata_p1 and target_hp <= 45 and not serang_list.is_empty()
	if p1_thin:
		var cheapest_p1 := ""
		var cheapest_p1_d := 999999
		for w in serang_list:
			var d := _hint_eff_serang_dmg(ch, String(w), false)
			if d >= target_hp and d < cheapest_p1_d:
				cheapest_p1_d = d
				cheapest_p1 = String(w)
		if not cheapest_p1.is_empty():
			return {"word": cheapest_p1, "reason": "Tembus ke Fase II!"}

	# 4. MOMEN HIMPUN MURKA (0 DMG giliran ini, Semburan 43 giliran depan, Celah +35%)
	if target_himpun:
		if (low_hp <= 62 or low_ratio <= 0.42) and not pulih_list.is_empty():
			return {"word": _pick_best_heal_word(ch, pulih_list, low_missing), "reason": "Pulih sebelum Semburan!"}
		if not pusaka_list.is_empty():
			return {"word": String(pusaka_list[0]), "reason": "Lepaskan Sabda Pusaka!"}
		if not serang_list.is_empty():
			return {"word": String(serang_list[0]), "reason": "Hukum Celah +35%!"}

	# 5. SABDA PUSAKA (HANACARAKA) DI MOMEN OPTIMAL (tidak hangus di Fase I tipis & aman selamat)
	if not pusaka_list.is_empty() and not p1_thin:
		return {"word": String(pusaka_list[0]), "reason": "Lepaskan Sabda Pusaka!"}

	# 6. PEMULIHAN EFISIEN (ANTI-OVERHEAL) & PERISAI SERANGAN BERAT
	var urgent_heal := (low_ratio <= 0.45) or (incoming > 0 and hp + cur_shield - incoming <= 32)
	if urgent_heal and not pulih_list.is_empty():
		var hw_heal := _pick_best_heal_word(ch, pulih_list, low_missing)
		var h_pwr := _power(ch, hw_heal)
		return {"word": hw_heal, "reason": "Pulihkan luka besar!" if h_pwr >= 28 else "Pulihkan HP!"}

	var best_atk_dmg := _hint_eff_serang_dmg(ch, String(serang_list[0]), target_himpun) if not serang_list.is_empty() else 0
	# Jika Karana (+35) penuh manfaat tanpa overheal & tidak ada serangan 3-aksara di rak
	if not pulih_list.is_empty() and low_missing >= 34 and _power(ch, String(pulih_list[0])) >= 28 and best_atk_dmg < 24:
		return {"word": String(pulih_list[0]), "reason": "Pulihkan luka besar!"}

	# Jika serangan musuh berat (>= 20) saat HP hampir penuh & ada perisai kuat (atau tak ada serangan kuat)
	if incoming >= 20 and not lindung_list.is_empty() and low_missing <= 12 and best_atk_dmg < 24:
		var sh_top := _shield_amount(ch, String(lindung_list[0]))
		if sh_top >= 14 or serang_list.is_empty():
			return {"word": String(lindung_list[0]), "reason": "Tahan serangan berat!"}

	# 7. SERANGAN TERBAIK / OPSI TERBAIK YANG TERSEDIA DI RAK
	if not serang_list.is_empty():
		var best_s := String(serang_list[0])
		var n_syl := Aksara.parse(best_s).size()
		var s_reason := "Hukum Celah +35%!" if target_himpun else ("Serangan terkuat!" if n_syl >= 3 else "Serang sasaran!")
		return {"word": best_s, "reason": s_reason}
	if not pulih_list.is_empty() and low_missing >= 10:
		return {"word": _pick_best_heal_word(ch, pulih_list, low_missing), "reason": "Pulihkan HP!"}
	if not lindung_list.is_empty():
		return {"word": String(lindung_list[0]), "reason": "Pasang perisai!"}
	words.sort_custom(func(a, b): return _power(ch, String(a)) > _power(ch, String(b)))
	return {"word": String(words[0]), "reason": "Sabda terbaik!"}

func _pick_smart_hint_word() -> String:
	return String(_pick_smart_hint().get("word", ""))

func _refresh_hint_btn() -> void:
	if _hint_btn == null:
		return
	var show_hint_btn := (not tutorial) or (turn >= 4)
	_hint_btn.visible = show_hint_btn
	if not show_hint_btn:
		return
	if tutorial and turn != 4:
		_tut_practice_hint = false
	if not _hint_word_this_turn.is_empty() and not _possible_words().has(_hint_word_this_turn):
		_hint_word_this_turn = ""
		_hint_reason_this_turn = ""
	var avail := _unlocked_rack_words()
	if not _hint_word_this_turn.is_empty():
		_hint_btn.text = "Petunjuk · %s" % _hint_word_this_turn.capitalize()
		_hint_btn.disabled = busy or over
		_hint_btn.modulate = Color(1.08, 1.02, 0.88) if not _hint_btn.disabled else Color(0.68, 0.64, 0.58, 0.72)
		var r_note := (" (%s)" % _hint_reason_this_turn) if not _hint_reason_this_turn.is_empty() else ""
		_hint_btn.tooltip_text = "Petunjuk giliran ini: %s%s. Ketuk kartu yang menyala, atau ketuk tombol ini lagi untuk menyusun otomatis (gratis)." % [_hint_word_this_turn.capitalize(), r_note]
	elif Game.free_hints > 0:
		_hint_btn.text = "Petunjuk · Gratis (%d)" % Game.free_hints
		_hint_btn.disabled = busy or over or avail.is_empty()
		_hint_btn.modulate = Color.WHITE if not _hint_btn.disabled else Color(0.68, 0.64, 0.58, 0.72)
		_hint_btn.tooltip_text = "Analisis kondisi laga & nyalakan kartu sabda terbaik di rak. Hanya 1× gratis, selebihnya memakai 1 Lontar (Lontar: %d)." % Game.lontar
	elif Game.lontar > 0:
		_hint_btn.text = "Petunjuk · %d Lontar" % Game.lontar
		_hint_btn.disabled = busy or over or avail.is_empty()
		_hint_btn.modulate = Color.WHITE if not _hint_btn.disabled else Color(0.68, 0.64, 0.58, 0.72)
		_hint_btn.tooltip_text = "Pakai 1 Lontar untuk menganalisis laga & menyalakan kartu sabda terbaik di rak (tersisa %d Lontar)." % Game.lontar
	elif _tut_practice_hint and tutorial and turn == 4:
		_hint_btn.text = "Petunjuk · Latihan"
		_hint_btn.disabled = busy or over or avail.is_empty()
		_hint_btn.modulate = Color.WHITE if not _hint_btn.disabled else Color(0.68, 0.64, 0.58, 0.72)
		_hint_btn.tooltip_text = "Latihan menyalakan kartu sabda di Giliran 4 tutorial (jatah 1× petunjuk gratis sudah terpakai sebelumnya)."
	else:
		_hint_btn.text = "Petunjuk · Habis"
		_hint_btn.disabled = true
		_hint_btn.modulate = Color(0.62, 0.58, 0.54, 0.68)
		_hint_btn.tooltip_text = "Petunjuk gratis sudah terpakai & Lontar habis. Temukan Sabda Rahasia untuk memperoleh +1 Lontar!"

func _on_hint_pressed() -> void:
	if (tutorial and turn < 4) or busy or over:
		return
	if not _hint_word_this_turn.is_empty() and _possible_words().has(_hint_word_this_turn):
		_play_sfx("card", 0.04)
		_select_word(_hint_word_this_turn)
		_refresh_hint_btn()
		return
	var practice_mode := _tut_practice_hint and tutorial and turn == 4 and Game.free_hints <= 0 and Game.lontar <= 0
	if Game.free_hints <= 0 and Game.lontar <= 0 and not practice_mode:
		_log("[color=#c97a5a]Petunjuk habis. Temukan Sabda Rahasia untuk memperoleh +1 Lontar.[/color]")
		_refresh_hint_btn()
		return
	var hw := ""
	var reason := ""
	if tutorial and turn == 4 and _possible_words().has("caraka"):
		hw = "caraka"
		reason = "Kombo 3 aksara terkuat!"
	else:
		var pick := _pick_smart_hint()
		hw = String(pick.get("word", ""))
		reason = String(pick.get("reason", ""))
	if hw.is_empty():
		_log("[color=#c97a5a]Belum ada sabda di rak — kocok ulang ubin dengan Tinta.[/color]")
		_refresh_hint_btn()
		return
	var cost_txt := "latihan"
	if not practice_mode:
		if Game.free_hints > 0:
			Game.free_hints = maxi(0, Game.free_hints - 1)
			cost_txt = "gratis"
		else:
			Game.lontar = maxi(0, Game.lontar - 1)
			cost_txt = "1 Lontar"
	_tut_practice_hint = false
	_hint_word_this_turn = hw
	_hint_reason_this_turn = reason
	_play_sfx("card", 0.04)
	selected.clear()
	_refresh_hint_btn()
	_refresh_rack()
	_refresh_slots()
	var log_reason := (" — %s" % reason) if not reason.is_empty() else " menyala di rak!"
	_log("[color=#ffd866]Petunjuk (%s):[/color] Kartu [b]%s[/b] menyala%s" % [cost_txt, hw.capitalize(), log_reason])

func _refresh_suggest() -> void:
	if suggest_row != null:
		suggest_row.visible = false
	for item in _suggest_pool:
		item["word"] = ""
		(item["btn"] as Button).visible = false
	if _suggest_empty_lbl != null:
		_suggest_empty_lbl.visible = false
	_refresh_hint_btn()

func _log(s: String) -> void:
	log_lbl.append_text(s + "\n")

# ---------------------------------------------------------------- Aturan aksara
func _current_word() -> String:
	var s := ""
	for i in selected:
		s += rack[i]
	return s

func _shield_amount(ch: Dictionary, w: String) -> int:
	return int(round(Aksara.base_shield(w) * float(ch["aff"]["lindung"])))

func _power(ch: Dictionary, w: String) -> int:
	if tragic_duel and CH7_BUFFED_WORDS.has(w):
		return int(CH7_BUFFED_WORDS[w])
	var info = Aksara.WORDS[w]
	var kind: String = info["k"]
	var key := "serang" if kind == "pusaka" else kind
	var base: float = Aksara.base_power(w)
	return int(round(base * float(ch["aff"][key])))

func _possible_words(for_char: String = "") -> Array:
	var counts := {}
	for s in rack:
		counts[s] = counts.get(s, 0) + 1
	var cname := for_char if not for_char.is_empty() else _active_char_name()
	var out: Array = []
	for w in Aksara.WORDS.keys():
		var ws := String(w)
		if not Aksara.word_usable_by(ws, cname):
			continue
		var need: Dictionary = Aksara.word_needs(ws)
		var ok := true
		for k in need.keys():
			if counts.get(k, 0) < need[k]:
				ok = false
				break
		if ok:
			out.append(ws)
	return out

func _indices_for(w: String) -> Array:
	var out: Array = []
	for s in Aksara.parse(w):
		for i in rack.size():
			if rack[i] == s and not out.has(i):
				out.append(i)
				break
	return out

func _select_word(w: String) -> void:
	if busy or over:
		return
	selected = _indices_for(w)
	_refresh_slots()

func _inject(w: String) -> void:
	var syls: Array = Aksara.parse(w)
	var slots := range(rack.size())
	slots.shuffle()
	for i in syls.size():
		rack[slots[i]] = syls[i]

func _rack_has_pusaka() -> bool:
	var active_name := _active_char_name()
	var rack_all := _possible_words()
	for w in rack_all:
		var ws := String(w)
		if String(Aksara.WORDS[ws]["k"]) == "pusaka" and (Aksara.is_core(ws) or Game.discovered_secrets.has(ws)) and Aksara.word_usable_by(ws, active_name):
			return true
	return false

func _core_active_syllables() -> Array:
	var seen := {}
	var out: Array = []
	for k in Aksara.CORE_WORDS:
		if String(Aksara.WORDS[k]["k"]) == "pusaka" or not Aksara.word_ok(k, known):
			continue
		for s in Aksara.parse(k):
			var ss := String(s)
			if not seen.has(ss):
				seen[ss] = true
				out.append(ss)
	return out if not out.is_empty() else known.duplicate()

func _seal_pusaka_in_rack() -> void:
	var core_syls := _core_active_syllables()
	var dropped_syls: Array[String] = []
	for _attempt in 6:
		var formed_pusaka := ""
		for w in _possible_words():
			if String(Aksara.WORDS[w]["k"]) == "pusaka":
				formed_pusaka = String(w)
				break
		if formed_pusaka.is_empty():
			break
		var drop_syl := ""
		if formed_pusaka == "hanacaraka":
			drop_syl = "ha" if randf() < 0.5 else "ka"
		elif formed_pusaka == "datasawala":
			drop_syl = "wa" if randf() < 0.5 else "la"
		else:
			var p_syls: Array = Aksara.parse(formed_pusaka)
			drop_syl = String(p_syls[p_syls.size() - 1]) if not p_syls.is_empty() else "ka"
		if not dropped_syls.has(drop_syl):
			dropped_syls.append(drop_syl)
		var repl_pool: Array = core_syls.filter(func(s): return String(s) != drop_syl)
		if repl_pool.is_empty():
			repl_pool = known.filter(func(s): return String(s) != drop_syl)
		if repl_pool.is_empty():
			break
		for i in rack.size():
			if String(rack[i]) == drop_syl:
				rack[i] = repl_pool.pick_random()
	var rem_core: Array = _possible_words().filter(func(w): return Aksara.is_core(String(w)) and String(Aksara.WORDS[w]["k"]) != "pusaka")
	if rem_core.is_empty() or (not tutorial and not rem_core.any(func(w): return String(Aksara.WORDS[w]["k"]) == "serang")):
		var safe_atk: Array = Aksara.CORE_WORDS.filter(func(k):
			if String(Aksara.WORDS[k]["k"]) != "serang" or Aksara.parse(k).size() > 4 or not Aksara.word_ok(k, known):
				return false
			for ds in dropped_syls:
				if Aksara.parse(k).has(ds):
					return false
			return true
		)
		if not safe_atk.is_empty():
			_inject(safe_atk.pick_random())
		elif rem_core.is_empty():
			var safe_keys: Array = Aksara.CORE_WORDS.filter(func(k): return String(Aksara.WORDS[k]["k"]) != "pusaka" and Aksara.parse(k).size() <= 4 and Aksara.word_ok(k, known))
			if not safe_keys.is_empty():
				_inject(safe_keys.pick_random())

func _core_words_pool(kind_filter: String = "") -> Array:
	var out: Array = []
	for k in Aksara.CORE_WORDS:
		var ks := String(k)
		var wk := String(Aksara.WORDS[ks]["k"])
		if wk == "pusaka" or Aksara.parse(ks).size() > 4 or not Aksara.word_ok(ks, known):
			continue
		if not kind_filter.is_empty() and wk != kind_filter:
			continue
		out.append(ks)
	return out

func _build_hand_syllable_pool() -> Array:
	var all_core := _core_active_syllables()
	if all_core.size() <= 8:
		return all_core
	# Pertahankan kepadatan ~7 suku kata aktif per pengisian rak seperti Tahap 2
	# agar jumlah Sabda Utama di Tahap 3–4 tetap seimbang (~3 kata per rak) & tidak terpencar.
	var picked: Array = []
	var seen := {}
	for s in rack:
		var ss := String(s)
		if all_core.has(ss) and not seen.has(ss):
			seen[ss] = true
			picked.append(ss)
	var mix: Array = []
	var atk_pool := _core_words_pool("serang")
	if not atk_pool.is_empty():
		mix.append(atk_pool.pick_random())
	var sup_pool: Array = _core_words_pool("lindung") + _core_words_pool("pulih")
	if not sup_pool.is_empty():
		mix.append(sup_pool.pick_random())
	var extra_pool := _core_words_pool()
	extra_pool.shuffle()
	for ew in extra_pool:
		if not mix.has(ew):
			mix.append(ew)
	for w in mix:
		if picked.size() >= 5:
			break
		for s in Aksara.parse(String(w)):
			var ss := String(s)
			if not seen.has(ss):
				seen[ss] = true
				picked.append(ss)
				if picked.size() >= 6:
					break
	return picked if not picked.is_empty() else all_core

func _inject_preserving(w: String, protected: Dictionary = {}) -> void:
	var syls: Array = Aksara.parse(w).duplicate()
	var used_here := {}
	for s_idx in range(syls.size() - 1, -1, -1):
		var s := String(syls[s_idx])
		for ri in rack.size():
			if not used_here.has(ri) and String(rack[ri]) == s:
				used_here[ri] = true
				protected[ri] = true
				syls.remove_at(s_idx)
				break
	if syls.is_empty():
		return
	var free_slots: Array = []
	for ri in rack.size():
		if not protected.has(ri) and not used_here.has(ri):
			free_slots.append(ri)
	if free_slots.size() < syls.size():
		free_slots = range(rack.size())
	free_slots.shuffle()
	for i in syls.size():
		var slot: int = int(free_slots[i])
		rack[slot] = syls[i]
		protected[slot] = true

func _fill_rack(allow_pusaka := false) -> void:
	if _pusaka_armed and not _rack_has_pusaka():
		_pusaka_armed = false
	var core_syls := _core_active_syllables()
	var secret_only_syls: Array = known.filter(func(s): return not core_syls.has(String(s)))
	if not tutorial and not secret_only_syls.is_empty():
		# Cegah suku kata khusus Sabda Rahasia menumpuk >2 ubin dan menyumbat rak
		var sec_idxs: Array = []
		for i in rack.size():
			if secret_only_syls.has(String(rack[i])):
				sec_idxs.append(i)
		sec_idxs.shuffle()
		while sec_idxs.size() > 2:
			var r_idx: int = int(sec_idxs.pop_back())
			rack[r_idx] = core_syls.pick_random()
	var hand_syls := _build_hand_syllable_pool() if not tutorial else known
	while rack.size() < RACK_SIZE:
		if not tutorial and not secret_only_syls.is_empty():
			rack.append(hand_syls.pick_random() if randf() < 0.80 else secret_only_syls.pick_random())
		else:
			rack.append(known.pick_random())
	var protected := {}
	var core_avail: Array = _possible_words().filter(func(w): return Aksara.is_core(String(w)) and String(Aksara.WORDS[w]["k"]) != "pusaka")
	if not tutorial:
		if not core_avail.any(func(w): return String(Aksara.WORDS[w]["k"]) == "serang"):
			var atk_keys := _core_words_pool("serang")
			if not atk_keys.is_empty():
				_inject_preserving(String(atk_keys.pick_random()), protected)
				core_avail = _possible_words().filter(func(w): return Aksara.is_core(String(w)) and String(Aksara.WORDS[w]["k"]) != "pusaka")
		var sup_chance := 0.72 if core_syls.size() > 8 else 0.30
		if core_avail.size() < 2 and randf() < sup_chance:
			var sup_keys: Array = _core_words_pool("lindung") + _core_words_pool("pulih")
			if not sup_keys.is_empty():
				_inject_preserving(String(sup_keys.pick_random()), protected)
				core_avail = _possible_words().filter(func(w): return Aksara.is_core(String(w)) and String(Aksara.WORDS[w]["k"]) != "pusaka")
		if core_syls.size() > 8 and core_avail.size() < 3 and randf() < 0.45:
			var extra_keys: Array = _core_words_pool().filter(func(k): return not core_avail.has(k))
			if not extra_keys.is_empty():
				_inject_preserving(String(extra_keys.pick_random()), protected)
	elif core_avail.is_empty():
		var keys := _core_words_pool()
		if not keys.is_empty():
			_inject(String(keys.pick_random()))
	if not (allow_pusaka or _pusaka_armed) and not tutorial:
		_seal_pusaka_in_rack()

func _incoming_enemy_damage() -> int:
	var dmg_sum := 0
	for e in enemies:
		if int(e["hp"]) > 0:
			dmg_sum += maxi(0, int(e.get("i_hits", e["hits"]))) * maxi(0, int(e.get("i_dmg", e["dmg"])))
	return dmg_sum

func _alive_enemy_hp_total() -> int:
	var total := 0
	for e in enemies:
		if int(e["hp"]) > 0:
			total += int(e["hp"])
			if bool(e.get("dewata_boss", false)) and int(e.get("phase", 1)) == 1:
				total += int(e.get("phase2_hp", 140))
			elif String(e.get("bandit_role", "")) == "leader" and int(e.get("phase", 1)) == 1 and int(e.get("phase2_hp", 0)) > 0:
				total += int(e.get("phase2_hp", 160))
			elif bool(e.get("dora_duel", false)) and int(e.get("phase", 1)) == 1 and int(e.get("phase2_hp", 0)) > 0:
				total += int(e.get("phase2_hp", 380))
	return total

func _pick_pusaka_word() -> String:
	var active_pw := Aksara.pusaka_for_char(_active_char_name())
	if not active_pw.is_empty() and Aksara.word_ok(active_pw, known):
		return active_pw
	for c in party:
		if int(c["hp"]) > 0:
			var pw := Aksara.pusaka_for_char(String(c["name"]))
			if not pw.is_empty() and Aksara.word_ok(pw, known):
				return pw
	return ""

func _maybe_spawn_pusaka(from_reroll := false) -> bool:
	if tutorial or over:
		return false
	if _rack_has_pusaka():
		_pusaka_armed = true
		return false
	if _pusaka_cast_count >= PUSAKA_MAX_SPAWNS:
		return false
	if _pusaka_cast_count >= 1 and _pusaka_2nd_spawned:
		return false
	var incoming := _incoming_enemy_damage()
	var leader_hp := 9999
	var leader_max := 100
	for c in party:
		if int(c["hp"]) > 0:
			if String(c["name"]) == "Aji Saka":
				leader_hp = int(c["hp"])
				leader_max = int(c["max"])
				break
			if int(c["hp"]) < leader_hp:
				leader_hp = int(c["hp"])
				leader_max = int(c["max"])
	var crisis: bool = leader_hp <= incoming + 16 or float(leader_hp) <= float(leader_max) * 0.40
	var forced := false
	# Jaminan minimal 1x terpakai tiap pertarungan: selama belum dirapal sekali pun (_pusaka_cast_count == 0),
	# kondisi sekarat (crisis) selalu menyelamatkan pemain walau tawaran ke-1 sempat terpecah/di-reroll.
	if _pusaka_cast_count == 0:
		var turn_pity := (not from_reroll) and (turn >= _pusaka_pity_turn)
		var enemy_low := (not from_reroll) and (turn >= 2) and (_battle_enemy_total_max > 0) and (_alive_enemy_hp_total() <= int(round(float(_battle_enemy_total_max) * 0.45)))
		if _pusaka_spawns == 0:
			forced = crisis or turn_pity or enemy_low
		else:
			var respawn_ready := (not from_reroll) and ((turn - _pusaka_last_offer_turn) >= PUSAKA_RESPAWN_COOLDOWN) and (turn_pity or enemy_low)
			forced = crisis or respawn_ready
			if not forced:
				return false
	# Kemunculan ke-2: SANGAT LANGKA! Hanya aktif setelah ke-1 benar-benar dirapal + jeda 10 giliran.
	if _pusaka_cast_count >= 1:
		if (turn - _pusaka_last_cast_turn) < PUSAKA_2ND_COOLDOWN:
			return false
	var rolled := false
	if not forced:
		var chance := PUSAKA_CHANCE_1ST if _pusaka_cast_count == 0 else PUSAKA_CHANCE_2ND
		if from_reroll:
			chance *= PUSAKA_REROLL_MULT
		rolled = randf() < chance
	if not forced and not rolled:
		return false
	var pw := _pick_pusaka_word()
	if pw.is_empty():
		return false
	_inject(pw)
	_pusaka_armed = true
	_pusaka_last_offer_turn = turn
	if _pusaka_cast_count == 0:
		_pusaka_spawns = 1
	else:
		_pusaka_2nd_spawned = true
		_pusaka_spawns = PUSAKA_MAX_SPAWNS
	if crisis and _pusaka_cast_count == 0:
		_log("[color=#ffda72]Di ambang genting, Sabda Pusaka %s menyala memanggilmu![/color]" % pw.to_upper())
	elif _pusaka_cast_count >= 1:
		_log("[color=#ffdf6d][b]KEAJAIBAN LANGKA![/b] Sabda Pusaka %s kembali bergema di antara aksara…[/color]" % pw.to_upper())
	else:
		_log("[color=#e6c36a]Sabda Pusaka %s bergema di antara aksara…[/color]" % pw.to_upper())
	return true

func _roll_intents() -> void:
	var has_bandit := false
	for e in enemies:
		e["rallied"] = false
		if e["hp"] <= 0:
			continue
		if bool(e.get("dewata_boss", false)):
			_roll_dewata_intent(e)
		elif bool(e.get("dora_duel", false)):
			_roll_dora_intent(e)
		elif bool(e.get("elite_guard", false)):
			_roll_elite_guard_intent(e)
		elif not String(e.get("bandit_role", "")).is_empty():
			has_bandit = true
			_roll_bandit_intent(e)
		elif tutorial and turn <= 7:
			for ei in enemies.size():
				var en: Dictionary = enemies[ei]
				if en["hp"] <= 0:
					continue
				if ei == 0:
					en["i_hits"] = 1
					en["i_dmg"] = 8 if turn == 1 else 7
				else:
					match turn:
						1:
							en["i_hits"] = 1
							en["i_dmg"] = 6
						2:
							en["i_hits"] = 2
							en["i_dmg"] = 6
						3:
							en["i_hits"] = 1
							en["i_dmg"] = 6
						4:
							en["i_hits"] = 2
							en["i_dmg"] = 6
						5:
							en["i_hits"] = 2
							en["i_dmg"] = 6
						_:
							en["i_hits"] = 2
							en["i_dmg"] = 7
			break
		else:
			e["i_hits"] = e["hits"] + (1 if (e["boss"] and turn % 2 == 0) else 0)
			e["i_dmg"] = max(1, e["dmg"] + randi_range(-1, 1))
	if has_bandit:
		_apply_bandit_trio_scaling()
		_apply_bandit_rally_preview()

const BANDIT_TRIO_DMG_MULT := 0.70

func _alive_bandit_count() -> int:
	var n := 0
	for e in enemies:
		if int(e["hp"]) > 0 and not String(e.get("bandit_role", "")).is_empty():
			n += 1
	return n

func _apply_bandit_trio_scaling() -> void:
	if _alive_bandit_count() < 3:
		return
	for e in enemies:
		if int(e["hp"]) > 0 and not String(e.get("bandit_role", "")).is_empty() and int(e.get("i_dmg", 0)) > 0:
			e["i_dmg"] = maxi(1, int(round(float(e["i_dmg"]) * BANDIT_TRIO_DMG_MULT)))

func _alive_bandit_henchmen_count() -> int:
	var n := 0
	for e in enemies:
		if int(e["hp"]) > 0 and String(e.get("bandit_role", "")) in ["scout", "bruiser"]:
			n += 1
	return n

func _roll_bandit_intent(e: Dictionary) -> void:
	var role := String(e.get("bandit_role", ""))
	if role == "leader":
		var p2 := int(e.get("phase", 1)) >= 2
		var alone := _alive_bandit_henchmen_count() == 0
		var cycle: int = int(e.get("skill_cycle", 0)) % 3
		e["skill_cycle"] = cycle + 1
		if p2:
			if cycle == 0:
				e["intent_skill"] = "tebasan_murka"
				e["intent_label"] = "Sabetan Murka"
				e["i_hits"] = 2
				e["i_dmg"] = 10
			elif cycle == 1:
				e["intent_skill"] = "himpun"
				e["intent_label"] = "Himpun Badai · Celah!"
				e["i_hits"] = 0
				e["i_dmg"] = 0
			else:
				e["intent_skill"] = "amuk_badai"
				e["intent_label"] = "Amuk Badai"
				e["i_hits"] = 2
				e["i_dmg"] = 14
		else:
			if cycle == 0:
				e["intent_skill"] = "tebasan"
				e["intent_label"] = "Tebasan Golok"
				e["i_hits"] = 2
				e["i_dmg"] = 8
			elif cycle == 1:
				e["intent_skill"] = "himpun"
				e["intent_label"] = "Desak · Celah!" if alone else "Komando · Celah!"
				e["i_hits"] = 0
				e["i_dmg"] = 0
			else:
				e["intent_skill"] = "amuk"
				e["intent_label"] = "Amuk Pesisir"
				e["i_hits"] = 1
				e["i_dmg"] = 25 if alone else 22
	elif role == "scout":
		var cycle: int = int(e.get("skill_cycle", 0)) % 2
		e["skill_cycle"] = cycle + 1
		if cycle == 0:
			e["intent_skill"] = "sabetan_cepat"
			e["intent_label"] = "Sabetan Cepat"
			e["i_hits"] = 2
			e["i_dmg"] = 6
		else:
			e["intent_skill"] = "pasir_tikam"
			e["intent_label"] = "Tikam Pasir"
			e["i_hits"] = 1
			e["i_dmg"] = 13
	else:   # bruiser
		var cycle: int = int(e.get("skill_cycle", 0)) % 2
		e["skill_cycle"] = cycle + 1
		if cycle == 0:
			e["intent_skill"] = "parang"
			e["intent_label"] = "Parang Berat"
			e["i_hits"] = 1
			e["i_dmg"] = 14
		else:
			e["intent_skill"] = "hantaman"
			e["intent_label"] = "Hantam Karang"
			e["i_hits"] = 1
			e["i_dmg"] = 19

func _apply_bandit_rally_preview() -> void:
	var leader_rallying := false
	for e in enemies:
		if int(e["hp"]) > 0 and String(e.get("bandit_role", "")) == "leader" and int(e.get("phase", 1)) == 1 and String(e.get("intent_skill", "")) == "himpun":
			leader_rallying = _alive_bandit_henchmen_count() > 0
			break
	if not leader_rallying:
		return
	for e in enemies:
		if int(e["hp"]) > 0 and String(e.get("bandit_role", "")) in ["scout", "bruiser"]:
			e["rallied"] = true
			e["i_dmg"] = int(e["i_dmg"]) + 2

func _roll_elite_guard_intent(e: Dictionary) -> void:
	var cycle: int = int(e.get("skill_cycle", 0)) % 3
	e["skill_cycle"] = cycle + 1
	if cycle == 0:
		e["intent_skill"] = "tusukan"
		e["intent_label"] = "Tusukan Elit"
		e["i_hits"] = 1
		e["i_dmg"] = maxi(15, int(e["dmg"]))
	elif cycle == 1:
		e["intent_skill"] = "serbuan"
		e["intent_label"] = "Serbuan Keraton"
		e["i_hits"] = 2
		e["i_dmg"] = 11
	else:
		e["intent_skill"] = "serbuan"
		e["intent_label"] = "Serbuan Keraton"
		e["i_hits"] = 2
		e["i_dmg"] = 12

func _roll_dora_intent(e: Dictionary) -> void:
	if bool(e.get("dora_ult_charged", false)) and int(e.get("ult_casts", 0)) < DORA_MAX_ULTS:
		e["intent_skill"] = "energi"
		e["intent_label"] = "Padhajayanya"
		e["i_hits"] = 2
		e["i_dmg"] = 20
		return
	var is_p2_roll := int(e.get("phase", 1)) >= 2
	var ult_pending := bool(e.get("dora_p2_ult_pending" if is_p2_roll else "dora_p1_ult_pending", false))
	if ult_pending and int(e.get("ult_casts", 0)) < DORA_MAX_ULTS:
		e["intent_skill"] = "himpun"
		e["intent_label"] = "Himpun · Celah!"
		e["i_hits"] = 0
		e["i_dmg"] = 0
		return
	if int(e.get("phase", 1)) == 1:
		# Fase I — Penjaga Amanat (siklus 4 giliran: 12 -> 16 -> Celah! -> 24)
		var cycle: int = int(e.get("skill_cycle", 0)) % 4
		e["skill_cycle"] = cycle + 1
		if cycle == 0:
			e["intent_skill"] = "sabetan"
			e["intent_label"] = "Sabetan Kilat"
			e["i_hits"] = 2
			e["i_dmg"] = 6
		elif cycle == 1:
			e["intent_skill"] = "silang"
			e["intent_label"] = "Tebasan Silang"
			e["i_hits"] = 2
			e["i_dmg"] = 8
		elif cycle == 2:
			e["intent_skill"] = "himpun"
			e["intent_label"] = "Himpun · Celah!"
			e["i_hits"] = 0
			e["i_dmg"] = 0
		else:
			e["intent_skill"] = "pusaran"
			e["intent_label"] = "Pusaran Janji"
			e["i_hits"] = 2
			e["i_dmg"] = 12
	else:
		# Fase II — Padha Jayanya (siklus 5 giliran tanpa ultimate berulang: 16 -> 24 -> 18 -> Celah! -> Pusaran Murka 28)
		# Ultimate Padhajayanya (2x20=40) HANYA 2x total: 1x Fase I (<=25% HP) & 1x Fase II (<=50% HP).
		var cycle: int = int(e.get("skill_cycle", 0)) % 5
		e["skill_cycle"] = cycle + 1
		if cycle == 0:
			e["intent_skill"] = "sabetan"
			e["intent_label"] = "Kilat Sumpah"
			e["i_hits"] = 2
			e["i_dmg"] = 8
		elif cycle == 1:
			e["intent_skill"] = "silang"
			e["intent_label"] = "Silang Pusaka"
			e["i_hits"] = 3
			e["i_dmg"] = 8
		elif cycle == 2:
			e["intent_skill"] = "terjang"
			e["intent_label"] = "Tebasan Terjang"
			e["i_hits"] = 2
			e["i_dmg"] = 9
		elif cycle == 3:
			e["intent_skill"] = "himpun"
			e["intent_label"] = "Himpun · Celah!"
			e["i_hits"] = 0
			e["i_dmg"] = 0
		else:
			e["intent_skill"] = "pusaran"
			e["intent_label"] = "Pusaran Murka"
			e["i_hits"] = 2
			e["i_dmg"] = 14

func _roll_dewata_intent(e: Dictionary) -> void:
	if int(e.get("phase", 1)) == 1:
		if bool(e.get("flying", false)) or float(e["hp"]) <= float(e["max"]) * 0.5:
			e["intent_skill"] = "proyektil_terbang"
			e["intent_label"] = "Proyektil Terbang"
			e["i_hits"] = 2
			e["i_dmg"] = 9 + (turn % 2)
		else:
			e["intent_skill"] = "proyektil"
			e["intent_label"] = "Proyektil Raja"
			e["i_hits"] = 2
			e["i_dmg"] = 8 + (turn % 2)
	else:
		var ult_done: bool = int(e.get("ult_casts", 0)) >= DEWATA_MAX_ULTS
		var cycle: int = int(e.get("skill_cycle", 0)) % (2 if ult_done else 4)
		e["skill_cycle"] = cycle + 1
		if cycle == 0:
			e["intent_skill"] = "cakar"
			e["intent_label"] = "Cakar Kelam"
			e["i_hits"] = 2
			e["i_dmg"] = 9
		elif cycle == 1:
			e["intent_skill"] = "makan"
			e["intent_label"] = "Rahang Pemangsa"
			e["i_hits"] = 2
			e["i_dmg"] = 10
		elif cycle == 2:
			e["intent_skill"] = "himpun"
			e["intent_label"] = "Himpun Murka"
			e["i_hits"] = 0
			e["i_dmg"] = 0
		else:
			e["intent_skill"] = "energi"
			e["intent_label"] = "Semburan Murka"
			e["i_hits"] = 1
			e["i_dmg"] = DEWATA_ULT_DMG

func _first_alive_enemy() -> int:
	for i in enemies.size():
		if enemies[i]["hp"] > 0:
			return i
	return -1

func _all_enemies_dead() -> bool:
	return _first_alive_enemy() < 0

func _all_party_dead() -> bool:
	for c in party:
		if c["hp"] > 0:
			return false
	return true

func _all_acted() -> bool:
	for c in party:
		if c["hp"] > 0 and not c["acted"]:
			return false
	return true

func _select_next_char() -> void:
	for i in party.size():
		if party[i]["hp"] > 0 and not party[i]["acted"]:
			active_char = i
			return

# ---------------------------------------------------------------- Input pemain
func _on_enemy_clicked(i: int) -> void:
	if busy or over or enemies[i]["hp"] <= 0:
		return
	if target != i:
		_play_sfx("ui_click", 0.04)
	target = i
	_update_all_units()
	if not _hint_word_this_turn.is_empty():
		_refresh_slots()
	_sync_tutorial_coach()

func _on_party_clicked(i: int) -> void:
	if busy or over or party[i]["hp"] <= 0 or party[i]["acted"]:
		return
	active_char = i
	_update_all_units()
	_refresh_rack()
	_refresh_slots()

func _on_tile(i: int) -> void:
	if busy or over:
		return
	if _am:
		_am.play_sfx("card", 0.05)
	if selected.has(i):
		selected.erase(i)
	elif selected.size() < MAX_WORD:
		selected.append(i)
	_refresh_slots()

func _on_clear() -> void:
	if busy or over:
		return
	selected.clear()
	_refresh_slots()

func _on_reroll() -> void:
	if busy or over:
		return
	if Game.tinta <= 0 and not _tut_free_reroll():
		_log("[color=#c97a5a]Tinta habis.[/color]")
		return
	Game.tinta = maxi(0, Game.tinta - 1)
	rack.clear()
	selected.clear()
	if tutorial and turn <= 7:
		if turn == 3:
			_tut_rerolled = true
			rack = ["ha", "na", "ca", "ra", "ha", "na", "ra", "ca"]
		elif turn == 5 or turn == 6:
			var pool: Array = known.filter(func(s): return String(s) != "ha")
			while rack.size() < RACK_SIZE:
				rack.append(pool.pick_random())
			_inject("karana" if turn == 5 else "caraka")
		else:
			var tw := _tutorial_word()
			var forbidden := "na" if turn == 4 else ("ka" if turn <= 3 else "")
			var pool: Array = known.filter(func(s): return String(s) != forbidden)
			while rack.size() < RACK_SIZE:
				rack.append(pool.pick_random())
			if not tw.is_empty():
				_inject(tw)
	else:
		_pusaka_armed = false
		_hint_word_this_turn = ""
		_hint_reason_this_turn = ""
		_fill_rack()
		_maybe_spawn_pusaka(true)
	_play_sfx("card", 0.04)
	_log("Tinta dipakai: aksara dikocok ulang.")
	_refresh_all()

func _on_end_turn() -> void:
	if not _warmup_done or busy or over:
		return
	_enemy_phase()

func _on_cast() -> void:
	if not _warmup_done or busy or over or selected.is_empty():
		return
	if party[active_char]["hp"] <= 0 or party[active_char]["acted"]:
		_log("Pilih pemeran yang masih siap bersabda.")
		return
	var w := _current_word()
	if not Aksara.WORDS.has(w):
		_log("[color=#c97a5a]“%s” belum dikenal sebagai sabda.[/color]" % w)
		_flash_node(slot_row, Color(1, 0.4, 0.4))
		return
	var caster_name := String(party[active_char].get("name", ""))
	if not Aksara.word_usable_by(w, caster_name):
		var own := Aksara.pusaka_owner(w)
		_log("[color=#e59360]“%s” adalah Sabda Pusaka eksklusif %s.[/color]" % [String(w).capitalize(), own if not own.is_empty() else "tokoh lain"])
		_flash_node(slot_row, Color(1.0, 0.58, 0.32))
		return
	busy = true
	_sync_tutorial_coach()
	var ci := active_char
	var ch = party[ci]
	var info = Aksara.WORDS[w]
	var kind: String = info["k"]
	var power := _power(ch, w)
	if kind == "serang":
		var ti: int = target if enemies[target]["hp"] > 0 else _first_alive_enemy()
		if ti >= 0 and String(enemies[ti].get("intent_skill", "")) == "himpun":
			power = int(round(float(power) * 1.35))
			var open_msg := "saat menghimpun sumpah" if bool(enemies[ti].get("dora_duel", false)) else ("saat menghimpun murka" if (bool(enemies[ti].get("dewata_boss", false)) or int(enemies[ti].get("phase", 1)) >= 2) else "saat memberi aba-aba")
			_log("[color=#ffd866][b]CELAH TERBUKA![/b] Serangan menembus %s %s (+35%% daya)![/color]" % [enemies[ti]["name"], open_msg])
			_float_at(_ucenter(enemy_units[ti]) + Vector2(0, -104), "CELAH! +35%", Color(1.0, 0.88, 0.36), false, "e_%d_celah" % ti)
	_log("[color=#e6c36a]%s[/color] merapal [b]%s[/b] (%s) — %s" % [ch["name"], String(w).capitalize(), _kind_label(kind, w), info["arti"]])
	if Game.discover_secret(w):
		_log("[color=#ffdf6d][b]★ SABDA RAHASIA DITEMUKAN![/b] “%s” dicatat di Kitab Aksara (+1 Lontar)![/color]" % String(w).capitalize())
		_float_at(_ucenter(party_units[ci]) + Vector2(0, -132), "★ SABDA RAHASIA! +1 Lontar", Color(1.0, 0.92, 0.44))
	# ubin yang dipakai langsung lenyap dari rak
	_hint_word_this_turn = ""
	_hint_reason_this_turn = ""
	if kind == "pusaka":
		_pusaka_cast_count += 1
		_pusaka_last_cast_turn = turn
		_pusaka_armed = false
	var idxs := selected.duplicate()
	idxs.sort()
	idxs.reverse()
	for i in idxs:
		rack.remove_at(i)
	if _pusaka_armed and not _rack_has_pusaka():
		_pusaka_armed = false
	selected.clear()
	_refresh_rack()
	_refresh_slots()

	await _perform(ci, w, kind, power)

	# Cek transisi Fase II bos (Dewata Cengkar / Pimpinan Penyamun / Dora) setelah serangan selesai
	var transformed_p2 := false
	for ei in enemies.size():
		if bool(enemies[ei].get("pending_phase2", false)):
			transformed_p2 = true
			if bool(enemies[ei].get("dewata_boss", false)):
				await _dewata_phase2_transform(ei)
			elif String(enemies[ei].get("bandit_role", "")) == "leader":
				await _bandit_phase2_transform(ei)
			elif bool(enemies[ei].get("dora_duel", false)):
				await _dora_phase2_transform(ei)

	ch["acted"] = true
	_fill_rack()
	_refresh_all()
	await _battle_timer(0.35).timeout
	if _all_enemies_dead():
		if tragic_duel:
			await _play_tragic_clash()
			return
		await _battle_timer(0.4).timeout
		_end_battle(true)
		return
	_select_next_char()
	_refresh_all()
	if _all_acted():
		if transformed_p2:
			# Seruan/transformasi Fase II menjadi aksi bos di giliran ini — beri pemain giliran reaksi adil!
			# Perisai bersifat permanen hingga hancur oleh serangan musuh.
			for c in party:
				c["acted"] = false
			turn += 1
			phase = "Fase Sabda"
			_fill_rack()
			_maybe_spawn_pusaka(false)
			await _await_cam_settle()
			busy = false
			_select_next_char()
			_refresh_all()
		else:
			await _enemy_phase()
	else:
		busy = false

func _get_vfx() -> BattleVFX:
	if _vfx == null:
		_vfx = BattleVFX.new()
	return _vfx

func _play_sfx(sfx_name: String, jitter: float = 0.04) -> void:
	if _am:
		_am.play_sfx(sfx_name, jitter)

func _uground(u: Dictionary) -> Vector2:
	return u["root"].position + Vector2(float(u["w"]) * 0.5, float(u["h"]) - 4.0)

func _syl_glyphs(syls: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for s in syls:
		out.append(Aksara.glyph(String(s)))
	return out

func _body_squash(u: Dictionary, sc: Vector2, rot: float, dur: float, pos_off := Vector2.ZERO) -> Tween:
	var vis: Control = u["visual"]
	var tw := create_tween().set_parallel(true)
	tw.tween_property(vis, "scale", sc, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(vis, "rotation", rot, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(vis, "position", pos_off, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	return tw

# ---------------------------------------------------------------- Kamera Sinematis & Redup Panggung (ala Reverse: 1999)
func _set_stage_dim(alpha: float, dur: float = 0.20, tint := Color(0.03, 0.02, 0.02)) -> void:
	if _stage_dim == null or not is_instance_valid(_stage_dim):
		return
	if _dim_tw != null and _dim_tw.is_valid():
		_dim_tw.kill()
	var dst := Color(tint.r, tint.g, tint.b, clampf(alpha, 0.0, 0.85))
	if dur <= 0.001:
		_stage_dim.color = dst
		return
	_dim_tw = create_tween()
	_dim_tw.tween_property(_stage_dim, "color", dst, dur).set_trans(Tween.TRANS_SINE)

func _set_guide_dim(dimmed: bool, dur: float = 0.22) -> void:
	if _guide_tw != null and _guide_tw.is_valid():
		_guide_tw.kill()
	var target_a := 0.0 if dimmed else 1.0
	var hud_col := Color(0.40, 0.37, 0.35, 0.86) if dimmed else Color.WHITE
	var btn_col := Color(0.40, 0.37, 0.35, 1.0) if dimmed else Color.WHITE
	_guide_tw = create_tween().set_parallel(true)
	for guide in [banner_plaque, banner, banner_title_lbl]:
		if guide != null and is_instance_valid(guide):
			_guide_tw.tween_property(guide, "modulate:a", target_a, dur).set_trans(Tween.TRANS_SINE)
	for n in _action_hud_nodes:
		if n != null and is_instance_valid(n):
			_guide_tw.tween_property(n, "modulate", hud_col, dur).set_trans(Tween.TRANS_SINE)
	for b in _action_hud_self_nodes:
		if b != null and is_instance_valid(b):
			_guide_tw.tween_property(b, "self_modulate", btn_col, dur).set_trans(Tween.TRANS_SINE)

func _await_cam_settle() -> void:
	if _cam_tw != null and _cam_tw.is_valid() and _cam_tw.is_running():
		await _cam_tw.finished
	if _dim_tw != null and _dim_tw.is_valid() and _dim_tw.is_running():
		await _dim_tw.finished
	if _guide_tw != null and _guide_tw.is_valid() and _guide_tw.is_running():
		await _guide_tw.finished
	if get_node_or_null("HanacarakaCinematic") == null and get_node_or_null("SemburanMurkaCinematic") == null:
		_anchor_vignette_to_viewport(false)

func _anchor_vignette_to_viewport(on: bool) -> void:
	if _arena_vignette == null or not is_instance_valid(_arena_vignette):
		return
	if get_node_or_null("HanacarakaCinematic") != null or get_node_or_null("SemburanMurkaCinematic") != null:
		return
	if on and _arena_vignette.get_parent() == stage:
		_arena_vignette.reparent(self, false)
		move_child(_arena_vignette, stage.get_index() + 1)
	elif not on and _arena_vignette.get_parent() == self:
		_arena_vignette.reparent(stage, false)

func _cam_focus(world_pt: Vector2, zoom: float = 1.14, dur: float = 0.24, trans: Tween.TransitionType = Tween.TRANS_CUBIC) -> void:
	if _cam_tw != null and _cam_tw.is_valid():
		_cam_tw.kill()
	_anchor_vignette_to_viewport(true)
	var z := maxf(1.06, zoom)
	stage.pivot_offset = Vector2.ZERO
	var view_c := Vector2(640.0, 352.0)
	var raw_pos := view_c - world_pt * z
	# Jaga batas ketat terhadap bgt (-20..-24 .. 1300..744) dengan margin aman 8 px agar tepi hitam tak pernah bocor!
	var min_x := 1280.0 - 1292.0 * z
	var max_x := 12.0 * z
	var min_y := 720.0 - 736.0 * z
	var max_y := 16.0 * z
	var target_pos := Vector2(clampf(raw_pos.x, min_x, max_x), clampf(raw_pos.y, min_y, max_y))
	_cam_rest_pos = target_pos
	_cam_tw = create_tween().set_parallel(true).set_trans(trans).set_ease(Tween.EASE_OUT)
	_cam_tw.tween_property(stage, "scale", Vector2(z, z), dur)
	_cam_tw.tween_property(stage, "position", target_pos, dur)

func _cam_reset(dur: float = 0.30) -> void:
	if _cam_tw != null and _cam_tw.is_valid():
		_cam_tw.kill()
	stage.pivot_offset = Vector2.ZERO
	_cam_rest_pos = Vector2.ZERO
	_cam_tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tw.tween_property(stage, "scale", Vector2.ONE, dur)
	_cam_tw.tween_property(stage, "position", Vector2.ZERO, dur)
	_cam_tw.chain().tween_callback(_anchor_vignette_to_viewport.bind(false))

func _telegraph_target(u: Dictionary, col: Color = Color(1.0, 0.26, 0.22), dur: float = 0.24) -> void:
	var vfx := _get_vfx()
	vfx.spawn_telegraph_glint(fx, _ucenter(u), col, dur)
	_flash(u, col.lightened(0.35))

# ---------------------------------------------------------------- Animasi mantra
func _perform(ci: int, w: String, kind: String, power: int) -> void:
	var cu: Dictionary = party_units[ci]
	var syls: Array = Aksara.parse(w)
	var col: Color = KIND_COL[kind]
	var n := syls.size()
	var basic_atk: bool = kind == "serang" and n <= 2              # Opsi A: 2 aksara = Basic Attack ramping tanpa banner
	var melee: bool = kind == "serang" and n >= 3 and n < 5        # 3-4 aksara: Skill tebasan jarak dekat
	var special: bool = n >= 5 and (kind == "serang" or kind == "pusaka")   # 5 aksara: energi spesial / Ultimate
	var tag := "sabda spesial" if special else ("tebasan" if melee else kind)
	var aji: bool = not cu["poses"].is_empty()
	var style: String = cu["style"]
	var hanacaraka: bool = style == "aji" and kind == "pusaka" and w == "hanacaraka"
	var aji_basic: bool = basic_atk and style == "aji" and cu["poses"].has("slash_low") and cu["poses"].has("slash_rise")

	_play_sfx("cast", 0.02)
	cu["idle"].pause()
	if style == "sembada" and (w == "datasawala" or _arena_bg_id in ["pulau_persinggahan", "pulau_majeti_senja", "majeti_duel"]):
		if kind == "pusaka":
			await _arus_balik(cu, syls, power)
			return
		if kind == "serang" and _arena_bg_id in ["pulau_persinggahan", "pulau_majeti_senja", "majeti_duel"]:
			var victim := target if enemies[target]["hp"] > 0 else _first_alive_enemy()
			_chant_text(cu, w, syls, col)
			await _coastal_spear(cu, victim, n, power)
			return
	# Cut-In Banner EKSKLUSIF Aji Saka untuk Skill (3-4 aksara, Lindung, Pulih) & Sabda Pusaka non-Hanacaraka!
	if style == "aji" and not hanacaraka and not basic_atk:
		var cutin_wait := _cutin(w, tag, col, style)
		await _battle_timer(cutin_wait).timeout

	# 2. Setelah cut-in selesai melesat keluar (bila ada), rapalan, kamera & efek elemen meledak di arena
	if not hanacaraka:
		_set_guide_dim(true, 0.20)
	var vfx := _get_vfx()
	var glyphs := _syl_glyphs(syls)
	if not (style == "aji" and special):
		_chant_text(cu, w, syls, col)
	_cam_push(5.1, 0.28)
	if not melee and not aji_basic and kind != "pulih" and kind != "lindung" and not (kind == "pusaka" and style == "aji") and not (style == "sembada" and kind == "serang"):
		var adv := 20.0 if special else (60.0 if kind == "serang" else 40.0)
		if aji:
			await _slide(cu, adv, 0.16)
		else:
			await _puppet_advance(cu, adv)

	# Kuda-kuda & kilau awal karakter sesuai jenis Sabda
	_arms(cu, -1.25, 0.9, 0.16)
	_pose(cu, _cast_pose(kind, n, style))
	if not melee and not aji_basic and not (style == "sembada" and kind == "serang") and kind != "lindung" and kind != "pulih" and kind != "pusaka" and not special:
		vfx.spawn_mandala(stage, _uground(cu), 86.0, col, Color(1.0, 0.94, 0.72), 0.75, 0.34, 1.15, glyphs, Game.aksara_font, int(cu["root"].z_index) - 2)
		vfx.spawn_shockwave(fx, _ucenter(cu), 44.0, col, 0.32, 1.0, 0.2, 2.1)
		await _body_squash(cu, Vector2(1.07, 0.93), -0.06, 0.12).finished
	var from: Vector2 = _ucenter(cu) + Vector2(40, -30)
	if not melee and not aji_basic and not special and kind != "lindung" and kind != "pulih" and kind != "pusaka" and not (style == "sembada" and kind == "serang"):
		_arms(cu, 0.55, -0.35, 0.08)

	match kind:
		"serang":
			var ti: int = target if enemies[target]["hp"] > 0 else _first_alive_enemy()
			if melee:   # Skill jarak dekat 3-4 aksara: fokus kamera -> dash berbayang -> rangkaian tebasan sabit
				await _melee_combo(cu, ti, power, n, syls)
			elif special:
				if style == "aji":   # siluet wayang + mandala aksara -> pilar langit AOE
					await _aji_wayang_strike(cu, syls, int(power * AOE_MULT), false)
				elif style == "dora":   # pusaran keris pusaka Dora
					await _melee_combo(cu, ti, power, 5, syls)
				else:   # Sembada 5 aksara: tombak menancap, lalu energi besar jatuh dari atas layar
					await _spear_throw(cu, ti, power, true, syls)
			else:   # Opsi A: Basic Attack 2 aksara (cepat, tajam, VFX ramping tanpa banner)
				if aji_basic:
					await _aji_basic_slash(cu, ti, power, syls)
				elif style == "aji" or style == "dora":
					await _keris_throw(cu, ti, power, syls)
				elif style == "sembada":
					await _spear_throw(cu, ti, power, false, syls)
				else:
					await _fly_tiles(syls, from, _ucenter(enemy_units[ti]), col)
					_hit_enemy(ti, power)
					_shake_stage(5.0 + power * 0.12)
		"pusaka":
			if style == "aji" and special:
				await _aji_wayang_strike(cu, syls, power, true, hanacaraka)
			else:
				await _perform_pusaka(cu, syls, power, special, style)
		"lindung":
			await _perform_lindung(cu, syls, col, _shield_amount(party[ci], w))
		"pulih":
			await _perform_pulih(cu, syls, col, power, style)

	# Kembali mulus ke posisi asal
	_arms(cu, 0.0, 0.0, 0.22)
	if aji_basic:
		await _await_cam_settle()
		return
	if melee and style == "aji" and n == 4:
		_set_guide_dim(false, 0.26)
		await _aji_slash_retreat(cu)
		await _await_cam_settle()
		return
	_pose(cu, "idle")
	if aji:
		cu["sprite"].scale = Vector2.ONE
	_cam_push(6.0, 0.3)
	if not hanacaraka:
		_set_guide_dim(false, 0.26)
	await _puppet_return(cu)
	await _await_cam_settle()

# Opsi A — Basic Attack Aji Saka (2 Aksara: RANA / KARA / JAYA / dll.):
# Cepat, tanpa banner, melesat jarak dekat memakai slash_low -> slash_rise, VFX sabit ramping bersih (tidak setebal Skill/Ultimate!).
func _aji_basic_slash(cu: Dictionary, ti: int, power: int, _syls: Array = []) -> void:
	var vfx := _get_vfx()
	var eu: Dictionary = enemy_units[ti]
	var gold := Color(1.0, 0.88, 0.48)
	var warm := Color(1.0, 0.52, 0.22)
	var home_e: Vector2 = eu["root"].position

	# 1. Redup latar mantap + fokus kamera ke Aji Saka agar gerak keris terbaca jelas
	_set_stage_dim(0.54, 0.22)
	_set_guide_dim(true, 0.20)
	_cam_focus(_ucenter(cu), 1.12, 0.24)
	_pose(cu, "charge")
	vfx.spawn_shockwave(fx, _uground(cu), 46.0, gold, 0.34, 0.34, 0.18, 2.0, 0.72)
	await _body_squash(cu, Vector2(1.08, 0.91), -0.07, 0.22, Vector2(-8.0, 0.0)).finished
	await _battle_timer(0.06, false).timeout

	# 2. Melesat mantap ke depan musuh + kamera mengikuti serangan hingga target
	_play_sfx("slash", 0.06)
	vfx.spawn_sparks(fx, _uground(cu), gold, 10, 55.0, 145.0, PI, 1.0, 0.36)
	_cam_focus(_ucenter(eu), 1.15, 0.30)
	var sprite: TextureRect = cu["sprite"]
	var approach: float = _ucenter(eu).x - sprite.position.x - AJI_SLASH_TIP["slash_low"].x * AJI_SCALE - 30.0
	await _dash_strike(cu, ti, approach)
	cu["visual"].position = Vector2.ZERO
	cu["visual"].scale = Vector2.ONE
	cu["visual"].rotation = 0.0

	# 3. Dua tebasan keris berirama pas (slash_low -> slash_rise) dengan sabit shader ramping bersih & presisi (standar, tidak tebal!)
	var first := int(float(power) / 2.0)
	var hits_amt := [maxi(1, first), maxi(1, power - first)]
	for h in 2:
		if enemies[ti]["hp"] <= 0:
			break
		var last := (h == 1)
		var contact := await _aji_slash_contact(cu, eu, h, false)
		var sang := -0.95 if last else 0.22
		_hit_enemy(ti, hits_amt[h], false, last)
		vfx.spawn_crescent_slash(fx, contact, sang, 76.0 if last else 64.0, warm if last else gold, 13.5 if last else 10.5, 0.28 if last else 0.24, 2.15)
		vfx.spawn_sparks(fx, contact, gold if last else warm.lightened(0.2), 10 if last else 7, 55.0, 160.0, sang, 1.15, 0.34)
		if last:
			vfx.spawn_shockwave(fx, contact, 36.0, gold, 0.30, 1.0, 0.22, 1.9, 0.60)
		eu["root"].position.x += 4.0
		_shake_stage(4.2 if last else 2.8)
		await _hitstop(0.075 if last else 0.050)
		await _battle_timer(0.12, false).timeout

	# 4. Tahan pose penutup sejenak, lalu mundur lincah & pulihkan kamera + pencahayaan
	await _battle_timer(0.20, false).timeout
	create_tween().tween_property(eu["root"], "position", home_e, 0.28).set_trans(Tween.TRANS_SINE)
	_cam_reset(0.36)
	_set_stage_dim(0.0, 0.32)
	_set_guide_dim(false, 0.28)
	await _aji_slash_retreat(cu)

func _perform_lindung(cu: Dictionary, syls: Array, _col: Color, amount: int) -> void:
	var vfx := _get_vfx()
	var aji: bool = cu["style"] == "aji"
	var glyphs := _syl_glyphs(syls)
	var sap := Color(0.32, 0.78, 1.0)
	var gold := Color(1.0, 0.88, 0.48)
	var gpos := _uground(cu)
	var cpos := _ucenter(cu)

	# 1. Redup latar safir mantap + kamera fokus ke perapal + mandala safir berputar
	_set_stage_dim(0.62, 0.24, Color(0.015, 0.025, 0.06))
	_cam_focus(cpos, 1.14, 0.28)
	vfx.spawn_mandala(stage, gpos, 96.0, sap, gold, 1.55, 0.34, 1.25, glyphs, Game.aksara_font, int(cu["root"].z_index) - 2)
	if aji:
		_pose(cu, "charge")
	await _body_squash(cu, Vector2(1.08, 0.91), -0.04, 0.20).finished
	_pose(cu, _cast_pose("lindung", syls.size(), cu["style"]))
	_body_squash(cu, Vector2(0.95, 1.06), 0.03, 0.22, Vector2(6.0, -4.0))
	_flash(cu, Color(0.68, 0.90, 1.0))

	# 2. Sigil aksara naik berkumpul di atas membentuk lambang perisai bintang 8-sudut
	var apex := cpos + Vector2(46.0, -112.0)
	await _fly_tiles(syls, cpos + Vector2(34, -22), apex, sap)
	vfx.spawn_star_flare(fx, apex, 32.0, sap, 0.38, true)
	vfx.spawn_shockwave(fx, apex, 52.0, gold, 0.44, 1.0, 0.18, 2.4, 0.65)
	if aji:
		for i in party.size():
			if party[i]["hp"] > 0:
				vfx.spawn_celestial_beam(fx, apex, _ucenter(party_units[i]), 21.0, sap, gold, 0.28, 0.40)
		await _battle_timer(0.13, false).timeout
	_screen_flash(Color(0.35, 0.76, 1.0, 0.10 if aji else 0.18))
	_play_sfx("shield", 0.03)
	_shake_stage(4.0)

	# 3. Kubah perisai teratai Nusantara menyelimuti seluruh tim yang hidup
	for i in party.size():
		if party[i]["hp"] > 0:
			party[i]["shield"] += amount
			var pu: Dictionary = party_units[i]
			var pc := _ucenter(pu)
			vfx.spawn_shield_dome(fx, pc, _uground(pu).y, glyphs, Game.aksara_font)
			_float_at(pc + Vector2(0, -104), "Perisai +%d" % amount, Color(0.72, 0.94, 1.0))
			_update_unit(pu, party[i], false, i)
			_flash(pu, Color(0.65, 0.90, 1.0))
	_log("Seluruh tim mendapat perisai +%d (permanen hingga hancur, pantul %d DMG 1×/serangan)." % [amount, SHIELD_THORNS_DMG])
	await _body_squash(cu, Vector2.ONE, 0.0, 0.26).finished
	await _battle_timer(0.66).timeout
	_cam_reset(0.34)
	_set_stage_dim(0.0, 0.30)

func _perform_pulih(cu: Dictionary, syls: Array, _col: Color, power: int, style: String) -> void:
	var vfx := _get_vfx()
	var glyphs := _syl_glyphs(syls)
	var jade := Color(0.32, 0.95, 0.56)
	var gold := Color(0.98, 0.94, 0.58)
	var best := 0
	var ratio := 2.0
	for i in party.size():
		if party[i]["hp"] > 0:
			var r: float = float(party[i]["hp"]) / float(party[i]["max"])
			if r < ratio:
				ratio = r
				best = i

	# 1. Redup latar zamrud mantap + fokus kamera ke perapal melayang lembut
	_set_stage_dim(0.62, 0.24, Color(0.015, 0.045, 0.025))
	_cam_focus(_ucenter(cu), 1.14, 0.28)
	vfx.spawn_mandala(stage, _uground(cu), 94.0, jade, gold, 1.6, 0.34, -0.95, glyphs, Game.aksara_font, int(cu["root"].z_index) - 2)
	vfx.spawn_sparks(fx, _uground(cu), jade, 12, 45.0, 115.0, -PI * 0.5, 1.6, 0.72)
	await _body_squash(cu, Vector2(1.07, 0.93), 0.0, 0.18).finished
	if style == "aji":
		_pose(cu, "fly")
		var t_up := _body_squash(cu, Vector2(0.96, 1.05), -0.02, 0.32, Vector2(0.0, -38.0))
		await t_up.finished
	else:
		_pose(cu, "heal")
		await _body_squash(cu, Vector2(0.97, 1.04), 0.0, 0.24, Vector2(0.0, -14.0)).finished

	# 2. Ubin aksara zamrud melengkung halus menuju kawan yang dipulihkan + kamera menyusul penerima
	var tu: Dictionary = party_units[best]
	var pc2 := _ucenter(tu)
	_cam_focus(pc2, 1.14, 0.26)
	await _fly_tiles(syls, _ucenter(cu) + Vector2(26, -34), pc2 + Vector2(0, -16), jade)
	if style == "aji":
		vfx.spawn_mandala(stage, _uground(tu), 67.0, jade, gold, 0.80, 0.34, 0.72, glyphs, Game.aksara_font, int(tu["root"].z_index) - 2)
		vfx.spawn_star_flare(fx, pc2 + Vector2(0, -62), 26.0, gold, 0.30)
		await _battle_timer(0.11, false).timeout

	# 3. Pilar cahaya surgawi turun + mekarnya 10 kelopak Teratai & kunang-kunang emas
	_play_sfx("heal", 0.03)
	_screen_flash(Color(0.45, 1.0, 0.68, 0.13 if style == "aji" else 0.22))
	var prior_hp := int(party[best]["hp"])
	party[best]["hp"] = mini(int(party[best]["max"]), prior_hp + power)
	var restored := int(party[best]["hp"]) - prior_hp if style == "aji" else power
	vfx.spawn_heal_lotus(fx, pc2, _uground(tu).y, glyphs, Game.aksara_font, stage, int(tu["root"].z_index) - 1)
	_float_at(pc2 + Vector2(0, -84), "+%d HP" % restored, Color(0.62, 1.0, 0.72))
	_update_unit(tu, party[best], false, best)
	_flash(tu, Color(0.72, 1.0, 0.78))
	_log("%s pulih %d HP." % [party[best]["name"], restored])
	await _battle_timer(0.76).timeout

	# 4. Mendarat halus kembali ke lantai & pulihkan kamera
	if style == "aji":
		await _body_squash(cu, Vector2(1.06, 0.94), 0.0, 0.22, Vector2.ZERO).finished
		await _body_squash(cu, Vector2.ONE, 0.0, 0.16, Vector2.ZERO).finished
	_cam_reset(0.34)
	_set_stage_dim(0.0, 0.30)

func _arus_balik(cu: Dictionary, syls: Array, power: int) -> void:
	var art := {"spear": _load_tex_fast(SEM_DIR + "spear.png")}
	for key in ARUS_ART:
		art[key] = _load_tex_fast(ARUS_DIR + key + ".png")
	var sem_poses: Dictionary = cu["poses"].duplicate()
	for pkey in ["guard", "brace", "leap", "land"]:
		if not sem_poses.has(pkey):
			sem_poses[pkey] = _load_tex_fast(ARUS_DIR + pkey + ".png")
	var targets := {}
	for i in enemies.size():
		if enemies[i]["hp"] > 0:
			targets[i] = _ucenter(enemy_units[i])
	var hidden: Array[Control] = []
	for child in get_children():
		if child is Control and child.visible and child != stage and child != _pause_button and child != pause_ov:
			hidden.append(child)
			child.hide()
	for unit in party_units + enemy_units:
		unit["marker"].self_modulate.a = 0.0
	art.merge({"stage": stage, "origin": _uground(cu), "units": enemy_units,
		"foes": enemies, "glow": _get_vfx().get_soft_orb_tex()})
	cu["root"].hide()
	_set_stage_dim(0.48, 1.05, Color("021a31"))
	var cinema: Control = _load_script_fast(PATH_ARUS_BALIK).new()
	add_child(cinema)
	cinema.impact.connect(func(i: int):
		if enemies[i]["hp"] > 0:
			_hit_enemy(i, power, false, true))
	cinema.landed.connect(func(): _set_stage_dim(0.0, 1.14))
	cinema.play(art, sem_poses, _syl_glyphs(syls), _get_cutin_font(), Game.aksara_font, _am, targets)
	await cinema.finished
	cinema.queue_free()
	cu["root"].show()
	for node in hidden:
		node.show()
	for unit in party_units + enemy_units:
		unit["marker"].self_modulate.a = 1.0
	_pose(cu, "idle")
	cu["idle"].play()
	await _await_cam_settle()

func _coastal_spear(cu: Dictionary, ti: int, syllables: int, power: int) -> void:
	var vfx := _get_vfx()
	var eu: Dictionary = enemy_units[ti]
	var hit := _ucenter(eu)
	var sea := Color("28d0d1")
	var foam := Color("d0ffff")
	var sand := Color("ffd795")
	var basic := syllables == 2
	var hits := 1 if basic else (4 if syllables == 3 else 6)
	var per_hit := floori(float(power) / hits)
	var root: Control = cu["root"]
	var visual: Control = cu["visual"]
	var old_z := root.z_index
	root.z_index = 480
	# Isolate the duel while moving through the ranks, without moving other combatants.
	var spectators: Array[Control] = []
	for i in enemy_units.size():
		if i != ti and enemies[i]["hp"] > 0:
			var other: Control = enemy_units[i]["root"]
			spectators.append(other)
			create_tween().tween_property(other, "modulate:a", 0.0, 0.21)
	cu["marker"].self_modulate.a = 0.0
	eu["marker"].self_modulate.a = 0.0
	_set_guide_dim(true, 0.17)
	_set_stage_dim(0.42 if basic else 0.57, 0.2, Color("042337"))
	_cam_focus(_ucenter(cu), 1.12, 0.22)
	_pose(cu, "brace")
	await _body_squash(cu, Vector2.ONE, 0.0, 0.19, Vector2(-9, 0)).finished
	_play_sfx("step")
	vfx.spawn_sparks(fx, _uground(cu), sand, 13, 60, 169, -2.75, 0.5, 0.33)
	_pose(cu, "rush")
	_cam_focus(hit - Vector2(80, 0), 1.17 if basic else 1.24, 0.30)
	# In pierce.png the blade ends 351 source pixels ahead of the foot pivot.
	var contact_x: float = hit.x - cu["w"] * 0.5 - 351.0 * AJI_SCALE + 8
	await _dash_strike(cu, ti, contact_x - 25.0)
	visual.scale = Vector2.ONE
	visual.rotation = 0.0
	visual.position = Vector2.ZERO
	for h in hits:
		if enemies[ti]["hp"] <= 0:
			break
		var last := h == hits - 1
		var finisher := last and not basic
		if h > 0:
			_pose(cu, "land" if last else ("brace" if h % 2 else "rush"))
			var recoil := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
			var windup := 0.18 if last else 0.09
			recoil.tween_property(root, "position:x", contact_x - (48 if last else 25), windup)
			recoil.tween_property(visual, "position:y", 0.0, windup)
			await recoil.finished
		_pose(cu, "pierce")
		_play_sfx("spear_heavy" if finisher else "spear", 0.07)
		var lunge := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		lunge.tween_property(root, "position:x", contact_x, 0.08)
		lunge.tween_property(visual, "position:y", -16.0 if h % 2 and not last else 0.0, 0.08)
		await lunge.finished
		var point := _aji_sprite_point(cu, Vector2(717, 231))
		vfx.spawn_pierce_thrust(fx, point - Vector2(132, 0), point + Vector2(34, 0),
			sea if h % 2 == 0 else sand, foam, 25.0 if finisher else 13.0, 0.23)
		vfx.spawn_sparks(fx, point, foam, 12, 68, 216, 0.0, 1.0, 0.32)
		if finisher:
			_surf_trail(point)
			_cam_focus(hit, 1.26, 0.11)
		_hit_enemy(ti, power - per_hit * h if last else per_hit, false, finisher)
		_shake_stage(10.0 if finisher else 4.2)
		await _hitstop(0.095 if finisher else 0.044)
	await _battle_timer(0.16, false).timeout
	_pose(cu, "brace")
	_cam_reset(0.38)
	_set_stage_dim(0.0, 0.32)
	_set_guide_dim(false, 0.28)
	var retreat := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	for other in spectators:
		retreat.tween_property(other, "modulate:a", 1.0, 0.21).set_delay(0.17)
	retreat.tween_property(root, "position", cu["home"], 0.38)
	retreat.tween_property(visual, "position:y", -23.0, 0.17)
	retreat.tween_property(visual, "position:y", 0.0, 0.21).from(-23.0).set_delay(0.17)
	await retreat.finished
	cu["marker"].self_modulate.a = 1.0
	eu["marker"].self_modulate.a = 1.0
	root.z_index = old_z
	_pose(cu, "idle")
	cu["idle"].play()
	await _await_cam_settle()

class SpearWake extends Node2D:
	var texture: Texture2D
	var flow := preload("res://scripts/ui/arus_balik_water.gd").new(false)
	var age := 0.0

	func _process(delta: float) -> void:
		age += delta
		queue_redraw()

	func _draw() -> void:
		var area := Rect2(-texture.get_size() * 0.5, texture.get_size())
		flow.breaker(self, texture, area, age * 1.45, 1.0)

func _surf_trail(point: Vector2) -> void:
	var wave := SpearWake.new()
	wave.texture = _load_tex_fast(ARUS_DIR + "wave.png")
	wave.position = point + Vector2(-125, 20)
	wave.scale = Vector2.ONE * 0.11
	fx.add_child(wave)
	var surge := wave.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	surge.tween_property(wave, "position", point + Vector2(65, -14), 0.40)
	surge.tween_property(wave, "scale", Vector2.ONE * 0.17, 0.38)
	surge.tween_property(wave, "modulate:a", 0.0, 0.25).set_delay(0.16)
	surge.chain().tween_callback(wave.queue_free)

func _perform_pusaka(cu: Dictionary, syls: Array, power: int, special: bool, style: String) -> void:
	var vfx := _get_vfx()
	var glyphs := _syl_glyphs(syls)
	var gold := Color(1.0, 0.84, 0.34)
	var bright := Color(1.0, 0.97, 0.80)
	var from := _ucenter(cu) + Vector2(36, -30)
	_set_stage_dim(0.74, 0.28, Color(0.03, 0.015, 0.01))
	_set_guide_dim(true, 0.22)
	_cam_focus(_ucenter(cu), 1.15, 0.28)
	if special and style == "sembada":
		await _spear_up(cu)
	else:
		await _fly_tiles(syls, from, Vector2(640, 120), gold)

	# Penguncian segel mandala di bawah kaki semua musuh sebelum langit terbelah
	_play_sfx("pusaka_launch", 0.0)
	var alive_idxs: Array[int] = []
	var avg_e := Vector2.ZERO
	for i in enemies.size():
		if enemies[i]["hp"] > 0:
			alive_idxs.append(i)
			var eu: Dictionary = enemy_units[i]
			avg_e += _ucenter(eu)
			vfx.spawn_mandala(stage, _uground(eu), 114.0, Color(1.0, 0.45, 0.18), gold, 1.12, 0.34, 1.75, glyphs, Game.aksara_font, int(eu["root"].z_index) - 2)
			vfx.spawn_rising_ring(fx, _uground(eu), 160.0, 78.0, Color(1.0, 0.72, 0.24), 0.56, 0.0)
	if not alive_idxs.is_empty():
		avg_e /= float(alive_idxs.size())
		_cam_focus(avg_e, 1.16, 0.24)
	_rumble(8.0, 5)
	await _battle_timer(0.24).timeout

	# Pose perintah pamungkas + Pilar Cahaya Ganda & Petir Emas menghujam dari langit!
	if style == "aji":
		_pose(cu, "atk2b")
		_body_squash(cu, Vector2(0.94, 1.07), 0.08, 0.14, Vector2(14.0, -34.0))
	_play_sfx("ultimate", 0.0)
	_screen_flash(Color(1.0, 0.90, 0.56, 0.42))
	if not alive_idxs.is_empty():
		_cam_focus(avg_e, 1.22, 0.12)
	for i in alive_idxs:
		var eu: Dictionary = enemy_units[i]
		var ec := _ucenter(eu)
		var eg := _uground(eu)
		vfx.spawn_ground_crack(stage, eg, 120.0, Color(1.0, 0.44, 0.14), bright, 0.94, int(eu["root"].z_index) - 1)
		vfx.spawn_celestial_beam(fx, Vector2(ec.x, -160.0), Vector2(ec.x, eg.y + 18.0), 114.0, Color(1.0, 0.66, 0.18), bright, 0.84, 1.0, 0, true)
		vfx.spawn_celestial_beam(fx, Vector2(ec.x, -160.0), Vector2(ec.x, eg.y + 18.0), 48.0, gold, Color(1.0, 0.99, 0.92), 0.64, 0.96, 0, true)
		vfx.spawn_lightning_bolt(fx, Vector2(ec.x - 18.0, -50.0), eg, gold, Color(1.0, 0.99, 0.92), 9.0, 0.36, i * 11 + 3)
		vfx.spawn_lightning_bolt(fx, Vector2(ec.x + 24.0, -50.0), ec + Vector2(0, 14.0), Color(1.0, 0.42, 0.16), bright, 6.2, 0.32, i * 17 + 7)
		vfx.spawn_cross_crescent(fx, ec, 134.0, Color(0.98, 0.28, 0.12), gold)
		vfx.spawn_star_flare(fx, ec, 86.0, bright, 0.48, true)
		vfx.spawn_shockwave(fx, eg, 94.0, gold, 0.62, 0.34, 0.16, 3.0, 0.88)
		vfx.spawn_shockwave(fx, ec, 74.0, bright, 0.56, 1.0, 0.16, 2.7, 0.72)
		vfx.spawn_rising_ring(fx, eg, 170.0, 82.0, gold, 0.62, 0.04)
		vfx.spawn_sparks(fx, ec, gold, 42, 95.0, 285.0, 0.0, TAU, 0.68)
	await _battle_timer(0.14).timeout
	for i in alive_idxs:
		if enemies[i]["hp"] > 0:
			_hit_enemy(i, power, false, true)
	_rumble(20.0, 7)
	await _hitstop(0.15)
	_cam_reset(0.38)
	_set_stage_dim(0.0, 0.34)
	_set_guide_dim(false, 0.24)
	await _battle_timer(0.38).timeout

func _kind_label(kind: String, w: String) -> String:
	if kind != "serang":
		return Aksara.KIND_NAMES[kind]
	var n: int = Aksara.parse(w).size()
	if n >= 5:
		return "Serang Spesial"
	return "Serang Kuat" if n >= 3 else "Serang Dasar"

func _pose(u: Dictionary, pose_name: String) -> void:
	if u["poses"].is_empty() or not u["poses"].has(pose_name):
		return
	u["cur_pose"] = pose_name
	u["_pose_seq"] = int(u.get("_pose_seq", 0)) + 1
	(u["sprite"] as TextureRect).texture = u["poses"][pose_name]
	if bool(u.get("has_live_idle", false)):
		_set_unit_idle_motion(u, pose_name == "idle" and not bool(u.get("dead", false)))

func _prepare_idle_art(poses: Dictionary) -> void:
	# TextureRect size still comes from the original canvas. HD variants have
	# the same UV layout so a blink or pose swap cannot change the footing.
	poses.erase("idle_blink")
	var base: Texture2D = poses.get("idle") as Texture2D
	if base == null or base.resource_path.is_empty():
		return
	var stem := base.resource_path.get_basename()
	var hd_path := stem + "_hd.png"
	if ResourceLoader.exists(hd_path):
		var hd := _load_tex_fast(hd_path)
		if hd != null and is_equal_approx(hd.get_width() / float(hd.get_height()), base.get_width() / float(base.get_height())):
			poses["idle"] = hd
			base = hd
			stem = hd_path.get_basename()
	var blink_path := stem + "_blink.png"
	if ResourceLoader.exists(blink_path):
		var blink := _load_tex_fast(blink_path)
		if blink != null and blink.get_size() == base.get_size():
			poses["idle_blink"] = blink

func _switch_unit_idle(u: Dictionary, pose_name: String) -> void:
	var poses: Dictionary = u["poses"]
	if not poses.has(pose_name):
		return
	poses["idle"] = poses[pose_name]
	_prepare_idle_art(poses)
	if poses.has("idle_blink") and not is_instance_valid(u["blink_timer"]):
		_start_unit_blink(u)

func _configure_unit_live_idle(u: Dictionary, is_enemy: bool, idx: int, d: Dictionary) -> void:
	var spr: Control = u.get("sprite", null)
	if spr == null or not (spr.material is ShaderMaterial):
		return
	var mat := spr.material as ShaderMaterial
	var brole := String(d.get("bandit_role", ""))
	var st := String(u.get("style", ""))
	var spd := 2.25
	var br := 1.00
	var wind := 0.80
	var face_uv := Vector2(0.50, 0.36)
	if is_enemy:
		match brole:
			"scout":
				spd = 2.65
				br = 1.05
				wind = 1.10
				face_uv = Vector2(0.50, 0.36)
			"leader":
				spd = 2.20
				br = 1.04
				wind = 1.24
				face_uv = Vector2(0.50, 0.36)
			"bruiser":
				spd = 1.96
				br = 1.12
				wind = 1.12
				face_uv = Vector2(0.50, 0.36)
			_:
				if st == "dewata_boss":
					spd = 1.92
					br = 1.04
					wind = 1.08
					face_uv = Vector2(0.404, 0.354)
				elif st == "elite_guard":
					spd = 2.15
					br = 1.04
					wind = 0.96
					face_uv = Vector2(0.478, 0.292)
				elif st == "dora_enemy":
					spd = 2.48
					br = 1.10
					wind = 0.92
					face_uv = Vector2(0.569, 0.338)
				else:
					# Pengawal Gerbang / Istana (spear menjulur di kiri -> wajah di x=0.562, udheng berkibar di kanan!)
					spd = 2.28
					br = 1.04
					wind = 0.94
					face_uv = Vector2(0.562, 0.312)
	else:
		match st:
			"aji":
				spd = 2.02
				br = 1.04
				wind = 1.02 if _arena_bg_id == "pulau_persinggahan" else 0.88
				face_uv = Vector2(0.514, 0.355)
			"sembada":
				spd = 2.22
				br = 0.98
				wind = 1.14 if _arena_bg_id == "pulau_persinggahan" else 0.92
				face_uv = Vector2(0.510, 0.290)
			"dora":
				spd = 2.46
				br = 1.10
				wind = 0.84
				face_uv = Vector2(0.569, 0.338)
	var flipped := (spr is TextureRect) and (spr as TextureRect).flip_h
	var fdir := -1.0 if (is_enemy and not flipped) else 1.0
	var phase := float(idx) * 1.95 + (0.0 if not is_enemy else 0.85) + randf_range(0.0, 0.55)
	mat.set_shader_parameter("facing_dir", fdir)
	mat.set_shader_parameter("idle_face_uv", face_uv)
	mat.set_shader_parameter("idle_mode", 0.0)
	mat.set_shader_parameter("idle_phase", phase)
	mat.set_shader_parameter("idle_speed", spd)
	mat.set_shader_parameter("idle_breath", br)
	mat.set_shader_parameter("idle_wind", 0.0)
	mat.set_shader_parameter("idle_motion", 1.0)
	mat.set_shader_parameter("sprite_detail", 0.34)

func _set_unit_idle_motion(u: Dictionary, active: bool) -> void:
	var spr: Control = u.get("sprite", null)
	if spr == null or not (spr.material is ShaderMaterial):
		return
	var mat := spr.material as ShaderMaterial
	var old_tw: Tween = u.get("idle_motion_tw", null)
	if old_tw != null and old_tw.is_valid():
		old_tw.kill()
	u["idle_motion_tw"] = null
	if not active:
		mat.set_shader_parameter("idle_motion", 0.0)
		return
	var cur_val := float(mat.get_shader_parameter("idle_motion"))
	if absf(cur_val - 1.0) < 0.01:
		mat.set_shader_parameter("idle_motion", 1.0)
		return
	var tw := spr.create_tween()
	tw.tween_method(func(v: float) -> void:
		if is_instance_valid(spr) and spr.material is ShaderMaterial:
			(spr.material as ShaderMaterial).set_shader_parameter("idle_motion", v),
		cur_val, 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	u["idle_motion_tw"] = tw

func _start_unit_blink(u: Dictionary) -> void:
	if not u["poses"].has("idle_blink"):
		return
	var old_tm: Timer = u.get("blink_timer", null)
	if old_tm != null and is_instance_valid(old_tm):
		old_tm.stop()
		old_tm.queue_free()
	var tm := Timer.new()
	tm.name = "BlinkTimer"
	tm.one_shot = true
	tm.timeout.connect(func() -> void: _on_unit_blink(u))
	(u["root"] as Node).add_child(tm)
	u["blink_timer"] = tm
	tm.start(randf_range(1.2, 3.6))

func _on_unit_blink(u: Dictionary) -> void:
	if over or not is_inside_tree() or bool(u.get("dead", false)):
		return
	var tm: Timer = u.get("blink_timer", null)
	if tm == null or not is_instance_valid(tm):
		return
	var spr: TextureRect = u.get("sprite", null) as TextureRect
	if spr != null and is_instance_valid(spr) and u["idle"].is_running() \
			and String(u.get("cur_pose", "idle")) == "idle" and u["poses"].has("idle_blink"):
		var seq := int(u.get("_pose_seq", 0))
		spr.texture = u["poses"]["idle_blink"]
		await _battle_timer(0.11, false, false, false, u["root"]).timeout
		if not is_inside_tree() or over or bool(u.get("dead", false)) or not is_instance_valid(spr):
			return
		if int(u.get("_pose_seq", 0)) == seq and String(u.get("cur_pose", "idle")) == "idle":
			spr.texture = u["poses"]["idle"]
			if randf() < 0.20:
				await _battle_timer(0.14, false, false, false, u["root"]).timeout
				if not is_inside_tree() or over or bool(u.get("dead", false)) or not is_instance_valid(spr):
					return
				if int(u.get("_pose_seq", 0)) == seq and u["idle"].is_running() \
						and String(u.get("cur_pose", "idle")) == "idle" and u["poses"].has("idle_blink"):
					spr.texture = u["poses"]["idle_blink"]
					await _battle_timer(0.09, false, false, false, u["root"]).timeout
					if is_instance_valid(spr) and int(u.get("_pose_seq", 0)) == seq and String(u.get("cur_pose", "idle")) == "idle":
						spr.texture = u["poses"]["idle"]
	if not over and is_inside_tree() and not bool(u.get("dead", false)) and is_instance_valid(tm):
		tm.start(randf_range(2.6, 5.2))

func _slide(u: Dictionary, dx: float, dur: float) -> void:
	var t: Tween = u["root"].create_tween()
	t.tween_property(u["root"], "position", u["home"] + Vector2(dx, 0), dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await t.finished

# Zoom 2D ke titik aksi (pivot panggung digeser ke titik itu).
func _zoom(point: Vector2, z: float, dur: float) -> void:
	stage.pivot_offset = point
	create_tween().tween_property(stage, "scale", Vector2(z, z), dur).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

# Serangan jarak dekat (Skill 3-4 aksara): redup panggung + kamera fokus -> dash bayangan + kamera tracking -> rangkaian tebasan sabit + klimaks.
func _melee_combo(cu: Dictionary, ti: int, power: int, n: int, syls: Array = []) -> void:
	var vfx := _get_vfx()
	var glyphs := _syl_glyphs(syls)
	var eu: Dictionary = enemy_units[ti]
	# CARAKA (3 aksara) tetap memakai rangkaian sprite animasi asli dari tim UI/UX.
	var aji_four: bool = cu["style"] == "aji" and n == 4
	var crimson := Color(1.0, 0.30, 0.15)
	var gold := Color(1.0, 0.84, 0.34)

	# 1. Redup latar mantap + kamera fokus ke perapal + kuda-kuda menghentak mandala merah-emas
	_set_stage_dim(0.64, 0.22)
	_set_guide_dim(true, 0.20)
	_cam_focus(_ucenter(cu), 1.15, 0.26)
	_pose(cu, "charge")
	vfx.spawn_mandala(stage, _uground(cu), 94.0, crimson, gold, 0.88, 0.34, 1.45, glyphs, Game.aksara_font, int(cu["root"].z_index) - 2)
	vfx.spawn_shockwave(fx, _uground(cu), 58.0, gold, 0.42, 0.34, 0.16, 2.2)
	var cg := _orb(_ucenter(cu) + Vector2(0, 12), 54.0, gold)
	cg.scale = Vector2(0.2, 0.2)
	var tk := create_tween().set_parallel(true)
	tk.tween_property(cg, "scale", Vector2(1.45, 1.45), 0.42).set_trans(Tween.TRANS_QUAD)
	tk.tween_property(cu["visual"], "position", Vector2(-14.0, 2.0), 0.42)
	tk.tween_property(cu["visual"], "scale", Vector2(1.11, 0.88), 0.42).set_trans(Tween.TRANS_QUAD)
	tk.tween_property(cu["visual"], "rotation", -0.10, 0.42)
	await tk.finished
	cg.queue_free()

	# 2. Melesat penuh tenaga + kamera meluncur menyusul serangan hingga titik musuh
	var is_spear_dash: bool = (String(cu.get("style", "")) == "sembada")
	_play_sfx("spear" if is_spear_dash else "slash", 0.06)
	vfx.spawn_sparks(fx, _uground(cu), gold, 16, 65.0, 190.0, PI, 1.2, 0.44)
	_cam_focus(_ucenter(eu), 1.18, 0.30)
	_cam_push(4.6, 0.26)
	if aji_four:
		var sprite: TextureRect = cu["sprite"]
		var approach: float = _ucenter(eu).x - sprite.position.x - AJI_SLASH_TIP["slash_low"].x * AJI_SCALE - 34.0
		await _dash_strike(cu, ti, approach)
	else:
		_pose(cu, "atk")
		await _dash_strike(cu, ti)
	cu["visual"].position = Vector2.ZERO
	cu["visual"].scale = Vector2.ONE
	cu["visual"].rotation = 0.0

	# 3. Rangkaian tebasan sabit melengkung + gerak tubuh agresif di tiap hantaman
	var home_e: Vector2 = eu["root"].position
	var hits := 4 if n <= 3 else 6
	var per := int(float(power) / float(hits))
	var slash_angles := [-0.65, 2.48, -1.18, 0.42, 2.85, -0.35]
	for h in hits:
		if enemies[ti]["hp"] <= 0:
			break
		var last := h == hits - 1
		var amt := (power - per * (hits - 1)) if last else per
		var epos: Vector2
		if aji_four:
			epos = await _aji_slash_contact(cu, eu, h, last)
		else:
			_play_sfx(("spear_heavy" if last else "spear") if String(cu.get("style", "")) == "sembada" else "slash", 0.09)
			if cu["style"] == "sembada":
				_pose(cu, "atk_b" if h % 2 == 0 else "atk")
			elif cu["style"] == "aji":
				_pose(cu, "atk" if (h % 2 == 0 or last) else "atk2b")
			if h % 2 == 0 or last:
				_ghost(cu)
			var lunge_off := Vector2(18.0 if last else (12.0 if h % 2 == 0 else -8.0), -18.0 if last else (-6.0 if h % 2 == 0 else 2.0))
			var lunge_rot := 0.20 if last else (0.15 if h % 2 == 0 else -0.12)
			var lunge_sc := Vector2(1.12, 0.90) if last else Vector2(1.06, 0.95)
			_body_squash(cu, lunge_sc, lunge_rot, 0.075, lunge_off)
			epos = _ucenter(eu) + Vector2(randf_range(-16, 16), randf_range(-26, 12))
		var sang: float = slash_angles[h % slash_angles.size()]
		if aji_four:
			sang = -0.95 if h % 2 == 1 else 0.20
		_hit_enemy(ti, maxi(1, amt), false, last)
		var is_spear_hero: bool = (String(cu.get("style", "")) == "sembada")
		if last:
			vfx.spawn_ground_crack(stage, _uground(eu), 96.0, crimson, gold, 0.90, int(eu["root"].z_index) - 1)
			if is_spear_hero:
				var ec := _ucenter(eu)
				var bright_sp := Color(1.0, 0.96, 0.84)
				vfx.spawn_pierce_thrust(fx, ec + Vector2(-165.0, -4.0), ec + Vector2(38.0, -4.0), crimson, bright_sp, 32.0, 0.36)
				vfx.spawn_pierce_thrust(fx, ec + Vector2(-140.0, -44.0), ec + Vector2(32.0, 14.0), gold, bright_sp, 20.0, 0.30)
				vfx.spawn_pierce_thrust(fx, ec + Vector2(-140.0, 36.0), ec + Vector2(32.0, -22.0), crimson, bright_sp, 20.0, 0.30)
				vfx.spawn_shockwave(fx, ec, 68.0, gold, 0.42, 1.0, 0.24, 2.5, 0.86)
			else:
				vfx.spawn_cross_crescent(fx, epos if aji_four else _ucenter(eu), 126.0, crimson, gold)
			vfx.spawn_lightning_bolt(fx, _ucenter(eu) + Vector2(-48.0, -145.0), _uground(eu), gold, Color(1.0, 0.98, 0.86), 6.0, 0.32, h + 1)
			vfx.spawn_mandala(fx, _ucenter(eu), 92.0, crimson, gold, 0.62, 1.0, 2.2)
			vfx.spawn_shockwave(fx, _uground(eu), 82.0, gold, 0.56, 0.34, 0.16, 2.8, 0.85)
			vfx.spawn_sparks(fx, _ucenter(eu), gold, 30, 85.0, 250.0, 0.0, TAU, 0.62)
			_screen_flash(Color(1.0, 0.92, 0.68, 0.24 if aji_four else 0.36))
			_cam_focus(_ucenter(eu), 1.22, 0.14)
			_shake_stage(13.0)
		else:
			var slash_size := 72.0 + float(h) * 6.0 if aji_four else 86.0 + float(h) * 6.0
			if is_spear_hero:
				var sp_angs := [-0.18, 0.14, -0.26, 0.08, 0.22, -0.06]
				var sp_a: float = sp_angs[h % sp_angs.size()]
				var sp_dir := Vector2(cos(sp_a), sin(sp_a))
				vfx.spawn_pierce_thrust(fx, epos - sp_dir * 135.0, epos + sp_dir * 26.0, crimson if h % 2 == 0 else gold, Color(1.0, 0.96, 0.84), 24.0, 0.30)
			else:
				vfx.spawn_crescent_slash(fx, epos, sang, slash_size, crimson if h % 2 == 0 else gold, 21.0 if aji_four else 24.0, 0.34, 2.60)
				if aji_four and h % 2 == 1:
					vfx.spawn_crescent_slash(fx, epos, sang + 1.52, slash_size * 0.86, gold, 16.0, 0.28, 2.25)
			vfx.spawn_sparks(fx, epos, gold if h % 2 == 0 else crimson, 12, 65.0, 185.0, 0.0 if is_spear_hero else sang, 1.0 if is_spear_hero else 1.4, 0.40)
			_shake_stage(3.5 + float(h) * 1.4)
		eu["root"].position.x += 5.0
		await _hitstop(0.17 if last else 0.060)
		await _battle_timer(0.125).timeout

	await _battle_timer(0.28).timeout
	if not aji_four:
		_body_squash(cu, Vector2.ONE, 0.0, 0.24, Vector2.ZERO)
		_set_guide_dim(false, 0.26)
	_cam_reset(0.36)
	_set_stage_dim(0.0, 0.32)
	create_tween().tween_property(eu["root"], "position", home_e, 0.30)

func _aji_slash_contact(cu: Dictionary, eu: Dictionary, beat: int, last: bool) -> Vector2:
	if beat > 0:
		await _body_squash(cu, Vector2(0.98, 1.02), -0.06, 0.10, Vector2(-15, 0)).finished
	var rising := beat % 2 == 1
	var pose_name := "slash_rise" if rising else "slash_low"
	_pose(cu, pose_name)
	_play_sfx("slash", 0.04)
	var visual: Control = cu["visual"]
	var sprite: TextureRect = cu["sprite"]
	var root: Control = cu["root"]
	var blade: Vector2 = sprite.position + AJI_SLASH_TIP[pose_name] * AJI_SCALE
	var lean := 0.15 if rising else -0.06
	var scale_at_hit := Vector2(1.08, 0.96) if last else Vector2(1.03, 0.98)
	var transform_at_hit := Transform2D(lean, scale_at_hit, 0.0, Vector2.ZERO)
	var tip := visual.pivot_offset + transform_at_hit * (blade - visual.pivot_offset)
	var upper_body := _ucenter(eu) - Vector2(7.0, 19.0 if rising else 0.0)
	var rise := clampf(upper_body.y - root.position.y - tip.y, -12.0, 4.0)
	var move := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	move.tween_property(root, "position:x", upper_body.x - tip.x, 0.12)
	move.tween_property(visual, "position", Vector2(0, rise), 0.12)
	move.tween_property(visual, "scale", scale_at_hit, 0.12)
	move.tween_property(visual, "rotation", lean, 0.12)
	await move.finished
	return _aji_sprite_point(cu, AJI_SLASH_TIP[pose_name])

func _aji_sprite_point(cu: Dictionary, point: Vector2) -> Vector2:
	var sprite: TextureRect = cu["sprite"]
	var visual: Control = cu["visual"]
	var root: Control = cu["root"]
	return root.position + visual.get_transform() * (sprite.position + point * AJI_SCALE)

func _aji_slash_retreat(cu: Dictionary) -> void:
	_pose(cu, "charge")
	_ghost(cu)
	var visual: Control = cu["visual"]
	var arc := create_tween().set_trans(Tween.TRANS_SINE)
	arc.tween_property(visual, "position:y", -23.0, 0.14)
	arc.tween_property(visual, "position:y", 0.0, 0.22)
	var retreat := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	retreat.tween_property(cu["root"], "position", cu["home"], 0.36)
	retreat.tween_property(visual, "position:x", 0.0, 0.36)
	retreat.tween_property(visual, "rotation", 0.0, 0.36)
	retreat.tween_property(visual, "scale", Vector2.ONE, 0.36)
	await retreat.finished
	visual.position = Vector2.ZERO
	_pose(cu, "idle")
	cu["idle"].play()

func _hitstop(sec: float) -> void:
	Engine.time_scale = 0.05
	await _battle_timer(sec, true, false, true).timeout
	Engine.time_scale = 1.0

# Melesat mulus berkelanjutan ke depan musuh dengan jejak bayangan pudar halus (tanpa cap kaku!).
func _dash_strike(cu: Dictionary, ti: int, approach_x: float = INF) -> void:
	var eu: Dictionary = enemy_units[ti]
	var er: Control = eu["root"]
	var dest := Vector2(er.position.x - float(cu["w"]) - 50.0, er.position.y + float(eu["h"]) - float(cu["h"]))
	if is_finite(approach_x):
		dest.x = approach_x
	var start: Vector2 = cu["root"].position
	var dash_dur := 0.20
	var tw: Tween = cu["root"].create_tween().set_parallel(true)
	tw.tween_property(cu["root"], "position", dest, dash_dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(cu["visual"], "rotation", 0.16, dash_dur * 0.65).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(cu["visual"], "scale", Vector2(1.08, 0.93), dash_dur * 0.65).set_trans(Tween.TRANS_QUAD)
	for i in 3:
		_battle_timer(float(i) * 0.048, false, false, false, cu["root"]).timeout.connect(func() -> void:
			if is_instance_valid(cu.get("root")):
				_ghost(cu, 0.26 - 0.05 * float(i), 0.19)
		)
	await tw.finished

func _ghost(u: Dictionary, start_alpha: float = 0.42, fade_dur: float = 0.24) -> void:
	# Bayangan afterimage ringan: 1 TextureRect datar dengan blend_add (bebas Control.duplicate() & bebas PORTRAIT_GRADE_SHADER!)
	var src := u["sprite"] as TextureRect
	if src == null or src.texture == null:
		return
	var vis: Control = u["visual"]
	var g := TextureRect.new()
	g.texture = src.texture
	g.flip_h = src.flip_h
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_SCALE
	g.size = src.size
	g.pivot_offset = src.pivot_offset
	g.position = u["root"].position + vis.position + src.position
	g.scale = vis.scale * src.scale
	g.rotation = vis.rotation + src.rotation
	g.z_index = int(u["root"].z_index) - 1
	g.modulate = Color(1.0, 0.62, 0.28, start_alpha)
	g.material = _get_add_mat()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(g)
	var t := g.create_tween()
	t.tween_property(g, "modulate:a", 0.0, fade_dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(g.queue_free)

static func _get_orb_tex() -> GradientTexture2D:
	if _orb_tex_cache == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.0)])
		g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		_orb_tex_cache = GradientTexture2D.new()
		_orb_tex_cache.gradient = g
		_orb_tex_cache.fill = GradientTexture2D.FILL_RADIAL
		_orb_tex_cache.fill_from = Vector2(0.5, 0.5)
		_orb_tex_cache.fill_to = Vector2(1.0, 0.5)
		_orb_tex_cache.width = 64
		_orb_tex_cache.height = 64
	return _orb_tex_cache

func _orb(pos: Vector2, r: float, col: Color) -> TextureRect:
	var o := TextureRect.new()
	o.texture = _get_orb_tex()
	o.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	o.stretch_mode = TextureRect.STRETCH_SCALE
	o.size = Vector2(r * 2.0, r * 2.0)
	o.pivot_offset = Vector2(r, r)
	o.position = pos - Vector2(r, r)
	o.self_modulate = Color(col.r, col.g, col.b, 1.0)
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	o.material = _get_add_mat()
	fx.add_child(o)
	return o


func _tbtn(file: String, center: Vector2, sz: Vector2, cb: Callable) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = load("res://assets/ui/" + file)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.size = sz
	b.position = center - sz / 2.0
	b.pressed.connect(cb)
	UITheme.attach_button_fx(b, 1.05, 0.95, Color.WHITE, false, false)
	b.mouse_entered.connect(func():
		if not b.disabled:
			b.modulate = Color(1.2, 1.1, 0.95))
	b.mouse_exited.connect(func():
		if not b.disabled:
			if b == cast_btn:
				_update_cast_ready_state()
			else:
				b.modulate = Color.WHITE)
	add_child(b)
	return b

func _cap(text: String, center: Vector2) -> void:
	var l := _label(text, 11, Color(1, 0.93, 0.8), center - Vector2(30, 0), Vector2(60, 16))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)

func _glow_tex() -> GradientTexture2D:
	if _glow_cache == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 0.9, 0.5, 0.4), Color(1, 0.8, 0.3, 0.3), Color(1, 0.7, 0.1, 0.0)])
		g.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
		_glow_cache = GradientTexture2D.new()
		_glow_cache.gradient = g
		_glow_cache.fill = GradientTexture2D.FILL_RADIAL
		_glow_cache.fill_from = Vector2(0.5, 0.5)
		_glow_cache.fill_to = Vector2(1.0, 0.5)
		_glow_cache.width = 64
		_glow_cache.height = 64
	return _glow_cache

func _tile_hover(t: Control, on: bool) -> void:
	t.z_index = 20 if on else 0
	var old_tw: Tween = t.get_meta("hover_tw") if t.has_meta("hover_tw") else null
	if old_tw != null and old_tw.is_valid():
		old_tw.kill()
	var tw := t.create_tween()
	tw.tween_property(t, "scale", Vector2(1.12, 1.12) if on else Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD)
	t.set_meta("hover_tw", tw)

func _keris_ghost(tex: Texture2D, ks: Vector2, pos: Vector2, rot: float) -> void:
	var g := TextureRect.new()
	g.texture = tex
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_SCALE
	g.size = ks
	g.pivot_offset = ks / 2.0
	g.position = pos - ks / 2.0
	g.rotation = rot
	g.modulate = Color(1, 0.8, 0.3, 0.6)
	g.material = _get_add_mat()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.add_child(g)
	var t := g.create_tween()
	t.tween_property(g, "modulate:a", 0.0, 0.25)
	t.tween_callback(g.queue_free)

# Serangan 2 aksara (Aji/Dora): pemanggilan Keris Pusaka beraura mandala -> tusukan sabit merah-emas -> spiral langit -> hujaman pamungkas.
func _keris_throw(cu: Dictionary, ti: int, power: int, syls: Array = []) -> void:
	var vfx := _get_vfx()
	var aji: bool = cu["style"] == "aji"
	var glyphs := _syl_glyphs(syls)
	var tex: Texture2D = _load_tex_fast("res://assets/ui/keris.png")
	var ks: Vector2 = tex.get_size() * (114.0 / tex.get_size().y)
	var eu: Dictionary = enemy_units[ti]
	var to: Vector2 = _ucenter(eu)
	var eg: Vector2 = _uground(eu)
	var hand: Vector2 = _ucenter(cu) + Vector2(60, -56)
	if aji:
		hand = _aji_sprite_point(cu, Vector2(414, 265)) + Vector2(26, -31)
	var gold := Color(1.0, 0.84, 0.34)
	var crimson := Color(1.0, 0.32, 0.16)

	var holder := Control.new()
	holder.position = hand
	holder.scale = Vector2(0.18, 0.18)
	holder.modulate.a = 0.0
	fx.add_child(holder)
	var aura := _orb(Vector2.ZERO, 72.0, gold)
	aura.reparent(holder, false)
	aura.position = Vector2(-72, -72)
	var glow := TextureRect.new()
	glow.texture = tex
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.size = ks * 1.28
	glow.position = -glow.size / 2.0
	glow.modulate = Color(1.0, 0.72, 0.26, 0.65)
	glow.material = _get_add_mat()
	holder.add_child(glow)
	var kr := TextureRect.new()
	kr.texture = tex
	kr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kr.stretch_mode = TextureRect.STRETCH_SCALE
	kr.size = ks
	kr.position = -ks / 2.0
	holder.add_child(kr)

	# 1. Mandala panggil di kaki + Keris mewujud dengan kilau bintang & cincin kejut
	vfx.spawn_mandala(stage, _uground(cu), 88.0, crimson, gold, 1.05, 0.34, 1.35, glyphs, Game.aksara_font, int(cu["root"].z_index) - 2)
	vfx.spawn_shockwave(fx, hand, 42.0, gold, 0.34, 1.0, 0.15, 2.2)
	vfx.spawn_star_flare(fx, hand, 46.0, gold, 0.38, true)
	vfx.spawn_sparks(fx, hand, gold, 14, 38.0, 120.0, 0.0, TAU, 0.38)
	_body_squash(cu, Vector2(1.06, 0.94), -0.07, 0.22, Vector2(-6.0, 0.0))
	var t1 := create_tween().set_parallel(true)
	t1.tween_property(holder, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t1.tween_property(holder, "modulate:a", 1.0, 0.22)
	await t1.finished

	# 2. Membidik musuh + kilat kunci target di ujung keris
	var aim_dir := (to - hand).normalized()
	var ang := aim_dir.angle() + PI / 2.0
	var keris_tip := ks * Vector2(-0.38, -0.48)
	var tp := create_tween().set_parallel(true)
	tp.tween_property(aura, "scale", Vector2(1.55, 1.55), 0.32).set_trans(Tween.TRANS_SINE)
	tp.tween_property(glow, "modulate:a", 1.0, 0.22)
	tp.tween_property(holder, "rotation", ang, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tp.finished
	vfx.spawn_star_flare(fx, hand + aim_dir * 42.0, 34.0, Color(1.0, 0.96, 0.78), 0.24, false)
	if aji:
		vfx.spawn_mandala(stage, eg, 61.0, crimson, gold, 0.56, 0.34, 1.15, glyphs, Game.aksara_font, int(eu["root"].z_index) - 2)

	# 3. HIT 1: Dorongan telapak penuh tenaga -> keris melesat menyambar lurus
	if not aji:
		_pose(cu, "atk2b")
		_body_squash(cu, Vector2(0.94, 1.07), 0.10, 0.12, Vector2(18.0, -2.0))
		_play_sfx("slash", 0.05)
	var back: Vector2 = hand - aim_dir * 32.0
	var tw := create_tween()
	tw.tween_property(holder, "position", back, 0.10).set_trans(Tween.TRANS_SINE)
	await tw.finished
	if aji:
		_pose(cu, "atk2b")
		_body_squash(cu, Vector2(0.94, 1.07), 0.10, 0.12, Vector2(18.0, -2.0))
		_play_sfx("slash", 0.05)
	vfx.spawn_shockwave(fx, back, 34.0, crimson, 0.26, 1.0, 0.2, 2.0)
	var first := int(float(power) / 2.0)
	var tl := create_tween()
	var thrust := to - keris_tip.rotated(ang) if aji else to
	tl.tween_property(holder, "position", thrust, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	for i in 6:
		_keris_ghost(tex, ks, holder.position, holder.rotation)
		if i % 2 == 0:
			vfx.spawn_sparks(fx, holder.position, gold, 3, 25.0, 75.0, aim_dir.angle() + PI, 1.1, 0.26)
		await _battle_timer(0.032).timeout
	if tl.is_running():
		await tl.finished
	if enemies[ti]["hp"] > 0:
		_hit_enemy(ti, maxi(1, first))
	_play_sfx("slash", 0.08)
	_screen_flash(Color(1.0, 0.76, 0.36, 0.15 if aji else 0.34))
	vfx.spawn_crescent_slash(fx, to, aim_dir.angle(), 102.0, crimson, 22.0, 0.32)
	vfx.spawn_shockwave(fx, to, 54.0, gold, 0.36, 1.0, 0.18, 2.4)
	vfx.spawn_sparks(fx, to, gold, 18, 70.0, 210.0, aim_dir.angle(), 1.6, 0.42)
	_shake_stage(6.0)
	await _hitstop(0.055)
	_body_squash(cu, Vector2.ONE, 0.0, 0.16, Vector2(6.0, 0.0))

	# 4. HIT 2: Keris melesat spiral ke langit sambil mengunci mandala sasaran di bawah musuh
	var up: Vector2 = to + Vector2(0.0 if aji else -18.0, -162.0)
	vfx.spawn_mandala(stage, eg, 84.0, crimson, gold, 0.85, 0.34, 1.9, glyphs, Game.aksara_font, int(eu["root"].z_index) - 2)
	var ts := create_tween().set_parallel(true)
	ts.tween_property(holder, "position", up, 0.44).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	ts.tween_property(holder, "rotation", holder.rotation + TAU * 2.0, 0.44).set_trans(Tween.TRANS_SINE)
	ts.tween_property(glow, "modulate:a", 1.0, 0.25)
	for i in 6:
		_keris_ghost(tex, ks, holder.position, holder.rotation)
		vfx.spawn_sparks(fx, holder.position, gold, 2, 18.0, 56.0, 0.0, TAU, 0.28)
		await _battle_timer(0.068).timeout
	if ts.is_running():
		await ts.finished
	holder.rotation = fposmod(holder.rotation, TAU)
	var taim := create_tween()
	taim.tween_property(holder, "rotation", PI, 0.10)
	await taim.finished
	vfx.spawn_star_flare(fx, up, 52.0, Color(1.0, 0.96, 0.72), 0.28, true)
	await _battle_timer(0.08).timeout

	# Hujaman vertikal menghancurkan sasaran
	_play_sfx("slash", 0.02)
	var td := create_tween()
	var dive := to - keris_tip.rotated(PI) if aji else to
	td.tween_property(holder, "position", dive, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	for i in 4:
		_keris_ghost(tex, ks, holder.position, holder.rotation)
		await _battle_timer(0.036).timeout
	if td.is_running():
		await td.finished
	if enemies[ti]["hp"] > 0:
		_hit_enemy(ti, maxi(1, power - first))
	_screen_flash(Color(1.0, 0.84, 0.40, 0.28 if aji else 0.50))
	_zoom(to, 1.10 if aji else 1.16, 0.09)
	vfx.spawn_ground_crack(stage, eg, 94.0, crimson, gold, 0.78, int(eu["root"].z_index) - 1)
	vfx.spawn_celestial_beam(fx, up + Vector2(0, -40), eg + Vector2(0, 12), 58.0, crimson, Color(1.0, 0.96, 0.78), 0.38)
	vfx.spawn_lightning_bolt(fx, up + Vector2(8.0, -40.0), eg, gold, Color(1.0, 0.99, 0.88), 6.5, 0.28, ti * 7 + 5)
	vfx.spawn_cross_crescent(fx, to, 122.0, crimson, gold)
	vfx.spawn_shockwave(fx, eg, 80.0, gold, 0.50, 0.34, 0.15, 2.9, 0.85)
	vfx.spawn_shockwave(fx, to, 62.0, crimson, 0.42, 1.0, 0.16, 2.4, 0.70)
	vfx.spawn_sparks(fx, to, gold, 30, 85.0, 250.0, 0.0, TAU, 0.54)
	_rumble(12.0, 6)
	await _hitstop(0.10)
	create_tween().tween_property(stage, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_SINE)

	# 5. Keris lenyap anggun menjadi percikan emas
	var tf := create_tween().set_parallel(true)
	tf.tween_property(holder, "modulate:a", 0.0, 0.24)
	tf.tween_property(holder, "scale", Vector2(1.45, 1.45), 0.24)
	tf.chain().tween_callback(holder.queue_free)
	await _battle_timer(0.24).timeout

func _cast_pose(kind: String, n: int, style: String) -> String:
	if style == "sembada":
		if kind == "serang":
			return "charge" if (n >= 3 and n < 5) else "atk2a"
		if kind == "pulih":
			return "heal"
		if kind == "pusaka":
			return "atk2a"
		return "charge"   # lindung
	if style == "dora" or style == "dora_enemy":
		if kind == "serang":
			return "charge" if n >= 3 else "atk2a"
		if kind == "pulih" or kind == "pusaka":
			return "heal"
		return "hit"
	if kind == "serang":
		return "atk2a" if n < 3 else ("charge" if n < 5 else "fly")
	if kind == "pulih" or kind == "pusaka":
		return "fly"
	return "heal"   # lindung

# Spesial 5 aksara (Aji): gerhana panggung + mandala ganda aksara + siluet wayang agung -> bola surya melesat ke langit.
func _wayang_charge(cu: Dictionary, syls: Array, backdrop: Control) -> void:
	var vfx := _get_vfx()
	var glyphs := _syl_glyphs(syls)
	var gold := Color(1.0, 0.84, 0.34)
	var bright := Color(1.0, 0.96, 0.72)

	# 1. Kuda-kuda singkat -> gong sakral + melayang agung dengan gelombang kejut emas
	_play_sfx("pusaka_charge", 0.0)
	_pose(cu, "charge")
	await _body_squash(cu, Vector2(1.12, 0.86), 0.0, 0.14).finished
	_pose(cu, "fly")
	_body_squash(cu, Vector2(0.96, 1.05), 0.0, 0.36, Vector2(0.0, -52.0))
	_zoom(_ucenter(cu) + Vector2(80.0, -24.0), 1.14, 0.42)
	_cam_push(4.6, 0.5)

	create_tween().tween_property(backdrop, "modulate:a", 1.0, 0.46).set_trans(Tween.TRANS_SINE)

	# Mandala ganda berputar berlawanan + 2 cincin kenaikan emas + kilat halus
	var center: Vector2 = _ucenter(cu) + Vector2(0, -56)
	vfx.spawn_mandala(stage, _uground(cu), 158.0, gold, bright, 1.80, 0.34, 0.85, glyphs, Game.aksara_font, int(cu["root"].z_index) - 2)
	vfx.spawn_mandala(stage, center, 150.0, Color(1.0, 0.64, 0.22), bright, 1.60, 1.0, -0.70, glyphs, Game.aksara_font, int(cu["root"].z_index) - 2)
	vfx.spawn_shockwave(fx, _uground(cu), 90.0, gold, 0.54, 0.34, 0.16, 2.9, 0.84)
	vfx.spawn_rising_ring(fx, _uground(cu), 170.0, 108.0, gold, 0.78, 0.05)
	vfx.spawn_rising_ring(fx, _uground(cu), 185.0, 92.0, bright, 0.82, 0.22)

	var wf: Texture2D = _load_tex_fast("res://assets/ui/wayang_fill.png")
	var wl: Texture2D = _load_tex_fast("res://assets/ui/wayang_line.png")
	var ws: Vector2 = wf.get_size() * (356.0 / wf.get_size().y)
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = center
	holder.scale = Vector2(0.65, 0.65)
	holder.modulate.a = 0.0
	holder.z_index = int(cu["root"].z_index) - 1
	stage.add_child(holder)
	for part in [[wf, Color(1.0, 0.72, 0.22, 0.66)], [wl, Color(1.0, 0.96, 0.74, 1.0)]]:
		var wtr := TextureRect.new()
		wtr.texture = part[0]
		wtr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		wtr.stretch_mode = TextureRect.STRETCH_SCALE
		wtr.size = ws
		wtr.position = -ws / 2.0
		wtr.modulate = part[1]
		wtr.material = _get_add_mat()
		wtr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(wtr)
	var ta := create_tween().set_parallel(true)
	ta.tween_property(holder, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ta.tween_property(holder, "modulate:a", 1.0, 0.34)
	vfx.spawn_sparks(fx, center, gold, 22, 70.0, 210.0, 0.0, TAU, 0.58)
	await _battle_timer(0.45, false).timeout

	# Denyut energi wayang + kilau mahkota di atas kepala (wajah Aji Saka tetap jernih!)
	var tpul := create_tween()
	tpul.tween_property(holder, "scale", Vector2(1.08, 1.08), 0.28).set_trans(Tween.TRANS_SINE)
	tpul.tween_property(holder, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_SINE)
	vfx.spawn_star_flare(fx, center + Vector2(0, -112), 46.0, bright, 0.46, true)
	await _battle_timer(0.54, false).timeout

	# 2. Siluet wayang melebur menjadi Bola Surya Pusaka di atas kepala Aji Saka (tidak menutupi wajah)
	var top: Vector2 = _ucenter(cu) + Vector2(0, -(float(cu["h"]) * 0.5) - 134.0)
	var orb := _orb(top, 52.0, gold)
	orb.scale = Vector2(0.1, 0.1)
	var core_orb := _orb(top, 28.0, bright)
	core_orb.scale = Vector2(0.1, 0.1)
	var tc := create_tween().set_parallel(true)
	tc.tween_property(holder, "position", top, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tc.tween_property(holder, "scale", Vector2(0.18, 0.18), 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tc.tween_property(holder, "modulate:a", 0.0, 0.42)
	tc.tween_property(orb, "scale", Vector2(1.45, 1.45), 0.42).set_trans(Tween.TRANS_QUAD)
	tc.tween_property(core_orb, "scale", Vector2(1.25, 1.25), 0.42).set_trans(Tween.TRANS_QUAD)
	await tc.finished
	holder.queue_free()
	vfx.spawn_shockwave(fx, top, 46.0, bright, 0.36, 1.0, 0.2, 2.4)
	vfx.spawn_star_flare(fx, top, 48.0, bright, 0.36, true)
	await _battle_timer(0.14, false).timeout

	# 3. Bola Surya melesat menembus langit dengan pilar cahaya & sambaran petir emas
	_play_sfx("pusaka_launch", 0.0)
	vfx.spawn_celestial_beam(fx, Vector2(top.x, -160.0), top + Vector2(0, 20.0), 74.0, gold, bright, 0.48)
	vfx.spawn_lightning_bolt(fx, top + Vector2(0, 12.0), Vector2(top.x, -80.0), gold, bright, 6.0, 0.26, 21)
	var tu := create_tween().set_parallel(true)
	tu.tween_property(orb, "position", Vector2(top.x - 64.0, -260.0), 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tu.tween_property(core_orb, "position", Vector2(top.x - 36.0, -232.0), 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	for i in 6:
		vfx.spawn_sparks(fx, orb.position + Vector2(64, 64), gold, 4, 24.0, 88.0, PI * 0.5, 1.4, 0.34)
		await _battle_timer(0.055, false).timeout
	if tu.is_running():
		await tu.finished
	orb.queue_free()
	core_orb.queue_free()
	await create_tween().tween_property(stage, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_SINE).finished

func _mark_wayang_targets(alive: Array[int], glyphs: PackedStringArray, duration := 1.46, stagger := 0.36) -> void:
	var vfx := _get_vfx()
	var gold := Color(1.0, 0.84, 0.34)
	for beat in alive.size():
		var i := alive[beat]
		var eu: Dictionary = enemy_units[i]
		var ground := _uground(eu)
		vfx.spawn_mandala(stage, ground, 88.0, Color(1.0, 0.38, 0.16), gold, duration + float(beat) * stagger, 0.34, 1.32, glyphs, Game.aksara_font, int(eu["root"].z_index) - 2)
		vfx.spawn_rising_ring(fx, ground, 70.0, 58.0, gold, 0.44)

func _aji_wayang_strike(cu: Dictionary, syls: Array, amount: int, pusaka: bool, hanacaraka: bool = false) -> void:
	var vfx := _get_vfx()
	var glyphs := _syl_glyphs(syls)
	var alive: Array[int] = []
	for i in enemy_units.size():
		if enemies[i]["hp"] > 0:
			alive.append(i)
	var hidden_hud: Array[Control] = []
	var markers: Array[CanvasItem] = []
	if hanacaraka:
		var art := {}
		for key in HANACARAKA_ART:
			art[key] = _load_tex_fast(HANACARAKA_ART[key])
		if not art.values().has(null):
			for child in get_children():
				if child is Control and child.visible and child != stage and child != _pause_button and child != pause_ov:
					hidden_hud.append(child)
					child.hide()
			for unit in party_units + enemy_units:
				var marker: CanvasItem = unit["marker"]
				marker.self_modulate.a = 0.0
				markers.append(marker)
			var targets: Array[Dictionary] = []
			for i in alive:
				var unit: Dictionary = enemy_units[i]
				targets.append(unit)
				if unit["style"] == "dewata_boss" and enemies[i]["phase"] == 1:
					art["reaction"] = _load_tex_fast(PRABU_REACTION)
			var hana_script := _load_script_fast(PATH_HANACARAKA)
			var cinema := hana_script.new() as Control
			add_child(cinema)
			move_child(cinema, pause_ov.get_index())
			# Vignette tetap menutup viewport saat kamera menggeser panggung.
			_arena_vignette.reparent(self, false)
			var mark_targets := _mark_wayang_targets.bind(alive, glyphs, 1.51, 0.11)
			cinema.released.connect(func():
				_wayang_release(cu)
				vfx.spawn_mandala(stage, _uground(cu), 96.0, Color(1.0, 0.84, 0.34), Color(1.0, 0.96, 0.78), 1.45, 0.34, 1.15, glyphs, Game.aksara_font, int(cu["root"].z_index) - 1))
			cinema.impact.connect(func(beat: int, contact: Vector2, direction: Vector2):
				_hanacaraka_impact(alive[beat], amount, beat == alive.size() - 1, contact, direction))
			cinema.returning.connect(_finish_wayang_pose.bind(cu))
			await cinema.play(stage, cu, art, glyphs, Game.aksara_font, vfx, _am, mark_targets, fx, _get_cutin_font(), targets)
			stage.pivot_offset = Vector2.ZERO
			_cam_rest_pos = Vector2.ZERO
			cinema.queue_free()
			_arena_vignette.reparent(stage, false)
			for control in hidden_hud:
				control.show()
			for marker in markers:
				marker.self_modulate.a = 1.0
			return

	# Ordinary wayang casts and the missing-art fallback keep their short timing.
	var backdrop := vfx.create_wayang_backdrop(stage)
	await _wayang_charge(cu, syls, backdrop)
	_mark_wayang_targets(alive, glyphs)
	await _battle_timer(0.28, false).timeout
	var impact_stage_position := stage.position
	var sky := -110.0
	_wayang_release(cu)
	var gold := Color(1.0, 0.84, 0.34)
	var bright := Color(1.0, 0.96, 0.78)
	for beat in alive.size():
		var i := alive[beat]
		var eu: Dictionary = enemy_units[i]
		var point := _ucenter(eu)
		var last := beat == alive.size() - 1
		var strength := (1.0 if pusaka else 0.84) if last else 0.78
		var origin := Vector2(point.x - 86.0, sky)
		var radius := 46.0 + strength * 28.0
		var orb := _orb(origin, radius, gold)
		var core_orb := _orb(origin, radius * 0.54, bright)
		var drop_dur := 0.22
		var drop := orb.create_tween().set_parallel(true)
		drop.tween_property(orb, "position", point - Vector2.ONE * radius, drop_dur).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		drop.tween_property(core_orb, "position", point - Vector2.ONE * (radius * 0.54), drop_dur).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		vfx.spawn_celestial_beam(fx, origin, point, 34.0 + strength * 18.0, gold, bright, drop_dur + 0.14, 0.62, 0, true)
		for trail in 3:
			await _battle_timer((drop_dur / 3.2), false).timeout
			var cur_p := orb.position + Vector2.ONE * radius
			vfx.spawn_sparks(fx, cur_p, gold, 7, 42.0, 145.0, -PI * 0.55, 1.1, 0.36)
		if drop.is_running():
			await drop.finished
		orb.queue_free()
		core_orb.queue_free()
		await _wayang_impact(i, amount, pusaka, last, impact_stage_position)
		await _battle_timer(0.34 if last else 0.14, false).timeout
	_finish_wayang_pose(cu)
	var restore := create_tween().set_parallel(true)
	restore.tween_property(stage, "scale", Vector2.ONE, 0.39).set_trans(Tween.TRANS_SINE)
	restore.tween_property(stage, "position", Vector2.ZERO, 0.39).set_trans(Tween.TRANS_SINE)
	restore.tween_property(backdrop, "modulate:a", 0.0, 0.39).set_trans(Tween.TRANS_SINE)
	await restore.finished
	stage.pivot_offset = Vector2.ZERO
	_cam_rest_pos = Vector2.ZERO
	backdrop.queue_free()

func _wayang_release(cu: Dictionary) -> void:
	_pose(cu, "atk2b")
	_body_squash(cu, Vector2(0.95, 1.06), 0.08, 0.14, Vector2(8.0, 0.0))

func _finish_wayang_pose(cu: Dictionary) -> void:
	_rumble_seq += 1
	if _shake_tw != null and _shake_tw.is_valid():
		_shake_tw.kill()
	_body_squash(cu, Vector2.ONE, 0.0, 0.24, Vector2.ZERO)

func _hanacaraka_impact(i: int, amount: int, last: bool, point: Vector2, direction: Vector2) -> void:
	var vfx := _get_vfx()
	var unit: Dictionary = enemy_units[i]
	var foot := _uground(unit)
	var behind := int(unit["root"].z_index) - 3
	var gold := Color("ffb637")
	var ivory := Color("fff8ce")
	var ember := Color("ed5119")
	var screen := stage.get_global_transform_with_canvas() * point
	_play_sfx("ultimate" if last else "pusaka_launch", 0.02)
	if last:
		_play_sfx("gong", 0.03)
	vfx.spawn_climax_screen_fx(self, screen / get_viewport_rect().size, last)
	# Keep the luminous column behind the silhouette throughout the recoil.
	var line_start := point - direction * 675.0
	var line_end := point + direction * 105.0
	vfx.spawn_celestial_beam(stage, line_start, line_end, 86.0, gold, ivory, 0.49, 0.94, behind, true)
	vfx.spawn_celestial_beam(stage, line_start, line_end, 35.0, ivory, Color.WHITE, 0.31, 0.95, behind, true)
	vfx.spawn_ground_crack(stage, foot, 110.0, ember, ivory, 0.89, behind)
	vfx.spawn_shockwave(fx, foot, 77.0, gold, 0.52, 0.23, 0.12, 3.1, 0.81)
	vfx.spawn_shockwave(fx, point, 52.0, ivory, 0.35, 1.0, 0.09, 2.5, 0.61)
	vfx.spawn_sparks(fx, foot, gold, 34 if last else 21, 68.0, 243.0, -PI * 0.5, 2.95, 0.55)
	vfx.spawn_radial_speedlines(fx, point, gold, 24 if last else 15, 99.0, 358.0, 0.30)
	_hit_enemy(i, amount, false, true)
	await _hitstop(0.10 if last else 0.052)

func _wayang_impact(i: int, amount: int, pusaka: bool, last: bool, impact_stage_position: Vector2) -> void:
	var vfx := _get_vfx()
	var eu: Dictionary = enemy_units[i]
	var point := _ucenter(eu)
	var ground := _uground(eu)
	var sky := -110.0
	var strength := (1.0 if pusaka else 0.84) if last else 0.78
	var origin := Vector2(point.x - 86.0, sky)
	var gold := Color(1.0, 0.84, 0.34)
	var bright := Color(1.0, 0.96, 0.78)
	var crimson := Color(1.0, 0.34, 0.14)
	if last and pusaka:
		_play_sfx("ultimate", 0.0)
	else:
		_play_sfx("pusaka_launch" if pusaka else "ultimate", 0.04)
	_zoom(point, 1.18 if last else 1.11, 0.09)
	_screen_flash(Color(1.0, 0.90, 0.56, (0.40 if last else 0.24) if pusaka else 0.28))
	var beam_outer_w := 70.0 + strength * 42.0
	var beam_core_w := 28.0 + strength * 18.0
	vfx.spawn_celestial_beam(fx, Vector2(point.x, sky - 60.0), ground + Vector2(0, 18), beam_outer_w, gold, bright, 0.96 if last else 0.72, 0.90, 0, true, 0.14, 0.22)
	vfx.spawn_celestial_beam(fx, Vector2(point.x, sky - 60.0), ground + Vector2(0, 18), beam_core_w, bright, Color(1.0, 1.0, 0.96), 0.78 if last else 0.58, 0.84, 0, true, 0.14, 0.22)
	vfx.spawn_lightning_bolt(fx, origin, ground, gold, Color(1.0, 1.0, 0.94), 6.0 + strength * 4.8, 0.40, i * 11 + 3)
	vfx.spawn_lightning_bolt(fx, Vector2(point.x + 62.0, sky + 10.0), point + Vector2(0, 10.0), crimson, bright, 4.8 + strength * 2.8, 0.34, i * 17 + 7)
	if last:
		vfx.spawn_lightning_bolt(fx, Vector2(point.x - 48.0, sky + 20.0), ground + Vector2(18.0, 0.0), gold, bright, 5.6, 0.34, i * 23 + 11)
	vfx.spawn_cross_crescent(fx, point, 118.0 + strength * 38.0, crimson, gold)
	vfx.spawn_star_flare(fx, point, 72.0 + strength * 36.0, bright, 0.56 if last else 0.42, true)
	vfx.spawn_ground_crack(stage, ground, 94.0 + strength * 46.0, crimson, bright, 1.05 if last else 0.84, int(eu["root"].z_index) - 1)
	vfx.spawn_shockwave(fx, ground, 72.0 + strength * 46.0, gold, 0.64, 0.34, 0.16, 3.2, 0.92)
	vfx.spawn_shockwave(fx, point, 60.0 + strength * 36.0, bright, 0.56, 1.0, 0.16, 2.8, 0.82)
	vfx.spawn_shockwave(fx, point, 48.0 + strength * 28.0, crimson, 0.46, 1.0, 0.20, 2.4, 0.74)
	vfx.spawn_rising_ring(fx, ground, 180.0, 78.0 + strength * 26.0, gold, 0.64, 0.03)
	vfx.spawn_sparks(fx, point, gold, 32 + int(strength * 22.0), 105.0, 315.0, 0.0, TAU, 0.72)
	_hit_enemy(i, amount, false, true)
	_rumble(20.0 if last else 11.5, 8 if last else 4, impact_stage_position)
	await _hitstop(0.16 if last else 0.07)

func _shadow_tex() -> GradientTexture2D:
	if _shadow_cache == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.05, 0.03, 0.015, 0.64), Color(0.05, 0.03, 0.015, 0.28), Color(0.05, 0.03, 0.015, 0.0)])
		g.offsets = PackedFloat32Array([0.0, 0.52, 1.0])
		_shadow_cache = GradientTexture2D.new()
		_shadow_cache.gradient = g
		_shadow_cache.fill = GradientTexture2D.FILL_RADIAL
		_shadow_cache.fill_from = Vector2(0.5, 0.5)
		_shadow_cache.fill_to = Vector2(1.0, 0.5)
		_shadow_cache.width = 64
		_shadow_cache.height = 64
	return _shadow_cache

# Guncangan layar bertahap (meredup) tetap berpusat pada posisi kamera aktif (_cam_rest_pos / rest).
func _rumble(amp: float, steps: int, rest := Vector2(INF, INF)) -> void:
	_rumble_seq += 1
	var my_seq := _rumble_seq
	for i in steps:
		if my_seq != _rumble_seq or not is_inside_tree():
			return
		_shake_stage(amp * (1.0 - float(i) / float(steps)) + 2.0, rest)
		await _battle_timer(0.05).timeout

# Bola energi & pilar surgawi jatuh dari luar layar ke satu musuh, lalu benturan besar + guncangan.
func _energy_drop(ti: int, amt: int) -> void:
	var vfx := _get_vfx()
	var gold := Color(1.0, 0.84, 0.34)
	var bright := Color(1.0, 0.98, 0.84)
	var eu: Dictionary = enemy_units[ti]
	var c: Vector2 = _ucenter(eu)
	var gpos: Vector2 = _uground(eu)
	var warn := _orb(gpos, 56.0, gold)
	warn.scale = Vector2(1.8, 0.55)
	warn.modulate.a = 0.0
	create_tween().tween_property(warn, "modulate:a", 0.85, 0.20)
	var orb := _orb(Vector2(c.x, -180.0), 70.0, gold)
	orb.scale = Vector2(1.7, 1.7)
	var t := create_tween()
	t.tween_property(orb, "position", c - Vector2(70, 70), 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	for i in 4:
		vfx.spawn_sparks(fx, orb.position + Vector2(70, 70), gold, 4, 24.0, 82.0, -PI * 0.5, 1.4, 0.26)
		await _battle_timer(0.055).timeout
	if t.is_running():
		await t.finished
	orb.queue_free()
	warn.queue_free()
	_screen_flash(Color(1.0, 0.88, 0.50, 0.38))
	vfx.spawn_ground_crack(stage, gpos, 106.0, Color(1.0, 0.44, 0.14), bright, 0.88, int(eu["root"].z_index) - 1)
	vfx.spawn_celestial_beam(fx, Vector2(c.x, -140.0), gpos + Vector2(0, 18.0), 90.0, Color(1.0, 0.68, 0.18), bright, 0.68, 0.95)
	vfx.spawn_lightning_bolt(fx, Vector2(c.x - 16.0, -40.0), gpos, gold, Color(1.0, 0.99, 0.90), 8.5, 0.32, ti * 11 + 3)
	vfx.spawn_lightning_bolt(fx, Vector2(c.x + 22.0, -40.0), c + Vector2(0, 14.0), Color(1.0, 0.42, 0.16), bright, 5.5, 0.28, ti * 17 + 7)
	vfx.spawn_cross_crescent(fx, c, 114.0, Color(0.98, 0.28, 0.12), gold)
	vfx.spawn_shockwave(fx, gpos, 86.0, gold, 0.56, 0.34, 0.16, 2.9, 0.84)
	vfx.spawn_shockwave(fx, c, 68.0, bright, 0.50, 1.0, 0.16, 2.6, 0.66)
	vfx.spawn_sparks(fx, c, gold, 34, 90.0, 260.0, 0.0, TAU, 0.64)
	if enemies[ti]["hp"] > 0 and amt > 0:
		_hit_enemy(ti, maxi(1, amt))
	_rumble(20.0, 7)
	await _battle_timer(0.38).timeout

func _spear_node(pos: Vector2, rot: float) -> TextureRect:
	var tex: Texture2D = _load_tex_fast(SEM_DIR + "spear.png")
	var sz: Vector2 = tex.get_size() * (150.0 / tex.get_size().x)
	var s := TextureRect.new()
	s.texture = tex
	s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s.stretch_mode = TextureRect.STRETCH_SCALE
	s.size = sz
	s.pivot_offset = sz / 2.0
	s.position = pos - sz / 2.0
	s.rotation = rot
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.add_child(s)
	return s

func _spear_ghost(tex: Texture2D, sz: Vector2, pos: Vector2, rot: float, col := Color(1.0, 0.78, 0.30, 0.56)) -> void:
	var g := TextureRect.new()
	g.texture = tex
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_SCALE
	g.size = sz
	g.pivot_offset = sz / 2.0
	g.position = pos - sz / 2.0
	g.rotation = rot
	g.modulate = col
	g.material = _get_add_mat()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.add_child(g)
	var t := g.create_tween()
	t.tween_property(g, "modulate:a", 0.0, 0.22)
	t.tween_callback(g.queue_free)

# Sembada: 2 aksara (Basic Attack tombak cepat & rapi) atau 5 aksara (tombak menancap + segel mandala -> pilar energi langit!).
func _spear_throw(cu: Dictionary, ti: int, power: int, big: bool, syls: Array = []) -> void:
	var vfx := _get_vfx()
	var glyphs := _syl_glyphs(syls)
	var gold := Color(1.0, 0.84, 0.34)
	var crimson := Color(1.0, 0.36, 0.16)
	var bright := Color(1.0, 0.96, 0.78)
	var eu: Dictionary = enemy_units[ti]
	var to: Vector2 = _ucenter(eu)
	var eg: Vector2 = _uground(eu)
	var hand: Vector2 = _ucenter(cu) + Vector2(50, -36)
	var aim_ang := atan2(to.y - hand.y, to.x - hand.x)

	# 1. Redup latar mantap + kamera fokus Sembada + kuda-kuda angkat tombak
	_set_stage_dim(0.68 if big else 0.54, 0.22)
	_cam_focus(_ucenter(cu), 1.15 if big else 1.12, 0.26)
	_pose(cu, "atk2a")
	if big:
		vfx.spawn_mandala(stage, _uground(cu), 96.0, crimson, gold, 1.15, 0.34, 1.35, glyphs, Game.aksara_font, int(cu["root"].z_index) - 2)
		vfx.spawn_rising_ring(fx, _uground(cu), 120.0, 68.0, gold, 0.58, 0.0)
	vfx.spawn_star_flare(fx, hand, 44.0 if big else 32.0, bright, 0.34, big)
	await _body_squash(cu, Vector2(1.08, 0.91), -0.08, 0.28, Vector2(-8.0, 0.0)).finished

	# 2. Lontaran tombak beraura + kamera menyusul laju tombak sampai target!
	_pose(cu, "atk2b")
	_body_squash(cu, Vector2(0.94, 1.07), 0.10, 0.16, Vector2(16.0, -2.0))
	_play_sfx("spear_heavy" if big else "spear", 0.04)
	_cam_focus(to, 1.18 if big else 1.15, 0.30)
	vfx.spawn_shockwave(fx, hand, 42.0 if big else 32.0, gold, 0.34, 1.0, 0.2, 2.2, 0.75)
	var sp := _spear_node(hand, aim_ang)
	var sp_tex: Texture2D = sp.texture
	var sp_sz: Vector2 = sp.size
	var tl := create_tween()
	tl.tween_property(sp, "position", to - sp_sz / 2.0, 0.30 if not big else 0.34).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	var steps := 5 if big else 4
	for i in steps:
		_spear_ghost(sp_tex, sp_sz, sp.position + sp_sz * 0.5, aim_ang)
		vfx.spawn_sparks(fx, sp.position + sp_sz * 0.5, gold, 4 if big else 3, 25.0, 90.0, aim_ang + PI, 0.9, 0.32)
		await _battle_timer(0.056, false).timeout
	if tl.is_running():
		await tl.finished

	# 3. Hujaman & Tancap (ramping & tajam untuk Basic Attack, dahsyat untuk 5 aksara!)
	var first := int(float(power) * 0.3) if big else power
	if enemies[ti]["hp"] > 0:
		_hit_enemy(ti, maxi(1, first), false, false)
	var sp_dir := Vector2(cos(aim_ang), sin(aim_ang))
	vfx.spawn_pierce_thrust(fx, to - sp_dir * 145.0, to + sp_dir * 10.0, crimson if big else gold, bright, 26.0 if big else 16.0, 0.32)
	if big:
		vfx.spawn_shockwave(fx, to, 62.0, crimson, 0.38, 1.0, 0.22, 2.4, 0.84)
		vfx.spawn_sparks(fx, to, gold, 20, 75.0, 225.0, aim_ang, 1.0, 0.42)
	else:
		vfx.spawn_sparks(fx, to, gold, 12, 65.0, 165.0, aim_ang, 0.85, 0.34)
	_shake_stage(8.5 if big else 5.0)
	await _hitstop(0.085 if big else 0.065)
	sp.position += Vector2(-8, 0)
	_body_squash(cu, Vector2.ONE, 0.0, 0.22, Vector2.ZERO)

	if not big:
		await _battle_timer(0.32, false).timeout
		var tf := create_tween()
		tf.tween_property(sp, "modulate:a", 0.0, 0.24)
		tf.tween_callback(sp.queue_free)
		_cam_reset(0.34)
		_set_stage_dim(0.0, 0.30)
		return

	# 4. Khusus 5 Aksara: Segel penghakiman mengunci musuh -> Pilar Langit menghujam tombak!
	vfx.spawn_mandala(stage, eg, 110.0, crimson, gold, 1.10, 0.34, 1.85, glyphs, Game.aksara_font, int(eu["root"].z_index) - 2)
	vfx.spawn_rising_ring(fx, eg, 155.0, 74.0, gold, 0.58, 0.0)
	_play_sfx("pusaka_launch", 0.0)
	await _battle_timer(0.40, false).timeout
	_play_sfx("ultimate", 0.0)
	_cam_focus(to, 1.22, 0.16)
	await _energy_drop(ti, power - first)
	var tf2 := create_tween()
	tf2.tween_property(sp, "modulate:a", 0.0, 0.26)
	tf2.tween_callback(sp.queue_free)
	_cam_reset(0.36)
	_set_stage_dim(0.0, 0.32)

# Sembada (Sabda Pusaka): tombak menyala melesat tegak lurus membelah langit dengan pilar cahaya & petir!
func _spear_up(cu: Dictionary) -> void:
	var vfx := _get_vfx()
	var gold := Color(1.0, 0.84, 0.34)
	var bright := Color(1.0, 0.98, 0.84)
	var crimson := Color(1.0, 0.36, 0.16)
	_play_sfx("pusaka_charge", 0.0)
	_pose(cu, "atk2a")
	vfx.spawn_mandala(stage, _uground(cu), 134.0, crimson, gold, 1.05, 0.34, 1.30, PackedStringArray(), null, int(cu["root"].z_index) - 2)
	vfx.spawn_rising_ring(fx, _uground(cu), 160.0, 88.0, gold, 0.62, 0.0)
	vfx.spawn_rising_ring(fx, _uground(cu), 175.0, 74.0, bright, 0.66, 0.14)
	await _body_squash(cu, Vector2(1.10, 0.88), -0.08, 0.28, Vector2(-6.0, 0.0)).finished
	_pose(cu, "atk2b")
	_body_squash(cu, Vector2(0.94, 1.08), 0.06, 0.16, Vector2(6.0, -14.0))
	_play_sfx("spear_heavy", 0.0)
	var hand: Vector2 = _ucenter(cu) + Vector2(44, -44)
	var sp := _spear_node(hand, -PI / 2.0)
	var sp_tex: Texture2D = sp.texture
	var sp_sz: Vector2 = sp.size
	vfx.spawn_star_flare(fx, hand, 62.0, bright, 0.36, true)
	vfx.spawn_celestial_beam(fx, Vector2(hand.x, -160.0), hand + Vector2(0, 24.0), 68.0, gold, bright, 0.54, 0.88, 0, true)
	vfx.spawn_lightning_bolt(fx, hand + Vector2(0, 10.0), Vector2(hand.x, -90.0), gold, bright, 6.2, 0.28, 31)
	var t := create_tween()
	t.tween_property(sp, "position", Vector2(hand.x, -260.0) - sp_sz / 2.0, 0.38).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	for i in 5:
		_spear_ghost(sp_tex, sp_sz, sp.position + sp_sz * 0.5, -PI / 2.0)
		vfx.spawn_sparks(fx, sp.position + sp_sz * 0.5, gold, 5, 30.0, 110.0, PI * 0.5, 1.2, 0.30)
		await _battle_timer(0.055, false).timeout
	if t.is_running():
		await t.finished
	sp.queue_free()
	_body_squash(cu, Vector2.ONE, 0.0, 0.16, Vector2.ZERO)

func _toggle_guide() -> void:
	if over:
		return
	_play_sfx("ui_click", 0.04)
	if _guide_ov == null:
		var guide_script := _load_script_fast(PATH_GUIDE_OVERLAY)
		_guide_ov = guide_script.new() as Control
		_guide_ov.name = "BattleGuideOverlay"
		add_child(_guide_ov)
	if _guide_ov.visible:
		_guide_ov.call("close_guide", false)
		return
	for n in log_nodes:
		n.visible = false
	var ch: Dictionary = party[active_char] if active_char < party.size() else {}
	var start_tab := "pusaka" if (tutorial and turn == 7) else "skills"
	_guide_ov.call("open_guide", ch, known, start_tab)

func _toggle_log() -> void:
	if over:
		return
	_play_sfx("ui_click", 0.04)
	if _guide_ov != null and _guide_ov.visible:
		_guide_ov.close_guide(false)
	for n in log_nodes:
		n.visible = not n.visible

func _toggle_pause() -> void:
	if over:
		return
	_play_sfx("ui_click", 0.04)
	var scm := get_node_or_null("/root/SceneManager")
	if scm:
		scm.toggle_pause()
	else:
		get_tree().paused = not get_tree().paused
		pause_ov.visible = get_tree().paused
		_pause_button.z_index = 710 if pause_ov.visible else 680

func _battle_timer(
	seconds: float, process_always: bool = true, physics: bool = false,
	ignore_time_scale: bool = false, unit: Node = null
) -> SceneTreeTimer:
	var timer := get_tree().create_timer(seconds, process_always, physics, ignore_time_scale)
	_action_timers[timer] = unit
	timer.timeout.connect(_forget_battle_timer.bind(timer), CONNECT_ONE_SHOT)
	if unit != null:
		if not _unit_timers.has(unit):
			_unit_timers[unit] = []
			unit.tree_exiting.connect(_cancel_unit_timers.bind(unit), CONNECT_ONE_SHOT)
		_unit_timers[unit].append(timer)
	return timer

func _forget_battle_timer(timer: SceneTreeTimer) -> void:
	var unit: Node = _action_timers.get(timer)
	_action_timers.erase(timer)
	if unit == null or not _unit_timers.has(unit):
		return
	var timers: Array = _unit_timers[unit]
	timers.erase(timer)
	if timers.is_empty():
		_unit_timers.erase(unit)
		var cancel := _cancel_unit_timers.bind(unit)
		if unit.tree_exiting.is_connected(cancel):
			unit.tree_exiting.disconnect(cancel)

func _cancel_unit_timers(unit: Node) -> void:
	var timers: Array = _unit_timers.get(unit, []).duplicate()
	for timer: SceneTreeTimer in timers:
		_cancel_battle_timer(timer)

func _cancel_battle_timer(timer: SceneTreeTimer) -> void:
	_forget_battle_timer(timer)
	for connection: Dictionary in timer.timeout.get_connections():
		timer.timeout.disconnect(connection["callable"])
	timer.time_left = 0.0

func _exit_tree() -> void:
	for timer: SceneTreeTimer in _action_timers.keys():
		_cancel_battle_timer(timer)
	Game.in_battle = false
	get_tree().paused = false
	Engine.time_scale = 1.0
	_battle_effect_pool.clear_effects()
	_cleanup_battle_caches()

func _apply_stage_grade_cfg(mat: ShaderMaterial, cfg: Dictionary) -> void:
	if mat == null:
		return
	for k in cfg.keys():
		mat.set_shader_parameter(String(k), cfg[k])

func _get_unit_mat(is_enemy: bool, flipped_h: bool = false) -> ShaderMaterial:
	if not is_enemy and _ally_unit_mat != null:
		return _ally_unit_mat.duplicate() as ShaderMaterial
	if is_enemy and not flipped_h and _enemy_unit_mat != null:
		return _enemy_unit_mat.duplicate() as ShaderMaterial
	var mat := ShaderMaterial.new()
	mat.shader = PORTRAIT_GRADE_SHADER
	mat.set_shader_parameter("focus_weight", 1.0)
	mat.set_shader_parameter("bottom_fade", 0.0)
	var rim_dx := -0.76 if (is_enemy and not flipped_h) else 0.76
	mat.set_shader_parameter("rim_dir", Vector2(rim_dx, -0.65))
	match _arena_bg_id:
		"gerbang_istana":
			mat.set_shader_parameter("grade_tint", Color(1.00, 0.87, 0.77))
			mat.set_shader_parameter("grade_strength", 0.28)
			mat.set_shader_parameter("shadow_tint", Color(0.09, 0.055, 0.06))
			mat.set_shader_parameter("shadow_lift", 0.28)
			mat.set_shader_parameter("contrast_pow", 1.05)
			mat.set_shader_parameter("rim_color", Color(1.0, 0.64, 0.26))
			mat.set_shader_parameter("rim_strength", 0.56)
			mat.set_shader_parameter("rim_wrap", 0.11)
			mat.set_shader_parameter("bounce_color", Color(0.98, 0.58, 0.22))
			mat.set_shader_parameter("bounce_strength", 0.22)
		"istana_cengkar":
			mat.set_shader_parameter("grade_tint", Color(1.00, 0.89, 0.78))
			mat.set_shader_parameter("grade_strength", 0.26)
			mat.set_shader_parameter("shadow_tint", Color(0.095, 0.05, 0.055))
			mat.set_shader_parameter("shadow_lift", 0.28)
			mat.set_shader_parameter("contrast_pow", 1.06)
			mat.set_shader_parameter("rim_color", Color(1.0, 0.64, 0.26))
			mat.set_shader_parameter("rim_strength", 0.54)
			mat.set_shader_parameter("rim_wrap", 0.11)
			mat.set_shader_parameter("bounce_color", Color(0.98, 0.56, 0.22))
			mat.set_shader_parameter("bounce_strength", 0.22)
		"majeti_duel":
			if not is_enemy:
				# Sembada (kiri): angkat tunik marun & wajah agar seimbang dengan Dora di cahaya senja gerbang
				mat.set_shader_parameter("grade_tint", Color(1.03, 0.90, 0.80))
				mat.set_shader_parameter("grade_strength", 0.22)
				mat.set_shader_parameter("shadow_tint", Color(0.10, 0.055, 0.08))
				mat.set_shader_parameter("shadow_lift", 0.35)
				mat.set_shader_parameter("contrast_pow", 1.03)
				mat.set_shader_parameter("rim_color", Color(1.0, 0.58, 0.25))
				mat.set_shader_parameter("rim_strength", 0.56)
				mat.set_shader_parameter("rim_wrap", 0.10)
			else:
				# Dora Fase I (kanan): redam selisih terang sprite +11 pt agar seimbang alami
				mat.set_shader_parameter("grade_tint", Color(0.95, 0.82, 0.72))
				mat.set_shader_parameter("grade_strength", 0.26)
				mat.set_shader_parameter("shadow_tint", Color(0.10, 0.055, 0.08))
				mat.set_shader_parameter("shadow_lift", 0.30)
				mat.set_shader_parameter("contrast_pow", 1.06)
				mat.set_shader_parameter("rim_color", Color(1.0, 0.58, 0.25))
				mat.set_shader_parameter("rim_strength", 0.48)
				mat.set_shader_parameter("rim_wrap", 0.09)
			mat.set_shader_parameter("bounce_color", Color(0.98, 0.60, 0.28))
			mat.set_shader_parameter("bounce_strength", 0.16)
		"pulau_majeti_senja":
			mat.set_shader_parameter("grade_tint", Color(0.98, 0.80, 0.72))
			mat.set_shader_parameter("grade_strength", 0.28)
			mat.set_shader_parameter("shadow_tint", Color(0.11, 0.055, 0.065))
			mat.set_shader_parameter("shadow_lift", 0.30)
			mat.set_shader_parameter("contrast_pow", 1.06)
			mat.set_shader_parameter("rim_color", Color(1.0, 0.56, 0.24))
			mat.set_shader_parameter("rim_strength", 0.52)
			mat.set_shader_parameter("rim_wrap", 0.10)
		"pulau_persinggahan":
			mat.set_shader_parameter("grade_tint", Color(1.02, 0.95, 0.85))
			mat.set_shader_parameter("grade_strength", 0.17)
			mat.set_shader_parameter("shadow_tint", Color(0.09, 0.08, 0.065))
			mat.set_shader_parameter("shadow_lift", 0.28)
			mat.set_shader_parameter("contrast_pow", 1.03)
			mat.set_shader_parameter("rim_color", Color(1.0, 0.88, 0.52))
			mat.set_shader_parameter("rim_strength", 0.48)
			mat.set_shader_parameter("rim_wrap", 0.09)
			mat.set_shader_parameter("bounce_color", Color(0.95, 0.78, 0.48))
			mat.set_shader_parameter("bounce_strength", 0.20)
		_:
			mat.set_shader_parameter("grade_tint", Color(0.97, 0.94, 0.86))
			mat.set_shader_parameter("grade_strength", 0.18)
			mat.set_shader_parameter("shadow_tint", Color(0.09, 0.08, 0.06))
			mat.set_shader_parameter("shadow_lift", 0.24)
			mat.set_shader_parameter("contrast_pow", 1.03)
			mat.set_shader_parameter("rim_color", Color(1.0, 0.88, 0.54))
			mat.set_shader_parameter("rim_strength", 0.36)
			mat.set_shader_parameter("rim_wrap", 0.07)
	if not is_enemy:
		_ally_unit_mat = mat
		return _ally_unit_mat.duplicate() as ShaderMaterial
	elif not flipped_h:
		_enemy_unit_mat = mat
		return _enemy_unit_mat.duplicate() as ShaderMaterial
	return mat

func _build_bg2d() -> void:
	_arena_bg_id = _battle_background(enc)
	var bgt := TextureRect.new()
	bgt.texture = load(CharacterDB.get_background_path(_arena_bg_id))
	bgt.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bgt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bgt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if _arena_bg_id == "pulau_persinggahan":
		# Naikkan bingkai pantai agar hamparan pasir kering & batu pesisir sejajar pas di bawah pijakan y=394..426
		bgt.position = Vector2(-20, -92)
		bgt.size = Vector2(1320, 840)
	else:
		bgt.position = Vector2(-20, -24)
		bgt.size = Vector2(1320, 768)
	bgt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(bgt)
	stage.move_child(bgt, 0)

	var fog := ColorRect.new()
	fog.color = Color.WHITE
	fog.position = Vector2(-20, -20)
	fog.size = Vector2(1320, 760)
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fmat := ShaderMaterial.new()
	fmat.shader = ATMOSPHERE_LAYER_SHADER
	fog.material = fmat
	stage.add_child(fog)
	stage.move_child(fog, 1)

	var light := ColorRect.new()
	light.color = Color.WHITE
	light.position = Vector2(-20, -20)
	light.size = Vector2(1320, 760)
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lmat := ShaderMaterial.new()
	lmat.shader = LIGHT_OVERLAY_SHADER
	light.material = lmat
	stage.add_child(light)
	stage.move_child(light, 2)

	var part_col := Color(0.95, 0.88, 0.62, 0.45)
	var part_dir := Vector2(0.15, -0.8)
	var part_cnt := 20
	if _arena_bg_id == "gerbang_istana":
		fmat.set_shader_parameter("grade_color", Color(0.06, 0.065, 0.11))
		fmat.set_shader_parameter("grade_alpha", 0.12)
		fmat.set_shader_parameter("haze_color", Color(0.24, 0.15, 0.12))
		fmat.set_shader_parameter("haze_strength", 0.08)
		fmat.set_shader_parameter("mist_color", Color(0.32, 0.20, 0.16))
		fmat.set_shader_parameter("mist_strength", 0.03)
		fmat.set_shader_parameter("mist_speed", 0.15)
		lmat.set_shader_parameter("ray_color", Color(0.95, 0.68, 0.42))
		lmat.set_shader_parameter("ray_strength", 0.05)
		lmat.set_shader_parameter("ray_origin", Vector2(0.50, -0.05))
		lmat.set_shader_parameter("horizon_color", Color(0.90, 0.48, 0.26))
		lmat.set_shader_parameter("horizon_strength", 0.10)
		lmat.set_shader_parameter("horizon_center", Vector2(0.50, 0.14))
		lmat.set_shader_parameter("horizon_scale", Vector2(1.4, 2.2))
		lmat.set_shader_parameter("torch_color", Color(1.0, 0.56, 0.20))
		lmat.set_shader_parameter("torch_strength", 0.22)
		lmat.set_shader_parameter("torch_pos_a", Vector2(0.275, 0.415))
		lmat.set_shader_parameter("torch_pos_b", Vector2(0.722, 0.425))
		lmat.set_shader_parameter("torch_sec_strength", 0.28)
		lmat.set_shader_parameter("torch_pos_c", Vector2(0.16, 0.43))
		lmat.set_shader_parameter("torch_pos_d", Vector2(0.840, 0.435))
		lmat.set_shader_parameter("floor_glow_strength", 0.16)
		_arena_light_rect = light
		_arena_light_mat = lmat
		part_col = Color(1.0, 0.48, 0.18, 0.60)
		part_dir = Vector2(0.08, -1.0)
		part_cnt = 24
	elif _arena_bg_id == "istana_cengkar":
		fmat.set_shader_parameter("grade_color", Color(0.055, 0.04, 0.065))
		fmat.set_shader_parameter("grade_alpha", 0.14)
		fmat.set_shader_parameter("haze_color", Color(0.24, 0.12, 0.12))
		fmat.set_shader_parameter("haze_strength", 0.08)
		fmat.set_shader_parameter("mist_color", Color(0.36, 0.18, 0.16))
		fmat.set_shader_parameter("mist_strength", 0.03)
		fmat.set_shader_parameter("mist_speed", 0.15)
		lmat.set_shader_parameter("torch_color", Color(1.0, 0.54, 0.19))
		lmat.set_shader_parameter("torch_strength", 0.22)
		lmat.set_shader_parameter("torch_pos_a", Vector2(0.278, 0.405))
		lmat.set_shader_parameter("torch_pos_b", Vector2(0.722, 0.405))
		lmat.set_shader_parameter("torch_sec_strength", 0.26)
		lmat.set_shader_parameter("torch_pos_c", Vector2(0.158, 0.422))
		lmat.set_shader_parameter("torch_pos_d", Vector2(0.842, 0.422))
		lmat.set_shader_parameter("floor_glow_strength", 0.16)
		lmat.set_shader_parameter("horizon_color", Color(0.95, 0.56, 0.24))
		lmat.set_shader_parameter("horizon_strength", 0.05)
		lmat.set_shader_parameter("horizon_center", Vector2(0.50, 0.46))
		lmat.set_shader_parameter("horizon_scale", Vector2(1.4, 2.2))
		lmat.set_shader_parameter("arch_glow_color", Color(0.32, 0.46, 0.82))
		lmat.set_shader_parameter("arch_glow_strength", 0.14)
		lmat.set_shader_parameter("arch_glow_pos", Vector2(0.115, 0.34))
		lmat.set_shader_parameter("arch_glow_scale", Vector2(1.4, 1.3))
		_arena_light_rect = light
		_arena_light_mat = lmat
		part_col = Color(1.0, 0.50, 0.20, 0.60)
		part_dir = Vector2(0.08, -1.0)
		part_cnt = 26
	elif _arena_bg_id == "majeti_duel":
		fmat.set_shader_parameter("grade_color", Color(0.09, 0.05, 0.085))
		fmat.set_shader_parameter("grade_alpha", 0.07)
		fmat.set_shader_parameter("center_grade_fill", 0.0)
		fmat.set_shader_parameter("haze_color", Color(0.58, 0.27, 0.22))
		fmat.set_shader_parameter("haze_strength", 0.07)
		fmat.set_shader_parameter("mist_color", Color(0.68, 0.34, 0.24))
		fmat.set_shader_parameter("mist_strength", 0.03)
		fmat.set_shader_parameter("mist_speed", 0.10)
		lmat.set_shader_parameter("horizon_color", Color(1.0, 0.56, 0.24))
		lmat.set_shader_parameter("horizon_strength", 0.16)
		lmat.set_shader_parameter("horizon_center", Vector2(0.506, 0.404))
		lmat.set_shader_parameter("horizon_scale", Vector2(1.18, 2.05))
		lmat.set_shader_parameter("sea_glint_color", Color(1.0, 0.80, 0.48))
		lmat.set_shader_parameter("sea_glint_strength", 0.11)
		lmat.set_shader_parameter("sea_glint_center", Vector2(0.500, 0.479))
		lmat.set_shader_parameter("sea_glint_half", Vector2(0.095, 0.032))
		_arena_fog_mat = fmat
		_arena_light_rect = light
		_arena_light_mat = lmat
		part_col = Color(1.0, 0.64, 0.34, 0.44)
		part_dir = Vector2(-0.42, 0.24)
		part_cnt = 20
	elif _arena_bg_id == "pulau_majeti_senja":
		fmat.set_shader_parameter("grade_color", Color(0.15, 0.06, 0.08))
		fmat.set_shader_parameter("grade_alpha", 0.14)
		fmat.set_shader_parameter("haze_color", Color(0.62, 0.28, 0.20))
		fmat.set_shader_parameter("haze_strength", 0.14)
		fmat.set_shader_parameter("mist_color", Color(0.72, 0.36, 0.24))
		fmat.set_shader_parameter("mist_strength", 0.06)
		fmat.set_shader_parameter("mist_speed", 0.12)
		lmat.set_shader_parameter("horizon_color", Color(1.0, 0.48, 0.18))
		lmat.set_shader_parameter("horizon_strength", 0.24)
		lmat.set_shader_parameter("horizon_center", Vector2(0.55, 0.54))
		lmat.set_shader_parameter("horizon_scale", Vector2(1.25, 2.2))
		part_col = Color(1.0, 0.62, 0.36, 0.46)
		part_dir = Vector2(-0.5, 0.35)
	elif _arena_bg_id == "pulau_persinggahan":
		fmat.set_shader_parameter("grade_color", Color(0.05, 0.08, 0.10))
		fmat.set_shader_parameter("grade_alpha", 0.04)
		fmat.set_shader_parameter("center_grade_fill", 0.0)
		fmat.set_shader_parameter("haze_color", Color(0.88, 0.84, 0.76))
		fmat.set_shader_parameter("haze_strength", 0.045)
		fmat.set_shader_parameter("mist_color", Color(0.84, 0.89, 0.86))
		fmat.set_shader_parameter("mist_strength", 0.02)
		fmat.set_shader_parameter("mist_speed", 0.12)
		lmat.set_shader_parameter("ray_color", Color(1.0, 0.91, 0.66))
		lmat.set_shader_parameter("ray_strength", 0.11)
		lmat.set_shader_parameter("ray_origin", Vector2(0.70, -0.06))
		lmat.set_shader_parameter("horizon_color", Color(1.0, 0.86, 0.58))
		lmat.set_shader_parameter("horizon_strength", 0.07)
		lmat.set_shader_parameter("horizon_center", Vector2(0.517, 0.365))
		lmat.set_shader_parameter("horizon_scale", Vector2(1.25, 2.0))
		lmat.set_shader_parameter("sea_glint_color", Color(1.0, 0.95, 0.78))
		lmat.set_shader_parameter("sea_glint_strength", 0.11)
		lmat.set_shader_parameter("sea_glint_center", Vector2(0.517, 0.391))
		lmat.set_shader_parameter("sea_glint_half", Vector2(0.17, 0.048))
		_arena_fog_mat = fmat
		_arena_light_rect = light
		_arena_light_mat = lmat
		part_col = Color(1.0, 0.92, 0.66, 0.38)
		part_dir = Vector2(-0.52, 0.14)
		part_cnt = 18
	else:
		fmat.set_shader_parameter("grade_color", Color(0.14, 0.12, 0.08))
		fmat.set_shader_parameter("grade_alpha", 0.10)
		fmat.set_shader_parameter("haze_color", Color(0.76, 0.74, 0.62))
		fmat.set_shader_parameter("haze_strength", 0.12)
		lmat.set_shader_parameter("ray_color", Color(1.0, 0.90, 0.62))
		lmat.set_shader_parameter("ray_strength", 0.14)
		lmat.set_shader_parameter("ray_origin", Vector2(0.74, -0.06))

	var em := UITheme.add_ambient_particles(stage, part_col, part_cnt, part_dir, 8.0, 20.0, 340)
	em.material = _get_add_mat()
	_arena_particles = em

	# Lapisan redup panggung persisten di belakang karakter (z=10 < mandala & unit z=394..420) agar aktor & VFX memancar tajam
	_stage_dim = ColorRect.new()
	_stage_dim.name = "StageActionDim"
	_stage_dim.position = Vector2(-120, -90)
	_stage_dim.size = Vector2(1520, 900)
	_stage_dim.color = Color(0.025, 0.015, 0.015, 0.0)
	_stage_dim.z_index = 10
	_stage_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_stage_dim)

func _aji_part(parent: Control, part: String, w: float, h: float, scale_mult: float = 1.0) -> TextureRect:
	var tex: Texture2D = load(part)
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	var sz: Vector2 = tex.get_size() * AJI_SCALE * scale_mult
	r.size = sz
	r.position = Vector2((w - sz.x) / 2.0, h - sz.y)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

func _arms(u: Dictionary, front: float, back: float, dur: float) -> void:
	var a: Dictionary = u["arms"]
	if a.is_empty():
		return
	var t := create_tween().set_parallel(true)
	t.tween_property(a["front"], "rotation", front, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(a["back"], "rotation", back, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# Gerak wayang: melangkah patah-patah (hentak tiap langkah), badan miring bergantian.
func _puppet_advance(u: Dictionary, dx: float) -> void:
	var home: Vector2 = u["home"]
	var vis: Control = u["visual"]
	for s in 3:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(u["root"], "position", home + Vector2(dx * float(s + 1) / 3.0, 0), 0.06)
		tw.tween_property(vis, "rotation", 0.07 if s % 2 == 0 else -0.07, 0.06)
		tw.tween_property(vis, "position:y", -10.0, 0.06)
		await tw.finished
		var td := create_tween()
		td.tween_property(vis, "position:y", 0.0, 0.04)
		await td.finished
		await _battle_timer(0.05).timeout

func _puppet_return(u: Dictionary) -> void:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(u["root"], "position", u["home"], 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(u["visual"], "rotation", 0.0, 0.30)
	tw.tween_property(u["visual"], "position", Vector2.ZERO, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(u["visual"], "scale", u.get("formation_scale", Vector2.ONE), 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(u["visual"], "modulate", Color.WHITE, 0.30)
	await tw.finished
	if not u["dead"]:
		u["idle"].play()

func _get_cutin_font() -> Font:
	if _cutin_font_cache == null:
		var sf := SystemFont.new()
		sf.font_names = PackedStringArray(["Georgia", "Palatino Linotype", "Cambria", "Times New Roman", "Noto Serif", "serif"])
		sf.font_italic = true
		sf.font_weight = 700
		_cutin_font_cache = sf
	return _cutin_font_cache

func _cutin_variant_key(word: String, kind: String) -> String:
	var kl := kind.to_lower()
	if kl.contains("lindung"):
		return "lindung"
	if kl.contains("pulih"):
		return "pulih"
	if kl.contains("pusaka") or kl.contains("spesial"):
		return "pusaka"
	var wkind := String(Aksara.WORDS.get(word.to_lower(), {}).get("k", ""))
	if AJI_CUTIN_META.has(wkind):
		return wkind
	return "serang"

func _cutin_banner_text(word: String, kind: String) -> String:
	var kl := kind.strip_edges().to_lower()
	var wkind := String(Aksara.WORDS.get(word.to_lower(), {}).get("k", ""))
	var type_lbl: String
	if kl == "pusaka" or kl == "sabda pusaka" or (kl == "sabda spesial" and wkind == "pusaka"):
		type_lbl = "SABDA PUSAKA"
	else:
		type_lbl = kind.strip_edges().to_upper()
	return "%s // %s" % [word.strip_edges().to_upper(), type_lbl]

# Cut-in sinematik Nusantara saat karakter merapal sabda / transformasi boss.
# Mengembalikan durasi tampil penuh (detik) agar _perform() menunggu cut-in selesai sebelum aksi arena meledak.
func _cutin(w: String, kind: String, _col: Color, style: String) -> float:
	# Cut-in pita batik-emas 4 varian untuk Aji Saka (Serang / Lindung / Pulih / Pusaka) dengan tipografi & atmosfer hidup.
	if style == "aji":
		var vkey := _cutin_variant_key(w, kind)
		var meta: Dictionary = AJI_CUTIN_META.get(vkey, AJI_CUTIN_META["serang"])
		var ctex := _bui(String(meta["file"]))
		if ctex != null:
			var old_cutin := get_node_or_null("CutinLayer")
			if old_cutin != null:
				old_cutin.name = "CutinLayerDying"
				old_cutin.queue_free()

			var vfx := _get_vfx()
			var layer := Control.new()
			layer.name = "CutinLayer"
			layer.size = Vector2(1280, 720)
			layer.z_index = 600
			layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(layer)

			# Peneduh sinematik bernuansa elemen di belakang pita agar potret & ornamen emas memancar tajam
			var dim_base := Color(0.06, 0.02, 0.015, 0.0)
			if vkey == "lindung":
				dim_base = Color(0.02, 0.04, 0.10, 0.0)
			elif vkey == "pulih":
				dim_base = Color(0.02, 0.07, 0.04, 0.0)
			elif vkey == "pusaka":
				dim_base = Color(0.04, 0.03, 0.015, 0.0)
			var dim := ColorRect.new()
			dim.color = dim_base
			dim.size = Vector2(1280, 720)
			dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			layer.add_child(dim)

			var banner_y := 44.0
			var angle := float(meta["angle"])
			var gleam_col: Color = meta["gleam"]
			var gleam_cy := banner_y + float(meta["cy"]) + (640.0 - float(meta["cx"])) * tan(angle)

			# Garis kecepatan miring & partikel elemen mengalir di belakang/sekitar pita
			vfx.spawn_cutin_atmosphere(layer, angle, gleam_cy, vkey, gleam_col)

			var bh := ctex.get_size().y * (1280.0 / maxf(1.0, ctex.get_size().x))
			var banner_tr := TextureRect.new()
			banner_tr.name = "CutinBanner"
			banner_tr.texture = ctex
			banner_tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			banner_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			banner_tr.stretch_mode = TextureRect.STRETCH_SCALE
			banner_tr.size = Vector2(1280.0, bh)
			banner_tr.position = Vector2(-1280.0, banner_y)
			banner_tr.pivot_offset = Vector2(640.0, bh * 0.5)
			banner_tr.modulate = Color(1.0, 1.0, 1.0, 0.0)
			banner_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			layer.add_child(banner_tr)

			# Tipografi Sabda dinamis (auto-fit di antara dua ornamen berlian emas pita + pop masuk tajam)
			var sabda_txt := _cutin_banner_text(w, kind)
			var cutin_font := _get_cutin_font()
			var max_w := float(meta["cw"]) - 42.0
			var fsize := 44
			var w44 := cutin_font.get_string_size(sabda_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 44).x
			if w44 > max_w and w44 > 1.0:
				fsize = clampi(int(floor(44.0 * max_w / w44)) & ~1, 22, 42)
				while fsize > 22 and cutin_font.get_string_size(sabda_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize).x > max_w:
					fsize -= 2

			var lbl_h := 76.0
			var lbl := Label.new()
			lbl.name = "SabdaCutinLabel"
			lbl.text = sabda_txt
			lbl.size = Vector2(max_w, lbl_h)
			lbl.position = Vector2(float(meta["cx"]) - max_w * 0.5, float(meta["cy"]) - lbl_h * 0.5 + 2.0)
			lbl.pivot_offset = Vector2(max_w * 0.5, lbl_h * 0.5)
			lbl.rotation = angle
			if vkey == "pusaka":
				lbl.z_index = 2
			lbl.scale = Vector2(1.24, 1.24)
			lbl.modulate.a = 0.0
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lbl.add_theme_font_override("font", cutin_font)
			lbl.add_theme_font_size_override("font_size", fsize)
			lbl.add_theme_color_override("font_color", meta["text_col"])
			lbl.add_theme_color_override("font_outline_color", meta["outline"])
			lbl.add_theme_constant_override("outline_size", 7)
			lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.88))
			lbl.add_theme_constant_override("shadow_offset_x", 2)
			lbl.add_theme_constant_override("shadow_offset_y", 3)
			lbl.add_theme_constant_override("shadow_outline_size", 3)
			banner_tr.add_child(lbl)

			# Kilasan cahaya 2-lapis selaras sumbu pita (saat masuk & saat melesat keluar)
			var gleam := ColorRect.new()
			gleam.color = Color(gleam_col.r, gleam_col.g, gleam_col.b, 0.0)
			gleam.position = Vector2(-40.0, gleam_cy - 10.0)
			gleam.size = Vector2(1360.0, 20.0)
			gleam.pivot_offset = Vector2(680.0, 10.0)
			gleam.rotation = angle
			gleam.material = _get_add_mat()
			gleam.mouse_filter = Control.MOUSE_FILTER_IGNORE
			layer.add_child(gleam)

			var gleam_core := ColorRect.new()
			gleam_core.color = Color(1.0, 0.99, 0.90, 0.0)
			gleam_core.position = Vector2(-40.0, gleam_cy - 3.0)
			gleam_core.size = Vector2(1360.0, 6.0)
			gleam_core.pivot_offset = Vector2(680.0, 3.0)
			gleam_core.rotation = angle
			gleam_core.material = _get_add_mat()
			gleam_core.mouse_filter = Control.MOUSE_FILTER_IGNORE
			layer.add_child(gleam_core)

			if vkey == "pusaka":
				vfx.spawn_star_flare(layer, Vector2(390.0, banner_y + 195.0), 54.0, Color(1.0, 0.92, 0.48), 0.52, true)
				_shake_stage(3.5)

			# Animasi sekuensial tunggal pada banner: melesat masuk -> meluncur hidup (drift) -> lesatan keluar
			var t_dim := layer.create_tween()
			t_dim.tween_property(dim, "color:a", 0.72 if vkey == "pusaka" else 0.64, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t_dim.tween_interval(0.64)
			t_dim.tween_property(dim, "color:a", 0.0, 0.24).set_trans(Tween.TRANS_QUAD)

			var t_ban := layer.create_tween()
			t_ban.tween_property(banner_tr, "position:x", -14.0, 0.18).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			t_ban.parallel().tween_property(banner_tr, "modulate:a", 1.0, 0.12)
			t_ban.tween_property(banner_tr, "position:x", 16.0, 0.64).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			t_ban.tween_property(banner_tr, "position:x", 260.0, 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			t_ban.parallel().tween_property(banner_tr, "scale:y", 0.88, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t_ban.parallel().tween_property(banner_tr, "modulate:a", 0.0, 0.22)
			t_ban.tween_callback(layer.queue_free)

			var t_lbl := lbl.create_tween()
			t_lbl.tween_interval(0.06)
			t_lbl.tween_property(lbl, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t_lbl.parallel().tween_property(lbl, "modulate:a", 1.0, 0.14)

			var t_gl := layer.create_tween()
			t_gl.tween_property(gleam, "color:a", 0.50, 0.10)
			t_gl.parallel().tween_property(gleam_core, "color:a", 0.72, 0.08)
			t_gl.tween_property(gleam, "color:a", 0.0, 0.28).set_delay(0.04).set_trans(Tween.TRANS_QUAD)
			t_gl.parallel().tween_property(gleam_core, "color:a", 0.0, 0.22).set_delay(0.03).set_trans(Tween.TRANS_QUAD)
			t_gl.tween_interval(0.36)
			t_gl.tween_property(gleam, "color:a", 0.42, 0.08)
			t_gl.parallel().tween_property(gleam_core, "color:a", 0.60, 0.07)
			t_gl.tween_property(gleam, "color:a", 0.0, 0.18)
			t_gl.parallel().tween_property(gleam_core, "color:a", 0.0, 0.14)
			return 1.06
	# Karakter selain Aji Saka tidak memakai Cut-In Banner (langsung VFX & koreografi arena).
	return 0.0

# Tebasan sabit energi melengkung berlapis cahaya saat sasaran terkena.
func _slash(pos: Vector2, col: Color = Color(1.0, 0.34, 0.16)) -> void:
	var vfx := _get_vfx()
	var ang := randf_range(-0.95, 0.45)
	vfx.spawn_crescent_slash(fx, pos, ang, 86.0, col, 20.0, 0.28)
	vfx.spawn_sparks(fx, pos, col.lightened(0.25), 8, 45.0, 130.0, ang, 1.5, 0.32)

func _fly_tiles(syls: Array, from: Vector2, to: Vector2, col: Color) -> void:
	# Sigil Aksara bercahaya elegan mengalir melengkung menuju sasaran (menggantikan kotak ColorRect polos!)
	var vfx := _get_vfx()
	var tiles: Array = []
	for i in syls.size():
		var start_p := from + Vector2(18.0 - float(i) * 16.0, -24.0 - float(i) * 14.0)
		var p: Control = vfx.create_sigil_orb(Aksara.glyph(String(syls[i])), start_p, col, Game.aksara_font, Color(0.06, 0.03, 0.01))
		fx.add_child(p)
		p.scale = Vector2(0.32, 0.32)
		p.modulate.a = 0.0
		tiles.append(p)
		var dly := float(i) * 0.075
		var arc_sign := -1.0 if (i % 2 == 0) else 1.0
		var mid_p := start_p.lerp(to, 0.5) + Vector2(arc_sign * 36.0, -34.0 - float(i) * 10.0)
		var t_one := p.create_tween()
		t_one.tween_interval(dly)
		t_one.tween_property(p, "scale", Vector2(1.04, 1.04), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t_one.parallel().tween_property(p, "modulate:a", 1.0, 0.10)
		t_one.parallel().tween_property(p, "position", mid_p - p.size * 0.5, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t_one.tween_property(p, "position", to - p.size * 0.5, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t_one.parallel().tween_property(p, "scale", Vector2(0.42, 0.42), 0.22)
		t_one.parallel().tween_property(p, "modulate:a", 0.0, 0.10).set_delay(0.12)
	var wait_sec := float(maxi(1, syls.size()) - 1) * 0.075 + 0.42
	await _battle_timer(wait_sec).timeout
	vfx.spawn_sparks(fx, to, col, 12, 42.0, 128.0, 0.0, TAU, 0.36)
	for p in tiles:
		if is_instance_valid(p):
			p.queue_free()

func _chant_text(u: Dictionary, w: String, syls: Array, col: Color) -> void:
	var world_base: Vector2 = _ucenter(u) + Vector2(0, -(float(u["h"]) / 2.0) - 62)
	var scr_base := stage.get_global_transform_with_canvas() * world_base
	# Pertahankan label sabda dalam batas aman layar agar tidak pernah terpotong saat kamera zoom ke kanan
	var base := Vector2(clampf(scr_base.x, 190.0, 1090.0), clampf(scr_base.y, 130.0, 560.0))
	var gs := ""
	for s in syls:
		gs += Aksara.glyph(s)
	var halo := _orb(base + Vector2(0, -18), 72.0, col)
	halo.reparent(self, false)
	halo.z_index = 538
	halo.position = base + Vector2(-72.0, -90.0)
	halo.scale = Vector2(1.4, 0.6)
	halo.modulate.a = 0.0
	var th := halo.create_tween()
	th.tween_property(halo, "modulate:a", 0.48, 0.16)
	th.tween_property(halo, "modulate:a", 0.0, 0.78).set_delay(0.24)
	th.tween_callback(halo.queue_free)

	var g := Label.new()
	g.text = gs
	g.size = Vector2(360, 74)
	g.pivot_offset = g.size * 0.5
	g.position = base - Vector2(180, 72)
	g.z_index = 540
	g.scale = Vector2(0.68, 0.68)
	g.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	g.add_theme_font_override("font", Game.aksara_font)
	g.add_theme_font_size_override("font_size", 42)
	g.add_theme_color_override("font_color", col.lightened(0.38))
	g.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.01))
	g.add_theme_constant_override("outline_size", 7)
	add_child(g)
	var l := Label.new()
	l.text = w.to_upper()
	l.size = Vector2(360, 34)
	l.pivot_offset = l.size * 0.5
	l.position = base - Vector2(180, 6)
	l.z_index = 540
	l.scale = Vector2(0.78, 0.78)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 24)
	l.add_theme_color_override("font_color", Color(1.0, 0.94, 0.74))
	l.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.01))
	l.add_theme_constant_override("outline_size", 6)
	add_child(l)
	for n: Control in [g, l]:
		var t := n.create_tween()
		t.tween_property(n, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(n, "position:y", n.position.y - 38.0, 1.05).set_trans(Tween.TRANS_SINE)
		t.parallel().tween_property(n, "modulate:a", 0.0, 0.60).set_delay(0.42)
		t.tween_callback(n.queue_free)

func _beam(from: Vector2, to: Vector2, col: Color) -> void:
	_get_vfx().spawn_celestial_beam(fx, from, to, 36.0, col, Color(1.0, 0.99, 0.90), 0.42, 0.64)

func _screen_flash(col: Color) -> void:
	# Pasang flash langsung di root viewport (screen-space) agar tidak pernah terpotong tepi panggung saat kamera zoom/geser.
	var r := _rect(self, Vector2(-20, -20), Vector2(1320, 760), col)
	r.z_index = 660
	var t := create_tween()
	t.tween_property(r, "color:a", 0.0, 0.45)
	t.tween_callback(r.queue_free)

func _burst(pos: Vector2, col: Color, n := 8) -> void:
	_get_vfx().spawn_sparks(fx, pos, col, n, 38.0, 132.0, 0.0, TAU, 0.44)

func _shake_stage(amount: float, rest := Vector2(INF, INF)) -> void:
	amount *= 0.5   # goyangan layar diredam
	var base_pos := _cam_rest_pos if not is_finite(rest.x) else rest
	if _shake_tw != null and _shake_tw.is_valid():
		_shake_tw.kill()
	_shake_tw = create_tween()
	for i in 5:
		_shake_tw.tween_property(stage, "position", base_pos + Vector2(randf_range(-amount, amount), randf_range(-amount, amount)), 0.03)
	_shake_tw.tween_property(stage, "position", base_pos, 0.04)

func _ucenter(u: Dictionary) -> Vector2:
	return u["root"].position + Vector2(float(u["w"]), float(u["h"])) / 2.0

func _float_at(pos: Vector2, text: String, col: Color, big_num: bool = false, stack_key: String = "") -> void:
	var stack_off := Vector2.ZERO
	if not stack_key.is_empty():
		var now_ms := Time.get_ticks_msec()
		var prev: Dictionary = _float_stack.get(stack_key, {"t": 0, "n": 0})
		var idx := (int(prev["n"]) + 1) if (now_ms - int(prev["t"]) < 950) else 0
		_float_stack[stack_key] = {"t": now_ms, "n": idx}
		var slot := idx % 4
		stack_off = Vector2(float((slot % 2) * 2 - 1) * 14.0 * float(slot > 0), -float(slot) * 24.0)
	var l := _battle_effect_pool.acquire(&"damage", FloatingDamageLabel) as FloatingDamageLabel
	l.text = text
	var fsz := 38 if big_num else (24 if text.length() >= 11 else 30)
	l.add_theme_font_size_override("font_size", fsz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.01))
	l.add_theme_constant_override("outline_size", 7 if big_num else 6)
	var tw := maxf(80.0, Game.serif.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x if Game.serif != null else float(text.length()) * float(fsz) * 0.56)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(tw + 16.0, float(fsz) + 14.0)
	l.pivot_offset = l.size * 0.5
	var raw_x := pos.x + stack_off.x - l.size.x * 0.5
	l.position = Vector2(clampf(raw_x, 28.0, 1252.0 - l.size.x), pos.y + stack_off.y - l.size.y * 0.5)
	var text_scale := Vector2.ONE
	if has_node("ArusBalikCinematic"):
		text_scale /= stage.scale
		l.position.y -= 42.0 if big_num else 21.0
	if big_num and has_node("HanacarakaCinematic"):
		# Keep the damage readout off the face during the close tracking shot.
		text_scale /= stage.scale
		l.position += Vector2(95, -24)
	l.scale = text_scale * (1.36 if big_num else 1.18)
	_battle_effect_pool.show_effect(l, fx)
	var t := create_tween()
	l.animation = t
	t.tween_property(l, "scale", text_scale, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var lift := 68.0 if big_num else 56.0
	if has_node("ArusBalikCinematic"):
		lift *= text_scale.y
	t.parallel().tween_property(l, "position:y", l.position.y - lift, 0.82).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.36).set_delay(0.46)
	t.tween_callback(_battle_effect_pool.queue_recycle.bind(l, &"damage"))

func _flash(u: Dictionary, col: Color) -> void:
	if u["dead"]:
		return
	var v: Control = u["visual"]
	v.modulate = col
	create_tween().tween_property(v, "modulate", Color.WHITE, 0.25)

func _flash_node(n: Control, col: Color) -> void:
	n.modulate = col
	create_tween().tween_property(n, "modulate", Color.WHITE, 0.25)

func _shake_unit(u: Dictionary) -> void:
	if u["dead"]:
		return
	if not u["poses"].is_empty():   # pose menahan sakit sebentar
		_pose(u, "hit")
		_battle_timer(0.45, true, false, false, u["root"]).timeout.connect(func():
			if is_instance_valid(u["sprite"]) and not u["dead"]:
				_pose(u, "idle"))
	var v: Control = u["visual"]
	var t := v.create_tween()
	t.tween_property(v, "rotation", -0.05, 0.04)
	t.parallel().tween_property(v, "position:x", -5.0, 0.04)
	t.tween_property(v, "position:x", 5.0, 0.06)
	t.tween_property(v, "position:x", 0.0, 0.04)
	t.parallel().tween_property(v, "rotation", 0.0, 0.1)

func _hit_enemy(i: int, amount: int, spawn_default_slash: bool = true, big_num: bool = false) -> void:
	var e = enemies[i]
	var u: Dictionary = enemy_units[i]
	var pos := _ucenter(u)
	if _am:
		_am.play_sfx("hit", 0.08)
	var is_dewata_p1: bool = bool(e.get("dewata_boss", false)) and int(e.get("phase", 1)) == 1
	var is_bandit_leader_p1: bool = String(e.get("bandit_role", "")) == "leader" and int(e.get("phase", 1)) == 1 and int(e.get("phase2_hp", 0)) > 0
	var is_dora: bool = bool(e.get("dora_duel", false))
	var raw_hp: int = int(e["hp"]) - amount
	if is_dora:
		_apply_dora_hp_and_ult_rules(e, raw_hp)
	else:
		var hold_p1 := is_dewata_p1 or is_bandit_leader_p1
		var min_hp := 1 if hold_p1 else 0
		if hold_p1 and raw_hp <= 0:
			e["hp"] = 1
			e["pending_phase2"] = true
		else:
			e["hp"] = max(min_hp, raw_hp)
	_float_at(pos + Vector2(0, -52), "-%d" % amount, Color(1.0, 0.94, 0.56) if big_num else Color(1.0, 0.85, 0.4), big_num, "e_%d" % i)
	_log("%s menerima %d kerusakan." % [e["name"], amount])
	if spawn_default_slash:
		_burst(pos, Color(1, 0.8, 0.4))
		_slash(pos)
	if is_dewata_p1 and not bool(e.get("flying", false)) and not bool(e.get("pending_phase2", false)) and float(e["hp"]) <= float(e["max"]) * 0.5:
		_dewata_enter_flying(i)
	_update_unit(u, e, true, i)
	_flash(u, Color(1, 0.5, 0.4))
	_shake_unit(u)
	if int(e["hp"]) <= 0 and bool(e.get("dora_duel", false)):
		var d_aura: Timer = u.get("p2_aura_timer", null)
		if d_aura != null and is_instance_valid(d_aura):
			d_aura.stop()
			d_aura.queue_free()
			u["p2_aura_timer"] = null
	if int(e["hp"]) <= 0 and not String(e.get("bandit_role", "")).is_empty():
		_on_bandit_defeated(i)

func _sync_dora_pending_intent(e: Dictionary) -> void:
	if bool(e.get("dora_ult_charged", false)) or int(e.get("ult_casts", 0)) >= DORA_MAX_ULTS:
		return
	e["intent_skill"] = "himpun"
	e["intent_label"] = "Himpun · Celah!"
	e["i_hits"] = 0
	e["i_dmg"] = 0

func _apply_dora_hp_and_ult_rules(e: Dictionary, raw_hp: int) -> void:
	var p := int(e.get("phase", 1))
	var max_hp := int(e.get("max", 300))
	if p == 1 and int(e.get("phase2_hp", 0)) > 0:
		var p1_done := bool(e.get("dora_p1_ult_done", false))
		var p1_thr := int(round(float(max_hp) * DORA_P1_ULT_RATIO))
		if raw_hp <= 0:
			e["hp"] = 1
			if not p1_done and int(e.get("ult_casts", 0)) < DORA_MAX_ULTS:
				e["dora_p1_ult_pending"] = true
				e["dora_p1_lethal_held"] = true
				e["pending_phase2"] = false
				_sync_dora_pending_intent(e)
			else:
				e["pending_phase2"] = true
		else:
			e["hp"] = raw_hp
			if not p1_done and int(e.get("ult_casts", 0)) < DORA_MAX_ULTS and raw_hp <= p1_thr:
				e["dora_p1_ult_pending"] = true
				_sync_dora_pending_intent(e)
	else:
		var p2_done := bool(e.get("dora_p2_ult_done", false))
		var p2_thr := int(round(float(max_hp) * DORA_P2_ULT_RATIO))
		if raw_hp <= 0:
			if not p2_done and int(e.get("ult_casts", 0)) < DORA_MAX_ULTS:
				e["hp"] = 1
				e["dora_p2_ult_pending"] = true
				_sync_dora_pending_intent(e)
			else:
				e["hp"] = 0
		else:
			e["hp"] = raw_hp
			if not p2_done and int(e.get("ult_casts", 0)) < DORA_MAX_ULTS and raw_hp <= p2_thr:
				e["dora_p2_ult_pending"] = true
				_sync_dora_pending_intent(e)

func _mark_dora_ult_done(e: Dictionary) -> void:
	e["ult_casts"] = int(e.get("ult_casts", 0)) + 1
	e["dora_ult_charged"] = false
	if int(e.get("phase", 1)) == 1:
		e["dora_p1_ult_done"] = true
		e["dora_p1_ult_pending"] = false
		if bool(e.get("dora_p1_lethal_held", false)):
			e["dora_p1_lethal_held"] = false
			e["pending_phase2"] = true
	else:
		e["dora_p2_ult_done"] = true
		e["dora_p2_ult_pending"] = false

func _on_bandit_defeated(ei: int) -> void:
	var dead_role := String(enemies[ei].get("bandit_role", ""))
	if dead_role == "leader":
		var u: Dictionary = enemy_units[ei]
		var aura_t: Timer = u.get("p2_aura_timer", null)
		if aura_t != null and is_instance_valid(aura_t):
			aura_t.stop()
			aura_t.queue_free()
			u["p2_aura_timer"] = null
		# Pimpinan tumbang -> cabut buff Aba-Aba Serbu dari anak buah yang tersisa
		for j in enemies.size():
			if int(enemies[j]["hp"]) > 0 and bool(enemies[j].get("rallied", false)):
				enemies[j]["rallied"] = false
				enemies[j]["i_dmg"] = maxi(1, int(enemies[j]["i_dmg"]) - 2)
				_update_unit(enemy_units[j], enemies[j], true, j)
		_log("[color=#ffd870]Pimpinan Penyamun tumbang — barisan penyamun goyah![/color]")
	elif _alive_bandit_henchmen_count() == 0:
		for j in enemies.size():
			if int(enemies[j]["hp"]) > 0 and String(enemies[j].get("bandit_role", "")) == "leader":
				if not bool(enemies[j].get("last_stand", false)):
					enemies[j]["last_stand"] = true
					if int(enemies[j].get("phase", 1)) == 1 and String(enemies[j].get("intent_skill", "")) == "himpun":
						enemies[j]["intent_label"] = "Desak · Celah!"
						_update_unit(enemy_units[j], enemies[j], true, j)
					_log("[color=#ff8a54][b]Pimpinan Penyamun:[/b] \"Kalian tak berguna! Biar aku sendiri yang menghabisimu!\"[/color]")
					_float_at(_ucenter(enemy_units[j]) + Vector2(0, -108), "TERDESAK!", Color(1.0, 0.46, 0.28), false, "e_%d_ls" % j)
					_flash(enemy_units[j], Color(1.0, 0.45, 0.25))

func _start_bandit_p2_aura(u: Dictionary, ei: int) -> void:
	var old_t: Timer = u.get("p2_aura_timer", null)
	if old_t != null and is_instance_valid(old_t):
		old_t.stop()
		old_t.queue_free()
	var t := Timer.new()
	t.wait_time = 0.26
	t.autostart = true
	t.one_shot = false
	u["root"].add_child(t)
	u["p2_aura_timer"] = t
	t.timeout.connect(func() -> void:
		if over or ei >= enemies.size() or int(enemies[ei]["hp"]) <= 0 or not is_instance_valid(u["root"]):
			if is_instance_valid(t):
				t.stop()
				t.queue_free()
			return
		var vfx := _get_vfx()
		var base := _uground(u) + Vector2(randf_range(-28.0, 28.0), randf_range(-10.0, -56.0))
		var ember_col := Color(1.0, 0.38, 0.16) if randf() < 0.55 else Color(1.0, 0.78, 0.28)
		vfx.spawn_sparks(fx, base, ember_col, 2, 26.0, 74.0, -PI * 0.5 + randf_range(-0.32, 0.32), 0.40, 0.56)
	)

func _bandit_phase2_transform(ei: int) -> void:
	var e: Dictionary = enemies[ei]
	var u: Dictionary = enemy_units[ei]
	var vfx := _get_vfx()
	var ec := _ucenter(u)
	var eg := _uground(u)
	var amber := Color(1.0, 0.68, 0.26)
	var molten := Color(1.0, 0.34, 0.16)
	e["pending_phase2"] = false
	e["phase"] = 2
	e["skill_cycle"] = 0
	e["max"] = int(e.get("phase2_hp", 160))
	e["hp"] = e["max"]
	e["name"] = "Pimpinan (Murka)"
	u["name"].text = e["name"]
	u["idle"].pause()

	# 1. Himpun Murka Sinematik — gelap senja merah-bara, mandala bawah kaki, cincin pusaran naik
	_set_stage_dim(0.68, 0.28, Color(0.042, 0.014, 0.018))
	_set_guide_dim(true, 0.22)
	_cam_focus(ec, 1.22, 0.32)
	_pose(u, "windup")
	if _am:
		_am.play_sfx("gong", 0.0)
		_am.play_sfx("pusaka_charge", 0.0)
	vfx.spawn_mandala(stage, eg, 132.0, CRIMSON, amber, 1.48, 0.34, 1.45, PackedStringArray(), null, int(u["root"].z_index) - 2)
	vfx.spawn_rising_ring(fx, eg, 165.0, 88.0, CRIMSON, 0.76, 0.0)
	vfx.spawn_rising_ring(fx, eg, 185.0, 74.0, amber, 0.80, 0.16)
	vfx.spawn_telegraph_glint(fx, ec + Vector2(-28.0, -34.0), amber, 0.44)
	_rumble(10.0, 4)
	await _body_squash(u, Vector2(1.08, 0.90), 0.05, 0.24, Vector2(0.0, 4.0)).finished
	await _battle_timer(0.28, false).timeout

	# 2. Ledakan Bangkitan Fase II — petir merah-emas, retakan pasir, pergantian sprite Wujud Murka!
	if _am:
		_am.play_sfx("ultimate", 0.0)
		_am.play_sfx("slash", 0.02)
	_screen_flash(Color(0.96, 0.26, 0.12, 0.32))
	_escalate_pesisir_phase2()
	vfx.spawn_lightning_bolt(fx, Vector2(ec.x - 24.0, -60.0), eg, molten, Color(1.0, 0.92, 0.72), 7.8, 0.34, 61)
	vfx.spawn_lightning_bolt(fx, Vector2(ec.x + 28.0, -60.0), eg, amber, Color(1.0, 0.96, 0.82), 5.6, 0.30, 79)
	vfx.spawn_ground_crack(stage, eg, 114.0, molten, amber, 0.98, int(u["root"].z_index) - 1)
	vfx.spawn_shockwave(fx, eg, 94.0, molten, 0.58, 0.34, 0.16, 2.9, 0.88)
	vfx.spawn_shockwave(fx, ec, 74.0, amber, 0.50, 1.0, 0.18, 2.5, 0.78)
	vfx.spawn_sparks(fx, ec, molten, 26, 85.0, 245.0, 0.0, TAU, 0.64)
	vfx.spawn_sparks(fx, ec, amber, 18, 70.0, 210.0, -PI * 0.5, 1.8, 0.62)

	# Tukar seluruh set pose Pimpinan ke Wujud Fase II (mata bara, syal berkibar, golok menyala)
	_switch_unit_idle(u, "p2_idle")
	if u["poses"].has("p2_ready"):
		u["poses"]["ready"] = u["poses"]["p2_ready"]
	if u["poses"].has("p2_windup"):
		u["poses"]["windup"] = u["poses"]["p2_windup"]
	if u["poses"].has("p2_atk"):
		u["poses"]["atk"] = u["poses"]["p2_atk"]
	u["poses"]["hit"] = u["poses"].get("ready", u["poses"]["idle"])

	var spr: TextureRect = u["sprite"] as TextureRect
	if spr != null and spr.material is ShaderMaterial:
		var u_mat := spr.material as ShaderMaterial
		u_mat.set_shader_parameter("grade_tint", Color(1.04, 0.94, 0.86))
		u_mat.set_shader_parameter("grade_strength", 0.18)
		u_mat.set_shader_parameter("shadow_lift", 0.32)
		u_mat.set_shader_parameter("contrast_pow", 1.04)
		u_mat.set_shader_parameter("rim_color", Color(1.0, 0.44, 0.16))
		u_mat.set_shader_parameter("rim_strength", 0.68)
		u_mat.set_shader_parameter("rim_wrap", 0.13)
		u_mat.set_shader_parameter("bounce_color", Color(1.0, 0.36, 0.12))
		u_mat.set_shader_parameter("bounce_strength", 0.28)
		if bool(u.get("has_live_idle", false)):
			u_mat.set_shader_parameter("idle_mode", 0.0)
			u_mat.set_shader_parameter("idle_speed", 2.75)
			u_mat.set_shader_parameter("idle_breath", 1.24)
			u_mat.set_shader_parameter("idle_wind", 0.0)
	_pose(u, "ready")
	_float_at(ec + Vector2(0, -116), "FASE II · MURKA PENGUASA SELAT!", Color(1.0, 0.76, 0.34), true, "e_%d_p2" % ei)
	_log("[color=#ff8a54][b]FASE II — MURKA PENGUASA SELAT![/b] Pimpinan Penyamun membangkitkan amarah goloknya: \"Cukup main-mainnya! Rasakan tebasan sejati penguasa selat ini!\"[/color]")
	_rumble(14.0, 5)
	await _body_squash(u, Vector2(0.93, 1.10), -0.05, 0.22, Vector2(0.0, -10.0)).finished
	await _body_squash(u, u.get("formation_scale", Vector2.ONE), 0.0, 0.18, Vector2.ZERO).finished
	_pose(u, "idle")
	_start_bandit_p2_aura(u, ei)
	_roll_bandit_intent(e)
	_fix_target()
	_update_all_units()
	u["idle"].play()
	await _battle_timer(0.36, false).timeout
	_cam_reset(0.34)
	_set_stage_dim(0.0, 0.30)
	_set_guide_dim(false, 0.24)
	await _await_cam_settle()

class DewataOrbitFX extends Node2D:
	var target_visual: Control
	var host_root: Control
	var soft_orb_tex: Texture2D
	var orbit_center_base := Vector2(67.0, 62.0)
	var is_front := false
	var shared: Dictionary = {}

	const ORB_SPECS := [
		{"rx": 86.0, "ry": 24.0, "tilt": -0.20, "speed": 2.05, "y_off": 12.0, "phase": 0.0},
		{"rx": 74.0, "ry": 20.0, "tilt": 0.25, "speed": -2.35, "y_off": -12.0, "phase": 1.57},
		{"rx": 86.0, "ry": 24.0, "tilt": -0.20, "speed": 2.05, "y_off": 12.0, "phase": 3.14},
		{"rx": 74.0, "ry": 20.0, "tilt": 0.25, "speed": -2.35, "y_off": -12.0, "phase": 4.71},
	]

	func _ready() -> void:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat

	func _process(delta: float) -> void:
		if is_front:
			shared["t"] = float(shared.get("t", 0.0)) + delta
			shared["fade"] = minf(1.0, float(shared.get("fade", 0.0)) + delta * 2.2)
			var hidden: Array = shared.get("hidden", [false, false, false, false])
			var regrow: Array = shared.get("regrow", [1.0, 1.0, 1.0, 1.0])
			for i in regrow.size():
				if not bool(hidden[i]) and float(regrow[i]) < 1.0:
					regrow[i] = minf(1.0, float(regrow[i]) + delta * 2.4)
		queue_redraw()

	func _live_center() -> Vector2:
		var vy := target_visual.position.y if (target_visual != null and is_instance_valid(target_visual)) else -36.0
		return orbit_center_base + Vector2(0.0, vy)

	func _orb_local_pos(i: int, t_val: float, dt_ang: float = 0.0) -> Vector2:
		var sp: Dictionary = ORB_SPECS[i]
		var ang := float(sp["phase"]) + t_val * float(sp["speed"]) + dt_ang
		return Vector2(cos(ang) * float(sp["rx"]), sin(ang) * float(sp["ry"])).rotated(float(sp["tilt"])) + _live_center() + Vector2(0.0, float(sp["y_off"]))

	func detach_next_orb() -> Dictionary:
		var hidden: Array = shared.get("hidden", [false, false, false, false])
		var regrow: Array = shared.get("regrow", [1.0, 1.0, 1.0, 1.0])
		var t_val := float(shared.get("t", 0.0))
		var best_i := -1
		var best_score := -9999.0
		for i in ORB_SPECS.size():
			if bool(hidden[i]):
				continue
			var sp: Dictionary = ORB_SPECS[i]
			var ang := float(sp["phase"]) + t_val * float(sp["speed"])
			# Pilih bola yang paling terlihat di sisi depan/kiri (menghadap Aji Saka)
			var score := sin(ang) * 1.4 - cos(ang) * 0.9
			if score > best_score:
				best_score = score
				best_i = i
		if best_i < 0:
			best_i = 0
		hidden[best_i] = true
		regrow[best_i] = 0.0
		var local_p := _orb_local_pos(best_i, t_val)
		var stage_p := (host_root.position if (host_root != null and is_instance_valid(host_root)) else Vector2.ZERO) + local_p
		return {"idx": best_i, "pos": stage_p}

	func regrow_all_orbs() -> void:
		var hidden: Array = shared.get("hidden", [false, false, false, false])
		var regrow: Array = shared.get("regrow", [1.0, 1.0, 1.0, 1.0])
		for i in hidden.size():
			if bool(hidden[i]):
				hidden[i] = false
				regrow[i] = 0.0

	func _draw_soft_glow(pos: Vector2, rad: float, col: Color) -> void:
		if soft_orb_tex != null:
			draw_texture_rect(soft_orb_tex, Rect2(pos - Vector2(rad, rad), Vector2(rad * 2.0, rad * 2.0)), false, col)
		else:
			draw_circle(pos, rad * 0.55, col)

	func _draw() -> void:
		var t_val := float(shared.get("t", 0.0))
		var fade := float(shared.get("fade", 1.0))
		if fade <= 0.01:
			return
		var center := _live_center()
		var crimson := Color(0.95, 0.22, 0.14)
		var amber := Color(1.0, 0.62, 0.22)
		var gold := Color(1.0, 0.86, 0.48)
		var hot := Color(1.0, 0.97, 0.86)

		# 1. Dua pita cincin sihir elips super halus (polyline kontinyu 48 titik per sisi, bebas garis putus/bergerigi)
		var rings := [
			{"rx": 86.0, "ry": 24.0, "tilt": -0.20, "speed": 1.45, "col": crimson, "core": amber, "y_off": 12.0},
			{"rx": 74.0, "ry": 20.0, "tilt": 0.25, "speed": -1.75, "col": amber, "core": gold, "y_off": -12.0},
		]
		var steps := 48
		for rg: Dictionary in rings:
			var rx := float(rg["rx"])
			var ry := float(rg["ry"])
			var tilt := float(rg["tilt"])
			var spd := float(rg["speed"])
			var y_off := float(rg["y_off"])
			var rcol: Color = rg["col"]
			var ccol: Color = rg["core"]
			var pts := PackedVector2Array()
			var cols_outer := PackedColorArray()
			var cols_inner := PackedColorArray()
			var a_start := 0.0 if is_front else PI
			var a_end := PI if is_front else TAU
			for s in range(steps + 1):
				var frac := float(s) / float(steps)
				var ang := lerpf(a_start, a_end, frac)
				var p := Vector2(cos(ang) * rx, sin(ang) * ry).rotated(tilt) + center + Vector2(0.0, y_off)
				pts.append(p)
				var edge_soft := sin(frac * PI)
				var shimmer := 0.62 + 0.38 * sin(ang * 2.0 - t_val * spd * 2.0)
				var depth_w := (0.34 + 0.50 * edge_soft) if is_front else (0.18 + 0.26 * edge_soft)
				var a := depth_w * shimmer * fade
				cols_outer.append(Color(rcol.r, rcol.g, rcol.b, a * 0.42))
				cols_inner.append(Color(ccol.r, ccol.g, ccol.b, a * 0.78))
			draw_polyline_colors(pts, cols_outer, 6.5, true)
			draw_polyline_colors(pts, cols_inner, 1.8, true)

		# 2. 4 Bola Sihir Melayang Halus (volumetric soft-orb + ekor pita mulus + kilau bintang)
		var hidden: Array = shared.get("hidden", [false, false, false, false])
		var regrow: Array = shared.get("regrow", [1.0, 1.0, 1.0, 1.0])
		for i in ORB_SPECS.size():
			if bool(hidden[i]):
				continue
			var grow := float(regrow[i])
			var sc_grow := ease(grow, 0.35)
			if sc_grow <= 0.02:
				continue
			var sp: Dictionary = ORB_SPECS[i]
			var spd := float(sp["speed"])
			var ang := float(sp["phase"]) + t_val * spd
			var orb_front := sin(ang) >= 0.0
			if orb_front != is_front:
				continue
			var depth_s := (0.94 + 0.22 * clampf(sin(ang), 0.0, 1.0)) if is_front else (0.72 + 0.14 * (1.0 + sin(ang)))
			var orb_alpha := (0.95 if is_front else 0.62) * fade * sc_grow
			# Ekor pita komet halus (14 sub-segmen kontinyu tanpa titik-titik putus)
			var trail_pts := PackedVector2Array()
			var trail_cols := PackedColorArray()
			var trail_dir := -1.0 if spd > 0.0 else 1.0
			var trail_n := 14
			for tr in range(trail_n + 1):
				var tf := float(tr) / float(trail_n)
				var tp := _orb_local_pos(i, t_val, trail_dir * tf * 0.68)
				trail_pts.append(tp)
				var tc := gold.lerp(crimson, clampf(tf * 1.25, 0.0, 1.0))
				var ta := pow(1.0 - tf, 1.7) * 0.62 * orb_alpha
				trail_cols.append(Color(tc.r, tc.g, tc.b, ta))
			draw_polyline_colors(trail_pts, trail_cols, 5.4 * depth_s * sc_grow, true)

			var op := trail_pts[0]
			var pulse := 1.0 + 0.08 * sin(t_val * 5.2 + float(i) * 1.7)
			var r_s := depth_s * sc_grow * pulse
			_draw_soft_glow(op, 26.0 * r_s, Color(crimson.r, crimson.g, crimson.b, 0.44 * orb_alpha))
			_draw_soft_glow(op, 15.0 * r_s, Color(amber.r, amber.g, amber.b, 0.78 * orb_alpha))
			_draw_soft_glow(op, 7.6 * r_s, Color(hot.r, hot.g, hot.b, 0.96 * orb_alpha))
			# Kilau bintang 4-sudut tipis
			var ray_l := 11.5 * r_s
			var ray_col := Color(hot.r, hot.g, hot.b, 0.56 * orb_alpha)
			draw_line(op - Vector2(ray_l, 0.0), op + Vector2(ray_l, 0.0), ray_col, 1.3, true)
			draw_line(op - Vector2(0.0, ray_l * 0.85), op + Vector2(0.0, ray_l * 0.85), ray_col, 1.3, true)

		# 3. Bara levitasi lembut naik dari lantai di belakang Prabu
		if not is_front:
			for k in 7:
				var ph := fposmod(t_val * 0.58 + float(k) * 0.143, 1.0)
				var sx := orbit_center_base.x + sin(float(k) * 2.3 + t_val * 1.6) * (22.0 + 24.0 * (1.0 - ph))
				var sy := 142.0 - ph * 116.0
				var sa := sin(ph * PI) * 0.42 * fade
				var sc := crimson.lerp(gold, ph)
				_draw_soft_glow(Vector2(sx, sy), 6.0 + (1.0 - ph) * 4.0, Color(sc.r, sc.g, sc.b, sa))

class DewataOrbProjectile extends Node2D:
	var soft_orb_tex: Texture2D
	var _pts: Array[Vector2] = []
	var _t := 0.0
	var glow_scale := 1.0

	func _ready() -> void:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat

	func push_pos(world_pos: Vector2) -> void:
		position = world_pos
		_pts.push_front(world_pos)
		while _pts.size() > 16:
			_pts.pop_back()
		queue_redraw()

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var crimson := Color(0.96, 0.22, 0.14)
		var amber := Color(1.0, 0.62, 0.22)
		var hot := Color(1.0, 0.97, 0.88)
		if _pts.size() >= 2:
			var lpts := PackedVector2Array()
			var cols_w := PackedColorArray()
			var cols_c := PackedColorArray()
			for i in _pts.size():
				var tf := float(i) / float(_pts.size() - 1)
				lpts.append(_pts[i] - position)
				var c := amber.lerp(crimson, clampf(tf * 1.3, 0.0, 1.0))
				var a := pow(1.0 - tf, 1.55)
				cols_w.append(Color(c.r, c.g, c.b, a * 0.55))
				cols_c.append(Color(hot.r, hot.g, hot.b, a * 0.85))
			draw_polyline_colors(lpts, cols_w, 16.0 * glow_scale, true)
			draw_polyline_colors(lpts, cols_c, 5.2 * glow_scale, true)
		var pulse := (1.0 + 0.10 * sin(_t * 22.0)) * glow_scale
		if soft_orb_tex != null:
			for layer in [
				{"r": 38.0 * pulse, "c": Color(crimson.r, crimson.g, crimson.b, 0.58)},
				{"r": 22.0 * pulse, "c": Color(amber.r, amber.g, amber.b, 0.88)},
				{"r": 11.0 * pulse, "c": Color(hot.r, hot.g, hot.b, 1.0)},
			]:
				var rr := float(layer["r"])
				draw_texture_rect(soft_orb_tex, Rect2(-rr, -rr, rr * 2.0, rr * 2.0), false, layer["c"])
		else:
			draw_circle(Vector2.ZERO, 16.0 * pulse, crimson)
			draw_circle(Vector2.ZERO, 8.0 * pulse, hot)

class DewataGiantAuraFX extends Node2D:
	var soft_orb_tex: Texture2D
	var foot_center := Vector2(67.0, 144.0)
	var is_front := false
	var _t := 0.0
	var _fade := 0.0

	func _process(delta: float) -> void:
		_t += delta
		_fade = minf(1.0, _fade + delta * 1.8)
		queue_redraw()

	func _draw_ellip_glow(pos: Vector2, rx: float, ry: float, col: Color) -> void:
		if soft_orb_tex != null:
			draw_texture_rect(soft_orb_tex, Rect2(pos.x - rx, pos.y - ry, rx * 2.0, ry * 2.0), false, col)

	func _draw() -> void:
		if _fade <= 0.01:
			return
		var dark_ao := Color(0.04, 0.012, 0.014)
		var dark_mist := Color(0.16, 0.028, 0.032)
		var crimson := Color(0.86, 0.16, 0.12)
		var ember := Color(1.0, 0.50, 0.18)

		if not is_front:
			# 1. Kolam bayangan pekat & oklusi luas menancapkan massa raksasa ke lantai batu istana
			var fc := foot_center + Vector2(-14.0, 2.0)
			_draw_ellip_glow(fc, 238.0, 48.0, Color(dark_ao.r, dark_ao.g, dark_ao.b, 0.68 * _fade))
			_draw_ellip_glow(fc + Vector2(-12.0, -4.0), 192.0, 32.0, Color(dark_ao.r, dark_ao.g, dark_ao.b, 0.92 * _fade))
			_draw_ellip_glow(fc + Vector2(-8.0, -10.0), 166.0, 22.0, Color(dark_mist.r, dark_mist.g, dark_mist.b, 0.85 * _fade))
			# Bayangan ekstra di bawah cakar kanan raksasa
			_draw_ellip_glow(foot_center + Vector2(142.0, -4.0), 72.0, 20.0, Color(dark_ao.r, dark_ao.g, dark_ao.b, 0.72 * _fade))
			# Pendar retakan bara samar di lantai batu di bawah tubuh raksasa
			var glow_p := (0.28 + 0.08 * sin(_t * 2.2)) * _fade
			_draw_ellip_glow(fc + Vector2(-24.0, -4.0), 204.0, 34.0, Color(crimson.r, crimson.g, crimson.b, glow_p))
			_draw_ellip_glow(fc + Vector2(-34.0, -2.0), 120.0, 16.0, Color(ember.r, ember.g, ember.b, glow_p * 0.55))
			# Asap gelap pekat mengepul di belakang punggung & bahu raksasa (menyelimuti siluet agar menyatu dengan latar istana)
			for i in 9:
				var ph := fposmod(_t * 0.26 + float(i) * 0.111, 1.0)
				var px := foot_center.x - 145.0 + float(i) * 36.0 + sin(_t * 1.1 + float(i) * 1.9) * 14.0
				var py := foot_center.y - 24.0 - ph * 165.0
				var pa := sin(ph * PI) * 0.46 * _fade
				var pr := 54.0 + ph * 38.0
				_draw_ellip_glow(Vector2(px, py), pr, pr * 0.76, Color(dark_mist.r, dark_mist.g, dark_mist.b, pa))
		else:
			# 2. Kabut bayangan pekat menyelimuti dasar tubuh raksasa — meluluhkan tepi bawah agar benar-benar muncul dari lantai (bukan tempelan!)
			var base_dark := Color(0.09, 0.014, 0.018)
			_draw_ellip_glow(foot_center + Vector2(-22.0, -6.0), 174.0, 24.0, Color(base_dark.r, base_dark.g, base_dark.b, 0.58 * _fade))
			for i in 8:
				var drift := sin(_t * 0.92 + float(i) * 1.15) * 16.0
				var mx := foot_center.x - 152.0 + float(i) * 44.0 + drift
				var my := foot_center.y - 9.0 + cos(_t * 1.05 + float(i) * 1.4) * 5.0
				var ma := (0.52 + 0.14 * sin(_t * 1.55 + float(i))) * _fade
				_draw_ellip_glow(Vector2(mx, my), 58.0, 21.0, Color(dark_mist.r, dark_mist.g, dark_mist.b, ma))
			# Bias pantulan cahaya obor istana hangat tipis melintasi bagian bawah rahang kiri & perut raksasa
			var warm_p := (0.14 + 0.05 * sin(_t * 3.1)) * _fade
			_draw_ellip_glow(foot_center + Vector2(-95.0, -48.0), 110.0, 62.0, Color(ember.r, ember.g, ember.b, warm_p))
			# Bara api halus dari obor istana yang naik melewati tepi depan raksasa
			for k in 10:
				var ph := fposmod(_t * 0.44 + float(k) * 0.10, 1.0)
				var ex := foot_center.x - 155.0 + fposmod(float(k) * 43.0, 315.0) + sin(_t * 2.1 + float(k) * 1.7) * 16.0
				var ey := foot_center.y + 4.0 - ph * 175.0
				var ea := sin(ph * PI) * 0.72 * _fade
				var ec := ember.lerp(Color(1.0, 0.90, 0.60), ph * 0.5)
				_draw_ellip_glow(Vector2(ex, ey), 5.0, 5.0, Color(ec.r, ec.g, ec.b, ea))

func _start_dewata_giant_fx(u: Dictionary) -> void:
	_stop_dewata_giant_fx(u)
	var r: Control = u["root"] as Control
	var orb_tex := _get_vfx().get_soft_orb_tex()
	var fc := Vector2(float(u["w"]) * 0.5, float(u["h"]) - 4.0)

	var back := DewataGiantAuraFX.new()
	back.name = "DewataGiantBack"
	back.soft_orb_tex = orb_tex
	back.foot_center = fc
	back.is_front = false
	back.z_index = -1
	r.add_child(back)
	u["dewata_giant_back"] = back

	var front := DewataGiantAuraFX.new()
	front.name = "DewataGiantFront"
	front.soft_orb_tex = orb_tex
	front.foot_center = fc
	front.is_front = true
	front.z_index = 1
	r.add_child(front)
	u["dewata_giant_front"] = front

func _stop_dewata_giant_fx(u: Dictionary) -> void:
	for k: String in ["dewata_giant_back", "dewata_giant_front"]:
		var n: Node = u.get(k, null) as Node
		if n != null and is_instance_valid(n):
			n.queue_free()
		u[k] = null

func _sync_unit_marker(u: Dictionary, d: Dictionary) -> void:
	if not u.has("marker") or not is_instance_valid(u["marker"]):
		return
	var marker: Label = u["marker"] as Label
	var target_y := -34.0
	var target_x := 0.0
	if String(u.get("style", "")) == "dewata_boss":
		var spr: Control = u.get("sprite", null) as Control
		var h_u := float(u["h"])
		if int(d.get("phase", 1)) >= 2:
			# s6/s6_hd bbox top ratio = 123 / 400 = 0.3075; geser sedikit ke kiri agar tepat di atas punuk kepala raksasa
			var msz := spr.size if spr != null else DEWATA_P2_SIZE
			var top_y := (h_u - msz.y) + msz.y * (123.0 / 400.0)
			target_y = top_y - 34.0
			target_x = -42.0
		elif bool(d.get("flying", false)):
			# s2/s2_hd bbox top ratio = 35 / 480 = 0.0729, hover bob peak = DEWATA_FLY_Y - 4.5
			var fsz := spr.size if spr != null else Vector2(135.8, 169.7)
			var top_y := (DEWATA_FLY_Y - 4.5) + (h_u - fsz.y) + fsz.y * (35.0 / 480.0)
			target_y = top_y - 34.0
		else:
			# s4/s4_hd bbox top ratio = 102 / 480 = 0.2125
			var ssz := spr.size if spr != null else Vector2(135.8, 169.7)
			var top_y := (h_u - ssz.y) + ssz.y * (102.0 / 480.0)
			target_y = top_y - 34.0
	if absf(float(u.get("marker_y", -9999.0)) - target_y) > 0.5 or absf(marker.position.x - target_x) > 0.5:
		u["marker_y"] = target_y
		marker.position = Vector2(target_x, target_y)
		marker.size.x = float(u["w"])

func _start_dewata_flying_fx(u: Dictionary) -> void:
	_stop_dewata_flying_fx(u)
	var r: Control = u["root"] as Control
	var vis: Control = u["visual"] as Control
	var orb_tex := _get_vfx().get_soft_orb_tex()
	var shared := {
		"t": 0.0,
		"fade": 0.0,
		"hidden": [false, false, false, false],
		"regrow": [1.0, 1.0, 1.0, 1.0],
	}
	u["dewata_orbit_state"] = shared
	var cbase := Vector2(float(u["w"]) * 0.5, float(u["h"]) * 0.44)

	var back := DewataOrbitFX.new()
	back.name = "DewataOrbitBack"
	back.target_visual = vis
	back.host_root = r
	back.soft_orb_tex = orb_tex
	back.orbit_center_base = cbase
	back.is_front = false
	back.shared = shared
	back.z_index = -1
	r.add_child(back)
	u["dewata_orbit_back"] = back

	var front := DewataOrbitFX.new()
	front.name = "DewataOrbitFront"
	front.target_visual = vis
	front.host_root = r
	front.soft_orb_tex = orb_tex
	front.orbit_center_base = cbase
	front.is_front = true
	front.shared = shared
	front.z_index = 2
	r.add_child(front)
	u["dewata_orbit_front"] = front

	var htw := create_tween().set_loops()
	htw.tween_property(vis, "position:y", DEWATA_FLY_Y - 4.5, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	htw.tween_property(vis, "position:y", DEWATA_FLY_Y + 4.5, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	u["dewata_hover_tw"] = htw

func _stop_dewata_flying_fx(u: Dictionary) -> void:
	var htw: Tween = u.get("dewata_hover_tw", null) as Tween
	if htw != null and htw.is_valid():
		htw.kill()
	u["dewata_hover_tw"] = null
	for k: String in ["dewata_orbit_back", "dewata_orbit_front"]:
		var n: Node = u.get(k, null) as Node
		if n != null and is_instance_valid(n):
			n.queue_free()
		u[k] = null

func _dewata_enter_flying(ei: int) -> void:
	var e: Dictionary = enemies[ei]
	var u: Dictionary = enemy_units[ei]
	var vfx := _get_vfx()
	e["flying"] = true
	_switch_unit_idle(u, "s2")
	var spr_f: Control = u.get("sprite", null)
	if spr_f != null and spr_f.material is ShaderMaterial:
		var fm := spr_f.material as ShaderMaterial
		fm.set_shader_parameter("idle_face_uv", Vector2(0.404, 0.213))
		fm.set_shader_parameter("idle_mode", 1.0)
		fm.set_shader_parameter("idle_speed", 2.05)
		fm.set_shader_parameter("idle_breath", 1.05)
		fm.set_shader_parameter("idle_wind", 0.0)
	if u["poses"].has("s1"):
		u["poses"]["hit"] = u["poses"]["s1"]
	_pose(u, "idle")
	var lift_tw := create_tween().set_parallel(true)
	lift_tw.tween_property(u["visual"], "position:y", DEWATA_FLY_Y, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if u.has("shadow") and is_instance_valid(u["shadow"]):
		lift_tw.tween_property(u["shadow"], "scale", Vector2(0.76, 0.76), 0.42).set_trans(Tween.TRANS_SINE)
		lift_tw.tween_property(u["shadow"], "modulate:a", 0.56, 0.42).set_trans(Tween.TRANS_SINE)
	if u.has("shadow_cast") and u["shadow_cast"] != null and is_instance_valid(u["shadow_cast"]):
		lift_tw.tween_property(u["shadow_cast"], "modulate:a", 0.42, 0.42).set_trans(Tween.TRANS_SINE)
	lift_tw.chain().tween_callback(func() -> void:
		if not bool(u.get("dead", false)) and int(e.get("phase", 1)) == 1 and bool(e.get("flying", false)):
			_start_dewata_flying_fx(u)
	)
	_sync_unit_marker(u, e)
	var eg := _uground(u)
	var ec := _ucenter(u) + Vector2(0.0, DEWATA_FLY_Y * 0.65)
	vfx.spawn_mandala(stage, eg, 118.0, CRIMSON, Color(1.0, 0.56, 0.24), 1.25, 0.34, 1.4, PackedStringArray(), null, int(u["root"].z_index) - 2)
	vfx.spawn_rising_ring(fx, eg, 152.0, 78.0, CRIMSON, 0.68, 0.0)
	vfx.spawn_rising_ring(fx, eg, 168.0, 64.0, Color(1.0, 0.56, 0.24), 0.74, 0.14)
	vfx.spawn_lightning_bolt(fx, ec + Vector2(36.0, -140.0), eg, CRIMSON, Color(1.0, 0.86, 0.72), 6.0, 0.28, 71)
	vfx.spawn_shockwave(fx, eg, 84.0, CRIMSON, 0.52, 0.34, 0.16, 2.5, 0.85)
	vfx.spawn_sparks(fx, ec, CRIMSON.lightened(0.2), 28, 70.0, 210.0, 0.0, TAU, 0.56)
	_roll_dewata_intent(e)
	_update_unit(u, e, true, ei)
	_log("[color=#e87a4a]Prabu Dewata Cengkar murka dan melayang tinggi di udara dengan lingkaran sihir![/color]")

func _dewata_phase2_transform(ei: int) -> void:
	var e: Dictionary = enemies[ei]
	var u: Dictionary = enemy_units[ei]
	var vfx := _get_vfx()
	var ec := _ucenter(u)
	var eg := _uground(u)
	e["pending_phase2"] = false
	e["phase"] = 2
	e["flying"] = false
	e["skill_cycle"] = 0
	e["max"] = int(e.get("phase2_hp", 140))
	e["hp"] = e["max"]
	e["name"] = "Dewata Cengkar (Raksasa)"
	u["name"].text = e["name"]
	u["name"].add_theme_font_size_override("font_size", 10)
	u["idle"].pause()
	# Transformasi Fase II SINEMATIK TANPA BANNER MERAH POLOS: gerhana merah kelam + zoom bos + petir + retakan lantai!
	_set_stage_dim(0.76, 0.28, Color(0.06, 0.01, 0.01))
	_set_guide_dim(true, 0.22)
	_cam_focus(ec, 1.20, 0.34)
	if _am:
		_am.play_sfx("phase_roar", 0.0)
		_am.play_sfx("pusaka_charge", 0.0)
	vfx.spawn_mandala(stage, eg, 150.0, CRIMSON, Color(1.0, 0.52, 0.20), 1.60, 0.34, 1.35, PackedStringArray(), null, int(u["root"].z_index) - 2)
	vfx.spawn_rising_ring(fx, eg, 180.0, 96.0, CRIMSON, 0.78, 0.0)
	vfx.spawn_rising_ring(fx, eg, 195.0, 82.0, Color(1.0, 0.54, 0.22), 0.82, 0.18)
	_rumble(12.0, 5)
	await _battle_timer(0.54, false).timeout

	if _am:
		_am.play_sfx("ultimate", 0.0)
		_am.play_bgm("boss_cengkar_p2", 0.85)
	_screen_flash(Color(0.88, 0.14, 0.10, 0.36))
	vfx.spawn_lightning_bolt(fx, Vector2(ec.x - 28.0, -60.0), eg, CRIMSON, Color(1.0, 0.88, 0.78), 9.0, 0.34, 83)
	vfx.spawn_lightning_bolt(fx, Vector2(ec.x + 34.0, -60.0), eg, Color(1.0, 0.44, 0.18), Color(1.0, 0.94, 0.80), 6.5, 0.30, 97)
	vfx.spawn_ground_crack(stage, eg, 126.0, CRIMSON, Color(1.0, 0.68, 0.34), 1.05, int(u["root"].z_index) - 1)
	vfx.spawn_shockwave(fx, eg, 98.0, CRIMSON, 0.62, 0.34, 0.16, 3.0, 0.90)
	vfx.spawn_shockwave(fx, ec, 78.0, Color(1.0, 0.48, 0.22), 0.54, 1.0, 0.18, 2.7, 0.78)
	vfx.spawn_sparks(fx, ec, CRIMSON.lightened(0.24), 38, 85.0, 260.0, 0.0, TAU, 0.68)

	_stop_dewata_flying_fx(u)
	u["visual"].position.y = 0.0
	var r: Control = u["root"] as Control
	var p2_home := Vector2(DEWATA_P2_FOOT.x - float(u["w"]) * 0.5, DEWATA_P2_FOOT.y - float(u["h"]))
	r.position = p2_home
	u["home"] = p2_home
	r.z_index = int(DEWATA_P2_FOOT.y)
	_switch_unit_idle(u, "s6")
	if u["poses"].has("s7"):
		u["poses"]["hit"] = u["poses"]["s7"]
	var spr: TextureRect = u["sprite"] as TextureRect
	var msz := DEWATA_P2_SIZE
	spr.size = msz
	spr.position = Vector2((float(u["w"]) - msz.x) / 2.0, float(u["h"]) - msz.y)
	spr.pivot_offset = Vector2(msz.x / 2.0, msz.y)
	spr.scale = Vector2(0.62, 0.62)
	if u.has("btn") and is_instance_valid(u["btn"]):
		var ubtn: Button = u["btn"] as Button
		ubtn.position = spr.position + Vector2(36.0, 68.0)
		ubtn.size = Vector2(msz.x - 72.0, msz.y - 68.0)
	if u.has("shadow") and is_instance_valid(u["shadow"]):
		var sh: TextureRect = u["shadow"]
		sh.scale = Vector2.ONE
		sh.modulate.a = 1.0
		sh.size = Vector2(msz.x - 42.0, 34.0)
		sh.position = Vector2((float(u["w"]) - sh.size.x) / 2.0, float(u["h"]) - 20.0)
		sh.pivot_offset = sh.size * 0.5
	if u.has("shadow_cast") and u["shadow_cast"] != null and is_instance_valid(u["shadow_cast"]):
		var shc: TextureRect = u["shadow_cast"]
		shc.modulate.a = 1.0
		shc.size = Vector2(msz.x - 10.0, 26.0)
		shc.position = Vector2((float(u["w"]) - shc.size.x) / 2.0 - 16.0, float(u["h"]) - 14.0)
	_sync_unit_marker(u, e)
	if spr.material is ShaderMaterial:
		var u_mat := spr.material as ShaderMaterial
		# Penyatuan pencahayaan obor istana hangat, rim api kiri-atas (lebar 8px untuk tekstur HD 1280px), pantulan lantai, & feather tepi dasar agar menyatu mulus (tidak seperti tempelan)
		u_mat.set_shader_parameter("grade_tint", Color(1.08, 0.75, 0.52))
		u_mat.set_shader_parameter("grade_strength", 0.54)
		u_mat.set_shader_parameter("shadow_tint", Color(0.12, 0.025, 0.024))
		u_mat.set_shader_parameter("shadow_lift", 0.18)
		u_mat.set_shader_parameter("contrast_pow", 1.15)
		u_mat.set_shader_parameter("rim_color", Color(1.0, 0.56, 0.18))
		u_mat.set_shader_parameter("rim_dir", Vector2(-0.78, -0.62))
		u_mat.set_shader_parameter("rim_strength", 1.15)
		u_mat.set_shader_parameter("rim_width", 8.0)
		u_mat.set_shader_parameter("rim_wrap", 0.30)
		u_mat.set_shader_parameter("bounce_color", Color(1.0, 0.42, 0.14))
		u_mat.set_shader_parameter("bounce_strength", 0.45)
		u_mat.set_shader_parameter("bottom_fade", 0.13)
		u_mat.set_shader_parameter("sprite_detail", 0.32)
		u_mat.set_shader_parameter("idle_face_uv", Vector2(0.32, 0.44))
		u_mat.set_shader_parameter("idle_mode", 2.0)
		u_mat.set_shader_parameter("idle_speed", 1.90)
		u_mat.set_shader_parameter("idle_breath", 1.40)
		u_mat.set_shader_parameter("idle_wind", 1.25)
	_start_dewata_giant_fx(u)
	_pose(u, "idle")
	var pop := create_tween()
	pop.tween_property(spr, "scale", Vector2(1.08, 1.08), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(spr, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE)
	_escalate_istana_phase2()
	_rumble(16.0, 6)
	await pop.finished
	_roll_dewata_intent(e)
	_update_unit(u, e, true, ei)
	_log("[color=#ff5848][b]FASE II![/b] Prabu Dewata Cengkar berubah menjadi Monster Merah Raksasa![/color]")
	u["idle"].play()
	await _battle_timer(0.42, false).timeout
	_cam_reset(0.36)
	_set_stage_dim(0.0, 0.34)
	_set_guide_dim(false, 0.28)
	await _await_cam_settle()

func _escalate_istana_phase2() -> void:
	if _arena_light_mat != null:
		var ltw := create_tween().set_parallel(true)
		ltw.tween_method(func(c: Color) -> void: _arena_light_mat.set_shader_parameter("torch_color", c), Color(1.0, 0.54, 0.19), Color(1.0, 0.40, 0.15), 0.45)
		ltw.tween_method(func(v: float) -> void: _arena_light_mat.set_shader_parameter("torch_strength", v), 0.22, 0.30, 0.45)
		ltw.tween_method(func(v: float) -> void: _arena_light_mat.set_shader_parameter("torch_sec_strength", v), 0.26, 0.34, 0.45)
		ltw.tween_method(func(v: float) -> void: _arena_light_mat.set_shader_parameter("floor_glow_strength", v), 0.16, 0.22, 0.45)
		ltw.tween_method(func(v: float) -> void: _arena_light_mat.set_shader_parameter("arch_glow_strength", v), 0.14, 0.06, 0.45)
	if _stage_grade != null and is_instance_valid(_stage_grade) and _stage_grade.material is ShaderMaterial:
		var sg_mat := _stage_grade.material as ShaderMaterial
		_apply_stage_grade_cfg(sg_mat, {
			"exposure": 0.98, "contrast": 1.10, "highlight_roll": 0.28, "saturation": 1.09,
			"shadow_tint": Color(0.80, 0.82, 1.00), "mid_tint": Color(1.03, 0.94, 0.92),
			"high_tint": Color(1.09, 0.89, 0.76), "vignette_amt": 0.45, "vignette_col": Color(0.032, 0.016, 0.022),
		})

func _escalate_majeti_phase2() -> void:
	var dur := 0.65
	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _stage_grade != null and is_instance_valid(_stage_grade) and _stage_grade.material is ShaderMaterial:
		var sg_mat := _stage_grade.material as ShaderMaterial
		tw.tween_method(func(v: float) -> void: sg_mat.set_shader_parameter("exposure", v), 1.01, 0.98, dur)
		tw.tween_method(func(v: float) -> void: sg_mat.set_shader_parameter("contrast", v), 1.05, 1.08, dur)
		tw.tween_method(func(v: float) -> void: sg_mat.set_shader_parameter("highlight_roll", v), 0.44, 0.42, dur)
		tw.tween_method(func(v: float) -> void: sg_mat.set_shader_parameter("saturation", v), 1.05, 1.07, dur)
		tw.tween_method(func(c: Color) -> void: sg_mat.set_shader_parameter("shadow_tint", c), Color(0.84, 0.86, 1.08), Color(0.79, 0.77, 1.06), dur)
		tw.tween_method(func(c: Color) -> void: sg_mat.set_shader_parameter("mid_tint", c), Color(1.01, 0.97, 0.94), Color(1.03, 0.93, 0.90), dur)
		tw.tween_method(func(c: Color) -> void: sg_mat.set_shader_parameter("high_tint", c), Color(1.06, 0.92, 0.80), Color(1.05, 0.89, 0.77), dur)
		tw.tween_method(func(v: float) -> void: sg_mat.set_shader_parameter("vignette_amt", v), 0.31, 0.39, dur)
		tw.tween_method(func(c: Color) -> void: sg_mat.set_shader_parameter("vignette_col", c), Color(0.034, 0.022, 0.032), Color(0.042, 0.018, 0.028), dur)
	if _arena_fog_mat != null:
		tw.tween_method(func(c: Color) -> void: _arena_fog_mat.set_shader_parameter("grade_color", c), Color(0.09, 0.05, 0.085), Color(0.11, 0.042, 0.072), dur)
		tw.tween_method(func(v: float) -> void: _arena_fog_mat.set_shader_parameter("grade_alpha", v), 0.07, 0.16, dur)
		tw.tween_method(func(v: float) -> void: _arena_fog_mat.set_shader_parameter("center_grade_fill", v), 0.0, 0.22, dur)
		tw.tween_method(func(v: float) -> void: _arena_fog_mat.set_shader_parameter("haze_strength", v), 0.07, 0.10, dur)
	if _arena_light_mat != null:
		tw.tween_method(func(c: Color) -> void: _arena_light_mat.set_shader_parameter("horizon_color", c), Color(1.0, 0.56, 0.24), Color(1.0, 0.44, 0.18), dur)
		tw.tween_method(func(v: float) -> void: _arena_light_mat.set_shader_parameter("horizon_strength", v), 0.16, 0.21, dur)
		tw.tween_method(func(c: Color) -> void: _arena_light_mat.set_shader_parameter("sea_glint_color", c), Color(1.0, 0.80, 0.48), Color(1.0, 0.62, 0.30), dur)
		tw.tween_method(func(v: float) -> void: _arena_light_mat.set_shader_parameter("sea_glint_strength", v), 0.11, 0.07, dur)
	if _arena_particles != null and is_instance_valid(_arena_particles):
		_arena_particles.color = Color(1.0, 0.50, 0.20, 0.56)
		_arena_particles.direction = Vector2(-0.34, -0.90)

func _apply_bandit_unit_grade(mat: ShaderMaterial, brole: String) -> void:
	if mat == null:
		return
	match brole:
		"scout":
			# Redam sedikit warna terang Pengintai agar fokus tetap pada Sembada & Pimpinan
			mat.set_shader_parameter("grade_tint", Color(0.94, 0.89, 0.82))
			mat.set_shader_parameter("grade_strength", 0.26)
			mat.set_shader_parameter("shadow_lift", 0.18)
			mat.set_shader_parameter("contrast_pow", 1.07)
			mat.set_shader_parameter("rim_strength", 0.40)
		"leader":
			# Angkat lipatan ponco gelap & syal marun Pimpinan agar berwibawa di Fase I
			mat.set_shader_parameter("grade_tint", Color(1.04, 0.95, 0.84))
			mat.set_shader_parameter("grade_strength", 0.16)
			mat.set_shader_parameter("shadow_lift", 0.35)
			mat.set_shader_parameter("contrast_pow", 1.02)
			mat.set_shader_parameter("rim_color", Color(1.0, 0.84, 0.46))
			mat.set_shader_parameter("rim_strength", 0.56)
			mat.set_shader_parameter("rim_wrap", 0.11)
			mat.set_shader_parameter("bounce_strength", 0.24)
		"bruiser":
			mat.set_shader_parameter("grade_tint", Color(0.97, 0.90, 0.81))
			mat.set_shader_parameter("grade_strength", 0.22)
			mat.set_shader_parameter("shadow_lift", 0.24)
			mat.set_shader_parameter("contrast_pow", 1.05)
			mat.set_shader_parameter("rim_strength", 0.46)

func _escalate_pesisir_phase2() -> void:
	var dur := 0.65
	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _stage_grade != null and is_instance_valid(_stage_grade) and _stage_grade.material is ShaderMaterial:
		var sg_mat := _stage_grade.material as ShaderMaterial
		tw.tween_method(func(v: float) -> void: sg_mat.set_shader_parameter("exposure", v), 0.99, 0.91, dur)
		tw.tween_method(func(v: float) -> void: sg_mat.set_shader_parameter("contrast", v), 1.05, 1.11, dur)
		tw.tween_method(func(v: float) -> void: sg_mat.set_shader_parameter("highlight_roll", v), 0.42, 0.36, dur)
		tw.tween_method(func(v: float) -> void: sg_mat.set_shader_parameter("saturation", v), 1.06, 1.08, dur)
		tw.tween_method(func(c: Color) -> void: sg_mat.set_shader_parameter("shadow_tint", c), Color(0.85, 0.93, 1.05), Color(0.76, 0.78, 1.02), dur)
		tw.tween_method(func(c: Color) -> void: sg_mat.set_shader_parameter("mid_tint", c), Color(1.00, 1.00, 0.97), Color(1.04, 0.91, 0.88), dur)
		tw.tween_method(func(c: Color) -> void: sg_mat.set_shader_parameter("high_tint", c), Color(1.04, 0.96, 0.86), Color(1.10, 0.84, 0.66), dur)
		tw.tween_method(func(v: float) -> void: sg_mat.set_shader_parameter("vignette_amt", v), 0.27, 0.45, dur)
		tw.tween_method(func(c: Color) -> void: sg_mat.set_shader_parameter("vignette_col", c), Color(0.042, 0.036, 0.028), Color(0.042, 0.016, 0.022), dur)
	if _arena_fog_mat != null:
		tw.tween_method(func(c: Color) -> void: _arena_fog_mat.set_shader_parameter("grade_color", c), Color(0.05, 0.08, 0.10), Color(0.09, 0.045, 0.06), dur)
		tw.tween_method(func(v: float) -> void: _arena_fog_mat.set_shader_parameter("grade_alpha", v), 0.04, 0.20, dur)
		tw.tween_method(func(v: float) -> void: _arena_fog_mat.set_shader_parameter("center_grade_fill", v), 0.0, 0.48, dur)
		tw.tween_method(func(c: Color) -> void: _arena_fog_mat.set_shader_parameter("haze_color", c), Color(0.88, 0.84, 0.76), Color(0.46, 0.22, 0.18), dur)
		tw.tween_method(func(v: float) -> void: _arena_fog_mat.set_shader_parameter("haze_strength", v), 0.045, 0.11, dur)
	if _arena_light_mat != null:
		tw.tween_method(func(v: float) -> void: _arena_light_mat.set_shader_parameter("ray_strength", v), 0.11, 0.02, dur)
		tw.tween_method(func(c: Color) -> void: _arena_light_mat.set_shader_parameter("horizon_color", c), Color(1.0, 0.86, 0.58), Color(1.0, 0.38, 0.14), dur)
		tw.tween_method(func(v: float) -> void: _arena_light_mat.set_shader_parameter("horizon_strength", v), 0.07, 0.19, dur)
		tw.tween_method(func(c: Color) -> void: _arena_light_mat.set_shader_parameter("sea_glint_color", c), Color(1.0, 0.95, 0.78), Color(1.0, 0.56, 0.26), dur)
		tw.tween_method(func(v: float) -> void: _arena_light_mat.set_shader_parameter("sea_glint_strength", v), 0.11, 0.05, dur)
	if _arena_particles != null and is_instance_valid(_arena_particles):
		_arena_particles.color = Color(1.0, 0.48, 0.18, 0.56)
		_arena_particles.direction = Vector2(-0.35, -0.92)

func _start_dora_p2_aura(u: Dictionary, ei: int) -> void:
	var old_t: Timer = u.get("p2_aura_timer", null)
	if old_t != null and is_instance_valid(old_t):
		old_t.stop()
		old_t.queue_free()
	var t := Timer.new()
	t.wait_time = 0.28
	t.autostart = true
	t.one_shot = false
	u["root"].add_child(t)
	u["p2_aura_timer"] = t
	t.timeout.connect(func() -> void:
		if over or ei >= enemies.size() or int(enemies[ei]["hp"]) <= 0 or not is_instance_valid(u["root"]):
			if is_instance_valid(t):
				t.stop()
				t.queue_free()
			return
		var vfx := _get_vfx()
		var sprite: TextureRect = u["sprite"]
		if u["poses"].get("p2_idle") != null and u["poses"]["p2_idle"].resource_path == DORA_PHASE_TWO_IDLE:
			if u["cur_pose"] == "idle" and u["idle"].is_running():
				var tip_uv := DORA_PHASE_TWO_KERIS_TIP
				if sprite.flip_h:
					tip_uv.x = 1.0 - tip_uv.x
				var tip_screen := sprite.get_global_transform() * (tip_uv * sprite.size)
				var tip := fx.get_global_transform().affine_inverse() * tip_screen
				vfx.spawn_sparks(fx, tip, Color(1.0, 0.62, 0.21), 2, 22.0, 47.0, -1.8, 0.66, 0.48, 0.25)
			return
		var base := _uground(u) + Vector2(randf_range(-30.0, 30.0), randf_range(-12.0, -64.0))
		var ember_col := Color(1.0, 0.74, 0.28) if randf() < 0.55 else Color(1.0, 0.34, 0.16)
		vfx.spawn_sparks(fx, base, ember_col, 2, 24.0, 72.0, -PI * 0.5 + randf_range(-0.34, 0.34), 0.42, 0.58)
	)

func _dora_phase2_transform(ei: int) -> void:
	var e: Dictionary = enemies[ei]
	var u: Dictionary = enemy_units[ei]
	var vfx := _get_vfx()
	var ec := _ucenter(u)
	var eg := _uground(u)
	var amber := Color(1.0, 0.74, 0.28)
	var crimson := Color(0.96, 0.28, 0.16)
	e["pending_phase2"] = false
	e["phase"] = 2
	e["skill_cycle"] = 0
	e["max"] = int(e.get("phase2_hp", 380))
	e["hp"] = e["max"]
	e["name"] = "Dora (Padha Jayanya)"
	u["name"].text = e["name"]
	u["name"].add_theme_font_size_override("font_size", 11)
	u["idle"].pause()

	# 1. Himpun Sumpah Fase II — senja memerah, genta sumpah, mandala emas-merah & cincin bangkit
	_set_stage_dim(0.72, 0.28, Color(0.06, 0.015, 0.02))
	_set_guide_dim(true, 0.22)
	_cam_focus(ec, 1.22, 0.34)
	_pose(u, "charge")
	if _am:
		_am.play_sfx("oath_bell", 0.0)
		_am.play_sfx("pusaka_charge", 0.0)
	vfx.spawn_mandala(stage, eg, 140.0, crimson, amber, 1.50, 0.34, -1.5, PackedStringArray(), null, int(u["root"].z_index) - 2)
	vfx.spawn_rising_ring(fx, eg, 168.0, 88.0, amber, 0.78, 0.0)
	vfx.spawn_rising_ring(fx, eg, 186.0, 74.0, crimson, 0.82, 0.16)
	vfx.spawn_telegraph_glint(fx, ec + Vector2(-24.0, -32.0), amber, 0.46)
	_rumble(10.0, 4)
	await _body_squash(u, Vector2(1.08, 0.90), 0.05, 0.24, Vector2(0.0, 4.0)).finished
	await _battle_timer(0.30, false).timeout

	# 2. Ledakan Bangkitan Padha Jayanya — ganti BGM ke Fase II, petir senja, tukar wujud Dora Fase II!
	if _am:
		_am.play_sfx("keris_clash", 0.0)
		_am.play_sfx("ultimate", 0.0)
		_am.play_bgm("tragic_duel_p2", 0.80)
	_screen_flash(Color(1.0, 0.42, 0.18, 0.34))
	vfx.spawn_lightning_bolt(fx, Vector2(ec.x - 24.0, -60.0), eg, amber, Color(1.0, 0.96, 0.82), 7.6, 0.34, 67)
	vfx.spawn_lightning_bolt(fx, Vector2(ec.x + 28.0, -60.0), eg, crimson, Color(1.0, 0.92, 0.76), 6.0, 0.30, 89)
	vfx.spawn_ground_crack(stage, eg, 120.0, crimson, amber, 1.02, int(u["root"].z_index) - 1)
	vfx.spawn_shockwave(fx, eg, 96.0, amber, 0.58, 0.34, 0.16, 2.9, 0.88)
	vfx.spawn_shockwave(fx, ec, 78.0, crimson, 0.50, 1.0, 0.18, 2.6, 0.78)
	vfx.spawn_sparks(fx, ec, amber, 28, 85.0, 245.0, 0.0, TAU, 0.66)
	vfx.spawn_sparks(fx, ec, crimson, 20, 70.0, 215.0, -PI * 0.5, 1.8, 0.62)

	if u["poses"].has("p2_idle"):
		_switch_unit_idle(u, "p2_idle")
	var spr: TextureRect = u["sprite"] as TextureRect
	if spr != null and spr.material is ShaderMaterial:
		var u_mat := spr.material as ShaderMaterial
		u_mat.set_shader_parameter("rim_color", Color(1.0, 0.56, 0.20))
		u_mat.set_shader_parameter("rim_strength", 0.42)
		u_mat.set_shader_parameter("rim_wrap", 0.075)
		u_mat.set_shader_parameter("bounce_color", Color(1.0, 0.36, 0.16))
		u_mat.set_shader_parameter("bounce_strength", 0.13)
		if u["poses"]["idle"].resource_path == DORA_PHASE_TWO_IDLE:
			u_mat.set_shader_parameter("keris_charge", 1.0)
		if bool(u.get("has_live_idle", false)):
			u_mat.set_shader_parameter("idle_mode", 0.0)
			u_mat.set_shader_parameter("idle_speed", 2.65)
			u_mat.set_shader_parameter("idle_breath", 1.18)
			u_mat.set_shader_parameter("idle_wind", 0.0)
	_pose(u, "idle")
	_escalate_majeti_phase2()
	_float_at(ec + Vector2(0, -118), "FASE II · PADHA JAYANYA!", Color(1.0, 0.82, 0.36), true, "e_%d_p2" % ei)
	_log("[color=#ff9252][b]FASE II — PADHA JAYANYA![/b] Dora membangkitkan bara sumpah Keris Pusaka: \"Kau tak mau surut, Sembada... Baik! Saksikan puncak kesetiaan kita!\"[/color]")
	_rumble(14.0, 5)
	await _body_squash(u, Vector2(0.94, 1.09), -0.04, 0.20, Vector2(0.0, -8.0)).finished
	await _body_squash(u, Vector2.ONE, 0.0, 0.18, Vector2.ZERO).finished
	_start_dora_p2_aura(u, ei)
	_roll_dora_intent(e)
	_fix_target()
	_update_all_units()
	u["idle"].play()
	await _battle_timer(0.36, false).timeout
	_cam_reset(0.34)
	_set_stage_dim(0.0, 0.30)
	_set_guide_dim(false, 0.24)
	await _await_cam_settle()

# ---------------------------------------------------------------- Fase musuh (benturan koin)
func _enemy_phase() -> void:
	busy = true
	phase = "Fase Musuh"
	_hint_word_this_turn = ""
	_hint_reason_this_turn = ""
	selected.clear()
	_refresh_all()
	await _battle_timer(0.4).timeout
	# Bila Pimpinan Penyamun hendak memberi Aba-Aba Serbu di giliran ini, ia berseru terlebih dahulu sebelum anak buah menyerang
	var turn_order: Array[int] = []
	for ei in enemies.size():
		if enemies[ei]["hp"] > 0 and String(enemies[ei].get("bandit_role", "")) == "leader" and String(enemies[ei].get("intent_skill", "")) == "himpun":
			turn_order.append(ei)
	for ei in enemies.size():
		if enemies[ei]["hp"] > 0 and not turn_order.has(ei):
			turn_order.append(ei)
	for ei in turn_order:
		if enemies[ei]["hp"] <= 0:
			continue
		await _enemy_attack(ei)
		if _all_party_dead():
			break
	if _all_party_dead():
		await _battle_timer(0.4).timeout
		_end_battle(false)
		return
	# Bila pantulan perisai memicu Fase II atau menghabisi musuh terakhir selama giliran musuh
	for ei in enemies.size():
		if bool(enemies[ei].get("pending_phase2", false)):
			if bool(enemies[ei].get("dewata_boss", false)):
				await _dewata_phase2_transform(ei)
			elif String(enemies[ei].get("bandit_role", "")) == "leader":
				await _bandit_phase2_transform(ei)
			elif bool(enemies[ei].get("dora_duel", false)):
				await _dora_phase2_transform(ei)
	if _all_enemies_dead():
		if tragic_duel:
			await _play_tragic_clash()
			return
		await _battle_timer(0.4).timeout
		_end_battle(true)
		return
	# Perisai bersifat PERMANEN hingga hancur oleh serangan musuh (tidak direset di akhir giliran).
	for c in party:
		c["acted"] = false
	turn += 1
	phase = "Fase Sabda"
	_roll_intents()
	if tutorial and turn <= 7:
		_setup_tutorial_rack()
		if turn == 7:
			_log("[color=#e6c36a]Sabda Pusaka HANACARAKA bergema di antara aksara…[/color]")
	else:
		_fill_rack()
		_maybe_spawn_pusaka(false)
	await _await_cam_settle()
	busy = false
	_select_next_char()
	_refresh_all()

func _enemy_ghost(u: Dictionary, col := Color(1.0, 0.56, 0.24, 0.28), fade_dur := 0.20) -> void:
	var src := u["sprite"] as TextureRect
	if src == null or src.texture == null:
		return
	var vis: Control = u["visual"]
	var g := TextureRect.new()
	g.texture = src.texture
	g.flip_h = src.flip_h
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_SCALE
	g.size = src.size
	g.pivot_offset = src.pivot_offset
	g.position = u["root"].position + vis.position + src.position
	g.scale = vis.scale * src.scale
	g.rotation = vis.rotation + src.rotation
	g.z_index = int(u["root"].z_index) - 1
	g.modulate = col
	g.material = _get_add_mat()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(g)
	var t := g.create_tween()
	t.tween_property(g, "modulate:a", 0.0, fade_dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(g.queue_free)

func _enemy_dash_to(eu: Dictionary, dest: Vector2, ghost_col := Color(1.0, 0.58, 0.24, 0.28),
		lean := -0.14, dash_dur := 0.21, lift := 0.0) -> void:
	var soft_col := Color(ghost_col.r, ghost_col.g, ghost_col.b, minf(ghost_col.a, 0.30))
	var tw: Tween = eu["root"].create_tween().set_parallel(true)
	var travel := tw.tween_property(eu["root"], "position", dest, dash_dur)
	if lift > 0.0:
		# Bayangan mengikuti pasir. Hanya tubuh yang menempuh busur lompatan.
		travel.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(p: float):
			eu["visual"].position = Vector2(10.0 * (1.0 - p), -4.0 * lift * p * (1.0 - p)),
			0.0, 1.0, dash_dur)
	else:
		travel.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(eu["visual"], "rotation", lean, dash_dur * 0.65).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(eu["visual"], "scale", Vector2(1.07, 0.94), dash_dur * 0.65).set_trans(Tween.TRANS_QUAD)
	for i in 3:
		_battle_timer(float(i) * 0.050, false, false, false, eu["root"]).timeout.connect(func() -> void:
			if is_instance_valid(eu.get("root")):
				_enemy_ghost(eu, soft_col, 0.19)
		)
	await tw.finished

func _enemy_attack(ei: int) -> void:
	_active_attacker_idx = ei
	_thorns_done_this_attack = false
	var eu: Dictionary = enemy_units[ei]
	if eu["style"] == "dewata_boss":
		await _dewata_boss_attack(ei)
	elif eu["style"] == "elite_guard":
		await _elite_guard_attack(ei)
	elif eu["style"] == "dora_enemy":
		await _dora_duel_attack(ei)
	elif String(eu.get("style", "")).begins_with("bandit_"):
		await _bandit_attack(ei)
	else:
		await _spear_guard_attack(ei)
	_active_attacker_idx = -1
	_thorns_done_this_attack = false

# Kru Penyamun Pesisir (Chapter 5): 3 peran berbeda (Pengintai Belati, Pimpinan Golok & Komando, Perompak Parang Berat)
func _bandit_attack(ei: int) -> void:
	var e: Dictionary = enemies[ei]
	var eu: Dictionary = enemy_units[ei]
	var role := String(e.get("bandit_role", "scout"))
	var sk := String(e.get("intent_skill", "sabetan_cepat"))
	var sk_name := String(e.get("intent_label", "Serangan Penyamun"))
	var vfx := _get_vfx()
	var sand := Color(0.95, 0.78, 0.44)
	var steel := Color(0.98, 0.94, 0.84)
	var crimson := Color(0.96, 0.34, 0.18)
	var amber := Color(1.0, 0.62, 0.24)

	# 1. Aksi Komando / Kuda-Kuda Desak / Himpun Badai (Fase II) Pimpinan Penyamun
	if role == "leader" and sk == "himpun":
		eu["idle"].pause()
		var is_p2 := int(e.get("phase", 1)) >= 2
		var alone := _alive_bandit_henchmen_count() == 0
		if is_p2:
			_log("[color=#ff7a44]%s menghimpun [b]Murka Badai[/b] — goloknya berpijar siap melancarkan Amuk Badai![/color]" % e["name"])
		elif alone:
			_log("[color=#f0a850]%s mengambil [b]Kuda-Kuda Desak[/b] — bersiap melancarkan Amuk Pesisir![/color]" % e["name"])
		else:
			_log("[color=#f0a850]%s berseru [b]Aba-Aba Serbu![/b] Anak buahnya mengganas (+2 daya serang)![/color]" % e["name"])
		_set_stage_dim(0.58 if is_p2 else 0.46, 0.20, Color(0.042, 0.014, 0.018) if is_p2 else Color(0.02, 0.02, 0.02))
		_set_guide_dim(true, 0.18)
		_cam_focus(_ucenter(eu), 1.19 if is_p2 else 1.15, 0.24)
		_pose(eu, "ready")
		_play_sfx("pusaka_charge" if is_p2 else "cast", 0.04)
		vfx.spawn_telegraph_glint(fx, _ucenter(eu) + Vector2(-42.0, -48.0), Color(1.0, 0.78, 0.32) if is_p2 else amber, 0.46)
		vfx.spawn_rising_ring(fx, _uground(eu), 128.0 if is_p2 else 96.0, 68.0 if is_p2 else 56.0, crimson, 0.62, 0.0)
		if is_p2:
			vfx.spawn_mandala(stage, _uground(eu), 110.0, crimson, amber, 0.96, 0.34, 1.5, PackedStringArray(), null, int(eu["root"].z_index) - 2)
			vfx.spawn_rising_ring(fx, _uground(eu), 145.0, 56.0, amber, 0.66, 0.12)
			vfx.spawn_sparks(fx, _ucenter(eu), amber, 22, 65.0, 185.0, -PI * 0.5, 1.6, 0.48)
		vfx.spawn_shockwave(fx, _uground(eu), 72.0 if is_p2 else 60.0, crimson if is_p2 else sand, 0.44, 0.34, 0.16, 2.4, 0.78)
		await _body_squash(eu, Vector2(0.95, 1.07), -0.05, 0.22, Vector2(0.0, -6.0)).finished
		_play_sfx("slash", 0.05)
		if is_p2:
			_float_at(_ucenter(eu) + Vector2(0, -96), "SIAP AMUK BADAI!", Color(1.0, 0.52, 0.26), true, "e_%d_badai" % ei)
			_flash(eu, Color(1.0, 0.48, 0.22))
		elif not alone:
			for j in enemies.size():
				if j != ei and int(enemies[j]["hp"]) > 0:
					var hu: Dictionary = enemy_units[j]
					vfx.spawn_rising_ring(fx, _uground(hu), 72.0, 42.0, amber, 0.44, 0.0)
					_float_at(_ucenter(hu) + Vector2(0, -84), "SERBU! +2", Color(1.0, 0.84, 0.42), false, "e_%d_rally" % j)
					_flash(hu, Color(1.0, 0.74, 0.36))
		else:
			_float_at(_ucenter(eu) + Vector2(0, -90), "SIAP AMUK!", Color(1.0, 0.56, 0.34), false, "e_%d_desak" % ei)
		await _battle_timer(0.42, false).timeout
		await _body_squash(eu, eu["formation_scale"], 0.0, 0.18, Vector2.ZERO).finished
		_pose(eu, "idle")
		_cam_reset(0.28)
		_set_stage_dim(0.0, 0.24)
		_set_guide_dim(false, 0.22)
		eu["idle"].play()
		return

	var idx := _pick_alive_party_idx()
	if idx < 0:
		return
	var pu: Dictionary = party_units[idx]
	var hits := maxi(1, int(e["i_hits"]))
	var dmg := maxi(1, int(e["i_dmg"]))
	var is_leader := (role == "leader")
	var is_p2_leader := is_leader and int(e.get("phase", 1)) >= 2
	var is_heavy := (sk == "amuk" or sk == "amuk_badai" or sk == "hantaman")
	var is_scout := (role == "scout")
	var molten_gold := Color(1.0, 0.78, 0.28)
	var slash_col := Color(1.0, 0.28, 0.14) if is_p2_leader else (crimson if is_leader else (amber if role == "bruiser" else sand))
	_log("[color=#e4a058]%s melancarkan [b]%s[/b] (%s)![/color]" % [e["name"], sk_name, ("%d×%d" % [hits, dmg]) if hits > 1 else ("%d" % dmg)])
	eu["idle"].pause()

	# 2. Windup di pasir pantai + fokus kamera (Fase II: aura bara & mandala peringatan!)
	_set_stage_dim(0.68 if (is_p2_leader and is_heavy) else (0.62 if is_heavy else (0.56 if is_p2_leader else 0.50)), 0.20, Color(0.042, 0.014, 0.018) if is_p2_leader else Color(0.02, 0.02, 0.02))
	_set_guide_dim(true, 0.18)
	_cam_focus(_ucenter(eu), 1.18 if (is_p2_leader and is_heavy) else (1.15 if is_heavy else 1.12), 0.22)
	if is_leader:
		_pose(eu, "ready")
		vfx.spawn_telegraph_glint(fx, _ucenter(eu) + Vector2(-36, 10), molten_gold if is_p2_leader else steel, 0.30 if is_p2_leader else 0.26)
		if is_p2_leader:
			vfx.spawn_rising_ring(fx, _uground(eu), 108.0, 56.0, slash_col, 0.46, 0.0)
		await _battle_timer(0.18, false).timeout
	_pose(eu, "windup")
	if is_heavy or is_p2_leader:
		if is_heavy:
			_telegraph_target(pu, slash_col if is_leader else amber, 0.32)
		vfx.spawn_rising_ring(fx, _uground(eu), 112.0 if is_p2_leader else 88.0, 60.0 if is_p2_leader else 52.0, molten_gold if is_p2_leader else slash_col, 0.46, 0.0)
		if sk == "amuk_badai":
			vfx.spawn_mandala(stage, _uground(eu), 104.0, slash_col, molten_gold, 0.72, 0.34, 1.6, PackedStringArray(), null, int(eu["root"].z_index) - 2)
	vfx.spawn_shockwave(fx, _uground(eu), 56.0 if (is_p2_leader and is_heavy) else (48.0 if is_heavy else 38.0), slash_col if is_p2_leader else sand, 0.34, 0.34, 0.18, 2.2, 0.72)
	await _body_squash(eu, Vector2(1.09, 0.90), 0.08, 0.20 if is_scout else 0.24, Vector2(10.0, 0.0)).finished

	# 3. Khusus Tikam Pasir Pengintai: hempasan pasir pesisir menyapu sebelum menerjang!
	if sk == "pasir_tikam":
		_play_sfx("step", 0.06)
		vfx.spawn_sparks(fx, _ucenter(eu) + Vector2(-36.0, 12.0), sand, 18, 130.0, 290.0, PI, 0.45, 0.42)
		await _battle_timer(0.08, false).timeout

	# 4. Melee Dash cepat melintasi pasir pantai menuju Sembada
	var reach := 91.0 if is_scout else (106.0 if is_leader else 110.0)
	var dest := Vector2(_ucenter(pu).x + reach - eu["w"] * 0.5, eu["home"].y)
	_play_sfx("step", 0.08)
	vfx.spawn_sparks(fx, _uground(eu), molten_gold if is_p2_leader else sand, 18 if is_p2_leader else 12, 60.0, 180.0, 0.0, 1.0, 0.38)
	_cam_focus(_ucenter(pu), 1.19 if (is_p2_leader and is_heavy) else (1.17 if is_heavy else 1.14), 0.28)
	var jump := (sk == "hantaman" or sk == "amuk_badai")
	var travel := 0.16 if is_scout else (0.34 if jump else (0.20 if is_p2_leader else 0.23))
	var lift := 8.0 if is_scout else (64.0 if sk == "amuk_badai" else (58.0 if jump else 18.0))
	await _enemy_dash_to(eu, dest, Color(slash_col, 0.44 if is_p2_leader else 0.30), -0.14 if (is_scout or is_p2_leader) else -0.10, travel, lift)
	if jump:
		vfx.spawn_sparks(fx, _uground(eu), molten_gold if sk == "amuk_badai" else sand, 24, 82, 220, -PI * 0.5, 1.38, 0.44)
	eu["visual"].position = Vector2.ZERO
	eu["visual"].scale = Vector2.ONE
	eu["visual"].rotation = 0.0

	# 5. Rangkaian sabetan (semua berorientasi kiri halus & tajam; Fase II diperkuat bara merah-emas & sambaran petir!)
	for k in range(hits):
		if party[idx]["hp"] <= 0:
			break
		var last := (k == hits - 1)
		if k > 0:
			_pose(eu, "windup")
			await _body_squash(eu, Vector2(1.06, 0.94), 0.06, 0.13 if is_p2_leader else 0.14, Vector2(12.0, 0.0)).finished
		_pose(eu, "atk")
		_play_sfx("slash", 0.02 if is_p2_leader else (0.03 if is_heavy else 0.07))
		if is_p2_leader:
			_enemy_ghost(eu, Color(1.0, 0.36, 0.16, 0.48))
		_body_squash(eu, Vector2(1.09, 0.92), -0.11 if (is_heavy or is_p2_leader) else -0.06, 0.09, Vector2(-16.0, 0.0))
		await _battle_timer(0.065, false).timeout

		var hit_pos := _ucenter(pu) + Vector2(0.0, 4.0)
		var slash_pos := hit_pos + Vector2(34.0, -2.0)
		var blocked := int(party[idx]["shield"]) >= dmg
		var vcol := Color(0.45, 0.85, 1.0) if blocked else slash_col
		var accent_col := Color(0.75, 0.94, 1.0) if blocked else molten_gold
		if sk == "pasir_tikam":
			vfx.spawn_pierce_thrust(fx, hit_pos + Vector2(90, 22), hit_pos - Vector2(26, 6), vcol, steel, 14.0, 0.22)
			vfx.spawn_sparks(fx, hit_pos, steel, 14, 82, 215, -2.84, 0.63, 0.28)
		elif sk == "amuk_badai" and last:
			_cam_focus(hit_pos, 1.24, 0.12)
			if _am:
				_am.play_sfx("ultimate", 0.04)
			vfx.spawn_cross_crescent(fx, hit_pos + Vector2(26.0, 0.0), 106.0, vcol, accent_col, true)
			vfx.spawn_lightning_bolt(fx, hit_pos + Vector2(44.0, -165.0), _uground(pu), vcol, Color(1.0, 0.95, 0.78), 6.2, 0.30, 53 + k)
			vfx.spawn_ground_crack(stage, _uground(pu), 96.0, vcol, accent_col, 0.86, int(pu["root"].z_index) - 1)
			vfx.spawn_shockwave(fx, _uground(pu), 78.0, accent_col, 0.44, 0.34, 0.16, 2.7, 0.86)
			vfx.spawn_shockwave(fx, hit_pos, 64.0, vcol, 0.38, 1.0, 0.18, 2.5, 0.82)
			vfx.spawn_sparks(fx, hit_pos, accent_col, 28, 90.0, 250.0, PI, 1.5, 0.50)
			_screen_flash(Color(1.0, 0.34, 0.16, 0.24))
		elif sk == "amuk" and last:
			_cam_focus(hit_pos, 1.21, 0.12)
			vfx.spawn_cross_crescent(fx, hit_pos + Vector2(26.0, 0.0), 96.0, vcol, steel, true)
			vfx.spawn_ground_crack(stage, _uground(pu), 78.0, sand, vcol, 0.68, int(pu["root"].z_index) - 1)
			vfx.spawn_shockwave(fx, hit_pos, 58.0, vcol, 0.36, 1.0, 0.20, 2.3, 0.80)
			vfx.spawn_sparks(fx, hit_pos, sand, 22, 80.0, 220.0, PI, 1.4, 0.44)
			_screen_flash(Color(1.0, 0.52, 0.28, 0.18))
		elif sk == "tebasan_murka" or (sk == "amuk_badai" and not last):
			var mang := 2.60 if k % 2 == 0 else -2.64
			vfx.spawn_crescent_slash(fx, slash_pos, mang, 92.0, vcol, 19.0, 0.28, 2.28, 1.02)
			vfx.spawn_crescent_slash(fx, slash_pos - Vector2(6.0, 0.0), mang + (0.14 if k % 2 == 0 else -0.14), 74.0, accent_col, 12.0, 0.24, 2.05, 0.94)
			vfx.spawn_shockwave(fx, hit_pos, 48.0, accent_col, 0.30, 1.0, 0.20, 2.2, 0.78)
			vfx.spawn_sparks(fx, hit_pos, accent_col, 18, 75.0, 210.0, mang, 1.15, 0.40)
		elif sk == "hantaman":
			var hang := 2.42
			vfx.spawn_crescent_slash(fx, slash_pos, hang, 90.0, vcol, 21.0, 0.30, 2.30, 0.92)
			vfx.spawn_ground_crack(stage, _uground(pu), 68.0, sand, amber, 0.62, int(pu["root"].z_index) - 1)
			vfx.spawn_shockwave(fx, _uground(pu), 56.0, sand, 0.36, 0.34, 0.18, 2.2, 0.78)
			vfx.spawn_sparks(fx, hit_pos, sand, 18, 70.0, 195.0, hang, 1.25, 0.40)
		else:
			var ang := (2.62 if k % 2 == 0 else -2.68) if hits > 1 else 2.54
			var rad := 74.0 if is_scout else (82.0 if is_leader else 86.0)
			var thk := 15.0 if is_scout else (18.0 if is_leader else 20.0)
			vfx.spawn_crescent_slash(fx, slash_pos, ang, rad, vcol, thk, 0.26, 2.15, 0.88)
			vfx.spawn_shockwave(fx, hit_pos, 40.0, vcol, 0.28, 1.0, 0.22, 2.0, 0.72)
			vfx.spawn_sparks(fx, hit_pos, sand, 12, 60.0, 165.0, ang, 1.1, 0.34)
		var shake_amp := 10.2 if (sk == "amuk_badai" and last) else (8.0 if (is_heavy and last) else (6.2 if is_p2_leader else 5.2))
		_apply_enemy_damage(idx, dmg, Color(1.0, 0.44, 0.28), shake_amp, false, is_heavy and last)
		await _hitstop(0.105 if (sk == "amuk_badai" and last) else (0.092 if (is_heavy and last) else 0.062))
		await _battle_timer(0.16, false).timeout

	# 6. Mundur sigap kembali ke formasi pantai & pulihkan kamera
	await _battle_timer(0.12, false).timeout
	_pose(eu, "ready" if is_leader else "windup")
	_cam_reset(0.28)
	_set_stage_dim(0.0, 0.26)
	_set_guide_dim(false, 0.24)
	await _puppet_return(eu)
	_pose(eu, "idle")

# Tier C (Pengawal Istana — Chapter 2): 1 skill inti jarak dekat (TRUE MELEE DASH, ZERO kotak kuning!).
func _spear_guard_attack(ei: int) -> void:
	var e: Dictionary = enemies[ei]
	var eu: Dictionary = enemy_units[ei]
	var idx := _pick_alive_party_idx()
	if idx < 0:
		return
	var pu: Dictionary = party_units[idx]
	var vfx := _get_vfx()
	var gold := Color(1.0, 0.82, 0.36)
	var warm := Color(1.0, 0.46, 0.22)
	var hits := int(e["i_hits"])
	_log("[color=#d9a066]%s menerjang dengan tombak — %d tusukan![/color]" % [e["name"], hits])
	eu["idle"].pause()

	# 1. Redup latar mantap + fokus kamera ke Pengawal Istana + kuda-kuda merunduk
	_set_stage_dim(0.54, 0.22)
	_set_guide_dim(true, 0.20)
	_cam_focus(_ucenter(eu), 1.13, 0.24)
	_pose(eu, "windup")
	vfx.spawn_shockwave(fx, _uground(eu), 48.0, gold, 0.36, 0.34, 0.18, 2.0, 0.72)
	await _body_squash(eu, Vector2(1.09, 0.90), 0.08, 0.22, Vector2(8.0, 0.0)).finished
	await _battle_timer(0.06, false).timeout

	# 2. Melesat penuh (TRUE MELEE DASH) sampai tepat di depan Aji Saka + kamera menyusul!
	var dest := Vector2(pu["root"].position.x + float(pu["w"]) + 6.0, eu["home"].y)
	var animated: bool = eu["poses"].has("thrust")
	var tip := Vector2.ZERO
	var lunge := Vector2(-16.0, 0.0)
	if animated:
		var sprite: TextureRect = eu["sprite"]
		tip = sprite.position + sprite.size * GATE_GUARD_TIP
		dest.x = _ucenter(pu).x + 7.0 - tip.x - lunge.x
	_play_sfx("spear", 0.08)
	vfx.spawn_sparks(fx, _uground(eu), gold, 10, 55.0, 145.0, 0.0, 1.0, 0.36)
	_cam_focus(_ucenter(pu), 1.15, 0.30)
	await _enemy_dash_to(eu, dest, Color(1.0, 0.68, 0.28, 0.56), -0.12)
	eu["visual"].position = Vector2.ZERO
	eu["visual"].scale = Vector2.ONE
	eu["visual"].rotation = 0.0

	# 3. Tusukan Tombak Tajam (1x atau 2x sesuai giliran tutorial)
	for k in range(hits):
		if party[idx]["hp"] <= 0:
			break
		var last := (k == hits - 1)
		if k > 0:
			_pose(eu, "windup")
			await _body_squash(eu, Vector2(1.06, 0.94), 0.06, 0.15, Vector2(14.0, 0.0)).finished
		_play_sfx("spear_heavy" if (last and hits > 1) else "spear", 0.04)
		var hit_pos := _ucenter(pu)
		if animated:
			_pose(eu, "thrust")
			await _body_squash(eu, Vector2.ONE, 0.0, 0.09, lunge).finished
			hit_pos.y = eu["root"].position.y + tip.y
		else:
			_body_squash(eu, Vector2(1.12, 0.92), -0.12, 0.10, Vector2(-22.0, -2.0))
			await _battle_timer(0.075, false).timeout
		var blocked := int(party[idx]["shield"]) >= int(e["i_dmg"])
		var pcol := Color(0.42, 0.84, 1.0) if blocked else (warm if last and hits > 1 else gold)
		var sp_from := hit_pos + (Vector2(118.0, 24.0) if animated else Vector2(90.0, 34.0))
		var sp_to := hit_pos + (Vector2(-16.0, 40.0) if animated else Vector2(-22.0, 42.0))
		vfx.spawn_pierce_thrust(fx, sp_from, sp_to, pcol, Color(1.0, 0.96, 0.82), 19.0 if last else 15.0, 0.28)
		vfx.spawn_shockwave(fx, sp_to + Vector2(8.0, 0.0), 44.0 if last else 36.0, pcol, 0.30, 1.0, 0.24, 2.1, 0.78)
		_apply_enemy_damage(idx, int(e["i_dmg"]), Color(1.0, 0.46, 0.32), 6.5 if last else 5.0, false, last and hits > 1)
		await _hitstop(0.085 if (last and hits > 1) else 0.065)
		if animated:
			_pose(eu, "recover")
			_body_squash(eu, Vector2.ONE, 0.0, 0.16, Vector2(9.0, 0.0))
		await _battle_timer(0.18, false).timeout

	# 4. Tahan sejenak lalu meluncur balik sigap ke posisi asal & pulihkan kamera
	await _battle_timer(0.14, false).timeout
	_cam_reset(0.30)
	_set_stage_dim(0.0, 0.28)
	_set_guide_dim(false, 0.26)
	await _puppet_return(eu)
	_pose(eu, "idle")

func _pick_alive_party_idx() -> int:
	var alive: Array = []
	for i in party.size():
		if party[i]["hp"] > 0:
			alive.append(i)
	if alive.is_empty():
		return -1
	return int(alive.pick_random())

func _apply_shield_thorns(ei: int, src_pos: Vector2) -> void:
	if ei < 0 or ei >= enemies.size():
		return
	var e: Dictionary = enemies[ei]
	if int(e["hp"]) <= 0:
		return
	var eu: Dictionary = enemy_units[ei]
	var is_dewata_p1: bool = bool(e.get("dewata_boss", false)) and int(e.get("phase", 1)) == 1
	var is_bandit_leader_p1: bool = String(e.get("bandit_role", "")) == "leader" and int(e.get("phase", 1)) == 1 and int(e.get("phase2_hp", 0)) > 0
	var is_dora: bool = bool(e.get("dora_duel", false))
	var raw_hp: int = int(e["hp"]) - SHIELD_THORNS_DMG
	if is_dora:
		_apply_dora_hp_and_ult_rules(e, raw_hp)
	else:
		var hold_p1 := is_dewata_p1 or is_bandit_leader_p1
		if hold_p1 and raw_hp <= 0:
			e["hp"] = 1
			e["pending_phase2"] = true
		else:
			e["hp"] = maxi(1 if hold_p1 else 0, raw_hp)
	var epos := _ucenter(eu)
	var vfx := _get_vfx()
	vfx.spawn_sparks(fx, src_pos, Color(0.55, 0.88, 1.0), 8, 60.0, 175.0, 0.0, TAU, 0.30)
	_float_at(epos + Vector2(0, -68), "Pantul -%d" % SHIELD_THORNS_DMG, Color(0.62, 0.90, 1.0), false, "e_%d_th" % ei)
	_log("[color=#70d0ff]Perisai memantulkan [b]%d DMG[/b] ke %s![/color]" % [SHIELD_THORNS_DMG, e["name"]])
	_flash(eu, Color(0.62, 0.90, 1.0))
	_update_unit(eu, e, true, ei)
	if is_dewata_p1 and not bool(e.get("flying", false)) and not bool(e.get("pending_phase2", false)) and float(e["hp"]) <= float(e["max"]) * 0.5:
		_dewata_enter_flying(ei)
	if int(e["hp"]) <= 0 and not String(e.get("bandit_role", "")).is_empty():
		_on_bandit_defeated(ei)

func _apply_enemy_damage(idx: int, dmg: int, hit_col: Color = Color(1, 0.45, 0.35), shake_amp: float = 5.0, spawn_default_burst: bool = true, big_num: bool = false,
		cinematic_feedback: bool = false) -> void:
	var c: Dictionary = party[idx]
	var had_shield: bool = int(c["shield"]) > 0
	var absorbed: int = mini(int(c["shield"]), dmg)
	c["shield"] -= absorbed
	var real: int = dmg - absorbed
	c["hp"] = max(0, int(c["hp"]) - real)
	if _am:
		_am.play_sfx("hit" if real > 0 else "shield", 0.08)
	var pos := _ucenter(party_units[idx])
	if had_shield and not _thorns_done_this_attack and _active_attacker_idx >= 0:
		_thorns_done_this_attack = true
		_apply_shield_thorns(_active_attacker_idx, pos)
	if cinematic_feedback:
		_update_unit(party_units[idx], c, false, idx)
		return
	if real > 0:
		_float_at(pos + Vector2(0, -60), "-%d" % real, hit_col, big_num, "p_%d" % idx)
		if spawn_default_burst:
			_burst(pos, hit_col, 10)
	else:
		_float_at(pos + Vector2(0, -60), "Tertahan", Color(0.6, 0.85, 1.0), false, "p_%d" % idx)
		_burst(pos, Color(0.6, 0.85, 1.0), 10)
	_update_unit(party_units[idx], c, false, idx)
	_flash(party_units[idx], Color(0.55, 0.88, 1.0) if real <= 0 else hit_col)
	_shake_unit(party_units[idx])
	_shake_stage(shake_amp)

# Tier B (Pengawal Elit — Chapter 3): 2 skill jarak dekat berotasi (Tusukan Tombak Elit & Serbuan Tombak Keraton), FULL MELEE DASH!
func _elite_guard_attack(ei: int) -> void:
	var e: Dictionary = enemies[ei]
	var eu: Dictionary = enemy_units[ei]
	var idx := _pick_alive_party_idx()
	if idx < 0:
		return
	var pu: Dictionary = party_units[idx]
	var vfx := _get_vfx()
	var sk: String = String(e.get("intent_skill", "tusukan"))
	var sk_name: String = String(e.get("intent_label", "Tusukan Elit"))
	var hits := int(e["i_hits"])
	var crimson := Color(1.0, 0.32, 0.18)
	var gold := Color(1.0, 0.78, 0.32)
	var bright := Color(1.0, 0.96, 0.80)
	_log("[color=#e8a056]%s melancarkan [b]%s[/b] (%d serangan)![/color]" % [e["name"], sk_name, hits])
	eu["idle"].pause()

	# 1. Redup latar mantap + kamera fokus ke Pengawal Elit + kuda-kuda ready -> windup
	_set_stage_dim(0.66 if sk == "serbuan" else 0.62, 0.22)
	_set_guide_dim(true, 0.20)
	_cam_focus(_ucenter(eu), 1.14, 0.24)
	_pose(eu, "ready")
	await _body_squash(eu, Vector2(1.04, 0.96), 0.04, 0.16).finished
	_pose(eu, "windup")
	if sk == "serbuan":
		vfx.spawn_mandala(stage, _uground(eu), 76.0, crimson, gold, 0.84, 0.34, 1.5, PackedStringArray(), null, int(eu["root"].z_index) - 2)
		vfx.spawn_rising_ring(fx, _uground(eu), 110.0, 58.0, gold, 0.52, 0.0)
		_telegraph_target(pu, crimson, 0.32)
	else:
		vfx.spawn_shockwave(fx, _uground(eu), 54.0, gold, 0.38, 0.34, 0.18, 2.2, 0.78)
	await _body_squash(eu, Vector2(1.08, 0.92), 0.06, 0.22, Vector2(10.0, 0.0)).finished

	# 2. FULL MELEE DASH tepat sampai ujung tombak panjang menjangkau Aji Saka + kamera menyusul!
	var dest := Vector2(pu["root"].position.x + float(pu["w"]) + 28.0, eu["home"].y)
	_play_sfx("spear", 0.06)
	vfx.spawn_sparks(fx, _uground(eu), gold, 14, 65.0, 175.0, 0.0, 1.1, 0.40)
	_cam_focus(_ucenter(pu), 1.17, 0.30)
	await _enemy_dash_to(eu, dest, Color(1.0, 0.46, 0.22, 0.62), -0.10)
	eu["visual"].position = Vector2.ZERO
	eu["visual"].scale = Vector2.ONE
	eu["visual"].rotation = 0.0

	# 3. Tusukan Tombak Panjang (1x tajam atau 2x serbuan dengan CrossCrescent penutup!)
	for k in range(hits):
		if party[idx]["hp"] <= 0:
			break
		var last := (k == hits - 1)
		if k > 0:
			_pose(eu, "windup")
			await _body_squash(eu, Vector2(1.06, 0.94), 0.05, 0.15, Vector2(14.0, 0.0)).finished
		_pose(eu, "atk")
		_play_sfx("spear_heavy" if (last and sk == "serbuan") else "spear", 0.04)
		_body_squash(eu, Vector2(1.06, 0.96), -0.06, 0.10, Vector2(-14.0, 0.0))
		await _battle_timer(0.07, false).timeout
		var hit_pos := _ucenter(pu) + Vector2(0.0, 10.0)
		if last and sk == "serbuan":
			_cam_focus(hit_pos, 1.20, 0.14)
			vfx.spawn_pierce_thrust(fx, hit_pos + Vector2(148.0, 16.0), hit_pos + Vector2(-34.0, -2.0), crimson, bright, 34.0, 0.36)
			vfx.spawn_pierce_thrust(fx, hit_pos + Vector2(128.0, -26.0), hit_pos + Vector2(-30.0, 14.0), gold, bright, 21.0, 0.30)
			vfx.spawn_pierce_thrust(fx, hit_pos + Vector2(128.0, 42.0), hit_pos + Vector2(-30.0, -14.0), crimson, bright, 21.0, 0.30)
			vfx.spawn_shockwave(fx, hit_pos, 68.0, crimson, 0.40, 1.0, 0.22, 2.5, 0.86)
			vfx.spawn_shockwave(fx, hit_pos, 46.0, gold, 0.32, 1.0, 0.24, 2.2, 0.78)
			vfx.spawn_sparks(fx, hit_pos, gold, 26, 80.0, 235.0, PI, 1.35, 0.50)
			_screen_flash(Color(1.0, 0.56, 0.30, 0.20))
		else:
			vfx.spawn_pierce_thrust(fx, hit_pos + Vector2(134.0, 18.0), hit_pos + Vector2(-32.0, 0.0), crimson, bright, 28.0, 0.32)
			vfx.spawn_shockwave(fx, hit_pos + Vector2(-8.0, 0.0), 54.0, gold, 0.36, 1.0, 0.24, 2.3, 0.82)
			vfx.spawn_sparks(fx, hit_pos, gold, 18, 70.0, 200.0, PI, 1.0, 0.42)
		_apply_enemy_damage(idx, int(e["i_dmg"]), Color(1.0, 0.44, 0.28), 8.0 if (last and sk == "serbuan") else 6.5, false, last and sk == "serbuan")
		await _hitstop(0.095 if (last and sk == "serbuan") else 0.075)
		await _battle_timer(0.18, false).timeout

	await _battle_timer(0.14, false).timeout
	_pose(eu, "ready")
	_cam_reset(0.30)
	_set_stage_dim(0.0, 0.28)
	_set_guide_dim(false, 0.26)
	await _puppet_return(eu)
	_pose(eu, "idle")

# Tier A (Dora Rival — Chapter 7, 2 Fase): Sabetan Kilat, Tebasan Silang / Silang Pusaka (3-hit),
# Tebasan Terjang, Himpun Sumpah (Celah! +35%), Pusaran Janji, serta Slot Hook Serangan Berat Fase II.
func _dora_duel_attack(ei: int) -> void:
	var e: Dictionary = enemies[ei]
	var eu: Dictionary = enemy_units[ei]
	var idx := _pick_alive_party_idx()
	if idx < 0:
		return
	var pu: Dictionary = party_units[idx]
	var vfx := _get_vfx()
	var sk: String = String(e.get("intent_skill", "sabetan"))
	var sk_name: String = String(e.get("intent_label", "Sabetan Kilat"))
	var hits := int(e["i_hits"])
	var is_p2 := int(e.get("phase", 1)) >= 2
	var amber := Color(1.0, 0.72, 0.26)
	var crimson := Color(0.96, 0.28, 0.16)
	var bright := Color(1.0, 0.96, 0.80)

	# Bila HP Dora melewati ambang ultimate (Fase I <=25% / Fase II <=50%), alihkan aksi ini menjadi Himpun Sumpah untuk Padhajayanya!
	var dora_ult_pending: bool = (bool(e.get("dora_p1_ult_pending", false)) if not is_p2 else bool(e.get("dora_p2_ult_pending", false)))
	if dora_ult_pending and not bool(e.get("dora_ult_charged", false)) and int(e.get("ult_casts", 0)) < DORA_MAX_ULTS:
		sk = "himpun"
		e["intent_skill"] = "himpun"
		e["intent_label"] = "Himpun · Celah!"
		e["dora_ult_charged"] = true
		if is_p2:
			e["dora_p2_ult_pending"] = false
		else:
			e["dora_p1_ult_pending"] = false

	# 0A. Himpun Sumpah (Telegraph + Celah! +35% — 0 DMG, peringatan serangan besar berikutnya)
	if sk == "himpun":
		eu["idle"].pause()
		_set_stage_dim(0.66 if is_p2 else 0.60, 0.22, Color(0.06, 0.016, 0.018))
		_set_guide_dim(true, 0.20)
		var ec := _ucenter(eu)
		var eg := _uground(eu)
		_cam_focus(ec, 1.18, 0.26)
		_pose(eu, "charge")
		if _am:
			_am.play_sfx("oath_bell", 0.02)
			_am.play_sfx("pusaka_charge", 0.04)
		vfx.spawn_mandala(stage, eg, 128.0 if is_p2 else 108.0, crimson, amber, 1.05, 0.34, -1.5, PackedStringArray(), null, int(eu["root"].z_index) - 2)
		vfx.spawn_rising_ring(fx, eg, 152.0 if is_p2 else 132.0, 76.0, amber, 0.62, 0.0)
		vfx.spawn_rising_ring(fx, eg, 170.0 if is_p2 else 148.0, 66.0, crimson, 0.66, 0.14)
		vfx.spawn_star_flare(fx, ec + Vector2(-26.0, -24.0), 54.0 if is_p2 else 44.0, bright, 0.46, true)
		vfx.spawn_sparks(fx, ec, amber, 22, 55.0, 185.0, 0.0, TAU, 0.52)
		await _body_squash(eu, Vector2(1.08, 0.91), 0.06, 0.22).finished
		if bool(e.get("dora_ult_charged", false)):
			_float_at(ec + Vector2(0, -104), "HIMPUN SUMPAH!", Color(1.0, 0.72, 0.34), false, "e_%d_himpun" % ei)
			_log("[color=#ff8a56][b]AWAS![/b] Dora menghimpun puncak tenaga kerisnya — bersiaplah menahan [b]Padhajayanya (2×20 = 40 DMG)[/b] giliran berikutnya![/color]")
		elif is_p2:
			_float_at(ec + Vector2(0, -104), "HIMPUN SUMPAH!", Color(1.0, 0.74, 0.36), false, "e_%d_himpun" % ei)
			_log("[color=#ff9658][b]AWAS![/b] Dora memusatkan bara kerisnya — bersiaplah menahan [b]Pusaran Murka (2×14 = 28 DMG)[/b] giliran berikutnya![/color]")
		else:
			_float_at(ec + Vector2(0, -104), "HIMPUN SUMPAH!", Color(1.0, 0.80, 0.40), false, "e_%d_himpun" % ei)
			_log("[color=#f0b458][b]AWAS![/b] Dora memusatkan kuda-kuda keris — bersiaplah menahan [b]Pusaran Janji (2×12 = 24 DMG)[/b] giliran berikutnya![/color]")
		_rumble(7.0, 3)
		await _battle_timer(0.52, false).timeout
		_pose(eu, "idle")
		_cam_reset(0.28)
		_set_stage_dim(0.0, 0.26)
		_set_guide_dim(false, 0.24)
		eu["idle"].play()
		return

	if sk == "energi" and int(e.get("ult_casts", 0)) < DORA_MAX_ULTS:
		await _dora_phase2_heavy_slot(ei, idx)
		return

	_log("[color=#f0b458]%s menerjang dengan [b]%s[/b]![/color]" % [e["name"], sk_name])
	eu["idle"].pause()

	# 1. Redup latar mantap + fokus kamera ke Dora + ancang-ancang sesuai tingkat jurus
	_set_stage_dim(0.68 if sk == "pusaran" or is_p2 else 0.62, 0.22)
	_set_guide_dim(true, 0.20)
	_cam_focus(_ucenter(eu), 1.15, 0.24)
	_pose(eu, "charge")
	if sk == "pusaran":
		vfx.spawn_mandala(stage, _uground(eu), 96.0, crimson, amber, 0.98, 0.34, 1.6, PackedStringArray(), null, int(eu["root"].z_index) - 2)
		vfx.spawn_rising_ring(fx, _uground(eu), 130.0, 68.0, amber, 0.54, 0.0)
		_telegraph_target(pu, amber, 0.32)
	elif sk == "silang" or sk == "terjang":
		_pose(eu, "atk2a")
		vfx.spawn_star_flare(fx, _ucenter(eu) + Vector2(-24.0, -20.0), 44.0, bright, 0.36, true)
		_telegraph_target(pu, crimson, 0.30)
	else:
		vfx.spawn_shockwave(fx, _uground(eu), 52.0, amber, 0.36, 0.34, 0.18, 2.2, 0.78)
	await _body_squash(eu, Vector2(1.09, 0.90), 0.08, 0.24, Vector2(10.0, 0.0)).finished

	# 2. FULL LEAPING MELEE DASH (atk2b) tepat ke hadapan Sembada + kamera tracking!
	var dest := Vector2(pu["root"].position.x + float(pu["w"]) - 6.0, eu["home"].y)
	_pose(eu, "atk2b")
	_play_sfx("slash", 0.05)
	vfx.spawn_sparks(fx, _uground(eu), crimson if is_p2 else amber, 16, 65.0, 190.0, 0.0, 1.1, 0.40)
	_cam_focus(_ucenter(pu), 1.18, 0.30)
	await _enemy_dash_to(eu, dest, Color(1.0, 0.48, 0.20, 0.64) if is_p2 else Color(1.0, 0.70, 0.24, 0.62), -0.14)
	eu["visual"].position = Vector2.ZERO
	eu["visual"].scale = Vector2.ONE
	eu["visual"].rotation = 0.0

	# 3. Rentetan tebasan keris jarak dekat (2-hit atau 3-hit kombo di Fase II)
	for k in range(hits):
		if party[idx]["hp"] <= 0:
			break
		var last := (k == hits - 1)
		if k > 0:
			_pose(eu, "atk2b")
			await _body_squash(eu, Vector2(1.06, 0.94), 0.08, 0.12 if hits >= 3 else 0.13, Vector2(12.0, -6.0)).finished
		_pose(eu, "atk")
		_play_sfx("keris_clash" if (last or is_p2) else "slash", 0.05)
		_enemy_ghost(eu, Color(1.0, 0.48, 0.22, 0.58) if is_p2 else Color(1.0, 0.72, 0.28, 0.56))
		_body_squash(eu, Vector2(1.10, 0.92), -0.14, 0.085, Vector2(-16.0, -4.0 if last else 0.0))
		await _battle_timer(0.065, false).timeout
		var hit_pos := _ucenter(pu)
		if last and sk == "pusaran":
			_cam_focus(hit_pos, 1.22, 0.14)
			_play_sfx("pusaka_launch", 0.04)
			vfx.spawn_cross_crescent(fx, hit_pos + Vector2(26.0, 0.0), 128.0, crimson, amber, true)
			vfx.spawn_lightning_bolt(fx, hit_pos + Vector2(56.0, -145.0), _uground(pu), amber, bright, 6.2, 0.34, 41)
			vfx.spawn_ground_crack(stage, _uground(pu), 94.0, crimson, amber, 0.90, int(pu["root"].z_index) - 1)
			vfx.spawn_shockwave(fx, _uground(pu), 76.0, amber, 0.54, 0.34, 0.16, 2.7, 0.85)
			vfx.spawn_sparks(fx, hit_pos, amber, 30, 85.0, 245.0, 0.0, TAU, 0.60)
			_screen_flash(Color(1.0, 0.82, 0.42, 0.32))
			_apply_enemy_damage(idx, int(e["i_dmg"]), Color(1.0, 0.52, 0.26), 10.0, false, true)
			await _hitstop(0.13)
		elif last and (sk == "silang" or sk == "terjang"):
			_cam_focus(hit_pos, 1.20, 0.14)
			vfx.spawn_cross_crescent(fx, hit_pos + Vector2(26.0, 0.0), 120.0 if is_p2 else 116.0, crimson, amber, true)
			vfx.spawn_shockwave(fx, hit_pos, 62.0 if is_p2 else 58.0, amber, 0.48, 1.0, 0.18, 2.4, 0.78)
			vfx.spawn_sparks(fx, hit_pos, crimson if is_p2 else amber, 26, 75.0, 225.0, PI, 1.8, 0.50)
			_screen_flash(Color(1.0, 0.62, 0.28, 0.26) if is_p2 else Color(1.0, 0.72, 0.34, 0.24))
			_apply_enemy_damage(idx, int(e["i_dmg"]), Color(1.0, 0.44, 0.24), 9.0 if is_p2 else 8.5, false, true)
			await _hitstop(0.105 if is_p2 else 0.10)
		else:
			var ang := 2.48 if k % 2 == 0 else -2.52
			vfx.spawn_crescent_slash(fx, hit_pos + Vector2(28.0, 0.0), ang, 106.0 if is_p2 else 102.0, crimson if (is_p2 and k % 2 == 1) else amber, 22.0, 0.34)
			vfx.spawn_sparks(fx, hit_pos, amber, 18, 65.0, 200.0, ang, 1.4, 0.42)
			_apply_enemy_damage(idx, int(e["i_dmg"]), Color(1.0, 0.50, 0.28), 6.5 if is_p2 else 6.0, false, last)
			await _hitstop(0.075)
		await _battle_timer(0.15 if hits >= 3 else 0.17, false).timeout

	await _battle_timer(0.16, false).timeout
	_pose(eu, "idle")
	_cam_reset(0.30)
	_set_stage_dim(0.0, 0.28)
	_set_guide_dim(false, 0.26)
	await _puppet_return(eu)

# The stage stays live beneath the cinematic for the opening and the return.
func _dora_phase2_heavy_slot(ei: int, idx: int) -> void:
	var script := _load_script_fast(PATH_PADHAJAYANYA)
	if script == null or not script.can_instantiate():
		await _dora_heavy_fallback(ei, idx)
		return
	var e: Dictionary = enemies[ei]
	var target_data: Dictionary = party[idx]
	_log("[color=#ffab6e][b]Dora[/b] melepaskan [b]Padhajayanya[/b] (%d×%d DMG)![/color]" % [e["i_hits"], e["i_dmg"]])
	var cinema: Control = script.new()
	var hidden_hud: Array[Control] = []
	for child in get_children():
		if child is Control and child.visible and child not in [stage, _stage_grade, _pause_button, pause_ov]:
			hidden_hud.append(child)
			child.hide()
	var aura: Timer = enemy_units[ei].get("p2_aura_timer")
	var resume_aura := is_instance_valid(aura) and not aura.paused
	if resume_aura:
		aura.paused = true
	add_child(cinema)
	cinema.bind_actor(enemy_units[ei]["sprite"], enemy_units[ei])
	cinema.bind_target(party_units[idx], target_data, int(e["i_dmg"]))
	cinema.impact.connect(func(index: int) -> void:
		var hp_before := int(target_data["hp"])
		var shield_before := int(target_data["shield"])
		_apply_enemy_damage(idx, int(e["i_dmg"]), Color.WHITE, 0.0, false, false, true)
		cinema.resolve_hit(index, hp_before - int(target_data["hp"]), int(target_data["hp"]) <= 0,
			shield_before - int(target_data["shield"])))
	cinema.play(_get_vfx().get_soft_orb_tex(), _get_cutin_font(), Game.aksara_font,
		_syl_glyphs(Aksara.parse("padhajayanya")), _am)
	await cinema.finished
	cinema.queue_free()
	_mark_dora_ult_done(e)
	if resume_aura and is_instance_valid(aura):
		aura.paused = false
	for ctrl in hidden_hud:
		if is_instance_valid(ctrl):
			ctrl.show()
	_refresh_hud()

func _dora_heavy_fallback(ei: int, idx: int) -> void:
	var e: Dictionary = enemies[ei]
	var eu: Dictionary = enemy_units[ei]
	var pu: Dictionary = party_units[idx]
	var vfx := _get_vfx()
	var hits := int(e["i_hits"])
	var amber := Color(1.0, 0.74, 0.26)
	var crimson := Color(0.96, 0.24, 0.16)
	var bright := Color(1.0, 0.96, 0.82)
	_log("[color=#ff6446][b]%s[/b] melepaskan [b]%s[/b] (%d×%d DMG)![/color]" % [e["name"], String(e.get("intent_label", "Padhajayanya")), hits, int(e["i_dmg"])])
	eu["idle"].pause()

	_set_stage_dim(0.74, 0.24, Color(0.07, 0.015, 0.02))
	_set_guide_dim(true, 0.20)
	_cam_focus(_ucenter(eu), 1.20, 0.26)
	_pose(eu, "charge")
	if _am:
		_am.play_sfx("oath_bell", 0.0)
	vfx.spawn_mandala(stage, _uground(eu), 132.0, crimson, amber, 1.05, 0.34, -1.7, PackedStringArray(), null, int(eu["root"].z_index) - 2)
	vfx.spawn_rising_ring(fx, _uground(eu), 160.0, 82.0, crimson, 0.56, 0.0)
	_telegraph_target(pu, crimson, 0.34)
	await _body_squash(eu, Vector2(1.10, 0.89), 0.08, 0.26, Vector2(12.0, 0.0)).finished

	var dest := Vector2(pu["root"].position.x + float(pu["w"]) - 8.0, eu["home"].y)
	_pose(eu, "atk2b")
	_play_sfx("pusaka_launch", 0.02)
	vfx.spawn_sparks(fx, _uground(eu), crimson, 22, 75.0, 225.0, 0.0, 1.3, 0.44)
	_cam_focus(_ucenter(pu), 1.22, 0.28)
	await _enemy_dash_to(eu, dest, Color(1.0, 0.38, 0.18, 0.68), -0.16, 0.19)
	eu["visual"].position = Vector2.ZERO
	eu["visual"].scale = Vector2.ONE
	eu["visual"].rotation = 0.0

	for k in range(hits):
		if party[idx]["hp"] <= 0:
			break
		var last := (k == hits - 1)
		if k > 0:
			_pose(eu, "atk2a")
			await _body_squash(eu, Vector2(1.08, 0.92), 0.10, 0.14, Vector2(14.0, -8.0)).finished
		_pose(eu, "atk")
		_play_sfx("keris_clash", 0.02)
		if last:
			_play_sfx("ultimate", 0.0)
		_enemy_ghost(eu, Color(1.0, 0.36, 0.16, 0.64))
		_body_squash(eu, Vector2(1.12, 0.90), -0.16, 0.085, Vector2(-20.0, -6.0 if last else 0.0))
		await _battle_timer(0.065, false).timeout
		var hit_pos := _ucenter(pu)
		_cam_focus(hit_pos, 1.24 if last else 1.20, 0.12)
		vfx.spawn_cross_crescent(fx, hit_pos + Vector2(24.0, 0.0), 146.0 if last else 124.0, crimson, amber, true)
		if last:
			vfx.spawn_lightning_bolt(fx, hit_pos + Vector2(52.0, -155.0), _uground(pu), crimson, bright, 7.6, 0.36, 53)
			vfx.spawn_lightning_bolt(fx, hit_pos + Vector2(-26.0, -155.0), _uground(pu), amber, bright, 5.8, 0.32, 71)
			vfx.spawn_ground_crack(stage, _uground(pu), 116.0, crimson, amber, 1.04, int(pu["root"].z_index) - 1)
			vfx.spawn_shockwave(fx, _uground(pu), 92.0, crimson, 0.60, 0.34, 0.16, 3.0, 0.90)
			vfx.spawn_shockwave(fx, hit_pos, 76.0, amber, 0.50, 1.0, 0.18, 2.7, 0.82)
			vfx.spawn_sparks(fx, hit_pos, amber, 36, 90.0, 270.0, 0.0, TAU, 0.66)
			_screen_flash(Color(1.0, 0.44, 0.20, 0.36))
		else:
			vfx.spawn_shockwave(fx, hit_pos, 64.0, amber, 0.44, 1.0, 0.18, 2.5, 0.80)
			vfx.spawn_sparks(fx, hit_pos, crimson, 22, 80.0, 230.0, PI, 1.8, 0.50)
			_screen_flash(Color(1.0, 0.64, 0.30, 0.24))
		_apply_enemy_damage(idx, int(e["i_dmg"]), Color(1.0, 0.32, 0.20), 12.0 if last else 9.0, false, true)
		await _hitstop(0.145 if last else 0.095)
		await _battle_timer(0.18, false).timeout

	await _battle_timer(0.16, false).timeout
	_pose(eu, "idle")
	_cam_reset(0.32)
	_set_stage_dim(0.0, 0.30)
	_set_guide_dim(false, 0.26)
	await _puppet_return(eu)
	if String(e.get("intent_skill", "")) == "energi":
		_mark_dora_ult_done(e)

func _dewata_boss_attack(ei: int) -> void:
	var e: Dictionary = enemies[ei]
	var eu: Dictionary = enemy_units[ei]
	var vfx := _get_vfx()
	var sk: String = String(e.get("intent_skill", "proyektil"))
	var sk_name: String = String(e.get("intent_label", "Serangan Raja"))
	var am := _am
	var crimson := Color(0.95, 0.20, 0.16)
	var ember := Color(1.0, 0.56, 0.22)
	var bright := Color(1.0, 0.94, 0.78)
	_log("[color=#ff7256]%s melancarkan [b]%s[/b]![/color]" % [e["name"], sk_name])
	eu["idle"].pause()
	var hover_y: float = DEWATA_FLY_Y if (int(e.get("phase", 1)) == 1 and bool(e.get("flying", false))) else 0.0
	var prev_htw: Tween = eu.get("dewata_hover_tw", null) as Tween
	if prev_htw != null and prev_htw.is_valid():
		prev_htw.kill()
		eu["dewata_hover_tw"] = null

	if sk == "proyektil" or sk == "proyektil_terbang":
		var flying_sk := (sk == "proyektil_terbang")
		var pose_idle := "s2" if flying_sk else "s4"
		var pose_cast := "s1" if flying_sk else "s3"
		_set_stage_dim(0.62, 0.22, Color(0.05, 0.01, 0.01))
		_set_guide_dim(true, 0.20)
		_cam_focus(_ucenter(eu), 1.14, 0.26)
		_pose(eu, pose_idle)
		await _slide(eu, -36.0, 0.22)
		var orbit_front: DewataOrbitFX = eu.get("dewata_orbit_front", null) as DewataOrbitFX
		var detached_any := false
		for k in range(int(e["i_hits"])):
			var idx := _pick_alive_party_idx()
			if idx < 0:
				break
			var pu: Dictionary = party_units[idx]
			_pose(eu, pose_cast)
			if am:
				am.play_sfx("dark_cast", 0.06)
			var dest: Vector2 = _ucenter(pu)
			var origin: Vector2 = _ucenter(eu) + Vector2(-46.0, -56.0 if flying_sk else -12.0)
			if flying_sk and orbit_front != null and is_instance_valid(orbit_front):
				var launched := orbit_front.detach_next_orb()
				origin = launched["pos"]
				detached_any = true
			vfx.spawn_shockwave(fx, origin, 54.0 if flying_sk else 46.0, crimson, 0.26, 1.0, 1.35, 0.22, 0.82)
			vfx.spawn_star_flare(fx, origin, 30.0 if flying_sk else 24.0, ember, 0.28, flying_sk)
			var proj := DewataOrbProjectile.new()
			proj.soft_orb_tex = vfx.get_soft_orb_tex()
			proj.glow_scale = 0.72 if flying_sk else 0.45
			proj.z_index = 20
			fx.add_child(proj)
			proj.push_pos(origin)
			var t_charge := create_tween()
			t_charge.tween_property(proj, "glow_scale", 1.18 if flying_sk else 1.05, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			await t_charge.finished
			# Kamera menyusul lintasan melengkung bola sihir dari orbit Prabu ke Aji Saka!
			_cam_focus(dest, 1.16, 0.30)
			var ctrl := (origin + dest) * 0.5 + Vector2(0.0, (-68.0 if k % 2 == 0 else -24.0) if flying_sk else -34.0)
			var fly_dur := 0.32 if flying_sk else 0.30
			var t_fly := create_tween()
			t_fly.tween_method(func(u_t: float) -> void:
				var p1 := origin.lerp(ctrl, u_t)
				var p2 := ctrl.lerp(dest, u_t)
				proj.push_pos(p1.lerp(p2, u_t))
			, 0.0, 1.0, fly_dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			for tr in 4:
				vfx.spawn_sparks(fx, proj.position, ember, 3, 24.0, 82.0, 0.0, 1.4, 0.30)
				await _battle_timer(0.068, false).timeout
			if t_fly.is_running():
				await t_fly.finished
			proj.queue_free()
			# Ledakan tumbukan bola energi kelam: inti ledakan memuai, gelombang kejut ganda, kilat & percikan bara (tanpa tebasan & tanpa lingkaran rapalan!)
			var g_pu := _uground(pu)
			var blast_r := 52.0 if flying_sk else 42.0
			var blast_orb := _orb(dest, blast_r, crimson)
			blast_orb.scale = Vector2(0.32, 0.32)
			blast_orb.self_modulate = Color(crimson.r, crimson.g, crimson.b, 0.92)
			var t_blast := blast_orb.create_tween().set_parallel(true)
			t_blast.tween_property(blast_orb, "scale", Vector2(1.95, 1.95), 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			t_blast.tween_property(blast_orb, "self_modulate:a", 0.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t_blast.chain().tween_callback(blast_orb.queue_free)
			vfx.spawn_star_flare(fx, dest, 28.0 if flying_sk else 24.0, ember.lightened(0.28), 0.24, flying_sk)
			vfx.spawn_shockwave(fx, dest, 64.0 if flying_sk else 54.0, crimson, 0.38, 1.0, 0.32, 2.4, 0.90)
			vfx.spawn_shockwave(fx, dest, 42.0 if flying_sk else 34.0, ember, 0.28, 1.0, 0.30, 2.1, 0.80)
			if flying_sk:
				vfx.spawn_lightning_bolt(fx, dest + Vector2(28.0, -145.0), g_pu, crimson, bright, 4.6, 0.26, k * 7 + 3)
			vfx.spawn_sparks(fx, dest, ember, 24 if flying_sk else 18, 72.0, 220.0, PI, 2.5, 0.46)
			vfx.spawn_sparks(fx, dest, crimson.lightened(0.22), 10 if flying_sk else 8, 55.0, 165.0, 0.0, TAU, 0.38)
			if am:
				am.play_sfx("dark_impact", 0.05)
			_apply_enemy_damage(idx, int(e["i_dmg"]), Color(1.0, 0.34, 0.24), 7.0 if flying_sk else 6.0, false, k == int(e["i_hits"]) - 1)
			await _hitstop(0.07)
			_pose(eu, pose_idle)
			await _battle_timer(0.18, false).timeout
		if detached_any and orbit_front != null and is_instance_valid(orbit_front):
			orbit_front.regrow_all_orbs()
	elif sk == "cakar":
		# Fase 2 Skill 1 (TRUE MELEE DASH): s6 -> dash berbayang -> s7 -> s8 (3 goresan cakar paralel ganas!)
		var idx := _pick_alive_party_idx()
		if idx >= 0:
			var pu: Dictionary = party_units[idx]
			_set_stage_dim(0.66, 0.22, Color(0.06, 0.01, 0.01))
			_set_guide_dim(true, 0.20)
			_cam_focus(_ucenter(eu), 1.14, 0.24)
			_telegraph_target(pu, crimson, 0.32)
			_pose(eu, "s6")
			await _body_squash(eu, Vector2(1.08, 0.91), 0.06, 0.20).finished
			var dest_pos := Vector2(pu["root"].position.x + float(pu["w"]) + 88.0, eu["home"].y)
			_cam_focus(_ucenter(pu), 1.18, 0.30)
			await _enemy_dash_to(eu, dest_pos, Color(0.95, 0.18, 0.16, 0.62), -0.10)
			eu["visual"].position = Vector2.ZERO
			eu["visual"].scale = Vector2.ONE
			eu["visual"].rotation = 0.0
			for k in range(int(e["i_hits"])):
				if party[idx]["hp"] <= 0:
					break
				var last := (k == int(e["i_hits"]) - 1)
				_pose(eu, "s7")
				await _body_squash(eu, Vector2(1.06, 0.94), 0.08, 0.18, Vector2(10.0, 0.0)).finished
				_pose(eu, "s8")
				if am:
					am.play_sfx("claw", 0.05)
				_body_squash(eu, Vector2(1.08, 0.93), -0.10, 0.08, Vector2(-18.0, 0.0))
				var hit_pos := _ucenter(pu) + Vector2(randf_range(-10, 10), randf_range(-14, 8))
				vfx.spawn_claw_rip(fx, hit_pos, crimson, ember, 102.0 if last else 90.0, true)
				if last:
					vfx.spawn_shockwave(fx, hit_pos, 64.0, crimson, 0.48, 1.0, 0.18, 2.5, 0.82)
					_screen_flash(Color(0.90, 0.16, 0.14, 0.24))
				_apply_enemy_damage(idx, int(e["i_dmg"]), Color(1.0, 0.26, 0.22), 9.0 if last else 7.5, false, last)
				await _hitstop(0.095 if last else 0.075)
				await _battle_timer(0.20, false).timeout
	elif sk == "makan":
		# Fase 2 Skill 2 (TRUE MELEE DASH): s7 -> dash predator -> s6 -> s5 -> s7 (gigitan rahang dahsyat!)
		var idx := _pick_alive_party_idx()
		if idx >= 0:
			var pu: Dictionary = party_units[idx]
			_set_stage_dim(0.68, 0.22, Color(0.07, 0.01, 0.01))
			_set_guide_dim(true, 0.20)
			_cam_focus(_ucenter(eu), 1.14, 0.24)
			_telegraph_target(pu, crimson, 0.32)
			_pose(eu, "s7")
			await _body_squash(eu, Vector2(1.10, 0.88), 0.06, 0.20).finished
			var dest_pos := Vector2(pu["root"].position.x + float(pu["w"]) + 76.0, eu["home"].y)
			_cam_focus(_ucenter(pu), 1.19, 0.30)
			await _enemy_dash_to(eu, dest_pos, Color(0.88, 0.12, 0.14, 0.64), -0.12)
			eu["visual"].position = Vector2.ZERO
			eu["visual"].scale = Vector2.ONE
			eu["visual"].rotation = 0.0
			for k in range(int(e["i_hits"])):
				if party[idx]["hp"] <= 0:
					break
				var last := (k == int(e["i_hits"]) - 1)
				_pose(eu, "s6")
				vfx.spawn_shockwave(fx, _ucenter(pu), 52.0, crimson, 0.28, 1.0, 1.3, 0.25, 0.72)
				await _battle_timer(0.16, false).timeout
				_pose(eu, "s5")
				if am:
					am.play_sfx("jaw_bite", 0.04)
				_body_squash(eu, Vector2(1.12, 0.90), -0.12, 0.08, Vector2(-22.0, 0.0))
				var hit_pos := _ucenter(pu)
				_cam_focus(hit_pos, 1.22, 0.12)
				_screen_flash(Color(0.88, 0.12, 0.12, 0.28))
				vfx.spawn_crescent_slash(fx, hit_pos, PI * 0.52, 92.0, crimson, 22.0, 0.30, 2.2)
				vfx.spawn_crescent_slash(fx, hit_pos, -PI * 0.48, 92.0, ember, 22.0, 0.30, 2.2)
				vfx.spawn_shockwave(fx, hit_pos, 68.0, crimson, 0.46, 1.0, 0.18, 2.4, 0.80)
				vfx.spawn_sparks(fx, hit_pos, ember, 24, 80.0, 230.0, 0.0, TAU, 0.52)
				if last:
					vfx.spawn_ground_crack(stage, _uground(pu), 88.0, crimson, ember, 0.86, int(pu["root"].z_index) - 1)
				_apply_enemy_damage(idx, int(e["i_dmg"]), Color(1.0, 0.22, 0.20), 10.5, false, last)
				await _hitstop(0.115 if last else 0.095)
				_pose(eu, "s7")
				await _battle_timer(0.20, false).timeout
	elif sk == "himpun":
		# Fase 2 Skill 3 (Charge Telegraph): raungan merah menghimpun energi — 0 DMG, siapkan Semburan Murka (%d DMG) berikutnya!
		_set_stage_dim(0.68, 0.24, Color(0.06, 0.01, 0.015))
		_set_guide_dim(true, 0.22)
		var ec := _ucenter(eu)
		var eg := _uground(eu)
		_cam_focus(ec, 1.18, 0.28)
		_pose(eu, "s6")
		await _body_squash(eu, Vector2(1.09, 0.90), 0.05, 0.20).finished
		_pose(eu, "s5")
		if am:
			am.play_sfx("pusaka_charge", 0.04)
		var mouth := ec + Vector2(-118.0, -26.0)
		vfx.spawn_mandala(stage, eg, 140.0, crimson, ember, 1.15, 0.34, -1.6, PackedStringArray(), null, int(eu["root"].z_index) - 2)
		vfx.spawn_rising_ring(fx, eg, 172.0, 90.0, crimson, 0.68, 0.0)
		vfx.spawn_rising_ring(fx, eg, 188.0, 76.0, ember, 0.72, 0.16)
		vfx.spawn_star_flare(fx, mouth, 56.0, bright, 0.50, true)
		vfx.spawn_lightning_bolt(fx, mouth + Vector2(-18.0, -130.0), eg, crimson, bright, 6.2, 0.32, 61)
		vfx.spawn_sparks(fx, mouth, ember, 24, 55.0, 190.0, 0.0, TAU, 0.56)
		_float_at(ec + Vector2(-42.0, -94.0), "HIMPUN MURKA!", Color(1.0, 0.68, 0.36), false, "e_%d_himpun" % ei)
		_rumble(8.0, 4)
		_log("[color=#ff8a56][b]AWAS![/b] Dewata Cengkar menghimpun energi kelam — bersiaplah menghadapi Semburan Murka (%d DMG) giliran berikutnya![/color]" % DEWATA_ULT_DMG)
		await _battle_timer(0.62, false).timeout
	else:
		# Fase 2 Skill 4 (Boss Ultimate Sinematik): SEMBURAN MURKA — Kala Sang Pemangsa (20 s)
		e["ult_casts"] = int(e.get("ult_casts", 0)) + 1
		var idx := _pick_alive_party_idx()
		if idx >= 0:
			var pu: Dictionary = party_units[idx]
			_set_guide_dim(true, 0.22)
			_log("[color=#ff4058][b]PRABU DEWATA CENGKAR[/b] melepaskan pamungkas [b]SEMBURAN MURKA[/b]![/color]")

			var hidden_hud: Array[Control] = []
			for child in get_children():
				if child is Control and child.visible and child != stage and child != _pause_button and child != pause_ov:
					hidden_hud.append(child)
					child.hide()
			var hidden_markers: Array[CanvasItem] = []
			for unit in party_units + enemy_units:
				var m: CanvasItem = unit.get("marker") as CanvasItem
				if m != null:
					m.self_modulate.a = 0.0
					hidden_markers.append(m)
			if is_instance_valid(_arena_vignette) and _arena_vignette.get_parent() == stage:
				_arena_vignette.reparent(self, false)
				move_child(_arena_vignette, stage.get_index() + 1)

			var sem_script := _load_script_fast(PATH_SEMBURAN_MURKA)
			var cinema: Node = sem_script.new()
			cinema.name = "SemburanMurkaCinematic"
			add_child(cinema)
			var stats: Dictionary = party[idx]
			var mark_impact := func() -> Vector3i:
				var before := int(stats.hp)
				var guard := int(stats.shield)
				_apply_enemy_damage(idx, int(e.i_dmg), Color.WHITE, 0.0, false, false, true)
				return Vector3i(before - int(stats.hp), guard - int(stats.shield), int(stats.hp <= 0))
			var pose_boss := func(stance: String) -> void: _pose(eu, stance)
			await cinema.play(stage, pu, eu, am, vfx.get_soft_orb_tex(), _get_cutin_font(), Game.aksara_font, int(stats.shield), mark_impact, pose_boss)
			if is_instance_valid(cinema):
				cinema.queue_free()

			if is_instance_valid(_arena_vignette) and _arena_vignette.get_parent() == self:
				_arena_vignette.reparent(stage, false)
			for m in hidden_markers:
				if is_instance_valid(m):
					m.self_modulate.a = 1.0
			for ctrl in hidden_hud:
				if is_instance_valid(ctrl):
					ctrl.show()
			_refresh_hud()

	await _battle_timer(0.16, false).timeout
	_pose(eu, "idle")
	_cam_reset(0.30)
	_set_stage_dim(0.0, 0.28)
	_set_guide_dim(false, 0.26)
	var ret := create_tween().set_parallel(true)
	ret.tween_property(eu["root"], "position", eu["home"], 0.30).set_trans(Tween.TRANS_BACK)
	ret.tween_property(eu["visual"], "rotation", 0.0, 0.30)
	ret.tween_property(eu["visual"], "position", Vector2(0.0, hover_y), 0.30)
	ret.tween_property(eu["visual"], "scale", Vector2.ONE, 0.30)
	await ret.finished
	if not eu["dead"]:
		eu["idle"].play()
		if int(e.get("phase", 1)) == 1 and bool(e.get("flying", false)):
			var htw := create_tween().set_loops()
			htw.tween_property(eu["visual"], "position:y", DEWATA_FLY_Y - 4.5, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			htw.tween_property(eu["visual"], "position:y", DEWATA_FLY_Y + 4.5, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			eu["dewata_hover_tw"] = htw

# ---------------------------------------------------------------- Klimaks Tragedi: Dua Kesetiaan (Chapter 7 — TANPA BANNER LAMA)
func _play_tragic_clash() -> void:
	if over or has_node("Magabathanga"):
		return
	busy = true
	var pu: Dictionary = party_units[0]
	var eu: Dictionary = enemy_units[0]
	var aura: Timer = eu.get("p2_aura_timer")
	if is_instance_valid(aura):
		aura.stop()
		aura.queue_free()
		eu["p2_aura_timer"] = null
	for unit in [pu, eu]:
		_pose(unit, "idle")
		var idle: Tween = unit["idle"]
		if idle != null and idle.is_valid():
			idle.pause()
	if _am:
		_am.play_bgm("none", 0.6)
	_cam_reset(0.22)
	await _await_cam_settle()
	for child in get_children():
		if child is Control and child not in [stage, _stage_grade, _pause_button, pause_ov]:
			child.hide()
	var film: Control = _load_script_fast(PATH_MAGABATHANGA).new()
	add_child(film)
	film.play([pu, eu], _get_vfx().get_soft_orb_tex(), _get_cutin_font(), Game.aksara_font,
		_syl_glyphs(Aksara.parse("magabathanga")), _am)
	await film.finished
	over = true
	_pause_button.hide()
	party[0]["hp"] = 0
	enemies[0]["hp"] = 0
	_update_all_units()
	# Continue directly from the fallen leaf. The aftermath owns the farewell.
	Game.finish_battle(true)

# ---------------------------------------------------------------- Akhir pertempuran
func _end_battle(won: bool) -> void:
	if get_node_or_null("EndBattleOverlay") != null:
		return
	over = true
	for n in log_nodes:
		n.visible = false
	if _guide_ov != null and _guide_ov.visible:
		_guide_ov.close_guide(false)
	_update_all_units()
	if _am and won:
		_am.play_sfx("victory", 0.0)
	var ov := ColorRect.new()
	ov.name = "EndBattleOverlay"
	ov.color = Color(0.03, 0.018, 0.012, 0.0) if won else Color(0.0, 0.0, 0.0, 0.78)
	ov.size = Vector2(1280, 720)
	ov.z_index = 720
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)

	var vtex_path := BATTLE_UI_DIR + "popup_victory.png"
	if won and ResourceLoader.exists(vtex_path):
		var vtex: Texture2D = load(vtex_path)
		if vtex != null:
			_build_ornate_victory_popup(ov, vtex)
			return
	_build_fallback_end_popup(ov, won)

func _build_ornate_victory_popup(ov: ColorRect, vtex: Texture2D) -> void:
	var tex_sz := vtex.get_size()
	var pw := 840.0
	var ph := pw * (tex_sz.y / maxf(1.0, tex_sz.x))
	var base_pos := Vector2((1280.0 - pw) * 0.5, (720.0 - ph) * 0.5)

	var wrap := Control.new()
	wrap.size = Vector2(pw, ph)
	wrap.position = base_pos + Vector2(0.0, 16.0)
	wrap.pivot_offset = Vector2(pw * 0.5, ph * 0.5)
	wrap.scale = Vector2(0.88, 0.88)
	wrap.modulate.a = 0.0
	wrap.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.add_child(wrap)

	var sh := TextureRect.new()
	sh.texture = vtex
	sh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sh.stretch_mode = TextureRect.STRETCH_SCALE
	sh.position = Vector2(0.0, 10.0)
	sh.size = Vector2(pw, ph)
	sh.modulate = Color(0.0, 0.0, 0.0, 0.56)
	sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(sh)

	var card := TextureRect.new()
	card.texture = vtex
	card.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.stretch_mode = TextureRect.STRETCH_SCALE
	card.size = Vector2(pw, ph)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(card)

	var btn := Button.new()
	btn.name = "BtnContinueStory"
	btn.position = Vector2(pw * (248.0 / 1024.0), ph * (335.0 / 512.0))
	btn.size = Vector2(pw * (526.0 / 1024.0), ph * (86.0 / 512.0))
	btn.pivot_offset = btn.size * 0.5
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_ALL

	var sb_empty := StyleBoxEmpty.new()
	var pill_r := int(round(btn.size.y * 0.5))
	var sb_hover := StyleBoxFlat.new()
	sb_hover.bg_color = Color(1.0, 0.88, 0.42, 0.16)
	sb_hover.border_color = Color(1.0, 0.94, 0.58, 0.82)
	sb_hover.set_border_width_all(2)
	sb_hover.set_corner_radius_all(pill_r)

	var sb_press := StyleBoxFlat.new()
	sb_press.bg_color = Color(1.0, 0.80, 0.28, 0.28)
	sb_press.border_color = Color(1.0, 0.96, 0.68, 0.95)
	sb_press.set_border_width_all(2)
	sb_press.set_corner_radius_all(pill_r)

	btn.add_theme_stylebox_override("normal", sb_empty)
	btn.add_theme_stylebox_override("focus", sb_empty)
	btn.add_theme_stylebox_override("disabled", sb_empty)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb_press)

	btn.mouse_entered.connect(func() -> void:
		if btn.disabled:
			return
		var tw_h := create_tween()
		tw_h.tween_property(btn, "scale", Vector2(1.02, 1.02), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	btn.mouse_exited.connect(func() -> void:
		var tw_x := create_tween()
		tw_x.tween_property(btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	var action_done := [false]
	btn.pressed.connect(func() -> void:
		if action_done[0]:
			return
		action_done[0] = true
		btn.disabled = true
		if _am:
			_am.play_sfx("ui_click", 0.0)
		Game.finish_battle(true)
	)
	wrap.add_child(btn)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(ov, "color:a", 0.78, 0.26).set_trans(Tween.TRANS_SINE)
	tw.tween_property(wrap, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(wrap, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(wrap, "position", base_pos, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.finished.connect(func() -> void:
		if is_instance_valid(btn):
			btn.grab_focus()
	)

func _build_fallback_end_popup(ov: ColorRect, won: bool) -> void:
	var cc := CenterContainer.new()
	cc.size = Vector2(1280, 720)
	ov.add_child(cc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 18)
	cc.add_child(vb)
	var t := Label.new()
	t.text = "KEMENANGAN" if won else "GUGUR"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 60)
	t.add_theme_color_override("font_color", GOLD)
	vb.add_child(t)
	var s := Label.new()
	s.text = "Sabda aksaramu menggema. Tinta bertambah." if won else "Langkahmu terhenti sementara. Kumpulkan tenaga dan coba kembali."
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.add_theme_font_size_override("font_size", 20)
	vb.add_child(s)
	var b := Button.new()
	if Game.mode == "story":
		b.text = "LANJUTKAN KISAH" if won else "ULANGI PERTARUNGAN"
	else:
		b.text = "KEMBALI KE PETA"
	b.custom_minimum_size = Vector2(260, 48)
	UITheme.style_button(b, UITheme.COL_CRIMSON_DARK if won else UITheme.COL_PANEL, GOLD, 2)
	b.pressed.connect(Game.finish_battle.bind(won))
	UITheme.attach_button_fx(b, 1.04, 0.96, Color(1.14, 1.09, 1.02), true)
	var bc := CenterContainer.new()
	bc.add_child(b)
	vb.add_child(bc)

# ---------------------------------------------------------------- Panduan interaktif Bab 2
func _build_tutorial_coach() -> void:
	_tut_layer = Control.new()
	_tut_layer.name = "TutorialCoachLayer"
	_tut_layer.size = Vector2(1280, 720)
	_tut_layer.z_index = 560
	_tut_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tut_layer.hide()
	add_child(_tut_layer)

	_tut_mask = TutorialSpotlightMask.new()
	_tut_mask.size = _tut_layer.size
	_tut_mask.mouse_filter = Control.MOUSE_FILTER_STOP
	_tut_layer.add_child(_tut_mask)

	var tut_card_script: Script = load(PATH_TUTORIAL_CARD)
	_tut_card = tut_card_script.new() as Control
	_tut_card.name = "TutorialCard"
	_tut_layer.add_child(_tut_card)
	(_tut_card.get("next_button") as Button).pressed.connect(_on_tut_next)

	_tut_ptr = Label.new()
	_tut_ptr.size = Vector2(30, 30)
	_tut_ptr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tut_ptr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tut_ptr.add_theme_font_size_override("font_size", 21)
	_tut_ptr.add_theme_color_override("font_color", Color("#ffdb70"))
	_tut_ptr.add_theme_color_override("font_outline_color", Color("#38220a"))
	_tut_ptr.add_theme_constant_override("outline_size", 5)
	_tut_ptr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tut_layer.add_child(_tut_ptr)

func _on_tut_next() -> void:
	var nxt: Button = _tut_card.get("next_button") as Button if _tut_card != null else null
	if not tutorial or busy or over or nxt == null or not nxt.is_visible_in_tree():
		return
	_play_sfx("ui_click", 0.04)
	_tut_brief_turn = maxi(_tut_brief_turn, turn)
	_sync_tutorial_coach()

func _tut_free_reroll() -> bool:
	return tutorial and turn == 3 and not _tut_rerolled and Game.tinta <= 0

func _tut_tile_rect(syllable: String) -> Rect2:
	for i in mini(rack.size(), _rack_pool.size()):
		if rack[i] == syllable and not selected.has(i):
			var tile: Button = _rack_pool[i]["btn"]
			return tile.get_global_rect().grow(4.0)
	return rack_row.get_global_rect()

func _tut_suggestion_rect(word: String) -> Rect2:
	for slot in _suggest_pool:
		if slot["word"] == word:
			var button: Button = slot["btn"]
			return button.get_global_rect().grow(4.0)
	return Rect2()

func _tut_prefix_len(need: Array) -> int:
	if selected.size() > need.size():
		return -1
	for i in selected.size():
		if rack[selected[i]] != need[i]:
			return -1
	return selected.size()

func _sync_tutorial_coach() -> void:
	if _tut_layer == null:
		return
	_apply_tut_layout()
	if not _tut_layout_queued:
		_tut_layout_queued = true
		call_deferred("_settle_tut_layout")

func _settle_tut_layout() -> void:
	_tut_layout_queued = false
	_apply_tut_layout()

func _apply_tut_layout() -> void:
	if not is_inside_tree() or _tut_layer == null:
		return
	var active := tutorial and not busy and not over and turn <= 7 and phase == "Fase Sabda"
	_tut_layer.visible = active
	var show_banner := tutorial and not active and not busy and not over
	banner_plaque.visible = show_banner
	banner_title_lbl.visible = show_banner
	banner.visible = show_banner
	if not active:
		return

	match turn:
		1:
			if _tut_brief_turn < turn:
				_tut_brief("Kenali serangan & sabda dasar",
					"[b]Baca angka Serang[/b] pada kartu lawan untuk tahu damage giliran musuh.\n\nSusun 2 aksara ([b]Serang Dasar 1×[/b]) ke slot atas lalu tekan [b]Ucapkan[/b]. Klik kartu di slot atas untuk batal, atau buka [b]Panduan[/b] di kanan atas.",
					"Mulai Merapal →", enemy_units[0]["card_root"])
			else:
				_tut_word("rana", "Serang dasar 2 aksara ke musuh yang dibidik.")
		2:
			if _tut_brief_turn < turn and enemy_units.size() > 1 and enemies[1]["hp"] > 0:
				var foe: Dictionary = enemies[1]
				_tut_brief("Perisai tim & serangan beruntun",
					"[b]%d×%d[/b] berarti %d tusukan, masing-masing %d damage.\n\nSusun [b]Ca → Ra[/b] ([b]Lindung[/b]) untuk memasang perisai seluruh tim. Perisai bersifat [b]permanen hingga hancur[/b] dan memantulkan [b]%d DMG[/b] 1× tiap serangan musuh!" % [foe["i_hits"], foe["i_dmg"], foe["i_hits"], foe["i_dmg"], SHIELD_THORNS_DMG],
					"Pasang Perisai →", enemy_units[1]["card_root"])
			else:
				_tut_word("cara", "Pasang perisai tim (+%d, permanen hingga hancur, pantul %d)." % [_shield_amount(party[0], "cara"), SHIELD_THORNS_DMG])
		3:
			if _tut_rerolled:
				_tut_word("hana", "Memulihkan HP rekan terendah (+%d HP)." % _power(party[0], "hana"))
			else:
				var cost := "Gunakan Tinta latihan" if _tut_free_reroll() else "Pakai 1 Tinta"
				_tut_hint("Kocok Tinta untuk mendapat Ha",
					"%s di kanan bawah untuk mengacak rak buntu. Setelah Ha muncul, susun [b]Ha → Na[/b] ([b]Pulih[/b]) untuk menyembuhkan HP Aji." % cost,
					ink_btn.get_global_rect().grow(3.0), [], true)
		4:
			if enemies.size() > 1 and enemies[1]["hp"] > 0 and target != 1:
				var card: Control = enemy_units[1]["card_root"]
				var sprite: Control = enemy_units[1]["btn"]
				_tut_hint("Pindahkan bidikan",
					"Ketuk [b]Pengawal Istana[/b] atau kartunya. Panah ▼ berpindah ke sasaran serangan berikutnya.",
					card.get_global_rect().grow(4.0), [], true, [sprite.get_global_rect().grow(6.0)])
			elif _current_word() == "caraka":
				_tut_cast("caraka", "Serang sasaran dengan kombo 3 aksara (1,5×).")
			elif _hint_word_this_turn != "caraka":
				_tut_hint("Gunakan tombol Petunjuk",
					"Ketuk [b]Petunjuk[/b] untuk menyalakan kartu sabda terbaik. Hanya [b]1× gratis[/b], selebihnya memakai [b]1 Lontar[/b].",
					_hint_btn.get_global_rect().grow(4.0))
			else:
				_tut_word("caraka", "Serang sasaran dengan kombo 3 aksara (1,5×).", true)
		5, 6:
			if turn == 5 and _tut_brief_turn < turn:
				var p_kar := _power(party[0], "karana")
				var p_car := _shield_amount(party[0], "cara")
				var p_crk := _power(party[0], "caraka")
				_tut_brief("Taktik mandiri & semua kontrol",
					"Susun [b]KARANA[/b] (Pulih +%d), [b]CARA[/b] (Perisai +%d), atau [b]CARAKA[/b] (Serang %d) dari rak. Tombol [b]Petunjuk[/b] hanya [b]1× gratis[/b], selebihnya memakai [b]1 Lontar[/b].\n\nBertahan sampai [b]giliran 7[/b] — buka [b]Panduan[/b] kapan saja!" % [p_kar, p_car, p_crk],
					"Mulai Bertarung →", null, ["KARANA · Pulih +%d" % p_kar, "CARA · Perisai +%d" % p_car, "CARAKA · Serang %d" % p_crk])
			else:
				_tut_hint("Bertahan sampai giliran 7",
					"Susun sabda dari rak bawah (atau pakai [b]Petunjuk[/b]). Lihat angka [b]Serang[/b] musuh sebelum pulih, bertahan, atau menyerang.")
		7:
			var p_hc := _power(party[0], "hanacaraka")
			if _tut_brief_turn < turn:
				_tut_brief("Sabda Pusaka HANACARAKA",
					"[b]HANACARAKA[/b] (5 aksara) menghantam semua musuh ([b]%d DMG AOE[/b]).\n\nDi battle biasa dijamin muncul [b]min 1×[/b] dan [b]maks 2×[/b] per laga — kemunculan ke-2 [b]sangat langka[/b]!" % p_hc,
					"Lepaskan Pusaka →", null, ["%d DMG · Semua Musuh" % p_hc, "Min 1× · Maks 2× / Laga", "Ke-2 Sangat Langka"])
			else:
				_tut_word("hanacaraka", "Menghantam semua musuh sekaligus (%d DMG AOE)." % p_hc, false)

func _tut_brief(title: String, copy: String, action: String, enemy_card: Control, examples: Array[String] = []) -> void:
	if not _tut_card.visible:
		for n in log_nodes:
			n.visible = false
	_tut_mask.show()
	_tut_mask.shade_color.a = 0.72
	_tut_mask.focus_rect = Rect2()
	_tut_mask.extra_focus_rects.clear()
	_tut_mask.allow_rects = [_pause_button.get_global_rect()]
	if _guide_button != null:
		_tut_mask.allow_rects.append(_guide_button.get_global_rect())
	if _log_button != null:
		_tut_mask.allow_rects.append(_log_button.get_global_rect())
	_tut_mask.queue_redraw()
	_tut_ptr.hide()
	_tut_card.present_brief(turn, title, copy, action, enemy_card, examples)

func _tut_word(word: String, effect: String, allow_hint_btn := false) -> void:
	var need: Array = Aksara.parse(word)
	var prefix := _tut_prefix_len(need)
	if prefix == need.size():
		_tut_cast(word, effect)
		return
	var allowed: Array[Rect2] = [slot_row.get_global_rect(), clear_btn.get_global_rect()]
	var extra_focus: Array[Rect2] = []
	if allow_hint_btn and _hint_btn != null and _hint_btn.visible:
		extra_focus.append(_hint_btn.get_global_rect().grow(4.0))
	var sequence := PackedStringArray()
	for syllable in need:
		sequence.append(String(syllable).capitalize())
	var order := " → ".join(sequence)
	if prefix < 0:
		_tut_hint("Perbaiki urutan aksara",
			"Tekan [b]Hapus Slot[/b], lalu susun [b]%s[/b] untuk merapal %s." % [order, word.to_upper()],
			clear_btn.get_global_rect().grow(4.0), allowed)
		return
	var next := String(need[prefix])
	var copy := "Ketuk [b]%s[/b] untuk slot %d. Urutan %s adalah [b]%s[/b]." % [next.capitalize(), prefix + 1, word.to_upper(), order]
	if allow_hint_btn:
		copy = "Kartu [b]%s[/b] menyala! Susun kartunya, atau ketuk [b]Petunjuk · %s[/b] lagi untuk isi otomatis." % [order, word.capitalize()]
	_tut_hint("Pilih kartu %s" % next.capitalize(), copy, _tut_tile_rect(next), allowed, false, extra_focus)

func _tut_cast(word: String, effect: String) -> void:
	_tut_hint("%s siap dirapal" % word.to_upper(), "Tekan [b]Ucapkan[/b]. %s" % effect,
		cast_btn.get_global_rect().merge(cast_lbl.get_global_rect()).grow(4.0), [slot_row.get_global_rect(), clear_btn.get_global_rect()], true)

func _tut_hint(title: String, copy: String, focus := Rect2(), allowed: Array[Rect2] = [], point_right := false, extra_focus: Array[Rect2] = []) -> void:
	var spotlight := focus.has_area()
	_tut_card.present_hint(turn, title, copy, Vector2(308, 202))
	_tut_mask.visible = spotlight
	_tut_mask.allow_rects.assign(allowed)
	_tut_mask.allow_rects.append(_pause_button.get_global_rect())
	if _guide_button != null:
		_tut_mask.allow_rects.append(_guide_button.get_global_rect())
	if _log_button != null:
		_tut_mask.allow_rects.append(_log_button.get_global_rect())
	_tut_mask.focus_rect = focus
	_tut_mask.extra_focus_rects.assign(extra_focus)
	_tut_mask.shade_color.a = 0.50
	_tut_mask.queue_redraw()
	_tut_ptr.visible = spotlight
	if point_right:
		_tut_ptr.text = "▶"
		_tut_ptr.position = Vector2(focus.position.x - 35.0, focus.get_center().y - 15.0)
	else:
		_tut_ptr.text = "▼"
		var ptr_offset := 25.0 if focus.position.y >= 530.0 else 32.0
		_tut_ptr.position = Vector2(focus.get_center().x - 15.0, maxf(4.0, focus.position.y - ptr_offset))

