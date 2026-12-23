extends Control
## Pemutar Cutscene Video Sinematis (Ogg Theora + Vorbis) untuk Prolog & adegan khusus Legenda Aji Saka.
## Fitur: sinkronisasi volume dengan AudioManager, meredam BGM menu agar bebas tabrakan suara,
## tombol ornamen resmi LEWATI PROLOG yang auto-hide saat idle agar video tampil murni 16:9,
## dukungan jeda (P), skip cepat (klik tombol / Esc 2x / tahan Spasi), dan fade-out audio+visual halus.

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const PROLOG_SCRIPT := "res://scripts/dialogue/amanat_r3.gd"
const PrologAssets = preload("res://scripts/dialogue/prolog_assets.gd")

const DEFAULT_VIDEO_PATH := "res://assets/videos/prolog_ajisaka.ogv"
const TEX_BTN_SKIP := "res://assets/ui/btn_lewati_prolog.png"
const HOLD_SKIP_DURATION := 0.75
const HUD_IDLE_HIDE_SEC := 3.2

var _video: VideoStreamPlayer
var _prolog: Control
var _hud: Control
var _prog_fill: ColorRect
var _skip_wrap: Control
var _skip_img: TextureRect
var _skip_btn: Button
var _skip_hold_fill: ColorRect
var _pause_badge: PanelContainer
var _curtain: ColorRect

var _video_duration := 57.0
var _base_volume_db := 0.0
var _started := false
var _finishing := false
var _paused := false
var _hud_timer := 3.8
var _hud_alpha := 0.0
var _skip_hovered := false
var _skip_hover_val := 0.0
var _esc_arm_timer := 0.0
var _hold_skip_t := 0.0

static func _uses_illustrated_prolog() -> bool:
	return Game.current_step_id == "prolog_video" and ResourceLoader.exists(PrologAssets.R3_VOICE)

static func _video_path() -> String:
	return DEFAULT_VIDEO_PATH if Game.pending_video_path.is_empty() else Game.pending_video_path

static func transition_dependencies() -> Array[String]:
	var paths: Array[String] = [TEX_BTN_SKIP]
	if _uses_illustrated_prolog():
		paths.append_array([
			PROLOG_SCRIPT, PrologAssets.R3_ROOT + "haluan.png",
			"res://assets/cinematics/amanat85/samudra.png",
			PrologAssets.R3_VOICE, PrologAssets.R3_MUSIC,
			PrologAssets.R3_AMBIENCE, PrologAssets.SFX_DOOR_CLOSE,
		])
	else:
		paths.append(_video_path())
	return paths

func _ready() -> void:
	theme = Game.make_theme()
	var scm := get_node_or_null("/root/SceneManager")
	if scm:
		scm.allow_pause = false

	# Hentikan BGM & ambient menu agar audio VO + musik video prolog bersih tanpa tumpang tindih
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_bgm("none", 0.25)
		am.play_ambient("none")
		var mv := clampf(float(am.master_vol), 0.0, 1.0)
		_base_volume_db = -80.0 if mv <= 0.001 else linear_to_db(mv)
	else:
		_base_volume_db = 0.0

	_video_duration = maxf(float(Game.pending_video_duration), 1.0)

	# 1. Latar hitam murni di bawah video (bebas kedip)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.size = Vector2(1280, 720)
	bg.z_index = 0
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	if _uses_illustrated_prolog():
		var film_script := load(PROLOG_SCRIPT) as Script
		if film_script != null and film_script.can_instantiate():
			_prolog = film_script.new() as Control
	if _prolog != null:
		_prolog.z_index = 1
		_prolog.finished.connect(_finish_cutscene.bind(false))
		add_child(_prolog)
	elif not _build_video_player():
		call_deferred("_finish_cutscene", true)
		return

	_build_cinema_hud()
	_build_pause_badge()

	_curtain = ColorRect.new()
	_curtain.color = Color(0.0, 0.0, 0.0, 0.0)
	_curtain.size = Vector2(1280, 720)
	_curtain.z_index = 25
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_curtain)
	call_deferred("_start_playback")

