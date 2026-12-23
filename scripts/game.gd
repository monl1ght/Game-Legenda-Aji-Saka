extends Node
## Autoload "Game" (GameManager): pengelola satu alur cerita terpadu Legenda Aji Saka
## di mana Peta Perjalanan Nusantara menjadi hub utama untuk setiap babak cerita.

const Aksara = preload("res://scripts/aksara.gd")
const UITheme = preload("res://scripts/ui/ui_theme.gd")
const StoryFlow = preload("res://scripts/data/story_flow.gd")
const CUSTOM_CURSOR_PATH := "res://assets/ui/cursor_nusantara.png"
const CUSTOM_CURSOR_HOTSPOT := Vector2(1, 1)
const CUSTOM_CURSOR_SHAPES := [
	Input.CURSOR_ARROW,
	Input.CURSOR_POINTING_HAND,
	Input.CURSOR_IBEAM,
	Input.CURSOR_CROSS,
	Input.CURSOR_WAIT,
	Input.CURSOR_BUSY,
	Input.CURSOR_DRAG,
	Input.CURSOR_CAN_DROP,
	Input.CURSOR_FORBIDDEN,
	Input.CURSOR_MOVE,
	Input.CURSOR_HELP,
]

var serif: Font
var aksara_font: Font
var _cached_theme: Theme = null

# ---- Status Kampanye Terpadu (Satu Alur Cerita Utama)
var mode := "story"
var current_step_id := "map"
var current_chapter_id := "ch1"
var current_chapter_title := "CHAPTER 1 — DESA NYAI SENGKERAN"
var current_location_name := "Rumah Nyai Sengkeran — Medang Kamulan"
var unlocked_chapters: Array[String] = ["ch1"]
var story_flags := {}
var pending_dialogue_path := ""
var pending_area_id := ""
var pending_cutscene_id := ""
var pending_video_path := ""
var pending_video_duration := 57.0
var pending_video_skip_label := "LEWATI PROLOG"
var pending_battle_bg := "istana_cengkar"
var pending_battle_bgm := "battle"

# ---- Status Peta Perjalanan Cerita Utama (8 Titik Kanonik)
var unlocked := {"n1_desa": true}
var cleared := {}
var studied := {}
var current_node := "n1_desa"
var tinta := 3
var lontar := 0
var free_hints := 1
var tahap := 1
var new_letters: Array = []
var last_completed_node := ""
var pending_node := ""
var pending_battle := ""
var last_result := ""
var in_battle := false
var discovered_secrets: Dictionary = {}

var PARTY := [
	{"name": "Aji Saka", "title": "Sang Pembawa Aksara", "hp": 150,
	 "aff": {"serang": 1.0, "lindung": 1.0, "pulih": 1.0}},
	{"name": "Sembada", "title": "Abdi Setia", "hp": 150,
	 "aff": {"serang": 1.0, "lindung": 1.0, "pulih": 1.0}},
]

