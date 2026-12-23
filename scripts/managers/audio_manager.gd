extends Node
## Autoload AudioManager: sintesis audio prosedural bergaya Gamelan Jawa (Pelog/Slendro),
## ambient alam, serta efek suara UI, dialog, dan pertempuran (100% orisinal bebas masalah lisensi).
## Dioptimalkan dengan recurrence DSP cepat + 1 antrean worker latar belakang (tanpa rebutan CPU core)
## sehingga bebas freeze main-thread maupun frame-time spike saat transisi scene & combat.

const SAMPLE_RATE := 22050
const INV_SR := 1.0 / 22050.0

# Frekuensi laras Jawa (Pelog & Slendro aproksimasi harmonis)
const PELOG := [261.63, 285.0, 315.0, 392.0, 415.3, 466.16, 523.25, 570.0, 630.0]
const SLENDRO := [246.94, 285.0, 329.63, 380.0, 440.0, 493.88, 570.0, 659.25]

# BGM musik penuh eksternal (Main Menu orisinal pilihan user -16,5 LUFS & Peta Dunia Nusantara terkurasi;
# BGM in-game tiap level memakai Gamelan Jawa Pelog/Slendro yang berbeda di tiap level)
const EXTERNAL_BGM := {
	"menu": "res://assets/audio/bgm_menu.ogg",
	"world_map": "res://assets/audio/bgm/bgm_world_map.ogg",
	"medang": "res://assets/audio/bgm/bgm_medang.ogg",
	"medang_tension": "res://assets/audio/bgm/bgm_medang_tension.ogg",
	"palace_dark": "res://assets/audio/bgm/bgm_palace_dark.ogg",
	"palace_throne": "res://assets/audio/bgm/bgm_palace_throne.ogg",
	"battle": "res://assets/audio/bgm/bgm_battle_gate.ogg",
	"battle_elite": "res://assets/audio/bgm/bgm_battle_elite.ogg",
	"battle_penyamun": "res://assets/audio/bgm/bgm_battle_penyamun.ogg",
	"boss_cengkar": "res://assets/audio/bgm/bgm_boss_cengkar.ogg",
	"boss_cengkar_p2": "res://assets/audio/bgm/bgm_boss_cengkar_p2.ogg",
	"palace_royal": "res://assets/audio/bgm/bgm_palace_royal.ogg",
	"kain_cliff": "res://assets/audio/bgm/bgm_kain_cliff.ogg",
	"majeti": "res://assets/audio/bgm/bgm_majeti.ogg",
	"majeti_tension": "res://assets/audio/bgm/bgm_majeti_tension.ogg",
	"tragic_duel": "res://assets/audio/bgm/bgm_tragic_duel_p1.ogg",
	"tragic_duel_p2": "res://assets/audio/bgm/bgm_tragic_duel_p2.ogg",
	"hanacaraka": "res://assets/audio/bgm/bgm_hanacaraka.ogg",
}

# Titik ulang loop presisi (LOOPSTART studio setelah intro pembuka) agar transisi loop BGM bebas jeda & klik
const BGM_LOOP_OFFSET := {
	"medang": 0.0,
	"medang_tension": 0.0,
	"palace_dark": 0.0,
	"palace_throne": 11.0497,
	"battle": 0.0,
	"battle_elite": 9.2544,
	"battle_penyamun": 0.0,
	"boss_cengkar": 14.625,
	"boss_cengkar_p2": 19.2113,
	"kain_cliff": 0.0,
	"palace_royal": 0.0,
	"majeti": 0.0,
	"majeti_tension": 0.0,
	"tragic_duel": 0.0,
	"tragic_duel_p2": 0.0,
	"hanacaraka": 0.0,
}

# Ambient / BGS eksternal (Ogg Vorbis 48 kHz stereo -23..-24 LUFS, loop halus)
const EXTERNAL_AMB := {
	"wind": "res://assets/audio/amb/amb_wind.ogg",
	"ocean": "res://assets/audio/amb/amb_ocean.ogg",
	"palace": "res://assets/audio/amb/amb_palace.ogg",
}

# SFX eksternal (Ogg Vorbis 48 kHz stereo yang sudah di-trim & di-mastering per kategori)
const EXTERNAL_SFX := {
	"ui_click": "res://assets/audio/sfx/sfx_ui_click.ogg",
	"ui_hover": "res://assets/audio/sfx/sfx_ui_hover.ogg",
	"type": "res://assets/audio/sfx/sfx_type.ogg",
	"card": "res://assets/audio/sfx/sfx_card.ogg",
	"step": "res://assets/audio/sfx/sfx_step.ogg",
	"cast": "res://assets/audio/sfx/sfx_cast.ogg",
	"hit": "res://assets/audio/sfx/sfx_hit.ogg",
	"slash": "res://assets/audio/sfx/sfx_slash.ogg",
	"spear": "res://assets/audio/sfx/sfx_spear.ogg",
	"spear_heavy": "res://assets/audio/sfx/sfx_spear_heavy.ogg",
	"claw": "res://assets/audio/sfx/sfx_claw.ogg",
	"dark_cast": "res://assets/audio/sfx/sfx_dark_cast.ogg",
	"dark_impact": "res://assets/audio/sfx/sfx_dark_impact.ogg",
	"jaw_bite": "res://assets/audio/sfx/sfx_jaw_bite.ogg",
	"phase_roar": "res://assets/audio/sfx/sfx_phase_roar.ogg",
	"shield": "res://assets/audio/sfx/sfx_shield.ogg",
	"heal": "res://assets/audio/sfx/sfx_heal.ogg",
	"gong": "res://assets/audio/sfx/sfx_gong.ogg",
	"pusaka_charge": "res://assets/audio/sfx/sfx_pusaka_charge.ogg",
	"pusaka_launch": "res://assets/audio/sfx/sfx_pusaka_launch.ogg",
	"ultimate": "res://assets/audio/sfx/sfx_ultimate.ogg",
	"victory": "res://assets/audio/sfx/sfx_victory.ogg",
	"cengkar_claw_slam": "res://assets/audio/sfx/sfx_cengkar_claw_slam.ogg",
	"cengkar_absorb_pulse": "res://assets/audio/sfx/sfx_cengkar_absorb_pulse.ogg",
	"cengkar_roar_hush": "res://assets/audio/sfx/sfx_cengkar_roar_hush.ogg",
	"cengkar_cutin_slash": "res://assets/audio/sfx/sfx_cengkar_cutin_slash.ogg",
	"cengkar_beam_blast": "res://assets/audio/sfx/sfx_cengkar_beam_blast.ogg",
	"memory_chime": "res://assets/audio/sfx/sfx_memory_chime.ogg",
	"keris_clash": "res://assets/audio/sfx/sfx_keris_clash.ogg",
	"oath_bell": "res://assets/audio/sfx/sfx_oath_bell.ogg",
}

