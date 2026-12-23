extends RefCounted
## Pusat data karakter lintas sistem (dialog, eksplorasi, pertempuran).

const DATA := {
	"aji_saka": {
		"id": "aji_saka",
		"name": "Aji Saka",
		"title": "Sang Pembawa Aksara",
		"color": Color(0.86, 0.72, 0.36),
		"default_side": "left",
		"portraits": {
			"talk0": "res://assets/aji/talk0.png",
			"talk1": "res://assets/aji/talk1.png",
			"angry0": "res://assets/aji/talk0.png",
			"angry1": "res://assets/aji/talk1.png",
		},
		"battle_dir": "res://assets/aji/",
		"battle_style": "aji",
		"stats": {"hp": 150, "aff": {"serang": 1.0, "lindung": 1.0, "pulih": 1.0}},
	},
	"dora": {
		"id": "dora",
		"name": "Dora",
		"title": "Penjaga Pusaka Pulau Majeti",
		"color": Color(0.84, 0.56, 0.28),
		"default_side": "right",
		"portraits": {
			"talk0": "res://assets/dora/talk0.png",
			"talk1": "res://assets/dora/talk1.png",
			"angry0": "res://assets/dora/angry0.png",
			"angry1": "res://assets/dora/angry1.png",
		},
		"battle_dir": "res://assets/dora/",
		"battle_style": "dora",
	},
	"sembada": {
		"id": "sembada",
		"name": "Sembada",
		"title": "Abdi Setia Medang Kamulan",
		"color": Color(0.76, 0.36, 0.34),
		"default_side": "right",
		"portraits": {
			"talk0": "res://assets/sembada/talk0.png",
			"talk1": "res://assets/sembada/talk1.png",
			"angry0": "res://assets/sembada/angry0.png",
			"angry1": "res://assets/sembada/angry1.png",
		},
		"battle_dir": "res://assets/sembada/",
		"battle_style": "sembada",
		"stats": {"hp": 150, "aff": {"serang": 1.0, "lindung": 1.0, "pulih": 1.0}},
	},
	"dewata_cengkar": {
		"id": "dewata_cengkar",
		"name": "Prabu Dewata Cengkar",
		"title": "Raja Lalim Medang Kamulan",
		"color": Color(0.82, 0.22, 0.2),
		"default_side": "right",
		"portraits": {
			"talk0": "res://assets/portraits/dewata_cengkar.png",
			"talk1": "res://assets/portraits/dewata_cengkar_talk1.png",
			"angry0": "res://assets/portraits/dewata_cengkar.png",
			"angry1": "res://assets/portraits/dewata_cengkar_talk1.png",
		},
		"battle_dir": "res://assets/dewata/",
		"battle_sprite": "res://assets/dewata/s4.png",
		"battle_style": "dewata_boss",
	},
	"nyai_sengkeran": {
		"id": "nyai_sengkeran",
		"name": "Nyai Sengkeran",
		"title": "Warga Desa Medang Kamulan",
		"color": Color(0.82, 0.72, 0.56),
		"default_side": "right",
		"portraits": {
			"talk0": "res://assets/portraits/nyai_sengkeran.png",
			"talk1": "res://assets/portraits/nyai_sengkeran_talk1.png",
		},
	},
	"patih_kamulan": {
		"id": "patih_kamulan",
		"name": "Patih Kamulan",
		"title": "Patih Kerajaan Medang Kamulan",
		"color": Color(0.74, 0.62, 0.4),
		"default_side": "right",
		"portraits": {
			"talk0": "res://assets/portraits/patih_kamulan.png",
			"talk1": "res://assets/portraits/patih_kamulan_talk1.png",
			"angry0": "res://assets/portraits/patih_kamulan.png",
			"angry1": "res://assets/portraits/patih_kamulan_talk1.png",
		},
	},
	"pengawal_istana": {
		"id": "pengawal_istana",
		"name": "Pengawal Istana",
		"title": "Penjaga Gerbang Medang Kamulan",
		"color": Color(0.78, 0.34, 0.28),
		"default_side": "right",
		"portraits": {
			"talk0": "res://assets/portraits/pengawal_istana.png",
			"talk1": "res://assets/portraits/pengawal_istana_talk1.png",
			"angry0": "res://assets/portraits/pengawal_istana.png",
			"angry1": "res://assets/portraits/pengawal_istana_talk1.png",
		},
	},
	"pengawal_elit": {
		"id": "pengawal_elit",
		"name": "Pengawal Elit",
		"title": "Pengawal Ruang Singgasana",
		"color": Color(0.86, 0.68, 0.34),
		"portraits": {
			"talk0": "res://assets/portraits/pengawal_elit.png",
			"talk1": "res://assets/portraits/pengawal_elit_talk1.png",
			"angry0": "res://assets/portraits/pengawal_elit.png",
			"angry1": "res://assets/portraits/pengawal_elit_talk1.png",
		},
	},
	"penyamun": {
		"id": "penyamun",
		"name": "Penyamun",
		"title": "Penyamun Pesisir",
		"color": Color(0.72, 0.43, 0.36),
		"default_side": "right",
		"portraits": {
			"talk0": "res://assets/portraits/penyamun.png",
			"talk1": "res://assets/portraits/penyamun_talk1.png",
		},
	},
}