var ENCOUNTERS := {
	"gerbang_istana": {
		"title": "Gerbang Istana Medang Kamulan",
		"tutorial": true,
		"party_names": ["Aji Saka"],
		"bg_id": "gerbang_istana",
		"bgm": "battle",
		"enemies": [
			{"name": "Pengawal Gerbang", "hp": 68, "hits": 1, "dmg": 8, "sprite": "res://assets/enemies/pengawal.png"},
			{"name": "Pengawal Istana", "hp": 140, "hits": 1, "dmg": 8, "sprite": "res://assets/enemies/pengawal.png"},
		],
	},
	"pengawal_elit": {
		"title": "Pengawal Elit Singgasana",
		"party_names": ["Aji Saka"],
		"bg_id": "istana_cengkar",
		"bgm": "battle_elite",
		"enemies": [
			{"name": "Pengawal Elit", "hp": 150, "hits": 1, "dmg": 17, "elite_guard": true, "sprite": "res://assets/enemies/pengawal_elit/idle.png"},
		],
	},
	"dewata_cengkar": {
		"title": "Konfrontasi Prabu Dewata Cengkar",
		"party_names": ["Aji Saka"],
		"bg_id": "istana_cengkar",
		"bgm": "boss_cengkar",
		"enemies": [
			{"name": "Prabu Dewata Cengkar", "hp": 180, "phase2_hp": 250, "hits": 2, "dmg": 8, "boss": true, "dewata_boss": true, "sprite": "res://assets/dewata/s4.png"},
		],
	},
	"penyamun_pesisir": {
		"title": "Hadangan Penyamun — Pulau Persinggahan",
		"party_names": ["Sembada"],
		"bg_id": "pulau_persinggahan",
		"bgm": "battle_penyamun",
		"enemies": [
			{"name": "Penyamun Pengintai", "hp": 90, "hits": 2, "dmg": 6, "bandit_role": "scout", "sprite": "res://assets/enemies/penyamun_pengintai/idle.png"},
			{"name": "Pimpinan Penyamun", "hp": 220, "phase2_hp": 260, "hits": 2, "dmg": 8, "boss": true, "bandit_role": "leader", "sprite": "res://assets/enemies/penyamun_pimpinan/idle.png"},
			{"name": "Penyamun Perompak", "hp": 105, "hits": 1, "dmg": 14, "bandit_role": "bruiser", "sprite": "res://assets/enemies/penyamun_perompak/idle.png"},
		],
	},
	"dua_kesetiaan": {
		"title": "Dua Kesetiaan — Pulau Majeti",
		"party_names": ["Sembada"],
		"bg_id": "majeti_duel",
		"bgm": "tragic_duel",
		"tragic_duel": true,
		"enemies": [
			{"name": "Dora", "hp": 300, "phase2_hp": 380, "hits": 2, "dmg": 6, "boss": true, "dora_duel": true},
		],
	},
}

# 8 Titik Cerita Utama pada Peta Nusantara
const NODE_ORDER := [
	"n1_desa", "n2_gerbang", "n3_istana_cengkar",
	"n4_istana_ajisaka", "n5_penyamun",
	"n5_majeti_reuni", "n6_dua_kesetiaan", "n7_hanacaraka"
]