func _build_video_player() -> bool:
	var vpath := _video_path()

	_video = VideoStreamPlayer.new()
	_video.expand = true
	_video.loop = false
	_video.autoplay = false
	_video.volume_db = _base_volume_db
	_video.size = Vector2(1280, 720)
	_video.position = Vector2.ZERO
	_video.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_video.z_index = 1
	_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video.finished.connect(func() -> void: _finish_cutscene(false))
	add_child(_video)

	if ResourceLoader.exists(vpath):
		var vstream: VideoStream = load(vpath)
		if vstream != null:
			_video.stream = vstream
			return true
		else:
			push_warning("VideoCutscene: gagal memuat stream video: " + vpath)
	else:
		push_warning("VideoCutscene: file video tidak ditemukan: " + vpath)
	return false

func _start_playback() -> void:
	if _finishing or not is_inside_tree():
		return
	if _prolog:
		# Submit the hidden rehearsal before starting the voice clock. Let
		# any outstanding texture uploads retire under the opening curtain.
		for frame in 5:
			await get_tree().process_frame
			if _finishing or not is_inside_tree() or not is_instance_valid(_prolog):
				return
			_prolog._pump_pending_plates()
	_started = true
	if _prolog:
		_prolog.start()
	elif _video and _video.stream:
		_video.play()

func _exit_tree() -> void:
	_release_video()

func _release_video() -> void:
	if is_instance_valid(_video):
		_video.stop()
		_video.stream = null

func _release_film_after_fade() -> void:
	if is_instance_valid(_prolog):
		_prolog.release_playback()
		_prolog.queue_free()
		_prolog = null
	_release_video()
	if is_instance_valid(_video):
		_video.queue_free()
		_video = null

func _build_cinema_hud() -> void:
	_hud = Control.new()
	_hud.size = Vector2(1280, 720)
	_hud.z_index = 10
	_hud.modulate.a = 0.0
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud)

	# Garis progres emas sangat tipis di tepi paling bawah
	var prog_track := ColorRect.new()
	prog_track.color = Color(0.08, 0.06, 0.04, 0.45)
	prog_track.position = Vector2(0, 717)
	prog_track.size = Vector2(1280, 3)
	prog_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(prog_track)

	_prog_fill = ColorRect.new()
	_prog_fill.color = Color(0.92, 0.76, 0.38, 0.86)
	_prog_fill.position = Vector2(0, 717)
	_prog_fill.size = Vector2(0, 3)
	_prog_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_prog_fill)

	# Tombol ornamen resmi LEWATI PROLOG di pojok kanan bawah (tanpa teks penjelasan tambahan)
	var has_tex := ResourceLoader.exists(TEX_BTN_SKIP)
	var tex: Texture2D = load(TEX_BTN_SKIP) if has_tex else null
	var btn_w := 268.0
	var btn_h := btn_w * (tex.get_size().y / tex.get_size().x) if tex != null else 52.0

	_skip_wrap = Control.new()
	_skip_wrap.position = Vector2(1280.0 - btn_w - 28.0, 720.0 - btn_h - 24.0)
	_skip_wrap.size = Vector2(btn_w, btn_h)
	_skip_wrap.pivot_offset = Vector2(btn_w * 0.5, btn_h * 0.5)
	_hud.add_child(_skip_wrap)

	if tex != null:
		# Bayangan halus di bawah tombol agar tetap kontras di atas adegan terang
		var shadow := TextureRect.new()
		shadow.texture = tex
		shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shadow.stretch_mode = TextureRect.STRETCH_SCALE
		shadow.position = Vector2(0.0, 3.0)
		shadow.size = Vector2(btn_w, btn_h)
		shadow.modulate = Color(0.0, 0.0, 0.0, 0.46)
		shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_skip_wrap.add_child(shadow)

		_skip_img = TextureRect.new()
		_skip_img.texture = tex
		_skip_img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_skip_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_skip_img.stretch_mode = TextureRect.STRETCH_SCALE
		_skip_img.size = Vector2(btn_w, btn_h)
		_skip_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_skip_wrap.add_child(_skip_img)

	_skip_btn = Button.new()
	_skip_btn.size = Vector2(btn_w, btn_h)
	_skip_btn.focus_mode = Control.FOCUS_NONE
	_skip_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if tex != null:
		_skip_btn.flat = true
		_skip_btn.text = ""
	else:
		_skip_btn.text = "LEWATI PROLOG"
		UITheme.style_button(_skip_btn, Color(0.08, 0.06, 0.045, 0.86), UITheme.COL_GOLD, 2)
	_skip_btn.mouse_entered.connect(func() -> void:
		_skip_hovered = true
		_wake_hud()
	)
	_skip_btn.mouse_exited.connect(func() -> void:
		_skip_hovered = false
	)
	_skip_btn.pressed.connect(func() -> void: _finish_cutscene(true))
	_skip_wrap.add_child(_skip_btn)

	# Bar tipis di bawah tombol saat pemain menahan tombol Spasi untuk skip
	_skip_hold_fill = ColorRect.new()
	_skip_hold_fill.color = Color(0.98, 0.86, 0.46, 0.92)
	_skip_hold_fill.position = Vector2(28.0, btn_h + 2.0)
	_skip_hold_fill.size = Vector2(0.0, 3.0)
	_skip_hold_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skip_wrap.add_child(_skip_hold_fill)