const PREWARM_SFX := ["ui_click", "ui_hover", "type", "card", "step", "cast", "hit", "slash", "spear", "spear_heavy", "claw", "dark_cast", "dark_impact", "jaw_bite", "phase_roar", "shield", "heal", "gong", "pusaka_charge", "pusaka_launch", "ultimate", "victory", "cengkar_claw_slam", "cengkar_absorb_pulse", "cengkar_roar_hush", "cengkar_cutin_slash", "cengkar_beam_blast", "memory_chime", "keris_clash", "oath_bell"]
const AudioRequests := preload("res://scripts/managers/transition_resource_loader.gd")

const VO_DIR := "res://assets/audio/vo/"

# Kalibrasi gain terukur (Agent 07 — EBU R128 + DialogVO Broadcast Bus @ default 85/75/80/50):
# - VO melewati bus khusus "DialogVO" (Presence EQ + Compressor 3:1 + Limiter -1,6 dBTP) -> #1 paling besar & jelas (~-13,0..-13,8 LUFS).
# - BGM diturunkan global (-3,5 dB dari 0,72 -> 0,48; normal ~-27 LUFS, VO-ducked ~-31,5 LUFS) agar musik menopang atmosfer tanpa pernah mendominasi VO, SFX, maupun ambience di seluruh level.
# - SFX mantap & taktil di atas battle BGM (~-18,4..-21,0 LUFS normal, +6..+8,5 dB di atas BGM, tetap di bawah VO), ter-duck halus saat VO berbicara.
# - Ambience organik hidup di bawah BGM (~-32,5 LUFS normal, ~-36,0 LUFS saat VO).
# - Default 85/75/80/50 & kompatibilitas 3-stem cutscene Agent 06 tetap terjaga 100%, TP gabungan <= -1,0 dBTP.
const DIALOG_VO_BUS := "DialogVO"
const BGM_GAIN_MULT := 0.48
const BGM_VO_DUCK_FACTOR := 0.60
const AMB_GAIN_MULT := 0.62
const AMB_VO_DUCK_FACTOR := 0.68
const SFX_GAIN_MULT := 0.86
const SFX_VO_DUCK_FACTOR := 0.52
const VO_GAIN_MULT := 2.85
const UI_SFX_KEYS := {
	"ui_click": true,
	"ui_hover": true,
	"card": true,
	"type": true,
}

var master_vol := 0.85
var bgm_vol := 0.75
var sfx_vol := 0.80
var vo_vol := 0.50

var _bgm_player: AudioStreamPlayer
var _bgm_tween: Tween
var _bgm_switching := false
var _amb_player: AudioStreamPlayer
var _vo_player: AudioStreamPlayer
var _vo_duck_tween: Tween
var _vo_duck_active := false
var _vo_duck_factor := 1.0
var _amb_duck_factor := 1.0
var _sfx_duck_factor := 1.0
var _vo_owner_id := 0
var _next_vo_owner_id := 0
var _next_vo_path := ""
var _next_vo_stream: AudioStream
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_idx := 0

var _current_bgm := ""
var _current_amb := ""
var _pending_bgm_fade := 0.65
var _sfx_cache := {}

# Satu worker serial berantrean prioritas -> maksimal memakai 1 core CPU, tidak pernah mengganggu rendering main thread
var _mutex := Mutex.new()
var _priority_queue: Array[Dictionary] = []
var _prewarm_queue: Array[Dictionary] = []
var _queued_keys := {}
var _worker_running := false
var _worker_task_id := -1
var _shutting_down := false
var _requests := AudioRequests.new()
var _pending_bgm_path := ""
var _pending_amb_path := ""
var _ext_sfx_requested: Dictionary[String, String] = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_requests)
	set_process(false)
	_install_audio_buses()
	_bgm_player = AudioStreamPlayer.new()
	add_child(_bgm_player)
	_amb_player = AudioStreamPlayer.new()
	add_child(_amb_player)
	_vo_player = AudioStreamPlayer.new()
	_vo_player.bus = DIALOG_VO_BUS
	_vo_player.finished.connect(_on_vo_finished)
	add_child(_vo_player)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_pool.append(p)
	_apply_volumes()

	for key: String in PREWARM_SFX:
		var path: String = EXTERNAL_SFX.get(key, "")
		if ResourceLoader.exists(path) and _requests.request(get_instance_id(), path, "AudioStream"):
			_ext_sfx_requested[key] = path
		else:
			_enqueue_locked("sfx", key, false)
	set_process(not _ext_sfx_requested.is_empty())
	call_deferred("_ensure_worker_started")