var NODES := {
	"n1_desa": {
		"pos": Vector2(664, 468),
		"code": "1",
		"short_title": "Desa Nyai Sengkeran",
		"type": "story",
		"chapter": "CHAPTER 1 — DESA NYAI SENGKERAN",
		"title": "RUMAH NYAI SENGKERAN",
		"text": "Aji Saka dan Sembada tiba di Desa Medang Kamulan yang diliputi ketakutan. Temui Nyai Sengkeran dan dengarkan laporan gelisah Patih Kamulan.",
		"win": "Aji Saka bertekad menghadap Prabu Dewata Cengkar seorang diri. Jalan menuju Gerbang Istana kini terbuka.",
		"start_step": "ch1_intro",
		"next": ["n2_gerbang"],
	},
	"n2_gerbang": {
		"pos": Vector2(848, 396),
		"code": "2",
		"short_title": "Gerbang Istana",
		"type": "battle",
		"chapter": "CHAPTER 2 — GERBANG ISTANA",
		"title": "GERBANG ISTANA",
		"text": "Para pengawal Prabu Dewata Cengkar menghadang di depan gerbang gelap. Ucapkan sabda aksara pertamamu (Ha Na Ca Ra Ka) untuk menembus masuk!",
		"win": "Pengawal istana berhasil dilumpuhkan. Barisan aksara kedua (Da Ta Sa Wa La) menyala menjelang singgasana raja lalim.",
		"start_step": "ch2_gate_intro",
		"unlock": 2,
		"next": ["n3_istana_cengkar"],
	},
	"n3_istana_cengkar": {
		"pos": Vector2(988, 434),
		"code": "3",
		"short_title": "Singgasana Cengkar",
		"type": "boss",
		"chapter": "CHAPTER 3 — SINGGASANA CENGKAR",
		"title": "SINGGASANA DEWATA CENGKAR",
		"text": "Prabu Dewata Cengkar menanti dengan tatapan serakah. Ajukan syarat tanah seluas kain ikat kepala dan akhiri terornya hingga Tebing Laut Selatan!",
		"win": "Prabu Dewata Cengkar jatuh ke Laut Selatan dan berubah menjadi buaya putih. Rakyat Medang Kamulan mengangkat Aji Saka sebagai raja! Barisan aksara ketiga (Pa Dha Ja Ya Nya) kini terbuka.",
		"start_step": "ch1_throne_dialogue",
		"unlock": 3,
		"next": ["n4_istana_ajisaka"],
	},
	"n4_istana_ajisaka": {
		"pos": Vector2(988, 256),
		"code": "4",
		"short_title": "Istana Aji Saka",
		"type": "story",
		"chapter": "CHAPTER 4 — ISTANA AJI SAKA",
		"title": "ISTANA RAJA AJI SAKA",
		"text": "Medang Kamulan kembali makmur dan damai. Di dalam pendopo keraton, Aji Saka teringat pada Dora serta keris pusaka yang ia titipkan di Pulau Majeti.",
		"win": "Aji Saka mengutus Sembada berlayar menyeberangi lautan menuju Pulau Majeti. Jalur pelayaran ke seberang pulau kini terbuka!",
		"start_step": "ch2_order_sembada",
		"unlock": 3,
		"next": ["n5_penyamun"],
	},
	"n5_penyamun": {
		"pos": Vector2(392, 512),
		"code": "5",
		"short_title": "Hadangan Penyamun",
		"type": "battle",
		"chapter": "CHAPTER 5 — HADANGAN PENYAMUN",
		"title": "PULAU PERSINGGAHAN — PENYAMUN",
		"text": "Dalam pelayaran mengemban titah Raja Aji Saka menuju Pulau Majeti untuk mengambil keris pusaka, Sembada singgah mencari air di sebuah pulau dan dihadang tiga penyamun pesisir.",
		"win": "Kawanan penyamun berhasil dipukul mundur. Jalur menuju Pesisir Pulau Majeti aman kembali — Sembada melanjutkan pelayaran menemui Dora!",
		"start_step": "ch5_ambush_intro",
		"unlock": 3,
		"next": ["n5_majeti_reuni"],
	},
	"n5_majeti_reuni": {
		"pos": Vector2(280, 412),
		"code": "6",
		"short_title": "Pesisir Majeti",
		"type": "story",
		"chapter": "CHAPTER 6 — PESISIR PULAU MAJETI",
		"title": "PESISIR PULAU MAJETI",
		"text": "Sembada berlabuh di Pulau Majeti untuk menemui sahabat lamanya, Dora, dan menyampaikan titah Raja Aji Saka agar menyerahkan keris pusaka.",
		"win": "Dora bersikukuh memegang sumpah awal bahwa hanya Aji Saka sendiri yang boleh mengambil keris itu. Ketegangan dua kesetiaan tak terelakkan. Barisan aksara keempat (Ma Ga Ba Tha Nga) kini terbuka.",
		"start_step": "ch2_reunion_dora",
		"unlock": 4,
		"next": ["n6_dua_kesetiaan"],
	},
	"n6_dua_kesetiaan": {
		"pos": Vector2(174, 314),
		"code": "7",
		"short_title": "Beringin Senja",
		"type": "boss",
		"chapter": "CHAPTER 7 — DUA KESETIAAN",
		"title": "BAWAH BERINGIN SENJA",
		"text": "Sembada dan Dora berdiri berhadapan di senja Pulau Majeti. Keduanya sama-sama sakti, sama-sama merasa benar, dan terikat sumpah kepada Aji Saka.",
		"win": "Senja berlalu di Majeti. Perahu Sembada masih tertambat di pantai.",
		"start_step": "ch3_conflict_dialogue",
		"unlock": 4,
		"next": ["n7_hanacaraka"],
	},
	"n7_hanacaraka": {
		"pos": Vector2(790, 232),
		"code": "8",
		"short_title": "Batu Hanacaraka",
		"type": "story",
		"chapter": "CHAPTER 8 — HANACARAKA",
		"title": "HANACARAKA",
		"text": "Sembada tak kunjung kembali. Aji Saka berlayar ke Majeti untuk mencari kedua sahabatnya.",
		"win": "",
		"start_step": "epilog_grief",
		"unlock": 4,
		"next": [],
	},
}