const BACKGROUNDS := {
	"pulau_majeti": "res://assets/backgrounds/bg_pulau_majeti.png",
	"pulau_majeti_senja": "res://assets/backgrounds/bg_pulau_majeti_senja.png",
	"majeti_duel": "res://assets/backgrounds/bg_majeti_duel.png",
	"desa_medang": "res://assets/backgrounds/bg_desa_medang.png",
	"gerbang_istana": "res://assets/backgrounds/bg_gerbang_istana.png",
	"istana_cengkar": "res://assets/backgrounds/bg_istana_cengkar_v2.png",
	"tebing_laut": "res://assets/backgrounds/bg_tebing_laut_v2.png",
	"pulau_persinggahan": "res://assets/backgrounds/bg_pulau_persinggahan.png",
	"istana_ajisaka": "res://assets/backgrounds/bg_istana_ajisaka.png",
	"istana_penobatan": "res://assets/backgrounds/bg_istana_penobatan.png",
	"hanacaraka": "res://assets/backgrounds/bg_hanacaraka.png",
	"hutan": "res://assets/ui/bg_hutan.jpg",
}

static var _portrait_path_cache: Dictionary = {}
static var _bg_path_cache: Dictionary = {}

static func get_character(char_id: String) -> Dictionary:
	return DATA.get(char_id, {})

static func get_portrait_path(char_id: String, expr: String = "talk", talking: bool = false) -> String:
	var ckey := "%s|%s|%d" % [char_id, expr, 1 if talking else 0]
	if _portrait_path_cache.has(ckey):
		return _portrait_path_cache[ckey]
	var c: Dictionary = DATA.get(char_id, {})
	if c.is_empty():
		_portrait_path_cache[ckey] = ""
		return ""
	var portraits: Dictionary = c.get("portraits", {})
	var key := "%s%d" % [expr, 1 if talking else 0]
	var res := ""
	if portraits.has(key) and ResourceLoader.exists(portraits[key]):
		res = portraits[key]
	else:
		var fallback := "talk0"
		if portraits.has(fallback) and ResourceLoader.exists(portraits[fallback]):
			res = portraits[fallback]
	_portrait_path_cache[ckey] = res
	return res

static func get_background_path(bg_id: String) -> String:
	if _bg_path_cache.has(bg_id):
		return _bg_path_cache[bg_id]
	var p: String = BACKGROUNDS.get(bg_id, BACKGROUNDS["hutan"])
	var res: String = p if ResourceLoader.exists(p) else BACKGROUNDS["hutan"]
	_bg_path_cache[bg_id] = res
	return res