func _process(_delta: float) -> void:
	for key: String in _ext_sfx_requested.keys():
		var path := _ext_sfx_requested[key]
		if _external_ready(path):
			_ext_sfx_requested.erase(key)
			var stream := _requests.take(get_instance_id(), path) as AudioStream
			if stream != null:
				_cache_sfx(key, stream)
	if _external_ready(_pending_bgm_path):
		var stream := _requests.take(get_instance_id(), _pending_bgm_path) as AudioStream
		_pending_bgm_path = ""
		if stream != null:
			_configure_and_play_ext_bgm(_current_bgm, stream, _pending_bgm_fade)
		else:
			_queue_track("bgm", _current_bgm)
	if _external_ready(_pending_amb_path):
		var stream := _requests.take(get_instance_id(), _pending_amb_path) as AudioStream
		_pending_amb_path = ""
		if stream != null:
			_configure_and_play_ext_amb(_current_amb, stream)
		else:
			_queue_track("amb", _current_amb)
	if _next_vo_stream == null and _external_ready(_next_vo_path):
		_next_vo_stream = _requests.take(get_instance_id(), _next_vo_path) as AudioStream
		if _next_vo_stream == null:
			_next_vo_path = ""
	set_process(not _ext_sfx_requested.is_empty() or not _pending_bgm_path.is_empty()
		or not _pending_amb_path.is_empty() or (not _next_vo_path.is_empty() and _next_vo_stream == null))