func _ready() -> void:
	var s := SystemFont.new()
	s.font_names = PackedStringArray(["Noto Serif", "Georgia", "Cambria", "Times New Roman", "serif"])
	serif = s
	var a := SystemFont.new()
	a.font_names = PackedStringArray(["Javanese Text", "Noto Sans Javanese", "Noto Serif Javanese", "Tuladha Jejeg"])
	aksara_font = a
	var bundled := "res://assets/fonts/NotoSansJavanese-Regular.ttf"
	if ResourceLoader.exists(bundled):
		aksara_font = load(bundled)
	_apply_custom_cursor()

func _apply_custom_cursor() -> void:
	if not ResourceLoader.exists(CUSTOM_CURSOR_PATH):
		return
	var tex := load(CUSTOM_CURSOR_PATH) as Texture2D
	if tex == null:
		return
	for shape: Input.CursorShape in CUSTOM_CURSOR_SHAPES:
		Input.set_custom_mouse_cursor(tex, shape, CUSTOM_CURSOR_HOTSPOT)

func _exit_tree() -> void:
	for shape: Input.CursorShape in CUSTOM_CURSOR_SHAPES:
		Input.set_custom_mouse_cursor(null, shape)

func make_theme() -> Theme:
	if _cached_theme != null:
		return _cached_theme
	var t := Theme.new()
	t.default_font = serif
	t.default_font_size = 18
	t.set_color("font_color", "Button", UITheme.COL_IVORY)
	t.set_color("font_hover_color", "Button", UITheme.COL_GOLD_BRIGHT)
	t.set_color("font_pressed_color", "Button", UITheme.COL_GOLD_BRIGHT)
	t.set_color("font_disabled_color", "Button", Color(0.5, 0.45, 0.35))
	t.set_color("font_color", "Label", UITheme.COL_IVORY)
	_cached_theme = t
	return t

func known() -> Array:
	return Aksara.syllables_upto(tahap)

func discover_secret(w: String) -> bool:
	if not Aksara.is_secret(w) or discovered_secrets.has(w):
		return false
	discovered_secrets[w] = true
	lontar += 1
	return true

func word_visible_in_kitab(w: String) -> bool:
	if w == "datasawala":
		return Aksara.word_ok(w, known()) and (cleared.has("n4_istana_ajisaka") or unlocked.has("n5_penyamun") or current_node in ["n5_penyamun", "n5_majeti_reuni", "n6_dua_kesetiaan", "n7_hanacaraka"])
	if w == "magabathanga":
		return cleared.has("n6_dua_kesetiaan")
	if Aksara.is_core(w):
		return Aksara.word_ok(w, known())
	return discovered_secrets.has(w)

func unlock_tahap(target_tahap: int) -> Array:
	var newl: Array = []
	if target_tahap > tahap:
		var before: Array = known()
		for s in Aksara.syllables_upto(target_tahap):
			if not before.has(s):
				newl.append(s)
		tahap = clampi(target_tahap, 1, 4)
	return newl

func has_node_id(id: String) -> bool:
	return NODES.has(id)

func get_node_def(id: String) -> Dictionary:
	return NODES.get(id, {})

func get_all_map_node_ids() -> Array:
	return NODE_ORDER.duplicate()

func complete_node(id: String) -> Array:
	var def := get_node_def(id)
	if def.is_empty():
		return []
	cleared[id] = true
	for n in def.get("next", []):
		unlocked[n] = true
	var up: int = int(def.get("unlock", 0))
	return unlock_tahap(up)

func set_story_route(flag: String) -> void:
	if not flag.is_empty():
		story_flags[flag] = true

func get_node_text(id: String) -> String:
	return String(get_node_def(id).get("text", ""))

func get_node_win_text(id: String) -> String:
	return String(get_node_def(id).get("win", ""))

func get_encounter_party_names(enc: Dictionary) -> Array:
	return enc.get("party_names", [])

func get_next_open_node() -> String:
	for id in NODE_ORDER:
		if unlocked.has(id) and not cleared.has(id):
			return id
	return "n7_hanacaraka" if unlocked.has("n7_hanacaraka") else "n1_desa"

func get_active_chapter_heading() -> String:
	var nxt := get_next_open_node()
	var def := get_node_def(nxt)
	if not def.is_empty():
		return String(def.get("chapter", current_chapter_title))
	return current_chapter_title

