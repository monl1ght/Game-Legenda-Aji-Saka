extends Node
## Autoload SaveManager: penyimpanan progres cerita & pengaturan yang aman dan tervalidasi.

signal save_changed

const SAVE_PATH := "user://aji_saka_save.json"
const SAVE_BACKUP_PATH := "user://aji_saka_save.bak.json"
const SETTINGS_PATH := "user://aji_saka_settings.cfg"
const SCHEMA_VERSION := 1

const DEFAULT_SETTINGS := {
	"master_volume": 0.85,
	"bgm_volume": 0.75,
	"sfx_volume": 0.80,
	"vo_volume": 0.50,
	"text_speed": 1.0,
	"auto_delay": 1.4,
	"fullscreen": true,
}

var settings := DEFAULT_SETTINGS.duplicate(true)

func _ready() -> void:
	load_settings()

# ---------------------------------------------------------------- Settings
func is_default_settings() -> bool:
	return (
		absf(float(settings.get("master_volume", 0.85)) - float(DEFAULT_SETTINGS["master_volume"])) < 0.005
		and absf(float(settings.get("bgm_volume", 0.75)) - float(DEFAULT_SETTINGS["bgm_volume"])) < 0.005
		and absf(float(settings.get("sfx_volume", 0.80)) - float(DEFAULT_SETTINGS["sfx_volume"])) < 0.005
		and absf(float(settings.get("vo_volume", 0.50)) - float(DEFAULT_SETTINGS["vo_volume"])) < 0.005
		and absf(float(settings.get("text_speed", 1.0)) - float(DEFAULT_SETTINGS["text_speed"])) < 0.005
		and absf(float(settings.get("auto_delay", 1.4)) - float(DEFAULT_SETTINGS["auto_delay"])) < 0.005
		and bool(settings.get("fullscreen", true)) == bool(DEFAULT_SETTINGS["fullscreen"])
	)

func reset_to_defaults(save_now: bool = false) -> void:
	for k in DEFAULT_SETTINGS:
		settings[k] = DEFAULT_SETTINGS[k]
	if save_now:
		save_settings()
	else:
		apply_settings()

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		settings["master_volume"] = clampf(float(cfg.get_value("audio", "master", DEFAULT_SETTINGS["master_volume"])), 0.0, 1.0)
		settings["bgm_volume"] = clampf(float(cfg.get_value("audio", "bgm", DEFAULT_SETTINGS["bgm_volume"])), 0.0, 1.0)
		settings["sfx_volume"] = clampf(float(cfg.get_value("audio", "sfx", DEFAULT_SETTINGS["sfx_volume"])), 0.0, 1.0)
		if cfg.has_section_key("audio", "vo_default_v2"):
			settings["vo_volume"] = clampf(float(cfg.get_value("audio", "vo", DEFAULT_SETTINGS["vo_volume"])), 0.0, 1.0)
		else:
			settings["vo_volume"] = float(DEFAULT_SETTINGS["vo_volume"])
			cfg.set_value("audio", "vo", settings["vo_volume"])
			cfg.set_value("audio", "vo_default_v2", true)
			cfg.save(SETTINGS_PATH)
		settings["text_speed"] = clampf(float(cfg.get_value("gameplay", "text_speed", DEFAULT_SETTINGS["text_speed"])), 0.5, 2.5)
		settings["auto_delay"] = clampf(float(cfg.get_value("gameplay", "auto_delay", DEFAULT_SETTINGS["auto_delay"])), 0.6, 3.0)
		settings["fullscreen"] = bool(cfg.get_value("display", "fullscreen", DEFAULT_SETTINGS["fullscreen"]))
	apply_settings()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", settings["master_volume"])
	cfg.set_value("audio", "bgm", settings["bgm_volume"])
	cfg.set_value("audio", "sfx", settings["sfx_volume"])
	cfg.set_value("audio", "vo", settings["vo_volume"])
	cfg.set_value("audio", "vo_default_v2", true)
	cfg.set_value("gameplay", "text_speed", settings["text_speed"])
	cfg.set_value("gameplay", "auto_delay", settings["auto_delay"])
	cfg.set_value("display", "fullscreen", settings["fullscreen"])
	cfg.save(SETTINGS_PATH)
	apply_settings()

func apply_settings() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.set_volumes(settings["master_volume"], settings["bgm_volume"], settings["sfx_volume"], settings["vo_volume"])
	if DisplayServer.get_name() != "headless":
		var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if settings["fullscreen"] else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != mode:
			DisplayServer.window_set_mode(mode)

# ---------------------------------------------------------------- Story Save / Load
func has_valid_save() -> bool:
	return not load_save_dict().is_empty()

func get_save_summary() -> Dictionary:
	var d := load_save_dict()
	if d.is_empty():
		return {}
	return {
		"chapter_title": String(d.get("chapter_title", "CHAPTER 1 — DESA NYAI SENGKERAN")),
		"location_name": String(d.get("location_name", "Medang Kamulan")),
		"tahap": int(d.get("tahap", 1)),
		"saved_at": String(d.get("saved_at", "")),
		"step_id": String(d.get("current_step_id", "")),
	}

func save_game(data: Dictionary) -> bool:
	var payload := data.duplicate(true)
	payload["schema_version"] = SCHEMA_VERSION
	payload["saved_at"] = Time.get_datetime_string_from_system(false, true)
	var json_str := JSON.stringify(payload, "\t")
	if json_str.is_empty():
		return false
	# Simpan cadangan save lama agar tidak pernah korup saat gagal tulis
	if FileAccess.file_exists(SAVE_PATH):
		var old_txt := FileAccess.get_file_as_string(SAVE_PATH)
		if not old_txt.is_empty():
			var bf := FileAccess.open(SAVE_BACKUP_PATH, FileAccess.WRITE)
			if bf:
				bf.store_string(old_txt)
				bf.close()
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(json_str)
	f.close()
	save_changed.emit()
	return true

func load_save_dict() -> Dictionary:
	for p in [SAVE_PATH, SAVE_BACKUP_PATH]:
		if not FileAccess.file_exists(p):
			continue
		var txt := FileAccess.get_file_as_string(p)
		if txt.is_empty():
			continue
		var parsed: Variant = JSON.parse_string(txt)
		if parsed is Dictionary and _validate(parsed):
			return parsed
	return {}

func _validate(d: Dictionary) -> bool:
	if int(d.get("schema_version", 0)) != SCHEMA_VERSION:
		return false
	if String(d.get("current_step_id", "")).is_empty():
		return false
	return true

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	if FileAccess.file_exists(SAVE_BACKUP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_BACKUP_PATH))
	save_changed.emit()