func _external_ready(path: String) -> bool:
	return not path.is_empty() and _requests.status(get_instance_id(), path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS

func _queue_track(kind: String, item_name: String) -> void:
	_mutex.lock()
	_enqueue_locked(kind, item_name, true)
	_mutex.unlock()
	_ensure_worker_started()

func _enqueue_locked(kind: String, item_name: String, high_priority: bool) -> void:
	var key := kind + ":" + item_name
	if _queued_keys.has(key):
		if high_priority:
			# Promosikan ke antrean prioritas jika masih menunggu di prewarm
			for i in _prewarm_queue.size():
				if _prewarm_queue[i]["key"] == key:
					var promoted_job: Dictionary = _prewarm_queue[i]
					_prewarm_queue.remove_at(i)
					_priority_queue.push_front(promoted_job)
					break
		return
	_queued_keys[key] = true
	var job := {"kind": kind, "name": item_name, "key": key}
	if high_priority:
		_priority_queue.append(job)
	else:
		_prewarm_queue.append(job)

func _ensure_worker_started() -> void:
	if _shutting_down:
		return
	_mutex.lock()
	if _worker_running or (_priority_queue.is_empty() and _prewarm_queue.is_empty()):
		_mutex.unlock()
		return
	if _worker_task_id >= 0 and WorkerThreadPool.is_task_completed(_worker_task_id):
		var old_id := _worker_task_id
		_worker_task_id = -1
		_mutex.unlock()
		WorkerThreadPool.wait_for_task_completion(old_id)
		_mutex.lock()
	_worker_running = true
	_worker_task_id = WorkerThreadPool.add_task(_serial_worker_loop, false, "AudioSynthQueue")
	_mutex.unlock()

func _serial_worker_loop() -> void:
	while not _shutting_down:
		_mutex.lock()
		var job: Dictionary = {}
		if not _priority_queue.is_empty():
			job = _priority_queue.pop_front()
		elif not _prewarm_queue.is_empty():
			job = _prewarm_queue.pop_front()
		else:
			_worker_running = false
			_mutex.unlock()
			return
		var kind: String = job["kind"]
		var item_name: String = job["name"]
		var already_cached := kind == "sfx" and _sfx_cache.has(item_name)
		_mutex.unlock()

		if already_cached:
			_mutex.lock()
			_queued_keys.erase(job["key"])
			_mutex.unlock()
			continue

		if kind == "sfx":
			var wav := _build_sfx_wav(item_name)
			_mutex.lock()
			if wav != null and not _sfx_cache.has(item_name):
				_sfx_cache[item_name] = wav
			_queued_keys.erase(job["key"])
			_mutex.unlock()
		elif kind == "amb":
			var wav := _build_ambient_wav(item_name)
			_mutex.lock()
			_queued_keys.erase(job["key"])
			_mutex.unlock()
			if not _shutting_down:
				call_deferred("_on_amb_ready", item_name, wav)
		elif kind == "bgm":
			var wav := _build_procedural_bgm_wav(item_name)
			_mutex.lock()
			_queued_keys.erase(job["key"])
			_mutex.unlock()
			if not _shutting_down:
				call_deferred("_on_bgm_ready", item_name, wav)

func _exit_tree() -> void:
	_shutting_down = true
	_mutex.lock()
	var tid := _worker_task_id
	_worker_task_id = -1
	_priority_queue.clear()
	_prewarm_queue.clear()
	_mutex.unlock()
	if tid >= 0:
		WorkerThreadPool.wait_for_task_completion(tid)
	if _bgm_tween and _bgm_tween.is_valid():
		_bgm_tween.kill()
	if _vo_duck_tween and _vo_duck_tween.is_valid():
		_vo_duck_tween.kill()
	if _bgm_player:
		_bgm_player.stop()
		_bgm_player.stream = null
	if _amb_player:
		_amb_player.stop()
		_amb_player.stream = null
	if _vo_player:
		_vo_player.stop()
		_vo_player.stream = null
	_next_vo_stream = null
	for p in _sfx_pool:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	_mutex.lock()
	_sfx_cache.clear()
	_queued_keys.clear()
	_mutex.unlock()

func _install_audio_buses() -> void:
	# 1. Master bus safety limiter (idempoten, transparan di default, cegah clipping pada slider 100%)
	var master_idx := AudioServer.get_bus_index("Master")
	if master_idx >= 0:
		var has_master_lim := false
		for i in AudioServer.get_bus_effect_count(master_idx):
			if AudioServer.get_bus_effect(master_idx, i) is AudioEffectLimiter:
				has_master_lim = true
				break
		if not has_master_lim:
			var mlim := AudioEffectLimiter.new()
			mlim.ceiling_db = -1.0
			mlim.threshold_db = -1.5
			mlim.soft_clip_db = 1.5
			mlim.soft_clip_ratio = 10.0
			AudioServer.add_bus_effect(master_idx, mlim)

	# 2. Dedicated "DialogVO" broadcast speech bus (tidak mengganggu bus "VO" Prolog / 3-stem Agent 06)
	var vo_idx := AudioServer.get_bus_index(DIALOG_VO_BUS)
	if vo_idx < 0:
		vo_idx = AudioServer.bus_count
		AudioServer.add_bus(vo_idx)
		AudioServer.set_bus_name(vo_idx, DIALOG_VO_BUS)
		AudioServer.set_bus_send(vo_idx, "Master")
	if AudioServer.get_bus_effect_count(vo_idx) == 0:
		var eq := AudioEffectEQ6.new()
		eq.set_band_gain_db(0, -6.0) # 32 Hz sub-rumble cleanup
		eq.set_band_gain_db(2, -0.8) # 320 Hz kurangi kesan kotak/keruh
		eq.set_band_gain_db(4, 1.8)  # 3200 Hz artikulasi konsonan dialog jernih di speaker laptop
		AudioServer.add_bus_effect(vo_idx, eq)

		var comp := AudioEffectCompressor.new()
		comp.threshold = -12.0
		comp.ratio = 3.0
		comp.attack_us = 2000.0
		comp.release_ms = 140.0
		comp.gain = 3.5
		comp.mix = 1.0
		AudioServer.add_bus_effect(vo_idx, comp)

		var vlim := AudioEffectLimiter.new()
		vlim.ceiling_db = -1.6
		vlim.threshold_db = -2.4
		vlim.soft_clip_db = 1.5
		vlim.soft_clip_ratio = 10.0
		AudioServer.add_bus_effect(vo_idx, vlim)

func set_volumes(master: float, bgm: float, sfx: float, vo: float = -1.0) -> void:
	master_vol = clampf(master, 0.0, 1.0)
	bgm_vol = clampf(bgm, 0.0, 1.0)
	sfx_vol = clampf(sfx, 0.0, 1.0)
	if vo >= 0.0:
		vo_vol = clampf(vo, 0.0, 1.0)
	_apply_volumes()

func _bgm_target_db() -> float:
	return _to_db(master_vol * bgm_vol * BGM_GAIN_MULT * _vo_duck_factor)

func _amb_target_db() -> float:
	return _to_db(master_vol * sfx_vol * AMB_GAIN_MULT * _amb_duck_factor)

func _sfx_target_db(is_ui: bool = false) -> float:
	var duck := 1.0 if is_ui else _sfx_duck_factor
	return _to_db(master_vol * sfx_vol * SFX_GAIN_MULT * duck)

func _vo_target_db() -> float:
	return _to_db(master_vol * vo_vol * VO_GAIN_MULT)

func _apply_volumes() -> void:
	if _vo_duck_tween and _vo_duck_tween.is_valid():
		_vo_duck_tween.kill()
	if _bgm_player:
		if _bgm_tween and _bgm_tween.is_valid() and not _bgm_switching and _current_bgm != "none" and not _current_bgm.is_empty():
			_bgm_tween.kill()
		_bgm_player.volume_db = _bgm_target_db()
	if _amb_player:
		_amb_player.volume_db = _amb_target_db()
	if _vo_player:
		_vo_player.volume_db = _vo_target_db()
	var vo_idx := AudioServer.get_bus_index(DIALOG_VO_BUS)
	if vo_idx >= 0:
		AudioServer.set_bus_mute(vo_idx, (master_vol * vo_vol) <= 0.001)
	for p in _sfx_pool:
		if is_instance_valid(p) and p.playing:
			p.volume_db = _sfx_target_db(bool(p.get_meta("sfx_ui", false)))

func _to_db(lin: float) -> float:
	if lin <= 0.001:
		return -80.0
	return linear_to_db(lin)

func track_dependencies(bgm: String, ambience: String) -> Array[String]:
	var paths: Array[String] = []
	if EXTERNAL_BGM.has(bgm):
		paths.append(EXTERNAL_BGM[bgm])
	if EXTERNAL_AMB.has(ambience):
		paths.append(EXTERNAL_AMB[ambience])
	return paths

# ---------------------------------------------------------------- BGM
func play_bgm(theme_name: String, fade_sec: float = 0.65) -> void:
	if theme_name == _current_bgm and (_bgm_player.playing or not _pending_bgm_path.is_empty()):
		return
	_requests.release(get_instance_id(), _pending_bgm_path)
	_pending_bgm_path = ""
	_current_bgm = theme_name
	_pending_bgm_fade = fade_sec
	if _bgm_tween and _bgm_tween.is_valid():
		_bgm_tween.kill()
		_bgm_tween = null
	_bgm_switching = false
	if theme_name.is_empty() or theme_name == "none":
		if not _bgm_player.playing:
			_release_bgm_stream()
			return
		_bgm_tween = create_tween()
		_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_bgm_tween.tween_property(_bgm_player, "volume_db", -50.0, maxf(fade_sec, 0.05))
		_bgm_tween.tween_callback(_release_bgm_stream)
		return

	var path: String = EXTERNAL_BGM.get(theme_name, "")
	if ResourceLoader.has_cached(path):
		var stream := load(path) as AudioStream
		if stream != null:
			_configure_and_play_ext_bgm(theme_name, stream, fade_sec)
			return
	if ResourceLoader.exists(path) and _requests.request(get_instance_id(), path, "AudioStream"):
		_pending_bgm_path = path
		set_process(true)
		return
	_queue_track("bgm", theme_name)

func _release_bgm_stream() -> void:
	_bgm_player.stop()
	_bgm_player.stream = null

# ---------------------------------------------------------------- VOICE OVER
func resolve_vo_path(spec: String) -> String:
	var clean := spec.strip_edges()
	if clean.is_empty():
		return ""
	var base := clean if clean.begins_with("res://") else VO_DIR + clean
	if ResourceLoader.exists(base):
		return base
	if clean.get_extension().is_empty():
		for ext: String in [".ogg", ".mp3", ".wav"]:
			var candidate: String = base + ext
			if ResourceLoader.exists(candidate):
				return candidate
	return ""

func prepare_vo(voice_owner_id: int, spec: String) -> void:
	var path := resolve_vo_path(spec)
	if _next_vo_owner_id == voice_owner_id and _next_vo_path == path:
		return
	_clear_next_vo()
	_next_vo_owner_id = voice_owner_id
	if path.is_empty():
		return
	_next_vo_path = path
	if ResourceLoader.has_cached(path):
		_next_vo_stream = load(path) as AudioStream
	elif _requests.request(get_instance_id(), path, "AudioStream"):
		set_process(true)

func release_vo(voice_owner_id: int) -> void:
	if _next_vo_owner_id == voice_owner_id:
		_clear_next_vo()
	if _vo_owner_id == voice_owner_id:
		stop_vo()

func _clear_next_vo() -> void:
	_requests.release(get_instance_id(), _next_vo_path)
	_next_vo_path = ""
	_next_vo_owner_id = 0
	_next_vo_stream = null

func play_vo(spec: String, voice_owner_id: int = 0) -> bool:
	var resolved := resolve_vo_path(spec)
	var stream: AudioStream
	if not resolved.is_empty():
		if resolved == _next_vo_path and voice_owner_id == _next_vo_owner_id:
			stream = _next_vo_stream
			if stream == null and _external_ready(resolved):
				stream = _requests.take(get_instance_id(), resolved) as AudioStream
			_clear_next_vo()
		if stream == null:
			stream = load(resolved) as AudioStream
	stop_vo()
	if stream == null or not is_instance_valid(_vo_player):
		return false
	_vo_owner_id = voice_owner_id
	_vo_player.stream = stream
	_vo_player.volume_db = _vo_target_db()
	_vo_player.play()
	_set_vo_duck(true)
	return true

func stop_vo() -> void:
	_vo_owner_id = 0
	if is_instance_valid(_vo_player):
		_vo_player.stop()
		_vo_player.stream = null
	_set_vo_duck(false)

func is_vo_playing() -> bool:
	return is_instance_valid(_vo_player) and _vo_player.playing

func _on_vo_finished() -> void:
	_vo_owner_id = 0
	if is_instance_valid(_vo_player):
		_vo_player.stream = null
	_set_vo_duck(false)

func _set_vo_duck(active: bool) -> void:
	var target_bgm := BGM_VO_DUCK_FACTOR if active else 1.0
	var target_amb := AMB_VO_DUCK_FACTOR if active else 1.0
	var target_sfx := SFX_VO_DUCK_FACTOR if active else 1.0
	if _vo_duck_active == active and is_equal_approx(_vo_duck_factor, target_bgm):
		return
	_vo_duck_active = active
	_vo_duck_factor = target_bgm
	_amb_duck_factor = target_amb
	_sfx_duck_factor = target_sfx
	if _vo_duck_tween and _vo_duck_tween.is_valid():
		_vo_duck_tween.kill()
	var bgm_active := is_instance_valid(_bgm_player) and _bgm_player.playing
	var amb_active := is_instance_valid(_amb_player) and _amb_player.playing
	var active_world_sfx: Array[AudioStreamPlayer] = []
	for p in _sfx_pool:
		if is_instance_valid(p) and p.playing and not bool(p.get_meta("sfx_ui", false)):
			active_world_sfx.append(p)
	if bgm_active and _bgm_tween and _bgm_tween.is_valid() and not _bgm_switching and _current_bgm != "none" and not _current_bgm.is_empty():
		_bgm_tween.kill()
	if not bgm_active and not amb_active and active_world_sfx.is_empty():
		if is_instance_valid(_bgm_player):
			_bgm_player.volume_db = _bgm_target_db()
		if is_instance_valid(_amb_player):
			_amb_player.volume_db = _amb_target_db()
		return
	var dur := 0.22 if active else 0.40
	var sfx_dur := 0.08 if active else 0.30
	_vo_duck_tween = create_tween().set_parallel(true)
	_vo_duck_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if bgm_active and not _bgm_switching:
		_vo_duck_tween.tween_property(_bgm_player, "volume_db", _bgm_target_db(), dur).set_trans(Tween.TRANS_SINE)
	elif is_instance_valid(_bgm_player) and not _bgm_switching:
		_bgm_player.volume_db = _bgm_target_db()
	if amb_active:
		_vo_duck_tween.tween_property(_amb_player, "volume_db", _amb_target_db(), dur).set_trans(Tween.TRANS_SINE)
	elif is_instance_valid(_amb_player):
		_amb_player.volume_db = _amb_target_db()
	var sfx_db := _sfx_target_db(false)
	for p in active_world_sfx:
		_vo_duck_tween.tween_property(p, "volume_db", sfx_db, sfx_dur).set_trans(Tween.TRANS_SINE)

func _configure_and_play_ext_bgm(theme_name: String, ext_stream: AudioStream, fade_sec: float) -> void:
	if ext_stream is AudioStreamOggVorbis:
		var ogg := ext_stream as AudioStreamOggVorbis
		ogg.loop = true
		ogg.loop_offset = float(BGM_LOOP_OFFSET.get(theme_name, 0.0))
	elif ext_stream is AudioStreamMP3:
		var mp3 := ext_stream as AudioStreamMP3
		mp3.loop = true
		mp3.loop_offset = float(BGM_LOOP_OFFSET.get(theme_name, 0.0))
	if _current_bgm == theme_name:
		_play_bgm_stream(ext_stream, fade_sec)

func _on_bgm_ready(theme_name: String, stream: AudioStream) -> void:
	if _shutting_down or _current_bgm != theme_name:
		return
	_play_bgm_stream(stream, _pending_bgm_fade)

func _play_bgm_stream(stream: AudioStream, fade_sec: float) -> void:
	if not is_instance_valid(_bgm_player) or stream == null:
		return
	var target_db := _bgm_target_db()
	_bgm_switching = false
	if _bgm_player.playing and fade_sec > 0.05:
		var out_sec := minf(fade_sec * 0.28, 0.16)
		var in_sec := minf(fade_sec * 0.36, 0.18)
		_bgm_switching = true
		_bgm_tween = create_tween()
		_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_bgm_tween.tween_property(_bgm_player, "volume_db", target_db - 22.0, out_sec)
		_bgm_tween.tween_callback(func() -> void:
			_bgm_switching = false
			var live_db := _bgm_target_db()
			_bgm_player.stream = stream
			_bgm_player.volume_db = live_db - 5.0
			_bgm_player.play()
			if _bgm_tween and _bgm_tween.is_valid():
				_bgm_tween.kill()
			_bgm_tween = create_tween()
			_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			_bgm_tween.tween_property(_bgm_player, "volume_db", live_db, in_sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		)
	elif fade_sec > 0.05:
		_bgm_player.stream = stream
		_bgm_player.volume_db = target_db - 3.5
		_bgm_player.play()
		_bgm_tween = create_tween()
		_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_bgm_tween.tween_property(_bgm_player, "volume_db", target_db, minf(fade_sec * 0.30, 0.14)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_bgm_player.stream = stream
		_bgm_player.volume_db = target_db
		_bgm_player.play()

func play_ambient(amb_name: String) -> void:
	if amb_name == _current_amb and (_amb_player.playing or not _pending_amb_path.is_empty()):
		return
	_requests.release(get_instance_id(), _pending_amb_path)
	_pending_amb_path = ""
	_current_amb = amb_name
	if amb_name.is_empty() or amb_name == "none":
		_amb_player.stop()
		_amb_player.stream = null
		return
	var path: String = EXTERNAL_AMB.get(amb_name, "")
	if ResourceLoader.has_cached(path):
		var stream := load(path) as AudioStream
		if stream != null:
			_configure_and_play_ext_amb(amb_name, stream)
			return
	if ResourceLoader.exists(path) and _requests.request(get_instance_id(), path, "AudioStream"):
		_pending_amb_path = path
		set_process(true)
		return
	_queue_track("amb", amb_name)

func _configure_and_play_ext_amb(amb_name: String, ext_stream: AudioStream) -> void:
	if ext_stream is AudioStreamOggVorbis:
		(ext_stream as AudioStreamOggVorbis).loop = true
	elif ext_stream is AudioStreamMP3:
		(ext_stream as AudioStreamMP3).loop = true
	if _current_amb == amb_name:
		_play_amb_stream(ext_stream)

func _play_amb_stream(stream: AudioStream) -> void:
	if not is_instance_valid(_amb_player) or stream == null:
		return
	_amb_player.stream = stream
	_amb_player.volume_db = _amb_target_db()
	_amb_player.play()

func _on_amb_ready(amb_name: String, stream: AudioStream) -> void:
	if _shutting_down or _current_amb != amb_name or not is_instance_valid(_amb_player):
		return
	_play_amb_stream(stream)

# ---------------------------------------------------------------- SFX
func get_sfx_stream(sfx_name: String) -> AudioStream:
	_mutex.lock()
	var stream: AudioStream = _sfx_cache.get(sfx_name, null)
	_mutex.unlock()
	if stream == null and EXTERNAL_SFX.has(sfx_name):
		var ext_path: String = String(EXTERNAL_SFX[sfx_name])
		if _ext_sfx_requested.has(sfx_name) and _external_ready(ext_path):
			_ext_sfx_requested.erase(sfx_name)
			stream = _requests.take(get_instance_id(), ext_path) as AudioStream
		if stream == null and ResourceLoader.exists(ext_path):
			stream = load(ext_path) as AudioStream
		if stream != null:
			_cache_sfx(sfx_name, stream)
	return stream

func _cache_sfx(sfx_name: String, stream: AudioStream) -> void:
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	_mutex.lock()
	_sfx_cache[sfx_name] = stream
	_mutex.unlock()

func play_sfx(sfx_name: String, pitch_jitter: float = 0.04) -> void:
	var stream: AudioStream = get_sfx_stream(sfx_name)
	if stream == null:
		# Fallback sintesis prosedural jika file eksternal belum ada
		if sfx_name == "gong" or sfx_name == "ultimate" or sfx_name == "victory":
			_mutex.lock()
			_enqueue_locked("sfx", sfx_name, true)
			_mutex.unlock()
			_ensure_worker_started()
			return
		stream = _build_sfx_wav(sfx_name)
		if stream == null:
			return
		_mutex.lock()
		_sfx_cache[sfx_name] = stream
		_mutex.unlock()
	var p := _sfx_pool[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_pool.size()
	var is_ui := UI_SFX_KEYS.has(sfx_name)
	p.set_meta("sfx_ui", is_ui)
	p.stream = stream
	p.volume_db = _sfx_target_db(is_ui)
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter) if pitch_jitter > 0.0 else 1.0
	p.play()

# ---------------------------------------------------------------- Fast DSP Generator WAV (thread-safe, recurrence envelopes)
static func _make_wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var n := samples.size()
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in n:
		var s := samples[i]
		if s > 0.98:
			s = 0.98
		elif s < -0.98:
			s = -0.98
		bytes.encode_s16(i * 2, int(s * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.data = bytes
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = n
	return wav

static func _add_metallophone(buf: PackedFloat32Array, start_sec: float, freq: float, dur: float, amp: float, metallic: float = 0.25) -> void:
	var n := buf.size()
	var idx := int(start_sec * SAMPLE_RATE) % n
	var count := int(dur * SAMPLE_RATE)
	var attack_n := int(0.012 * SAMPLE_RATE)
	var inv_attack := 1.0 / maxf(1.0, float(attack_n))
	var decay_step := exp(-(2.6 / maxf(0.2, dur)) * INV_SR)
	var h2_decay_step := exp(-4.0 * INV_SR)
	var h3_decay_step := exp(-7.0 * INV_SR)
	var w1 := TAU * freq * INV_SR
	var w2 := w1 * 2.02
	var w3 := w1 * 3.01
	var m3 := metallic * 0.45

	var p1 := 0.0
	var p2 := 0.0
	var p3 := 0.0
	var env := amp
	var e2 := metallic
	var e3 := m3
	for i in count:
		var att := float(i) * inv_attack if i < attack_n else 1.0
		buf[idx] += (sin(p1) + e2 * sin(p2) + e3 * sin(p3)) * env * att
		p1 += w1
		p2 += w2
		p3 += w3
		env *= decay_step
		e2 *= h2_decay_step
		e3 *= h3_decay_step
		idx += 1
		if idx >= n:
			idx = 0

static func _add_gong(buf: PackedFloat32Array, start_sec: float, freq: float, dur: float, amp: float) -> void:
	var n := buf.size()
	var idx := int(start_sec * SAMPLE_RATE) % n
	var count := int(dur * SAMPLE_RATE)
	var attack_n := int(0.05 * SAMPLE_RATE)
	var inv_attack := 1.0 / maxf(1.0, float(attack_n))
	var decay_step := exp(-(1.2 / maxf(0.5, dur)) * INV_SR)
	var w1 := TAU * freq * INV_SR
	var w2 := w1 * 1.5
	var w3 := w1 * 2.1
	var ww := TAU * 2.3 * INV_SR

	var p1 := 0.0
	var p2 := 0.0
	var p3 := 0.0
	var pw := 0.0
	var env := amp
	for i in count:
		var att := float(i) * inv_attack if i < attack_n else 1.0
		var wobble := 1.0 + 0.14 * sin(pw)
		buf[idx] += (sin(p1) + 0.45 * sin(p2) + 0.2 * sin(p3)) * wobble * env * att
		p1 += w1
		p2 += w2
		p3 += w3
		pw += ww
		env *= decay_step
		idx += 1
		if idx >= n:
			idx = 0

static func _add_drum(buf: PackedFloat32Array, start_sec: float, base_freq: float, amp: float) -> void:
	var n := buf.size()
	var idx := int(start_sec * SAMPLE_RATE) % n
	var count := int(0.18 * SAMPLE_RATE)
	var env_step := exp(-22.0 * INV_SR)
	var pitch_step := exp(-35.0 * INV_SR)
	var w_base := TAU * base_freq * INV_SR

	var env := amp
	var p_env := 0.65
	for i in count:
		buf[idx] += sin(w_base * (1.0 + p_env) * float(i)) * env
		env *= env_step
		p_env *= pitch_step
		idx += 1
		if idx >= n:
			idx = 0

static func _build_procedural_bgm_wav(theme_name: String) -> AudioStreamWAV:
	var dur := 8.0
	var scale: Array = PELOG
	var melody: Array = [0, 2, 3, 4, 6, 4, 3, 2]
	var beat := 1.0
	var gong_f := 65.41
	var has_drum := false
	var bright := 0.22
	match theme_name:
		"menu":
			dur = 8.0; scale = PELOG; melody = [0, 3, 4, 6, 4, 3, 2, 0]; beat = 1.0; gong_f = 65.41; bright = 0.22
		"world_map":
			dur = 9.0; scale = SLENDRO; melody = [0, 2, 4, 5, 7, 5, 4, 3, 2, 4, 5, 2]; beat = 0.75; gong_f = 73.42; has_drum = true; bright = 0.28
		"majeti", "pulau_majeti":
			dur = 8.0; scale = SLENDRO; melody = [0, 2, 4, 5, 4, 2, 1, 2]; beat = 1.0; gong_f = 61.74; bright = 0.18
		"majeti_tension":
			dur = 6.0; scale = PELOG; melody = [2, 1, 0, 1, 3, 2, 1, 0]; beat = 0.75; gong_f = 55.0; bright = 0.26
		"medang":
			dur = 8.0; scale = PELOG; melody = [2, 1, 0, 3, 2, 1, 0, 4]; beat = 1.0; gong_f = 58.27; bright = 0.2
		"palace_dark":
			dur = 6.0; scale = PELOG; melody = [0, 1, 0, 4, 3, 1, 0, 1, 4, 3, 2, 1]; beat = 0.5; gong_f = 55.0; has_drum = true; bright = 0.34
		"boss_cengkar":
			dur = 6.0; scale = PELOG; melody = [0, 4, 3, 1, 6, 4, 3, 1, 0, 1, 4, 6, 4, 3, 1, 0]; beat = 0.375; gong_f = 55.0; has_drum = true; bright = 0.40
		"battle":
			dur = 6.0; scale = PELOG; melody = [0, 3, 4, 6, 4, 3, 6, 7, 4, 3, 2, 3]; beat = 0.5; gong_f = 65.41; has_drum = true; bright = 0.36
		"tragic_duel":
			dur = 6.0; scale = PELOG; melody = [4, 3, 2, 1, 4, 6, 4, 3, 2, 1, 0, 1]; beat = 0.5; gong_f = 55.0; has_drum = true; bright = 0.3
		"palace_royal":
			dur = 8.0; scale = SLENDRO; melody = [0, 2, 3, 5, 6, 5, 3, 2]; beat = 1.0; gong_f = 73.42; bright = 0.2
		"hanacaraka":
			dur = 8.0; scale = PELOG; melody = [0, 2, 4, 3, 2, 0, 4, 6]; beat = 1.0; gong_f = 65.41; bright = 0.14
	var samples := PackedFloat32Array()
	samples.resize(int(dur * SAMPLE_RATE))
	samples.fill(0.0)
	_add_gong(samples, 0.0, gong_f, dur * 0.85, 0.24)
	_add_gong(samples, dur * 0.5, gong_f * 1.25, dur * 0.5, 0.14)
	var scale_len := scale.size()
	for i in melody.size():
		var t := float(i) * beat
		if t >= dur:
			break
		var f: float = float(scale[int(melody[i]) % scale_len])
		_add_metallophone(samples, t, f, beat * 1.9, 0.22, bright)
		if i % 2 == 0:
			_add_metallophone(samples, t + beat * 0.5, f * 0.5, beat * 1.4, 0.11, 0.12)
		if has_drum:
			_add_drum(samples, t, 110.0 if i % 2 == 0 else 148.0, 0.18)
			if i % 2 == 1:
				_add_drum(samples, t + beat * 0.5, 175.0, 0.11)
	return _make_wav(samples, true)

static func _build_ambient_wav(amb_name: String) -> AudioStreamWAV:
	var dur := 5.0
	var count := int(dur * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = amb_name.hash()
	var lp := 0.0
	var is_ocean := amb_name == "ocean"
	var smooth := 0.04 if is_ocean else (0.025 if amb_name == "wind" else 0.018)
	var w_swell := TAU / float(count)
	var ph := 0.0
	for i in count:
		lp = lp + smooth * (rng.randf_range(-1.0, 1.0) - lp)
		var sv := sin(ph)
		var swell: float
		if is_ocean:
			var u := 0.5 + 0.5 * sv
			swell = 0.35 + 0.65 * (u * sqrt(u))
		else:
			swell = 0.55 + 0.45 * sv
		samples[i] = lp * swell * 0.55
		ph += w_swell
	return _make_wav(samples, true)

static func _build_sfx_wav(sfx_name: String) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	match sfx_name:
		"ui_click":
			samples.resize(int(0.12 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_metallophone(samples, 0.0, 620.0, 0.11, 0.45, 0.3)
		"ui_hover":
			samples.resize(int(0.06 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_metallophone(samples, 0.0, 820.0, 0.055, 0.2, 0.2)
		"type":
			samples.resize(int(0.035 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_drum(samples, 0.0, 420.0, 0.14)
		"step":
			samples.resize(int(0.09 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_drum(samples, 0.0, 125.0, 0.22)
		"card":
			samples.resize(int(0.14 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_metallophone(samples, 0.0, 523.25, 0.13, 0.38, 0.25)
		"cast":
			samples.resize(int(0.45 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_metallophone(samples, 0.0, 392.0, 0.35, 0.35, 0.35)
			_add_metallophone(samples, 0.06, 523.25, 0.35, 0.35, 0.35)
			_add_metallophone(samples, 0.12, 630.0, 0.32, 0.32, 0.35)
		"hit":
			var n_hit := int(0.24 * SAMPLE_RATE)
			samples.resize(n_hit)
			var rng := RandomNumberGenerator.new()
			rng.seed = 42
			var env := 0.65
			var env_step := exp(-18.0 * INV_SR)
			var f_env := 150.0 * TAU * INV_SR
			var f_step := exp(-8.0 * INV_SR)
			for i in n_hit:
				samples[i] = (sin(f_env * float(i)) * 0.65 + rng.randf_range(-0.45, 0.45)) * env
				env *= env_step
				f_env *= f_step
		"slash":
			var n_sl := int(0.22 * SAMPLE_RATE)
			samples.resize(n_sl)
			var rng2 := RandomNumberGenerator.new()
			rng2.seed = 99
			var lp := 0.0
			var env_dec := 0.6
			var dec_step := exp(-5.0 * INV_SR)
			var w_env := PI / float(n_sl)
			for i in n_sl:
				var t := float(i) * INV_SR
				lp = lp + 0.28 * (rng2.randf_range(-1.0, 1.0) - lp)
				var env := sin(w_env * float(i)) * env_dec
				samples[i] = (lp * 0.7 + sin(TAU * (980.0 - 2400.0 * t) * t) * 0.3) * env
				env_dec *= dec_step
		"shield":
			samples.resize(int(0.45 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_metallophone(samples, 0.0, 329.63, 0.42, 0.38, 0.2)
			_add_metallophone(samples, 0.08, 493.88, 0.36, 0.32, 0.2)
		"heal":
			samples.resize(int(0.55 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_metallophone(samples, 0.0, 440.0, 0.4, 0.28, 0.15)
			_add_metallophone(samples, 0.1, 570.0, 0.4, 0.28, 0.15)
			_add_metallophone(samples, 0.2, 659.25, 0.35, 0.28, 0.15)
		"gong":
			samples.resize(int(1.8 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_gong(samples, 0.0, 73.42, 1.75, 0.65)
		"ultimate":
			samples.resize(int(1.2 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_gong(samples, 0.0, 65.41, 1.15, 0.55)
			_add_metallophone(samples, 0.05, 523.25, 0.8, 0.3, 0.4)
			_add_metallophone(samples, 0.18, 630.0, 0.8, 0.3, 0.4)
		"victory":
			samples.resize(int(1.1 * SAMPLE_RATE))
			samples.fill(0.0)
			_add_metallophone(samples, 0.0, 392.0, 0.5, 0.32, 0.22)
			_add_metallophone(samples, 0.16, 466.16, 0.5, 0.32, 0.22)
			_add_metallophone(samples, 0.32, 523.25, 0.7, 0.38, 0.22)
			_add_gong(samples, 0.32, 130.81, 0.75, 0.3)
		_:
			return null
	return _make_wav(samples, false)