# ---------------------------------------------------------------- Alur Cerita Terpadu
func start_new_campaign() -> void:
	reset()
	mode = "story"
	current_step_id = "map"
	current_node = "n1_desa"
	current_chapter_title = NODES["n1_desa"]["chapter"]
	current_location_name = NODES["n1_desa"]["title"]
	save_progress()
	# Mulai kampanye baru dengan Video Prolog Sinematis Aji Saka -> lalu masuk Peta Nusantara (Babak I)
	run_story_step("prolog_video", false)

func start_chapter_from_select(node_id: String, step_id: String, initial_tahap: int) -> void:
	reset()
	mode = "story"
	tahap = clampi(initial_tahap, 1, 4)
	if not node_id.is_empty() and NODES.has(node_id):
		# Buka seluruh node hingga bab yang dipilih agar peta konsisten bila pemain kembali ke peta
		for nid in NODE_ORDER:
			unlocked[nid] = true
			if nid == node_id:
				current_node = nid
				break
			cleared[nid] = true
		current_chapter_title = NODES[node_id]["chapter"]
		current_location_name = NODES[node_id]["title"]
	free_hints = 0 if cleared.has("n2_gerbang") else 1
	run_story_step(step_id, true)

func start_map_node(node_id: String) -> void:
	var def := get_node_def(node_id)
	if def.is_empty():
		return
	current_node = node_id
	pending_node = node_id
	current_chapter_title = String(def.get("chapter", current_chapter_title))
	current_location_name = String(def.get("title", current_location_name))
	var start_step := String(def.get("start_step", ""))
	if not start_step.is_empty():
		run_story_step(start_step, true)

func continue_saved_story() -> bool:
	var sm := get_node_or_null("/root/SaveManager")
	if sm == null:
		return false
	var d: Dictionary = sm.load_save_dict()
	if d.is_empty():
		return false
	from_save_dict(d)
	mode = "story"
	if current_step_id == "map" or not StoryFlow.STEPS.has(current_step_id):
		open_story_map(false)
	else:
		run_story_step(current_step_id, false)
	return true

func open_story_map(show_card: bool = false, ct: String = "", cs: String = "") -> void:
	mode = "story"
	current_step_id = "map"
	current_chapter_title = get_active_chapter_heading()
	var nxt := get_next_open_node()
	var nxt_def := get_node_def(nxt)
	if not nxt_def.is_empty():
		current_location_name = String(nxt_def.get("title", current_location_name))
	save_progress()
	var scm := get_node_or_null("/root/SceneManager")
	if scm:
		scm.transition_to("res://scenes/map.tscn", ct if show_card else "", cs if show_card else "", true)
	else:
		get_tree().change_scene_to_file("res://scenes/map.tscn")

func run_story_step(step_id: String, show_card: bool = true, instant_fade: bool = false) -> void:
	var step: Dictionary = StoryFlow.get_step(step_id)
	if step.is_empty():
		open_story_map(false)
		return
	mode = "story"
	current_step_id = step_id
	current_chapter_id = String(step.get("chapter_id", current_chapter_id))
	current_chapter_title = String(step.get("chapter_title", current_chapter_title))
	current_location_name = String(step.get("location_name", current_location_name))
	if not unlocked_chapters.has(current_chapter_id):
		unlocked_chapters.append(current_chapter_id)
	var up: int = int(step.get("unlock_tahap", 0))
	if up > tahap:
		unlock_tahap(up)
	var step_type := String(step.get("type", ""))
	if step_type != "credits" and step_type != "video":
		save_progress()

	var ct := String(step.get("card_title", "")) if show_card else ""
	var cs := String(step.get("card_sub", "")) if show_card else ""
	var scm := get_node_or_null("/root/SceneManager")
	if scm != null and bool(scm.get("_busy")):
		while is_instance_valid(scm) and bool(scm.get("_busy")):
			await get_tree().process_frame

	match step_type:
		"video":
			pending_video_path = String(step.get("video_path", "res://assets/videos/prolog_ajisaka.ogv"))
			pending_video_duration = float(step.get("video_duration", 57.0))
			pending_video_skip_label = String(step.get("skip_label", "LEWATI PROLOG"))
			if scm:
				scm.transition_to("res://scenes/dialogue/video_cutscene.tscn", ct, cs, false, instant_fade)
			else:
				get_tree().change_scene_to_file("res://scenes/dialogue/video_cutscene.tscn")
		"dialogue":
			pending_dialogue_path = String(step.get("dialogue_path", ""))
			if scm:
				scm.transition_to("res://scenes/dialogue/dialogue_scene.tscn", ct, cs, true, instant_fade)
			else:
				get_tree().change_scene_to_file("res://scenes/dialogue/dialogue_scene.tscn")
		"battle":
			pending_battle = String(step.get("battle_id", "gerbang_istana"))
			pending_battle_bg = String(step.get("bg_id", "istana_cengkar"))
			pending_battle_bgm = String(step.get("bgm", "battle"))
			if scm:
				scm.transition_to("res://scenes/battle.tscn", ct, cs, true, instant_fade)
			else:
				get_tree().change_scene_to_file("res://scenes/battle.tscn")
		"cutscene":
			pending_cutscene_id = String(step.get("cutscene_id", ""))
			if scm:
				scm.transition_to("res://scenes/dialogue/special_cutscene.tscn", ct, cs, true, instant_fade)
			else:
				get_tree().change_scene_to_file("res://scenes/dialogue/special_cutscene.tscn")
		"credits":
			# Simpan state ke Peta agar tekan "LANJUTKAN" pasca-kredit tidak mengulang cutscene epilog
			current_step_id = "map"
			current_chapter_title = get_active_chapter_heading()
			save_progress()
			if scm:
				scm.transition_to("res://scenes/menus/credits.tscn", "", "", false, instant_fade)
			else:
				get_tree().change_scene_to_file("res://scenes/menus/credits.tscn")

