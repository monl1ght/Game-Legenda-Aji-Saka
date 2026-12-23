extends "res://scripts/dialogue/video_cutscene.gd"
## Run this scene directly (F6). It never enters StoryFlow or writes campaign progress.

const Anime := preload("res://scripts/dialogue/amanat_r3.gd")

func _ready() -> void:
	theme = Game.make_theme()
	SceneManager.allow_pause = false
	AudioManager.play_bgm("none", 0.25)
	AudioManager.play_ambient("none")
	_prolog = Anime.new()
	_prolog.finished.connect(_finish_cutscene.bind(false))
	add_child(_prolog)
	_build_cinema_hud()
	_build_pause_badge()
	_hud_timer = 0.0
	_curtain = ColorRect.new()
	_curtain.color = Color(0, 0, 0, 0)
	_curtain.size = Anime.FRAME
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_curtain.z_index = 25
	add_child(_curtain)
	_start_playback.call_deferred()

func _finish_cutscene(_was_skipped: bool) -> void:
	if _finishing:
		return
	_finishing = true
	_skip_btn.disabled = true
	_pause_badge.hide()
	var fade := create_tween().set_parallel()
	fade.tween_property(_curtain, "color:a", 1.0, 0.32)
	_prolog.fade_audio(fade, 0.32)
	await fade.finished
	_prolog.stop()
	Game.go_to_main_menu()