func _build_pause_badge() -> void:
	_pause_badge = PanelContainer.new()
	_pause_badge.position = Vector2(450, 326)
	_pause_badge.size = Vector2(380, 68)
	_pause_badge.z_index = 15
	_pause_badge.visible = false
	_pause_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pause_badge.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.07, 0.055, 0.04, 0.90), UITheme.COL_GOLD, 2, 8, 12))
	var lbl := Label.new()
	lbl.text = "JEDA  •  Tekan P untuk melanjutkan"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", UITheme.COL_GOLD_BRIGHT)
	_pause_badge.add_child(lbl)
	add_child(_pause_badge)

func _wake_hud(duration: float = HUD_IDLE_HIDE_SEC) -> void:
	_hud_timer = maxf(_hud_timer, duration)

func _input(event: InputEvent) -> void:
	if _finishing:
		return
	if event is InputEventMouseMotion:
		_wake_hud()
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_wake_hud()
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var kev := event as InputEventKey
		if kev.keycode == KEY_F11:
			return
		_wake_hud()
		if kev.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			if _esc_arm_timer > 0.0:
				_finish_cutscene(true)
			else:
				_esc_arm_timer = 2.6
		elif kev.keycode == KEY_P:
			get_viewport().set_input_as_handled()
			_toggle_pause()

func _toggle_pause() -> void:
	if _finishing or not _started:
		return
	_paused = not _paused
	if _prolog:
		_prolog.set_paused(_paused)
	elif _video:
		_video.paused = _paused
	if _pause_badge:
		_pause_badge.visible = _paused
	if _paused:
		_wake_hud(999.0)
	else:
		_hud_timer = HUD_IDLE_HIDE_SEC