func advance_story(instant_fade: bool = false) -> void:
	var step: Dictionary = StoryFlow.get_step(current_step_id)
	var mark_node := String(step.get("marks_node_cleared", ""))
	if not mark_node.is_empty():
		complete_node(mark_node)
		current_node = mark_node
		save_progress()
	var done_node := String(step.get("completes_node", ""))
	if not done_node.is_empty():
		var was_cleared := cleared.has(done_node)
		new_letters = complete_node(done_node)
		if not was_cleared:
			tinta += 1
		current_node = done_node
		last_completed_node = done_node
		last_result = "node_complete"
		open_story_map(false)
		return
	if bool(step.get("return_to_map", false)):
		var act := String(step.get("after_card_title", ""))
		var acs := String(step.get("after_card_sub", ""))
		open_story_map(not act.is_empty(), act, acs)
		return
	var nxt: String = String(step.get("next", ""))
	if nxt.is_empty():
		go_to_main_menu()
	else:
		run_story_step(nxt, true, instant_fade)

func finish_battle(won: bool) -> void:
	last_result = "win" if won else "lose"
	if won:
		tinta += 1
		advance_story()
	else:
		# Pastikan pemain yang mencoba ulang setelah kalah tidak terkunci di 0 Tinta
		tinta = maxi(tinta, 2)
		run_story_step(current_step_id, false)

func restart_current_step() -> void:
	if get_tree() != null:
		get_tree().paused = false
	if current_step_id != "map" and StoryFlow.STEPS.has(current_step_id):
		run_story_step(current_step_id, false)
	elif in_battle or not pending_battle.is_empty():
		var scm := get_node_or_null("/root/SceneManager")
		if scm:
			scm.transition_to("res://scenes/battle.tscn", "", "", true)
		else:
			get_tree().change_scene_to_file("res://scenes/battle.tscn")
	else:
		open_story_map(false)

func go_to_main_menu() -> void:
	var scm := get_node_or_null("/root/SceneManager")
	if scm:
		scm.transition_to("res://scenes/menus/main_menu.tscn", "", "", false)
	else:
		get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")

# ---------------------------------------------------------------- Save / Load
func save_progress() -> bool:
	var sm := get_node_or_null("/root/SaveManager")
	if sm == null:
		return false
	return sm.save_game(to_save_dict())

func to_save_dict() -> Dictionary:
	var qm := get_node_or_null("/root/QuestManager")
	return {
		"current_step_id": current_step_id,
		"chapter_id": current_chapter_id,
		"chapter_title": current_chapter_title,
		"location_name": current_location_name,
		"unlocked_chapters": unlocked_chapters.duplicate(),
		"story_flags": story_flags.duplicate(true),
		"tahap": tahap,
		"tinta": tinta,
		"lontar": lontar,
		"free_hints": free_hints,
		"quest": qm.to_dict() if qm else {},
		"map_unlocked": unlocked.duplicate(true),
		"map_cleared": cleared.duplicate(true),
		"map_studied": studied.duplicate(true),
		"map_current_node": current_node,
		"discovered_secrets": discovered_secrets.duplicate(true),
	}

func from_save_dict(d: Dictionary) -> void:
	current_step_id = String(d.get("current_step_id", "map"))
	if current_step_id in ["ch4_depart_together", "happy_ending_majeti", "happy_ending_epilog"]:
		current_step_id = "map"
	current_chapter_id = String(d.get("chapter_id", "ch1"))
	if current_chapter_id == "happy_ending":
		current_chapter_id = "ch2"
	current_chapter_title = String(d.get("chapter_title", "CHAPTER 1 — DESA NYAI SENGKERAN"))
	current_location_name = String(d.get("location_name", "Rumah Nyai Sengkeran"))
	unlocked_chapters.clear()
	for c in d.get("unlocked_chapters", ["ch1"]):
		var cs := String(c)
		if cs != "happy_ending" and not unlocked_chapters.has(cs):
			unlocked_chapters.append(cs)
	if unlocked_chapters.is_empty():
		unlocked_chapters.append("ch1")
	story_flags = d.get("story_flags", {}).duplicate(true)
	story_flags.erase("route_happy")
	story_flags.erase("route_true")
	tahap = clampi(int(d.get("tahap", 1)), 1, 4)
	tinta = int(d.get("tinta", 3))
	lontar = int(d.get("lontar", 0))
	if d.has("map_unlocked") and d["map_unlocked"] is Dictionary:
		# Validasi kompatibilitas jika ada save lama sebelum penyatuan node n1_desa..n7_hanacaraka
		var mu: Dictionary = d["map_unlocked"]
		if mu.has("n1_desa"):
			unlocked = mu.duplicate(true)
		else:
			unlocked = {"n1_desa": true}
	unlocked.erase("n6b_majeti_happy")
	if d.has("map_cleared") and d["map_cleared"] is Dictionary:
		cleared = d["map_cleared"].duplicate(true)
	cleared.erase("n6b_majeti_happy")
	if (cleared.has("n4_istana_ajisaka") or unlocked.has("n5_majeti_reuni")) and not unlocked.has("n5_penyamun"):
		unlocked["n5_penyamun"] = true
	if cleared.has("n5_penyamun") and not unlocked.has("n5_majeti_reuni"):
		unlocked["n5_majeti_reuni"] = true
	if d.has("map_studied") and d["map_studied"] is Dictionary:
		studied = d["map_studied"].duplicate(true)
	studied.erase("n6b_majeti_happy")
	discovered_secrets = {}
	if d.has("discovered_secrets") and d["discovered_secrets"] is Dictionary:
		discovered_secrets = d["discovered_secrets"].duplicate(true)
	free_hints = clampi(int(d.get("free_hints", 0 if cleared.has("n2_gerbang") else 1)), 0, 1)
	var saved_node := String(d.get("map_current_node", "n1_desa"))
	if saved_node == "n6b_majeti_happy":
		current_node = "n5_majeti_reuni" if unlocked.has("n5_majeti_reuni") else ("n5_penyamun" if unlocked.has("n5_penyamun") else "n1_desa")
	else:
		current_node = saved_node if has_node_id(saved_node) else "n1_desa"
	if current_step_id == "map":
		current_chapter_title = get_active_chapter_heading()
	var qm := get_node_or_null("/root/QuestManager")
	if qm and d.has("quest") and d["quest"] is Dictionary:
		qm.from_dict(d["quest"])

func reset() -> void:
	unlocked = {"n1_desa": true}
	cleared = {}
	studied = {}
	current_node = "n1_desa"
	current_step_id = "map"
	tinta = 3
	lontar = 0
	free_hints = 1
	tahap = 1
	new_letters = []
	last_completed_node = ""
	story_flags = {}
	pending_node = ""
	pending_battle = ""
	last_result = ""
	in_battle = false
	discovered_secrets = {}
	var qm := get_node_or_null("/root/QuestManager")
	if qm:
		qm.clear()