func _process(delta: float) -> void:
	if _finishing:
		return
	var dt := minf(delta, 0.05)

	# 1. Perbarui garis progres video hanya bila HUD terlihat (hindari layout dirty saat HUD tersembunyi)
	if _started and _hud != null and _hud.visible and _prog_fill:
		var position_seconds: float = _prolog.position_seconds if _prolog else _video.stream_position
		var duration: float = _prolog.film_duration() if _prolog else _video_duration
		var ratio := clampf(position_seconds / duration, 0.0, 1.0)
		_prog_fill.size.x = 1280.0 * ratio

	# 2. Timer konfirmasi Esc 2x
	if _esc_arm_timer > 0.0:
		_esc_arm_timer = maxf(0.0, _esc_arm_timer - dt)

	# 3. Deteksi tahan Spasi untuk skip halus
	var hold_max_w := _skip_wrap.size.x - 56.0 if _skip_wrap != null else 212.0
	if not _paused and Input.is_key_pressed(KEY_SPACE):
		_wake_hud()
		_hold_skip_t += dt
		var fill_ratio := clampf(_hold_skip_t / HOLD_SKIP_DURATION, 0.0, 1.0)
		if _skip_hold_fill:
			_skip_hold_fill.size.x = hold_max_w * fill_ratio
		if _hold_skip_t >= HOLD_SKIP_DURATION:
			_finish_cutscene(true)
			return
	elif _hold_skip_t > 0.0:
		_hold_skip_t = maxf(0.0, _hold_skip_t - dt * 3.5)
		if _skip_hold_fill:
			_skip_hold_fill.size.x = hold_max_w * clampf(_hold_skip_t / HOLD_SKIP_DURATION, 0.0, 1.0)

	# 4. Hover lift & pendar emas halus pada tombol ornamen (hanya saat berubah)
	var hover_target := 1.0 if _skip_hovered else 0.0
	if absf(_skip_hover_val - hover_target) > 0.002:
		_skip_hover_val = lerpf(_skip_hover_val, hover_target, 1.0 - exp(-15.0 * dt))
		if absf(_skip_hover_val - hover_target) <= 0.002:
			_skip_hover_val = hover_target
		if _skip_wrap:
			var sc := lerpf(1.0, 1.045, _skip_hover_val)
			_skip_wrap.scale = Vector2(sc, sc)
		if _skip_img:
			_skip_img.modulate = Color(
				lerpf(1.0, 1.12, _skip_hover_val),
				lerpf(1.0, 1.07, _skip_hover_val),
				lerpf(1.0, 0.98, _skip_hover_val),
				1.0
			)

	# 5. Auto-hide halus pada HUD ketika idle (hanya tulis alpha/visible saat berubah)
	if _skip_hovered:
		_wake_hud(1.5)
	elif not _paused and _hud_timer > 0.0:
		_hud_timer = maxf(0.0, _hud_timer - dt)
	var target_a := 1.0 if (_hud_timer > 0.0 or _paused or _skip_hovered) else 0.0
	if absf(_hud_alpha - target_a) > 0.005:
		var damp := 1.0 - exp(-8.0 * dt)
		_hud_alpha = lerpf(_hud_alpha, target_a, damp)
		if absf(_hud_alpha - target_a) <= 0.005:
			_hud_alpha = target_a
		if _hud:
			_hud.modulate.a = _hud_alpha
			_hud.visible = _hud_alpha > 0.01

func _finish_cutscene(was_skipped: bool) -> void:
	if _finishing:
		return
	_finishing = true
	_paused = false
	if _pause_badge:
		_pause_badge.visible = false
	if _skip_btn:
		_skip_btn.disabled = true
	if was_skipped:
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx("ui_click")

	# A missing stream exits before the HUD and curtain are built. The background is already black.
	if not is_instance_valid(_curtain):
		_advance_after_transition()
		return

	# Fade-out audio + layar hitam secara halus sebelum berpindah ke Peta Nusantara / Babak I
	var fade_dur := 0.42 if was_skipped else 0.35
	var tw := create_tween().set_parallel(true)
	if is_instance_valid(_curtain):
		tw.tween_property(_curtain, "color:a", 1.0, fade_dur).set_trans(Tween.TRANS_SINE)
	if is_instance_valid(_hud):
		tw.tween_property(_hud, "modulate:a", 0.0, fade_dur * 0.7)
	if is_instance_valid(_video) and _video.is_playing():
		tw.tween_property(_video, "volume_db", -50.0, fade_dur).set_trans(Tween.TRANS_SINE)
	if _prolog:
		_prolog.fade_audio(tw, fade_dur)
	await tw.finished

	_release_film_after_fade()

	# Layar sudah hitam penuh oleh _curtain -> transisi instan tanpa jeda hitam ganda agar kartu BAB langsung muncul!
	_advance_after_transition()

func _advance_after_transition() -> void:
	# The first frame can fail before the incoming SceneManager fade has finished.
	while SceneManager.is_transitioning():
		await get_tree().process_frame
		if not is_inside_tree():
			return
	Game.advance_story(true)
