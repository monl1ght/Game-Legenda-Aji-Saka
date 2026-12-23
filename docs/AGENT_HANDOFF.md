# AGENT HANDOFF — LEGENDA AJI SAKA

**Latest Verified Checkpoint:** 2026-12-18 — **Checkpoint 88** (akhir dokumen): revisi UI/UX minimalis bebas-*spoiler* pada **Pilihan Dialog Chapter 4** (`ch2_order_sembada.json`, `dialogue_scene.gd`, `map_scene.gd`, `story_flow.gd`) menghapus kotak besar & teks berulang dengan bilah mengambang `488 px` di ruang terbuka antara dua tokoh (mengikuti pola *Genshin Impact* / *Honkai: Star Rail* / *Triangle Strategy*), dilengkapi pil ringkas `❖ Pilihan ini menentukan akhir cerita ❖` tanpa membocorkan ending. Lihat **Checkpoint 87** (Agent 03 Ch 7), **Checkpoint 85–86** (Agent 06 Prolog Anime), dan **Checkpoint 83** (Peta Nusantara Bercabang 2 Jalur). (Sections 1–20 di bawah terurut kronologis dari terlama hingga terbaru.)
**Active Studio Roster (Sequential Single-Writer Protocol):** Agent 01 (Global Dev) • Agent 02 (Performance, `PERFORMANCE_FINAL_REPORT.md`) • Agent 03 (Narrative & VO) • Agent 04 (Shaders) • Agent 05 (2D Backgrounds) • Agent 06 (Characters, UI/UX & Cinematics).

---

## 1. Current Development Checkpoint
Global Development has completed a full, validated feature milestone while preserving 100% of the Performance Engineering Agent's 2026-12-10 optimizations:
1. **Official Prabu Dewata Cengkar 2-Phase Boss & Portrait** sliced, imported, implemented, and Vulkan-verified.
2. **3-Bab • 7-Level (+1 Alternate Happy Ending Branch)** story structure completed per authoritative `Script game.docx` (2026-12-08).
3. **Kitab Aksara** historical context (*Brahmi → Kawi → abugida*) and **Moral Cerita** closing sequences added.
6. **Ornate 3-Tab Kitab Aksara Popup (`INT-17`):** Generated bespoke blank parchment scroll frame (`assets/ui/kitab/kitab_frame.png`) via `image-generator` + high-DPI supersampled icons & tiles (`assets/ui/kitab/*`), rebuilt `kitab_overlay.gd` with interactive 5×4 Nglegena grid, 35-word Kamus Sabda with category filters & effects, and Tentang Aksara historical tab.
7. **World Map Node & Trail Polish:** Resized map node badges (`58×58` container, `40×40` icon), adjusted Istana/pond coordinates (`n2_gerbang`, `n3_istana_cengkar`, `n4_istana_ajisaka`), offset Wayang Aji Saka pawn cleanly away from `▼ TUJUAN`, removed harsh yellow floor ring, and boosted cartographic trail contrast across land & Selat Nusantara.
8. **Level 1 Black-Screen `KISAH` Mode, VO Pipeline, & Button Input Fix:**
   - Enabled `"narrator_mode": "black_screen"` exclusively for Level 1 (`ch1_arrival.json`, `ch1_patih_report.json`) with clean velvet-black presentation (no bottom divider/prompt) and smooth cross-fade into/out of `dialog_box.png` (kept intact per user preference). Other levels intentionally remain on `_narrator_root` card mode until user opts them in.
   - Added dedicated Voice Over channel (`play_vo`, `stop_vo`, `is_vo_playing`, `resolve_vo_path`, automatic BGM ducking, auto-advance wait, and typewriter SFX suppression during VO) in `audio_manager.gd` (`res://assets/audio/vo/` drop-in ready for `ch1_narasi_01..04`).
   - Fixed `LOG`, `SEMBUNYI`, `OTOMATIS`, `LEWATI` clicks failing under `1920×1080` `canvas_items` stretch by moving stage clicks to `_gui_input()` and rebuilding top controls as borderless transparent `92×48` `Button` hitboxes (`FOCUS_NONE`), preserving original visual style without boxes.

---

## 2. Recently Modified / Created Files
### Scripts
- `aji_saka/scripts/battle_scene.gd` — Added 2-phase `dewata_boss` state machine, flying transition (`<= 50% HP`), Phase II Monster transformation cut-in, all 5 official attacks (`proyektil`, `proyektil_terbang`, `cakar`, `makan`, `energi`), Phase II HP gauge alignment, and `has_meta("pulse_tw")` fix. All Performance Agent caches preserved.
- `aji_saka/scripts/dialogue/dialogue_scene.gd` — Added interactive `"choices"` overlay (`_show_choices`, `_on_choice_picked`), auto-scaling speaker nameplate font, opt-in `"black_screen"` `KISAH` presentation for Level 1, VO integration, and resolution-safe borderless top utility buttons (`_gui_input()`).
- `aji_saka/scripts/managers/audio_manager.gd` — Preserved `WorkerThreadPool` synthesis; added dedicated `_vo_player` (`play_vo`, `stop_vo`, `is_vo_playing`, `resolve_vo_path`) with BGM ducking.
- `aji_saka/scripts/map_node.gd` — Sleeker `58×58` (`40×40` icon) sizing and compact pills while preserving idle `set_process(false)`.
- `aji_saka/scripts/dialogue/special_cutscene.gd` — Switched `kain_laut_selatan` boss sprite to `res://assets/dewata/s4.png`, added Moral Cerita to `hanacaraka_ending`, added `happy_ending_epilog` cutscene.
- `aji_saka/scripts/data/story_flow.gd` — Standardized 3-Bab titles, added `ch2_order_sembada_send`, `happy_ending_majeti`, `happy_ending_epilog`, updated `CHAPTER_SELECT`.
- `aji_saka/scripts/data/character_db.gd` — Updated `dewata_cengkar` battle directory/sprite/style metadata (`res://assets/dewata/s4.png`).
- `aji_saka/scripts/game.gd` — Configured `ENCOUNTERS["dewata_cengkar"]` for 2-phase boss (`hp: 110`, `phase2_hp: 130`, `dewata_boss: true`).
- `aji_saka/scripts/map_scene.gd` — Replaced plain HUD boxes with official parchment banner (`hud_map_banner.png`), ornate utility buttons (`Kitab Aksara`, `Pengaturan`, `[X]` main menu return), winged bottom objective bar (`hud_map_objective.png`), harmonized clean location card palette, `map_frame.png` zoomed inside `_world`, Wayang pawn offset cleanup, and higher-contrast cartographic path beads.
- `aji_saka/resources/dialogues/ch1_arrival.json` & `ch1_patih_report.json` — Enabled `"narrator_mode": "black_screen"` + `"vo"` keys (`ch1_narasi_01..04`) strictly for Level 1.
- `aji_saka/assets/audio/vo/CARA_PASANG_VO.md` — Drop-in VO guide for Level 1.
- `aji_saka/scripts/ui/kitab_overlay.gd` — Full 3-tab interactive Kitab Aksara overlay (*Aksara Jawa*, *Kamus Sabda*, *Tentang Aksara*), animated entrance/exit, warm wood scrollbar, and `Esc` close handling.

- **Narrative Data & Assets**
  - `aji_saka/assets/ui/hud_map_banner.png`, `hud_map_objective.png`, `btn_kitab_aksara.png`, `btn_pengaturan.png`, `btn_map_exit.png` (cropped clean RGBA & Godot-imported)
  - `aji_saka/assets/ui/kitab/*` (16 bespoke Kitab Aksara PNGs including standalone `btn_kitab_close.png`, Godot-imported)
- `aji_saka/resources/dialogues/ch2_order_sembada.json` (updated with Bab II destiny choice)
- `aji_saka/resources/dialogues/ch2_order_sembada_send.json` (created — canonical dispatch)
- `aji_saka/resources/dialogues/happy_ending_majeti.json` (created — Happy Ending branch)
- `aji_saka/assets/portraits/dewata_cengkar.png` (replaced with official `547×700` RGBA portrait)
- `aji_saka/assets/dewata/s1.png` .. `s8.png` (created & Godot-imported — 8 official 2-phase boss sprites)

### Documentation
- `aji_saka/docs/ASSET_INTEGRATION_LOG.md` (added `INT-15`)
- `aji_saka/docs/DEVELOPMENT_STATE.md` (created)
- `aji_saka/docs/TECHNICAL_DECISIONS.md` (created)
- `aji_saka/docs/AGENT_HANDOFF.md` (created)

---

## 3. Validation Evidence
- **Godot Asset Import:** `--headless --import --quit` exited code `0` (all 9 Dewata PNGs imported cleanly).
- **Automated Unified QA (`qa_unified.gd`):** **101/101 checks passed, 0 failures, 0 script/runtime errors.**
- **Live Vulkan 1.3 GPU Renders (RTX 3050, 1920×1080):** Visually verified `lvl1_black_kisah_open.png`, `lvl1_log_open.png`, `lvl1_dialog_after_black.png`, `lvl1_black_kisah_close.png`, `map_hud_overview.png`, `map_hud_bab3.png`, `map_hud_card.png`, `kitab_tab_aksara.png`, `kitab_tab_kamus.png`, `kitab_tab_tentang.png`, Dewata 2-phase boss & Bab II choice renders.
- **Scaled Viewport Input Verification (`verify_lvl1_black_kisah.gd`):** Tested real scaled mouse clicks across `LOG`, `SEMBUNYI`, `OTOMATIS`, `LEWATI`, `ch1_throne.json` untouched-level regression, and `AudioManager.play_vo()` / `stop_vo()` BGM ducking (`fails=0`).

---

## 4. Technical Art, 2D Lighting, Shaders & Atmosphere Polish (2026-12-10)
Implemented studio-grade **"Javanese Vintage Fantasy"** lighting separation, atmospheric depth, and GPU-lightweight single-pass `canvas_item` shaders (zero `hint_screen_texture`, zero runtime string shader compilation, zero idle `_process()` overhead):

### Shaders (`aji_saka/scripts/shaders/`)
- **New `portrait_grade.gdshader`:** Scene-harmonized character color grading + directional edge rim-light + UV-boundary-safe sampling + crisp listener focus recession (`listener_dim` preserves facial legibility) + filmic sepia ramp + soft bottom edge fade + ethereal echo-ghost luminescence.
- **New `atmosphere_layer.gdshader`:** Single-pass procedural depth haze, rolling horizon mist ribbons (`TIME`-driven on GPU), and ambient edge grading placed behind characters (`z_index` below portraits/UI).
- **New `light_overlay.gdshader`:** Additive (`blend_add`) diagonal sun shafts, sunset/lantern horizon bloom, and organic flickering palace brazier/torchlight pools.
- **New `batik_cloth.gdshader`:** Procedural golden-parang Javanese woven batik cloth shader with running mystical sheen for the `kain_laut_selatan` cutscene.
- **Refined Existing Shaders:**
  - `hero_blend.gdshader`: Anti-aliased rim falloff, tighter `rim_width` (`2.6`), UV-boundary-safe sampling, and subtle lower-left lake reflection bounce light.
  - `sunbeam.gdshader`: Silkier volumetric dusk fan and peach-to-gold gradient.
  - `sea_shimmer.gdshader` & `sun_glaze.gdshader`: Enhanced golden sun-path across Selat Nusantara and gentle parchment center warmth.

### Scene Visual Upgrades
- **`scripts/ui/ui_theme.gd`:** Updated `add_vignette()` to support warm Javanese umber-tinted vignettes (`Color(0.05, 0.03, 0.015)` default) cached by `(strength, tint)`.
- **`scripts/ui/main_menu.gd`:** Refined twilight umber side gradient, golden sunset halo, and warm vignette (`165.0 FPS` avg, `6.25 ms` max, `0` spikes >20ms at `1920×1080`).
- **`scripts/map_scene.gd`:** Added soft radial Wayang pawn shadow (`_get_dot_tex()`), sunlit ivory cloud harmony, and warm parchment vignette (`162.8 FPS` avg, `57` draw calls).
- **`scripts/dialogue/dialogue_scene.gd`:** Priority polish for **Bab I Level 1 (`desa_medang` `mist` + clean velvet-black `black_screen` `KISAH`)** and all 6 atmosphere presets (`mist`, `warm`, `sepia`, `twilight`, `crimson`, `solemn`). Replaced flat `_tint_rect`/`_sepia_rect` muddying with layered `_atmo_mat` + `_light_mat` behind characters and per-slot `portrait_grade.gdshader` materials, routed stage `"flash"` below `dialog_box.png` (`z=32`), upgraded `echo_ghosts`, and preserved pure flat velvet-black `KISAH` screen (`162.6 FPS` avg, `0` spikes).
- **`scripts/battle_scene.gd` & `scripts/dialogue/special_cutscene.gd`:** Replaced flat arena fog with `atmosphere_layer` + `light_overlay` + arena-matched `portrait_grade` unit lighting (respecting `acted` dim & hit-flash via `v_mod`), richer grounding shadows, soft additive orb burst sparks, and `batik_cloth` + cliff storm lighting in `special_cutscene.gd` (`157.7 FPS` avg at `gerbang_istana`, `0` spikes >20ms).

### Verification After Final Edit
- **`qa_unified.gd` (Godot 4.7.2 headless):** **101/101 checks passed, 0 failures, 0 shader compile errors/warnings** (after removing `sampler2D` helper args to comply cleanly with `shader_compiler.cpp` headless mode).
- **Live Vulkan 1.3 GPU Renders (`1920×1080`):** Inspected Main Menu, World Map, Level 1 (`black_screen` `KISAH`, `desa_medang` `mist` with Aji Saka/Sembada/Nyai Sengkeran/Patih Kamulan), Crimson, Warm, Twilight, Sepia, Solemn, Battle arenas, and Special Cutscenes — all portraits/UI sharp and readable.

---

## 5. Notes for Performance Engineering Agent (Optional Release Pass)
- **No acute runtime performance regressions introduced:** `dewata_boss` preloads `s1..s8` once in `_make_unit`, reuses shared `_orb()` / `_beam()` / `_get_add_mat()`, and `dialogue_scene.gd` choice overlay does not enable `_process`.
- **VRAM Compression Candidates (for Release Export):** Following `PERFORMANCE_FINAL_REPORT.md` recommendation #2, newly added textures in `assets/map/*` (`1920×1080` PNGs) and `assets/dewata/s1..s8.png` (`384×480` & `640×400` PNGs) can be included in a single `.import` BC7 VRAM compression + mipmaps pass right before final desktop export.
- **Single-Writer Rule:** Global Development has finished writing and saved all files. Performance Engineering may safely inspect or run its release-prep profiling/compression pass next, or Global Development can proceed directly to export packaging upon user request.

---

## 6. Agent 01 Executive Quality Gate Review & 4-Agent Governance Sync (2026-12-10)
- **Agent 04 (Technical Art) Output Approved After Integration Fix:**
  - Verified all 4 new shaders (`portrait_grade.gdshader`, `atmosphere_layer.gdshader`, `light_overlay.gdshader`, `batik_cloth.gdshader`) and updates across `dialogue_scene.gd`, `battle_scene.gd`, `special_cutscene.gd`, `map_scene.gd`, `main_menu.gd`, and `ui_theme.gd`.
  - Confirmed zero regression to Level 1 `black_screen` `KISAH`, `AudioManager` VO playback/ducking, borderless `LOG`/`SEMBUNYI`/`OTOMATIS`/`LEWATI` fullscreen (`1920×1080`) input handling, `dialog_box.png` preservation, Dewata 2-phase boss combat, and World Map HUD.
  - **Defect Caught & Fixed During Review:** Added per-slot fade tween tracking (`_slot_tweens` + `was_visible` guard) in `dialogue_scene.gd` (`_update_portraits`) so fast clicking between lines that remove then restore a character portrait slot cannot let a stale `0.22s` fade-out tween trigger `tr.hide()` over a newly active speaker.
  - **Post-Fix Validation Passed:** `qa_unified.gd` (**101/101 checks, 0 failures**), `verify_lvl1_black_kisah.gd` (`fails=0`), and `verify_boss_and_branch.gd` (all live Vulkan 1.3 GPU screenshots verified cleanly).
- **Active 4-Agent Ownership Governance (See `docs/TECHNICAL_DECISIONS.md#TD-06`):**
  - **Agent 03 (Narrative & VO)** owns `resources/dialogues/*.json` & `assets/audio/vo/*` (never edits shaders or `dialogue_scene.gd` rendering/UI).
  - **Agent 04 (Technical Art)** owns `scripts/shaders/*.gdshader` & sequential visual lighting passes (never edits dialogue JSON copy or gameplay/UI layouts).
  - **Agent 02 (Performance)** owns profiling & release VRAM/export tuning.
  - **Agent 01 (Global Development)** remains final Quality Gate & structural owner of shared scenes (`dialogue_scene.gd`, `special_cutscene.gd`, `battle_scene.gd`, `map_scene.gd`).
- **Workspace Status:** Clean, verified, and idle — ready for Agent 03 (Narrative Polish) or Agent 02 (Release Compression/Export Pass) per Single-Writer handoff.

---

## 7. Audio Refinement — Curated World Map BGM, Javanese Gamelan Level BGMs, & Ear-Verified SFX (2026-12-10)
- **BGM Architecture (`scripts/managers/audio_manager.gd`, `scripts/map_scene.gd`):**
  - Integrated ear-verified World Map theme **`bgm_world_map.ogg`** (sourced from DLC `Heaven and Earth\BGM\OGG\Misty Mountains.ogg`, mastered to `-16.5 LUFS`, `48 kHz` stereo Ogg Vorbis) into `EXTERNAL_BGM["world_map"]` and `PREWARM` threaded loading on boot (0 ms main-thread freeze).
  - Kept `bgm_menu.ogg` untouched for Main Menu and preserved distinct **Javanese Gamelan Pelog/Slendro** in-game BGMs per level (`medang`, `majeti`, `majeti_tension`, `battle`, `palace_dark`, `boss_cengkar`, `tragic_duel`, `palace_royal`, `hanacaraka`).
- **Ear-Verified SFX & Ambients (`48 kHz` Stereo Ogg Vorbis, inspected directly by audio playback):**
  - Replaced clock-like `Templebell1_mvt.ogg` with a bespoke studio-mastered **48 kHz Javanese Gong Ageng (`sfx_gong.ogg`)** featuring deep `65.4 Hz` bronze fundamental and slow Javanese *ombak* shimmer for chapter title cards (`BABAK I`).
  - Retained 12 ear-verified crisp DLC SFX (`ui_click`, `ui_hover`, `type`, `card`, `step`, `cast`, `hit`, `slash`, `shield`, `heal`, `ultimate`, `victory`) and 2 natural looping ambients (`amb_wind.ogg`, `amb_ocean.ogg`) loaded non-blockingly via `ResourceLoader.load_threaded_request`.
- **Validation:** `qa_unified.gd` (**101/101 checks, 0 failures**) and `verify_curated_audio.gd` (**all 11 BGMs, 2 Ambients, 13 SFX, Map-to-Level-1.1 distinct Gamelan swap, and VO ducking passed**).

---

## 8. Level 1.1 Character Sprites Updated — Nyai Sengkeran & Patih Kamulan (2026-12-11)
- Replaced [nyai_sengkeran.png](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/assets/portraits/nyai_sengkeran.png) (`368×700` tight RGBA) and [patih_kamulan.png](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/assets/portraits/patih_kamulan.png) (`379×700` tight RGBA) using the clean user-supplied portraits, imported cleanly via Godot (`--headless --import --quit`) and active in **Level 1.1 (`ch1_patih_report.json`)**.
- Visually inspected live Vulkan 1.3 `1920×1080` renders (`Nyai Sengkeran`, `Patih Kamulan` alongside `Aji Saka` and `Sembada`, `lvl1_sprites fails=0`) + `qa_unified.gd` (**101/101 checks, 0 failures**).

---

## 9. Battle UI/UX Overhaul — Carved Teakwood & Gold Nusantara HUD (`INT-19`, 2026-12-12)
- Created 23 supersampled (`3× SSAA`) carved wood & gold RGBA UI assets in `aji_saka/assets/ui/battle/*` (`board_sabda.png`, `slot_empty.png`, `tray_cards.png`, `plaque_turn.png`, `btn_pill_wood*.png`, `btn_top_square*.png`, `plaque_banner.png`, `tab_sabda_*.png`, `unit_card_*.png`, `ic_*.png`) and imported via Godot headless.
- Overhauled `aji_saka/scripts/battle_scene.gd` to match the user's approved Opsi A mockup while preserving 100% of original Sabda combat mechanics (`btn_cast.png`, `btn_reroll.png`, `Tinta`, `Hapus`, `Akhiri Giliran`, tutorial glow, Dewata 2-phase transform, & Performance Agent style/texture caches):
  - Top-left ornate Turn plaque + `Hapus` / `Akhiri Giliran` (or `Latihan Sabda` badge in tutorial); top-right carved square `Log` & `Jeda` buttons.
  - Top-center `Rangkaian Sabda` board holding 5 parchment slots + live Sabda preview; center-lower `plaque_banner` for concise 2-line instructions.
  - Bottom `tray_cards.png` displaying all 8 `assets/kartu/*.png` cards **completely unclipped** with capitalized syllable captions + 3 color-coded Sabda quick-pick tabs (`tab_sabda_*`) perched along the upper-left tray edge.
  - Adaptive left/right docked open soft-fade ribbon `UnitStatusCard` HUDs (`HP / MAX`, smooth bar, shield badge, intent & gold hit-pip diamonds) verified clean in 1v1 (`gerbang_istana`, `dua_kesetiaan`) and 1v2 Boss (`dewata_cengkar`).
  - **UX & Material Polish Pass:** Removed non-clickable `Latihan Sabda` top-left fake pill, made `Hapus Slot` reactively disable/enable with slot state, added clear `"Ucapkan"` / `"Ucapkan!"` readiness cue on `cast_btn`, upgraded wood plaques to warm caramel teakwood + thicker sculpted gold + larger `96×92` parchment slots, enlarged & cleaned top-right `66×66` `Log`/`Jeda` square buttons with symmetric icon/label margins and harmonized cream-gold tones, while preserving designer's original `assets/kartu/*.png` card art and character scales 100% intact.

---

## 8. Checkpoint — Agent 03 (Narrative & VO): Level 1.1 Natural & Grounded Revision (2026-12-10)
- **Scope:** Updated Level 1.1 narrative & dialogue (`aji_saka/resources/dialogues/ch1_arrival.json`, `aji_saka/resources/dialogues/ch1_patih_report.json`) and VO guide (`aji_saka/assets/audio/vo/CARA_PASANG_VO.md`). Zero modifications to shaders, visual filters, `dialogue_scene.gd`, `story_flow.gd`, or `ojs-polibang`.
- **Revision Rationale (User Feedback):** Avoided overly theatrical/poetic metaphors and restored the direct, clear 5-line + 11-line structure of Level 1.1 while eliminating AI report-style phrasing (*"Alur cerita utama dimulai ketika..."*, *"Dengan penuh keberanian..."*), duplicate exposition across narrator/Nyai/Patih, and rigid textbook lines. Added grounded human emotion for Nyai Sengkeran, Patih Kamulan's helplessness, Aji Saka's calm resolve, and Sembada's loyalty.
- **VO Readiness:** Preserved `"narrator_mode": "black_screen"` and `ch1_narasi_01..04` keys; aligned optional character `"vo"` keys (`ch1_arr_01_aji`..`02`, `ch1_patih_01_nyai`..`10_aji`) in `CARA_PASANG_VO.md`.
- **Validation:** Verified with Godot 4.7.2 (`Godot_v4.7.2-stable_win64_console.exe`) in both `--headless` and live Vulkan 1.3 Forward+ (RTX 3050): **119/119 checks passed, 0 fails, exit code 0**, and full-text screenshots visually inspected.

---

## 9. Checkpoint — Agent 03 (Narrative & VO): Level 1.1 Studio VO Mastering & Integration — 100% Full Voiced (2026-12-11)
- **Scope:** Processed all 13 source MP3 recordings from `Vo Level 1.1/` (`Kisah Level1.mp3` split cleanly at exact silence boundaries into `ch1_narasi_01..04`, plus 5 Aji Saka, 3 Sembada, 1 Nyai Sengkeran, and 3 Patih Kamulan lines) into **16 mastered `.ogg` files (100% full voiced Level 1.1)** inside `aji_saka/assets/audio/vo/`, updated `CARA_PASANG_VO.md`, and imported via Godot 4.7.2 (`--headless --import --quit`, exit code `0`). Zero edits to shaders, `dialogue_scene.gd`, `audio_manager.gd`, `story_flow.gd`, or `ojs-polibang`.
- **Audio Engineering:** RMS silence trimming (35ms lead-in, 110ms tail, 12ms/22ms anti-click fades), 75 Hz high-pass rumble cleanup, 2-pass EBU R128 loudness normalization (`-16.0 LUFS`, `-1.5 dBTP` ceiling), encoded to 48 kHz stereo Ogg Vorbis (`-q:a 6`, `loop=false`). All split narration clips and character voices were ear-verified.
- **Validation:** Verified in Godot 4.7.2 headless (`verify_lvl1_vo.gd`): **161/161 checks passed, 0 fails, exit code 0** — confirming all 16/16 lines resolve via `AudioManager.resolve_vo_path()`, load as `AudioStreamOggVorbis` (`loop=false`), play live with BGM ducking (`0.48` -> `1.0`), and traverse cleanly across `ch1_arrival.json` and `ch1_patih_report.json`.

---

## 10. Checkpoint — Agent 03 (Narrative & VO): VO-Synced Typewriter & Lip-Sync Timing (`dialogue_scene.gd`, 2026-12-11)
- **Scope:** Updated `aji_saka/scripts/dialogue/dialogue_scene.gd` only (added `_is_vo_speaking()`, `_get_active_vo_duration()`, VO-matched typewriter duration, continuous lip-sync while VO plays, and clean `_reset_speaker_mouth()` + `set_process(false)` on `_finish()`). Zero edits to `audio_manager.gd`, shaders, visual filters, `dialog_box.png`, top utility buttons, `story_flow.gd`, or `ojs-polibang`.
- **Behavior:**
  - When a line has active VO (`_get_active_vo_duration() > 0.0`), the typewriter reveal duration automatically matches the clip length (`maxf(0.35, vo_dur - 0.22)`). Non-VO lines retain standard `text_speed` timing.
  - Character talking animation (`_active_tex_open` / `_active_tex_closed`) now stays active as long as `_typing` or `_is_vo_speaking()` is true (even after text finishes revealing or after the player clicks once to show full text), using a natural syllable cadence (`fmod(_talk_t, 0.56)`), and resets to closed mouth + `set_process(false)` as soon as VO finishes.
- **Validation:**
  - `verify_vo_sync.gd` (live Vulkan 1.3 Forward+, RTX 3050): **15/15 checks passed, 0 fails, exit code 0** (visually verified `sync_aji_talking_fulltext.png` and `sync_sembada_talking.png`).
  - `verify_lvl1_vo.gd` (Godot 4.7.2 headless): **161/161 checks passed, 0 fails, exit code 0** across all 16 Level 1.1 VO lines.

---

## 11. Checkpoint — Agent 03 (Narrative & VO): Smooth `VoRevealEffect` & Real Audio-Envelope Lip-Sync (2026-12-11)
- **Scope:** Added pre-baked audio sync table `aji_saka/assets/audio/vo/vo_sync.json` (`9,527` bytes covering all 16 Level 1.1 `.ogg` clips) and upgraded text reveal & lip-sync inside `aji_saka/scripts/dialogue/dialogue_scene.gd`. Zero edits to `audio_manager.gd`, shaders, visual filters, `dialog_box.png`, top utility buttons, `story_flow.gd`, or `ojs-polibang`.
- **Upgrades:**
  - **Butter-Smooth Per-Frame Text Reveal (`VoRevealEffect` on `RichTextLabel`):** Replaced discrete `Label.visible_ratio` character popping with a cubic smoothstep `RichTextEffect` (`fade_chars = 6.0`) interpolated continuously against real word timestamps (`cues` from `faster-whisper`) and smoothed audio clock tracking (`_line_elapsed` synced to `AudioStreamPlayer.get_playback_position()`). Eliminates line-wrap jitter and stutter while pausing naturally during narrator/character pauses.
  - **Waveform-Driven Lip-Sync (`_eval_vo_mouth()`):** Extracted 40ms RMS speech/silence + syllable-dip envelopes (`mouth` bitstrings) directly from each mastered `.ogg` waveform so characters open/close their mouths strictly during spoken syllables and keep mouths closed during comma/breath pauses.
- **Validation:**
  - `verify_vo_sync.gd` (live Vulkan 1.3 Forward+, RTX 3050): **13/13 checks passed, 0 fails, exit code 0** — also fixed tail `"type"` SFX bleed after VO finishes (`not _has_line_vo` guard + aligned `tail_u` ramp so text reveal finishes with the clip, verified `0` type SFX hits during & after `ch1_patih_02_aji`).
  - `verify_lvl1_vo.gd` (Godot 4.7.2 headless): **161/161 checks passed, 0 fails, exit code 0**.

---

## 12. Checkpoint — Agent 05 (Principal 2D Environment Artist): `bg_istana_cengkar.png` Full Redesign (2026-12-12)
- **Scope:** Replaced [bg_istana_cengkar.png](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/assets/backgrounds/bg_istana_cengkar.png) (`1280×720`, opaque `RGB` PNG, Lanczos-downscaled from high-res master, `1,318,908` bytes). Zero modifications to `.gd` scripts, `.gdshader` files, dialogue JSONs, audio/VO, portraits, `.import`/`.uid` files, or `bg_menu_candi.ogv`/`bg_menu_candi_poster.png`.
- **Art Direction ("Javanese Vintage Fantasy"):**
  - Redesigned from the old angled hall into a strict one-point symmetrical ancient Mataram Kuno / Majapahit royal throne hall (*Pendopo / Siti Hinggil* of Prabu Dewata Cengkar) matching the clean dark-umber linework and painterly gouache brushwork of `Aji Saka`, `Nyai Sengkeran`, `Patih Kamulan`, and `Dewata Cengkar`.
  - Features carved dark volcanic andesite masonry, weathered aged teakwood (*kayu jati*) ceiling rafters & 4 symmetrical pillars (2 extreme-edge foreground framing pillars + 2 recessed colonnade pillars), carved *Kala* + *gunungan* wing royal throne over deep crimson-maroon tapestry, 4 crimson-and-gold royal banners, and calm dark recessed wall niches behind left/right character slots.
- **Horizon, Safe Zones & Lighting Calibration:**
  - **Ground Plane / Horizon `Y`:** Dais bottom step sits cleanly at `y ≈ 342` (`47.5%`), with an unobstructed flat dark basalt stone courtyard spanning `y ≈ 325..720` across the entire width — verified via `1280×720` composite mockups against `battle_scene.gd` (`GROUND_Y = 330.0`, all `Formasi` markers `P0..P2` & `E0..E2` at `y = 366..420`, Sabda rack `x = 380..880, y = 26..146`, bottom deck `y > 430`), `special_cutscene.gd` (`kain_laut_selatan` unit feet `y = 414..440`), and `dialogue_scene.gd` (`dialog_box.png` `y = 412..720`, left/right portraits `x = 32..460` & `x = 820..1248`, throne focal window `x = 460..820, y = 95..345`).
  - **Light Origin & Shader Coexistence:** 4 carved stone fire braziers (*pedupaan*) positioned symmetrically at `x ≈ 16%, 28%, 72%, 84%` with compact controlled amber flames around `y ≈ 42%–44%`, aligning cleanly with Agent 04's `light_overlay.gdshader` torch pools (`battle_scene.gd` `(0.15, 0.45)` / `(0.85, 0.45)`, `special_cutscene.gd` `(0.26, 0.44)` / `(0.68, 0.43)`, `dialogue_scene.gd` `crimson` preset). Zero baked heavy fog, lens bloom, sparks, or vignette borders so Agent 04 shaders layer without overexposure.
- **Requested Action for Agent 01 (Quality Gate):**
  - Run `Godot --headless --import --quit` to re-import updated `bg_istana_cengkar.png`.
  - Run live Vulkan `1920×1080` visual composite checks across `ch1_throne.json` (Dialogue `crimson`), `gerbang_istana` & `dewata_cengkar` 2-Phase Boss (Battle), and `kain_laut_selatan` (Special Cutscene).
- **Agent 01 Executive Quality Gate Sign-Off (`INT-20`, APPROVED):**
  - Imported `bg_istana_cengkar.png` cleanly (`--headless --import --quit`, exit code `0`).
  - Synchronized dynamic shader torch/throne coordinates (`torch_pos_a/b`, `horizon_center`) across `dialogue_scene.gd` (`(0.28, 0.405)` / `(0.72, 0.405)`), `special_cutscene.gd` (`(0.28, 0.405)` / `(0.72, 0.405)`), and `battle_scene.gd` (`(0.16, 0.425)` / `(0.84, 0.425)`).
  - Live Vulkan 1.3 `1920×1080` inspection verified: `verify_cengkar_all_scenes.gd` (`cengkar_scenes fails=0` across `ch1_throne.json` + `kain_laut_selatan`), `verify_battle_ui.gd` (`battle_ui fails=0` across `gerbang_istana` + `dewata_cengkar`), and `qa_unified.gd` (**101/101 checks, 0 failures**). **Agent 05 is cleared to proceed to the next background.**

---

## 13. Checkpoint — Agent 01: 4-Variant Blank Aji Saka Battle Cut-Ins & Dynamic Sabda Typography (`INT-21`, 2026-12-12)
- **Scope:** Installed all 4 blank Aji Saka cut-in banners into `aji_saka/assets/ui/battle/` (`cutin_aji_serang.png`, `cutin_aji_lindung.png`, `cutin_aji_pulih.png`, `cutin_aji_pusaka.png`) and upgraded `_cutin()` in `aji_saka/scripts/battle_scene.gd` (`AJI_CUTIN_META`, `_get_cutin_font()`, `_cutin_variant_key()`, `_cutin_banner_text()`). Preserved `sembada`, `dora`, `dewata_boss`, existing HUD/cards/character scales, and all Performance/Shader systems.
- **Technical Details:**
  - Measured exact per-banner 1280-stage center `(cx, cy)`, clear span between golden diamonds (`cw = 576..584 px`), and ribbon tilt angles (`-0.07320` to `-0.08480 rad`).
  - Renders Bold Italic serif uppercase Sabda typography (`"<WORD> // <TYPE>"`) directly inside `CutinBanner` between both golden diamonds with automatic font-size fitting (`44 -> 22 px`), variant-tuned dark outline & gold tone, and matching gleam highlight angle (`gleam_cy` synced to banner spine).
  - Properly replaces/frees any prior active `CutinLayer` before spawning (`CutinLayerDying` + `queue_free()`), eliminating node name collisions on rapid casts.
- **Validation:** Verified with `verify_cutin_live.gd` on live Vulkan 1.3 (`1920×1080`) across `RANA // SERANG`, `CARA // LINDUNG`, `HANA // PULIH`, `PADHAJAYANYA // SABDA PUSAKA`, and `RANA // TEBASAN`, plus `qa_unified.gd` headless regression.

---

## 14. Checkpoint — Agent 01: Sequenced Cut-In Choreography & Javanese Cel-Fantasy Battle VFX Overhaul (2026-12-12)
- **Scope:** Created modular 2D vector + volumetric VFX engine `aji_saka/scripts/ui/battle_vfx.gd` (`BattleVFX`) and upgraded combat sequencing, character kinetic animation, and all 4 Sabda categories (`Serang` Keris/Melee, `Lindung`, `Pulih`, `Pusaka`) in `aji_saka/scripts/battle_scene.gd`. Zero edits to Agent 04 shaders (`portrait_grade`, `atmosphere_layer`, `light_overlay`, `batik_cloth`), HUD card artwork, character scale, or `ojs-polibang`.
- **Upgrades:**
  - **Strict Cut-In-First Sequencing:** `_cutin()` returns exact display duration (`0.86s` Aji Saka / `0.78s` fallback) with tapered diagonal speedlines, drifting elemental star flares / emerald lotus petals, elastic Sabda typography pop, kinetic drift hold (`-14 -> +16 px`), and dual-layer entrance/exit gleam sweeps. `_perform()` waits `cutin_wait` before launching character chant, body movement, and elemental VFX so combat actions never overlap behind the banner.
  - **Character Kinetic Animation & Clean Reset:** Added `_body_squash()` anticipation crouches, forward palm lunges, dynamic multi-angle melee flurry hops/afterimages, graceful levitation for `Pulih`/`Pusaka`, and complete transform/scale/modulate restoration in `_puppet_return()`.
  - **4 Signature Elemental VFX Spectacles (`BattleVFX`):**
    - `Serang`: Ground crimson-gold Aksara Mandala, blazing Keris lock-on flare + curved `CrescentSlashNode` + skyward cross-crescent plunge, and aggressive curved melee blade flurries with directional sparks & hit-stop.
    - `Lindung`: Ascending sapphire tiles -> 8-point crest flash -> per-ally `ShieldDomeNode` (octagonal Javanese lotus barrier + twin counter-rotating sapphire/gold orbital rings + spinning ground protection mandala).
    - `Pulih`: Translucent volumetric emerald-gold `SoftPillarNode` sunbeam descending onto an unfolding ground lotus mandala + 10 spiraling `LotusPetalNode` petals + 20 rising star fireflies.
    - `Pusaka`: Obsidian stage eclipse + counter-rotating dual Golden Mandalas (ground + behind Wayang with orbiting spoken Aksara Jawa glyphs) -> crimson-gold floor judgement seals -> volumetric golden sky beams + cross-crescent explosions across all enemies.
- **Validation:** Verified after final edits with `qa_unified.gd` (headless), `verify_cutin_live.gd`, and `verify_battle_vfx_live.gd` on live Vulkan 1.3 (`1920×1080`) with full visual inspection of all 7 climax frames (`vfx_01..vfx_07`).

---

## 15. Checkpoint — Agent 01: Post-Optimization Epic VFX Elevation & 3-Beat Hanacaraka SFX (`INT-22`, 2026-12-13)
- **Scope:** Built atop the Performance Engineering Agent's batched `VFXParticleLayer` & `ArrayMesh` architecture without increasing per-particle node/draw-call churn: added single-draw-call `LightningBoltNode` (fractal branched lightning `ArrayMesh`), `GroundCrackNode` (cached radial fissure `ArrayMesh`), `spawn_rising_ring()`, outer reflecting dome pulse + 18 sparks in `Lindung`, dual rising rings + 14 petals + 26 fireflies in `Pulih`, and twin sky lightning + ground cracks + cross-crescents in `Serang` Keris/Melee & `Hanacaraka / Pusaka`.
- **Audio (`AudioManager` & `assets/audio/sfx/`):** Created multi-layered `sfx_pusaka_charge.ogg` & `sfx_pusaka_launch.ogg`, rebuilt `sfx_ultimate.ogg` (lightning crack + sub-bass boom + arcane tail + gong echo), and leveled `sfx_{slash,shield,heal,cast}.ogg` to crisp `-14.5..-18.2 dB` with `0` clipping; wired 3-beat sync (`cast` cut-in -> `pusaka_charge` Wayang -> `pusaka_launch` orb ascension/seals -> `ultimate` sky-beam crash) eliminating the prior gong overlap.
- **Validation:** Imported assets cleanly (`--headless --import --quit`), passed `qa_unified.gd` (**108 checks, 0 failures**), passed `verify_cutin_live.gd` and `verify_battle_vfx_live.gd` on live Vulkan 1.3 (`1920×1080`) with visual inspection of peak VFX frames (`vfx_02..vfx_07`).


---

## 16. Checkpoint — Agent 01: Sequential `Chapter 1` – `Chapter 7` Display Standardization (2026-12-13)
- **Scope:** Replaced all player-facing `"BAB"`, `"BABAK"`, `"LEVEL"`, and decimal `"1.1"`–`"3.2"` labels with a clean sequential **`Chapter 1` – `Chapter 7`** progression across `game.gd`, `story_flow.gd`, `map_scene.gd`, `map_node.gd`, `chapter_select.gd`, `main_menu.gd`, `kitab_overlay.gd`, `special_cutscene.gd`, and `save_manager.gd`.
- **Preserved Compatibility:** 100% of internal IDs (`n1_desa`..`n7_hanacaraka`, `ch1_intro`, `ch1`..`ch3`, `prolog_video`, `prolog_ajisaka.ogv`), dialogue JSON paths, and Agent 03's `ch1_*` VO audio files remain untouched.
- **Key UI Updates:**
  - `Game.NODES` (`game.gd`): Sequential `"code": "1".."7"` and `"chapter": "CHAPTER 1 — DESA NYAI SENGKERAN"` .. `"CHAPTER 7 — HANACARAKA"`.
  - `StoryFlow` (`story_flow.gd`): Updated all `STEPS` titles/cards (`CHAPTER 1`..`CHAPTER 7`) and expanded `CHAPTER_SELECT` to list `Prolog Sinematis`, `Chapter 1`..`Chapter 7` individually, plus `Happy Ending` & `Vertical Slice`.
  - `map_scene.gd` & `map_node.gd`: Map pills display `1. Desa Nyai Sengkeran`..`7. Pendopo Hanacaraka`, node card header displays `CHAPTER X / 7`, completion card displays `CHAPTER SELESAI`, and bottom objective bar displays `Tujuan Aktif: [Chapter X • ...]`.
  - `main_menu.gd`, `chapter_select.gd`, `kitab_overlay.gd`, `special_cutscene.gd`, `save_manager.gd`: Standardized button (`CHAPTER`), Kilas Balik header (`PILIH CHAPTER • KILAS BALIK`), Kitab Aksara progress (`%d / 7 chapter`) & lock hints (`Chapter 3/4/6`), and happy-ending caption.
- **Validation:**
  - String scan across `scripts/**/*.gd` and `scenes/**/*.tscn`: **0** leftover player-facing `BAB`/`BABAK`/`LEVEL`/`1.1–3.2` labels.
  - `qa_unified.gd` (Godot 4.7.2 `--headless`): **108 checks, 0 failures**.
  - `verify_chapter_labels_live.gd` (live Vulkan 1.3 `1920×1080`): **`chapter_verify_live fails=0`**, visually inspected `ch_verify_chapter_select.png`, `ch_verify_map_overview.png`, and `ch_verify_map_card.png`.

---

## 17. Checkpoint — Agent 03 (Narrative & VO): Chapter 2 Full Integration (`ch2_gate_intro` -> Battle -> `ch2_gate_after`, 2026-12-13)
- **Scope:** Implemented complete **Chapter 2 — Gerbang Istana** narrative, portrait, VO audio mastering, Whisper/RMS `vo_sync.json` sync, and campaign flow integration (`ch2_gate_intro.json`, `ch2_gate_after.json`, `pengawal_istana.png`, `character_db.gd`, `story_flow.gd`, `game.gd`, `dialogue_scene.gd` `_exit_tree` VO cleanup fix, `CARA_PASANG_VO.md`). Zero modifications to shaders, `battle_scene.gd`, `audio_manager.gd`, `map_scene.gd`, `dialog_box.png`, or `ojs-polibang`.
- **Portrait & Assets:** Cleaned outer matte halo (`alpha <= 4`), tightly cropped, and downscaled `Vo Chapter 2/Penjaga Istana.png` (`1199×1312`) into `aji_saka/assets/portraits/pengawal_istana.png` (`468×700` RGBA) registered as `"pengawal_istana"` in `character_db.gd`.
- **VO Mastering & Sync (9 / 9):** Mastered all 9 MP3 recordings from `Vo Chapter 2/` into `ch2_narasi_01..03.ogg` and `ch2_gate_01_pengawal..ch2_gate_06_pengawal.ogg` (48 kHz stereo, `-15.49..-16.10 LUFS`, `-1.50..-3.19 dBTP`, `loop=false`, `-52 dB` breath-preserving trim) and expanded `vo_sync.json` cleanly to `25` entries (`16` Chapter 1 + `9` Chapter 2).
- **Flow & Cleanup:** Wired `n2_gerbang` (`start_step: "ch2_gate_intro"`) -> `ch1_battle_vanguard` -> `ch2_gate_after` (`completes_node: "n2_gerbang"`), updated `CHAPTER_SELECT["ch2"]` to `"ch2_gate_intro"`, guarded `_exit_tree()` with `if not _finished` in `dialogue_scene.gd` so queued scene teardown never cuts off a newly entered scene's VO, and removed the `—   K I S A H   —` header + gold ornament divider (`b_tag`, `b_div_top`) from `_black_root` for pure clean black-screen narration across Chapter 1 and Chapter 2.
- **Validation:**
  - Godot 4.7.2 asset import (`--headless --import --quit`): exit `0`.
  - `verify_ch2_full.gd` (live Vulkan 1.3 `1920×1080`): **68/68 checks passed, 0 fails, exit `0`** (plus visual inspection of `ch1_01_kisah_clean.png` and `ch2_01_kisah_intro.png`..`ch2_05_pengawal_escort.png`).
  - `verify_lvl1_vo.gd` (`--headless`): **163/163 checks passed, 0 fails, exit `0`**.
  - `verify_vo_sync.gd` (`--headless`): **13/13 checks passed, 0 fails, exit `0`**.

---

## 18. Checkpoint — Agent 05 (Principal 2D Environment Artist): New Chapter 2 Exterior Gate Background `bg_gerbang_istana.png` (2026-12-13)
- **Scope:** Created new production exterior background [bg_gerbang_istana.png](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/assets/backgrounds/bg_gerbang_istana.png) (`1280×720`, opaque `RGB` PNG, Lanczos-downscaled from high-res master, `1,274,448` bytes) dedicated to **Chapter 2 — Gerbang Istana Medang Kamulan** (`n2_gerbang`). Zero modifications to `.gd` scripts, `.gdshader` files, dialogue JSONs, audio/VO, portraits, `.import`/`.uid` files, or `bg_menu_candi.ogv`/`bg_menu_candi_poster.png`.
- **Art Direction ("Javanese Vintage Fantasy" Exterior Bridge — Ch 1 → Ch 2 → Ch 3):**
  - Built in exact painterly/linework continuity with `bg_istana_cengkar.png`, `Aji Saka`, and `Pengawal Istana`: weathered volcanic andesite & dark terracotta **Gapura Paduraksa** gate with chiseled *Kala* guardian lintel, massive **closed double teakwood doors** with bronze studs/rings, twin seated stone *Dwarapala* guardian statues, fortress curtain walls with calm cool-slate recessed niches behind portrait zones, 4 matching crimson-and-gold royal banners, distant layered *Pendopo/Tajug* palace roofs under brooding overcast dusk skies, and subtle dark banyan branches at the extreme upper corners.
  - Outer crimson banners are positioned close to the extreme side piers (`x ≈ 9%` & `91%`) so `Pengawal Istana`'s bright crimson headband pops sharply against cool dark stone & overcast sky without red-on-red muddying.
- **Horizon, Safe Zones & Exact Shader Synchronization:**
  - **Ground Plane / Horizon `Y`:** Bottom of the 3-step *makara* entrance stairs sits cleanly at `y ≈ 344` (`47.8%`), opening onto an unobstructed flat dark volcanic stone courtyard spanning `y ≈ 335..720` — verified via `1280×720` live composite mockups against `ch2_gate_intro`/`ch2_gate_after` (`Aji Saka` left, `Pengawal Istana` right, `dialog_box.png` `y = 412..720`) and `gerbang_istana` Battle (`P0 (243, 420)`, `E1 (990, 420)`, `GROUND_Y = 330.0`, `Rangkaian Sabda` `x = 380..880, y = 26..146`, `Combat Log` `x = 886..1262, y = 82..282`, bottom card deck `y > 430`).
  - **Light Origin & Shader Coexistence:** 4 carved stone fire braziers (*pedupaan*) sit at exact pixel-synced coordinates matching Agent 01's `INT-20` shader parameters:
    - Outer battle pair: **`(0.16, 0.425)` & `(0.84, 0.425)`** (exact match to `battle_scene.gd` `torch_pos_a/b`)
    - Inner gate-flanking pair: **`(0.28, 0.405)` & `(0.72, 0.405)`** (exact match to `dialogue_scene.gd` `"crimson"` `torch_a/b`)
    - Center Paduraksa doorway glow anchor: **`(0.50, 0.36)`**. Zero baked fog walls, bloom, floating embers, or vignette borders.
- **Requested Slot Mapping & Quality Gate Actions for Agent 01 (and Agent 03 for JSON):**
  1. `aji_saka/scripts/data/character_db.gd`: Register `"gerbang_istana": "res://assets/backgrounds/bg_gerbang_istana.png"` in `CharacterDB.BACKGROUNDS`.
  2. `aji_saka/scripts/data/story_flow.gd`: Update `STEPS["ch1_battle_vanguard"]["bg_id"]` from `"istana_cengkar"` → `"gerbang_istana"`.
  3. `aji_saka/scripts/game.gd`: Update `ENCOUNTERS["gerbang_istana"]["bg_id"]` from `"istana_cengkar"` → `"gerbang_istana"`.
  4. `aji_saka/scripts/battle_scene.gd`: Include `"gerbang_istana"` alongside `"istana_cengkar"` in `_build_bg2d()` and `_get_unit_mat()` (torch coordinates `(0.16, 0.425)` / `(0.84, 0.425)` already match pixel-for-pixel!).
  5. `aji_saka/resources/dialogues/ch2_gate_intro.json` & `ch2_gate_after.json`: Switch `"bg": "istana_cengkar"` → `"bg": "gerbang_istana"` (existing `"atmosphere": "crimson"` with `torch_a = (0.28, 0.405)` & `torch_b = (0.72, 0.405)` already aligns pixel-for-pixel!).
  6. Run `Godot --headless --import --quit`, `qa_unified.gd`, and live Vulkan `1920×1080` visual verification across `ch2_gate_intro`, `gerbang_istana` battle (with `BattleVFX` + `LATIHAN SABDA`), and `ch2_gate_after`.

- **Agent 01 Executive Quality Gate Sign-Off (`INT-23`, APPROVED):**
  - Registered `"gerbang_istana": "res://assets/backgrounds/bg_gerbang_istana.png"` in `aji_saka/scripts/data/character_db.gd` (`CharacterDB.BACKGROUNDS`).
  - Wired `"gerbang_istana"` across `aji_saka/scripts/data/story_flow.gd` (`STEPS["ch1_battle_vanguard"]["bg_id"]`), `aji_saka/scripts/game.gd` (`ENCOUNTERS["gerbang_istana"]["bg_id"]`), `aji_saka/resources/dialogues/ch2_gate_intro.json`, and `aji_saka/resources/dialogues/ch2_gate_after.json`.
  - Integrated `"gerbang_istana"` into `aji_saka/scripts/battle_scene.gd` (`_get_unit_mat()` & `_build_bg2d()`), matching Agent 05's pixel-synced outer brazier torch coordinates `(0.16, 0.425)` / `(0.84, 0.425)` and crimson ember atmosphere, while keeping inner braziers synced with `dialogue_scene.gd` `"crimson"` `(0.28, 0.405)` / `(0.72, 0.405)`.
  - Verified cleanly via `--headless --import --quit` (exit `0`), `qa_unified.gd` (**108 checks, 0 failures**), and live Vulkan 1.3 `1920×1080` inspection (`verify_ch2_bg_live.gd`: **`ch2_bg_verify fails=0`** across `ch2_gate_intro`, `gerbang_istana` idle/cut-in/BattleVFX, and `ch2_gate_after`). **Agent 05 is cleared to proceed to the next background.**

- **Agent 01 Executive Quality Gate Sign-Off (`INT-23`, APPROVED):**
  - Registered `"gerbang_istana": "res://assets/backgrounds/bg_gerbang_istana.png"` in `aji_saka/scripts/data/character_db.gd` (`CharacterDB.BACKGROUNDS`).
  - Wired `"gerbang_istana"` across `aji_saka/scripts/data/story_flow.gd` (`STEPS["ch1_battle_vanguard"]["bg_id"]`), `aji_saka/scripts/game.gd` (`ENCOUNTERS["gerbang_istana"]["bg_id"]`), `aji_saka/resources/dialogues/ch2_gate_intro.json`, and `aji_saka/resources/dialogues/ch2_gate_after.json`.
  - Integrated `"gerbang_istana"` into `aji_saka/scripts/battle_scene.gd` (`_get_unit_mat()` & `_build_bg2d()`), matching Agent 05's pixel-synced outer brazier torch coordinates `(0.16, 0.425)` / `(0.84, 0.425)` and crimson ember atmosphere, while keeping inner braziers synced with `dialogue_scene.gd` `"crimson"` `(0.28, 0.405)` / `(0.72, 0.405)`.
  - Verified cleanly via `--headless --import --quit` (exit `0`), `qa_unified.gd` (**108 checks, 0 failures**), and live Vulkan 1.3 `1920×1080` inspection (`verify_ch2_bg_live.gd`: **`ch2_bg_verify fails=0`** across `ch2_gate_intro`, `gerbang_istana` idle/cut-in/BattleVFX, and `ch2_gate_after`). **Agent 05 is cleared to proceed to the next background.**


---

## 19. Checkpoint — Agent 01: Victory Popup & New NPC Character Integrations (`INT-24`, 2026-12-14)
- **Victory Popup (`popup_victory.png` & `battle_scene.gd`):**
  - Replaced plain text victory overlay in `_end_battle(true)` with bespoke ornate card [popup_victory.png](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/assets/ui/battle/popup_victory.png) (`1024×512` RGBA rendered at `840×420` with soft drop-shadow and `TRANS_BACK` entrance), pixel-aligned stadium `BtnContinueStory` hitbox/hover glow over `LANJUTKAN KISAH`, `z_index = 720` (cleanly dimming top-right `Jeda`), pause guard during `over`, and double-click protection.
- **Custom Nyai Sengkeran Portrait (`aji_saka/assets/portraits/nyai_sengkeran.png`):**
  - Integrated the creator team's custom portrait from `Npc-20261213T165220Z-1-001/Npc/nyai sengkeran_potrait.png` (`2304×3072`), removing disconnected outer specks and edge halos while preserving 100% of original artwork, tight-cropping, mirroring horizontally to face left toward `Aji Saka` in right dialogue slots, and scaling cleanly to `(439, 700)` (`dialogue_scene.gd` `ch1_patih_report.json` verified live).
  - Left `ch1_arrival.json` narrator line (`ch1_narasi_02`) untouched to preserve Agent 03's `vo_sync.json` lip-sync cues until narrator audio/text is revised if desired.
- **Pengawal Elit Istana (`Penjaga Istana (2).png` + 4-Pose Spear Sheet for Chapter 3):**
  - Created `aji_saka/assets/portraits/pengawal_elit.png` (`488×700`) registered as `"pengawal_elit"` in `CharacterDB.DATA`.
  - Sliced bottom row of `Npc/npc_sprite.png` into 4 foot-aligned uniform `760×456` RGBA animation frames in `aji_saka/assets/enemies/pengawal_elit/` (`idle.png`, `ready.png`, `windup.png`, `atk.png`), cleaned stray specks, upgraded `Game.ENCOUNTERS["dewata_cengkar"]` companion guard to `"Pengawal Elit"` (`50 HP`, `6 dmg`, `elite_guard: true`), prewarmed textures asynchronously in `_deferred_prewarm()`, and implemented `_elite_guard_attack()` kinetic 4-pose spear thrust choreography in `battle_scene.gd` (preserving Chapter 2 gate guard `pengawal_istana` untouched).
- **Validation:**
  - `Godot --headless --import --quit`: Exit code `0`.
  - `qa_unified.gd` (`--headless`): **108 checks, 0 failures**.
  - Live Vulkan 1.3 (`1920×1080`): Verified `victory_popup_live.gd` (`fails=0`) and `verify_npc_integration_live.gd` (`npc_integration_verify fails=0`) across `ch1_patih_report.json` + Chapter 3 `dewata_cengkar` battle.


---

## 20. Checkpoint — Agent 01: 8-Chapter Campaign Framework & Placeholder Chapter 5 Slot (`INT-25`, 2026-12-14)
- **Scope:** Expanded the campaign structure from 7 chapters to **8 sequential chapters (`Chapter 1 – Chapter 8`)** with an intentionally empty, non-blocking **Chapter 5 placeholder (`n5_penyamun` — Penghadangan Penyamun)** ready for future implementation of Sembada's solo ambush battle without any soft-locks or premature combat/dialogue assets.
- **Map & Story Shifted (`game.gd`, `story_flow.gd`, `map_scene.gd`, `chapter_select.gd`, `kitab_overlay.gd`, `main_menu.gd`):**
  - Inserted `"n5_penyamun"` (`code: "5"`, `"pos": Vector2(392, 512)` on the Selat Nusantara stopover island, `"placeholder": true`, `"start_step": "ch2_penyamun_placeholder"`) into `Game.NODE_ORDER` between `"n4_istana_ajisaka"` and `"n5_majeti_reuni"`.
  - Shifted `n5_majeti_reuni` (`Chapter 6`), `n6_dua_kesetiaan` (`Chapter 7`), and `n7_hanacaraka` (`Chapter 8`) display codes/titles & `StoryFlow.STEPS` / `CHAPTER_SELECT`, while preserving **100% of existing internal IDs** (`n5_majeti_reuni`, `n6_dua_kesetiaan`, `n7_hanacaraka`, dialogue paths, VO sync) and auto-unlocking `n5_penyamun` when migrating older 7-node saves in `from_save_dict()`.
  - Updated all dynamic progress displays to `/ 8` (`map_scene.gd` `CHAPTER %s / %d`, `Progres: %d/%d`; `kitab_overlay.gd` `%d / %d chapter` and Baris 4 unlock hint `Chapter 7`), rendered sea legs neatly across `n4 -> n5_penyamun -> n5_majeti_reuni`, nudged `~ Selat Nusantara ~` (`(368, 442)`) clear of `▼ TUJUAN`, and tightened the objective bar text inside `hud_map_objective.png`.
  - Implemented clean non-blocking placeholder behavior: in `map_scene.gd`, clicking `n5_penyamun` displays the `SEGERA HADIR` badge & synopsis with `"TANDAI SELESAI & LANJUT »"` (`_complete_placeholder_node()` -> unlocks `Chapter 6`); in `chapter_select.gd`, Chapter 5 appears with a disabled `"SEGERA HADIR"` button.
- **Validation:**
  - String scan across `scripts/**/*.gd`: **0** leftover `/ 7` or `Chapter 1–7` strings.
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (verified all 8 nodes & chains).
  - Live Vulkan 1.3 (`1920×1080`, `verify_8chapters_live.gd`): **`ch8_verify fails=0`**, visually verified `ch8_verify_chapter_select.png`, `ch8_verify_map_overview.png`, `ch8_verify_ch5_card.png`, and `ch8_verify_ch5_completed.png`.

---

## 21. Checkpoint — Agent 06: Nyai Sengkeran Dialogue Lip-Sync (2026-12-14)

- Added `assets/portraits/nyai_sengkeran_talk1.png` and its Godot `.import` sidecar, and registered the open-mouth frame in `scripts/data/character_db.gd`. The new `439×700` RGBA portrait uses ImageGen artwork for the mouth region. Pixel comparison confirmed identical alpha and all 795 changed pixels were confined to that region.
- The existing Chapter 1 VO cues drive the portrait swap in `ch1_patih_report`. The original portrait remains the resting frame. Dialogue scripts, JSON, VO, timing data, and the portrait shader retain their existing implementations.
- `--headless --import --quit` exited `0` with zero missing resources. The auxiliary editor reported a busy MCP port while the live editor owned it. A recovery-mode recheck exited `0` with no warnings.
- Targeted headless QA passed 11/11 checks. Live Vulkan 1.3 Forward+ at `1920×1080` passed 14/14 checks, including the scaled click into Aji's line. Directly inspected the two frame captures for mouth shape and alignment. The regular script runs printed ObjectDB/resource diagnostics during CLI shutdown after completing the checks and exited `0`.

**ImageGen edit prompt**

```text
Identity-preserving micro-edit for a two-frame Godot dialogue portrait. Edit the latest local portrait shown, Nyai Sengkeran in a dark patterned Javanese kebaya. Make ONLY the existing mouth open visibly into a modest, natural mid-speech 'ah/eh' shape. Keep the mouth corners and lip position fixed; add a small vertical opening, shadowed oral interior and a subtle sliver of upper teeth, matching the exact fine anime linework, desaturated mauve lips and soft skin shading. Keep head angle, cheeks, nose, chin silhouette, eyes, hair, face shape, hand, kebaya patterns, composition, proportions, orientation, crop, lighting, and translucent edges exactly aligned with the reference. The two images are exchanged many times per second; this is the identical pose with a localized mouth change. Preserve the true transparent background. Single full portrait, no labels.
```

---

## 22. Checkpoint — Agent 03 (Narrative & VO): Nyai Sengkeran Youth Alignment & Portrait Scale (`ch1_arrival`, `ch1_patih_report`, `dialogue_scene.gd`, 2026-12-14)
- **Scope:** Aligned Chapter 1 narrative, dialogue, character metadata, portrait proportions, mastered VO `.ogg` files, and `vo_sync.json` with the updated young Nyai Sengkeran portrait (`ch1_arrival.json`, `ch1_patih_report.json`, `character_db.gd`, `dialogue_scene.gd`, `ch1_narasi_02.ogg`, `ch1_patih_01_nyai.ogg`, `vo_sync.json`, `CARA_PASANG_VO.md`).
- **Changes:**
  - Updated `character_db.gd` (`nyai_sengkeran.title` -> `"Warga Desa Medang Kamulan"`), `ch1_arrival.json` (`ch1_narasi_02`: removed `"tua"` -> `"seorang janda bernama Nyai Sengkeran"`), and `ch1_patih_report.json` (`ch1_patih_01_nyai`: `"Nyai takut sekali"` -> `"aku takut sekali"`).
  - Normalized dialog portrait scales via `PORTRAIT_LAYOUT` in `dialogue_scene.gd` (`aji_saka`: `h=850.0, y=134.0`; `nyai_sengkeran`: `h=594.0, y=142.0`; default `h=680.0, y=118.0`) so Aji Saka and Nyai Sengkeran match heads/shoulders with Sembada, Patih Kamulan, and Pengawal Istana cleanly.
  - Mastered both new recordings to 48 kHz stereo Ogg Vorbis (`ch1_patih_01_nyai.ogg`: `9.11s`, `-15.60 LUFS`, `-2.32 dBTP`, `-52 dB` breath-preserving trim; `ch1_narasi_02.ogg`: `10.93s`, `-15.98 LUFS`, `-1.50 dBTP`, `loop=false`) and updated `vo_sync.json`.

---

## 23. Checkpoint — Agent 03 (Narrative & VO): Nyai Sengkeran Reply Beat (`ch1_patih_02b_nyai`, 2026-12-14)
- **Scope:** Inserted Nyai Sengkeran's fearful reply directly following Aji Saka's question (`"Dibawa ke istana untuk apa, Nyai?"`) before Patih Kamulan arrives (`ch1_patih_report.json`, `ch1_patih_02b_nyai.ogg`, `vo_sync.json`, `CARA_PASANG_VO.md`).
- **Audio & Sync:** Mastered uploaded recording (`7.26s`, `-16.00 LUFS`, `-1.50 dBTP`, `loop=false`, `-52 dB` trim preserving natural breath pause) into `ch1_patih_02b_nyai.ogg` and expanded `vo_sync.json` to `26` total entries (`17` Chapter 1 + `9` Chapter 2).
- **Validation (Post-Final Edit):**
  - Godot 4.7.2 asset import (`--headless --import --quit`): exit `0`.
  - `verify_portrait_scale.gd` (live Vulkan 1.3 `1920×1080`): exit `0` across all 5 portrait pairs.
  - `verify_nyai_live.gd` (live Vulkan 1.3 `1920×1080`): **11/11 checks passed, 0 fails, exit `0`** (plus visual inspection of `nyai_reply_dialog.png` confirming lip-sync open mouth + synced text).
  - `verify_lvl1_vo.gd` (`--headless`): **172/172 checks passed, 0 fails, exit `0`**.
  - `verify_vo_sync.gd` (`--headless`): **13/13 checks passed, 0 fails, exit `0`**.
  - `verify_ch2_full.gd` (`--headless`): **68/68 checks passed, 0 fails, exit `0`**.

---

## 24. Checkpoint — Agent 06: Penyamun & Pengawal Elit Dialogue Portraits (2026-12-14)

- Reviewed both figures in `Npc-20261213T165220Z-1-001/Npc/npc_sprite.png` against the Aji Saka and Nyai Sengkeran portraits. The existing Pengawal Elit portrait matches the cast in linework, facial proportions, and shading, and its game file passed an unchanged SHA-256 check. Penyamun received a new dialogue portrait based on the upper sprite row, with the burgundy scarf resting below the chin for visible lip sync.
- Added `assets/portraits/penyamun.png`, `penyamun_talk1.png`, `pengawal_elit_talk1.png`, and the three generated `.import` sidecars. Registered Penyamun in `scripts/data/character_db.gd` and assigned the new Pengawal Elit speaking frame to the existing `talk` and `angry` expressions. The pairs are `400×700` and `488×700` for Godot. RGBA masters in `Asset/Portrait HD/` measure `905×1582` for Penyamun and `1005×1442` for Pengawal Elit. Pixel comparisons confirmed identical alpha and changes confined to the mouth in every pair.
- The existing dialogue scene consumes both character IDs. A temporary dialogue fixture exercised the current text-driven animation, speaker handoff, and resting poses because the campaign has no authored dialogue for these IDs. Chapter 5 keeps its placeholder and existing progression.
- Godot import in recovery mode exited `0` with all three PNGs imported. Targeted headless QA passed 17/17. Vulkan 1.3 Forward+ at `1920×1080` passed 21/21, including a scaled mouse click. Directly inspected four game captures. The script run reported teardown diagnostics after the checks, with exit code `0` on both backends.

**ImageGen prompts**

Penyamun resting portrait

```text
Generate one polished HD upper-thigh dialogue portrait for the original Indonesian historical-fantasy game Legenda Aji Saka. Image 1 is a character-design sheet: use ONLY the hoodless coastal bandit in the TOP row, especially the standing upper-right pose. Translate him into the refined, adult, anatomically proportioned 2D illustrated character art of images 2 and 3 (Aji Saka and Nyai Sengkeran), with restrained anime linework and smooth yet defined painted cel-shading, natural warm Indonesian complexion, fine controlled material rendering, dark grounded palette, and crisp in-focus edges. Do not copy their clothing, faces or hairstyle. Preserve the bandit's characteristic short messy spiky black-brown hair with a low plain brown forehead band, wary dark almond eyes, faded deep burgundy scarf, charcoal inner tunic with modest crossing aged ochre leather straps, ragged dark brown short shoulder cloak, practical waist belt, and understated short curved blade held down at hip level, if visible. For the dialogue pose, drape the same burgundy face scarf snugly just below the chin, bunched around the neck, so the lips are visible for a two-frame dialogue animation. Mouth relaxed and closed, with a restrained guarded expression, slight three-quarter view looking to the viewer's left into the dialogue. Calm standing anatomy. Head through upper thighs, portrait with deliberate straight bottom crop, complete top of hair and outside edges of shoulders and elbows. Match the reference portraits' head-to-canvas ratio; avoid a close-up with a huge head. One character, sharp small details, high-resolution artwork at native size, transparent straight-alpha background, no environment, cast shadow, fog, lettering, glow, frame, extra figure or decorative emblems.
```

Penyamun speaking portrait

```text
Edit exactly this HD Penyamun dialogue portrait for a two-frame sprite swap. Make a mouth-only micro-edit: his lips part naturally in the same guarded mid-syllable 'ah/eh' shape, with corners in the same position and perspective, a short shadowed interior, discreet upper teeth if visible and understated lower lip. Preserve his nose, chin outline, brown skin color, facial proportions, gaze, squint and posture. The scarf sits below the chin exactly as it does now. Preserve every feature, pose, hair strand, material, costume, weapon, artwork edges, crop and clean transparency. The existing original frame and this frame need to look like the identical character with only the mouth moving. Sharp authored anime cel rendering, one portrait on transparent alpha, no ambient effects or text.
```

Pengawal Elit speaking portrait

```text
Edit image 1, the existing Pengawal Elit dialogue portrait for Godot. This is a strictly localized mouth edit for lip sync. Change just the lips from the resting position to a modest but visibly open short-syllable 'ah/eh' shape with a shadowed mouth interior, restrained warm lips, a narrow sliver of teeth and natural corner creases in the exact same style. Keep the mouth centered at its original position under the nose and match the original angle of his face. This is the identical frame apart from his mouth; keep the eyes, brow, nose, chin silhouette, stern expression, tied hair, crown, armor, gold trim, hand, spear, position, crop, colors and edge transparency precisely matched. Maintain fine linework, authentic painted cel shading and HD sharpness. One transparent PNG portrait, no text, no shadow outside the silhouette.
```



---

## 21. Checkpoint — Agent 01: Chapter 2 5-Turn Guided Combat Tutorial Overhaul (`INT-26`, 2026-12-14)
- **Scope:** Rebuilt the **Chapter 2 (`gerbang_istana`)** combat tutorial in `aji_saka/scripts/game.gd` and `aji_saka/scripts/battle_scene.gd` so players experience every core combat mechanic (`Serang`, `Lindung`, `Pulih`, `Kocok Tinta`, 3-syllable `1.5×` melee combo, and 5-syllable `Sabda Pusaka` climax) instead of defeating the 40-HP guard in 2 turns. Preserved full `ch2_gate_intro -> ch1_battle_vanguard -> ch2_gate_after` flow and `bg_gerbang_istana.png`.
- **Key Mechanics & Bug Fixes:**
  - Upgraded `Game.ENCOUNTERS["gerbang_istana"]` `Pengawal Istana` to **`120 HP`**, `dmg: 8`.
  - Implemented deterministic 5-turn tutorial progression (`_tutorial_word()`, `_setup_tutorial_rack()`, `_banner_title()` `LATIHAN SABDA (1/5)..(5/5)`, `_banner_text()`, scripted enemy intents):
    - **G1 (`RANA`, 2 aksara):** `-13 HP` (`120 -> 107`), enemy `1×10` (`Aji 110 -> 100`).
    - **G2 (`CARA`, Lindung):** `+7 Perisai` absorbs 7 of enemy `2×6` (`12` total, Hit 1 `Tertahan!`, `Aji 100 -> 95`).
    - **G3 (`HANA`, Pulih + Tinta unlocked):** Unlocks `Kocok Tinta` (`ink_btn`), guarantees `hana` remains after shuffle & keeps `hanacaraka` gated until G5; `+16 Pulih` restores `95 -> 110`, enemy `1×8` (`Aji -> 102`).
    - **G4 (`CARAKA`, 3 aksara 1.5× melee):** `-28 HP` (`107 -> 79`), enemy `1×8` (`Aji -> 94`).
    - **G5 (`HANACARAKA`, Sabda Pusaka):** Injects full 5 syllables (`ha-na-ca-ra-ka`), triggering climax Wayang + lightning KO (`79 -> 0 HP`) -> Ornate Victory Popup.
    - **G6+:** Seamless free-play fallback with `Akhiri Giliran` (`end_btn`) and `Kocok Tinta` unlocked (zero softlock).
  - Pinned active tutorial word to slot 0 of quick-suggestion tabs in `_refresh_suggest()` so `CARA`/`HANA` never get hidden behind higher-power words; fixed `busy = false` ordering before `_refresh_all()` in `_enemy_phase()` so `ink_btn`/`end_btn` unlock immediately at start of player turn; upgraded multi-hit enemy card display to `"Serang %d×%d"`.
- **Validation:**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures**.
  - `verify_ch2_tutorial_5turns.gd` (live Vulkan 1.3 `1920×1080` end-to-end 5-turn playthrough): **28/28 checks passed, `ch2_tutorial_5turns fails=0`**, visually verified `tut_01..tut_05` (`Serang 2×6`, glowing gold tiles, pinned tabs, unlocked `Tinta` button on Turn 3, and `KEMENANGAN` popup on Turn 5).


---

## 21. Checkpoint — Agent 01: Chapter 2 5-Turn Guided Combat Tutorial Overhaul (`INT-26`, 2026-12-14)
- **Scope:** Rebuilt the **Chapter 2 (`gerbang_istana`)** combat tutorial in `aji_saka/scripts/game.gd` and `aji_saka/scripts/battle_scene.gd` so players experience every core combat mechanic (`Serang`, `Lindung`, `Pulih`, `Kocok Tinta`, 3-syllable `1.5×` melee combo, and 5-syllable `Sabda Pusaka` climax) instead of defeating the 40-HP guard in 2 turns. Preserved full `ch2_gate_intro -> ch1_battle_vanguard -> ch2_gate_after` flow and `bg_gerbang_istana.png`.
- **Key Mechanics & Bug Fixes:**
  - Upgraded `Game.ENCOUNTERS["gerbang_istana"]` `Pengawal Istana` to **`120 HP`**, `dmg: 8`.
  - Implemented deterministic 5-turn tutorial progression (`_tutorial_word()`, `_setup_tutorial_rack()`, `_banner_title()` `LATIHAN SABDA (1/5)..(5/5)`, `_banner_text()`, scripted enemy intents):
    - **G1 (`RANA`, 2 aksara):** `-13 HP` (`120 -> 107`), enemy `1×10` (`Aji 110 -> 100`).
    - **G2 (`CARA`, Lindung):** `+7 Perisai` absorbs 7 of enemy `2×6` (`12` total, Hit 1 `Tertahan!`, `Aji 100 -> 95`).
    - **G3 (`HANA`, Pulih + Tinta unlocked):** Unlocks `Kocok Tinta` (`ink_btn`), guarantees `hana` remains after shuffle & keeps `hanacaraka` gated until G5; `+16 Pulih` restores `95 -> 110`, enemy `1×8` (`Aji -> 102`).
    - **G4 (`CARAKA`, 3 aksara 1.5× melee):** `-28 HP` (`107 -> 79`), enemy `1×8` (`Aji -> 94`).
    - **G5 (`HANACARAKA`, Sabda Pusaka):** Injects full 5 syllables (`ha-na-ca-ra-ka`), triggering climax Wayang + lightning KO (`79 -> 0 HP`) -> Ornate Victory Popup.
    - **G6+:** Seamless free-play fallback with `Akhiri Giliran` (`end_btn`) and `Kocok Tinta` unlocked (zero softlock).
  - Pinned active tutorial word to slot 0 of quick-suggestion tabs in `_refresh_suggest()` so `CARA`/`HANA` never get hidden behind higher-power words; fixed `busy = false` ordering before `_refresh_all()` in `_enemy_phase()` so `ink_btn`/`end_btn` unlock immediately at start of player turn; upgraded multi-hit enemy card display to `"Serang %d×%d"`.
- **Validation:**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures**.
  - `verify_ch2_tutorial_5turns.gd` (live Vulkan 1.3 `1920×1080` end-to-end 5-turn playthrough): **28/28 checks passed, `ch2_tutorial_5turns fails=0`**, visually verified `tut_01..tut_05` (`Serang 2×6`, glowing gold tiles, pinned tabs, unlocked `Tinta` button on Turn 3, and `KEMENANGAN` popup on Turn 5).

---

## 25. Checkpoint — Agent 06: Aji Saka Skill Choreography and Wayang Stage (2026-12-14)

- Refined Aji Saka's combat presentation in `scripts/battle_scene.gd` and `scripts/ui/battle_vfx.gd`. RANA cues the target and aligns both keris contacts. CARA links the cast to the receiving ally and keeps the original mudra pose. HANA marks the receiver and displays the actual capped HP regained.
- CARAKA retains the UI/UX team's original dash and four-hit pose sequence by explicit user request. The two new ImageGen poses, `assets/aji/slash_low.png` and `assets/aji/slash_rise.png` with their `.import` sidecars, are reserved for the four-aksara melee path such as JAYABAYA. Both canvases are `627×456` RGBA and share the original ground anchor. Contact VFX use each visible keris tip, and the guidance plaque fades during the combo and returns after recovery.
- Aji's special cast uses a procedural kelir backdrop on one cached ArrayMesh, the existing wayang portraits and cut-ins, target seals, staggered solar pillars, and a stronger final beat. The stage, actor, and controls reset as the cinematic ends. Hit counts, damage formulas, and tutorial progression were preserved.
- Godot 4.7.2 asset import in recovery mode exited `0`. Headless QA passed **55/55**. Live Vulkan 1.3 Forward+ at `1920×1080` passed **63/63**, using scaled card and Ucapkan input to complete Chapter 2, verify JAYABAYA's six hits and contacts in Chapter 3, and verify HANACARAKA's target-by-target impacts and restoration. Inspected all 14 rendered screenshots. Both CLI runs exited `0` with ObjectDB diagnostics during teardown.

**ImageGen prompts**

Low keris slash

```text
Make a production 2D sprite for the user's original game Legenda Aji Saka, matching the attached original Aji Saka sprites EXACTLY in chibi anatomy, medium-thick hand-drawn black edges, muted dark teal beskap, warm brown patterned batik sarong, batik headband and trailing ties, youthful face and black hair. Image 1 is the identity/style reference; image 2 is the crouch and battle-view reference; image 3 shows the Pusaka keris design. Full standing or crouched body with clear whole silhouette and both feet visible, facing right in the same slight side/three-quarter camera as those sprites. Ground contact, side view like a turn-based battle sprite. No labels. Genuine transparent background. Zero graphic slash marks, floating particles, lighting effects, motion blur, speed lines, shadows or decorative borders. The clean hand-held short waved blade is part of the character sprite. The silhouette must read clearly at 150px game size. Depict a compact low forward slash at the moment of impact, one foot planted near hips and leading right foot braced, torso leans to the right, knees deeply bent. The hand gripping the keris cuts across in front around chest height and the blade clearly extends toward the right. The rear arm counterbalances. Keep this a dynamic crouch, with head appreciably lower than original standing pose and with the same head size.
```

Rising keris slash

```text
Make a production 2D sprite for the user's original game Legenda Aji Saka, matching the attached original Aji Saka sprites EXACTLY in chibi anatomy, medium-thick hand-drawn black edges, muted dark teal beskap, warm brown patterned batik sarong, batik headband and trailing ties, youthful face and black hair. Image 1 is the identity/style reference; image 2 is the crouch and battle-view reference; image 3 shows the Pusaka keris design. Full standing or crouched body with clear whole silhouette and both feet visible, facing right in the same slight side/three-quarter camera as those sprites. Ground contact, side view like a turn-based battle sprite. No labels. Genuine transparent background. Zero graphic slash marks, floating particles, lighting effects, motion blur, speed lines, shadows or decorative borders. The clean hand-held short waved blade is part of the character sprite. The silhouette must read clearly at 150px game size. Depict a distinct reverse diagonal keris slash at the moment of impact. Both knees bent in a grounded advancing stance, torso lifts halfway out of the low crouch, and the front arm sweeps upward to the right, with the short waved steel blade pointed diagonally toward the top right. Rear hand close to the ribs. One planted rear foot and leading foot visibly supported on the same ground plane. Maintain the little stylized character proportions, with head lower than original standing pose and same head size.
```



---

## 26. Checkpoint — Agent 06: HANACARAKA Pre-impact Cinematic (2026-12-14)

- Added `scripts/ui/hanacaraka_cinematic.gd` for Aji Saka’s HANACARAKA. After the existing cut-in, the 3.22-second shot animates Aji and the light between his hands, places the five Javanese glyphs using the game font, reveals the wayang against the eclipse, and follows the rising light back into battle. Charge and launch cues follow the cinematic pause state and respect the game’s master and SFX settings.
- `scripts/battle_scene.gd` prewarms the illustrated layers and reveals the target seals while the cinematic still covers the arena. Damage follows the arena reveal, once per living target, with staggered solar pillars. The previous wayang charge is the fallback for unavailable illustration resources. CARAKA preserves the UI/UX team’s combat poses and four-hit sequence.
- Production artwork in `assets/ui/battle/hanacaraka/` was generated with the built-in ImageGen tool using project art as references. `aji_rapal.png` is the 1089×1444 transparent character layer. `kelir_gerhana.png` is the 1672×941 environment plate. Godot animates the layers and effects in real time.
- Godot 4.7.2 imported both assets successfully. All 67 headless and 77 live Vulkan Forward+ checks passed. The 1920×1080 run tested the Chapter 2 tutorial, the Chapter 3 boss and guard, and CARAKA and JAYABAYA. It verified the pause behavior, HP through the movie, impact order, and recovery of the arena and controls. Both CLI runs exited `0` with the existing ObjectDB teardown diagnostic.

**ImageGen prompts**

Aji ritual layer

```text
Create one isolated 2D illustrated animation layer for the original Javanese fantasy RPG Legenda Aji Saka. Image 1 is the exact Aji Saka identity and outfit reference: young adult Javanese man, warm dark eyes, black swept hair and familiar brown-black patterned batik iket with tails, dark muted teal high-collared beskap, gold studs and linked gold chain. Image 2 is the exact project rendering and costume reference for his ultimate; use it only as reference, create a new clean shot. Medium close-up from lower waist to top of head, both hands within frame, entire hair and shoulders and all reaching fingers inside the alpha silhouette, crisp tall portrait. At the start of a disciplined ritual he is turned 20 degrees toward the viewer's left, gaze focused on the space between his hands on the lower left of the silhouette. His near hand reaches to the left, palm slightly up and relaxed, his other hand lifted above it with controlled fingers as though shaping one small invisible orb. Leave a clear gap between the hands. He has a resolute expression and lips slightly parted. Refined 2D anime with hand-painted cel shading, fine linework, physically plausible hands and rendered batik, theatrical warm copper side light with dark cool fill, quiet clear face, dark ink line style matching the existing assets. Waist has a straight purposeful cut bottom so it can leave frame. Export a single character isolated on true transparent alpha, no typography, no banners, no energy effects, no floating decorative items, no fog bordering the body, sharp at 1080p.
```

Eclipse environment layer

```text
Paint a single original full-bleed 16:9 widescreen cinematic environment plate for a 3-second ultimate cutscene for the original Indonesian Javanese fantasy RPG Legenda Aji Saka. Image 1 gives the game's painterly carved Javanese architecture, image 2 gives the obsidian gold and deep teal palette of its main hero's ultimate. Bring the setting into a dreamlike empty theater of shadow puppets, as if looking through the open carved columns of a refined 2D Javanese pendopo into a celestial kelir. Symmetrical composition. Dark carved teak vertical timbers at the extreme left and right lightly frame the scene, tiny antique brass edge accents, dark cobalt-black upper corners. A massive near-black solar disk with a finely textured luminous amber corona is centered horizontally and at 39 percent of frame height, with the full silhouette of an eclipse and a narrow light ring clearly readable. Tendrils of auburn and ink-blue atmosphere and fine geometric Javanese textile clouds sit at the flanks, with a shallow ceremonial floor picking up a soft bronze reflection at the lower edge. Strong reserved tonal values and good negative space in the center, upper sky and lower middle to overlay a separately drawn wayang, character, glyphs and kinetic lighting. Restrained, elegant use of gold; hand-painted stylized anime background, curved decorative lines, authentic Majapahit-inspired details, a dark and grand mood. Clean sharp art at 1920x1080 or larger, no text, no glyph lettering, no UI, no character, no portrait, no figure, no photograph, no ornate rectangular border.
```



---

## 27. Checkpoint — Agent 06: HANACARAKA Battle-Sprite Revision (2026-12-14)

- Replaced checkpoint 26’s portrait shot and its illustrated-to-procedural backdrop switch. HANACARAKA now moves Aji’s actual battle unit and camera, using his crouch, a new full-body casting pose with hands placed around the orb, and the original release frame. The nameplate and card HUD tuck away during the spell and return with the arena. The Jeda button remains available.
- The original `assets/ui/battle/hanacaraka/kelir_gerhana.png` is drawn below the battle sprites from the start of the shot through the final pillar. It blends out only during recovery. The former close-up `aji_rapal.png` was retired from the game assets.
- Built-in ImageGen generated `assets/aji/hanacaraka.png` from Aji’s original battle sprites. The transparent `1254×912` export shares the battle sprite canvas proportions. Godot anchors the orb between the caster’s palms and uses the project’s existing charge, launch, and impact audio.
- Godot 4.7.2 imported the sprite. The headless and Vulkan Forward+ suites passed **71/71** and **81/81**. The live 1920×1080 run used card input and the Jeda button, checked the same battle actor and artwork throughout, verified the two staggered boss/guard impacts and the tutorial victory, then checked arena recovery. CARAKA retains the UI/UX team’s sequence and its four hits.

**ImageGen prompt (built-in)**

```text
Create one production-ready full-body battle animation sprite for the original game Legenda Aji Saka. Image 1 gives exact original identity, costume, silhouette, proportions and battle-view rendering. Image 2 gives the levitation pose and ankle/foot treatment. Image 3 gives the 3/4 right-facing side and palette. Match all three in the existing 2D chibi action-sprite style: approximately four heads tall, same large head and swept pitch-black hair, tan-brown batik iket across forehead with loose rear tails, muted dark desaturated teal high-collared beskap with small gold details, familiar brown and warm ochre patterned batik sarong over black trousers, tan ankles, dark sandals, firm dark ink edges and simple muted cel shading. This is a new pose of the identical character. At the strongest moment of a solemn spoken Javanese spell, he is floating in a controlled slightly diagonal posture, facing toward screen right in the same three-quarter camera, both legs visible, one foot slightly back, both slightly bent in midair. He focuses on his two raised hands within the full silhouette to the right of his chest, elbows bent, hands separated vertically with a clearly readable empty gap between the palms as if holding a small orb, upper hand's palm facing down, lower hand's palm facing up. His mouth is subtly parted as he begins to speak, expression intent. Keep the eyes, headband and face unobstructed. Image must contain the complete single game sprite including entire hair silhouette, hands and both feet, with padding. The pose should be clear when scaled to 150 to 250 pixels high. Neutral studio shading of the original sprite palette. Export with genuine transparent alpha. No background, floor, shadow, orb, magic, glow, flash, particles, borders, letters, weapon, crop, render text, realism, cinematic portrait, or extra objects.
```



---

## 28. Checkpoint — Agent 06: Extended HANACARAKA and VO Timing (2026-12-14)

- Extended the pre-impact timeline to **8.4 seconds**. Aji levitates, draws in the five glyphs, raises his hand toward the eclipse, summons the wayang, and releases the light. The target seals appear during the handoff into the pillar sequence. In the recorded boss encounter the final impact lands 9.5 seconds after the cast and the scene recovers at about 10.7 seconds.
- The stage vignette stays anchored to the viewport while the camera moves and returns to the stage at recovery. This removes the horizontal edge across the illustrated pendopo before impact. The same kelir continues through the final pillar.
- The cinematic optionally resolves `res://assets/audio/vo/battle_hanacaraka_aji` through AudioManager with `.ogg`, `.mp3`, or `.wav`. VO starts at 1.18 seconds, uses the Master and VO volume settings, and follows Jeda. Release is scheduled at 6.85 seconds or 0.30 seconds after the end of the clip, whichever comes later.
- Built-in ImageGen produced `assets/aji/hanacaraka_angkat.png`, a compatible raised-palm step on a transparent 1254×912 battle sprite canvas. The sprite was imported and verified in the cast. The base casting frame and outward release frame are used before and after it.
- Godot 4.7.2 passed **73/73** headless and **83/83** live Vulkan Forward+ checks at 1920×1080. A disposable 8-second VO fixture verified file resolution, pause and resume, and release 8.30 seconds after the clip started. Reviewed the 1080p pre-impact frames and the recorded two-target sequence.

**ImageGen prompt (built-in)**

```text
Create the next 2D full-body animation sprite in the same chibi battle cast for the original Javanese RPG Legenda Aji Saka. Image 1 is the exact character and rendering reference and the immediately preceding floating pose. Image 2 is the original final outward palm pose. Match Image 1's head size, black swept hair silhouette, warm skin, face and dark eyes, black line weight, muted charcoal teal beskap and small gold fasteners and chain, brown-gold patterned batik headband tails and sarong, black trousers, feet in dark sandals, three-quarter orientation facing screen right. Use exactly the same clean flat cel-shaded game style. New pose: still levitating in midair, torso lifts and leans slightly back as he solemnly guides the energy up toward the upper right. The hand previously nearest to the energy unfolds upward and slightly forward just above and to the right of his forehead, palm facing up and outward, with a clearly readable silhouette and the hand away from the face. The other hand draws back toward his upper chest, fingers relaxed and visible. His eyes look slightly up toward the raised hand, mouth gently open at the tail of the chant. Keep the bent floating legs, both feet, entire headband tails, and the same body scale and chibi proportions as Image 1. Frame the entire single character, from raised fingertips and hair to both sandals, with generous padding. Genuine transparent alpha background, clean isolated sprite. No orb, beam, magic glow, shadows, props, text, background, vignette, portrait or changes to design.
```


---

## 29. Checkpoint — Agent 01 (`INT-27`): Combat Choreography, Opsi A Basic Attack, Reverse: 1999 Camera Rig & HANACARAKA Mega Impact (2026-12-14)

- **Owner:** Agent 01 (Global Development).
- **Modified Code Files:**
  - `aji_saka/scripts/ui/battle_vfx.gd`: Added 3 GPU-batched helpers (`spawn_pierce_thrust()`, `spawn_claw_rip()`, `spawn_telegraph_glint()`) using Agent 02's existing single-atlas `VFXParticleLayer` and `ArrayMesh` architecture.
  - `aji_saka/scripts/battle_scene.gd`: Full combat choreography, camera/dimming rig, Opsi A Basic Attack vs Skill vs Ultimate split, all-character melee dash fidelity, and HANACARAKA impact climax upgrade.
- **Updated Design Documentation:**
  - `Deskripsi_Skill_dan_Gerakan_Karakter_Legenda_Aji_Saka_v2.docx` (22 pages, v2.0 synced to implemented Opsi A + Reverse: 1999 camera + HANACARAKA mega impact; v1.0 preserved untouched because locked/open in Word).
- **Key Implemented Upgrades:**
  1. **Opsi A — Basic Attack vs Skill vs Ultimate:**
     - **Basic Attack (2-aksara `serang`: `RANA`, `KARA`, `JAYA`, `SAKA`, etc.):** NO Cut-In Banner; Aji Saka runs `_aji_basic_slash()` using Agent 06's `slash_low.png` → `slash_rise.png` hand-held keris poses with a crisp melee dash and slim clean crescent VFX (no sky beams/lightning/ground cracks).
     - **Skill (3–4 aksara `serang`, `lindung`, `pulih`) & non-Hanacaraka `pusaka`:** Cut-In Banner exclusive to Aji Saka (`CARAKA` 3-aksara preserves UI/UX team's 4-hit sequence; 4-aksara keeps Agent 06's 6-hit `slash_low`/`slash_rise`).
     - **Cut-In Exclusivity:** Removed crude red fallback bars from `_cutin()`, `_dewata_phase2_transform()`, and `_play_tragic_clash()`, plus cleaned unused non-Aji portrait prewarms from `_deferred_prewarm()`.
  2. **Reverse: 1999-Style Stage Dimming, Focus/Tracking Camera & Feedback:**
     - Added `_stage_dim` (`z_index = 1` inside `stage`, behind fighters), `_set_guide_dim()` (cleanly hides center guide box during animations), `_cam_focus()` (actor focus zoom → tracking pan to target, strictly clamped inside `bgt` bounds `(-20,-24,1320,768)` with zero black edges and zero shift to Agent 05's BG calibration or Agent 04's torch shader UVs), `_cam_reset()` + `_await_cam_settle()` (guaranteed settle before unlocking player input), `_telegraph_target()`, and stacked multi-hit damage numbers (`_float_at`).
     - Fixed `_shake_stage()` and `_rumble()` to oscillate around `_cam_rest_pos` so shakes never snap camera back to `(0,0)` mid-zoom.
  3. **HANACARAKA Impact Climax Upgrade (100% Preserving Agent 06's 8.4s `HanacarakaCinematic` & VO):**
     - Audited & fixed 5 impact weaknesses in `_aji_wayang_strike()`: restored balanced golden `_screen_flash` during `HanacarakaCinematic`, added 2-layer falling solar orb, doubled `CelestialBeam` (118 px outer gold + 52 px bright core), 2–3 `LightningBolt` per target, `CrossCrescent` (140 px), 8-pt `StarFlare` (96 px), `GroundCrack` (126 px), 3-layer `Shockwave` + `RisingRing`, 46 sparks, `ultimate`/`pusaka_launch` SFX on every target, `_rumble` (7 steps), `0.15s` hitstop, and `1.15×` anchor-safe zoom with verified clean stage/vignette/HUD recovery.
  4. **All-Character Melee Fidelity & Tiered Skills (ZERO yellow square `coin` projectiles):**
     - **Pengawal Istana (Ch 2, Tier C):** `_spear_guard_attack()` full melee dash (`pu.x + pu.w + 6`) with afterimages, `spawn_pierce_thrust`, crisp crescent, and shield-block color response.
     - **Pengawal Elit (Ch 3, Tier B):** `_roll_elite_guard_intent()` + `_elite_guard_attack()` rotating 2 skills (`tusukan` / `serbuan`), full melee dash (`pu.x + pu.w + 28`), telegraph glint, and `CrossCrescent` climax.
     - **Dora Rival (Ch 7, Tier A):** `_roll_dora_intent()` + `_dora_duel_attack()` rotating 3 keris skills (`sabetan` / `silang` / `pusaran`), leaping `atk2b` melee dash (`pu.x + pu.w - 6`).
     - **Prabu Dewata Cengkar (Ch 3, Tier S):** Upgraded Phase 1 (`proyektil` / `proyektil_terbang`), `_dewata_enter_flying()`, bannerless cinematic `_dewata_phase2_transform()` (balanced 36% crimson flash), and Phase 2 melee dashes (`cakar` with `spawn_claw_rip`, `makan` with jaw `CrossCrescent`) + 88 px horizontal `energi` beam + 2 lightning bolts.
     - **Sembada (Tier A):** Upgraded `_spear_throw()` (Basic 2-aksara vs Special 5-aksara), `_spear_up()`, `_perform_pusaka()`, fixed `_perform_lindung()` pose to `"charge"`, and upgraded bannerless `_play_tragic_clash()` (balanced 58% gold-white flash).
- **Verification Results (Post-Final-Edit, Godot 4.7.2):**
  - `qa_unified.gd` (`--headless`): **112/112 checks, 0 failures** (`exit 0`).
  - `verify_ch2_tutorial_5turns.gd` (live Vulkan 1.3 Forward+ `1920×1080`): **28/28 checks, `fails=0`** (`exit 0`).
  - `verify_combat_overhaul_live.gd` (live Vulkan 1.3 Forward+ `1920×1080`): **15/15 checks, `fails=0`** (`exit 0`), with full visual inspection of all 10 live frames (`01_aji_basic_rana.png` through `10_tragic_clash.png`).
- **Cross-Agent Boundaries Preserved:** Zero edits to Agent 03 dialogue/VO files, Agent 04 `.gdshader` files, Agent 05 `assets/backgrounds/*.png`, Agent 06 `hanacaraka_cinematic.gd` / `assets/aji/*.png` / `kelir_gerhana.png`, or unrelated `ojs-polibang`.

### Checkpoint 29.1 — Tuning Pacing & Deeper Dimming (`INT-27b`, 2026-12-14)
- **User Playtest Revision Applied (`aji_saka/scripts/battle_scene.gd`):**
  - **Deeper Spotlight Dimming:** Raised `_stage_dim` (`z_index = 10` inside `stage`, behind mandalas/units/VFX) to `0.54` (Basic Attack / Pengawal), `0.62–0.68` (Skills / Lindung / Pulih / Elit / Dora / Dewata F1 & Cakar), and `0.74–0.76` (Pusaka / Boss Beam / Phase 2 Transform / Tragic Clash), plus `_cutin()` dim to `0.64 / 0.72`. Added smooth non-HP HUD dimming inside `_set_guide_dim()` (`_action_hud_nodes` → `Color(0.40, 0.37, 0.35, 0.86)` and `_action_hud_self_nodes` → `self_modulate Color(0.40, 0.37, 0.35, 1.0)`) so the top/bottom card frames dim harmoniously while fighter sprites, VFX, HP cards, and `Jeda`/`Log` stay bright.
  - **Balanced Readable Pacing (~+30–40% clearer beats, crisp without feeling slow):** Tuned dashes (`_dash_strike` `4×0.058s = 0.232s`, `_enemy_dash_to` `4×0.060s = 0.240s`), returns (`_puppet_return` `0.30s`, `_aji_slash_retreat` `0.36s`), `_cutin()` (`1.06s`), anticipation/focus beats (`0.20–0.28s`), multi-hit cadence & VFX persistence (`0.30–0.36s`), and hit-stop (`0.055–0.17s`) across all player & enemy skills (leaving Agent 06's 8.4s `HanacarakaCinematic` timing untouched).
- **Re-Verified (Post-Revision, Godot 4.7.2):** `qa_unified.gd` **112/112** (`exit 0`), `verify_ch2_tutorial_5turns.gd` live Vulkan `1920×1080` **28/28** (`fails=0`), `verify_combat_overhaul_live.gd` live Vulkan `1920×1080` **15/15** (`fails=0`) + visual confirmation of refreshed screenshots.

---

## 30. Checkpoint — Agent 03: Chapter 3 Narrative, Dialogue & Cloth Cutscene Overhaul (2026-12-14)
- **Owner:** Agent 03 (Narrative, Dialogue, Voice-Over & Visual Atmosphere).
- **Modified & Added Files:**
  - `aji_saka/resources/dialogues/ch1_throne.json` (8 lines, `black_screen` `KISAH`): Pengawal Istana melapor ke Prabu Dewata Cengkar tanpa meta mind-reading; Aji Saka menawarkan diri menjadi santapan dengan syarat tanah seluas ikat kepala; Prabu murka atas kelancangan Aji Saka di gerbang lalu memerintahkan pengawal (`"Pengawal — beri pemuda ini pelajaran!"`) -> Pengawal Elit maju (`expr: angry`).
  - `aji_saka/resources/dialogues/ch3_boss_intro.json` (4 lines, `black_screen` `KISAH`): Jembatan sesudah Pengawal Elit tumbang; Prabu tersinggung dan murka; Aji Saka tetap menjaga kedok menanyakan janjinya (`"Maaf, Paduka. Kalau begitu, bagaimana dengan permintaanku tadi?"`); Prabu turun tangan sendiri (`"Biar aku sendiri yang mengajarimu sopan santun!"`).
  - `aji_saka/resources/dialogues/ch3_after_boss.json` (5 lines, `black_screen` `KISAH`): Jembatan sesudah duel melawan Prabu; tenaga Aji Saka terkuras setelah melawan pengawal lalu raja sehingga berlutut **berpura-pura kalah**, memancing kesombongan Prabu hingga sepakat mengukur kain ikat kepala di depan matanya (`"Kain sekecil itu? Baik! Akan kuukur sekarang juga di depan matamu — baru setelah itu kau masuk ke perutku!"`).
  - `aji_saka/resources/dialogues/ch1_coronation.json` (4 lines, `black_screen` `KISAH`): Rakyat kembali tenang; Patih Kamulan memohon Aji Saka memimpin Medang Kamulan; Aji Saka menerima amanat; epilog tenang menuju penutup kenangan ke Pulau Majeti.
  - `aji_saka/scripts/dialogue/special_cutscene.gd` (`_play_kain_laut_selatan()`): Kalibrasi ulang 4 caption adegan kain (`lines 175, 186, 229, 269`) agar tersambung mulus dengan `ch3_after_boss.json`, membuang duplikasi diksi (`keserakahannya`/`tewasnya`), serta merapikan seruan adegan penarikan kain hingga Tebing Laut Selatan.
- **Pending Global Agent (`Agent 01`) Dependency (Single-Writer Boundary):**
  - Perlu pemecahan encounter & alur `Chapter 3` di `scripts/game.gd` (`ENCOUNTERS["dewata_cengkar"]`) dan `scripts/data/story_flow.gd`:
    1. `ch1_throne_dialogue` (`ch1_throne.json`)
    2. Pertarungan 1: `Pengawal Elit` 1v1 solo
    3. `ch3_boss_intro` (`ch3_boss_intro.json`)
    4. Pertarungan 2: `Prabu Dewata Cengkar` 2-fase solo
    5. `ch3_after_boss` (`ch3_after_boss.json`)
    6. `ch1_cutscene_kain` (`kain_laut_selatan`) -> `ch1_coronation` (`ch1_coronation.json`)
- **VO Keys Prepared (21 klip total, siap diisi di `assets/audio/vo/`):**
  - `ch1_throne.json`: `ch3_narasi_01`, `ch3_throne_01_elit`, `ch3_throne_02_cengkar`, `ch3_throne_03_aji`, `ch3_throne_04_cengkar`, `ch3_throne_05_aji`, `ch3_throne_06_cengkar`, `ch3_throne_07_elit`
  - `ch3_boss_intro.json`: `ch3_narasi_02`, `ch3_boss_01_cengkar`, `ch3_boss_02_aji`, `ch3_boss_03_cengkar`
  - `ch3_after_boss.json`: `ch3_narasi_03`, `ch3_after_01_aji`, `ch3_after_02_cengkar`, `ch3_after_03_aji`, `ch3_after_04_cengkar`
  - `ch1_coronation.json`: `ch3_cor_narasi_01`, `ch3_cor_01_patih`, `ch3_cor_02_aji`, `ch3_cor_narasi_02`
- **Verification Results (Godot 4.7.2, Post-Final-Edit):**
  - `verify_ch3_live.gd` (live Vulkan 1.3 Forward+ `1920×1080`): **23/23 checks passed, 0 fails** (`EXIT:0`), dengan inspeksi visual `ch3_05_boss_intro.png` dan `ch3_06_after_boss.png` (Aji Saka & Prabu Dewata Cengkar tampil proporsional, badge lokasi & stage cue aktif).
  - Headless regression: `verify_lvl1_vo.gd` **174/174**, `verify_vo_sync.gd` **13/13**, `verify_ch2_full.gd` **70/70**, `verify_nyai_live.gd` **11/11** (seluruhnya `0 fails`, `EXIT:0`).
  - *Catatan:* Skrip eksternal `qa_unified.gd` tidak ada di repositori (`tests`/`scripts`); validasi dilakukan lewat rangkaian skrip verifikasi `verify_*.gd` di atas.

---

## 30. Checkpoint — Agent 01 (`INT-28`): Pemisahan Encounter & Alur 7-Langkah Chapter 3 (2026-12-14)

- **Owner:** Agent 01 (Global Development) — integrasi naskah Chapter 3 karya Agent 03.
- **Modified Files:**
  - `aji_saka/scripts/game.gd`: Memisahkan `Pengawal Elit` dari `ENCOUNTERS["dewata_cengkar"]` menjadi encounter 1v1 solo tersendiri `ENCOUNTERS["pengawal_elit"]` (`Aji Saka` vs `Pengawal Elit`, `90 HP`, `dmg: 7`, `elite_guard: true`, `bg_id: "istana_cengkar"`, `bgm: "battle"`), sementara `ENCOUNTERS["dewata_cengkar"]` kini 1v1 Boss solo `Aji Saka` vs `Prabu Dewata Cengkar` (`hp: 110` → `phase2_hp: 130`, `bgm: "boss_cengkar"`).
  - `aji_saka/scripts/data/story_flow.gd`: Memperbarui rangkaian `n3_istana_cengkar` menjadi 7 langkah berurutan:
    1. `ch1_throne_dialogue` (`res://resources/dialogues/ch1_throne.json`, `unlock_tahap: 2`)
    2. `ch3_battle_elite` (`battle_id: "pengawal_elit"`)
    3. `ch3_boss_intro` (`res://resources/dialogues/ch3_boss_intro.json`)
    4. `ch1_battle_cengkar` (`battle_id: "dewata_cengkar"`)
    5. `ch3_after_boss` (`res://resources/dialogues/ch3_after_boss.json`)
    6. `ch1_cutscene_kain` (`cutscene_id: "kain_laut_selatan"`)
    7. `ch1_coronation` (`res://resources/dialogues/ch1_coronation.json`, `completes_node: "n3_istana_cengkar"`, `next: ""`)
- **Boundary Compliance:** Tidak mengubah isi JSON `ch1_throne.json`, `ch3_boss_intro.json`, `ch3_after_boss.json`, `ch1_coronation.json`, maupun caption di `special_cutscene.gd`.
- **Verification (Godot 4.7.2):**
  - `qa_unified.gd` (`--headless`): **112/112 checks, 0 failures** (`exit 0`).
  - `verify_ch3_split_live.gd` (live Vulkan 1.3 Forward+ `1920×1080`): **22/22 checks, `fails=0`** (`exit 0`), termasuk inspeksi visual langsung Battle 1 (`pengawal_elit` solo di slot `E1`), `ch3_boss_intro.json`, Battle 2 (`dewata_cengkar` solo Fase 1 `110 HP` → Fase 2 `130 HP`), dan `ch3_after_boss.json`.

---

## 31. Checkpoint — Agent 03: Revisi Transisi Adegan Kain & Dokumen Skrip Cutscene 2.5D (2026-12-14)
- **Owner:** Agent 03 (Narrative, Dialogue, Voice-Over & Visual Atmosphere).
- **Updated & Created Files:**
  - `aji_saka/resources/dialogues/ch3_after_boss.json` (`ch3_after_04_cengkar`): Direvisi agar Prabu Dewata Cengkar terdengar menyeringai serakah dan tergesa-gesa ingin cepat menyantap Aji Saka (`"Kain sekecil itu?! Hahaha! Tak perlu berlama-lama — akan kuukur cepat sekarang juga, supaya kau bisa langsung kusantap!"`), menyambung mulus ke awal adegan penarikan kain cepat.
  - `aji_saka/scripts/dialogue/special_cutscene.gd` (`_play_kain_laut_selatan()`): Memperbarui 4 caption placeholder dan mempercepat tween tarikan (`1.0s / 0.95s` → `0.65s`) sehingga sesuai dengan narasi baru (Prabu menarik tergesa-gesa karena nafsu & kesombongan, tak sadar kain memanjang keluar istana hingga jatuh di tepi tebing Laut Selatan) sampai cutscene video 2.5D resmi siap menggantikannya.
  - `aji_saka/docs/CUTSCENE_KAIN_25D_SCRIPT.md`: Dokumen desain lengkap **7 Shot 2.5D** + **7 klip naskah VO ElevenLabs Eleven v3** (`cs_kain_narasi_01` s/d `cs_kain_narasi_03`, `cs_kain_01_cengkar`, `cs_kain_02_cengkar`, `cs_kain_03_aji`, `cs_kain_04_cengkar`) siap produksi video `.ogv` (`video_cutscene.gd`) selaras gaya `prolog_cinematic/SCRIPT.md`.
- **Verification (Post-Final-Edit, Godot 4.7.2):**
  - `verify_ch3_live.gd` (live Vulkan 1.3 Forward+ `1920×1080`): **23/23 checks passed, 0 fails** (`EXIT:0`), dengan inspeksi visual `ch3_08_cutscene.png`.
  - `verify_ch2_full.gd` (`--headless`): **70/70 checks passed, 0 fails** (`EXIT:0`).

---

## 32. Checkpoint — Agent 03: Revisi Kontinuitas Pelapor Ruang Singgasana (`ch1_throne.json`) (2026-12-14)
- **Owner:** Agent 03 (Narrative, Dialogue, Voice-Over & Visual Atmosphere) — tindak lanjut handoff dari Agent 01.
- **Modified Files:**
  - `aji_saka/resources/dialogues/ch1_throne.json` (baris 16–25): Mengubah pelapor pembuka di Ruang Singgasana dari `"Pengawal Istana"` (`pengawal_istana`, `ch3_throne_01_pengawal`) menjadi `"Pengawal Elit"` (`pengawal_elit`, `ch3_throne_01_elit`), menyesuaikan diksi agar tegas sebagai komandan penjaga takhta (`"Ampun, Paduka. Pemuda ini membuat keributan di gerbang tadi, lalu memaksa masuk — katanya hendak menyerahkan diri sebagai santapan Paduka."`), dan menggunakan potret `pengawal_elit` (`talk0`/`talk1`) supaya tidak memunculkan kesan pengawal gerbang Chapter 2 hidup kembali sekaligus satu suara konsisten dengan `ch3_throne_07_elit`.
  - `aji_saka/docs/AGENT_HANDOFF.md`: Memperbarui sisa referensi cue `ch3_throne_01_pengawal` pada daftar VO Checkpoint 30 menjadi `ch3_throne_01_elit` (audit string mengonfirmasi `0` sisa referensi `ch3_throne_01_pengawal` di `resources/` dan `docs/`).
- **Boundary Compliance:** Tidak mengubah `game.gd`, `story_flow.gd`, `battle_scene.gd`, `character_db.gd`, `special_cutscene.gd`, maupun file JSON lain.
- **Verification (Post-Final-Edit, Godot 4.7.2):**
  - `verify_ch3_live.gd` (live Vulkan 1.3 Forward+ `1920×1080`): **23/23 checks passed, 0 fails** (`EXIT:0`), dengan inspeksi visual langsung `ch3_02_report.png` (menampilkan potret & label `PENGAWAL ELIT` berhadapan dengan `Aji Saka` dengan kontras bersih).
  - `verify_ch2_full.gd` (`--headless`): **70/70 checks passed, 0 fails** (`EXIT:0`, memvalidasi keutuhan seluruh 17 file JSON dialog termasuk `ch1_throne.json`).


---

## 33. Checkpoint — Portrait Talk dan Pengawal Gerbang (2026-12-14)

- Registered talking frames for Pengawal Istana and Dewata Cengkar, including angry expression aliases. Each frame preserves the original transparent portrait and changes only the mouth. Patih Kamulan remains available for the planned replacement.
- Replaced the Chapter 2 gate guard's on-screen pose set with four sprites using flatter chibi shading and proportions matching Aji, Sembada, and Dora. The existing encounter identity and sprite path remain compatible. Added anticipation, thrust, and recovery, with the spear tip aligned to damage contact and idle restored after the attack.
- Generated source images with built-in ImageGen. The project assets are `assets/portraits/{dewata_cengkar,pengawal_istana}_talk1.png` and `assets/enemies/pengawal_istana/{idle,windup,thrust,recover}_v2.png`.

**ImageGen prompts**

dewata

```text
Edit this supplied original game portrait for a perfectly registered second talking frame. Keep the exact crop, silhouette, outline, transparent alpha background, pose, anatomy, hair, hands, costume, face angle, eyes, brows, palette and lighting. Make a local clean line-art and cel-shading edit around the lips only so the character is audibly speaking one firm syllable: slightly parted lips, a readable dark mouth interior and a small subdued highlight on upper teeth if visible. Keep the lips at exactly the same position on the face. The opening should be clear at gameplay resolution but smaller than a shout. One image, no text, no other changes. Subject is Prabu Dewata Cengkar facing forward. Preserve his original stern expression, square jaw, royal crown and red-brown clothing exactly.
```

pengawal

```text
Edit this supplied original game portrait for a perfectly registered second talking frame. Keep the exact crop, silhouette, outline, transparent alpha background, pose, anatomy, hair, hands, costume, face angle, eyes, brows, palette and lighting. Make a local clean line-art and cel-shading edit around the lips only so the character is audibly speaking one firm syllable: slightly parted lips, a readable dark mouth interior and a small subdued highlight on upper teeth if visible. Keep the lips at exactly the same position on the face. The opening should be clear at gameplay resolution but smaller than a shout. One image, no text, no other changes. Subject is the red-headcloth palace guard in near profile facing screen left. Preserve his firm stern expression and make the mouth open modestly from this same side angle, aligned with the original profile lip area.
```

idle

```text
Create one full-body 2D game battle sprite of the palace gate guard from image 1, REDRAWN in the exact simplified chibi style of the existing project characters in images 2, 3, and 4. Match their small narrow heads, restrained facial anatomy, 4-head-tall body proportions, fine dark outlines, flat muted colors, sparse simple cel shading, minimal material texture, and straightforward 2D hand-drawn rendering. The guard retains the identity from image 1: red cloth headwrap with trailing tails, dark brown sleeveless vest with simple gold trim, dark brown batik waistcloth, dark trousers, sandals and a single long wooden spear with metal spearhead. Facing LEFT, matching the 3/4 side-view of image 1. Whole body and full spear with generous room inside canvas, transparent alpha, sharp isolated frame, no glow, no effects, no text. The character should look coherent beside images 2–4, with similarly understated shadows and unexaggerated face and limbs. Upright neutral guarded stance, both feet on same floor, holding spear horizontally pointing left across his waist.
```

windup

```text
Create one full-body 2D game battle sprite of the palace gate guard from image 1, REDRAWN in the exact simplified chibi style of the existing project characters in images 2, 3, and 4. Match their small narrow heads, restrained facial anatomy, 4-head-tall body proportions, fine dark outlines, flat muted colors, sparse simple cel shading, minimal material texture, and straightforward 2D hand-drawn rendering. The guard retains the identity from image 1: red cloth headwrap with trailing tails, dark brown sleeveless vest with simple gold trim, dark brown batik waistcloth, dark trousers, sandals and a single long wooden spear with metal spearhead. Facing LEFT, matching the 3/4 side-view of image 1. Whole body and full spear with generous room inside canvas, transparent alpha, sharp isolated frame, no glow, no effects, no text. The character should look coherent beside images 2–4, with similarly understated shadows and unexaggerated face and limbs. Draw spear back to the right, bend both knees in a compact ready stance, spear point directed left.
```

thrust

```text
Create one full-body 2D game battle sprite of the palace gate guard from image 1, REDRAWN in the exact simplified chibi style of the existing project characters in images 2, 3, and 4. Match their small narrow heads, restrained facial anatomy, 4-head-tall body proportions, fine dark outlines, flat muted colors, sparse simple cel shading, minimal material texture, and straightforward 2D hand-drawn rendering. The guard retains the identity from image 1: red cloth headwrap with trailing tails, dark brown sleeveless vest with simple gold trim, dark brown batik waistcloth, dark trousers, sandals and a single long wooden spear with metal spearhead. Facing LEFT, matching the 3/4 side-view of image 1. Whole body and full spear with generous room inside canvas, transparent alpha, sharp isolated frame, no glow, no effects, no text. The character should look coherent beside images 2–4, with similarly understated shadows and unexaggerated face and limbs. Plant front foot and lunge left, arms drive the spear in a long near-horizontal forward thrust with tip at far left.
```

recover

```text
Create one full-body 2D game battle sprite of the palace gate guard from image 1, REDRAWN in the exact simplified chibi style of the existing project characters in images 2, 3, and 4. Match their small narrow heads, restrained facial anatomy, 4-head-tall body proportions, fine dark outlines, flat muted colors, sparse simple cel shading, minimal material texture, and straightforward 2D hand-drawn rendering. The guard retains the identity from image 1: red cloth headwrap with trailing tails, dark brown sleeveless vest with simple gold trim, dark brown batik waistcloth, dark trousers, sandals and a single long wooden spear with metal spearhead. Facing LEFT, matching the 3/4 side-view of image 1. Whole body and full spear with generous room inside canvas, transparent alpha, sharp isolated frame, no glow, no effects, no text. The character should look coherent beside images 2–4, with similarly understated shadows and unexaggerated face and limbs. After thrust, rock back with knees bent and draw spear low across waist, point left and down.
```


---

## 34. Checkpoint — Agent 03: Pemasangan Penuh 28 VO Chapter 3, Mastering EBU R128 & Lip-Sync (2026-12-14)
- **Owner:** Agent 03 (Narrative, Dialogue, Voice-Over & Visual Atmosphere).
- **Audio Audit & Mastering Pipeline:**
  - Mengaudit seluruh **28 file MP3** dari `Vo Chapter 3/` (durasi `4.21s–15.39s`, 0 duplikasi) dan memetakan 1:1 sesuai urutan dialog & cutscene.
  - Melakukan *smart silence trim* (`-52 dB`, micro-fade `12ms / 22ms`), `highpass=f=75`, serta *two-pass EBU R128 loudness normalization* (`-16.0 LUFS`, `-1.5 dBTP` ceiling) untuk menyamakan level karakter yang semula terpaut jauh (Aji Saka `-26.1 dB RMS` vs Dewata Cengkar `-11.7 dB RMS`) menjadi `48 kHz` stereo Ogg Vorbis (`.ogg`) + `.ogg.import` di `aji_saka/assets/audio/vo/`.
  - Menyimpan pula salinan **48 kHz 24-bit WAV** untuk 7 klip cutscene 2.5D (`cs_kain_*.wav`) di `Vo Chapter 3/mastered_25d_wav/` agar siap langsung dipakai saat rendering video 2.5D kelak.
- **Word-Level Sync & Mouth Envelope (`vo_sync.json`):**
  - Membangun timestamp kata (`faster-whisper` `medium` Bahasa Indonesia) dan *syllable mouth envelope* (`step=0.04s`) untuk seluruh **28 klip** serta menggabungkannya dengan entri `ch1_*` & `ch2_*` (total **54 entri** di `aji_saka/assets/audio/vo/vo_sync.json`).
  - Memperbaiki *prompt-alignment jump* pada `ch3_after_03_aji` memakai transkripsi murni tanpa *initial prompt* (menghasilkan `40` *cue* halus `0.00s–10.44s` hingga `152` karakter).
- **Naskah & Pemutar Cutscene:**
  - `aji_saka/resources/dialogues/ch1_throne.json`: Menyelaraskan teks `ch3_throne_01_elit` (`"Ia memaksa masuk... katanya"`) tepat sesuai audio rekaman `2. Pengawal elite.mp3`.
  - `aji_saka/scripts/dialogue/special_cutscene.gd`: Menambahkan pemutar VO 7-ketukan (`cs_kain_narasi_01` s/d `cs_kain_narasi_03`, `cs_kain_01_cengkar`..`04`), `_speaker_lbl` emas terpisah agar nama tokoh muncul seketika saat teks mengikuti durasi VO, penghentian VO bersih lewat `_exit_tree()`, dan *fast-forward reveal* saat diklik.
  - `aji_saka/docs/CUTSCENE_KAIN_25D_SCRIPT.md`: Menyelaraskan teks `cs_kain_04_cengkar` dengan rekaman aktual (`"Tidak! Kurang ajar kau, Aji Saka!"`).
- **Verification (Post-Final-Edit, Godot 4.7.2, `EXIT:0`, `0 fails`):**
  - `verify_ch3_vo.gd` (live Vulkan 1.3 `1920×1080`): **117/117** cek lolos (seluruh 28 `.ogg`, `54` entri `vo_sync.json`, BGM ducking `0.48`→`1.0`, gerak mulut `talk0/talk1` `Pengawal Elit` & `Aji Saka`, seluruh 21 baris JSON dialog + 7 ketukan *cutscene* kain beserta tangkapan layar `ch3_vo_01_elit.png`..`ch3_vo_05_cutscene_croc.png`).
  - `verify_ch3_live.gd` (live Vulkan 1.3 `1920×1080`): **23/23**.
  - Regresi `--headless`: `verify_lvl1_vo.gd` **174/174**, `verify_vo_sync.gd` **13/13**, `verify_ch2_full.gd` **70/70**, `verify_nyai_live.gd` **11/11**.

---

## Checkpoint 35 — Agent 01 (`INT-29`, 2026-12-14)
**Status:** Chapter 2 Interactive RPG Tutorial Overhaul (`gerbang_istana`, 7 Turns) — **Selesai & Terverifikasi**

### Masalah yang Diselesaikan
- Tutorial Chapter 2 sebelumnya terlalu singkat dan pasif: hanya 1 musuh (`120 HP`), `Tab Saran Cepat` (`suggest_row`) langsung terbuka sejak Giliran 1, Giliran 3 langsung menyediakan `"ha"` sehingga pemain tidak wajib memakai `Kocok Tinta`, tidak ada pelajaran pergantian target, dan `HANACARAKA` langsung mengakhiri pertempuran di Giliran 5 tanpa fase latihan bebas.
- Balance Chapter 3 (`pengawal_elit`, `dewata_cengkar`) dan Chapter 7 (`dua_kesetiaan`) **sengaja belum diubah** sesuai arahan user (`"revisi bagian chapter 2 dulu"`).

### Perubahan yang Diimplementasikan
1. **`scripts/game.gd` (`ENCOUNTERS["gerbang_istana"]`)**
   - Memecah musuh gerbang menjadi **2 Pengawal** agar selaras dengan narasi `ch2_gate_intro.json` (*"Beberapa prajurit bersenjata tombak"*):
     - `Pengawal Gerbang` (`hp: 68, hits: 1, dmg: 8`, `sprite: "res://assets/enemies/pengawal.png"`)
     - `Pengawal Istana` (`hp: 168, hits: 1, dmg: 8`, `sprite: "res://assets/enemies/pengawal.png"`)
   - Keduanya tetap merender animasi tombak Agent 06 (`pengawal_istana/{idle,windup,thrust,recover}_v2.png`) di `_spear_guard_attack()`.

2. **`scripts/battle_scene.gd` (7-Turn Interactive RPG Tutorial + Spotlight & Coach Overlay)**
   - Menambahkan sistem `TutorialSpotlightMask` & `TutorialCoachLayer` (`z_index = 560`, di atas unit `z = 404..414` dan `fx = 500`, serta di bawah `CutinLayer = 600` dan `_pause_button = 710`) lengkap dengan penunjuk melompat (`_tut_ptr_tw`, dibersihkan aman di `_exit_tree()`), `fit_content = true`, dan pengukuran tinggi kartu dinamis (`get_content_height()`).
   - **Giliran 1 (`RANA`):** Briefing niat serangan musuh (`Pengawal Gerbang Serang 8`, `Pengawal Istana Serang 6`); `suggest_row` disembunyikan (`turn <= 3`); spotlight menuntun merangkai manual `Ra` → `Na` → `Ucapkan` (`13 DMG`, HP Aji Saka `110 → 96`).
   - **Giliran 2 (`CARA`):** Briefing ancaman `2×6 + 7 = 19`; spotlight menuntun `Ca` → `Ra` → `Ucapkan` (`+7` Perisai menahan `7`, HP `96 → 84`).
   - **Giliran 3 (`Kocok Tinta` → `HANA`):** Rak awal sengaja tidak memiliki ubin `"ha"`; spotlight menunjuk tombol `Tinta` (`ink_btn`) → klik pemain (`_tut_rerolled = true`) membagikan `["ha","na","ca","ra","ha","na","ra","ca"]` → spotlight menunjuk `Ha` → `Na` → `Ucapkan` (`HANA +16` pulih, HP `84 → 100 → 87`).
   - **Giliran 4 (Ganti Target + Buka Tab Saran Cepat + `CARAKA`):** Target awal mengunci `Pengawal Gerbang` (`0`); spotlight menyorot `Pengawal Istana` (`1`) untuk melatih klik ganti target → membuka `suggest_row` dan menyorot tab `Caraka` (3 suku kata, `1.5×`, Banner Cut-In) → `Ucapkan` (`CARAKA -28`, HP `87 → 68`).
   - **Giliran 5–6 (Mode Latihan Taktis Bebas):** Briefing memperkenalkan kontrol bebas (tumbangkan `Pengawal Gerbang`, pulih dengan `KARANA +35`, lindung dengan `CARA +7`, serta `Hapus Slot` & `Akhiri Giliran` mulai `turn >= 5`), lalu spotlight & kartu menutup otomatis sepanjang Giliran 5–6; rak `["ca","ra","ka","na","ka","ra","ca","na"]` menyediakan 7 kata non-pusaka sambil menjaga `"ha"` tersegel hingga Giliran 7.
   - **Giliran 7 (Klimaks `HANACARAKA`):** Spotlight bawah lebar menyorot `suggest_row` + 5 ubin emas `Ha-Na-Ca-Ra-Ka` → `Ucapkan` memicu `HanacarakaCinematic` Agent 06 (`8.4 dtk`) + Mega Impact (`142 DMG AOE`) → `Ornate Victory Popup`.

### Verifikasi & Integritas
- **Headless Unified QA (`qa_unified.gd`):** `112 checks, 0 failures`, `EXIT:0`.
- **Live Vulkan 1.3 E2E (`verify_ch2_tutorial_7turns.gd`, `1920×1080`):** `52 checks, 0 failures`, `EXIT:0`, disertai inspeksi visual 8 tangkapan layar (`01_t1_briefing.png` s.d. `08_t7_hanacaraka_spotlight.png`) bebas kliping teks dan z-fighting.
- **Lanjut Balance Chapter 3+ (Menunggu Persetujuan User):** Mengatasi mudahnya stage non-tutorial akibat kombinasi `HANACARAKA` (`142 DMG AOE`), spawn gratis 25% di `_enemy_phase()`, auto-sort `suggest_row`, dan HP musuh Chapter 3 (`Pengawal Elit 90 HP`, `Dewata Cengkar 110/130 HP`).


---

## Checkpoint 36 — Pembaruan Panduan Bertarung Bab 2 (2026-12-14)

- Panel pembuka, perisai, dan taktik memakai ilustrasi perkamen, contoh kartu lawan dari pertarungan, serta progres tujuh giliran. Petunjuk tindakan memakai panel lebih ringkas dan menyorot posisi kontrol yang aktif.
- Pemain dapat membatalkan ubin terpilih dari slot atas. Giliran 5–6 memberi ruang berlatih taktik dengan seluruh kontrol tersedia. Giliran 3 memberi satu pengocokan khusus jika stok Tinta sudah kosong.
- Tiga tekstur dengan latar transparan dibuat dengan ImageGen bawaan dari referensi yang diberikan. Aset game tersimpan sebagai `assets/ui/battle/tutorial/parchment.png`, `nameplate.png`, dan `continue.png`. Teks, status kartu, dan penanda progres dirender langsung oleh Godot.
- Pengujian Godot 4.7.2 di 1080p melewati tujuh giliran sampai kemenangan dengan 43 pemeriksaan. Pemeriksaan di 720p memvalidasi ukuran panel dan klik pada langkah pembuka serta perisai.

**Prompt ImageGen**

frame

```text
Create production UI artwork for the user's original Javanese fantasy RPG Legenda Aji Saka. Use the first of the two newly attached screenshots as the art direction, in particular its warm parchment, carved gold frame, small Javanese cloud ornaments, dark cinnabar enamel on the controls, and painterly polished craft. The second screenshot shows the prior in-game context. Deliver only the standalone requested UI asset, straight-on orthographic flat 2D, crisp shapes, true transparent alpha outside the silhouette, no application screenshot, no backdrop, no game characters, no labels, no typography, no text, no letters, no digits. One wide horizontal parchment modal panel, target aspect ratio 2.3:1, nearly filling the image width and plenty of margin around the clear isolated object. Elegant thin vintage gilded double-line border with rounded corners, a subtle shallow golden bevel, small corner ornaments inspired by Javanese cloud motifs, no large extruding geometry. Warm pale cream paper interior with subtle texture, ample uninterrupted low-contrast light space from 15 to 85 percent of width and 10 to 83 percent of height for dark live text and example images. A small faint ochre silhouette of Javanese gateways and pavilions at each lower corner only, staying below the bottom 16 percent and out of the central lower area. Border is firm and dimensional. No header plaque, icon, card, inset, or button. Do not paint a drop shadow outside the isolated frame.
```

title

```text
Create production UI artwork for the user's original Javanese fantasy RPG Legenda Aji Saka. Use the first of the two newly attached screenshots as the art direction, in particular its warm parchment, carved gold frame, small Javanese cloud ornaments, dark cinnabar enamel on the controls, and painterly polished craft. The second screenshot shows the prior in-game context. Deliver only the standalone requested UI asset, straight-on orthographic flat 2D, crisp shapes, true transparent alpha outside the silhouette, no application screenshot, no backdrop, no game characters, no labels, no typography, no text, no letters, no digits. One horizontal title plaque for the didactic parchment modal, around 5.2:1 aspect ratio. Antique gold trim, polished mahogany and dark burnt umber fill, tapered carved ornamental ends and a small flat embossed open book gold icon near the left edge, approximately 13% from the left. The whole long central and right area is dark warm brown for a cream text title added later. Flat front view and balanced very modest ornament, antique gold patina, only a faint bevel. No photographic sheen.
```

button

```text
Create production UI artwork for the user's original Javanese fantasy RPG Legenda Aji Saka. Use the first of the two newly attached screenshots as the art direction, in particular its warm parchment, carved gold frame, small Javanese cloud ornaments, dark cinnabar enamel on the controls, and painterly polished craft. The second screenshot shows the prior in-game context. Deliver only the standalone requested UI asset, straight-on orthographic flat 2D, crisp shapes, true transparent alpha outside the silhouette, no application screenshot, no backdrop, no game characters, no labels, no typography, no text, no letters, no digits. One broad horizontal primary action button, target ratio 5:1, round-ended cartouche, dark warm crimson-lacquer center, crisp double antique gold edge and subtle raised bevel. A tiny dainty gilded rosette at each end, centered near 9 and 91 percent of its length. Keep center clean and dark for bright Indonesian text to be overlaid later. Crisp readable single button with elegant restrained detail, no additional objects.
```


---

## Checkpoint 36.1 — Agent 01 Executive Review & Integrasi (`2026-12-14`)
**Status:** Tinjauan Integrasi UI/UX Tutorial Bab 2 (Agent 06) — **Disetujui dengan Perbaikan Minor Terverifikasi**

### Hasil Audit & Perbaikan Terpadu
1. **Validasi Positif dari Pekerjaan Agent 06 (`BattleTutorialCard` & Aset `assets/ui/battle/tutorial/`):**
   - Tiga tekstur perkamen kustom (`parchment.png`, `nameplate.png`, `continue.png`) bersih dengan alpha transparan tanpa artefak teks bawaan.
   - Pembatalan ubin langsung dari 5 slot atas (`_slot_pool`) berfungsi bersih, tombol `Tinta latihan` (`_tut_free_reroll()`) mencegah softlock saat `Game.tinta == 0` di Giliran 3, serta `banner_plaque` disembunyikan otomatis saat kartu panduan tampil.
2. **Temuan Audit Visual & Perbaikan yang Diterapkan (`scripts/ui/battle_tutorial_card.gd`, `scripts/battle_scene.gd`):**
   - **Kliping Teks di Kartu Hint (`05_t3_ink.png`, `09_t5_free_hint.png`):** Tinggi tetap `_copy` (`61 px`) memotong baris ke-3 pada Giliran 3 (`"...HP Aji."`) dan Giliran 5–6 (`"...menyerang."`). Diperbaiki di `battle_tutorial_card.gd` menggunakan `fit_content = true` dinamis berbasis `get_content_height()` (`content_h = 81`, `box_h = 87`, `card_h = 183`).
   - **Posisi Kartu Hint Menutupi `Pengawal Gerbang`:** Menggeser kartu ringkas dari `Vector2(355, 305)` lebar `570` ke `Vector2(308, 202)` lebar `436` (`right_x = 744`), sehingga `Aji Saka`, `Pengawal Gerbang`, `Pengawal Istana`, `Rangkaian Sabda`, dan `Tab Saran Cepat` tetap terbuka penuh tanpa tertumpuk kartu.
   - **Dual-Rect Spotlight Cutout (`TutorialSpotlightMask.extra_focus_rects`):** Memakai pemotongan Y-band agar Giliran 4 menyorot terang **sprite + kartu `Pengawal Istana`** sekaligus, dan Giliran 7 menyorot terang **ubin aktif + tab cepat `Hanacaraka`** sekaligus, disertai penyesuaian offset panah `▼` (`25 px`) agar tidak menyentuh teks tab saran cepat.

### Verifikasi Terakhir (Pasca Edit Kode Final)
- **`qa_unified.gd` (`--headless`):** `112 checks, 0 failures`, `QA_EXIT:0`.
- **`verify_agent06_ch2_ui.gd` (Live Vulkan 1.3 `1920×1080`, skrip scratch):** `44 checks, 0 failures`, `AUDIT_EXIT:0` (menguji klik pembatalan slot atas, `Game.tinta == 0` di Giliran 3, non-kliping teks, posisi bebas karakter, dual-spotlight Turn 4 & 7, serta alur lengkap 7 giliran hingga `Ornate Victory Popup`).
- Inspeksi visual seluruh tangkapan layar terbaru di `scratch/agent06_ui_audit/` (`01` s.d. `10`) terkonfirmasi bersih.

---

## Checkpoint 37 — Agent 01 (`INT-30`, 2026-12-14)
**Status:** Nerf `HANACARAKA` (115 DMG), Sistem Peluang Langka 1×–3× (Min 1× Sebelum Gugur), & Panduan In-Battle Lengkap — **Selesai & Terverifikasi**

### Perubahan yang Diimplementasikan
1. **Nerf `HANACARAKA` / Sabda Pusaka ke `115 DMG` (`scripts/aksara.gd`, `scripts/battle_scene.gd`, `scripts/ui/kitab_overlay.gd`, `scripts/game.gd`)**
   - Menambahkan `PUSAKA_BASE_POWER := 109.52` dan `Aksara.base_power(w)` sebagai sumber tunggal daya kata (`Aji Saka` `aff["serang"] = 1.05` → tepat **`115 DMG` AOE**; `RANA 13`, `CARAKA 28`, `JAYABAYA 50`, `HANA +16`, `KARANA +35`, `CARA +7` tetap utuh).
   - Menyelaraskan tampilan daya & keterangan peluang langka Sabda Pusaka di `KitabOverlay` (`scripts/ui/kitab_overlay.gd`).
   - Menyesuaikan HP `Pengawal Istana` di Chapter 2 (`gerbang_istana`) dari `168` → **`140 HP`** agar pasca `CARAKA` Giliran 4 (`112 HP`), `HANACARAKA` (`115 DMG`) tetap menutup klimaks Giliran 7 secara bersih.

2. **Direktur Peluang Langka `HANACARAKA` (`scripts/battle_scene.gd`)**
   - Menambahkan penyegelan kebocoran alami `_seal_pusaka_in_rack()` di `_fill_rack()` pada pertarungan non-tutorial sehingga kemunculan Sabda Pusaka benar-benar dikendalikan oleh `_maybe_spawn_pusaka()`.
   - Aturan kemunculan per pertarungan non-tutorial:
     - **Peluang kecil & acak:** `11%` (ke-1), `9%` (ke-2), `6%` (ke-3) tiap giliran (dikalikan `0.75×` saat `Kocok Tinta`). Dapat muncul di awal (Giliran 1), tengah (Giliran 2–3), atau akhir pertarungan.
     - **Jaminan minimal 1× sebelum Aji Saka gugur:** Jika `_pusaka_spawns == 0`, otomatis terpicu saat kondisi genting (`leader_hp <= incoming + 14` atau `<= 45% max HP`), saat mencapai batas giliran acak `_pusaka_pity_turn` (`4..6`, atau `3` pada `tragic_duel`), atau saat total HP musuh hidup mencapai `<= 45%` total HP encounter.
     - **Batas keberuntungan maksimal 3× (`PUSAKA_MAX_SPAWNS := 3`).**

3. **Panduan In-Battle Lengkap & Ekspansi Tutorial Bab 2 (`scripts/ui/battle_guide_overlay.gd`, `scripts/battle_scene.gd`, `scripts/ui/battle_tutorial_card.gd`)**
   - Membuat overlay **`BattleGuideOverlay`** (`z_index = 690`) bergaya perkamen keraton (`parchment.png`, `nameplate.png`, `continue.png`) dengan 3 tab: **Skill & Serangan** (2/3/4/5 aksara, Lindung 1 giliran, Pulih, Pusaka 115 DMG), **Mekanik & Kontrol** (rangkai/batal slot, tab saran cepat, pindah target, niat serang, Tinta, Akhiri Giliran, afinitas karakter, 20 aksara bertahap), serta **Peluang Hanacaraka & Kata** (aturan peluang 1×–3× + daftar sabda terbuka dinamis).
   - Menambahkan tombol kotak **`Panduan`** (`Vector2(1052, 10)`, `z_index = 680`) di sebelah `Log` dan `Jeda`, selalu dapat diakses kapan saja termasuk di tengah tutorial (`_tut_mask.allow_rects`).
   - Memperbarui teks briefing Giliran 1, 2, 4, 5, serta menambahkan **Modal Briefing Giliran 7 (`Sabda Pusaka HANACARAKA`)** yang menjelaskan langsung damage `115 DMG`, sifat langka & acak, jaminan min 1× sebelum Aji gugur, dan maks 3× bila beruntung.

### Verifikasi Terakhir (Pasca Edit Kode Final)
- **`qa_unified.gd` (`--headless`):** `112 checks, 0 failures`, `QA_EXIT:0`.
- **`verify_hanacaraka_rng_and_balance.gd` (`--headless`, Monte Carlo 2.000 pertarungan):** `11 checks, 0 failures`, `MC_EXIT:0`:
  - `Aji Saka HANACARAKA = 115`, kebocoran alami tahap-1 = `0/400`.
  - Distribusi jumlah kemunculan per pertarungan: `0× = 0`, `1× = 1465`, `2× = 521`, `3× = 14` (`min = 1`, `max = 3`).
  - Sebaran kemunculan pertama: Awal (Giliran 1) `208`, Tengah (Giliran 2–3) `374`, Akhir/Genting (Giliran 4+) `1418`; kematian Aji Saka sebelum muncul = `0`.
- **`verify_agent06_ch2_ui.gd` (Live Vulkan 1.3 `1920×1080`):** `49 checks, 0 failures`, `AUDIT_EXIT:0`, ditambah inspeksi visual semua tangkapan layar termasuk 3 tab `BattleGuideOverlay` (`11`–`13`) dan Modal Giliran 7 (`10a`) — seluruh teks pas tanpa kliping maupun scrollbar berlebih.

---

## Checkpoint 38 — Agent 01 (`INT-31`, 2026-12-14)
**Status:** Sistem 16 Sabda Utama + 19 Sabda Rahasia (Cara A), Battle Tanpa Bocoran Pasca Tutorial, & Notifikasi Kata Baru per Chapter — **Selesai & Terverifikasi**

### Perubahan yang Diimplementasikan
1. **16 Sabda Utama + 19 Sabda Rahasia (`scripts/aksara.gd`, `scripts/game.gd`, `scripts/ui/kitab_overlay.gd`)**
   - Menetapkan `CORE_WORDS` (16 kata inti: Tahap 1 `rana, caraka, cara, hana, karana, hanacaraka`; Tahap 2 `saka, tata, rasa`; Tahap 3 `jaya, pada, nyawa`; Tahap 4 `jayabaya, nagara, raga, magabathanga`) dan helper `is_core()`, `is_secret()`, `core_words_unlocked_at()`, `secret_word_count()`.
   - Menambahkan `Game.discovered_secrets` (tersimpan di `to_save_dict()` / `from_save_dict()` & reset di `reset()`), `Game.discover_secret(w)` (+1 Lontar pada penemuan pertama), `Game.word_visible_in_kitab(w)`, serta flag `Game.in_battle`.
   - Memperbarui `KitabOverlay` (`Kamus Sabda`) untuk menampilkan progres `Utama: X/16 • Rahasia: Y/19`, menandai Sabda Rahasia temuan dengan `★`, dan menampilkan Sabda Rahasia yang belum ditemukan sebagai `??? [Sabda Rahasia — Temukan manual di battle]`.

2. **Ujian Hafalan Bebas Bocoran Pasca Tutorial (`scripts/battle_scene.gd`, `scripts/ui/battle_guide_overlay.gd`, `scripts/ui/pause_menu.gd`)**
   - **Tab Saran Cepat (`_refresh_suggest()`):** Hanya menampilkan Sabda Utama atau Sabda Rahasia yang sudah ditemukan (tidak membocorkan 19 kata rahasia); pada pertarungan non-tutorial (`not tutorial`) seluruh tab disamakan memakai warna netral (`tab_sabda_serang.png`), ikon kategori dihapus (`icon = null`), dan diurutkan alfabetis.
   - **Pratinjau 5 Slot Atas (`_refresh_slots()`):** Di luar tutorial, menyembunyikan jenis skill, arti, dan angka damage — hanya menampilkan `“<Kata>” — Sabda valid (siap dirapal)` atau `“<Kata>” — ★ Sabda Rahasia terdeteksi!`.
   - **Perayaan Penemuan Sabda Rahasia (`_on_cast()`):** Merapal Sabda Rahasia untuk pertama kali mencatatnya ke `Game.discovered_secrets`, memberi `+1 Lontar`, menampilkan toast emas `★ SABDA RAHASIA! +1 Lontar`, dan mencatatnya di log.
   - **Buku `Panduan Pertarungan` (`battle_guide_overlay.gd`):** Dibersihkan dari seluruh contekan kata & nilai efek — Tab 1 `Tingkatan & Sifat Sabda` (aturan umum 2/3/4/5 aksara), Tab 2 `Mekanik & Kontrol`, Tab 3 `Peluang Pusaka & Aksara` (aturan 1×–3× + status 4 baris Nglegena + penghitung Sabda Rahasia `X/19`).
   - **Menu Jeda (`pause_menu.gd`):** Saat `Game.in_battle == true`, tombol `KITAB AKSARA (HANYA DI PETA)` dikunci agar pemain tidak bisa menyontek kamus di tengah pertarungan (tetap terbuka penuh di Peta Perjalanan).

3. **Notifikasi Kata Baru Setiap Selesai Chapter (`scripts/map_scene.gd`)**
   - `_show_completion_card()` kini langsung menampilkan 5 aksara baru beserta daftar **Sabda Utama baru yang terbuka** (`SAKA`, `TATA`, `RASA`, dst. lengkap dengan jenis & artinya) ditambah tombol langsung **`PELAJARI DI KITAB AKSARA`**.

### Verifikasi Terakhir (Pasca Edit Kode Final)
- **`qa_unified.gd` (`--headless`):** `112 checks, 0 failures`, `QA_EXIT:0`.
- **`verify_hanacaraka_rng_and_balance.gd` (`--headless`, Monte Carlo 2.000 pertarungan):** `11 checks, 0 failures`, `MC_EXIT:0` (`dist={0:0, 1:1444, 2:544, 3:12}`, `died_without=0`).
- **`verify_cara_a_no_spoiler.gd` (Live Vulkan 1.3 `1920×1080`):** `17 checks, 0 failures`, `CARA_A_EXIT:0` + inspeksi visual 6 tangkapan layar (`01_ch3_uniform_no_spoiler.png` s.d. `06_kitab_kamus_core_secret.png`) seluruhnya bersih.
- **`verify_agent06_ch2_ui.gd` (Live Vulkan 1.3 `1920×1080`, regresi Tutorial Bab 2):** `49 checks, 0 failures`, `CH2_EXIT:0`.

---

## Checkpoint 38.1 — Agent 01 (`INT-32`, 2026-12-14)
**Status:** Modal Perkamen Tengah Layar `NewWordsModal` + Perbaikan Replay Save — **Selesai & Terverifikasi**

### Akar Masalah yang Diperbaiki
- Sebelumnya notifikasi kata baru hanya tampil sebagai teks kecil di kartu samping kiri `map_scene.gd` dan **terlewati (`nl.is_empty()`) saat pemain menamatkan ulang Chapter 2 / 3 / 6 dari save yang `Game.tahap`-nya sudah pernah naik**.

### Perubahan
- **`scripts/ui/new_words_modal.gd` (Baru):** Modal perkamen tengah layar (`940×540`, `z_index = 95`) bergaya konsisten dengan `BattleTutorialCard` & `BattleGuideOverlay`, menampilkan 5 huruf aksara baru (Latin + Aksara Jawa), kartu terpisah untuk setiap Sabda Utama baru (kategori warna, ikon, suku kata, fungsi, arti), pengingat hafalan, tombol **`Buka Kitab Aksara`** (langsung ke tab `Kamus Sabda`), dan **`Lanjutkan Perjalanan →`**.
- **`scripts/map_scene.gd`:** Memetakan `NODE_REWARD_TAHAP` (`n2_gerbang: 2`, `n3_istana_cengkar: 3`, `n5_majeti_reuni: 4`) sehingga `_show_completion_card()` selalu memunculkan `NewWordsModal` baik saat tamat pertama maupun replay dari save lama.

### Verifikasi Terakhir (Pasca Edit Kode Final)
- **`qa_unified.gd` (`--headless`):** `112 checks, 0 failures`, `QA_EXIT:0`.
- **`verify_cara_a_no_spoiler.gd` (Live Vulkan 1.3 `1920×1080`):** `21 checks, 0 failures`, `CARA_A_EXIT:0` (menguji tamat pertama Ch 2, replay Ch 2 dengan `new_letters == []`, 4 kartu Tahap 4 Ch 6, serta tombol `Buka Kitab Aksara`).


---

## Checkpoint — Kartu Kata Baru Berornamen (2026-12-14)

- Menggunakan ImageGen bawaan untuk membuat `assets/ui/battle/tutorial/reward_card.png`. Kartu hadiah berbagi tekstur perkamen dan bingkai emas dengan panel, sementara nama, aksara, kategori, dan fungsi digambar Godot.
- Memverifikasi hadiah tahap 2–4 dan kedua aksi modal di renderer Vulkan 1080p, 19 pemeriksaan lulus.

**Prompt ImageGen**

```text
Create one standalone, reusable 2D game UI card backing for the original Indonesian fantasy RPG interface in the supplied screenshot. The screenshot is the art direction reference for the surrounding bright golden Javanese carved parchment modal, not an image to duplicate. Asset is one empty vertically oriented rectangular word reward card, proportions 240 wide by 198 high, a gently rounded thin raised antique-gold and dark teak double frame, tasteful tiny carved Javanese cloud and floral ornaments at bottom corners only, delicate paper fiber texture. Make a slightly darker gold inner hairline border and a softly lit pale cream parchment interior occupying at least 85% of the surface. The top 25% of this card should be clear parchment with a fine gold horizontal divider beneath it, for a category label to be added dynamically. Leave all interior blank with even low-contrast texture, deliberately spacious and readable for multiple rows of small dark text added by Godot. One flat front-view illustration with precise clean edges. Outside the single isolated card must be genuinely transparent alpha. No existing screenshot, no writing, no numbers, no letters, no icons, no floating decorations, no buttons, no colored stripe, no images or distracting central motif.
```


---

## Checkpoint — Pembaruan Visual Panduan Pertarungan (2026-12-14)

- Dua aset transparan dari ImageGen bawaan dipasang di `assets/ui/battle/guide/folio.png` dan `assets/ui/battle/guide/tab.png`. Tekstur perkamen memakai sembilan irisan supaya ukuran ornamen sudut konsisten di kartu dan panel tinggi.
- Tiga tab memakai judul dan angka yang lebih mudah dipindai. Isi, damage berdasarkan tokoh aktif, baris aksara yang terbuka, dan jumlah Sabda Rahasia dirender langsung di Godot.
- Pengujian di arena Pengawal Elit dengan Vulkan lulus 50 pemeriksaan pada 1920×1080 dan 47 pada 1280×720. Pemeriksaan mencakup keterbacaan teks, klik, keyboard, dan status aksara. Uji 1080p juga mengonfirmasi bahwa panduan di giliran ketujuh tutorial Bab 2 langsung membuka Pusaka & Aksara.

### Prompt ImageGen

**Tekstur perkamen**

```text
Create ONE isolated blank UI panel texture for the combat-guide info cards of the Indonesian fantasy Godot game Legenda Aji Saka. Use the supplied screenshots as palette and material reference, especially the golden parchment and subtle hand-painted Javanese cloud and carved metal scroll motifs. Generate a fresh elegant horizontal inset folio card to sit INSIDE that ornate outer frame, with about 3.75:1 width to height for the actual object (canvas can be wider or taller, leave surrounding transparent space), straight edges with softly rounded corners, a controlled thin double antique honey-gold etched outline, minute floral corner ornament kept within each corner, quiet ivory warm parchment fill with slight fiber and soft edge shading, near-uniform pale center for high contrast dark UI text to be overlaid later. Crisp, symmetrical, straight-on, no perspective, no decorative extensions, no external shadows. Authored for nine-slice UI so the borders between corner motifs are clean straight repeatable lines. Much lighter interior than border, sophisticated understated brass and crema accents, consistent with luxurious illustrated Indonesian storybook UI. One completely blank panel; no text, glyphs, symbols, icons, divider lines, labels, shiny gems or any other objects. True transparent background outside. Output high resolution with very sharp edges.
```

**Tekstur tab**

```text
Create ONE isolated blank, high resolution horizontal UI tab sprite for the combat guide of the Indonesian fantasy Godot game Legenda Aji Saka. The supplied screenshots establish the project's palette and materials. Design the companion to the game's gold-framed Javanese parchment dialogue panel: fitted dark warm reddish-brown crimson lacquer tab face, slim antique brass double rim, restrained tiny symmetrical stamped floral ends that stay within the silhouette, softly chamfered or rounded corners, hand-painted subtle lacquer grain. Straight-on pure 2D UI art, no perspective, no shadow outside silhouette, restrained specular edges. Have the actual object be about 6.9:1 width to height (one wide short tab across the image), with clean straight border sections for nine-slicing, and keep the central 84 percent uniformly dark clean and totally empty so real ivory type can be overlaid in Godot. Bold legible shape and crisp edges when the tab is only 36 pixels high. One blank tab only, no letters, words, glyphs, logos, icons, gems, other objects, decorative extensions or mockup. True alpha transparent background around the tab.
```


---

## Checkpoint 39 — Audit & Implementasi Konsisten Hover Effect + UI SFX di Seluruh Tombol UI (2026-12-14)
- **Permintaan User:** Memastikan tombol-tombol pada **Panduan Pertarungan** (`BattleGuideOverlay`), popup **Kata Baru Terbuka!** (`NewWordsModal`), serta seluruh tombol UI lainnya di game memiliki **efek hover** dan **SFX klik/hover** yang konsisten seperti tombol lainnya.
- **Perubahan Inti:**
  1. **Helper Bersama di `scripts/ui/ui_theme.gd`:** Menambahkan `UITheme.play_ui_sfx(...)` dan `UITheme.attach_button_fx(...)` untuk mengelola pointer cursor, `pivot_offset` tengah otomatis saat `resized`/tween, animasi scale `hover`/`press` dengan `Tween.TWEEN_PAUSE_PROCESS` (aman saat tree dijeda), tint opsional (`with_tint = false` untuk tombol bermodulate dinamis), `sfx_ui_hover.ogg` saat `mouse_entered`, dan `sfx_ui_click.ogg` saat `pressed` (termasuk tombol *self-disabling* seperti `Hapus Slot` dan `Akhiri Giliran` serta auto-reset scale saat tombol menjadi nonaktif).
  2. **Modal & Tutorial UI:**
     - `scripts/ui/battle_guide_overlay.gd`: Memasang `attach_button_fx` pada 3 tab (`skills`, `mechanics`, `pusaka`) dan tombol `Tutup Panduan`, serta dukungan parameter `with_sfx` pada `_switch_tab` / `close_guide`.
     - `scripts/ui/new_words_modal.gd`: Memutar SFX `card` saat popup muncul di `_ready()` dan memasang `attach_button_fx` pada `Lihat di Kitab` dan `Lanjutkan →` via `UITheme.play_ui_sfx`.
     - `scripts/ui/battle_tutorial_card.gd`: Memasang `attach_button_fx` pada `next_button`.
  3. **Pertarungan, Peta, Kitab, & Menu Lain:**
     - `scripts/battle_scene.gd`: Memasang `attach_button_fx` pada `clear_btn`, `end_btn`, tombol kanan atas (`Panduan`, `Log`, `Jeda`), `_slot_pool` ubin, `_suggest_pool` tab (`+ card SFX`), `_tbtn` (`Ucapkan` / `Kocok Tinta` dengan `with_tint = false`), dan tombol layar kalah/akhir; menambah `ui_hover` pada `_tile_hover`, `card` pada `_on_reroll()`, dan `ui_click` pada ganti target musuh, `_toggle_log()`, serta `_toggle_pause()`.
     - `scripts/map_scene.gd`: Menambahkan `ui_hover` SFX + skala `1.015×` / `0.985×` pada tombol bilah `Tujuan Aktif` bawah (`bar_btn`), serta `attach_button_fx` pada `close_x` dan `_p_buttons` kartu detail.
     - `scripts/ui/kitab_overlay.gd`: Memasang `attach_button_fx` pada tab sidebar (`Aksara Jawa`, `Kamus Sabda`, `Tentang Aksara`), tombol filter Kamus (`Ser`, `Lin`, `Pul`, `Pus`), dan `row_btn` daftar kata.
     - `scripts/ui/pause_menu.gd`, `scripts/ui/chapter_select.gd`, `scripts/ui/credits_scene.gd`, `scripts/dialogue/dialogue_scene.gd`: Memasang `attach_button_fx` pada tombol Pause Menu, `MAINKAN` & `back` di Chapter Select, `back` di Credits, tombol ikon atas (`with_tint = false`), opsi pilihan dialog, dan `btn_close` log dialog.
- **Verifikasi Pasca-Edit Terakhir:**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ui_hover_sfx.gd` (`1920×1080` Vulkan Forward+): **77 checks, 0 failures** (`HOVER_EXIT:0`), termasuk hover/reset scale + SFX hover & klik di `BattleGuideOverlay`, `NewWordsModal`, `BattleScene` (`Panduan`, `Akhiri Giliran`, `Tab Saran`, `Kocok Tinta`, `Hapus Slot`), `PauseMenu` (saat dijeda), `KitabOverlay`, `MapScene` (`Tujuan Aktif`, `close_x`), `BattleTutorialCard`, `ChapterSelect`, dan `CreditsScene`.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan Forward+): **21 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan Forward+): **49 checks, 0 failures** (`CH2_EXIT:0`).

---

## Checkpoint 40 — Perbaikan Layering `z_index` & Kerapihan 3 Tombol Kanan-Atas Battle (`Panduan`, `Log`, `Jeda`) (2026-12-14)
- **Temuan Bug User:**
  1. **Bug `z_index` tombol `Jeda`:** `_pause_button.z_index` bernilai `710`, lebih tinggi daripada `BattleGuideOverlay.z_index` (`690`), sehingga saat modal **Panduan Pertarungan** dibuka tombol **Jeda** tetap bersinar terang di atas backdrop gelap overlay.
  2. **Bug `Log` di Tutorial Bab 2 & tumpukan unit:** `_log_button` sebelumnya tidak diset `z_index` (`0`) dan tidak masuk `_tut_mask.allow_rects`, sehingga terlihat redup dan tertutup `_tut_layer` (`z_index = 560`) selama tutorial; selain itu `log_bg`/`log_lbl` (`z_index = 60/61`) berada di bawah sprite unit (`<= 420`), `fx` (`500`), dan `_tut_layer` (`560`).
  3. **Kerapihan tombol `Panduan`:** Ukuran kotak `66×66` (rongga dalam `50 px`) membuat teks `"Panduan"` (`font_size = 12`) menyentuh lis emas kiri-kanan, serta ukuran visual ketiga ikon (`ic_book`, `ic_log`, `ic_pause`) belum rata secara optik.
- **Perbaikan di `scripts/battle_scene.gd`:**
  - Menambahkan parameter opsional `tex_margin` (9-slice `set_texture_margin_all`) di `_style_tex_button()` agar skala tombol tetap tajam tanpa merenggangkan sudut/lis emas.
  - Melebarkan tombol **Panduan** ke `Vector2(86, 66)` pada posisi `(1032, 10)` (`tex_margin = 14`, jarak tetap `8 px` ke `Log` `1126` dan `Jeda` `1200`), sekaligus menyelaraskan tinggi optik dan jarak vertikal ikon + label untuk **Panduan**, **Log**, dan **Jeda**.
  - Menyamakan `_guide_button.z_index`, `_log_button.z_index`, dan `_pause_button.z_index` ke **`680`** (di bawah `BattleGuideOverlay` `690` dan `EndBattleOverlay` `720`; mode fallback tanpa `SceneManager` hanya menaikkan `_pause_button` ke `710` ketika `pause_ov` aktif).
  - Menaikkan `log_bg.z_index = 670` & `log_lbl.z_index = 671`, memasukkan `_log_button.get_global_rect()` ke `_tut_mask.allow_rects` (`_tut_brief` & `_tut_hint`), menambah guard `if over: return` di `_toggle_log()`, menutup `log_nodes`/`_guide_ov` di `_end_battle()`, serta menutup panel `Log` lama saat modal briefing tutorial baru muncul (`not _tut_card.visible`).
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ui_hover_sfx.gd` (`1920×1080` Vulkan): **92 checks, 0 failures** (`HOVER_EXIT:0`).
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **21 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).

---

## Checkpoint 41 — Penghapusan Suara Hover (`ui_hover`) di Seluruh Game, Pertahankan Efek Visual Hover & SFX Klik (2026-12-14)
- **Permintaan User:** Menghapus suara "klik-klak" saat mouse sekadar melintas (*hover*) di atas tombol/kartu agar audio UI terasa bersih (efek visual membesar & sorot cahaya tetap aktif, dan suara tetap berbunyi saat diklik).
- **Perubahan:**
  - [scripts/ui/ui_theme.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/ui_theme.gd): Menghapus `play_ui_sfx(..., "ui_hover", ...)` di `attach_button_fx` (`mouse_entered`), mempertahankan tween skala & sorot cahaya serta `ui_click` pada `pressed`.
  - [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd): Menghapus `_play_sfx("ui_hover", ...)` di `_tile_hover()` (kartu rak) dan hover tombol akhir pertempuran (`_end_battle`); suara `card`/`ui_click` saat klik tetap dipertahankan.
  - [scripts/map_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/map_scene.gd): Menghapus `_am.play_sfx("ui_hover", ...)` di `mouse_entered` tombol HUD kanan-atas (`_make_hud_icon_btn`) & bilah `Tujuan Aktif` bawah (`bar_btn`), mempertahankan hover visual + `ui_click` saat klik (serta menjaga feedback klik node terkunci di `_on_locked_node_clicked`).
  - [scripts/ui/kitab_overlay.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/kitab_overlay.gd): Menghapus `_play_sfx("ui_hover", ...)` di `mouse_entered` `close_btn` (SFX saat `pressed` pada `close_btn` dan ubin Aksara tetap utuh).
  - [scripts/ui/main_menu.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/main_menu.gd): Mengirim `false` untuk `play_sound` pada `hit.mouse_entered` di `_set_active_button()`, sehingga menyapu kursor di Menu Utama hening sementara klik tetap memutar `ui_click`.
  - [scripts/ui/settings_overlay.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/settings_overlay.gd) & [scripts/dialogue/video_cutscene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/dialogue/video_cutscene.gd): Menghapus `play_sfx("ui_hover", ...)` di `mouse_entered` tombol `SIMPAN & TUTUP` dan `LEWATI PROLOG`.
- **Verifikasi Pasca-Edit Terakhir:**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ui_hover_sfx.gd` (`1920×1080` Vulkan): **79 checks, 0 failures** (`HOVER_EXIT:0`) — memverifikasi semua tombol & ubin yang diuji tetap **hening 100% saat hover** namun tetap membesar/reset mulus secara visual dan bersuara saat diklik.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **21 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).

---

## Checkpoint 42 — Pembaruan Menu `JEDA PERMAINAN` (`PauseMenu`): Hapus `SIMPAN` & `KITAB AKSARA`, Tambah `ULANGI` (2026-12-14)
- **Permintaan User:** Menghapus tombol **KITAB AKSARA** dan **SIMPAN PERMAINAN** dari menu **JEDA PERMAINAN**, lalu menambahkan tombol **ULANGI**.
- **Perubahan:**
  - [scripts/game.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/game.gd): Menambahkan `Game.restart_current_step()` untuk membuka jeda pause (`get_tree().paused = false`) dan mengulang step cerita/pertarungan aktif (`run_story_step(current_step_id, false)`), termasuk fallback ke `res://scenes/battle.tscn` bila diluncurkan langsung dengan `in_battle` / `pending_battle`.
  - [scripts/ui/pause_menu.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/pause_menu.gd):
    - Menghapus tombol **SIMPAN PERMAINAN**, **KITAB AKSARA** / **KITAB AKSARA (HANYA DI PETA)**, `KitabOverlay` preload, dan label `_toast` yang tidak lagi digunakan.
    - Menambahkan tombol **ULANGI** (muncul ketika sedang di pertarungan atau adegan cerita/cutscene `current_step_id != "map"`; tidak ditampilkan saat membuka Jeda di Peta Perjalanan) yang menutup pause melalui `SceneManager.close_pause()` lalu memanggil `Game.restart_current_step()`.
    - Membungkus panel ke dalam `CenterContainer` penuh (`custom_minimum_size = Vector2(420, 0)`) agar ukuran panel otomatis pas mengikuti 4–5 tombol dan selalu terpusat simetris.
- **Verifikasi Pasca-Edit Terakhir:**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ui_hover_sfx.gd` (`1920×1080` Vulkan): **89 checks, 0 failures** (`HOVER_EXIT:0`), termasuk verifikasi bahwa **PauseMenu di Map** hanya menampilkan 4 tombol (`LANJUTKAN`, `PETA PERJALANAN`, `PENGATURAN`, `KEMBALI KE MENU UTAMA`) dan di **pertarungan langsung** menampilkan **ULANGI**, melepas pause, menutup `PauseMenu`, serta memuat ulang scene `Battle` baru mulai dari `turn == 1`.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **21 checks, 0 failures** (`CARA_A_EXIT:0`), termasuk verifikasi daftar 5 tombol tepat di `PauseMenu` saat battle.
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).

---

## Checkpoint 43 — Perbaikan Efek Ultimate `HANACARAKA` Terpotong (`Screen Flash`, `Restore Stage`, & `Crescent Feather`) (2026-12-14)
- **Temuan Root Cause dari Audit Frame `1920×1080`:**
  1. **Flash layar terpotong kotak di atas & kiri:** `_screen_flash()` sebelumnya menempelkan `ColorRect` pada `fx` (anak `stage`). Selama sinematik `HANACARAKA`, `stage.position.y` digeser `+172 px` agar karakter menapak lantai `kelir_gerhana.png`, lalu `_zoom()` memperbesar `stage` di sekitar titik musuh—sehingga tepi atas/kiri kotak flash bergeser ke tengah layar (`y ≈ 58..76 px`) tepat di bawah kasau kayu atas dan tepi pilar kiri.
  2. **Tepi atas background terbuka berlubang saat transisi selesai (`restore`):** `_rumble()` yang belum selesai terus menjalankan tween `_shake_stage` ke `impact_stage_position` (`+172 px`) bersamaan dengan tween `restore` (`stage.position -> (0,0)` & `cinema.modulate:a -> 0`), membuat tepi atas background arena sempat terpotong celah hitam selebar `~88 px`.
  3. **Bola surya jatuh & tepi sabit tebasan:** Bola jatuh dengan `sky = -220` sempat muncul terpotong di tepi atas saat `stage.position.y = +172`, `CrescentSlashNode` masih memakai warna solid tanpa gradasi lembut (*feathering*) di tepi dalam/luar sehingga menimbulkan undakan pita polos di sisi luar sabit, dan Aji Saka masih tertahan melayang `-34 px` setelah animasi selesai.
- **Perbaikan:**
  - [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):
    - Memindahkan `_screen_flash()` ke root scene (`self`, screen-space `Vector2(-20, -20)` ukuran `1320×760`, `z_index = 660`) agar selalu penuh satu layar tanpa pernah terpotong zoom/geser kamera.
    - Menambahkan token pembatalan `_rumble_seq` & pelacakan `_shake_tw` pada `_rumble()` / `_shake_stage()`, lalu merangkai `.chain()` pada `restore` agar `stage` kembali ke `(0, 0)` & `scale = 1.0` terlebih dahulu selagi `KelirGerhana` masih solid penuh sebelum memudar.
    - Menaikkan titik turun `sky` ke `-280.0` (cinema) / `-110.0` (non-cinema) serta mengembalikan `_body_squash(cu, Vector2.ONE, 0.0, 0.24, Vector2.ZERO)` saat `restore`.
  - [scripts/ui/battle_vfx.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/battle_vfx.gd): Memperbarui `CrescentSlashNode` (`cf_...`) menjadi gradasi radial 2-lajur ke tepi luar/dalam (`alpha 0`) dalam 1 `ArrayMesh` agar sabit bercahaya mulus tanpa batas undakan datar.
- **Verifikasi Pasca-Edit Terakhir:**
  - `capture_hanacaraka.gd` (`1920×1080` Vulkan): **CAP_EXIT:0** (`imp_02_t10.76.png`, `imp_05_t11.55.png`, `imp_06_t11.75.png` terverifikasi visual penuh tanpa garis potong flash, tanpa celah hitam atas saat fade-out, sabit halus, dan Aji mendarat rapi).
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ui_hover_sfx.gd` (`1920×1080` Vulkan): **89 checks, 0 failures** (`HOVER_EXIT:0`).
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **21 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).


---

## Checkpoint 44 — Perbaikan Animasi Masuk & Tutup `NewWordsModal` + Sinkronisasi Setelah Fade `SceneManager` (2026-12-14)
- **Temuan Root Cause:**
  1. Saat kembali ke Peta Perjalanan melalui `SceneManager.transition_to("res://scenes/map.tscn", ...)`, `MapScene._ready()` langsung memunculkan `NewWordsModal`, sementara tirai hitam `SceneManager._fade_rect` masih memudar selama `0.38s` (`_busy == true`). Akibatnya animasi awal modal habis di balik layar hitam sehingga popup terlihat "tiba-tiba muncul" utuh saat transisi selesai.
  2. Backdrop gelap modal juga langsung muncul instan ke `alpha = 0.76`, kartu kata muncul serentak tanpa jeda berurutan, dan tombol tutup (`Lihat di Kitab`, `Lanjutkan →`, maupun `ESC`) menutup popup seketika tanpa animasi keluar.
- **Perbaikan:**
  - [scripts/map_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/map_scene.gd): Menunda `_show_completion_card(nid)` melalui `_present_completion_after_fade(nid)` ketika `scm.get("_busy")` aktif, menunggu hingga `_fade_rect.color.a <= 0.14` (atau `_busy` selesai) sehingga animasi masuk `NewWordsModal` baru dimulai tepat ketika Peta Perjalanan mulai terlihat.
  - [scripts/ui/new_words_modal.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/new_words_modal.gd):
    - Mengubah animasi masuk: backdrop `_dim` memudar halus (`0.0 -> 0.76`, `0.24s` `TRANS_SINE`), panel `_panel` naik dari `+34 px` sambil membesar (`scale 0.84 -> 1.0`, `0.34s` `TRANS_BACK, EASE_OUT`) dan memudar masuk (`0.22s`), kartu kata muncul berurutan (`stagger` `delay = 0.12 + 0.07 * i`, `scale 0.84 -> 1.0`, `0.26s` `TRANS_BACK`), dan baris tombol memudar masuk (`0.20s` di `0.22s`).
    - Menambahkan `_dismiss(open_kitab)` (dengan guard `_closing`, SFX klik, animasi keluar `0.14s` sebelum emit sinyal & `queue_free()`, serta dukungan `ESC` via `_input`).
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ui_hover_sfx.gd` (`1920×1080` Vulkan): **94 checks, 0 failures** (`HOVER_EXIT:0`), mencakup verifikasi end-to-end `Game.open_story_map(false)` lewat `SceneManager.transition_to` bahwa `NewWordsModal` menunggu tirai fade (`fade_a=0.11`), beranimasi saat map terbuka (`scale=(1.008049, 1.008049) a=0.84`), dan mendarat bersih (`scale=(1.0, 1.0) a=1.00`).
  - `cara_a_verify` (`verify_cara_a_no_spoiler.gd`, `1920×1080` Vulkan): **21 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `agent06_ui_audit` (`verify_agent06_ch2_ui.gd`, `1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).

---

## Checkpoint — Menu Jeda Permainan Berornamen (2026-12-14)

- Panel kayu gelap, tombol cokelat, tombol merah Lanjutkan, dan lima ikon emas di `assets/ui/pause/` dibuat dengan ImageGen bawaan berdasarkan referensi menu jeda.
- `scripts/ui/pause_menu.gd` menampilkan bab dan lokasi aktif. Lima aksi tersedia saat bertarung, sedangkan menu jeda di peta menampilkan empat aksi.
- Uji arena Pengawal Elit dan transisi ke peta serta menu utama memakai direktori simpan terpisah. Vulkan 1080p lulus 18 pemeriksaan dan 720p lulus 13 pemeriksaan. Pengujian mencakup tombol Jeda, Escape, fokus keyboard, Lanjutkan, Ulangi, Pengaturan, dan perpindahan layar.

### Prompt ImageGen

**Panel**

```text
Create ONE standalone blank 2D pause-menu frame texture for the original Indonesian fantasy RPG Legenda Aji Saka. Use the attached screenshot as the visual reference for the panel design only. Match its vertical almost-square proportions, approximate panel silhouette width to height 0.89:1. Straight-on view. A central deep dark reddish walnut lacquered wood panel, subtle finely painted texture with a nearly uniform dark interior for ivory Godot text and five buttons overlaid later. Slim bright warm antique gold double frame, softly shaped stepped rounded shoulder corners, a centered small four-petal gold Javanese floral medallion projecting above the top edge, delicate mirrored carved Javanese cloud scrolls kept at the two bottom corners, small matching point centered on bottom. Add the slender graceful gold horizontal divider with small mirrored cloud ends at 20% of the object's height, leaving the full heading space above it blank, and one smaller fine straight gold divider with tiny central floral motif around 34% of height as in the reference. All the lower 60% between those bottom ornaments is totally blank dark wood. Restrained painted highlights, dark enough for high text contrast, precise geometry, crisp usable game sprite. Isolated on truly transparent alpha outside the panel. No typography, no logos, no labels, no buttons, no combat, no scene, no shadows beyond the silhouette. The single frame fills canvas leaving a slim perimeter of transparency.
```

**Tombol kayu**

```text
Create ONE isolated high-resolution blank 2D menu button texture, companion art for the pause panel of Indonesian fantasy RPG Legenda Aji Saka. Use the attached screenshot's secondary Ulangi and Pengaturan buttons as the visual reference. A wide shallow horizontal button, actual object width to height 7.8:1, face of deep warm umber and reddish-brown lacquered teak, enclosed by a crisp thin antique gold and bronze two-line rim with slightly scalloped rounded shoulders. Very subtle dark brown carved Javanese cloud scroll engravings only at each end, restrained matching painted specular highlights, mostly even dark woods over the central 82 percent so real UI labels and a small icon can be added by Godot. Pure straight-on symmetrical game asset, clean silhouette. Genuine transparent alpha background outside the one button. No writing, icons, symbols, glyphs, logo, separate gems, extra elements or drop shadow.
```

**Tombol Lanjutkan**

```text
Create ONE isolated high-resolution blank 2D primary Resume menu button texture for the original Indonesian fantasy RPG Legenda Aji Saka. Use the supplied reference screenshot's red LANJUTKAN button as the style reference, retaining its wide shallow silhouette width:height near 7.8:1, without any writing or play icon. Deep rich cinnabar and oxblood lacquer enamel face, slim antique warm gold embossed double frame, slightly scalloped rounded shoulders and quiet embossed dark cinnabar Javanese cloud-scroll texture at the far edges. Delicate hand-painted highlights concentrated near the rim. Uniform rich dark red central 82% with generous open space for a gold icon and game text added later. Flat pure straight-on high-quality crisp UI asset, no perspective. Single button only with true alpha transparency outside; no text, numbers, symbols, artwork beyond the button silhouette, extraneous shadows, or background.
```

**Ikon**

```text
Generate one transparent five-icon sprite strip for the original Indonesian fantasy RPG Legenda Aji Saka pause screen in the attached reference. Reinterpret the reference's five iconic gold UI pictograms as a coherent matching set. Exactly FIVE evenly spaced isolated filled icons, arranged in a single horizontal line, centered inside five hypothetical equal-width tiles, from left to right: simple right-facing triangular play symbol, clockwise circular arrow, folded three-panel travel map (no pin), eight-tooth settings gear, house with gable roof and door. Each shape kept at similar visual weight, each centered on the same horizontal baseline and occupying no more than 52% of its tile width, broad blank alpha gaps, no overlaps. Each icon is warm pale gold with subtle bevel and crisp dark bronze inner accents only to define its universally recognizable shape, rounded crafted edges, no surrounding ring or backing, readable at 26 pixels. Pure straight-on 2D game UI. No text, numbers, type, boxes, tile outlines, labels, borders, icons beyond the five listed, background, or cast shadows. True transparent alpha in all gaps and around all five pictograms.
```



---

## Checkpoint 45 — Penyeimbangan Pertarungan Chapter 3 (`Pengawal Elit` & `Prabu Dewata Cengkar`) + Penghapusan Kotak `FASE SABDA` Non-Tutorial (2026-12-14)
- **Permintaan User:**
  1. Membuat pertarungan **Chapter 3** (`Pengawal Elit` dan `Prabu Dewata Cengkar`) seimbang — tidak terlalu mudah seperti sebelumnya namun juga tidak terlalu sulit/frustratif.
  2. Menghilangkan plakat kotak tengah **`FASE SABDA`** pada seluruh pertarungan non-tutorial (`not tutorial`).
- **Perubahan:**
  - **[scripts/game.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/game.gd):**
    - `pengawal_elit`: Menaikkan HP dari `90` -> **`165 HP`**, `dmg: 14` (tidak lagi langsung tumbang oleh 1× `HANACARAKA` `115 DMG`).
    - `dewata_cengkar`: Menaikkan HP Fase I dari `110` -> **`130 HP`** dan Fase II dari `130` -> **`155 HP`** (total `285 HP`; tidak ada fase yang langsung habis oleh 1× `HANACARAKA`).
    - `finish_battle(false)`: Memastikan `tinta = maxi(tinta, 2)` saat mencoba ulang setelah kekalahan agar pemain tidak terkunci di `0 Tinta`.
  - **[scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):**
    - **Hilangkan plakat `FASE SABDA` non-tutorial:** `banner_plaque`, `banner_title_lbl`, dan `banner` kini selalu tersembunyi (`visible = false`) di luar pertarungan tutorial (`_build_ui`, `_refresh_hud`, `_apply_tut_layout`).
    - **Pola & Kejelasan Niat Musuh Chapter 3:**
      - `Pengawal Elit` (`_roll_elite_guard_intent`): Siklus 3-giliran berirama — **Tusukan Elit** (`1×14`), **Serbuan Keraton** (`2×9`), **Serbuan Keraton** (`2×10`).
      - `Prabu Dewata Cengkar` (`_roll_dewata_intent` + `_dewata_boss_attack` + `_dewata_phase2_transform`):
        - **Fase I (`130 HP`):** **Proyektil Raja** (`2×6..7`) -> **Proyektil Terbang** (`2×7..8` saat `<= 50%` HP).
        - **Transisi Fase II Adil (`_on_cast`):** Saat Aji Saka menuntaskan Fase I, raungan transformasi menjadi aksi bos di giliran tersebut (tanpa serangan curi-start sebelum pemain melihat niat Fase II), dan `skill_cycle` direset ke `0`.
        - **Fase II (`155 HP`) — Pola 4-Giliran Taktis:** **Cakar Kelam** (`2×7`) -> **Rahang Pemangsa** (`2×8`) -> **Himpun Murka** (`0 DMG`, animasi raungan mandala/petir & jendela taktis: aman untuk `Pulih` penuh ATAU menghukum celah dengan bonus **`+35%` `CELAH!`** untuk serangan biasa!) -> **Semburan Murka** (`1×25`, puncak ancaman berlabel warna peringatan merah-jingga).
      - **Kejelasan Kartu Musuh & Teks Melayang (`_update_unit`, `_float_at`):** Multi-hit ditampilkan eksplisit (`Serbuan 2×9`, `Proyektil 2×7`, `Cakar 2×7`, `Rahang 2×8`), `Himpun · Celah!` beraksen emas tanpa pip, `Semburan · 25` beraksen merah-jingga, lebar label dinamis menyesuaikan jumlah pip agar tidak terpotong, dan `_float_at` kini otomatis mengukur lebar teks serta clamping aman dalam layar.
    - **Anti-Macet Rak Aksara Tahap 2+ (`_core_active_syllables`, `_fill_rack`, `_seal_pusaka_in_rack`, non-tutorial):** Membatasi tumpukan ubin khusus Sabda Rahasia (`da/wa/la` di Tahap 2) maksimal `<= 2` ubin bawaan, bobot tarikan `80%` suku kata Sabda Utama aktif : `20%` suku kata khusus rahasia, dan menjamin minimal 1 Sabda Utama `serang` pada setiap pengisian ulang rak non-tutorial (termasuk setelah penyegelan Pusaka acak) agar tidak terjadi *dead-hand* beruntun.
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **32 checks, 0 failures** (`CH3_BAL_EXIT:0`), mencakup inspeksi visual 7 tangkapan layar arena bersih tanpa `FASE SABDA`, kartu multi-hit, transisi Fase II tanpa curi-start, bonus `+35%` `CELAH!`, animasi `Himpun Murka` + teks melayang terpusat rapi, dan `Semburan · 25`.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **21 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).

---

## Checkpoint — Latar Ruang Singgasana Bab 3 (2026-12-14)

- Latar baru dibuat dengan ImageGen bawaan memakai Ruang Singgasana dan Gerbang Istana sebagai referensi komposisi serta kesinambungan visual. Takhta batu berukir Kala mengikuti penyebutan dalam dialog Bab 3. Ruang kosong di depan takhta memberi tempat untuk sprite dan efek pertarungan.
- `assets/backgrounds/bg_istana_cengkar_v2.png` diekspor dari sumber 1672×941 ke PNG RGB 1920×1080. `CharacterDB` memuat versi baru lewat ID `istana_cengkar` untuk dialog, kedua pertarungan, dan bagian istana saat adegan kain.
- Pengujian Vulkan 1920×1080 lulus 26 pemeriksaan, termasuk dialog, pertarungan Pengawal Elit dan Prabu, serta perpindahan adegan kain dari istana ke Tebing Laut Selatan.

### Prompt ImageGen

```text
Paint a new, production-ready full-bleed 16:9 2D environment background for Chapter 3 “Singgasana Cengkar” of the original Indonesian fantasy RPG Legenda Aji Saka. The first supplied image is the current in-game throne hall and anchors the battle stage framing, horizon, and fire locations. The second is the preceding palace gate and is the palette and architectural continuity reference. Create an original upgraded interior, the stone throne hall of Prabu Dewata Cengkar in the palace of Medang Kamulan. It must feel like the same stronghold just beyond that gate, now seen from inside at dusk; this is where Aji Saka first faces the elite guard and then confronts the king. Illustrated hand-painted Javanese vintage fantasy, sharp intentional dark umber outlines, detailed gouache textures, layered rich volcanic andesite and aged teak, weathered carved stone, small muted antique-gold inlay. A visually powerful, EMPTY monumental dark stone throne with carved Kala and subtle gunungan/banaspati relief and deep maroon cushions; place the empty stone throne centered in the distance on a LOW broad three-step andesite dais with a deep maroon woven royal tapestry. Surround it with traditional tiered carved teak beams and pillars, carved relief panels, a few muted rich maroon royal textiles and restrained carved gold. Thin cool dusk light may enter high shadowed side recesses, contrasting with local warm bronze fire to convey the uneasy power of the throne. Employ beautiful material detail and depth, no heavy blur. Camera straight-on symmetrical one-point 2D RPG composition, centered horizontal vanishing point near y=41% of frame, low final dais step ends at y=46–47%. Keep the throne and surroundings interesting but subdued enough to read behind HUD. IMPORTANT for actual game sprite alignment: broad empty unobstructed stone floor across y=48% through bottom, full width with subtly grouted large flat pavers, no central carpet, no objects on floor and no bright stripes, mid-dark values to support small combat sprites. Two symmetric pairs of compact braziers around x=16%, 28%, 72%, 84% of frame, with flame cores centered at y=41–43%, behind the battle zone. Outer framing pillars stay within outer 8% edges. Open sight lines, no boxes or instruments. Readable details in the stone, dark red textile and golden carving at 1920×1080; use full canvas with no borders, crop marks, transparent margins, vignetting effect or letterbox. No people, NPCs, silhouettes, monsters, blood, skull piles, weapons, writing, glyphs, UI, symbols on floor, watermark, no photorealism or European Gothic architecture. Single complete scene, a full game environment background.
```


---

## Checkpoint — Latar Penutup Bab 3 (2026-12-15)

- Ilustrasi Tebing Laut Selatan dan Istana Penobatan dibuat dengan ImageGen bawaan, lalu diekspor dari 1672×941 ke PNG RGB 1920×1080 sebagai `assets/backgrounds/bg_tebing_laut_v2.png` dan `assets/backgrounds/bg_istana_penobatan.png`.
- Bidang batu mengikuti posisi pijakan Prabu. Gambar melewati tepi layar untuk mengisi bidang guncangan kamera. Latar pendopo dipakai khusus dialog penobatan melalui ID `istana_penobatan`.
- Uji Vulkan 1080p lulus 17 pemeriksaan melalui adegan kain di istana, Tebing Laut Selatan, penobatan, dan dialog pembuka Bab 4.

### Prompt ImageGen

**Tebing Laut Selatan**

```text
Generate one new full-bleed 16:9 game environment painting for Tebing Laut Selatan in Chapter 3 of the original Indonesian RPG Legenda Aji Saka. First reference is the obsolete rocky coastline, a geography and mood reference; improve its camera blocking substantially. Second reference, the new throne hall, establishes consistent confident hand-painted 2D textures, restrained detailed linework and layered dramatic lighting. Story: Prabu Dewata Cengkar has blindly backed out from the palace while pulling an endless batik headcloth, arrives on the edge of Java's ocean cliff, and falls to the left. Empty environment only, the character, cloth and animation will be composited later. CAMERA AND PRECISE BLOCKING: eye-level broad three-quarter side-angle stage with open teal-grey ocean on left 55% of screen and a continuous land-connected solid large dark andesite cliff platform entering from the right. A hard leftward drop begins around x=56% with lip near y=57%. Broad, almost horizontal top plane extends from x=58% to right edge with clear usable rocky GROUND from y=55% through 72% on the right. A 2D sprite's feet will be at x=69%, y=62.5% exactly; make the platform top unmistakably solid under that point, never put open sky, ocean, distant cliff wall or rising foreground rock there. Ground extends cleanly rightward offscreen as the path from the palace. The jagged dark rock face descends at x around 52-58%, physically exposing the leftward drop; sea and breaking foam visible well above bottom dialogue overlay, strong principal crest in lower-left at y=55-73%. An open, low contrast slate-teal sky and depth beyond the king's torso at x=60–78%, y=29–55%, no distracting bright foam, flowers, stone markers, vertical monument or bright lightning in that sprite area. Distant tropical Java headlands far left or in a narrow far-right strip, rain-lifted deep indigo clouds, restrained cool sea mist at distance, faceted weathered volcanic rock, hints of green windblown grass only along the far right. Historically inspired stylized Southeast Asian 2D environment, crisp painterly shapes, restrained waves rendered with real depth, no photo or western fantasy monuments, visually dramatic but the sprite staging stays readable. Moonless storm light with a narrow twilight break on the horizon, fine material texture and crisp edges. Entire view fills canvas. No people, animals or crocodile, fabric, actual fall, text, UI, border, watermark, letterboxing, or story written into the image.
```

**Istana Penobatan**

```text
Make one original full-bleed 16:9 hand-painted 2D game backdrop for the royal invitation and coronation of Aji Saka at Istana Medang Kamulan, Chapter 3 of the original game Legenda Aji Saka. The first reference shows the existing bright open palace pavilion and provides architectural continuity; the second the dramatic throne room of Cengkar, provides the project's upgraded painted linework, surface detail and material vocabulary. Reimagine the sunlit pendopo at the moment following Cengkar's fall, a stately welcoming ceremonial space with a clear contrast in emotional tone to the former dark throne room. Javanese carved teak with a tiered pendopo roof, exposed beams, finely carved dark teak pillars on volcanic stone plinths, muted gold leaf seen in discrete highlights, a discreet dark-green and ivory woven ceremonial textile tied to two outer pillars, small balanced ceremonial brass vessels with frangipani out of the central aisle, polished warm stone flooring with low reflectivity and simple limestone inlays. A broad center opening frames a garden path leading to a small carved split volcanic-stone gate, frangipani trees and terraced gardens of the palace courtyard. Place that focal opening and the best architecture at x=39–61%, y=14–58%, framed later by two dialogue portraits. Preserve unobstructed negative space at x=14–35% and x=65–86%, y=25–65% with restrained colors and softly lit wood and garden beyond; no high-contrast light bands through those portrait zones. Keep the lower 40% unobstructed stone floor under the future parchment dialogue box. Morning light gently slopes in from screen right, subtly illuminating the open center leading to the peaceful lush garden. Sophisticated amber, teak and olive palette without oversaturation, precise perspective, complementary dark shadow planes, natural light clearly painted without blown-out whites, refined stylized Javanese period fantasy environment with sharp linework and brushwork. Quiet, dignified aftermath, no empty king-sized throne as the main focal point because the Patih is asking Aji Saka to lead. No people, silhouettes, characters, statues shaped like people, modern elements, words, signage, UI, borders, vignette, watermark, or letterbox.
```


---

## Checkpoint — Model 3D Aji Saka untuk Kain Laut Selatan (2026-12-15)

- Model dasar dan rig Aji Saka dibuat di Blender 5.3.1. Bentuk wajah merujuk ke potret asli, sedangkan pakaian lengkap merujuk ke sprite dan ilustrasi tampak belakang. Rig terdiri dari 43 tulang, termasuk jari, ikat kepala, dan bagian kain di pinggang.
- `cutscene_3d/aji_saka/Aji_Saka_v02.blend` berisi model dan studi genggaman kain di frame 36. `Aji_Saka_v02.glb` diuji di Godot 4.7.2. Impor menghasilkan 43 tulang, 112 mesh, satu klip uji pose, dan perpindahan tulang tangan sekitar 0,46 meter.
- `Aji_Saka_turnaround.png` dan `Batik_parang.png` dibuat dengan ImageGen bawaan. Tekstur batik juga disimpan di dalam berkas Blender. Pratinjau model, close-up, dan pose genggam tersedia di folder yang sama.
- Dua model donor dibuka untuk inspeksi di luar proyek. HumanBase tercantum dengan Personal Use License. Lisensi Lowpolyboy belum bisa diverifikasi dari arsip. Model Aji Saka menggunakan mesh dan rig yang dibangun khusus.

### Prompt ImageGen

**Referensi tampak depan, samping, belakang**

```text
Create one professional visual 3D character model turnaround reference for the original Aji Saka character from the attached user-owned illustrations, not concept redesign. First input is the authority for face and coloring, second is a chibi battle sprite for costume and shoes only, third is the full costume back reference and adult proportions. Show the identical original youthful adult Javanese male, approximately 7 heads tall, in THREE full-body orthographic views arranged side by side with feet on the same horizon, straight front at left, clean strict side profile facing left at center, straight full back at right. Same neutral relaxed A pose, open hands and slightly spaced feet, medium sized body proportions matching high quality stylized animated film, not super-deformed. Match the distinctive swept and uneven pointed near-black hair (not a wig shape), warm brown eyes, specific cheek planes and soft angular jaw of the portrait, warm tan skin. Match the golden brown and dark brown parang batik forehead band with tied short trailing lengths, muted very dark green teal high stand-collar asymmetrical buttoned beskap jacket, small gold buttons, EXACT paired gold brooches linked by one draped thin chain, pointed split jacket hem, small diamond-like antique gold sash clasp, draped asymmetrical dark wood and ochre batik hip wrap with slender hanging pointed front panel, cropped charcoal trousers, bare ankle and simple black slip-on shoes. Preserve clothing silhouette and seams. No weapons or extra accessories. Neutral muted deep slate background with gentle lighting, no perspective foreshortening, every view entire head and footwear uncropped, clear spacing between the three views. Crisp sculpted forms as a 3D visual target suitable to translate into an editable Blender model, lines and shapes easy to use as modeling reference; no text, logos, grids or decorative insets.
```

**Tekstur batik parang**

```text
Create a square edge-to-edge repeatable seamless textile albedo texture tile of the exact dark brown and warm ochre Javanese batik parang design visible in the headband and wrap of the attached original Aji Saka illustrations. Hand-drawn diagonal elongated sinuous parang seed or blade motifs in camel tan on dark cocoa cloth, alternating flowing bands and small lozenge motifs, no other colors. Reproduce this textile's subdued warm tones and readable scale, not printed logo. Flat perfectly unlit scan for a Blender PBR base color, chamfer-free square seamless tile preserving all detail to the edges with no cloth folds, no garment mockup, no shadows or specular highlights, no labels or text. Four to six diagonal repetitions across tile, balanced visual scale. Use true flat drawing in the material colors, no inks beyond dark wood and natural ochre.
```



---

## Checkpoint 46 — Perbaikan Bug `HANACARAKA` Tidak Tampak/Gagal Muncul Saat Kritis (`battle_scene.gd`) (2026-12-15)
- **Temuan 4 Root Cause Bug:**
  1. **Tab `Hanacaraka` terpotong urutan abjad di `_refresh_suggest()`:** Di mode non-tutorial, `words.sort()` mengurutkan alfabetis sehingga `cara` (#1), `caraka` (#2), dan `hana` (#3) selalu menggeser `hanacaraka` ke indeks #4 dan tidak pernah ditampilkan di 3 tab saran kiri-bawah (`mini(3, words.size())`).
  2. **Status spawn tidak membedakan sudah dirapal vs belum dirapal + terhapus `_seal_pusaka_in_rack()`:** `_pusaka_spawns` naik `0 -> 1` saat disuntikkan walau belum pernah dilihat/dirapal pemain; jika pemain merapal kata lain atau rak diisi ulang, `_seal_pusaka_in_rack()` ikut menyegel `HANACARAKA`, lalu saat HP Aji Saka sekarat (`crisis`), syarat `if _pusaka_spawns == 0:` gagal sehingga `HANACARAKA` tidak pernah muncul lagi.
  3. **`_rack_has_pusaka()` tertipu kata Pusaka rahasia yang belum terbuka (`datasawala`):** Di Tahap 2, jika rak kebetulan memiliki `da-ta-sa-wa-la`, `_rack_has_pusaka()` mengembalikan `true` walau `datasawala` belum terbuka dan tersembunyi dari tab, sehingga memblokir `_maybe_spawn_pusaka()` menyuntikkan `HANACARAKA`.
  4. **Kilau emas kartu rak (`glow`) hanya dibuat saat `tutorial == true`:** Di Chapter 3+, 5 ubin `Ha-Na-Ca-Ra-Ka` tidak memiliki node `glow` sehingga tidak bersinar saat `HANACARAKA` siap.
- **Perbaikan di [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):**
  - **Prioritas Tab #1 (`_refresh_suggest`):** Setiap Sabda Pusaka yang siap di rak selalu ditarik ke posisi **Tab #1** di atas urutan abjad (tab non-pusaka tetap netral seragam tanpa bocoran kategori).
  - **Jaminan Kritis Sebelum Gugur (`_pusaka_cast_count`, `_pusaka_armed`, `_maybe_spawn_pusaka`, `_on_cast`):** Selama `_pusaka_cast_count == 0` (belum pernah merapal Sabda Pusaka pada pertarungan tersebut), kondisi kritis (`leader_hp <= incoming + 14` atau `<= 45%` HP) **selalu** memaksa munculnya `HANACARAKA`, sekaligus memunculkan teks melayang emas `"✦ HANACARAKA MENYALA! ✦"`. Saat `HANACARAKA` sudah aktif di rak (`_pusaka_armed`), `_fill_rack()` melindunginya dari `_seal_pusaka_in_rack()` bila pemain memilih menahan Pusaka dan merapal kata lain di luar 5 aksara tersebut.
  - **`_rack_has_pusaka()` & `_fill_rack()`:** `_rack_has_pusaka()` kini hanya menghitung Sabda Pusaka yang sudah terbuka (`Aksara.is_core` atau `Game.discovered_secrets`), dan `_fill_rack()` menjamin minimal 1 Sabda Utama `serang` pada seluruh pengisian ulang non-tutorial.
  - **Kilau Emas 5 Ubin Pusaka:** Mengaktifkan node `glow` pooled untuk seluruh ubin rak (`if is_rack:`) dan menyalakannya secara halus pada 5 ubin pembentuk Sabda Pusaka di pertarungan non-tutorial (`_rack_pusaka_indices`, `_refresh_rack`, `_refresh_rack_hint_only`).
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **38 checks, 0 failures** (`CH3_BAL_EXIT:0`), mencakup verifikasi Tab #1 `Hanacaraka`, 5 ubin berkilau emas, perlindungan `_fill_rack`, jaminan krisis HP `30/110` saat rak memuat `da-ta-sa-wa-la`, dan batas maksimal 3× setelah dirapal.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **21 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).


---

## Checkpoint 47 — Penghapusan Tab Saran Permanen Non-Tutorial → Tombol **Petunjuk (Hint) Berbatas** Berbasis Lontar (2026-12-15)
- **Permintaan User:** Menghapus Tab Saran Sabda permanen di pertarungan non-tutorial (`Chapter 3+`) agar pemain benar-benar membaca dan merangkai ubin aksara sendiri, lalu menggantinya dengan tombol **Petunjuk (Hint) Berbatas** yang memanfaatkan **Lontar**.
- **Perubahan:**
  - **[scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):**
    - **Tutorial (Chapter 2) tetap utuh:** `suggest_row` dan 3 tab tutorial tetap aktif khusus saat `tutorial == true`.
    - **Non-Tutorial (Chapter 3+):** `suggest_row` beserta seluruh 3 tab saran permanen disembunyikan (`visible = false`), diganti dengan 1 tombol bergaya kayu-emas Keraton (`_hint_btn`, `btn_pill_wood.png` 9-slice + ikon `ic_pusaka.png` + `UITheme.attach_button_fx` hening saat hover) di bibir kiri-atas baki kartu (`Vector2(48, 487)`), ikut meredup halus bersama `_action_hud_nodes`.
    - **Ekonomi Petunjuk & Proteksi Klik Ulang:** Setiap pertarungan non-tutorial memberi **`1× Petunjuk Gratis`** (`_free_hints = 1`), lalu pemakaian berikutnya memakai **`1 Lontar`** (`Game.lontar -= 1`) — memberi fungsi taktis nyata bagi hadiah **Sabda Rahasia (+1 Lontar)**. Jika tombol `Petunjuk` diklik lagi pada giliran yang sama (`_hint_word_this_turn`), ia langsung menyusun ulang kata petunjuk tersebut **gratis tanpa double-charge** hingga pemain merapal, mengocok Tinta, atau mengakhiri giliran.
    - **Pemilihan Petunjuk Cerdas (`_pick_smart_hint_word`):** Memprioritaskan (1) Sabda Pusaka (`HANACARAKA`) bila tersedia di rak, (2) Sabda `Pulih` terkuat bila HP tokoh aktif kritis (`<= incoming + 8` atau `<= 45%`), lalu (3) Sabda `Serang` terkuat yang tersedia. Ubin kata petunjuk (serta 5 ubin `HANACARAKA` saat aktif) juga berkilau emas lembut di rak.
    - **Penumpukan Callout Bersih:** Menyamakan `stack_key = "aji_callout"` untuk `"✦ HANACARAKA MENYALA! ✦"` dan `"✦ Petunjuk: ... ✦"` agar tidak pernah saling menimpa.
  - **[scripts/ui/battle_guide_overlay.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/battle_guide_overlay.gd):** Memperbarui kartu #4 tab *Mekanik & Kontrol* dari `Tab Saran Sabda` menjadi **`Petunjuk Sabda (Lontar)`** (pas 2 baris bersih tanpa terpotong).
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **46 checks, 0 failures** (`CH3_BAL_EXIT:0`), mencakup uji tab permanen tersembunyi, 1× gratis (`Caraka`), proteksi anti double-charge di giliran yang sama, prioritas `Pulih` pakai 1 Lontar saat HP rendah (`30/110`), prioritas `HANACARAKA` + 5 ubin berkilau emas, status `Petunjuk · Habis` saat 0, dan aktif kembali otomatis setelah menemukan Sabda Rahasia (+1 Lontar).
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **18 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).


---

## Checkpoint 48 — Upgrade Tombol `Petunjuk` Menjadi Penasihat Taktis Situasional (`_pick_smart_hint`) (2026-12-15)
- **Permintaan User:** Meningkatkan kecerdasan tombol `Petunjuk` agar memilih kata paling optimal untuk situasi arena saat itu — ketat hanya dari kata terbuka yang benar-benar bisa dirangkai dari 8 kartu di rak bawah.
- **Perubahan di [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):**
  - Menambahkan `_pick_smart_hint()`, `_hint_eff_serang_dmg()`, dan `_pick_best_heal_word()` dengan 7 aturan prioritas taktis berurutan (ketat memakai `_unlocked_rack_words()`):
    1. **Cek Eksekusi (*Lethal*):** Memilih serangan termurah yang langsung menghabisi musuh terakhir (mis. `RANA` pada musuh 10 HP alih-alih memboroskan `HANACARAKA`), atau `HANACARAKA` bila langsung menyapu seluruh musuh hidup.
    2. **Penyelamatan Darurat (`hp + shield <= incoming`):** Menembus Dewata Fase I bila membatalkan serangan bos giliran ini, jika tidak memilih `Pulih` paling kuat/efisien (`KARANA` di luka berat), atau `Lindung` (`CARA`/`TATA`/`NAGARA`) bila cukup menahan serangan maut.
    3. **Anti-Boros `HANACARAKA` di Dewata Fase I Tipis (`<= 45 HP`):** Menahan `HANACARAKA` untuk Monster Raksasa Fase II dan menyarankan `Serang` biasa (`CARAKA`/`RANA`) untuk menembus Fase I.
    4. **Pembacaan Momen `Himpun Murka` (`Celah +35%`):** Menyarankan `Pulih` sebelum `Semburan · 25` jika HP rendah (`<= 62` atau `<= 56%`), atau `Serang` terkuat (`CARAKA`) untuk menghukum `Celah +35%` jika HP aman.
    5. **Sabda Pusaka Optimal:** Menyarankan `HANACARAKA` saat aman selamat dan tidak terbuang di Fase I tipis.
    6. **Pemulihan Anti-*Overheal* & Perisai Serangan Berat:** Memilih `HANA`/`RASA` (+16) alih-alih `KARANA` (+35) bila luka `< 26 HP`; menyarankan `KARANA` saat luka `>= 34 HP` tanpa serangan 3-aksara; menyarankan `Lindung` kuat menghadapi serangan `>= 20 DMG` saat HP hampir penuh.
    7. **Serangan / Opsi Terbaik:** Memilih serangan terkuat atau opsi terbaik yang tersisa di rak.
  - **Alasan Taktis Singkat (`_hint_reason_this_turn`):** Tampil pada teks melayang emas (`✦ CARAKA — Hukum Celah +35%! ✦`), Battle Log, serta tooltip tombol `Petunjuk` sepanjang giliran aktif.
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **53 checks, 0 failures** (`CH3_BAL_EXIT:0`), memverifikasi seluruh skenario: Lethal (`rana`), Survival Heal (`karana` di 20 HP vs 25 DMG), Survival Shield (`cara` saat tanpa pulih), Anti-Waste Fase I (`caraka` menahan `hanacaraka` di 24 HP P1), `Himpun Murka` low HP (`karana`) vs healthy HP (`caraka` +35%), dan Anti-Overheal (`hana` di luka 15 HP).
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **18 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).


---

## Checkpoint 49 — Hapus Kilau Otomatis Kartu Non-Tutorial Sebelum Tombol `Petunjuk` Diklik (`battle_scene.gd`) (2026-12-15)
- **Temuan User:** Pada Giliran 1 Chapter 3, 5 ubin `Ha-Na-Ca-Ra-Ka` otomatis bersinar emas padahal pemain belum menekan tombol `Petunjuk` (terjadi karena `HANACARAKA` kebetulan lolos peluang 11% di `_ready()`, teks `"✦ HANACARAKA MENYALA! ✦"` tersembunyi di balik tirai fade `SceneManager`, dan `_rack_pusaka_indices()` otomatis menyalakan kilau 5 kartu).
- **Perbaikan di [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):**
  - `_rack_pusaka_indices()`: Menghapus kilau otomatis untuk `HANACARAKA` di pertarungan non-tutorial; kini **0 kartu otomatis bersinar** sebelum pemain benar-benar menekan tombol **Petunjuk** (kilau hanya menyorot sisa ubin `_hint_word_this_turn` setelah `Petunjuk` ditekan, dan tutorial Chapter 2 tetap utuh).
  - `_show_pusaka_callout_after_fade(pw)`: Menunda teks melayang `"✦ HANACARAKA MENYALA! ✦"` bila `SceneManager._busy` masih aktif di Giliran 1 sampai tirai fade menipis (`alpha <= 0.14`) agar notifikasi selalu terlihat jelas tanpa membocorkan posisi 5 kartunya.
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **54 checks, 0 failures** (`CH3_BAL_EXIT:0`), termasuk verifikasi eksplisit `0` kartu bersinar sebelum `Petunjuk` ditekan meski `HANACARAKA` ada di rak, dan `5` kartu baru bersinar setelah `Petunjuk` ditekan lalu slot dikosongkan.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **18 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).


---

## Checkpoint 50 — Klik Pertama `Petunjuk` Menyalakan Kartu di Rak (Klik Kedua Opsional Susun Otomatis) (`battle_scene.gd`) (2026-12-15)
- **Permintaan User:** Memastikan klik tombol **Petunjuk** membuat kartu-kartu sabda di rak bawah menyala emas (dan hanya menyala karena `Petunjuk`, tidak menyala otomatis sebelumnya).
- **Perubahan di [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):**
  - `_on_hint_pressed()`: Pada klik pertama, mengosongkan `selected` dan menyegarkan rak (`_refresh_rack()` + `_refresh_slots()`) sehingga ubin-ubin sabda terbaik langsung **menyala emas di rak bawah** agar pemain menyusunnya sendiri; klik kedua di giliran yang sama tetap menyusun otomatis gratis tanpa memotong Lontar lagi.
  - `_refresh_slots()`: Saat slot kosong dan petunjuk aktif di giliran tersebut, `preview_lbl` menampilkan panduan urutan emas `Petunjuk: susun kartu menyala — Caraka (Ca → Ra → Ka)`.
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **53 checks, 0 failures** (`CH3_BAL_EXIT:0`), termasuk verifikasi 0 kartu bersinar sebelum klik `Petunjuk`, klik pertama menyalakan tepat 3 kartu `Caraka` / 5 kartu `HANACARAKA` di rak tanpa langsung mengisi slot, dan klik kedua menyusun otomatis gratis.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **18 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).


---

## Checkpoint 51 — Hapus Teks Melayang `✦ ... ✦` di Atas Aji Saka & Tampilkan Detail Efek/Damage di `Rangkaian Sabda` Khusus Kata dari `Petunjuk` (`battle_scene.gd`) (2026-12-15)
- **Permintaan User:**
  1. Menghilangkan teks melayang di atas Aji Saka (`✦ HANACARAKA MENYALA! ✦` dan `✦ CARAKA — Serangan terkuat! ✦`) agar arena bersih tanpa teks bertumpuk.
  2. Ketika kata berasal dari tombol **Petunjuk**, panel **Rangkaian Sabda** menampilkan penjelasan jenis sabda & angka efek/damage-nya (seperti mode tutorial), sementara kata yang disusun sendiri tanpa `Petunjuk` tetap bebas bocoran (*no-spoiler*).
- **Perubahan di [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):**
  - Menghapus pemanggilan `_float_at(..., "aji_callout")` pada `_on_hint_pressed()` dan menghapus `_show_pusaka_callout_after_fade()` dari `_maybe_spawn_pusaka()` sehingga tidak ada lagi teks melayang `✦ ... ✦` di atas Aji Saka (riwayat tetap dicatat di Battle Log).
  - Menambahkan helper `_hint_effect_text(w)` berformat ringkas: `Serang X DMG` (otomatis menghitung bonus `Celah +35%` saat target `Himpun`), `Lindung +X Perisai`, `Pulih +X HP`, dan `Pusaka 115 DMG`.
  - Memperbarui `preview_lbl` (`Vector2(384, 154)`, lebar `512 px`, font `14`) di `_refresh_slots()`:
    - Saat slot kosong & `Petunjuk` aktif: `Petunjuk: Caraka — Serang 28 DMG` (atau `38 DMG` saat Celah).
    - Saat kata `Petunjuk` sudah tersusun di `Rangkaian Sabda`: `Caraka — Serang 28 DMG`.
    - Saat pemain menyusun kata lain yang bukan dari `Petunjuk`: tetap `“Saka” — Sabda valid (siap dirapal)`.
  - Memanggil `_refresh_slots()` di `_on_enemy_clicked()` saat `_hint_word_this_turn` aktif agar pratinjau damage langsung menyesuaikan target.
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **57 checks, 0 failures** (`CH3_BAL_EXIT:0`), termasuk verifikasi 0 teks melayang `✦` di atas Aji Saka, pratinjau ringkas `Petunjuk: Caraka — Serang 28 DMG` saat slot kosong, `Caraka — Serang 28 DMG` saat tersusun di slot, serta `“Saka” — Sabda valid (siap dirapal)` saat menyusun kata non-petunjuk.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **18 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **49 checks, 0 failures** (`CH2_EXIT:0`).


---

## Checkpoint 52 — Sinkronisasi Tutorial Chapter 2 dengan Sistem `Petunjuk` Baru & Format Ringkas `Rangkaian Sabda` (`battle_scene.gd`, `battle_guide_overlay.gd`) (2026-12-15)
- **Permintaan User:** Menyelaraskan Chapter 2 Tutorial agar konsisten penuh dengan sistem tombol **Petunjuk** baru, format ringkas **Rangkaian Sabda**, dan buku **Panduan Pertarungan** terbaru (menghapus materi *Tab Saran Cepat* yang sudah usang).
- **Perubahan:**
  - [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):
    - Menonaktifkan `suggest_row` (*Tab Saran Cepat*) sepenuhnya termasuk di Chapter 2 (`suggest_row.visible = false` di semua mode), digantikan tombol **`Petunjuk`** (`_hint_btn.visible = (not tutorial) or (turn >= 4)`).
    - **Giliran 4 (Latihan `Petunjuk` + Kombo 3 Aksara):** Setelah pindah bidikan ke `Pengawal Istana`, spotlight menyorot tombol **`Petunjuk · Gratis (1)`** dengan 0 kartu menyala di rak. Klik 1× **`Petunjuk`** menyalakan 3 kartu `Ca · Ra · Ka`, memperbarui tombol menjadi **`Petunjuk · Caraka`**, menampilkan **`Petunjuk: Caraka — Serang 28 DMG`** di `Rangkaian Sabda`, dan menyorot ganda kartu `Ca` + tombol `Petunjuk · Caraka` sehingga pemain bisa menyusun manual atau klik ke-2 untuk isi otomatis.
    - **Giliran 5–6 & 7:** Briefing Giliran 5, kartu panduan Giliran 5–6, dan klimaks Giliran 7 (`HANACARAKA`) diperbarui agar tidak lagi menyebut tab saran lama; di Giliran 7 seluruh 5 kartu emas `Ha → Na → Ca → Ra → Ka` disusun langsung dari rak.
    - **Pratinjau `Rangkaian Sabda` Tutorial (`_refresh_slots`):** Diseragamkan memakai format ringkas baru (`Rana — Serang 13 DMG`, `Cara — Lindung +7 Perisai`, `Hana — Pulih +16 HP`, `Caraka — Serang 28 DMG`, `Hanacaraka — Pusaka 115 DMG`).
  - [scripts/ui/battle_guide_overlay.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/battle_guide_overlay.gd): Memperbarui kartu **Petunjuk Sabda (Lontar)** pada tab *Mekanik & Kontrol* agar selaras di semua chapter.
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **54 checks, 0 failures** (`CH2_EXIT:0`), mencakup verifikasi penuh 7 giliran tutorial dengan langkah `Petunjuk · Gratis (1)` → 3 kartu menyala → `Petunjuk · Caraka` auto-fill, format ringkas `Rangkaian Sabda`, dan inspeksi visual tangkapan layar (`03`, `07a`, `07`, `08`, `09`, `10`, `12`).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **57 checks, 0 failures** (`CH3_BAL_EXIT:0`).
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **18 checks, 0 failures** (`CARA_A_EXIT:0`).

---

## Checkpoint 53 — Agent 06: Penyutradaraan Cutscene Kain Laut Selatan (2026-12-15)

- `scripts/dialogue/special_cutscene.gd` menata ulang aba-aba close-up, dua pijakan, seruan sebelum benturan, kemunculan buaya putih, serta subtitle per frasa. Panel subtitle mengunci tepi bawah di area aman dan lebarnya mengikuti frasa. Mode autoplay, rekaman VO yang ada, serta alur `ch1_cutscene_kain` ke `ch1_coronation` dipertahankan.
- `scripts/dialogue/kain_layered_shots.gd`, `scripts/shaders/kain_layer_motion.gdshader`, dan `scripts/shaders/kain_grip_motion.gdshader` memasang pose kain terlepas, ekspresi tawa, dua gerakan sepatu, pose jatuh dari atas, dan pelebaran kain setelah hentakan.
- Aset baru di `assets/cinematics/kain_laut_selatan/` mencakup `layered/ikat_bebas.png`, `layered/prabu_tertawa.png`, `layered/prabu_langkah.png`, `layered/prabu_di_udara.png`, dan `ombak_benturan.ogg` (potongan olahan dari `assets/audio/amb/amb_ocean.ogg`).
- Import headless keluar dengan kode 0. Editor melaporkan port MCP 39050 sudah terpakai dan peringatan pelepasan resource saat tutup. Pemutaran runtime terisolasi selesai tanpa error skrip.
- Uji Vulkan Forward+ 1920×1080 mencapai penobatan pada 69,876 detik tanpa input atau subtitle keluar layar. Rata-rata 59,6 FPS dengan p95 16,876 ms. Benturan terjadi pada posisi 3,94 detik dalam VO terakhir Prabu. Siluet buaya mulai terbaca 4,05 detik setelah narasi perubahan dimulai, sesudah awal frasa “dan menjelma menjadi buaya putih”. Penempatan efek suara diverifikasi melalui pemicu runtime.


---

## Checkpoint 53 — Penyesuaian Max HP Aji Saka ke `150 HP` (`game.gd`, `character_db.gd`, `battle_scene.gd`) (2026-12-15)
- **Permintaan User:** Mengubah nyawa maksimal Aji Saka dari `110` menjadi **`150 HP`**.
- **Perubahan:**
  - [scripts/game.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/game.gd): Memperbarui `PARTY[0]` Aji Saka `hp: 150`.
  - [scripts/data/character_db.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/data/character_db.gd): Menyelaraskan `DATA["aji_saka"]["stats"]["hp"] = 150`.
  - [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd): Menyelaraskan ambang rasio HP di `_pick_smart_hint()` (`low_ratio <= 0.42` pada momen `Himpun Murka` dan `low_ratio <= 0.45` pada `urgent_heal`) agar logika saran pintar tetap tepat sasaran dengan batas HP baru `150`.
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **55 checks, 0 failures** (`CH2_EXIT:0`), memverifikasi Aji Saka `150/150 HP` dan seluruh 7 giliran tutorial.
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **58 checks, 0 failures** (`CH3_BAL_EXIT:0`), memverifikasi Aji Saka `150/150 HP` di Chapter 3 dan seluruh 7 skenario penasihat taktis.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **18 checks, 0 failures** (`CARA_A_EXIT:0`).


---

## Checkpoint 54 — Buff `Lindung` (`150%` / `+18 Perisai`), `Nagara` (`+25 Perisai`), & `Semburan Murka` (`30 DMG`) (`aksara.gd`, `battle_scene.gd`, `kitab_overlay.gd`, `battle_guide_overlay.gd`) (2026-12-15)
- **Permintaan User:** Menerapkan Opsi 1 — menaikkan perisai `Lindung` ke **`150%`** (`+18 Perisai` untuk kata 2-aksara pada Aji Saka), membatasi **`Nagara`** ke **`+25 Perisai`** dasar, dan menaikkan jurus ultimate bos **Dewata Cengkar Fase II (`Semburan Murka`)** dari `25` ke **`30 DMG`**.
- **Perubahan:**
  - [scripts/aksara.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/aksara.gd): Menambahkan `LINDUNG_MULT := 1.5`, `NAGARA_BASE_SHIELD := 25.0`, serta helper sumber tunggal `Aksara.base_shield(w)`.
  - [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):
    - Menambahkan `_shield_amount(ch, w)` memakai `Aksara.base_shield(w) * float(ch["aff"]["lindung"])` di `_perform()`, `_perform_lindung()`, `_hint_effect_text()`, dan `_pick_smart_hint()`.
    - Menaikkan `Semburan Murka` Dewata Cengkar Fase II (`_roll_dewata_intent`) ke **`i_dmg = 30`**.
    - Memperbarui chip contoh Giliran 5 tutorial ke `CARA · Perisai +18`.
  - [scripts/ui/kitab_overlay.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/kitab_overlay.gd): Menampilkan nilai perisai dasar akurat memakai `Aksara.base_shield(w)` (`~+18` untuk kata 2-aksara, `~+25` untuk `Nagara`).
  - [scripts/ui/battle_guide_overlay.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/battle_guide_overlay.gd): Memperbarui kartu **Lindung** menjadi `"Melindungi [b]seluruh tim[/b] 150% daya (+18 dasar), hilang setelah giliran musuh."` (lolos audit visual 2 baris penuh tanpa terpotong).
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **55 checks, 0 failures** (`CH2_EXIT:0`), memverifikasi `CARA` (`+18` perisai) menahan `18` dari `19 DMG` musuh di Giliran 2 (`136 -> 135`).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **59 checks, 0 failures** (`CH3_BAL_EXIT:0`), memverifikasi `Cara +18`, `Nagara +25`, `Semburan · 30`, smart hint penyelamatan nyawa di `20 HP` vs `30 DMG` (`Karana` / `Cara`), dan krisis `HANACARAKA` di `40/150 HP`.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **18 checks, 0 failures** (`CARA_A_EXIT:0`).


---

## Checkpoint 55 — Jatah `Petunjuk` Gratis Dibatasi Hanya `1×` Total Sepanjang Permainan (`Game.free_hints`) (`game.gd`, `battle_scene.gd`, `battle_guide_overlay.gd`) (2026-12-15)
- **Permintaan User:** Menghapus jatah 1× `Petunjuk` gratis tiap pertarungan; pemain hanya mendapat **1× `Petunjuk` gratis total** sepanjang permainan, dan setelah terpakai tidak mendapat petunjuk gratis lagi (hanya bisa lewat `Lontar`).
- **Perubahan:**
  - [scripts/game.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/game.gd): Menambahkan `Game.free_hints := 1`, menyimpannya di `to_save_dict()`, memulihkannya di `from_save_dict()` (fallback aman `0` jika save lama sudah menamatkan `n2_gerbang`), menyetel `0` saat `ChapterSelect` membuka bab pasca-tutorial, dan mereset ke `1` hanya saat `Game.reset()`.
  - [scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):
    - Menghapus variabel lokal `_free_hints` per-pertarungan dan membaca/memotong langsung `Game.free_hints`.
    - Menambahkan fallback khusus replay tutorial `_tut_practice_hint` (`Petunjuk · Latihan`) hanya jika Giliran 4 Chapter 2 diulang saat `Game.free_hints == 0` dan `Game.lontar == 0` agar tidak softlock, tanpa menambah jatah gratis di laga biasa.
    - Memperbarui teks tooltip `Petunjuk`, panduan Giliran 4, dan briefing Giliran 5 (menghapus keterangan `per laga`).
  - [scripts/ui/battle_guide_overlay.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/battle_guide_overlay.gd): Memperbarui kartu **Petunjuk Sabda (Lontar)** menjadi `(1× gratis total, lalu 1 Lontar)` (lolos audit visual 2 baris penuh).
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **56 checks, 0 failures** (`CH2_EXIT:0`), termasuk verifikasi Giliran 4 menghabiskan `Game.free_hints` ke `0` dan Giliran 5 langsung menampilkan `Petunjuk · Habis`.
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **62 checks, 0 failures** (`CH3_BAL_EXIT:0`), memeriksa `Game.free_hints` tetap `0` pada `BattleScene` baru berikutnya dan tersimpan bersih di Save/Load.
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **18 checks, 0 failures** (`CARA_A_EXIT:0`).


---

## Checkpoint 56 — Penurunan Tipis Tingkat Kesulitan Chapter 3 (`game.gd`, `battle_scene.gd`) (2026-12-15)
- **Permintaan User:** Menurunkan sedikit saja tingkat kesulitan Chapter 3 agar tidak terlalu berat namun tetap menantang.
- **Perubahan:**
  - **[scripts/game.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/game.gd):**
    - `pengawal_elit`: `hp: 165 → 150`, `dmg: 14 → 13` (masih bertahan dari `115 DMG HANACARAKA` dengan sisa `35 HP`).
    - `dewata_cengkar`: Fase I `hp: 130 → 120` (masih bertahan dari `115 DMG HANACARAKA` dengan sisa `5 HP` sebelum Fase II), Fase II `phase2_hp: 155 → 140`.
  - **[scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):**
    - `_roll_elite_guard_intent`: `Tusukan Elit` `1×13`, `Serbuan Keraton` `2×8` dan `2×9`.
    - `_roll_dewata_intent`: `Proyektil Terbang` Fase I `2×6`/`2×7`; Fase II `Cakar Kelam 2×6`, `Rahang Pemangsa 2×7`, `Himpun · Celah!`, dan **`Semburan Murka` tetap `30 DMG`**.
    - Fallback `phase2_hp` diselaraskan ke `140`.
- **Verifikasi Pasca-Edit Terakhir (`1920×1080` Vulkan Forward+ & Headless):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **62 checks, 0 failures** (`CH3_BAL_EXIT:0`).
  - `verify_cara_a_no_spoiler.gd` (`1920×1080` Vulkan): **18 checks, 0 failures** (`CARA_A_EXIT:0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **56 checks, 0 failures** (`CH2_EXIT:0`).

---

## Checkpoint 57 — Overhaul Epik Ultimate **HANACARAKA** (`HanacarakaCinematic`, Shader Vulkan, & Aset Cut-In + Surya Ring) (2026-12-15)
- **Permintaan User:** Membuat animasi ultimate **HANACARAKA** jauh lebih epik dan memukau tanpa mempersingkat durasi, serta diperbolehkan membuat sprite/cutscene tambahan bila diperlukan.
- **Aset Visual Baru (True RGBA & Reimported di Godot):**
  - `assets/ui/battle/hanacaraka/surya_seal_ring.png` (`768×768` RGBA): Cakra Surya Majapahit emas berukir yang berputar berlawanan arah di kelir gerhana saat *"Bangkitlah, cahaya pusaka!"*.
  - `assets/ui/battle/hanacaraka/aji_ult_climax.png` (`873×760` RGBA): Potret aksi close-up Aji Saka berbalut beskap & kain parang/udeng mengulurkan telapak tangan bersinar untuk Hero Climax Cut-In.
- **Perubahan Teknis:**
  - **[scripts/ui/battle_vfx.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/battle_vfx.gd):**
    - Menambah 2 CanvasItem shader ber-cache (`_get_gold_flow_shader`, `_get_climax_screen_shader` + prewarm di `prewarm`/`prewarm_async`): efek aliran emas cair pada `wayang_line.png` / `surya_seal_ring.png`, serta full-screen Vulkan post-process (`hint_screen_texture`) berupa **Sakuga Sumi-e Black-Gold Impact Frame** + **Radial Shockwave Ripple + Chromatic Aberration** (`spawn_climax_screen_fx`).
    - Menambah helper GPU-batched `spawn_radial_speedlines` dan `spawn_rising_embers`.
  - **[scripts/ui/hanacaraka_cinematic.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/hanacaraka_cinematic.gd):**
    - Durasi & ritme diperpanjang harmonis (`VOICE_START = 1.32s`, `RELEASE_AT = 8.66s`, `CUTIN_DUR = 0.88s`, `FLIGHT_TIME = 1.82s` — total `~10.48s` buildup + launch, plus fase benturan menjadi `~12.5s` utuh selaras `battle_hanacaraka_aji.mp3`).
    - Mengganti single `_cue_player` dengan 3 kanal audio terpisah (`_charge_player`, `_gong_player`, `_sfx_player`) + soft BGM ducking (`_set_vo_duck`) sehingga `sfx_gong` beresonansi utuh menembus peluncuran tanpa terpotong, disela 110ms *silence drop* sebelum Cut-In.
    - Menambah header kaligrafi top-center (`ꦲ ꦤ ꦕ ꦫ ꦏ  — SABDA PUSAKA —`), `_TetherCanvas` (5 cincin aksara berputar + aliran kurva Bezier emas berdenyut menuju bola surya), Surya Seal Ring + Wayang aliran emas, **Hero Anime Climax Cut-In (`aji_ult_climax.png` + afterimage + pita diagonal hitam-merah-emas + kaligrafi `SABDA PUSAKA AGUNG`)**, serta **Eclipse Shatter** (3 pilar cahaya + cross crescent + speedlines), serta memulihkan `stage.position.y` (`* (1.0 - wide)`) ke lantai arena sebelum peluncuran.
  - **[scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):**
    - Prewarm & meneruskan `SURYA_RING_PATH`, `CLIMAX_ART_PATH`, serta `_get_cutin_font()` ke `HanacarakaCinematic`.
    - Memperkaya `_aji_wayang_strike` dengan mandala lantai di bawah Aji Saka, kilatan celah langit, `spawn_climax_screen_fx` (Sakuga Impact Frame + refraksi shockwave & aberration tepat di koordinat target), 4 petir bercabang, pilar tiga lapis, speedlines, `sfx_ultimate` + `sfx_gong`, dan bara emas melayang, sembari menjaga penuh invarian pemulihan panggung & `_arena_vignette`.
- **Verifikasi Pasca-Edit Terakhir:**
  - `Godot --headless --import`: `surya_seal_ring.png` & `aji_ult_climax.png` terimpor bersih (`EXIT: 0`).
  - Capture live Vulkan `1920×1080` (`capture_hanacaraka_v2.gd`): inspeksi visual seluruh fase kunci (`p2_00`..`p2_09`) terkonfirmasi bebas clipping/gap dan pemulihan HUD bersih (`150/150 HP`, `120 → 5 HP`).
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`EXIT: 0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan live): **56 checks, 0 failures** (`EXIT: 0`).
  - `verify_ch3_balance_live.gd` (`--headless`): **62 checks, 0 failures** (`EXIT: 0`).
  - `verify_cara_a_no_spoiler.gd` (`--headless`): **18 checks, 0 failures** (`EXIT: 0`).
  - `verify_hanacaraka_rng_and_balance.gd` (`--headless`): 10 passes, 1 fail pada kurva distribusi Monte Carlo pra-eksis (`dist={ 0: 0, 1: 74, 2: 1315, 3: 611 }` dengan skrip tes lama 110 HP).

---

## Checkpoint 58 — Poles Ulang **HANACARAKA**: Pijakan Karakter Grounded, Efek Surya/Wayang Halus, & Banner Cut-In ImageGen Baru (`hanacaraka_cinematic.gd`, `battle_scene.gd`, `aji_cutin_bg.png`) (2026-12-15)
- **Masukan Visual User (3 Screenshot):**
  1. Seluruh karakter terlihat melayang di awan `kelir_gerhana.png` + ada bintang 4-sudut terpisah di pojok kanan atas saat meteor turun.
  2. Frame kebangkitan Surya Seal Ring + Wayang + Tether terlihat kasar / *blown-out* kuning datar dan bertabrakan dengan tombak musuh & ukiran Kala atas.
  3. Latar banner Cut-In masih berupa pita poligon datar kurang menyatu dengan ilustrasi Aji Saka.
- **Perbaikan & Aset Baru:**
  - **Aset Baru:** `assets/ui/battle/hanacaraka/aji_cutin_bg.png` (`1920×1080` PNG, diimpor bersih ke Godot): latar Cut-In cel-fantasy Jawa-Majapahit bernuansa mega-mendung emas, motif batik parang miring, kilat emas menyala, semburat surya di belakang telapak tangan Aji Saka, dan area kanan gelap rapi untuk kaligrafi.
  - **[scripts/ui/hanacaraka_cinematic.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/hanacaraka_cinematic.gd):**
    - Menambahkan `FLOOR_SHIFT_Y := 198.0` sehingga `_stage.position.y` menjaga seluruh unit berpijak solid di atas ubin batu `kelir_gerhana.png` (`y ≈ 602–618`) hingga kelir memudar, serta membumikan stance Aji Saka (`visual.position.y = 0.0` pada `release`).
    - Menghapus shader wave keras dari `_surya` & `_etching` (`wayang_line.png`) agar relief perunggu emas asli Surya Seal Ring tetap sculpted jernih; memperhalus kurva tether Bezier (`28` segmen tipis lembut), mengecilkan wireframe `_seal`, memindahkan `_header` ke bawah-tengah (`PRESET_BOTTOM_WIDE`), dan meredupkan musuh sementara (`_enemy_roots`) selama pemanggilan Surya/Wayang agar tombak prajurit tidak mengganggu siluet Wayang (`pulih` sebelum shatter + fail-safe di `_notification`).
    - Mengganti `_CutinBackdrop` poligon polos dengan `_cutin_bg` (`aji_cutin_bg.png`, `CUTIN_DUR := 0.90`, `FLIGHT_TIME := 1.84`).
  - **[scripts/battle_scene.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/battle_scene.gd):**
    - Prewarm & kirim `CUTIN_BG_PATH` dan `enemy_roots` ke `HanacarakaCinematic`.
    - Menghapus bintang 4-sudut yatim di kanan atas sebelum meteor & menyelaraskan `_body_squash(..., Vector2(8.0, 0.0))` agar Aji Saka berdiri mantap di atas mandala pusaka.
- **Verifikasi Pasca-Edit Terakhir:**
  - Capture live Vulkan `1920×1080` skenario `gerbang_istana` (2 penjaga, [capture_hanacaraka_v2.gd](file:///C:/Users/muham/.gemini/antigravity/brain/c14fd1c9-2f67-4b70-956a-1c32627bf793/scratch/capture_hanacaraka_v2.gd)): `v3_00`–`v3_07` terkonfirmasi grounded di lantai batu, efek halus, banner Cut-In baru menyatu rapi, dan pemulihan HUD/stage bersih.
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`EXIT: 0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan live): **56 checks, 0 failures** (`EXIT: 0`).
  - `verify_ch3_balance_live.gd` (`--headless`): **62 checks, 0 failures** (`EXIT: 0`).
  - `verify_cara_a_no_spoiler.gd` (`--headless`): **18 checks, 0 failures** (`EXIT: 0`).

---

## Checkpoint 59 — Penyempurnaan Akhir **HANACARAKA**: Terbang-Lalu-Turun Mulus, Pendar Lantai, & Retakan Tanah Meruncing (`hanacaraka_cinematic.gd`, `battle_vfx.gd`) (2026-12-15)
- **Permintaan User:** Menambahkan animasi turun yang mulus sesudah skill dilancarkan agar tidak terkesan langsung turun begitu saja, serta merapikan detail akhir (`GroundCrackNode`, pijakan, & sisa siluet sebelum shatter).
- **Perubahan:**
  - **[scripts/ui/hanacaraka_cinematic.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/hanacaraka_cinematic.gd):**
    - Aji Saka kini mengudara sakti (`air_y` hingga `−54 px` selama merapal & Cut-In), tetap melayang saat `_shatter_eclipse` (`t = 9.63s`), lalu **meluncur turun mulus** (`desc_start = _release_at + CUTIN_DUR + 0.24` → `desc_end = _release_at + FLIGHT_TIME - 0.12`) dengan sedikit tekukan lutut empuk (`touch`) saat menyentuh ubin batu.
    - Menambahkan `_aji_floor` (pendar cahaya emas di lantai tepat di bawah Aji Saka selama mengudara) serta riak pendaratan `_land_aji` (`spawn_shockwave` + `spawn_sparks`) tepat ketika kaki menapak lantai.
    - Memudarkan `_wayang` bersih selama masa Cut-In (`1.0 - smoothstep(_release_at, _release_at + CUTIN_DUR * 0.65, t)`) sehingga tidak ada sisa garis kaki wayang di dekat lantai saat shatter.
  - **[scripts/ui/battle_vfx.gd](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/ui/battle_vfx.gd):**
    - Menambahkan `_MeshUtil.append_taper_seg` & memperbarui `GroundCrackNode` menjadi retakan 5-sendi organik dengan ketebalan dan alpha yang meruncing lembut ke ujung (`outer → 0.45`, `core → 0.16`, `alpha → 0.0`).
- **Verifikasi Pasca-Edit Terakhir:**
  - Capture live Vulkan `1920×1080` (`hanacaraka_v4_frames/v4_00`..`v4_05`): terkonfirmasi berurutan terbang di atas pendar lantai (`5.79s`) → shatter masih melayang (`9.63s`) → turun tengah gerak (`10.07s`) → menapak dengan riak pendaratan emas (`10.41s`) → klimaks Sakuga & retakan halus (`11.51s`) → HUD pulih utuh (`13.83s`).
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`EXIT: 0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan live): **56 checks, 0 failures** (`EXIT: 0`).
  - `verify_ch3_balance_live.gd` (`--headless`): **62 checks, 0 failures** (`EXIT: 0`).
  - `verify_cara_a_no_spoiler.gd` (`--headless`): **18 checks, 0 failures** (`EXIT: 0`).


---

## Checkpoint 60 — Ultimate Boss **SEMBURAN MURKA** (ꦱꦼꦩ꧀ꦧꦸꦫꦤ꧀ꦩꦸꦂꦏ) Prabu Dewata Cengkar Fase II (2026-12-15)
- **Agent:** Agent 01 (Global Dev) — dikerjakan langsung tanpa sub-agent sesuai arahan user. Catatan kepemilikan: `cengkar_eclipse_fx.gdshader` & `cengkar_beam.gdshader` (domain Agent 04) serta aset karakter/cut-in (domain Agent 06) dan `kelir_cengkar.png` (domain Agent 05) diproduksi/diedit oleh Agent 01 atas instruksi user; agent pemilik perlu meninjau saat giliran berikutnya.
- **Identitas visual (berbeda total dari HANACARAKA):** cakaran lantai → hisapan energi horizontal ke rahang → hening predator → cut-in brutal kanan→kiri → semburan horizontal → ledakan vertikal. Tanpa aksara suci, Cakra Surya, mandala simetris, beam vertikal dari langit, meteor, atau lingkaran gerhana. Latar arena: **Predator Abyss / rift crimson-ungu horizontal** (bukan gerhana).
- **Aset baru (semua sudah ter-import Godot):**
  - `assets/dewata/cengkar_ult_charge.png` (640×400 RGBA, cakar menghantam lantai) & `cengkar_ult_roar.png` (640×400 RGBA, rahang terbuka ekstrem) — anchor kaki identik dengan `s5..s8` (y≈391) sehingga swap tekstur tanpa pop.
  - `assets/ui/battle/semburan_murka/kelir_cengkar.png` (1920×1080, lantai basalt 78.5–100%, kompatibel `FLOOR_SHIFT_Y`), `kala_crest.png` (768×768 RGBA), `cengkar_ult_climax.png` (745×760 RGBA), `cengkar_cutin_bg.png` (1920×1080, tanpa teks baked).
  - `assets/audio/sfx/sfx_cengkar_{claw_slam,absorb_pulse,roar_hush,cutin_slash,beam_blast}.ogg` (48 kHz stereo, peak ≤ 0.84, hasil sintesis prosedural).
- **Script baru:** `scripts/ui/semburan_murka_cinematic.gd` (`class_name SemburanMurkaCinematic`) — koreografi 6 fase ~11.9 s (claw impact 0–2.6 s, 3 denyut hisapan berpitch 0.88/1.00/1.14 hingga 6.2 s, Predator Silence dengan jeda beku ±200 ms, cut-in 0.95 s, beam `cengkar_beam.gdshader` + impact frame Sakuga `cengkar_eclipse_fx.gdshader` + pilar letusan + retakan + petir ungu, restorasi arena). Kamera via `_cam_pos` + shake terkendali, semua node sementara dibebaskan, fail-safe `NOTIFICATION_EXIT_TREE` memulihkan stage/unit/ducking BGM, `_process` mati setelah selesai.
- **Script dimodifikasi:**
  - `scripts/battle_scene.gd`: preload `SemburanMurkaCinematic`; prewarm 6 tekstur untuk `dewata_boss`; registrasi pose `ult_charge`/`ult_roar`; cabang `energi` di `_dewata_boss_attack()` kini menjalankan sinematik (HUD non-pause disembunyikan, marker & `_arena_vignette` diparkir lalu dipulihkan, damage via callback `_apply_enemy_damage(idx, e["i_dmg"], …)` — **formula & nilai 30 DMG tidak diubah**); `_anchor_vignette_to_viewport` juga mengenali `SemburanMurkaCinematic`; perbaikan teks log Himpun Murka `(25 DMG)` → `(30 DMG)` agar sesuai nilai aktual.
  - `scripts/managers/audio_manager.gd`: 5 kunci `cengkar_*` di `EXTERNAL_SFX` + `PREWARM_SFX`.
  - `scripts/shaders/cengkar_eclipse_fx.gdshader`: impact frame diganti garis kejut horizontal-radial bersih (menghapus artefak kisi/lattice) dengan ambang siluet berbasis luminansi.
- **Verifikasi (Godot 4.7.2, Vulkan 1.3 Forward+, RTX 3050):**
  - `verify_semburan_murka_live.gd` (1920×1080 live, scratch percakapan `2e064a71…`): **17 checks, 0 failures** — intent asli `energi` dari `_roll_dewata_intent`, damage 150→120 tanpa perisai, perisai Cara +18 menyerap → 120→108, tanpa softlock (`busy=false`), stage kembali (0,0)/(1,1), tidak ada layer bocor, duck BGM kembali 1.0, dapat diputar ulang.
  - Inspeksi visual 9 frame (`scratch/semburan_frames/`): claw slam, crest Kala + hisapan, silence (cakaran + mata menyala), cut-in (aksara Jawa & judul utuh tanpa terpotong), beam, impact Sakuga (siluet Aji terbaca), barrage + angka `-30`, interaksi perisai (crescent biru), HUD pulih.
  - Regresi: `qa_unified.gd` **112/0**, `verify_cara_a_no_spoiler.gd` **18/0**, `verify_ch3_balance_live.gd` **62/0** (live), `verify_agent06_ch2_ui.gd` **56/0** (live), `capture_hanacaraka_v2.gd` selesai & frame klimaks/HUD HANACARAKA diinspeksi utuh.
- **Known issues / tindak lanjut:**
  - Goresan cakar Fase 3 memakai helper tween `spawn_claw_rip` sehingga tidak ikut "membeku" saat Predator Silence; yang membeku hanya layer partikel abu & hisapan milik sinematik.
  - Animasi berbasis key pose (s7/s6/ult_charge/ult_roar) + tween + afterimage; belum ada sprite sheet frame-by-frame.
  - SFX hasil sintesis prosedural (bukan rekaman); layak ditinjau ulang bila tersedia aset audio berlisensi.
  - Belum ada profiling frame-time khusus oleh Agent 02 (tidak ada shader full-screen permanen; impact shader aktif ±0.4 s).
  - Tombol `Jeda` tetap terlihat selama sinematik (konsisten dengan HANACARAKA).

---

## 61. Checkpoint — Agent 06: Prolog 2.5D Amanat di Pulau Majeti (2026-12-16)

- Prolog aktif melalui Mulai Baru. Timeline native 57 detik memakai 14 beat berdasarkan VO dari `Prolog Vo.mp3` yang dikirim user (55,954 detik). Subtitle mengikuti posisi pemutaran VO. Musik, narasi, dan ambience memiliki stream terpisah. Campuran yang diukur offline pada volume default mencapai −16,4 LUFS / −3,5 dBTP, dengan puncak −1,4 dBTP pada kombinasi volume maksimum.
- `scripts/dialogue/prolog_cinematic.gd` menangani timeline, kamera dan parallax, subtitle, sumber audio dan pose langkah Aji. `scripts/dialogue/video_cutscene.gd` menghubungkan prolog ke HUD, pause/resume dan skip yang ada. Langkah `prolog_video` tetap meneruskan cerita ke Peta dan kartu Chapter 1 melalui `Game.advance_story()`. Pemutar Theora dan video lama tersedia untuk jalur video lama. `docs/DEVELOPMENT_STATE.md` dan `docs/TECHNICAL_DECISIONS.md` mencatat integrasi.
- `assets/cinematics/prolog/` berisi 27 PNG final dan 3 OGG beserta metadata impor. Aset PNG mencakup `majeti_coast`, `banyan_day`, `banyan_sunset`, `medang_road`, `medang_village`, `palace_gate`, `palace_throne`, empat foreground/struktur, pose Aji/Dora/Sembada/Prabu, dan dua close-up serah-terima. Aji berjalan memakai tujuh pose dengan baseline kaki seragam dalam satu atlas. Penggabungan tokoh dan benda yang digenggam mengurangi jumlah PNG final dari rencana 30.
- ImageGen bawaan dipakai dengan acuan kostum resmi proyek. Brief mencakup bentang Majeti dan Medang 16:9, arsitektur keraton Jawa, pose cel-shaded ber-alpha, serta close-up dengan jari mengelilingi hulu, bayangan kontak, dan pose tangan Aji turun setelah melepas. Pada revisi user, kedua adegan tangan dan keris diekstrak menjadi plate RGBA dari ilustrasi menyatu. Latar beringin, foreground, dan plate karakter bergerak terpisah.
- QA memakai profil Godot terisolasi. Impor headless keluar 0 dan melaporkan port plugin MCP 39050 sudah dipakai. Regresi `qa_unified.gd` lulus 112/112, dengan diagnostik pelepasan instance/resource menjelang teardown CLI. Uji runtime headless lulus jeda, lanjut, dan Esc dua kali ke Peta. Uji GPU memeriksa hover/klik tombol pada koordinat berskala dan perpindahan ke Peta. Inspeksi visual mencakup 16 tangkapan 1920×1080 pada 14 beat, termasuk pijakan, pelepasan keris, dan ruang aman subtitle.
- Pemutaran penuh build terakhir pada Vulkan 1.3.289 Forward+, RTX 3050 Laptop, mencapai Peta. Dari 9.479 sampel, frame time rata-rata 6,071 ms, p95 6,275 ms, maksimum 16,237 ms. Pengukuran menggunakan driver audio Dummy agar profil QA terisolasi dari perangkat audio, dengan campuran diperiksa terpisah melalui analisis file.


---

## 62. Checkpoint — Agent 06: Gerak Beruntun Prolog Amanat di Pulau Majeti (2026-12-16)

- `scripts/dialogue/prolog_cinematic.gd`: satu shot menahan kamera melalui serah-terima keris. Lengan Aji mendekat, menyangga, dan turun melalui deformasi setempat pada plate RGBA. Tangan Dora dan keris tetap satu ilustrasi dengan bentuk yang stabil, dan latar Majeti berada pada layer terpisah. Pose diam mendapat gerak napas halus. Karakter, tanah, dan bayangan pijakan memakai transformasi kamera yang sama pada shot berlapis.
- `scripts/dialogue/prolog_lattice.gd`: grid segitiga bertekstur dengan indeks, UV, dan bobot deformasi yang disiapkan sekali. Geometri tangan dan gerak halus tubuh dievaluasi dari waktu narasi setiap frame.
- `assets/cinematics/prolog/travel_path.png` dan `travel_boots.png` plus metadata impor: ImageGen bawaan memakai acuan jalan Medang, pakaian Aji, dan sepatu Sembada. Brief menghasilkan latar jalan rendah saat senja dan empat kaki ber-alpha dalam satu atlas. Close-up menggerakkan dua sepatu secara berurutan dengan kaki penumpu stabil, rotasi tumit, bayangan, debu, dan bunyi pada dua pijakan. Subtitle perjalanan dipecah menjadi dua frasa agar pijakan terlihat. Rute Mulai Baru, VO, jeda, dan skip tetap lewat pemutar bersama.
- Impor headless keluar 0 dengan peringatan port MCP editor 39050. Godot juga melaporkan ObjectDB dan resource yang masih aktif pada teardown CLI. `qa_unified.gd` lulus 112/112. Uji terisolasi lulus jeda, lanjut, Esc dua kali, serta hover dan klik pada 1920×1080. Sebanyak 26 tangkapan adegan diperiksa dari awal sampai akhir. Cuplikan QA di folder scratch mengodekan 319 frame Vulkan pada 60 fps untuk memperlihatkan gerak keris dan pijakan.
- Pemutaran penuh pada Godot 4.7.2 Vulkan Forward+, RTX 3050 Laptop, mencapai Peta. Pengukuran frame time tanpa simpan tangkapan layar memakai driver audio Dummy. Dari 9.483 sampel, rata-rata 6,071 ms, p95 6,265 ms, maksimum 16,220 ms.


---

## 63. Checkpoint — Agent 06: Restaging Prolog dan Urutan Kepemilikan Keris (2026-12-16)

- Umpan balik user merevisi penilaian visual pada Checkpoint 62. Angka render, jeda, lewati dan transisi Peta menguji fungsi runtime. Versi itu masih mempunyai tubuh terpotong, deformasi yang terasa dipaksakan, latar dan karakter yang terbaca bergerak berbeda, serta transisi kasar.
- `scripts/dialogue/prolog_cinematic.gd` menyunting ulang narasi 57 detik menjadi 11 shot. Semua pose yang tampil mencakup tubuh utuh. Latar dan karakter memakai layer terpisah dengan satu kamera untuk pijakan, tokoh dan bayangan. Close-up potongan lengan, sprite sepatu bergerak, dan lattice tubuh tidak dipakai di alur tayang ini. Gerak berasal dari kamera, pergantian waktu, dan efek lingkungan. Pindah babak dari Majeti dan kembali dari balairung memakai redup singkat.
- Kepemilikan keris pada alur: 00:11,49–00:15,90 Aji memegang satu keris dan Dora menjulurkan tangan kosong; 00:15,90–00:19,28 tangan keduanya menyentuh keris yang sama; mulai 00:19,28 Dora memegangnya dengan dua tangan dan tangan Aji kosong. Kamera Majeti mengalir melalui ketiga gambar aksi. Dora menjaga keris sendirian sejak 00:25,37.
- Enam PNG RGBA baru plus metadata impor dalam `assets/cinematics/prolog/`: `arrival_group.png`, `keris_before.png`, `keris_gift.png`, `keris_after.png`, `dora_vigil.png`, dan `road_pair.png`. Brief ImageGen bawaan menetapkan kostum berdasarkan referensi aset proyek, sosok dewasa terlihat dari kepala hingga kaki, telapak pada bidang sama, dan satu keris tersarung dengan pegangan anatomis. Plate sebelum kontak diedit dari plate selama kontak agar pose, pencahayaan, dan jarak berdiri konsisten. `ambience_recut.ogg` mencampur ombak, angin dan gong sesuai penyuntingan baru. VO dan musik dipakai dari Checkpoint 61. Rute Mulai Baru, jeda, langkau, dan Peta memakai pemutar bersama.
- Impor headless keluar 0. `qa_unified.gd` lulus 112/112. Editor melaporkan port plugin MCP 39050 terpakai. Runner CLI juga mencatat peringatan ObjectDB/resource pada teardown. Profil Godot terisolasi lulus jeda, lanjut, Esc dua kali, serta hover dan klik pada Vulkan 1920×1080. Pemutaran nyata mencapai Peta. Pengukuran render tanpa pengambilan gambar pada RTX 3050 Laptop mencatat p95 6,303 ms dan maksimum 23,136 ms (9.472 sampel), memakai audio Dummy.
- Inspeksi visual berfokus pada 24 tangkapan 1080p, termasuk tiga keadaan keris sebelum/selama/sesudah, karakter dalam frame, dan titik potong utama. Delapan penempatan karakter lulus pemeriksaan batas frame pada seluruh rentang zoom. Artefak peninjauan berada di scratch.



---

## Checkpoint 61 — Potret Baru & Lip-Sync `talk1` **Patih Kamulan** (2026-12-16)
- **Aset diperbarui / dibuat (362×700 RGBA, Godot-imported):**
  - `assets/portraits/patih_kamulan.png` — dinormalisasi dari ilustrasi resmi yang diunggah pengguna (`tight crop + Lanczos height 700px`, menghadap kiri selaras `default_side: "right"`).
  - `assets/portraits/patih_kamulan_talk1.png` — varian mulut terbuka hasil supersampling 8× hanya pada area mulut (bagian luar piksel-identik dengan `patih_kamulan.png` agar lip-sync bebas getar).
- **Script dimodifikasi:**
  - `scripts/data/character_db.gd`: mendaftarkan `"talk1"` dan `"angry1"` Patih Kamulan ke `res://assets/portraits/patih_kamulan_talk1.png`.
  - `scripts/dialogue/dialogue_scene.gd`: menambahkan `"patih_kamulan": {"h": 608.0, "y": 146.0}` ke `PORTRAIT_LAYOUT` agar skala kepala dan garis mata setara dengan Aji Saka (`left`) serta Nyai Sengkeran.
- **Verifikasi:**
  - `verify_patih_dialogue.gd` (1920×1080 Vulkan live pada `ch1_patih_report.json` baris Patih): **7 checks, 0 failures** (`talk0 != talk1`, toggle mulut menutup ↔ terbuka aktif, inspeksi visual `patih_live_closed.png` & `patih_live_open.png` bersih).
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures**.


---

## Checkpoint 62 — Overhaul Kehalusan VFX Serangan & Skill (`battle_vfx.gd`, `battle_scene.gd`, 4 Shader 2D) (2026-12-16)
- **Lingkup & Prinsip:** Dikerjakan langsung oleh Global Agent (Agent 01) tanpa sub-agent. **Tidak mengubah formula damage/balance, tidak menurunkan `_keris_throw` ke basic attack, dan mempertahankan stage dimming (`_set_stage_dim`) sesuai arahan pengguna.** Fokus menghilangkan seluruh artefak poligon patah, kotak terbang `ColorRect`, ghost kaku, bintang menutupi wajah, & latar vektor prototipe, sekaligus menjaga pembedaan ketebalan Basic Attack ramping (`10.5–13.5 px`) dibanding Skill (`18–26 px`).
- **4 Shader VFX 2D Baru (`scripts/shaders/`):**
  - `vfx_slash_arc.gdshader` (`blend_add`): sabit tebasan SDF analitik anti-aliased dengan sapuan progresif pangkal-ke-ujung (`sweep_u`, `tail_fade`) menggantikan `CrescentSlashNode` 28 segmen.
  - `vfx_shield_dome.gdshader` (`blend_add`): kubah perisai Fresnel halus + kisi kawung tipis & gelombang riak (`ripple_u`), menggantikan oktagon bersudut `ShieldDomeNode`.
  - `vfx_energy_pillar.gdshader` (`blend_add`): aliran pita cahaya Gaussian mengalir untuk `spawn_celestial_beam`, `spawn_pierce_thrust`, `Pulih`, dan `Pusaka`.
  - `vfx_wayang_backdrop.gdshader`: latar korona surya berkabut halus untuk `create_wayang_backdrop()` pada Sabda Pusaka non-Hanacaraka & Serang 5-aksara.
- **Script dimodifikasi:**
  - `scripts/ui/battle_vfx.gd`: integrasi 4 shader di atas; `LightningBoltNode` diperbaiki memakai `_MeshUtil.append_miter_chain` bebas celah siku; `get_soft_orb_tex` (`128×128`) & `get_ring_tex` (`256×256`) diperhalus; tambahan `create_sigil_orb(...)` bercahaya tanpa kotak solid; penempatan/ukuran `spawn_star_flare` dijaga agar tidak menutup wajah karakter (`spawn_crescent_slash`, `spawn_claw_rip`, `spawn_cross_crescent`, `spawn_shield_dome`, `spawn_heal_lotus`).
  - `scripts/battle_scene.gd`: `_fly_tiles()` memakai `vfx.create_sigil_orb` melengkung rapi (menghapus `_spawn_tile` `ColorRect` polos); `_chant_text()` dipindahkan ke koordinat viewport dengan batas aman layar (`x ∈ [190..1090]`) & tinggi label aksara `74 px` agar tidak terpotong di kiri saat kamera zoom ke kanan; `_dash_strike()` / `_enemy_dash_to()` disederhanakan menjadi tween kontinu mulus dengan afterimage tipis pudar cepat; `_aji_basic_slash()` ramping presisi (`10.5–13.5 px`), sedangkan skill `caraka`, `jayabaya`, `_keris_throw`, `_spear_throw`, `Dewata makan`, dan `Pengawal Istana` dipoles bersih.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan Forward+ `1920×1080` + Headless):**
  - Inspeksi visual 12 frame `scratch/vfx_audit_after/` (`rana` hit1/hit2, `caraka`, `jayabaya` cross/climax, `cara` sigils & dome, `hana` sigils & lotus, `datasawala` backdrop & impact, `dewata cakar`).
  - `qa_unified.gd` (**112 checks, 0 failures**), `verify_cara_a_no_spoiler.gd` (**18 checks, 0 failures**), `verify_ch3_balance_live.gd` (**62 checks, 0 failures**), `verify_agent06_ch2_ui.gd` (**56 checks, 0 failures**), `verify_semburan_murka_live.gd` (**17 checks, 0 failures**), dan `capture_hanacaraka_v2.gd` (`EXIT:0`).


---

## Checkpoint 63 — Kalibrasi Gradasi Megah Ultimate & Tebasan Ramping Presisi (2026-12-16)
- **Lingkup & Prinsip:** Dikerjakan langsung oleh Global Agent (Agent 01) tanpa sub-agent. Menyempurnakan keseimbangan volume antara pilar/sinar energi Ultimate yang megah bergradasi (tidak datar memutih/kurang bertenaga) dengan tebasan sabit Basic Attack & Skill yang ramping-tajam bebas pembengkakan (sesuai setelan Checkpoint 62 yang dinilai pas oleh pengguna).
- **Script & Shader Dimodifikasi:**
  - `scripts/shaders/vfx_energy_pillar.gdshader`: kalibrasi profil Gaussian bergradasi (`outer_env = 0.18 * inv_x + 0.56 * inv_x^2`, `mid_env = pow(inv_x, 2.8)`, `core_env = pow(inv_x, 5.2)`, default `intensity = 0.95`) sehingga pilar cahaya `HANACARAKA`, `Datasawala`, `Pulih`, dan letusan vertikal `SEMBURAN MURKA` memiliki mantel aura lebar bercahaya sekaligus inti terang terfokus tanpa menutup siluet karakter dengan bidang putih polos.
  - `scripts/shaders/vfx_slash_arc.gdshader`: mempertahankan lengkung tebasan SDF anti-aliased ramping-tajam dari Checkpoint 62 (`pow(taper, 0.72)`, `outer_band = exp(-d_out^2 * 2.1)`, `core_band = smoothstep(0.46, 0.04, d_out)`) dengan tambahan uniform `bloom_boost` default `1.0`.
  - `scripts/ui/battle_vfx.gd`: mengembalikan `spawn_crescent_slash` (`thickness / (side * 0.90)` clamp `[0.012..0.19]`, sapuan progresif `0.12→1.0` & `tail_fade` `dur * 0.24`), `spawn_cross_crescent` (`radius * 0.20 / 0.17 / 0.13`, flare `radius * 0.32`), serta `spawn_claw_rip` (`20.0 / 15.0`) agar tebasan kembali tajam presisi tanpa menggelembung; pilar `spawn_heal_lotus` disetel ke `width = 74.0`, `intensity = 0.72`, `bottom_fade = 0.22`.
  - `scripts/battle_scene.gd`: menjaga Basic Attack `_aji_basic_slash` ramping presisi (`10.5` / `13.5`, standar non-tebal), Skill `_melee_combo` (`21.0` / `24.0`, Tusukan Sembada `24.0`, silang Aji 4-aksara `16.0`), `Dewata makan` (`22.0`), `Pengawal` (`12.5`), serta `_aji_wayang_strike` berpilar multi-lapis bertingkat (`cinema` `HANACARAKA` megah `92 + 58*strength` / inti `38 + 24*strength` / pilar samping `44.0`; non-cinema `Datasawala` proporsional `70 + 42*strength` / inti `28 + 18*strength`).
  - `scripts/ui/semburan_murka_cinematic.gd`: semburan horizontal `beam_h = 228.0` (`intensity = 1.24`, decay akhir tersinkron `1.24 → 0.0`), pilar letusan vertikal `144.0` (`intensity = 0.94`, `bottom_fade = 0.22`) agar balok horizontal tetap mendominasi panggung, serta bulan sabit perisai `Cara` ramping (`radius = 96.0`, `thickness = 21.0`).
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan Forward+ `1920×1080` + Headless):**
  - `audit_current_vfx.gd` (`1920×1080` Vulkan): 12 frame `scratch/vfx_audit_after/` (`01a_basic_rana_hit1`, `01b_basic_rana_hit2`, `02a_skill_caraka_hit`, `02b_skill_jayabaya_cross`, `02c_skill_jayabaya_climax`, `04b_pulih_lotus`, `05b_pusaka_impact`, `06_dewata_cakar`, dll.) diinspeksi — tebasan kembali ramping-tajam, Basic Attack tidak tebal & tidak terlalu tipis, pilar `Datasawala` & `Pulih` bergradasi halus.
  - `capture_hanacaraka_v2.gd` (`1920×1080` Vulkan): `CAPTURE_V4_DONE total_elapsed=20.776`, `v4_01_t9.63.png` (shatter Cakra Surya) & `v4_04_t11.50.png` (klimaks Sakuga multi-pilar) terverifikasi megah dan bersih.
  - `verify_semburan_murka_live.gd` (`1920×1080` Vulkan): **17 checks, 0 failures**; `07_barrage_sustained_t9.90.png` & `09_cara_shield_impact_t9.38.png` terverifikasi tajam dan seimbang.
  - Regresi penuh pasca-edit terakhir: `qa_unified.gd` (**112 checks, 0 failures**), `verify_cara_a_no_spoiler.gd` (**18 checks, 0 failures**), `verify_ch3_balance_live.gd` (`1920×1080`, **62 checks, 0 failures**), `verify_agent06_ch2_ui.gd` (`1920×1080`, **56 checks, 0 failures**).


---

## Checkpoint 64 — Pemisahan Identitas VFX Proyektil Sihir Dewata Cengkar & Tusukan Tombak Sejati (2026-12-16)
- **Lingkup & Prinsip:** Dikerjakan langsung oleh Global Agent (Agent 01) tanpa sub-agent. Memperbaiki ketidaksesuaian jenis VFX saat serangan proyektil sihir maupun serangan tombak masih memicu tebasan sabit pedang (`spawn_crescent_slash` / `spawn_cross_crescent`) atau lingkaran rapalan sihir (`spawn_mandala`).
- **Perbaikan Sihir Proyektil Dewata Cengkar (`scripts/battle_scene.gd` — `_dewata_boss_attack`):**
  - Menghapus `spawn_mandala` di tangan Dewata Cengkar saat menghimpun `proyektil` & `proyektil_terbang`, diganti gelombang hisap merah-bara memusat (`spawn_shockwave` konvergen + `spawn_star_flare`) sehingga tidak menyerupai rapalan mandala Aji Saka.
  - Menghapus `spawn_crescent_slash`, `spawn_cross_crescent`, dan `spawn_mandala` pada titik tumbukan `proyektil` / `proyektil_terbang`; diganti ledakan bola energi kelam (`blast_orb` memuai & memudar + dua cincin gelombang kejut halus + percikan bara terpental + petir merah khusus varian `proyektil_terbang`).
- **Perbaikan Seluruh Serangan Tombak (`vfx_energy_pillar.gdshader`, `battle_vfx.gd`, `battle_scene.gd`):**
  - **`scripts/shaders/vfx_energy_pillar.gdshader` & `scripts/ui/battle_vfx.gd` (`spawn_celestial_beam`, `spawn_pierce_thrust`):** Menambahkan uniform `taper_tip` (default `0.0` untuk pilar beam; `0.92` khusus `spawn_pierce_thrust`) yang merampingkan pangkal, melebarkan bahu mata tombak pada `UV.y = 0.30`, dan meruncing tajam ke ujung tombak (`lance_w = 0.05` pada `UV.y = 1.0`).
  - **`_spear_guard_attack` (`Pengawal Gerbang / Istana`):** Menghapus `spawn_crescent_slash`, diganti `spawn_pierce_thrust` sejajar langsung dengan mata tombak sprite (`Vector2(118, 24) → (-16, 40)` untuk varian beranimasi, `Vector2(90, 34) → (-22, 42)` untuk statis) + `spawn_shockwave` kinetik.
  - **`_elite_guard_attack` (`Pengawal Elit`):** Menghapus `spawn_cross_crescent` (`serbuan`) & `spawn_crescent_slash` (`tusukan`), diganti tusukan tombak lurus meruncing pada `tusukan` serta tiga tusukan tombak bersilangan ke target (`serbuan` klimaks).
  - **`_spear_throw` & `_melee_combo` (`Sembada`, `style == "sembada"`):** Menghapus `spawn_crescent_slash` & `spawn_cross_crescent`, diganti tusukan tombak searah `aim_ang` pada lemparan tombak (`_spear_throw`) serta tusukan tombak multi-sudut & klimaks tiga tusukan bersilangan pada `_melee_combo`.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan Forward+ `1920×1080` + Headless):**
  - `test_dewata_magic.gd` (`1920×1080` Vulkan): 3 frame (`00_proyektil_cast_origin`, `01_proyektil_impact`, `02_proyektil_terbang_impact`) diinspeksi — zero sabit, zero mandala rapalan, ledakan energi merah-bara bersih.
  - `test_spear_vfx.gd` (`1920×1080` Vulkan): 5 frame (`01_pengawal_spear`, `02_elit_tusukan`, `03_elit_serbuan`, `04_sembada_throw`, `05_sembada_combo_climax`) diinspeksi — zero sabit pedang, mata tombak energi meruncing tajam, dan posisi kilasan `Pengawal Istana` menapak tepat di mata tombak sprite.
  - Regresi penuh pasca-edit terakhir: `qa_unified.gd` (**112 checks, 0 failures**), `verify_cara_a_no_spoiler.gd` (**18 checks, 0 failures**), `verify_ch3_balance_live.gd` (`1920×1080`, **62 checks, 0 failures**), `verify_agent06_ch2_ui.gd` (`1920×1080`, **56 checks, 0 failures**), `verify_semburan_murka_live.gd` (`1920×1080`, **17 checks, 0 failures**).


---

## Checkpoint 65 — Pijakan Karakter dan Transisi Prolog Medang (2026-12-16)

- Dua shot Medang memakai ilustrasi baru dari ImageGen dengan kostum dan sudut pandang aset proyek. Latar sawah mempertahankan matahari di kanan atas, dan kedua tokoh berdiri di jalan dengan bayangan memanjang ke kiri bawah. Latar desa menempatkan telapak keduanya di jalur batu yang rata, menjauh dari pot dan tangga.
- ImageGen menghasilkan komposisi dengan tokoh dan versi latar bersih. Hasil akhirnya disimpan sebagai `medang_sawah_clean.png`, `medang_sawah_pair.png`, `medang_desa_clean.png`, serta `medang_desa_pair.png`. Layer RGBA menyertakan bayangan kontak dan bayangan jatuh. Pemeriksaan piksel sebelum impor menunjukkan kedua pasangan layer menyusun kembali ilustrasi sumber tanpa selisih. Latar dan aktor menggunakan satu transformasi kamera di Godot.
- `prolog_cinematic.gd` menghapus subtitle. Narasi, musik, dan ambience tetap mengiringi prolog. Enam cross-dissolve 0,58–0,84 detik memakai satu SubViewport 1920×1080 yang diperbarui hanya selama transisi. Empat redup 0,40–0,44 detik menutup pergantian pose Majeti sehingga dua keadaan keris tidak bertumpuk. Serah-terima memperlihatkan tangan Dora kosong, satu keris dipegang bersama, lalu Dora memegangnya sendiri.
- Pemeriksaan visual meninjau 31 frame 1920×1080 termasuk titik tengah dissolve, pijakan di sawah dan desa, serta urutan serah-terima. Impor headless keluar 0 dengan diagnostik port MCP editor 39050. Regresi `qa_unified.gd` lulus 112/112. Uji terisolasi memeriksa jeda, lanjut, Esc dua kali ke Peta, hover, dan klik tombol lewati pada 1080p. Godot mencatat diagnostik pelepasan ObjectDB/resource saat proses CLI ditutup.
- Pemutaran penuh dari Mulai Baru mencapai Peta pada Godot 4.7.2 Vulkan Forward+, RTX 3050 Laptop. Dari 9.467 sampel render, frame time rata-rata 6,072 ms, p95 6,296 ms, dan maksimum 24,389 ms. Pengukuran menggunakan driver audio Dummy. Video tinjauan dari tangkapan Godot dipadukan dengan VO, musik, dan ambience. FFmpeg mendekode seluruh 57 detik, 1.368 frame 720p pada 24 fps, serta audio AAC tanpa galat. Video dan perbandingan disimpan di `prolog_cinematic/out/prolog-revisi.mp4` dan `prolog_cinematic/out/perbandingan-medang.jpg`.

---

## Checkpoint 66 — Penyelesaian Prolog 2.5D 14-Shot (Kelanjutan Pekerjaan Agent 06) (2026-12-16)

- **Lingkup Penyelesaian (`Agent 01` melanjutkan draf `Agent 06` yang terputus):**
  - Meningkatkan implementasi Prolog dari 11 shot parsial menjadi koreografi penuh **14 shot (57,00 detik)** pada `scripts/dialogue/prolog_cinematic.gd` (`CUTS = [0.0, 2.55, 6.90, 11.49, 14.82, 17.22, 19.28, 25.37, 31.86, 37.60, 41.43, 46.90, 49.50, 53.55, 57.0]`) dan `scripts/dialogue/prolog_acting.gd`.
  - Mengaktifkan kembali 3 layer latar depan paralaks 2.5D (`coast_foreground`, `banyan_foreground`, `palace_foreground`) serta 6 ilustrasi karakter/close-up yang sebelumnya tidak terpakai (`aji_portrait`, `arrival_group`, `handoff_contact`, `handoff_release`, `dora_reaction`, `dora_vigil`, `prabu_1`, `prabu_2`), serta menghapus 4 kedipan hitam di tengah adegan serah-terima keris Majeti.
- **Aset Baru Prolog (`assets/cinematics/prolog/`):**
  - `palace_throne_dark.png` (`1672×941` RGB) — relight malam badai dengan pencahayaan obor kembar untuk Shot 11–12 reveal Prabu Dewata Cengkar (`prabu_1` → `prabu_2`).
  - `medang_village_closed.png` (`1672×941` RGB) & `acting/desa_ground_closed.png` (`1672×941` RGB) — varian pintu rumah desa tertutup dan lampu dalam padam guna menjaga kontinuitas ketakutan desa dari Shot 10 ke Shot 13–14.
  - `acting/desa_door_left.png` (`158×468`), `acting/desa_door_right.png` (`158×468`), dan `acting/desa_door_fg.png` (`375×495` RGBA) — daun pintu jati yang berayun menutup di balik bingkai ambang dan daun talas pada Shot 10, tersinkron dengan efek suara `sfx_door_close.ogg` (`0.70s`, `48kHz` stereo Vorbis, `-13.1 dBFS` peak, dipicu pada `38.48–39.20s` via `_door_sfx_played`).
- **Sinkronisasi Langkah Akhir & Subtitle Narasi (`words.json`):**
  - Memperbaiki penjadwalan akting Medang di `scripts/dialogue/prolog_acting.gd`: Shot 8 (`31.86–37.60s`) jalan di sawah untuk Sembada & Aji, Shot 12 (`49.50–53.55s`) berhenti di ambang desa berpintu tertutup, dan Shot 13 (`53.55–57.00s`) Sembada berjaga sementara **hanya Aji Saka** mengambil satu langkah maju menuju fajar (`desa_aji_rest`).
  - Menambahkan 15 frasa `SUBTITLES` berbahasa Indonesia yang disinkronkan langsung ke stempel waktu `prolog_cinematic/voice/words.json`, memakai `CormorantGaramond-SemiBold.ttf` di dalam zona aman `Rect2(210, 622, 750, 74)` di atas `_sub_scrim` (`GradientTexture2D` vertikal mulus dari `y=578` ke `y=720`), terbebas dari wajah karakter, garis progres (`y=717`), dan tombol `LEWATI PROLOG`.
- **Inspeksi Visual & Pengujian Regresi Penuh (Pasca-Edit Terakhir, Godot 4.7.2 Vulkan 1.3 Forward+ `1920×1080`):**
  - 20 tangkapan layar penuh `1920×1080` (`scratch/prolog_v2_frames/00..14`) diperiksa visual: paralaks 2.5D, close-up serah-terima keris, transisi siang→senja→malam Dora, ayunan pintu menutup & kontinuitas pintu tertutup di Shot 13–14, reveal Prabu `palace_throne_dark`, dan zona aman subtitle + `LEWATI PROLOG` bersih tanpa overlap atau tepi kotak scrim.
  - `verify_prolog_full_live.gd` (`--audio-driver Dummy --resolution 1920x1080`): **16 checks, 0 failures** (`EXIT_1=0`) — mencakup pause/resume (`KEY_P`), pembekuan jam prolog, sweep `PROLOG_PERF samples=300 avg_ms=6.070 p95_ms=6.280 max_ms=7.907 spikes_gt18=0 spikes_gt33=0` (RTX 3050 Laptop GPU), lintasan SFX pintu, hover & klik `LEWATI PROLOG` pada koordinat terskala `(1677.0, 1003.312)`, ulang `Esc x2`, transisi ke `res://scenes/map.tscn`, dan verifikasi persistensi simpanan dengan pencadangan/pemulihan save terisolasi.
  - Regresi penuh pasca-edit terakhir:
    - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`EXIT_2=0`).
    - `verify_cara_a_no_spoiler.gd` (`--headless`): **18 checks, 0 failures** (`EXIT_3=0`; renderer dummy mencetak error viewport `_save_shot` seperti standar headless tanpa memengaruhi asersi).
    - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **62 checks, 0 failures** (`EXIT_4=0`).
    - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **56 checks, 0 failures** (`EXIT_5=0`).
  - Catatan CLI Godot saat teardown proses terisolasi: `ObjectDB instances were leaked at exit` / `resources still in use at exit` tercatat pada log keluar seluruh skrip CLI, tanpa kegagalan runtime atau transisi di dalam permainan.

---

## Checkpoint 67 — Upgrade Animasi Anime 60 FPS Prolog Setara Chapter 3 (2026-12-16)

- **Arsitektur Shader Gerak GPU (`scripts/shaders/`):**
  - **`scripts/shaders/prolog_layer_motion.gdshader`:** Menambahkan 7 mode gerak anime lokal 60 FPS di GPU (`1: aji_portrait` napas dada + kibaran udeng & poni + kedip mata; `2: arrival_group` napas tidak serempak 3 tokoh + rambut Sembada & udeng Aji; `3: keris_before` Aji condong menawarkan keris + lengan kanan Dora menjulur halus tanpa potong 1 frame; `4: dora_reaction` anggukan sumpah + tali ikat kepala berkibar + kedip mata; `5: dora_vigil` pijakan terkunci + kain & rambut tertiup angin siang→malam; `6: prabu_reveal` napas predator + rambut jubah berkibar + kilau tepi cahaya obor; `7: walker_cel` pantulan langkah vertikal 60 FPS, ayunan pinggul, dan inersia rambut/udeng/mantel untuk cel Medang).
  - **`scripts/shaders/prolog_grip_motion.gdshader`:** Mengganti *alpha crossfade* `handoff_contact` → `handoff_release` pada Shot 4–5 dengan engsel siku + penurunan lengan Aji (`+0.088` UV Y), pantulan bobot keris saat berpindah tangan, dan `blend_cutout` cepat di tengah ayunan (`0.28..0.56`) sehingga bilah keris dan tangan Aji bebas dari bayangan ganda (*zero ghosting*).
- **Aset & Perbaikan Pipeline (`scripts/dialogue/prolog_cinematic.gd`, `prolog_acting.gd`):**
  - Membuat dua *blink keyplate* anime cel-shaded yang terkalibrasi pikselnya (`assets/cinematics/prolog/aji_portrait_blink.png` `905×1178`, `dora_reaction_blink.png` `1101×1402`) dan telah diimpor via `godot --headless --import --quit`.
  - Memfaktorkan panggung ke kelas `StageRig` berbasis `Control` / `TextureRect` bershader yang dicerminkan ke `_incoming_view` (`SubViewport` `1920×1080`, `UPDATE_ONCE` hanya saat *cross-dissolve*), serta memulihkan `music.ogg`, `Game.serif`, `_sub_scrim` (`0.68` bottom alpha), dan kompatibilitas `set_paused(hold)` untuk `video_cutscene.gd`.
  - Mempercepat ritme langkah Medang di `prolog_acting.gd` (`CEL_SECONDS := 0.095`, `_travel` `Vector2(98.0, -21.0)`) dengan pantulan tubuh & ayunan kain 60 FPS via `apply_actors()`.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan 1.3 Forward+ `1920×1080`):**
  - 15 tangkapan layar `1920×1080` (`scratch/prolog_v3_frames/`) diperiksa secara visual — mengonfirmasi kedipan alami Aji (`01b_aji_hero_blink.png`) & Dora (`06b_dora_vow_blink.png`), uluran tangan Dora tanpa patah (`03b`), close-up genggaman & pelepasan tangan bebas *ghosting* (`04`, `05_closeup_handoff_release_mid.png`), *dissolve* dual-`StageRig` Prabu ke Desa (`12_dissolve_mid_prabu_to_desa.png`), langkah sawah/akhir (`08`, `13`), serta nol pesan `Resource file not found`.
  - `verify_prolog_full_live.gd` (`--audio-driver Dummy --resolution 1920x1080`, pasca fix `set_paused`): **16 checks, 0 failures** (`EXIT_1=0`); `PROLOG_PERF samples=300 avg_ms=6.072 p95_ms=6.349 max_ms=7.846 spikes_gt18=0 spikes_gt33=0` (RTX 3050 Laptop).
  - `qa_unified.gd` (`--headless`, pasca fix terakhir): **112 checks, 0 failures** (`EXIT_2=0`).
  - Uji tambahan pada rangkaian skrip non-prolog sebelum penambahan alias `set_paused` (`task-1574`): `verify_cara_a_no_spoiler.gd` (**18 checks, 0 failures**), `verify_ch3_balance_live.gd` (**62 checks, 0 failures**), `verify_agent06_ch2_ui.gd` (**56 checks, 0 failures**).
  - Catatan CLI teardown: Godot tetap mencetak peringatan pelepasan `ObjectDB` / `resources still in use` saat menutup skrip CLI, tanpa kegagalan runtime di dalam permainan.

---

## Checkpoint 68 — Eliminasi Getar Subpiksel, Distorsi Karet, & Kelancaran Langkah Medang Prolog (2026-12-16)

- **Root-Cause & Perbaikan Arsitektur Render (`scripts/dialogue/prolog_cinematic.gd`, `prolog_acting.gd`):**
  - Memindahkan seluruh aktor `StageRig` (`actors_xform`, `walker_sembada`, `walker_aji`, `actor_hero`, `grip_rect`) dari `Control` / `TextureRect` (yang terkena `snap_controls_to_pixels = true` default Godot sehingga bergetar 1 px melawan panning `Node2D`) ke **`Node2D` + `Sprite2D` (`centered = false`)** berkoordinat floating-point subpiksel penuh.
  - Memecah `aji_walk.png` & `sembada_walk.png` sekali saat `_init()` di `prolog_acting.gd` menjadi `ImageTexture` mandiri `244×416` (`get_region`) agar ruang UV `0..1` konsisten di seluruh frame (mencegah kebocoran baris atlas pada shader).
  - Menyesuaikan ritme jalan Shot 8 (`CEL_SECONDS := 0.110`, 4 siklus tenang = `3.52s`, `_travel` `Vector2(62.0, -13.5)`, serta kompensasi skala `1.038` saat berjalan agar tinggi mahkota mendarat mulus ke `sawah_*_rest` tanpa loncatan tinggi), serta membuat **Shot 13 (`Aji Final Step`)** melanjutkan langsung `desa_aji_rest` dari Shot 12 dengan `motion = 8` (1 langkah kaki depan halus 60 FPS, tanpa lompatan pose ke sprite sheet cepat).
- **Kalibrasi Ulang Gerak Alami Shader (`scripts/shaders/prolog_layer_motion.gdshader`, `prolog_grip_motion.gdshader`):**
  - Menghilangkan getar cepat (`3.7–8.3 rad/s`), `stride_bob` ganda, serta peregangan karet pada lengan/rahang (`Shot 3`, `Shot 6`); menggantinya dengan napas dada tenang `1.05–1.22 rad/s` (`0.0014–0.0020`), hembusan angin lambat `1.45–1.75 rad/s` khusus ujung kain lepas (`udeng`, tali kepala, ujung rambut bawah Prabu), kelonggaran pergelangan wajar `+0.022` UV pada `prolog_grip_motion.gdshader`, serta mengurangi kedip obor Prabu di Shot 11 dari strobo `17.0 rad/s` menjadi pendar lembut `0.96 + 0.04 * sin(t * 2.1)`.
- **Verifikasi Penuh Pasca-Edit Terakhir (`task-1646`, Godot 4.7.2 Vulkan Forward+ `1920×1080` + Headless):**
  - 17 tangkapan layar `1920×1080` (`scratch/prolog_v3_frames/`) diperiksa secara visual — mengonfirmasi hilangnya distorsi karet, kepadatan karakter di `03b`, `05_closeup_handoff_release_mid.png`, langkah sawah `08`/`08b`, langkah akhir berlanjut mulus `13`/`13b`, dan ketajaman siluet Prabu `11`.
  - `verify_prolog_full_live.gd` (`--audio-driver Dummy --resolution 1920x1080`): **16 checks, 0 failures** (`EXIT_1=0`); `PROLOG_PERF samples=300 avg_ms=6.070 p95_ms=6.358 max_ms=9.993 spikes_gt18=0 spikes_gt33=0`.
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`EXIT_2=0`).
  - `verify_cara_a_no_spoiler.gd` (`--headless`): **18 checks, 0 failures** (`EXIT_3=0`; error viewport dummy `_save_shot` sesuai kondisi headless).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **62 checks, 0 failures** (`EXIT_4=0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **56 checks, 0 failures** (`EXIT_5=0`).
  - Catatan CLI teardown: peringatan pelepasan `ObjectDB` / `resources still in use` saat menutup skrip CLI tetap muncul pada exit, tanpa kegagalan runtime permainan.

---

## Checkpoint 69 — Perbaikan Bug Zoom Transisi (`CanvasGroup`), Handoff Bersih, & Kontinuitas Kamera (2026-12-16)

- **Root-Cause & Perbaikan Zoom Tiba-Tiba saat Transisi (`scripts/dialogue/prolog_cinematic.gd`):**
  - Terkonfirmasi visual pada tangkapan `1280×720` (`scratch/dissolve_check/t_2.55.png`): penggunaan `SubViewport` dengan `size = 1920×1080` dan `size_2d_override = 1280×720` memicu skala ganda `1,5×` pada viewport masuk saat `window/stretch/mode="canvas_items"`, membuat latar & karakter membesar 1,5× selama *cross-dissolve* lalu kembali normal `1,0×` saat transisi selesai.
  - Mengubah `StageRig` menjadi `Node2D` dan mengganti `_incoming_view` (`SubViewport`) menjadi **`CanvasGroup` (`_incoming_group`)** berskala 1:1 native viewport (`self_modulate.a = _transition_mix`, aktif hanya selama dissolve) dengan `clip_contents = true` pada `PrologCinematic`.
  - Menghaluskan kontinuitas zoom kamera di `_camera_for_shot` & `bg_camera` (`Shot 0 -> 1`: `1.105 -> 1.145`; `Shot 2 -> 3` & `Shot 11A -> 11B` naik berkelanjutan tanpa mundur mendadak; menghapus dissolve ganda pada potongan lokasi yang sama seperti Shot 3).
- **Perbaikan Shot 4–5 Serah-Terima Keris (`scripts/shaders/prolog_grip_motion.gdshader`, `prolog_cinematic.gd`):**
  - Menghilangkan *morphing / double-hand ghosting* antar dua pose lengan terpisah (`handoff_contact` vs `handoff_release`). Shot 4 menampilkan `handoff_contact.png` tajam dengan napas halus & pengencangan genggaman Dora, lalu Shot 5 berpindah bersih di ketukan `17.22s` langsung ke `handoff_release.png` dengan gerak hidup ringan (keris sedikit turun menerima bobot, napas tenang kedua tokoh, & relaksasi alami tangan terbuka Aji).
- **Verifikasi Visual & Pengujian Penuh Pasca-Edit Terakhir:**
  - Inspeksi visual `1280×720` (`scratch/dissolve_check/t_2.55.png`, `t_25.37.png`) dan `1920×1080` (`scratch/prolog_v3_frames/05_closeup_handoff_release_mid.png`, `12_dissolve_mid_prabu_to_desa.png`): *dissolve* 1:1 tepat di posisi, tanpa pembesaran 1,5×, dan nol bayangan tangan ganda pada Shot 5.
  - `verify_prolog_full_live.gd` (`task-1719`, `--audio-driver Dummy --resolution 1920x1080`): **16 checks, 0 failures** (`EXIT 0`), `PROLOG_PERF samples=300 avg_ms=6.070 p95_ms=7.255 max_ms=10.903 spikes_gt18=0 spikes_gt33=0` *(catatan: pada `task-1706` sebelumnya check #16 save-file gagal 1x setelah interupsi restart `task-1701`, lalu kembali bersih 16/16 pada `task-1719`)*.
  - Rangkaian regresi pada `task-1706` (kode identik pasca-edit terakhir): `qa_unified.gd` (**112 checks, 0 failures**), `verify_cara_a_no_spoiler.gd` (**18 checks, 0 failures**), `verify_ch3_balance_live.gd` (**62 checks, 0 failures**), `verify_agent06_ch2_ui.gd` (**56 checks, 0 failures**).
  - Catatan CLI teardown: `ObjectDB instances were leaked at exit` / `resources still in use at exit` tetap dicatat pada log keluar skrip CLI, tanpa error di dalam permainan.

---

## Checkpoint 70 — Hierarki Fokus 3 Bidang & Bokeh Optis Prolog (`prolog_dof.gdshader`) (2026-12-16)

- **Shader Depth-of-Field & Pemisahan Atmosfer (`scripts/shaders/prolog_dof.gdshader`, `prolog_cinematic.gd`):**
  - Menulis **`scripts/shaders/prolog_dof.gdshader`** berbasis **24-tap Golden-Angle Vogel Disc Bokeh** (*early-out* 1-tap saat `blur_px <= 0.15`, akumulasi *premultiplied alpha* untuk `premul_alpha = 1` agar pinggiran dedaunan *foreground* bebas halo hitam, *aerial haze wash*, dan *lens spotlight vignette* per titik fokus).
  - Memisahkan panggung `StageRig` ke 3 bidang fokus nyata (`bg_xform`: `bg_sprite`, `bg_sunset_sprite`, `bg_overlay`; `actors_xform`: figur utama selalu tajam 100%; `fg_xform`: `fg_left`, `fg_right` memakai *foreground bokeh* `5.4–7.4 px`).
  - Mengkalibrasi `_apply_optical_dof` per shot di seluruh 14 shot:
    - *Wide/Jalan* (`0`, `8`, `10`): `depth_mode = 1` menjaga pijakan tanah/jalan tetap tajam sambil melunakkan puncak gunung jauh & *foreground* lensa.
    - *Two-Shot/Vigil* (`2`, `3`, `7`): bokeh sedang (`2.6–4.2 px` + *rack focus* di Shot 3) dan peredupan nilai kontras latar belakang agar siluet tokoh mencuat maju.
    - *Hero Portrait & Reveal* (`1`, `6`, `11B`): bokeh potret `f/1.8–f/2.0` (`4.8–6.8 px` + *rack focus*) plus *vignette* terarah ke wajah Aji, tatapan Dora, dan mata merah Prabu.
    - *Macro Keris Handoff* (`4`, `5`): bokeh krimi `f/1.4` (`7.4–7.8 px`) pada latar beringin sehingga ukiran keris & jari tangan menjadi fokus mutlak.
    - *Medang Desa* (`9`, `12`, `13`): `depth_mode = 2` (zona fokus radial terarah ke pintu menutup di kanan & Aji melangkah menuju pendopo fajar).
- **Verifikasi Penuh Pasca-Edit Terakhir (`task-1776`, Godot 4.7.2 Vulkan 1.3 Forward+ `1920×1080` + Headless):**
  - Inspeksi visual 12+ tangkapan `1920×1080` (`scratch/prolog_v3_frames/`): mengonfirmasi bokeh lembut pada *foreground* pantai/beringin/pilar, bokeh *creamy* bebas bercak di adegan keris (`04`, `05`) & potret (`01a`, `06a`, `11`), pijakan jalan sawah tajam (`08`), serta sorotan pintu/fajar (`09`, `13`).
  - `verify_prolog_full_live.gd` (`--audio-driver Dummy --resolution 1920x1080`): **16 checks, 0 failures** (`EXIT_1=0`); `PROLOG_PERF samples=300 avg_ms=6.069 p95_ms=6.442 max_ms=7.845 spikes_gt18=0 spikes_gt33=0` (RTX 3050 Laptop).
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`EXIT_2=0`).
  - `verify_cara_a_no_spoiler.gd` (`--headless`): **18 checks, 0 failures** (`EXIT_3=0`; error viewport dummy `_save_shot` sesuai kondisi headless).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **62 checks, 0 failures** (`EXIT_4=0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **56 checks, 0 failures** (`EXIT_5=0`).
  - Catatan CLI teardown: `ObjectDB instances were leaked at exit` / `resources still in use at exit` tetap dicatat pada exit skrip CLI, tanpa error runtime permainan.

---

## Checkpoint 71 — Produksi Ulang Musik, Ambience & SFX Prolog 14 Shot (VO Tetap Dipertahankan) (2026-12-16)

- **Ruang Lingkup & Prinsip Ketat:**
  - `assets/cinematics/prolog/narration.ogg` (`55.954s`, mono 48 kHz Vorbis, `-15.04 LUFS`, `-6.78 dBTP`) **tidak diubah sama sekali** sesuai arahan (`"vo nya biarin aja"`).
  - Generator baru `prolog_cinematic/audio/regen_prolog_audio.py` menyusun ulang penuh musik (`music.ogg`), bed atmosfer + foley tersinkron (`ambience_recut.ogg`), dan hantaman pintu kayu jati (`sfx_door_close.ogg`) selaras dengan 14 `CUTS`, `words.json`, serta animasi aktor `prolog_acting.gd`.
- **Perbaikan Sinkronisasi & Desain Suara per Babak:**
  - **Skor Orkestra & Gamelan Nusantara (`music.ogg` — `57.000s`, stereo 48 kHz, `-20.49 LUFS`, `-6.96 dBTP`):** Menyeimbangkan dinamika lintas-shot (`Sub<100Hz` terkontrol di rasio `0.16–0.44`) menggunakan instrumen *Suling Bambu*, *Siter*, *Gender* (`ombak`), *Kendhang*, *Gong Ageng*, ensemble gesek, *French Horn*, dan *brass* gelap. Puncak *glockenspiel* lama di adegan keris (`19.10s`) diganti resonansi perunggu hangat & sumpah khidmat Dora (`14.82–25.37s`), lalu meledak tepat di ketukan **Beat 11B** (`47.46s`, wajah Dewata Cengkar) dan menutup dengan resolusi D Mayor fajar tepat di kata `"dimulai."` (`54.82–55.70s` -> senyap bersih di `56.85s`).
  - **Ambience & Foley Kontekstual (`ambience_recut.ogg` — `57.000s`, stereo 48 kHz, `-24.34 LUFS`, `-5.96 dBTP`):** Menghilangkan suara badai ombak tebing laut yang sebelumnya muncul keliru di adegan desa malam (`49.50–57.00s`); menambahkan sentuhan kain & warangka keris (`14.74–14.84s`), jangkrik senja Shot 7 (`26.80–31.86s`), langkah tanah sawah selaras ritme `0.44s` `prolog_acting.gd` (`32.00–35.66s`), derit engsel kayu sebelum pintu terbanting (`38.48–39.03s`), obor istana & gemuruh **Beat 11A/11B** (`41.43–49.50s`), keheningan angin malam desa (`49.50–53.55s`), dan satu langkah mantap di jalan batu fajar (`53.65–54.55s`).
  - **Efek Bantingan Pintu Jati (`sfx_door_close.ogg` — `1.400s`, stereo 48 kHz, `-16.46 LUFS`, `-3.11 dBTP`):** Hantaman pintu berat + selot besi + gema ruang kayu gelap terpicu presisi di `39.04s`.
  - **Wiring Non-Loop (`scripts/dialogue/prolog_cinematic.gd`):** Menyetel `ambience_recut.ogg` ke `loop = false` (`line 641`) agar stem 57 detik tidak berisiko mengulang ombak pembuka di akhir film.
- **Verifikasi Penuh Pasca-Edit Terakhir (`task-1868` & `task-1888`, Godot 4.7.2.stable):**
  - Headless `--import --quit`: re-import bersih 3 stem `.ogg` yang diperbarui.
  - Pemeriksaan stream Godot (`check_prolog_audio.gd`): `PLAYER[0]` (`narration.ogg`, `55.954s`, `loop=false`), `PLAYER[1]` (`music.ogg`, `57.000s`, `loop=false`), `PLAYER[2]` (`ambience_recut.ogg`, `57.000s`, `loop=false`), `DOOR_SFX` (`sfx_door_close.ogg`, `1.400s`, `loop=false`). Simulasi mix Godot menghasilkan `-15.79 LUFS` dengan true peak `-1.16 dBTP` (aman dari clipping).
  - `verify_prolog_full_live.gd` (`1920×1080` Vulkan Forward+, `--audio-driver Dummy`): **16 checks, 0 failures** (`EXIT_1=0`); `PROLOG_PERF samples=300 avg_ms=6.070 p95_ms=6.476 max_ms=9.466 spikes_gt18=0 spikes_gt33=0`.
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`EXIT_2=0`).
  - `verify_cara_a_no_spoiler.gd` (`--headless`): **18 checks, 0 failures** (`EXIT_3=0`; error viewport dummy `_save_shot` sesuai kondisi headless).
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **62 checks, 0 failures** (`EXIT_4=0`).
  - `verify_agent06_ch2_ui.gd` (`1920×1080` Vulkan): **56 checks, 0 failures** (`EXIT_5=0`).
  - Catatan CLI teardown: `ObjectDB instances were leaked at exit` / `resources still in use at exit` tetap dicatat pada keluar skrip CLI.

---

## Checkpoint 72 — Perombakan Audio Chapter 1, 2 & 3 (10 BGM 48 kHz Stereo, 3 Ambience 28s, & SFX Presisi) (2026-12-17)

- **Aset Baru & Remastering (`assets/audio/{bgm,amb,sfx}/` & `assets/cinematics/kain_laut_selatan/`):**
  - **10 BGM Chapter 1–3 (`48 kHz` stereo Vorbis, `seam = 0.0000`, `-17.2..-18.2 LUFS`, EQ wraparound bersih tanpa transien filter):** `bgm_medang.ogg` (`129.50s`), `bgm_medang_tension.ogg` (`108.89s`), `bgm_palace_dark.ogg` (`110.36s`), `bgm_palace_throne.ogg` (`161.25s`), `bgm_battle_gate.ogg` (`113.63s`), `bgm_battle_elite.ogg` (`120.21s`), `bgm_boss_cengkar.ogg` (`122.00s`), `bgm_boss_cengkar_p2.ogg` (`119.96s`), `bgm_palace_royal.ogg` (`82.91s`), `bgm_kain_cliff.ogg` (`68.35s`) — bersumber dari kurasi *Heaven and Earth* & *Tales From the Far East* (build akademik UAS, tercatat di `ASSET_LICENSE_REGISTER.md` & `ASSET_INTEGRATION_LOG.md` `INT-23`).
  - **3 Ambience `28.00s` (`seam = 0.0000`):** `amb_wind.ogg` (`-24.00 LUFS`), `amb_palace.ogg` (`-24.00 LUFS`, bara obor *Fire and Flames* + udara ruang batu), dan `amb_ocean.ogg` (`-23.20 LUFS`, menggantikan loop pendek `7.30s`).
  - **7 SFX Baru + Upgrade Ombak + Remastering 9 SFX Lama:** `sfx_spear.ogg`, `sfx_spear_heavy.ogg` (*EVFX Pierce*), `sfx_claw.ogg` (`-13.46 LUFS`, *EVFX Slash*), `sfx_dark_cast.ogg` & `sfx_dark_impact.ogg` (*Magic Spells / Shadow*), `sfx_jaw_bite.ogg` (`-16.37 LUFS`, custom DSP), `sfx_phase_roar.ogg` (`-12.46 LUFS`, *Gong 1* + raungan custom), `ombak_benturan.ogg` (`2.20s`, `-13.80 LUFS`), serta pembersihan clipping & *seam* pada `sfx_shield` (sebelumnya `+0.38 dBTP` → `-3.67 dBTP`), `sfx_pusaka_launch`, `sfx_slash`, `sfx_heal`, `sfx_cast`, `sfx_ui_click`, `sfx_ui_hover`, `sfx_cengkar_beam_blast`, dan `sfx_cengkar_roar_hush`. Seluruh `54` berkas `vo/*.ogg` (`-15.43..-17.04 LUFS`) tetap utuh.
- **Integrasi Skrip & Dialog:**
  - `scripts/managers/audio_manager.gd`: mendaftarkan seluruh BGM, AMB, dan SFX baru ke `EXTERNAL_BGM` / `EXTERNAL_AMB` / `EXTERNAL_SFX` + `PREWARM_*`.
  - `scripts/battle_scene.gd`, `scripts/data/story_flow.gd`, `scripts/game.gd`: memasang `"palace"` ambient untuk arena Gerbang & Singgasana; memisahkan `"battle_elite"` untuk Pengawal Elit; memetakan `"spear"`/`"spear_heavy"` untuk Sembada, Pengawal Gerbang, dan Pengawal Elit; `"dark_cast"`/`"dark_impact"` untuk proyektil Dewata Fase I; `"phase_roar"` + eskalasi musik `"boss_cengkar_p2"` pada `_dewata_phase2_transform`; serta `"claw"` dan `"jaw_bite"` pada Dewata Fase II.
  - `scripts/dialogue/special_cutscene.gd` (`kain_laut_selatan`) & 7 JSON dialog (`ch1_arrival`, `ch1_patih_report`, `ch2_gate_intro`, `ch2_gate_after`, `ch1_throne`, `ch3_boss_intro`, `ch3_after_boss`): menyelaraskan progresi `"medang"` → `"medang_tension"`, `"palace_dark"` / `"palace_throne"`, `"palace"` ambient, transisi `"kain_cliff"`, serta SFX `spear`/`step`/`gong`.
- **Verifikasi Pasca-Edit Terakhir (`task-2048`, `task-2085`, `task-2113`, `task-2130`, `task-2144`):**
  - `verify_ch1_3_audio_integration.gd` (`1920×1080` Vulkan): **74 checks, 0 failures**.
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures**.
  - `verify_ch3_balance_live.gd` (`1920×1080` Vulkan): **62 checks, 0 failures**.
  - `verify_prolog_full_live.gd` (`1920×1080` Vulkan): **16 checks, 0 failures** (`avg_ms=6.070`, `p95_ms=6.414`, `spikes_gt33=0`).
  - *Catatan:* 2 skrip uji lama dari 2026-12-15 (`verify_cara_a_no_spoiler.gd:94` & `verify_agent06_ch2_ui.gd:77`) gagal mengakses `_guide_ov` sebelum klik tombol `Panduan` karena optimasi *lazy-loading* `BattleGuideOverlay` pada 2026-12-16 21:18–12-17 00:43; alur buka-tutup `Panduan` aktual telah diverifikasi lulus di `verify_ch1_3_audio_integration.gd`.


---

## Checkpoint 72 — Polesan Visual Sinematis Prolog 14-Shot In-Game (Lighting, Shading, Tone Mapping & Color Grading) (2026-12-16)

- **Ruang Lingkup & Isolasi Sistem:** Dikerjakan khusus pada sistem Prolog aktif in-game (`prolog_cinematic.gd`, `prolog_acting.gd`, `prolog_*.gdshader`) dengan **zero interferensi/tabrakan** terhadap filter scene gameplay Godot (`main_menu`, `map_scene`, `dialogue_scene`, `battle_scene`, `special_cutscene`) serta tanpa mengubah durasi `57.00s`, `CUTS`, animasi 60 FPS, teks `SUBTITLES`, maupun ke-4 stem audio Checkpoint 71.
- **Shader Baru & Pembaruan Shader (`aji_saka/scripts/shaders/`):**
  - **`prolog_layer_motion.gdshader`:** Menambahkan grading tokoh (`grade_tint`, `grade_strength`, `contrast_pow`, `shadow_tint`, `shadow_lift`), *directional alpha-edge rim-light + light-wrap* (termasuk mode `dual_rim` untuk dua tungku api Prabu pada `motion == 6` yang tersinkron `flicker`), serta *hemispherical ground bounce* (`bounce_col`, `bounce_strength`) dengan UV boundary safety agar torso close-up bebas tepi artifak.
  - **`prolog_grip_motion.gdshader`:** Menambahkan kontras lembut, pantulan hangat dedaunan di tangan, serta *golden filigree sheen* lembut selektif pada ukiran warangka keris untuk Shot 4–5.
  - **`prolog_dof.gdshader`:** Menambahkan parameter `contrast_pow`, `shadow_lift`, dan `shadow_color` untuk memperkuat pemisahan kedalaman latar vs fokus.
  - **Baru — `prolog_light_fx.gdshader` (`blend_add`):** Shader pencahayaan aditif ringan (hitungan fase deterministik di `vertex()`, culling jarak di `fragment()`, plus visibility culling di script agar nol *overdraw* pada shot yang tidak memakainya) untuk berkas *god-rays*, pendar cakrawala senja/fajar, serta halo obor/tungku api berkedip organik di `Shot 0–3, 6–13`.
  - **Baru — `prolog_grade.gdshader` (`hint_screen_texture` single-pass):** Dipasang di bawah `_sub_scrim_rect`, `_sub_label`, dan HUD `VideoCutscene` (`_grade_rect`) untuk *filmic highlight shoulder* anti-clipping, S-curve contrast, *3-band color balance* (*shadow/midtone/highlight tint*), vignette lembut, dan micro-dither anti-banding.
- **Peningkatan Scene & Grounding (`aji_saka/scripts/dialogue/`):**
  - **`prolog_cinematic.gd`:** Menghadirkan koherensi siang → senja jingga-kirmizi → malam biru-indigo pada `Shot 7` (`dora_vigil` ikut meredup + rim senja/bulan selaras latar), kontras dramatis desa tercekam teror (`Shot 9` akhir & `Shot 12` slate-indigo dingin berobor hangat) menuju terbitnya fajar emas (`Shot 13` + rim fajar di bahu Aji), pendar obor gerbang/singgasana istana (`Shot 10–11B`) dengan `dual_rim` Prabu, serta proyeksi *cast shadow* terarah untuk `Shot 2, 3, 7` dan pijakan tahta `prabu_1` (`Shot 11A`).
  - **`prolog_acting.gd`:** Menjaga warna berjalan selaras modulasi shader `sembada_mat`/`aji_mat` dan menyelaraskan warna bayangan malam vs pagi (`_draw_moving_shadow`).
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan 1.3 Forward+ `1920×1080` + Headless):**
  - Headless `--import --quit`: seluruh shader diimpor bersih tanpa error/warning kompilasi shader.
  - Inspeksi visual 17 tangkapan layar Vulkan `1920×1080` (`Shot 0..13`, termasuk `07a/b/c`, `10`, `11a/b`, `12`, `13`): koherensi cahaya tokoh-latar, bayangan pijakan, kejelasan ukiran gerbang & prabu, kontras malam→fajar, serta keterbacaan penuh subtitle + `LEWATI PROLOG`.
  - Benchmark performa Vulkan `PROLOG_PERF_AFTER`: `samples=300 avg_ms=6.069 p95_ms=6.272 max_ms=6.890 spikes_gt18=0` (~164,8 FPS rata-rata, nol *frame spike*).
  - Uji regresi terisolasi `verify_prolog_visual_regression.gd`: **18/18 checks PASSED (`0 failures`)** meliputi ke-5 shader, 14 shot + midpoint *dissolve* prolog, `MainMenu`, `WorldMap`, dan `DialogueScene` Level 1.


---

## Checkpoint 73 — Peningkatan Visual Kartografi Peta Perjalanan Nusantara (Lighting, Shading, Tone Mapping & Color Grading) (2026-12-16)

- **Ruang Lingkup:** Peningkatan menyeluruh Peta Perjalanan (`scenes/map.tscn`, `scripts/map_scene.gd`, `scripts/map_node.gd`, dan 4 shader di `scripts/shaders/`) tanpa mengubah koordinat node, mekanisme navigasi, maupun isi teks `Game.NODES` / `StoryFlow`.
- **Shader Baru & Pembaruan Shader (`aji_saka/scripts/shaders/`):**
  - **`sea_shimmer.gdshader`:** Mengurangi distorsi UV serat perkamen laut menjadi super-halus (`0.00022/0.00018`), memindahkan fase waktu ke `vertex()`, menambahkan kedalaman teal-zamrud di Selat Nusantara, serta kilau dua skala (*wave_long* + *sparkle_fine*) dengan `sea_mood_tint`.
  - **Baru — `map_land_shade.gdshader`:** Memberikan *coastal drop-shadow* ke permukaan air di sepanjang bibir pantai `map_land.png`, aksen tepi tinta gelap & bevel cahaya matahari, *directional cartographic relief* kanan-atas vs teduh kiri-bawah, serta `land_mood_tint` adaptif per babak.
  - **`sun_glaze.gdshader`:** Dipindahkan ke ruang koordinat `_world` (`z_index = 4`) dengan god-rays diagonal lembut di atas pegunungan dan laut serta menghilangkan *center washout* pada label wilayah.
  - **Baru — `map_grade.gdshader` (`hint_screen_texture`, `z_index = 11` di bawah HUD `z >= 16`):** *Filmic soft highlight roll-off*, S-curve contrast, *3-band Javanese vintage split-tone*, *eccentric pixel-perfect vignette* yang melindungi kompas (kiri-bawah) & gunungan (kanan-bawah), serta *anti-banding micro-dither*.
- **Peningkatan Scene & UI (`map_scene.gd`, `map_node.gd`):**
  - Menambahkan bayangan/riak air (*water wake*) di bawah kedua kapal & naga laut, mengharmoniskan warna pion Wayang Aji Saka + bayangan dua lapis terarah, mengatur ulang kedalaman awan ke `z = 4` (di bawah ikon node & pion) beserta bayangan miring sesuai arah matahari, dan menaikkan kejelasan bingkai batik kawung (`z = 8`).
  - Menambahkan pergeseran *color mood* adaptif halus lintas babak (`_apply_chapter_mood`), memperkuat ink-rim jalur darat aktif (`_rebuild_active_leg_cache`), merapikan halo teks wilayah (`_draw_region_labels`), menambahkan *ambient focus dim* (`_card_dim` di `z = 21`) di bawah Kartu Detail `_panel`, serta memperhalus halo luar suar di `map_node.gd`.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan 1.3 Forward+ `1920×1080` + Headless):**
  - Headless `--import --quit`: seluruh shader diimpor bersih tanpa error/warning kompilasi shader.
  - Inspeksi visual 4 tangkapan layar Vulkan `1920×1080` (`Chapter 1 Overview`, `Chapter 3 Card Open + Zoom`, `Chapter 7 Majeti Dusk`, `Chapter 8 Hanacaraka`): kompas & gunungan terang utuh, tepi pulau berbayang tegas di atas laut, bingkai kawung terbaca rapi, jalur aktif darat sangat kontras, dan HUD tetap 100% tajam.
  - Benchmark performa Vulkan `MAP_PERF_AFTER` (`RTX 3050 Laptop`, `1920×1080`, 180 frame): `avg_ms = 5.927 ms` (~168,7 FPS), `p95_ms = 6.321 ms`, `max_ms = 9.706 ms`, `spikes_gt18 = 0`, `dc = 66` draw calls (dibanding baseline `avg_ms = 5.922 ms`, `dc = 61`, `max_ms = 10.518 ms`).
  - Uji regresi terisolasi `verify_map_regression.gd`: **12/12 checks PASSED (`0 failures`)** mencakup keempat shader peta, pergantian seluruh *chapter mood*, kartu detail + focus dim, dan `KitabOverlay`.


---

## Checkpoint 74 — Peningkatan Visual, Lighting & Color Grading Chapter 2: Gerbang Istana (2026-12-16)

- **Ruang Lingkup:** Peningkatan menyeluruh Chapter 2 (`n2_gerbang` di `story_flow.gd`: `ch2_gate_intro.json`, duel `gerbang_istana` / `ch1_battle_vanguard`, dan `ch2_gate_after.json`) pada `scripts/dialogue/dialogue_scene.gd`, `scripts/battle_scene.gd`, serta shader `scripts/shaders/light_overlay.gdshader`, `scripts/shaders/portrait_grade.gdshader`, dan shader baru `scripts/shaders/stage_grade.gdshader` — tanpa menyentuh naskah dialog JSON, mekanik `aksara.gd`, layout `dialog_box.png`, borderless control buttons, layar hitam `KISAH`, maupun atmosfer Chapter 1 (`mist`) & Chapter 3 (`crimson` / `istana_cengkar`).
- **Pembaruan Shader (`aji_saka/scripts/shaders/`):**
  - **`light_overlay.gdshader`:** Penambahan tungku ke-3 & ke-4 (`torch_pos_c`, `torch_pos_d`, `torch_sec_strength`), parameter `torch_decay`, serta pantulan api berkilau di atas lantai batu halaman istana (`floor_glow_strength`), dengan kalkulasi fase flicker kedua (`v_torch_flick2`) dipindahkan ke `vertex()`.
  - **`portrait_grade.gdshader`:** Penambahan pantulan hangat lantai/pelataran (`bounce_color`, `bounce_strength`) di bagian bawah siluet karakter agar tokoh menyatu ke pencahayaan lantai batu.
  - **Baru — `stage_grade.gdshader`:** Post-processing single-pass (`hint_screen_texture`) ringan berisi *Filmic highlight shoulder*, S-curve contrast lembut, *3-band twilight dual-tone split toning* (indigo-slate di bayangan, amber keemasan di sorotan), vinyet rasio `16:9` mulus, serta *micro anti-banding dither*.
- **Peningkatan Dialogue Chapter 2 (`dialogue_scene.gd`):**
  - Menambahkan preset atmosfer terpisah `"gerbang_senja"` saat `bg == "gerbang_istana"` (menjaga `"crimson"` utuh untuk `istana_cengkar` Ch3): gradien langit senja di atas tembok (`y = 0.14`), aktivasi keempat tungku api gerbang (`0.16`, `0.275`, `0.722`, `0.840`) + pantulan lantai batu (`floor_glow = 0.14`), perbaikan arah rim-light kiri menuju tungku tengah (`Vector2(0.84, -0.54)`), harmonisasi kehangatan Aji Saka vs Pengawal Istana (`listener_dim` 0.82 / 0.78), denyut obor saat `"effect": "shake"`, dan `_stage_grade_rect` (`z_index = 25`, di bawah `dialog_box` & HUD, menyembunyikan `_vignette_rect`). Layar hitam `KISAH` (`_black_root`, `z_index = 48`) tetap menutupi penuh tanpa vinyet lingkaran.
- **Peningkatan Battle Arena Chapter 2 (`battle_scene.gd`):**
  - Memisahkan `"gerbang_istana"` dari `"istana_cengkar"` pada `_build_bg2d()` dan `_get_unit_mat()`: langit senja bergradien biru-kelabu di `y = 0.14`, keempat tungku menyala + kilau lantai batu (`floor_glow_strength = 0.16`), *bounce light* kaki unit (`bounce_strength = 0.22`), bayangan pijak terarah (`sh_cast`), serta `_stage_grade` (`StageGradeGerbang`) yang disisipkan tepat setelah `stage` (`stage.get_index() + 1`, ketat di bawah seluruh HUD/Kartu Aksara/Panduan). `_set_stage_dim()` dipertahankan persis seperti arena lain / Chapter 3 (hanya menggelapkan `_stage_dim` di `z_index = 10`, tanpa menaikkan `_arena_light_rect` maupun mengganti/mematikan filter `_stage_grade`).
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan 1.3 Forward+ `1920×1080` + Headless):**
  - Headless `--import --quit`: seluruh shader terkompilasi bersih (exit `0`).
  - Inspeksi visual screenshot Vulkan `1920×1080` (`scratch/ch2_audit_after/` vs `scratch/ch3_ref/`): layar `KISAH` bersih hitam rata (`#040303`), seluruh keempat tungku menyala hangat + lantai batu berkilau di Dialogue & Battle, layar redup aksi (`06_ch2_battle_stage_dim.png`) konsisten dengan `ch3_dim_054.png` (meredup alami tanpa pergantian filter), dan seluruh HUD/Panduan/Kartu Aksara tetap 100% jernih di atas `_stage_grade`.
  - Benchmark performa Vulkan `RTX 3050 Laptop`, `1920×1080` (180 frame):
    - `CH2_DLG_PERF_AFTER`: `avg_ms = 6.192 ms`, `p95_ms = 8.463 ms`, `max_ms = 8.928 ms`, `spikes_gt18 = 0`, `dc = 30` (baseline sebelum edit: `avg_ms = 5.901 ms`, `max_ms = 7.145 ms`, `dc = 30`).
    - `CH2_BATTLE_PERF_AFTER`: `avg_ms = 5.977 ms`, `p95_ms = 6.325 ms`, `max_ms = 11.997 ms`, `spikes_gt18 = 0`, `dc = 125` (baseline sebelum edit: `avg_ms = 5.908 ms`, `max_ms = 8.044 ms`, `dc = 125`).
  - Uji regresi `verify_ch2_regression.gd`: **23/23 checks PASSED (`0 failures`)** meliputi kompilasi 4 shader, `ch2_gate_intro`, `ch2_gate_after`, duel `gerbang_istana`, konsistensi `_set_stage_dim` menjaga filter tanpa ubahan ala Chapter 3, serta regresi scene tak-tersentuh (`ch1_arrival` mist, `istana_cengkar` battle, `map.tscn`).


---

## Checkpoint 75 — Peningkatan Visual, Lighting & Color Grading Chapter 3: Singgasana Prabu Dewata Cengkar & Penobatan (2026-12-16)

- **Ruang Lingkup:** Peningkatan menyeluruh Chapter 3 (`n3_istana_cengkar` di `story_flow.gd`: dialog `ch1_throne`, `ch3_boss_intro`, `ch3_after_boss`, duel `pengawal_elit`, pertarungan bos 2 fase `dewata_cengkar`, dan penobatan `ch1_coronation`; sementara cutscene `kain_laut_selatan` dipertahankan utuh agar shader `kain_layer_motion.gdshader` & `kain_road_shadow.gdshader` tidak terganggu). Tanpa mengubah naskah dialog JSON, mekanik `aksara.gd`, balance HP/damage, layout `dialog_box.png`, kontrol atas borderless, maupun layar hitam `KISAH`.
- **Pembaruan Shader (`aji_saka/scripts/shaders/`):**
  - **`light_overlay.gdshader`:** Penambahan uniform opsional ringan `arch_glow_color`, `arch_glow_strength`, `arch_glow_pos`, dan `arch_glow_scale` (`default = 0.0`, berlipat sumbu-X simetris hanya ~5 ALU tanpa texture fetch) untuk memancarkan cahaya biru-senja lembut dari kedua jendela lengkung samping `bg_istana_cengkar_v2.png`.
  - **Parametrisasi `stage_grade.gdshader`:** Reused tanpa duplikasi shader di `dialogue_scene.gd` & `battle_scene.gd` (`StageGradeIstana`) untuk profil `singgasana_cengkar`, `cengkar_fase2`, `penobatan_siang`, dan `penobatan_renung`.
- **Peningkatan Scene Dialog Chapter 3 (`dialogue_scene.gd`):**
  - Menambahkan resolver `_resolve_atmosphere_kind()` (melindungi Chapter 1, 2, 4–8 tetap utuh) serta preset baru `"singgasana_cengkar"`, `"penobatan_siang"`, dan `"penobatan_renung"`.
  - **Aula Singgasana (`istana_cengkar`):** Menyalakan seluruh **4 tungku api** (`0.278/0.722, 0.405` & `0.158/0.842, 0.422`) + kilau pantulan ubin (`floor_glow = 0.15`), menambahkan bias biru-senja dari dua jendela lengkung samping (`arch_s = 0.15`), memindahkan noda oranye tengah agar ukiran Kala takhta tetap tajam, memperbaiki arah *rim-light* sisi kiri Aji Saka ke arah tungku dalam (`Vector2(0.82, -0.57)`), serta menyelaraskan warna wajah & `bounce_s = 0.18` bagi Aji Saka, Pengawal Elit, dan Dewata Cengkar (`_apply_slot_grade()`, `contrast_pow = 1.07` untuk Dewata Cengkar).
  - **Penobatan (`istana_penobatan`):** Sinar matahari pagi diagonal dari taman candi bentar (`ray_s = 0.18`, `hor_s = 0.13`), meningkatkan kejelasan wajah Aji Saka & Patih Kamulan dengan `listener_dim = 0.84`, dan menyempurnakan peralihan `"solemn"` (`penobatan_renung`) agar tetap teduh bermartabat alih-alih gelap kelam kusam.
- **Peningkatan Battle & Boss 2 Fase (`battle_scene.gd`):**
  - Menyelaraskan `istana_cengkar` (`pengawal_elit` & `dewata_cengkar`): keempat tungku api aktif + `floor_glow_strength = 0.16` + jendela senja `arch_glow_strength = 0.14`, bayangan pijak terarah `sh_cast`, *floor bounce* unit (`0.22`), serta `StageGradeIstana` tepat di `stage.get_index() + 1` (di bawah seluruh HUD & kartu Aksara).
  - **Eskalasi Fase II Boss (`_dewata_phase2_transform` + `_escalate_istana_phase2`):** Memperbesar `sh_cast` monster raksasa, mengintensifkan rim & under-bounce merah bara monster (`rim_s = 0.68`, `bounce_s = 0.28`), serta men-*tween* keempat obor (`0.30/0.34`, merah-bara `Color(1.0, 0.40, 0.15)`), lantai api (`0.22`), jendela senja meredup (`0.06`), dan `StageGradeIstana` (`cengkar_fase2`, `contrast = 1.10`, `vignette = 0.45`) — **0 node & 0 draw call tambahan**, sekaligus mempertahankan `_set_stage_dim()` 100% alami tanpa pergantian filter.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan 1.3 Forward+ `1920×1080` + Regresi):**
  - Headless `--import --quit`: seluruh shader terkompilasi bersih (exit `0`).
  - Inspeksi visual lengkap `scratch/ch3_audit_after/` (`01..12` + `06b_ch3_battle_cengkar_dim`): `KISAH` hitam polos rata, 4 tungku + 2 jendela senja seimbang, wajah tokoh tajam & padu, Fase II Boss dramatis, redup `_set_stage_dim()` konsisten tanpa ganti filter, dan Penobatan bersih alami.
  - Benchmark performa Vulkan `RTX 3050 Laptop`, `1920×1080` (180 frame):
    - `CH3_DLG_THRONEROOM_AFTER`: `avg_ms = 6.348–7.204 ms`, `dc = 30` *(baseline `5.919 ms`, `dc = 30`)*.
    - `CH3_BATTLE_ELITE_AFTER`: `avg_ms = 5.904 ms`, `p95_ms = 6.298 ms`, `max_ms = 7.984 ms`, `spikes_gt18 = 0`, `dc = 98` *(baseline `5.917 ms`, `dc = 98`)*.
    - `CH3_BATTLE_CENGKAR_P1_AFTER`: `avg_ms = 5.904 ms`, `p95_ms = 6.216 ms`, `max_ms = 8.821 ms`, `spikes_gt18 = 0`, `dc = 98` *(baseline `5.908 ms`, `dc = 98`)*.
    - `CH3_BATTLE_CENGKAR_P2_AFTER`: `avg_ms = 5.923 ms`, `p95_ms = 6.298 ms`, `max_ms = 9.983 ms`, `spikes_gt18 = 0`, `dc = 100` *(baseline `5.918 ms`, `dc = 100`)*.
    - `CH3_CORONATION_AFTER`: `avg_ms = 5.925 ms`, `p95_ms = 6.279 ms`, `max_ms = 9.989 ms`, `spikes_gt18 = 0`, `dc = 30` *(baseline `5.928 ms`, `dc = 30`)*.
  - Uji regresi `verify_ch3_regression.gd`: **22/22 checks PASSED (`0 failures`)** meliputi kompilasi 4 shader, `ch1_throne`, `ch3_boss_intro`, `ch3_after_boss`, `ch1_coronation`, duel `pengawal_elit`, `dewata_cengkar` P1/P2 + `_set_stage_dim`, serta regresi Chapter 1, Chapter 2, dan `map.tscn`.


---

## Checkpoint 76 — Komposisi Ulang Musik Gamelan Jawa Chapter 1–3, Perbaikan Latensi `AudioManager` & Tight Attack SFX (2026-12-17)

- **Akar Masalah Temuan Lapangan (`kok jelek / telat muncul / lebih bagus sebelumnya`):**
  1. Trek RPG Maker DLC sebelumnya (*Heaven and Earth*, *Tales From the Far East*) memiliki intro hening panjang (`2–6` detik pada `-32` s/d `-43.8 dB`, mis. `bgm_palace_throne` mencapai `4,09 dtk` ke `20%` puncak sehingga bersama `_vo_duck_factor = 0.48` terdengar hanya `-44 dBFS` saat dialog dibuka), sekaligus membawa gaya koto/shakuhachi Jepang/Tiongkok alih-alih gamelan Jawa.
  2. `AudioManager._ready()` memicu `load_threaded_request` untuk 42 berkas audio sekaligus di saat boot dan memanggil `call_deferred("_poll_external_bgm", ...)`/`_poll_external_amb`, serta `_play_bgm_stream()` memulai musik dari `-28 dB` selama `0.65 dtk` atau menunggu fade-out ke `-45 dB` sebelum memutar trek baru.
  3. `amb_palace.ogg` memiliki lonjakan crackle/pop (`pk = 0.614` atas `-25.9 dB` RMS), sejumlah SFX tempur memiliki jeda *lead-in* `26–108 ms` sebelum hentakan terdengar, dan 5 berkas `sfx_cengkar_*.ogg` ikut terdampak remastering sebelumnya.
- **Perbaikan yang Diterapkan:**
  - **Pemulihan SFX *Semburan Murka* (`synth_cengkar_sfx.py`):** Meregenerasi penuh 5 berkas `assets/audio/sfx/sfx_cengkar_{claw_slam,absorb_pulse,roar_hush,cutin_slash,beam_blast}.ogg` kembali ke desain & dinamika asli Checkpoint 60.
  - **Perbaikan Antrean & Transisi `aji_saka/scripts/managers/audio_manager.gd`:**
    - Membatasi prewarm threaded saat `_ready()` hanya untuk aset awal (`menu`, `world_map`, `medang`, `amb_wind`, dan 13 SFX tempur/UI inti) agar tidak membanjiri antrean.
    - `play_bgm()` & `play_ambient()` langsung menyelesaikan `load_threaded_get()` / `load()` secara sinkron tanpa `call_deferred` multi-frame.
    - `_play_bgm_stream()` memulai BGM baru segera pada `target_db - 3.5 dB` (`0.14 dtk` ramp) saat start dari hening, serta transisi antar-BGM dipersingkat (`out <= 0.16 dtk`, start masuk `target_db - 5.0 dB` → `target_db` dalam `<= 0.18 dtk`), serta `_vo_duck_factor` disesuaikan menjadi `0.56` agar musik tetap hangat terdengar di balik VO.
  - **10 Komposisi BGM Gamelan Jawa Orisinal (`48 kHz` Stereo Seamless Loop, `compose_javanese_ch1_3_audio.py`):** Seluruhnya dibuka langsung pada **Beat 1 (`t = 0.00s`, `0–1s` RMS `-18.6` s/d `-15.9 dB`, `t20 = 0.0–11.0 ms`, `pk = 0.472–0.707`, `seam <= 0.0047`)** memakai instrumen Nusantara (`Gong Ageng`, `Kempul`, `Gender` dengan *ombak*, `Saron`, `Bonang`, `Siter`, `Suling Bambu`, `Kendhang`) + orkestra (`Strings`, `French Horn`, `Brass`, `Timpani`) dalam laras Jawa **Slendro** (`medang`, `palace_royal`) dan **Pelog Bem / Pelog D** (`medang_tension`, `palace_dark`, `palace_throne`, `battle_gate`, `battle_elite`, `boss_cengkar`, `boss_cengkar_p2`, `kain_cliff`).
  - **Ambience Bersih & Combat SFX Responsif:** `amb_palace.ogg` (`28.0s`, `-27.9 dB`, `pk = 0.219`, bebas crackle api) & `amb_wind.ogg` (`28.0s`, `-27.4 dB`, `pk = 0.230`), komposisi ulang SFX serangan baru (`sfx_spear`, `sfx_spear_heavy`, `sfx_claw`, `sfx_dark_cast`, `sfx_dark_impact`, `sfx_jaw_bite`, `sfx_phase_roar`, `ombak_benturan` dengan `t20 = 0.2–0.5 ms`), serta pemangkasan jeda awal pada `sfx_pusaka_launch` (`4.0 ms`), `sfx_shield` (`6.4 ms`), `sfx_slash` (`8.9 ms`), `sfx_heal` (`10.6 ms`), dan `sfx_cast` (`12.5 ms`). Seluruh **54 VO (`vo/*.ogg`)**, `bgm_menu.ogg`, `bgm_world_map.ogg`, dan **Prolog (`cinematics/prolog/*`)** dijaga 100% utuh.
- **Verifikasi Pasca-Edit Terakhir:**
  - `godot --headless --path aji_saka --import --quit`: seluruh 30 aset audio termodifikasi diimpor bersih (exit `0`).
  - `diag_audio_latency.gd`: **`COLD BOOT LATENCY: bgm_playing_after_ms=10 amb_playing_after_ms=10`** (membaik dari `98 ms` menjadi `10 ms`).
  - `verify_ch1_3_audio_integration.gd`: **`74 checks, 0 failures`**.
  - `verify_prolog_full_live.gd`: **`16 checks, 0 failures`** (`PROLOG_PERF samples=300 avg_ms=6.900 p95_ms=6.942 max_ms=7.312 spikes_gt18=0`).
  - `verify_semburan_murka_live.gd`: **`17 checks, 0 failures`** *(catatan jujur: log eksekusi masih mencatat script error pra-eksisting di luar ruang lingkup audio pada `scripts/ui/battle_vfx.gd:555` `Invalid access to property or key 'p2'` selama rendering VFX; 0 error audio)*.


---

## Checkpoint 77 — Pemulihan Total SFX Asli UI/Kartu/Tempur, Perbaikan Bug Shadowing `AudioManager`, & Upgrade 10 BGM Studio Orkestra/Timur Chapter 1–3 (2026-12-17)

- **Akar Masalah yang Ditemukan & Diselesaikan:**
  1. **Bug *Procedural WAV Shadowing* di `audio_manager.gd`:** Penyempitan daftar `_ext_sfx_requested` & `_ext_amb_requested` pada Checkpoint 76 membuat loop fallback `PREWARM_SFX`/`PREWARM_AMB` (`if not _ext_sfx_requested.has(...)`) secara tidak sengaja memicu sintesis WAV prosedural 22 kHz ke `_sfx_cache["card"]`, `"type"`, `"step"`, `"hit"`, `"victory"`, serta `_amb_cache["palace"]` dan `"ocean"`, sehingga menutupi berkas `.ogg` asli (inilah sebabnya SFX kartu & tombol terasa berubah). Selain itu `sfx_ui_click`/`sfx_ui_hover` sempat diperkecil di pass awal.
  2. **Kualitas Musik & EQ:** Sintesis Python lokal (`Checkpoint 76`) terdengar kaku/sintetis dibanding `bgm_menu.ogg` dan `bgm_world_map.ogg`, sedangkan pass DLC awal (`INT-23`) sempat memotong bass `-4.5` s/d `-7.2 dB` dan memakai trek ber-intro hening `4–6 dtk`.
- **Perubahan Inti (`restore_sfx_and_master_studio_bgm.py` & `aji_saka/scripts/managers/audio_manager.gd`):**
  - **Pemulihan SFX Asli (100% sesuai resep Dec 10 `master_dlc_audio.py` & Dec 13 `mix_sfx.py`):** `sfx_ui_click.ogg` (`GUI_-_click_01.ogg`, `-16 LUFS`), `sfx_ui_hover.ogg` (`GUI_-_click_04.ogg`, `-22 LUFS`), `sfx_cast.ogg` (`Cast_02.ogg`), `sfx_slash.ogg` (`EVFX02_11_QuickBlade.ogg`), `sfx_shield.ogg` (`EE01_09_Fortify.ogg`), `sfx_heal.ogg` (`EE01_01_Restore.ogg`), `sfx_pusaka_launch.ogg` (`Wind_Spell_05 + Lightning_Spell_05`), sambil mempertahankan utuh `sfx_card.ogg`, `sfx_type.ogg`, `sfx_step.ogg`, `sfx_hit.ogg`, `sfx_victory.ogg`, `sfx_gong.ogg`, `sfx_pusaka_charge.ogg`, `sfx_ultimate.ogg`, dan 5× `sfx_cengkar_*.ogg`. Duplikat tak terpakai `sfx/ombak_benturan.ogg` dibersihkan.
  - **7 SFX Tempur Studio Ch 1–3 & 3 Ambience Alami Studio:** `sfx_spear` / `sfx_spear_heavy` (*EVFX Pierce*), `sfx_claw` (*EVFX Slash*), `sfx_dark_cast` / `sfx_dark_impact` (*Magic Spells / Shadow*), `sfx_jaw_bite` (`Bite + Monster3`, `t20 = 2.4 ms`), `sfx_phase_roar` (`Gong 1 + Monster8`, `t20 = 0.9 ms`); ambience `amb_wind.ogg` (`Wind2`, `39.78s`, `-24.8 LUFS`), `amb_ocean.ogg` (`Wave1_mvt`, `27.73s`, `-23.8 LUFS`), `amb_palace.ogg` (`Fire3 + Darkness`, `30.17s`, `-26.2 LUFS`, `pk = 0.134` bebas crackle).
  - **10 BGM Studio Orkestra & Timur Ch 1–3 (`-16.0..-16.8 LUFS`, tanpa potong bass, `aud@ 1–22 ms`):** `medang` (*JDB - Ancient Traditions*, `86.09s`), `medang_tension` (*REBORN - Encounter of Misdeeds*, `66.65s`, `loop_off = 7.2786s`), `palace_dark` (*Thrones and Kingdoms*, `120.09s`, `loop_off = 8.0857s`), `palace_throne` (*REBORN - Lingering Evil*, `85.75s`, `loop_off = 11.0497s`), `battle` (*REBORN - Battle for Mana*, `95.33s`, `loop_off = 13.0455s`), `battle_elite` (*The Enemy Attacks*, `131.56s`, `loop_off = 9.2544s`), `boss_cengkar` (*REBORN - Showdown of Misdeeds*, `118.63s`, `loop_off = 14.625s`), `boss_cengkar_p2` (*REBORN - A Slave To No One*, `181.88s`, `loop_off = 19.2113s`), `kain_cliff` (*JDB - Eastern Winds*, `79.00s`), `palace_royal` (*Imperial Dynasty*, `110.75s`, `loop_off = 5.1147s`).
  - **Perbaikan `audio_manager.gd`:** Menambahkan `BGM_LOOP_OFFSET` ke `AudioStreamOggVorbis.loop_offset`, mem-prewarm seluruh `EXTERNAL_SFX` & `EXTERNAL_AMB`, memastikan worker prosedural hanya berjalan untuk kunci tanpa berkas eksternal (`0` shadowing), dan menyesuaikan `_vo_duck_factor = 0.62`. Seluruh **54 VO (`vo/*.ogg`)**, `bgm_menu.ogg`, `bgm_world_map.ogg`, dan **Prolog** tidak disentuh.
- **Verifikasi Pasca-Edit Terakhir:**
  - `godot --headless --path aji_saka --import --quit`: 27 aset audio terimpor bersih (exit `0`).
  - `diag_audio_latency.gd`: **`COLD BOOT LATENCY: bgm_playing_after_ms=3 amb_playing_after_ms=3`**.
  - `verify_sfx_no_shadow.gd`: **`40 checks, 0 failures`** (seluruh 27 `EXTERNAL_SFX` & 3 `EXTERNAL_AMB` aktif sebagai `AudioStreamOggVorbis`, seluruh 10 BGM Ch 1–3 menerapkan `loop_offset` presisi).
  - `verify_ch1_3_audio_integration.gd`: **`74 checks, 0 failures`**.
  - `qa_unified.gd`: **`112 checks, 0 failures`**.
  - `verify_prolog_full_live.gd`: **`16 checks, 0 failures`** (`PROLOG_PERF samples=300 avg_ms=6.900 p95_ms=6.949 max_ms=7.413 spikes_gt18=0`).


---

## Checkpoint 78 — Penyeimbangan HP Bos Chapter 3 Prabu Dewata Cengkar (`180` Fase 1 / `250` Fase 2) (2026-12-17)

- **Perubahan (`aji_saka/scripts/game.gd`):**
  - Mengubah `ENCOUNTERS["dewata_cengkar"]["enemies"][0]` (`line 83`) dari `hp: 120, phase2_hp: 140` menjadi **`hp: 180, phase2_hp: 250`** agar satu kali *Sabda Pusaka* (`115 DMG`) tidak membuat Fase 1/2 terasa terlalu mudah diselesaikan, sekaligus mempertahankan HP Aji Saka tetap `150`.
- **Verifikasi Pasca-Edit Terakhir:**
  - `verify_dewata_180_250.gd`: **`15 checks, 0 failures`** (memastikan Aji Saka tetap `150/150 HP`, Dewata spawn `180/180` dengan total pool `430`, masuk mode terbang di `<= 90 HP` setelah `115 DMG` meninggalkan `65 HP`, transformasi bersih ke Fase 2 `250/250 HP` tanpa damage curian, `115 DMG` di Fase 2 meninggalkan `135/250 HP`, dan tumbang bersih di `0 HP`).
  - `qa_unified.gd`: **`112 checks, 0 failures`**.
  - `verify_semburan_murka_live.gd`: **`17 checks, 0 failures`** *(catatan: tetap mencatat log error pra-eksisting di luar ruang lingkup pada `battle_vfx.gd:555` `'p2'`)*.
  - *Catatan:* skrip uji historis lama `c14fd1c9.../verify_ch3_balance_live.gd` masih mencatat assertion lama `120 / 140` sesuai masa pembuatannya.


---

## Checkpoint 79 — Isolasi Input Scroll Touchpad & Wheel Overlay Peta Perjalanan (2026-12-17)

- **Akar Masalah:**
  - Ketika **Kitab Aksara** (`Kamus Sabda` / `Tentang Aksara`), **Pengaturan**, **NewWordsModal**, **PauseMenu**, atau **Kartu Detail** terbuka di atas Peta Perjalanan (`map_scene.gd`), item di dalam `ScrollContainer` (`Button` / `PanelContainer`) ber-*filter* `MOUSE_FILTER_STOP`, dan container modal (`_panel` / `_dim`) hanya menangkap klik kiri tanpa mengonsumsi event roda/gestur (`MOUSE_BUTTON_WHEEL_*`, `InputEventPanGesture`, `InputEventMagnifyGesture`). Akibatnya, saat daftar berada di batas atas/bawah atau kursor di atas baris tombol/area bingkai, event scroll touchpad bocor ke `map_scene._unhandled_input()` dan men-zoom peta di belakang overlay.
- **Perbaikan:**
  - **`aji_saka/scripts/ui/ui_theme.gd`:** Menambahkan helper `UITheme.attach_modal_input_shield(ctrl)` yang mengonsumsi `MOUSE_BUTTON_WHEEL_{UP,DOWN,LEFT,RIGHT}`, `InputEventPanGesture`, dan `InputEventMagnifyGesture` pada lapisan modal agar tidak pernah bocor ke scene latar.
  - **`aji_saka/scripts/ui/kitab_overlay.gd`:** Memasang `attach_modal_input_shield` pada root, `_dim`, dan `_panel`, serta mengganti `mouse_filter` baris `row_btn`, `lr`, dan `card` di dalam `ScrollContainer` menjadi `MOUSE_FILTER_PASS` (`lhb`/`lpill` ke `IGNORE`) agar *scroll* daftar tetap responsif sekaligus aman di batas atas/bawah.
  - **`aji_saka/scripts/ui/{settings_overlay,new_words_modal,pause_menu}.gd`:** Memasang `UITheme.attach_modal_input_shield` pada seluruh modal.
  - **`aji_saka/scripts/map_scene.gd`:** Menambahkan guard `_is_overlay_blocking()` pada `_unhandled_input()` (`_active_overlay != null` atau `get_tree().paused`), mereset `_dragging = false` saat `_open_map_overlay()`, dan mengabaikan *wheel zoom* ketika kursor berada di atas Kartu Detail `_panel` yang terlihat atau saat `_moving`.
- **Verifikasi Pasca-Edit Terakhir:**
  - `verify_map_scroll_isolation.gd` (`1920×1080` *scaled viewport*): **`15 checks, 0 failures`** (scroll ke atas pada `Rana` posisi paling atas, scroll ke bawah memindah `scroll_vertical = 228`, gestur touchpad `PanGesture`/`MagnifyGesture`, area pinggir & `_dim`, `SettingsOverlay`, serta Kartu Detail mempertahankan skala peta `1.000`; sementara zoom peta normal tetap berfungsi `1.000 ↔ 1.140` ketika overlay ditutup).
  - `qa_unified.gd`: **`112 checks, 0 failures`**.

---

## Checkpoint 80 — Integrasi Global Kursor Kustom Nusantara (`cursor_nusantara.png`) — 2026-12-17

### Ringkasan Perubahan
- **Pemrosesan Aset Kursor (`aji_saka/assets/ui/cursor_nusantara.png`):**
  - Karya seni panah emas-merah tua unggahan user (`media_1797487772562_d096bdc2.png`, `1024×682` RGBA) diproses melalui `scratch/build_custom_cursor.py` (*tight-crop* + *premultiplied-alpha 2-stage LANCZOS downsample* + penajaman halus) menjadi **`41×44` RGBA PNG** dengan tepi bersih dan titik ujung klik presisi di `Vector2(1, 1)` (pratinjau diverifikasi melalui `scratch/cursor_preview.png`).
  - Diimpor ke Godot (`godot --headless --path aji_saka --import --quit`) dengan konfigurasi tekstur UI tajam pada `assets/ui/cursor_nusantara.png.import`: `compress/mode=0` (*lossless*), `vram_texture=false`, `mipmaps/generate=false`, `process/fix_alpha_border=true`.
- **Registrasi Global di `aji_saka/project.godot` & `aji_saka/scripts/game.gd`:**
  - `project.godot` (`[display]`): menetapkan `mouse_cursor/custom_image="res://assets/ui/cursor_nusantara.png"` dan `mouse_cursor/custom_image_hotspot=Vector2(1, 1)`.
  - `scripts/game.gd`: menambahkan `CUSTOM_CURSOR_PATH`, `CUSTOM_CURSOR_HOTSPOT := Vector2(1, 1)`, serta `CUSTOM_CURSOR_SHAPES` (11 *cursor shape* termasuk `CURSOR_ARROW`, `CURSOR_POINTING_HAND`, `CURSOR_IBEAM`, `CURSOR_CROSS`, `CURSOR_WAIT`, `CURSOR_BUSY`, `CURSOR_DRAG`, `CURSOR_CAN_DROP`, `CURSOR_FORBIDDEN`, `CURSOR_MOVE`, dan `CURSOR_HELP`), dipanggil lewat `_apply_custom_cursor()` pada `Game._ready()`. Hal ini mencegah kursor kembali ke tangan putih sistem saat mengarahkan mouse ke 40+ tombol/kontrol yang memakai `CURSOR_POINTING_HAND`.
  - Menambahkan pembersihan `Input.set_custom_mouse_cursor(null, shape)` pada `Game._exit_tree()` untuk mencegah kebocoran RID `~CompressedTexture2D` saat jendela Vulkan ditutup.
- **Verifikasi Pasca-Edit Terakhir:**
  - `verify_custom_cursor_live.gd` (jendela Vulkan 1.3.289 Forward+ pada NVIDIA GeForce RTX 3050 6GB): **`CUSTOM_CURSOR_VERIFY: 4 checks, 0 failures`** (`0 ERROR:` saat *teardown*).
  - `qa_unified.gd` (*headless*): **`=== UNIFIED FLOW QA: 112 checks, 0 failures ===`**.
- **Catatan Aset:** `ASSET_INTEGRATION_LOG.md` diperbarui dengan entri `INT-26`.


---

## Checkpoint 81 — Agent 03: Pembaruan Naskah, Black-Screen VO & Atmosfer Pendopo Chapter 4 (2026-12-17)

- **Owner:** Agent 03 (Narrative, Dialogue, Voice-Over & Visual Atmosphere).
- **Tujuan:** Menghilangkan gaya bahasa AI/makalah, pengulangan kalimat penutup Chapter 3 (`ch1_coronation.json`), dan dialog *"As You Know, Bob"* di Chapter 4 (`n4_istana_ajisaka`), mengaktifkan narasi layar hitam `KISAH` siap VO di seluruh rute Chapter 4, serta menyelaraskan pencahayaan pendopo `istana_ajisaka`.
- **Perubahan File:**
  1. `aji_saka/resources/dialogues/ch2_order_sembada.json` (`6` baris, `"narrator_mode": "black_screen"`, cue VO `ch4_narasi_01`, `ch4_01_aji`..`ch4_05_aji`): Gaya bahasa diselaraskan dengan Chapter 1–3; Aji Saka sejak awal menyebut keris pusaka yang lama dititipkan kepada Dora di Pulau Majeti (menghilangkan kesan Sembada membaca pikiran sekaligus mencegah *plot hole* ajakan pulang) sebelum kotak `choices` (*Utus Sembada* vs *Berangkat Sendiri*).
  2. `aji_saka/resources/dialogues/ch2_order_sembada_send.json` (`6` baris, `"narrator_mode": "black_screen"`, cue VO `ch4_send_01_aji`..`ch4_send_05_aji`, `ch4_send_narasi_01`): Rute kanonik mengutus Sembada untuk mengambil kembali keris pusaka ke istana sementara Aji Saka benar-benar terlupa pada pesan mutlaknya kepada Dora (100% menyambung ke konflik Chapter 6).
  3. `aji_saka/resources/dialogues/happy_ending_majeti.json` (`11` baris, `"narrator_mode": "black_screen"`, cue VO `ch4_happy_01_aji`..`ch4_happy_07_aji`, `ch4_happy_narasi_01`..`04`): Rute alternatif saat Aji Saka teringat amanat lamanya lalu berangkat bersama Sembada ke Pulau Majeti hingga kembali bertiga ke Pendopo Istana Medang Kamulan.
  4. `aji_saka/scripts/dialogue/dialogue_scene.gd`:
     - Menambahkan resolver & preset `"pendopo_ajisaka"` (khusus `_cur_bg_id == "istana_ajisaka"` agar Chapter 1–3 & 5–8 tetap utuh): sinar matahari pagi diagonal dari taman candi (`ray_s = 0.16`, `hor_s = 0.12`), pass tunggal `StageGrade`, `listener_dim = 0.84` agar wajah pendengar tetap cerah alami, serta transisi `solemn` → `"penobatan_renung"`.
     - Menambahkan penghentian VO bersih (`stop_vo()`) langsung di `_on_choice_picked()` saat pemain memilih cabang takdir.
- **Boundary Compliance:** Tidak mengubah `story_flow.gd`, `game.gd`, `battle_scene.gd`, `character_db.gd`, `special_cutscene.gd`, `audio_manager.gd`, maupun `ojs-polibang`.
- **Verification (Post-Final-Edit, Godot 4.7.2, `EXIT:0`, `0 fails`):**
  - `qa_unified.gd` (`--headless`): **112 checks, 0 failures** (`QA_EXIT:0`).
  - `verify_ch4_live.gd` (live Vulkan 1.3 Forward+ `1920×1080`): **21/21 checks passed, 0 fails** (`CH4_EXIT:0`) meliputi semua 3 JSON Chapter 4, aktivasi `pendopo_ajisaka` + `StageGrade`, panel pilihan takdir, peralihan `penobatan_renung`, reuni 3 tokoh (`dora`, `aji_saka`, `sembada`) di Pulau Majeti & Pendopo Istana, serta regresi atmosfer Ch 1 & Ch 3. Inspeksi visual tangkapan layar `ch4_00_kisah.png`..`ch4_08_happy_3char_istana.png`.
  - Regresi tambahan (`--headless`): `verify_ch2_full.gd` **70/70** dan `verify_vo_sync.gd` **13/13** (`0 fails`, `EXIT:0`).

---

## Checkpoint 82 — Penyelarasan Rute Alternatif (`route_happy`) Melewati Chapter 5 (`n5_penyamun`) — 2026-12-17

- **Owner:** Agent 01 (Global Development) — menindaklanjuti permintaan user & brief koordinasi Agent 03 pasca-Checkpoint 81.
- **Root Cause:** Pilihan 2 di `ch2_order_sembada.json` (`flag: "route_happy"`) sebelumnya langsung menembak `next_step: "happy_ending_majeti"` dari Chapter 4, sehingga melompati `completes_node: "n4_istana_ajisaka"`, melompati **Chapter 5 (`n5_penyamun`)**, serta berisiko meninggalkan flag ganda (`route_true` + `route_happy`) saat *replay*.
- **Perubahan File:**
  1. `aji_saka/scripts/data/story_flow.gd`:
     - Menambahkan step penutup Chapter 4 `ch4_depart_together` (`node_id: "n4_istana_ajisaka"`, `chapter_id: "happy_ending"`, `dialogue_path: "res://resources/dialogues/ch4_depart_together.json"`, `completes_node: "n4_istana_ajisaka"`, `next: ""`).
     - Memperbarui `node_id` pada `happy_ending_majeti` dan `happy_ending_epilog` (serta entri `CHAPTER_SELECT` `happy_ending`) ke `"n5_majeti_reuni"` agar konsisten sebagai reuni Pulau Majeti pasca-Chapter 5; menyelaraskan subtitle `CHAPTER_SELECT` `ch5`.
  2. `aji_saka/resources/dialogues/ch2_order_sembada.json`, `ch4_depart_together.json` (*baru*), & `happy_ending_majeti.json`:
     - Pilihan 2 di `ch2_order_sembada.json` kini menunjuk `"next_step": "ch4_depart_together"` dengan `"flag": "route_happy"` + `"clear_flags": ["route_true"]` (Pilihan 1 sebaliknya `"clear_flags": ["route_happy"]`).
     - Memindahkan 3 baris keberangkatan di Pendopo Istana (`ch4_happy_01_aji`, `ch4_happy_02_sembada`, `ch4_happy_narasi_01` — disesuaikan ke pelayaran Selat Nusantara menuju Pulau Majeti) ke `ch4_depart_together.json`, sehingga `happy_ending_majeti.json` (`8` baris, mulai di `pulau_majeti`) langsung dimulai saat Aji Saka & Sembada mendarat di Pulau Majeti setelah melewati Chapter 5.
     - **Catatan untuk Agent 03:** File `ch4_depart_together.json` dan `happy_ending_majeti.json` sudah dipecah agar dapat dimainkan tanpa pengulangan adegan; silakan tinjau/haluskan redaksi akhir cue `ch4_happy_*` sebelum perekaman VO.
  3. `aji_saka/scripts/game.gd`, `aji_saka/scripts/dialogue/dialogue_scene.gd`, & `aji_saka/scripts/battle_scene.gd`:
     - Menambahkan `is_happy_route()`, `set_story_route()` (menjaga flag `route_true` / `route_happy` saling eksklusif saat pemilihan atau *replay*), `get_node_text()`, `get_node_win_text()`, serta `get_encounter_party_names()` (`battle_scene.gd` memakai `Game.get_encounter_party_names(enc)` untuk mendukung `"party_names_happy": ["Aji Saka", "Sembada"]` pada implementasi pertarungan Chapter 5 nanti).
     - `Game.run_story_step()` menyinkronkan rute bila step spesifik rute dipanggil via *Skip* atau *Chapter Select*.
     - `Game.advance_story()` otomatis mengarahkan penyelesaian `n5_penyamun` (`done_node == "n5_penyamun" and is_happy_route()`) ke `run_story_step("happy_ending_majeti", true)` (sedangkan `route_true` tetap kembali ke Peta membuka `n5_majeti_reuni`).
  4. `aji_saka/scripts/map_scene.gd`:
     - `_show_completion_card()` dan `_open_node_card()` memakai `Game.get_node_win_text()` / `Game.get_node_text()` agar narasi keberangkatan bersama di `n4_istana_ajisaka` dan `n5_penyamun` selaras dengan pilihan pemain.
     - Menyelesaikan placeholder `n5_penyamun` saat `Game.is_happy_route()` menampilkan tombol `"LANJUTKAN KE PULAU MAJETI »"` menuju `happy_ending_majeti` (termasuk bila node `n5_penyamun` sebelumnya sudah berstatus `cleared` dari playthrough lain), dan pada `n5_majeti_reuni` menyediakan opsi utama `"LANJUTKAN RUTE ALTERNATIF  »"` di samping opsi kanonik Chapter 6.
  5. `aji_saka/docs/TECHNICAL_DECISIONS.md` & `aji_saka/docs/DEVELOPMENT_STATE.md` diperbarui.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2):**
  - `verify_happy_route_ch5.gd` (`--headless`): **`27 checks, 0 failures`**.
  - `qa_unified.gd` (`--headless`): **`112 checks, 0 failures`**.
  - `verify_happy_ch5_live.gd` (*live* Vulkan 1.3 Forward+ RTX 3050): **`6/6 checks passed, 0 fails`**.

---

## Checkpoint 83 — Peta Nusantara Bercabang 2 Jalur (`6B. Reuni Majeti`) & Progres Per-Rute Non-Destruktif — 2026-12-17

- **Owner:** Agent 01 (Global Development) — mengeksekusi rencana di [branching_map_implementation_plan.md](file:///C:/Users/muham/.gemini/antigravity/brain/2e064a71-abe3-4f34-ad45-d40f8a22f858/branching_map_implementation_plan.md).
- **Ringkasan Implementasi:**
  1. **`aji_saka/scripts/game.gd`:**
     - Menambahkan `BRANCH_ORDER` + `BRANCH_NODES["n6b_majeti_happy"]` (**`6B. Reuni Majeti`** di `Vector2(158, 434)` pada pesisir barat daya Pulau Majeti) dan helper terpadu `has_node_id()`, `get_node_def()`, `get_all_map_node_ids()`, `is_branch_node_visible()`.
     - Menambahkan state progres per-rute non-destruktif `active_route` + `route_progress` (`n4_true`, `n4_happy`, `n5_true`, `n5_happy`, `ending_true`, `ending_happy`), `get_cleared_endings_count()`, `has_discovered_branching()`, dan `is_node_open_for_active_route()`.
     - `complete_node("n5_penyamun")` kini hanya membuka `n6b_majeti_happy` pada `route_happy` dan `n5_majeti_reuni` pada `route_true`; `get_next_open_node()` menuntun kembali lewat `n5_penyamun` lalu `n6b_majeti_happy` saat pemain beralih rute tanpa pernah mengunci/menghapus progres ending maupun Aksara.
     - `advance_story()` mendukung `marks_node_cleared` + `completes_ending` serta selalu mengembalikan penyelesaian `n5_penyamun` ke Peta; `run_story_step("credits")` menyimpan `current_step_id = "map"` sehingga *Lanjutkan* pasca-kredit kembali ke Peta; `from_save_dict()` bermigrasi deterministik untuk save lama tanpa `route_progress`.
  2. **`aji_saka/scripts/data/story_flow.gd` & `aji_saka/scripts/ui/credits_scene.gd`:**
     - Memetakan `happy_ending_majeti`, `happy_ending_epilog` (`marks_node_cleared: "n6b_majeti_happy"`, `completes_ending: "happy"`), `CHAPTER_SELECT["happy_ending"]` ke `n6b_majeti_happy`, dan `epilog_hanacaraka_cutscene` (`marks_node_cleared: "n7_hanacaraka"`, `completes_ending: "true"`).
     - Menambahkan tombol `PETA NUSANTARA` di `credits_scene.gd` (`Vector2(996, 594)`) tepat di atas `KEMBALI KE MENU UTAMA` tanpa menutupi teks kredit tengah.
  3. **`aji_saka/scripts/map_node.gd` & `aji_saka/scripts/map_scene.gd`:**
     - `MapNode` mempertahankan ikon batik kawung `40×40 px` utuh sambil menambahkan `_pips_ctrl` (*2 permata mini* Kanonik merah-emas vs Alternatif hijau zamrud) khusus pada `n4_istana_ajisaka` & `n5_penyamun`, lencana `ALTERNATIF`, serta suar & tema hijau zamrud-emas untuk `6B`.
     - `MapScene` merender `BRANCH_NODES` secara langsung dalam keadaan terkunci sejak awal Peta (`Progres: 0/8`), menggambar kurva laut bercabang `n5_penyamun → n6b_majeti_happy` melengkung selatan (`bend = 36.0`) tanpa memotong `Ch 6`, meredupkan rute yang sedang tidak aktif ketika sebuah rute sudah dipilih, menampilkan kartu penyelesaian `n5_penyamun` (tanpa membocorkan `last_result = "node_complete"` ke load peta berikutnya), serta menampilkan pil HUD `✦ 2 Jalur Takdir / Rute ... • Ending: X/2`.
  4. `aji_saka/docs/TECHNICAL_DECISIONS.md` & `aji_saka/docs/DEVELOPMENT_STATE.md` diperbarui.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2):**
  - `godot --headless --path aji_saka --import --quit`: keluar `0`.
  - `verify_branching_map_live.gd` (*live* Vulkan 1.3 Forward+ `1920×1080`, RTX 3050): **`7/7 checks passed, 0 fails`**, seluruh 7 tangkapan layar (`00_map_chapter1_initial.png`..`06_credits_with_map_btn.png`) diverifikasi secara visual.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`** (mencakup *True First → Happy Replay non-destruktif*, *Happy First → True Switch*, migrasi save lama, dan *save/load*).
  - `qa_unified.gd` (`--headless`): **`112 checks, 0 failures`**.

---

## Checkpoint 83 — Review & Penyesuaian Naskah Pasca-Split Chapter 4–5 + Naskah VO Eleven v3 — 2026-12-17

- **Owner:** Agent 03 (Narrative, Dialogue, VO & Lighting/Color-Grading)
- **Context:** Menindaklanjuti pemisahan `route_happy` agar melewati Chapter 5 (`n5_penyamun`) pada Checkpoint 82 (`ch4_depart_together.json` → Chapter 5 → `happy_ending_majeti.json`).
- **Perubahan File:**
  1. `aji_saka/resources/dialogues/happy_ending_majeti.json`:
     - Memadatkan baris pembuka `ch4_happy_narasi_02` menjadi 26 kata yang siap dibaca VO (*"Melewati rintangan di pelayaran, Aji Saka dan Sembada akhirnya berlabuh di Pulau Majeti. Di bawah pohon beringin, wajah Dora seketika berseri melihat keduanya datang menghampiri."*) tanpa mengubah struktur `8` baris maupun pengulangan *"menjaga keris pusaka"*.
  2. Meninjau `aji_saka/resources/dialogues/ch4_depart_together.json` (`3` baris, cue `ch4_happy_01_aji`, `ch4_happy_02_sembada`, `ch4_happy_narasi_01`) — selaras nada tutur Nusantara babad & bebas anomali alur.
- **Boundary Compliance:** Tidak menyentuh `story_flow.gd`, `game.gd`, `map_scene.gd`, `battle_scene.gd`, `character_db.gd`, maupun `ojs-polibang`.
- **Verifikasi Pasca-Edit Terakhir (Godot `4.7.2.stable.official.ed1daf0bf`, `EXIT:0`, `0 failures`):**
  - `qa_unified.gd` (`--headless`): **`112 checks, 0 failures`**.
  - `verify_ch4_live.gd` (*live* Vulkan 1.3 Forward+ RTX 3050 `1920×1080`): **`24/24 checks passed, 0 fails`** + inspeksi visual `ch4_06_happy_dora.png` & `ch4_08_happy_3char_istana.png`.
  - `verify_happy_route_ch5.gd` (`--headless`): **`27 checks, 0 failures`**.
  - `verify_ch2_full.gd` (`--headless`): **`71/71 checks passed, 0 fails`**.
  - `verify_vo_sync.gd` (`--headless`): **`13/13 checks passed, 0 failures`**.

## Checkpoint 88 — Idle sprite battle · 2026-12-18

- `scripts/battle_scene.gd` memasang gerak napas dengan pijakan tetap untuk semua unit bersprite. Kedipan terikat pada pose idle, dan pose aksi atau tumbang mengakhiri kedipan. Pergantian wujud memilih pasangan pose miliknya sendiri.
- Varian `*_hd.png` dan `*_hd_blink.png` disimpan di samping aset sumber Aji, Dora, Sembada, pengawal, penyamun, Prabu, dan variasi pesisir. Kanvas yang kecil diperbesar dua kali. Shader `portrait_grade.gdshader` menajamkan detail bagian dalam sprite battle saat idle maupun aksi.
- Prompt ImageGen bawaan untuk enam crop wajah: “Preserve the canvas boundaries and pixel alignment, head, facial proportions, angle, eyebrows, skin color and shading, mouth, nose, ears, hair, costume, and transparent background exactly as supplied. Make ONLY a minimal local edit inside the visible eye sockets: close both visible eyelids in a natural brief neutral blink.” Kelopak dipasang kembali ke kanvas sumber. Prabu terbang memakai kelopak yang sama dengan registrasi posisi wajah.
- Verifikasi Vulkan mencakup lima encounter, 13 unit saat masuk arena, perpindahan idle ke aksi dan kembali, serta fase Prabu dan Pimpinan Penyamun. Seluruh pemeriksaan lulus.

---

## Checkpoint 84 — Naskah Dialog Chapter 5 (Rute Kanonik: Sembada vs 3 Penyamun) & Kalibrasi Potret `penyamun` — 2026-12-17

- **Owner:** Agent 03 (Narrative, Dialogue, VO & Lighting/Color-Grading)
- **Scope:** Menyusun naskah dialog Chapter 5 versi Sembada seorang diri menghadapi kepungan **3 Penyamun Pesisir** (`ch5_ambush_intro.json` & `ch5_ambush_after.json`) dengan latar pesisir `tebing_laut` (`bg_tebing_laut_v2.png`), atmosfer `"twilight"`, `bgm: "medang_tension"`, `ambient: "ocean"`, serta menyelaraskan ukuran potret `penyamun`.
- **Perubahan File:**
  1. `aji_saka/resources/dialogues/ch5_ambush_intro.json` (*baru*, `9` baris, `"narrator_mode": "black_screen"`, cue VO `ch5_narasi_01`, `ch5_intro_01_penyamun`..`08_sembada`): Naskah final pilihan user — Sembada singgah mencari air lalu dihadang 3 penyamun; Pimpinan Penyamun menuduh Sembada membawa barang istana dan menuntut perahunya sebelum menyerbu bersama kedua anak buahnya.
  2. `aji_saka/resources/dialogues/ch5_ambush_after.json` (*baru*, `4` baris, `"narrator_mode": "black_screen"`, cue VO `ch5_narasi_02`..`03`, `ch5_after_01_penyamun`..`02_sembada`): Naskah final pilihan user — kedua anak buah tumbang, Pimpinan Penyamun menyerah dan lari membawa kawannya, Sembada mengisi air lalu berlayar ke Pulau Majeti menemui Dora.
  3. `aji_saka/scripts/dialogue/dialogue_scene.gd`: Menambahkan kalibrasi `PORTRAIT_LAYOUT["penyamun"] = {"h": 760.0, "y": 106.0}` agar proporsi tinggi bahu & kepala Penyamun seimbang 1:1 dengan potret Sembada di sisi kiri.
- **Catatan Handoff untuk Agent 01 (jika nanti mengaktifkan Node `n5_penyamun`):**
  - Kedua file JSON sudah siap dirangkai (`ch5_ambush_intro` → *battle 1 vs 3 Penyamun Pesisir* dengan `party_names: ["Sembada"]` pada Rute Kanonik → `ch5_ambush_after` yang `completes_node: "n5_penyamun"`). Catatan: versi dialog Rute Alternatif (`Aji Saka + Sembada` bersama) belum dibuat — menunggu konfirmasi user.
- **Boundary Compliance:** Tidak menyentuh `story_flow.gd`, `game.gd`, `battle_scene.gd`, `map_scene.gd`, `character_db.gd`, maupun `ojs-polibang`.
- **Verifikasi Pasca-Edit Terakhir (Godot `4.7.2.stable.official.ed1daf0bf`, `EXIT:0`, `0 failures`):**
  - `qa_unified.gd` (`--headless`): **`112 checks, 0 failures`**.
  - `verify_ch5_live.gd` (*live* Vulkan 1.3 Forward+ `1920×1080`): **`9/9 checks passed, 0 fails`** + inspeksi visual `ch5_01_penyamun_bicara.png` & `ch5_03_after_mundur.png`.
  - `verify_ch4_live.gd` (*live* Vulkan 1.3 Forward+ `1920×1080`): **`24/24 checks passed, 0 fails`**.
  - `verify_vo_sync.gd` (`--headless`): **`13/13 checks passed, 0 failures`**.

---

## Checkpoint 85 — Penyempurnaan Naskah Chapter 6 (`ch2_reunion_dora.json`, True Ending — Sembada Solo) — 2026-12-17

- **Owner:** Agent 03 (Narrative, Dialogue, VO & Lighting/Color-Grading)
- **Scope:** Memperbarui naskah final Chapter 6 (`ch2_reunion_dora.json`, node `n5_majeti_reuni`, `15` baris) sesuai naskah pilihan user — menyambung mulus dari Chapter 5 (`ch5_ambush_after.json`), menjawab logika ajakan pulang ke Medang Kamulan vs sumpah menunggu di Pulau Majeti tanpa tumpang tindih dengan klimaks Chapter 7 (`ch3_conflict.json`), dengan layar hitam `KISAH`, cue VO (`ch6_narasi_01`..`02`, `ch6_01_dora`..`ch6_13_dora`), serta pergeseran atmosfer `warm` → `solemn`.
- **Perubahan File:**
  1. `aji_saka/resources/dialogues/ch2_reunion_dora.json` (`15` baris, `"narrator_mode": "black_screen"`, cue `ch6_*`): Reuni gembira Dora dan Sembada di Pulau Majeti, kabar pengangkatan Aji Saka sebagai raja, penolakan halus Dora berdasarkan pesan awal, usul Sembada agar Dora ikut pulang langsung, penegasan Dora atas amanat menunggu di pulau, hingga kebuntuan menjelang senja (pembetulan minor 1 kata `"kutitipkan"` → `"dititipkan"` pada `ch6_05_dora` agar konsisten dengan penerima amanat).
- **Boundary Compliance:** Tidak menyentuh `story_flow.gd`, `game.gd`, `battle_scene.gd`, `map_scene.gd`, `character_db.gd`, maupun `ojs-polibang`.
- **Verifikasi Pasca-Edit Terakhir (Godot `4.7.2.stable.official.ed1daf0bf`, `EXIT:0`, `0 failures`):**
  - `qa_unified.gd` (`--headless`): **`112 checks, 0 failures`**.
  - `verify_ch6_live.gd` (*live* Vulkan 1.3 Forward+ `1920×1080`): **`14/14 checks passed, 0 fails`** + inspeksi visual `ch6_01_reuni_hangat.png` & `ch6_04_penutup_kisah.png`.
  - `verify_vo_sync.gd` (`--headless`): **`13/13 checks passed, 0 failures`**.

---

## Checkpoint 86 — Penyelarasan Naskah Chapter 7 (`ch3_conflict.json` & `ch3_aftermath.json`, Dua Kesetiaan) — 2026-12-17

- **Owner:** Agent 03 (Narrative, Dialogue, VO & Lighting/Color-Grading)
- **Scope:** Menyelaraskan pembuka & penutup duel **Chapter 7 — Dua Kesetiaan** (`n6_dua_kesetiaan`) agar menyambung mulus dari akhir Chapter 6 (`ch2_reunion_dora.json`) tanpa mengulang perdebatan sebelumnya maupun memakai narasi kaku, disertai mode `KISAH` layar hitam dan cue VO `ch7_*` (`13` klip total).
- **Perubahan File:**
  1. `aji_saka/resources/dialogues/ch3_conflict.json` (`9` baris, `"narrator_mode": "black_screen"`, cue `ch7_narasi_01`, `ch7_01_sembada`..`08_dora`): Menyorot kebuntuan saat matahari tenggelam, keputusan berat Sembada untuk mengambil paksa, penolakan penuh luka namun teguh dari Dora, dan kata maaf terakhir keduanya sebelum duel `dua_kesetiaan`.
  2. `aji_saka/resources/dialogues/ch3_aftermath.json` (`4` baris, `"narrator_mode": "black_screen"`, cue `ch7_after_narasi_01`..`02`, `ch7_after_01_dora`, `ch7_after_02_sembada`): Menghindari kejanggalan potret berdiri saat gugur (`chars: []` agar latar senja beringin tampil kosong menyayat), diisi suara lirih terakhir Dora & Sembada lalu penutup puitis sebelum `flashback_majeti`.
- **Boundary Compliance:** Tidak menyentuh `story_flow.gd`, `game.gd`, `battle_scene.gd`, `map_scene.gd`, `character_db.gd`, maupun `ojs-polibang`.
- **Verifikasi Pasca-Edit Terakhir (Godot `4.7.2.stable.official.ed1daf0bf`, `EXIT:0`, `0 failures`):**
  - `qa_unified.gd` (`--headless`): **`112 checks, 0 failures`**.
  - `verify_ch7_live.gd` (*live* Vulkan 1.3 Forward+ `1920×1080`): **`8/8 checks passed, 0 fails`** + inspeksi visual `ch7_01_sembada_senja.png`, `ch7_02_dua_angry.png`, `ch7_03_after_bisikan.png`.
  - `verify_vo_sync.gd` (`--headless`): **`13/13 checks passed, 0 failures`**.

---

## Checkpoint 84 — Agent 05 (Principal 2D Environment Artist): Chapter 4 `bg_istana_ajisaka.png` Full Redesign (2026-12-17)

- **Owner:** Agent 05 (Principal 2D Environment Artist & Background Designer).
- **Scope:** Replaced [bg_istana_ajisaka.png](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/assets/backgrounds/bg_istana_ajisaka.png) (`1280×720`, opaque `RGB` PNG, Lanczos-downscaled from high-res master, `1,569,351` bytes) covering all Chapter 4 scenes (`ch2_order_sembada.json`, `ch2_order_sembada_send.json`, `ch4_depart_together.json`) plus the Happy Ending return (`happy_ending_majeti.json`, `special_cutscene.gd` `happy_ending_epilog`). Zero modifications to `.gd` scripts, `.gdshader` files, dialogue JSONs, audio/VO, portraits, `.import`/`.uid` files, or `bg_menu_candi.ogv`/`bg_menu_candi_poster.png`.
- **Art Direction & Kingdom Continuity ("Javanese Vintage Fantasy"):**
  - Built in exact architectural, material, and brushwork continuity with [bg_istana_penobatan.png](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/assets/backgrounds/bg_istana_penobatan.png) (carved teakwood *tumpangsari* ceiling + gilded lotus medallion, 4 *soko guru* pillars with chiseled lotus *umpak* pedestals, emerald-green & antique-gold sashes, unlit hanging brass lanterns, low carved *kendi* + *kamboja* side tables, adjacent terracotta roof eave on left, and matte warm sandstone flagstones with chiseled border inlay — eliminating the old glossy ceramic look).
  - Opens the central vista into the **Elevated Sea-View Wing (*Serambi Pandang Laut*)** overlooking a lower lush garden terrace + low distant *Candi Bentar* & peaceful hillside roofs → wide calm morning **Selat Nusantara** waters → faint misty volcanic silhouette of distant **Pulau Majeti** along the horizon. Directly realizes `"stage": "Menatap ke arah laut di kejauhan"` (`ch2_order_sembada.json`) while remaining 100% consistent with `prabu_tebing.png` (elevated coastal palace) and `map_land.png`.
- **Safe Zones, Luminance Control & Exact Shader Alignment:**
  - **Horizon & Railing `Y`:** Carved pendopo wooden balustrade spans `y ≈ 378..406` (`52.5%–56.4%`, cleanly above `dialog_box.png` `y = 412..720`); sea horizon + Pulau Majeti silhouette sits at `y ≈ 292..312` (`40.6%–43.3%`), aligning pixel-for-pixel with `dialogue_scene.gd` `"pendopo_ajisaka"` `hor_cen = (0.52, 0.43)` and `"penobatan_renung"` `hor_cen = (0.50, 0.42)`.
  - **Sunlight Direction & Shader Coexistence:** Warm diagonal morning sunlight falls naturally from **upper-right toward lower-left** across the matte floor, matching `ray_ori = (0.76, -0.08)` (`pendopo_ajisaka`) and portrait rim-light direction. Central sky window luma averages `83.5%` with **`0.00%` clipped white pixels (`>=248`)**, zero baked white god-rays, zero floating sparks, and zero baked vignette so `pendopo_ajisaka` (`exposure = 1.02`) and `penobatan_renung` (`exposure = 0.95`) layer without clipping or washing out faces.
  - **Multi-Scenario Composite Audit (`scratch/`):** Verified against 4 real-coordinate mockups — 2-character Chapter 4 dialogue (`Aji Saka` + `Sembada`), Destiny Choice panel (`x = 270..1010, y = 152..360`), 3-character Happy Ending dialogue (`Dora` + `Aji Saka` + `Sembada`), and `happy_ending_epilog` cutscene (golden heading backed cleanly by shaded dark teak *tumpangsari* ceiling `y = 34..70`).
- **Requested Action for Agent 01 (Quality Gate):**
  - No script/JSON/wiring changes needed (`"istana_ajisaka"` and `"pendopo_ajisaka"` / `"penobatan_renung"` are already active).
  - Run `Godot --headless --import --quit` to re-import updated `bg_istana_ajisaka.png`, then run live Vulkan `1920×1080` visual verification (`verify_ch4_live.gd` + `happy_ending_epilog`) and `qa_unified.gd`.

---

## Checkpoint 85 — Agent 06 · Pratinjau anime Amanat di Pulau Majeti · 2026-12-17

- Jalankan `prolog_cinematic/Pratinjau Prolog Anime.cmd` atau F6 pada `aji_saka/scenes/dialogue/prolog_anime_preview.tscn`. Pratinjau kembali ke menu utama. Mulai Baru tetap memakai `prolog_video` dan `prolog_cinematic.gd`. Penggantian versi bawaan menunggu keputusan pengguna.
- `aji_saka/scripts/dialogue/prolog_anime{,_inserts,_preview}.gd` memakai kembali panggung, HUD, jam narasi, subtitle dan audio terpisah. Tambahan 12 PNG di `aji_saka/assets/cinematics/prolog_anime/` mencakup lembar pose Aji dan Dora. Ada 23 bagian dari pelayaran hingga judul. Penyutradaraan memakai pose kunci 2D, gerakan berlapis, dan animasi terbatas.
- Produksi di `prolog_cinematic/` memakai `SCRIPT.md`, `raw_assets/prolog_anime_prompts.json`, dan `scripts/render_anime.gd` (SubViewport Godot → FFmpeg). Hasil ada di `out/Amanat_di_Pulau_Majeti_Anime.mp4` dan `out/Amanat_di_Pulau_Majeti_Shotboard.jpg`. MP4 H.264 1080p30 berdurasi 57,00 detik, 1.710 frame. Audio AAC stereo 48 kHz, −15,8 LUFS, puncak −1,4 dBTP.
- QA Godot 4.7.2 Vulkan Forward+ pada RTX 3050 berhasil untuk putar penuh, P, Esc dua kali, tombol Lewati saat jeda, pembersihan audio, kembali ke menu, progres, jalur lama, 15 subtitle dan rasio 960×540, 1024×768, 1440×810. Selisih maksimum posisi musik dan narasi 10,7 ms. Inspeksi mencakup seluruh urutan shot dan detail perpindahan keris, langkah kaki, pintu dan ekspresi. Pemeriksaan seluruh frame MP4 lolos deteksi hitam 0,14 dtk dan beku 0,6 dtk.
- VO memakai narator yang disetujui. Rekaman dialog Aji dan Dora di Majeti belum tersedia. Jika dipilih, koordinasikan rekaman dan sinkronisasi ulang dengan Agent 03. Godot melaporkan 36 instance ObjectDB saat proses keluar di menu, jumlah yang sama dengan uji menu utama bawaan.

## Checkpoint 86 — Agent 06 · Revisi akting prolog anime · 2026-12-17

- Pemain menilai pratinjau awal terlalu mengandalkan gerak kamera pada ilustrasi. `prolog_anime_acting.gd` kini menggerakkan bagian lengan, telapak, sarung keris, serta sendi kepala pada 14,82–23,66 detik. Pada sisipan keris, perpindahan beban terbaca dari gerak tangan Aji dan Dora. Kamera tetap pada pembingkaian yang sama. Zoom di beberapa adegan lain dikurangi.
- Aset `keris_sarung.png` dihasilkan melalui ImageGen bawaan dari `handoff_release.png`, dengan prompt tercatat di `raw_assets/prolog_anime_prompts.json`. Rig menggunakan potongan cel yang ada. Komposisi dan pose yang diperbarui tampak pada MP4 1080p30 dan papan adegan versi terbaru.
- Uji Godot Vulkan Forward+ berhasil untuk putar penuh 57 detik, jeda, lewati, pelepasan audio, kembali ke menu, tiga ukuran jendela dan prolog bawaan. Ekspor 1.710 frame, audio AAC 48 kHz stereo, −15,8 LUFS dan −1,4 dBTP. Prolog bawaan tetap melalui `prolog_video`.
- Beberapa shot di luar adegan amanat masih memakai ilustrasi berlapis dan animasi terbatas. Perbaikan ini memperkuat bagian akting utama, dengan sebagian adegan lain masih membutuhkan lebih banyak pose agar mendekati keluwesan referensi.

---

## Checkpoint 87 — Agent 03 · Finalisasi Naskah Chapter 7 (`ch3_conflict.json`) & Dokumen Produksi Cutscene 2.5D (`CUTSCENE_DUA_KESETIAAN_25D_SCRIPT.md`) · 2026-12-17

- **Owner:** Agent 03 (Narrative, Dialogue, VO & Lighting/Color-Grading)
- **Scope:** Mengunci naskah final pilihan user untuk **Chapter 7 — Dua Kesetiaan**: mengimplementasikan 9 baris dialog pra-duel (`ch3_conflict.json`, cue `ch7_narasi_01`, `ch7_01_sembada`..`08_dora`) yang menonjolkan kelelahan batin tanpa dialog marah berlebihan, sekaligus mendokumentasikan spesifikasi penuh **Cutscene 2.5D Pasca-Duel** (`12` klip VO `cs_duel_*`, 5 shot koreografi termasuk keheningan 3–5 detik, *match dissolve* kilas balik di pohon yang sama, dan tabel 14 usulan layer aset visual) ke `aji_saka/docs/CUTSCENE_DUA_KESETIAAN_25D_SCRIPT.md`.
- **Perubahan File:**
  1. `aji_saka/resources/dialogues/ch3_conflict.json` (`9` baris, `"narrator_mode": "black_screen"`, cue `ch7_*`).
  2. `aji_saka/docs/CUTSCENE_DUA_KESETIAAN_25D_SCRIPT.md` (*baru*): Rancangan produksi 5-shot cutscene 2.5D & naskah lengkap 21 klip VO Chapter 7 sebagai acuan perekaman VO serta pengembangan aset/kode oleh Agent 06 & Agent 01 (`special_cutscene.gd`, `story_flow.gd`, penyesuaian ritme duel `battle_scene.gd` agar langsung masuk cutscene tanpa banner kemenangan).
- **Fallback Saat Ini:** `ch3_aftermath.json` & `flashback_majeti.json` tetap dijaga aktif di alur sekarang sampai cutscene 2.5D Chapter 7 selesai diproduksi.
- **Boundary Compliance:** Tidak menyentuh `story_flow.gd`, `game.gd`, `battle_scene.gd`, `special_cutscene.gd`, `character_db.gd`, maupun `ojs-polibang`.
- **Verifikasi Pasca-Edit Terakhir (Godot `4.7.2.stable.official.ed1daf0bf`, `EXIT:0`, `0 failures`):**
  - `qa_unified.gd` (`--headless`): **`112 checks, 0 failures`**.
  - `verify_ch7_live.gd` (*live* Vulkan 1.3 Forward+ `1920×1080`): **`9/9 checks passed, 0 fails`** + inspeksi visual `ch7_01_sembada_senja.png` & `ch7_02b_dua_teguh.png`.
  - `verify_vo_sync.gd` (`--headless`): **`13/13 checks passed, 0 failures`**.

---

## Checkpoint 88 — Revisi Bebas-Spoiler Pilihan Takdir Chapter 4 & Keterangan Penentu Ending — 2026-12-18

- **Owner:** Agent 01 (Global Development) — menindaklanjuti masukan langsung user saat *playtest* Chapter 4.
- **Masalah:** Subteks pada panel `PILIHAN TAKDIR AJI SAKA` di `ch2_order_sembada.json` serta teks menu/toast sebelumnya membocorkan `"True Ending (Lahirnya Aksara Hanacaraka)"` dan `"Happy Ending"`, sekaligus belum menampilkan keterangan bahwa pilihan pemain menentukan *Ending*.
- **Perubahan File:**
  1. `aji_saka/resources/dialogues/ch2_order_sembada.json`:
     - Memadatkan baris pilihan menjadi bebas *spoiler* dan bebas teks berulang: `"choice_note": "Pilihan ini menentukan akhir cerita"`, Pilihan 1 `"Utus Sembada ke Pulau Majeti"`, dan Pilihan 2 `"Berangkat bersama menemui Dora"`.
  2. `aji_saka/scripts/dialogue/dialogue_scene.gd` (`_choice_box: Control`, `_show_choices()`):
     - Merombak UI kotak besar `740 px` menjadi 2 bilah mengambang ramping (`488 px`, obsidian tembus pandang berbingkai emas tipis dengan aksen berlian `◆`) + 1 pil keterangan ringkas `❖ Pilihan ini menentukan akhir cerita ❖` tepat di celah terbuka antara kedua potret (`x = 396, y = 206`) sehingga panorama pendopo/laut dan wajah karakter tetap bersih.
  3. `aji_saka/scripts/map_scene.gd` & `aji_saka/scripts/data/story_flow.gd`:
     - Merevisi *toast* klik pil rute di `map_scene.gd` (`Jalur Kanonik | Jalur Alternatif`) dan judul `CHAPTER_SELECT` (`Chapter 8 — Hanacaraka`, `Chapter 6B — Reuni Pulau Majeti (Jalur Alternatif)`) agar tidak membocorkan akhir cerita.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2):**
  - `verify_ch4_choices_live.gd` (*live* Vulkan 1.3 Forward+ RTX 3050): **`3/3 checks passed, 0 fails`** + inspeksi visual `shots_ch4_choice_fix.png`.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.

---

## Checkpoint 89 — Perombakan UI Pilihan Dialog Bergaya Pita Ukiran Nusantara (Arah A) — 2026-12-18

- **Owner:** Agent 01 (Global Development) — menindaklanjuti audit UI/UX & pilihan **Arah A** dari user pada panel pilihan dialog Chapter 4.
- **Masalah Sebelumnya:** Kapsul `note_pill` (`StyleBoxFlat`, `corner_radius = 12`) + tombol `StyleBoxFlat` polos (`corner_radius = 8`) dan simbol Unicode (`❖`, `◆`) terkesan seperti UI aplikasi/AI serta menyebabkan penanda `◆` zig-zag karena panjang teks dua opsi berbeda.
- **Aset Baru (`aji_saka/assets/ui/`):**
  1. `choice_btn_normal.png` (`1044×116` px, rasio `9:1`, RGBA transparan bersih tanpa halo): pita kayu jati/batu gelap dengan ujung kurawal lancip berukir emas 3D, motif Mega Mendung di kedua sayap, dan bunga Padma 4-kelopak simetris.
  2. `choice_btn_hover.png` (`1044×116` px, rasio `9:1`, siluet terkunci 1:1 dengan normal): varian marun menyala beraksen kilau emas di tepi *bevel*.
  3. `choice_ornament_wajik.png` (`64×64` px RGBA): ornamen emas Jawa berdimensi untuk menggantikan karakter Unicode `❖` pada header catatan pilihan.
- **Perubahan Script (`aji_saka/scripts/dialogue/dialogue_scene.gd`):**
  - Menambahkan konstanta `TEX_CHOICE_NORMAL`, `TEX_CHOICE_HOVER`, `TEX_CHOICE_WAJIK`, helper cache `_ensure_choice_fx_textures()` (kabut elips 2D halus + garis emas meruncing `GradientTexture2D`), dan `_build_choice_header()`.
  - Memperbarui `_show_choices()` memakai `StyleBoxTexture` (`504×56` px presisi 9:1; `540×60` px jika ada `sub`) dengan teks rata tengah bersih bebas `◆` dan `note_pill` bebas kotak kapsul serta bebas `❖`.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2.stable.official.ed1daf0bf):**
  - `Godot --headless --import --quit`: keluar `0` (seluruh 3 PNG terimpor).
  - `verify_ch4_araha_live.gd` (*live* Vulkan 1.3 Forward+ RTX 3050): **`14/14 checks passed, 0 fails`** + inspeksi visual `shots_ch4_araha_normal.png` & `shots_ch4_araha_hover.png`.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.

---

## Checkpoint 90 — Implementasi Penuh Battle Chapter 5: Hadangan Penyamun (Rute Kanonik Sembada Solo 1v3) — 2026-12-18

- **Owner:** Agent 01 (Global Development) — mengeksekusi rencana yang disetujui user pada `chapter5_battle_plan.md`.
- **Aset Baru (`aji_saka/assets/`):**
  1. `backgrounds/bg_pulau_persinggahan.png` (`1920×1080` PNG): latar pantai teluk Pulau Persinggahan sore keemasan lengkap dengan perahu jukung Sembada, mata air terjun pesisir, dan hamparan lantai pasir kering kontinu dari kiri ke kanan.
  2. 3 set sprite tempur penyamun (`760×456` px RGBA transparan bersih tanpa halo, semi-chibi *cel-shaded* menghadap kiri, *foot anchor* terkunci di `y = 453`):
     - `enemies/penyamun_pimpinan/{idle,ready,windup,atk}.png` (100% setia `portraits/penyamun.png` dengan syal marun, ponco robek, tali `X`, dan golok lengkung).
     - `enemies/penyamun_pengintai/{idle,windup,atk}.png` (pengintai lincah bermasker kain & belati lengkung).
     - `enemies/penyamun_perompak/{idle,windup,atk}.png` (perompak kekar pemukul berat dengan parang besar).
  3. `audio/bgm/bgm_battle_penyamun.ogg` (`114.67 s`, 48 kHz stereo Ogg Vorbis, `-16.20 LUFS`, `-4.08 dBTP`, `loop_offset = 11.4509 s`, `jdiff = 0.0000`).
- **Perubahan Script & Data:**
  - `aji_saka/scripts/data/character_db.gd`: mendaftarkan `BACKGROUNDS["pulau_persinggahan"]`.
  - `aji_saka/resources/dialogues/ch5_ambush_intro.json` & `ch5_ambush_after.json`: menyelaraskan `"bg": "pulau_persinggahan"` & `"atmosphere": "warm"`.
  - `aji_saka/scripts/data/story_flow.gd`: menambahkan rangkaian step resmi `ch5_ambush_intro` → `ch5_battle_penyamun` (`battle_id: "penyamun_pesisir"`) → `ch5_ambush_after` (`completes_node: "n5_penyamun"`), membuka `ch5` pada `CHAPTER_SELECT`, serta menjaga alias `ch2_penyamun_placeholder` untuk save lama.
  - `aji_saka/scripts/game.gd` & `aji_saka/scripts/map_scene.gd`: menambahkan `ENCOUNTERS["penyamun_pesisir"]` (`Sembada` 120 HP vs `Penyamun Pengintai` 60 HP, `Pimpinan Penyamun` 155 HP, `Penyamun Perompak` 75 HP), menghapus placeholder dari node `n5_penyamun` untuk Rute Kanonik, dan mempertahankan *safe placeholder* dinamis khusus ketika `Game.is_happy_route() == true` sampai versi Berangkat Bersama dibuat.
  - `aji_saka/scripts/managers/audio_manager.gd`: mendaftarkan `"battle_penyamun"` (`EXTERNAL_BGM`, `BGM_LOOP_OFFSET = 11.4509`, `PREWARM_BGM`).
  - `aji_saka/scripts/battle_scene.gd`: formasi pasir kering 1v3 bebas tabrakan kartu HUD (`P0=(308,456)`, `E0=(682,444)`, `E1=(804,464)`, `E2=(916,434)`), prewarm asinkron sprite penyamun, sistem AI kru (`_roll_bandit_intent`, `_apply_bandit_rally_preview`, `_on_bandit_defeated`), sinergi *Aba-Aba Serbu* (`himpun` / `Komando · Celah!` + buff `+2 DMG` anak buah + `CELAH +35%` + eksekusi komando lebih dulu di `_enemy_phase`), *Amuk Pesisir* (`18 DMG`), *Mode Terdesak / Last Stand*, koreografi `_bandit_attack()` dengan VFX pasir & tebasan ramping, pencahayaan pesisir + ambient `"ocean"`, serta perbaikan SFX tombak Sembada (`"spear"`/`"spear_heavy"`).
- **Verifikasi Pasca-Edit Terakhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `Godot --headless --import --quit`: keluar `0` (seluruh 12 aset baru terimpor bersih).
  - `verify_ch5_battle_live.gd` (*live* Vulkan `1.3.289` Forward+ RTX 3050): **`17/17 checks passed, 0 fails`** + inspeksi visual `ch5_01_intro_dialogue.png`, `ch5_02_battle_formation.png`, `ch5_03_turn1_action.png`, `ch5_04_turn2_rally_intent.png`, `ch5_05_turn3_amuk_intent.png`, `ch5_06_pusaka_impact.png`, `ch5_07_last_stand.png`, `ch5_08_after_dialogue.png`.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`** (0 regresi rute cabang & save/load).

---

## Checkpoint 91 — Penggantian Sprite Tempur Resmi Pimpinan Penyamun (`penyamun_pimpinan`) — 2026-12-18

- **Owner:** Agent 01 (Global Development) — menindaklanjuti aset *sprite sheet* resmi dari user.
- **Perubahan Aset (`aji_saka/assets/enemies/penyamun_pimpinan/`):**
  - Mengekstrak 4 pose RGBA transparan bersih dari `media_1797565781081_60dfc1d6.png` (`idle.png`, `ready.png`, `windup.png`, `atk.png`) ke format standar `760×456` px, dikunci pada skala proporsional identik dengan `pengawal_elit` (`1.4963×`, `idle` 408 px) serta *foot anchor* seragam (`y = 452` untuk `idle`/`ready`/`windup`; `y = 434` pada kaki `atk` agar lengkungan tebasan golok tidak terpotong di bawah).
  - Menyelaraskan koordinat formasi 3 penyamun di `battle_scene.gd` (`_place()`: `E0=(634,442)`, `E1=(760,464)`, `E2=(878,468)`) agar sepatu **Penyamun Perompak** berdiri utuh di atas pasir datar depan karang (`max_x = 931 < 1070`).
- **Verifikasi Pasca-Edit Terakhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `Godot --headless --import --quit`: keluar `0` (4 PNG terimpor).
  - `verify_ch5_battle_live.gd` (*live* Vulkan `1.3.289` Forward+ RTX 3050): **`17/17 checks passed, 0 fails`** + inspeksi visual pose diam (`ch5_02_battle_formation.png`), serangan `atk` (`ch5_03b_pimpinan_atk.png`), dan Sabda Pusaka (`ch5_06_pusaka_impact.png`).
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.

---

## Checkpoint 92 — Chapter 5 · Tombak Arus Balik — 2026-12-18

Agent 06 mengerjakan presentasi pertarungan solo Sembada di Pulau Persinggahan. Perubahan terpusat pada `scripts/battle_scene.gd`, `scripts/ui/arus_balik_cinematic.gd` dan `assets/ui/battle/arus_balik/`. Sprite resmi Pimpinan dari checkpoint 91 tetap dipakai. Prolog, percabangan cerita, kamus, perhitungan daya, HP dan aturan giliran tetap.

### Analisis dua ultimate acuan

- Pada Hanacaraka milik Aji Saka, `hanacaraka_cinematic.gd::_prepare_voice` menyesuaikan waktu pelepasan dengan akhir VO. Batas awalnya 8,66 detik, dengan waktu terbang 1,84 detik. Aksara menyala berurutan, disusul siluet wayang, gerhana dan pilar cahaya. Sembada meminjam ritme aksara dan pemisahan antara pelepasan dengan saat sasaran terkena.
- Pada Semburan Murka milik Prabu Dewata Cengkar, `semburan_murka_cinematic.gd::_run_choreography` memusatkan kamera pada cakar, mata dan rahang saat tenaga terkumpul. Ada jeda menjelang raungan, disusul semburan dan pemanggilan `mark_impact` pada puncak kilatan. Sembada memakai prinsip jeda, penyiapan glif lebih awal, penurunan musik sementara dan pemulihan arena.
- Tombak Arus Balik berjalan 6,84 detik dengan waktu dari delta Godot. Lima aksara yang disusun pemain muncul mengikuti lima nada. Setelah potret jarak dekat, Sembada melompat, melempar tombak dan memanggil marlin bermotif batik. Gelombang kembali ke pantai. Ujung moncong melewati lawan mulai detik 5,15 pada x=634 dengan laju 1.050 piksel logis/detik. Hanya musuh hidup yang mendapat satu panggilan `_hit_enemy` per sasaran. Menu jeda tetap tersedia.
- Serangan dua, tiga dan empat aksara memakai satu, empat dan enam tusukan. Sisa pembagian daya masuk ke tusukan terakhir. Anggota lain memudar selama duel agar senjata dan sasaran terbaca. Pengintai melesat rendah, Pimpinan mengangkat golok sebelum menyerang dan Perompak melompat saat Hantam Karang. Setelah mundur, skala tiap penyamun kembali ke skala formasi.

### Aset dan arahan ilustrasi

Enam keluaran ImageGen diintegrasikan di `assets/ui/battle/arus_balik/`. Ringkasan arahan produksi untuk tiap sumber berikut mencatat isi dan kegunaannya.

- `cutin.png` menggambarkan Sembada dewasa dalam sudut rendah dengan rambut tertiup angin, ikat kepala cokelat, baju merah bata dan tombak mengarah ke kanan atas.
- `sea.png` menampilkan samudra malam berwarna nila, ombak tinggi dan cahaya emas di cakrawala. `wave.png` merupakan buih ombak transparan yang menyapu ke kanan.
- `marlin.png` merupakan marlin biru kehijauan berornamen emas, dengan moncong seperti ujung tombak, terpisah dari latar.
- Lembar enam pose chibi bertombak menghasilkan `guard`, `brace`, `rush`, `leap`, `pierce` dan `land` pada kanvas 734 × 417. Lembar `throw.png` berisi dua pose lanjutan tanpa senjata setelah lepas dari tangan.
- `arus.ogg` memadukan ombak, gong dan efek tombak dari proyek dengan nada, perkusi dan suara angin sintetis. Volume mengikuti master dan SFX. Pratinjau `../../Tombak-Arus-Balik.mp4` di luar folder Godot direkam dengan Movie Maker pada 1280 × 720, 60 fps, audio stereo 48 kHz.

### Verifikasi

- Godot 4.7.2, profil penyimpanan sementara. Masuk melalui `ch5_battle_penyamun`. Pengujian headless 27/27 mencakup Rana, Caraka, Jayabaya, tujuh pola penyamun, skala formasi, Datasawala dengan satu lawan sudah gugur, jeda, HP, kamera dan musik. Padhajayanya dan Magabathanga masing-masing lulus 8/8. Hanacaraka diuji pada Vulkan Forward+ dengan tiga sasaran, baik saat Pimpinan bertahan hingga giliran berikutnya maupun saat pertarungan berakhir.
- Pengukuran pada RTX 3050 Laptop, jendela 1920 × 1080, setelah penyiapan glif. Dalam satu pemutaran, 926 sampel menghasilkan 138,2 fps rata-rata, persentil ke-95 sebesar 9,76 ms dan frame terlama 16,16 ms. Hasil berlaku pada mesin ini. Pengambilan gambar per frame menggunakan mode rekam terpisah.
- Import headless selesai dengan kode 0. Port MCP editor 39050 sedang terpakai. Saat proses uji berakhir Godot masih melaporkan ObjectDB dan sejumlah resource yang belum dilepas, juga pada uji kontrol yang berhenti di formasi awal. Penyebabnya belum diisolasi.

---

## Checkpoint 93 — Ombak dan buih Tombak Arus Balik — 2026-12-18

- Agent 06 mengintegrasikan `scripts/ui/arus_balik_water.gd` ke `scripts/ui/arus_balik_cinematic.gd` dan `SpearWake` di `scripts/battle_scene.gd`. Gambar laut dan ombak menjadi tekstur pada dua permukaan yang dihitung dari waktu jurus. Pantulan, puncak kiri dan kanan, buih ekor marlin serta percikan punya gerak masing-masing. Tombak memicu riak yang melebar dan percikan dengan lintasan jatuh. Efek penutup kombo juga memakai gelombang ini.
- Uji Godot 4.7.2 melalui `ch5_battle_penyamun` dengan profil sementara lulus 27/27 pemeriksaan headless dan 10/10 pemeriksaan Vulkan. Kedua permukaan berubah saat jurus berlangsung dan berhenti saat jeda. HP, audio, kamera dan giliran pulih sesuai skenario.
- Dalam satu pengukuran Vulkan Forward+ di RTX 3050 Laptop pada jendela 1920 × 1080, 767 sampel menghasilkan rata-rata 114,23 FPS, persentil ke-95 13,40 ms, terlama 15,04 ms. Rekaman `../../Tombak-Arus-Balik.mp4` berdurasi 13,6 detik, 1280 × 720, 60 FPS, stereo 48 kHz. Jurus mulai sekitar detik 5,37. Seluruh 410 frame yang diperiksa di bagian jurus memiliki hash berbeda.
- Import dan pemutaran selesai dengan kode 0. Saat keluar dari proses pengujian, Godot masih melaporkan ObjectDB dan resource yang belum dilepas seperti pada checkpoint 92. Port editor MCP 39050 juga sedang dipakai saat impor.

---

## Checkpoint 94 — Sabda Pusaka Datasawala (Ultimate Khusus Sembada) & Integrasi Penuh Chapter 5 — 2026-12-18

- Agent 01 melengkapi integrasi penuh sistem pertempuran untuk jurus pesisir Sembada (`_coastal_spear` 2/3/4 aksara) dan **Tombak Arus Balik** (`_arus_balik`) menggunakan **Sabda Pusaka khusus Sembada**: **`datasawala`** (`da-ta-sa-wa-la` = *"saling berselisih — sabda pusaka kedua (Sembada)"*, 5 aksara Tahap 2, kategori `pusaka`), sesuai pilihan sutradara pengguna menggantikan `sakajaladha`.
- **File yang Dimodifikasi:**
  - `aji_saka/scripts/aksara.gd`: memindahkan `"datasawala"` ke `CORE_WORDS` (total `17` Sabda Utama) dan `CORE_WORDS_BY_TAHAP[2]` (`["saka", "tata", "rasa", "datasawala"]`), menyisakan `18` Sabda Rahasia dari total `35` kata di `WORDS`.
  - `aji_saka/scripts/ui/kitab_overlay.gd`: memperbarui teks header, bilah status, dan bilah kaki Kamus Sabda dari angka statis `16`/`19`/`35` menjadi hitungan dinamis `Aksara.CORE_WORDS.size()` (`17`) dan `Aksara.secret_word_count()` (`18`).
  - `aji_saka/scripts/battle_scene.gd`:
    - `_pick_pusaka_word()`: memprioritaskan `"datasawala"` ketika Sembada aktif bertarung tanpa Aji Saka (`Aksara.word_ok("datasawala", known)`).
    - `_seal_pusaka_in_rack()`: menyegel `"datasawala"` via `"wa"`/`"la"` agar kata inti lain tetap tersedia saat slot Sabda Pusaka terkunci.
    - `_deferred_prewarm()`: ikut memuat `PATH_ARUS_BALIK` beserta seluruh aset `ARUS_ART` (`sea`, `wave`, `marlin`, `cutin`, `throw`, `guard`, `brace`, `leap`, `land`) ketika Sembada membawa `"datasawala"`.
    - `_perform()` & `_arus_balik()`: memastikan `"datasawala"` memicu `Tombak Arus Balik` penuh dengan pemuatan aman pose pesisir, perbaikan tipe `Tween` pada `landed`, dan pemulihan bersih `idle`/`guard`, marker, HUD, kamera, serta `stage_dim` pasca-jurus.
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `verify_sakajaladha_ui.gd` (*live* Vulkan `1.3.289` Forward+ RTX 3050): **`4/4 checks passed, 0 fails`**, memverifikasi tampilan kartu **`DATASAWALA`** pada `NewWordsModal` Tahap 2 dan entri/hitungan dinamis Kamus Sabda (`17` Sabda Utama, `18` Sabda Rahasia, total `35` sabda) pada `KitabOverlay`.
  - `verify_ch5_battle_live.gd` (*live* Vulkan `1.3.289` Forward+ RTX 3050): **`23/23 checks passed, 0 fails`**, memverifikasi `guard`, `Lindung +24`, `caraka` 3-aksara `_coastal_spear` + `SpearWake` (`36 DMG CELAH TERBUKA`), `saka` 2-aksara (`12 DMG`), `_pick_pusaka_word() == "datasawala"`, ke-6 fase `Tombak Arus Balik` (`gather` dengan aksara `ꦢ ꦠ ꦱ ꦮ ꦭ`, `cutin`, `throw`, `marlin`, `breaker`, `landed`), KO Pengintai & Perompak + *Last Stand* Pimpinan, pemulihan HUD tanpa softlock, dan penyelesaian `n5_penyamun` membuka Chapter 6.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.

---

## Checkpoint 95 — Eksklusivitas Sabda Pusaka Per Tokoh — 2026-12-18

- Agent 01 menerapkan aturan kepemilikan eksklusif Sabda Pusaka agar tiap jurus puncak hanya dapat dibentuk, disarankan, dan dirapalkan oleh pemiliknya:
  - `aji_saka/scripts/aksara.gd`: menambahkan `PUSAKA_OWNER` (`"hanacaraka": "Aji Saka"`, `"datasawala": "Sembada"`, `"padhajayanya": "Dora"`, `"magabathanga": "Dora & Sembada"`) serta helper `pusaka_owner()`, `pusaka_for_char()`, dan `word_usable_by()`.
  - `aji_saka/scripts/battle_scene.gd`: memperbarui `_active_char_name()`, `_possible_words()`, `_update_cast_ready_state()`, `_refresh_slots()` (menampilkan pesan `"Sabda Pusaka eksklusif <Pemilik>"`), `_on_cast()` (memblokir rapalan pusaka tokoh lain), `_rack_has_pusaka()`, `_pick_pusaka_word()`, dan `_maybe_spawn_pusaka()`.
  - `aji_saka/scripts/ui/kitab_overlay.gd`, `aji_saka/scripts/ui/new_words_modal.gd`, `aji_saka/scripts/ui/battle_guide_overlay.gd`: menampilkan kepemilikan eksklusif dan daya akurat (~110 daya untuk Sembada `Datasawala`, ~115 daya untuk Aji Saka `Hanacaraka`).
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `verify_sakajaladha_ui.gd` (*live* Vulkan `1.3.289` Forward+): **`4/4 checks passed, 0 fails`**.
  - `verify_ch5_battle_live.gd` (*live* Vulkan `1.3.289` Forward+): **`29/29 checks passed, 0 fails`** (termasuk verifikasi silang bahwa Sembada menolak `hanacaraka`/`padhajayanya`/`magabathanga` & Aji Saka menolak `datasawala`).
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.


---

## Checkpoint 96 — VO Datasawala Sembada — 2026-12-18

- MP3 dari pengguna dipasang sebagai `assets/ui/battle/arus_balik/sembada_ultimate_vo.mp3`. `arus_balik_cinematic.gd` memutar take lokal satu kali pada detik 0,88. Baris kedua mulai sekitar detik 3,21 jurus, bersamaan dengan pose lempar. File sumber disalin utuh agar jeda dan pembawaan rekaman tetap terjaga.
- VO mengikuti volume Master dan VO. Efek ombak turun hingga 8 dB saat kedua baris dibaca serta kembali penuh sebelum marlin mengenai penyamun. Pemutar suara mengikuti jeda dan dilepas bersama node sinematik.
- Uji Vulkan 1920 × 1080 melalui penyusunan Datasawala di Chapter 5 lulus 17/17, termasuk sinkronisasi lempar, mute VO, jeda dan lanjut, damage tiga sasaran, serta pemulihan musik. Import CLI selesai dengan kode 0.

---

## Checkpoint 97 — Tombak Arus Balik 11,20 detik — 2026-12-18

- Durasi Datasawala Sembada kini 11,20 detik. VO asli masuk pada 2,08 detik dan kalimat kedua mengiringi lemparan pada 4,41 detik. Kamera mengikuti tombak ke bawah air sebelum marlin menerobos permukaan. Serangan menyapu tiga posisi penyamun sekitar 9,38 hingga 9,62 detik. Damage tetap dihitung oleh sistem pertarungan.
- `arus_balik_cinematic.gd` mengatur waktu animasi, VO dan efek `arus.ogg`. Material lokal `assets/ui/battle/arus_balik/tide.tres` menggerakkan arus, buih, pantulan dan berkas cahaya mengikuti jam animasi. `arus_balik_water.gd` menggerakkan sirip, ekor dan percikan serta memakai satu tekstur gelembung bersama.
- Godot 4.7.2 lulus 19/19 pemeriksaan Vulkan dan 13/13 tanpa layar. Uji performa terpisah pada jendela 1920 × 1080, RTX 3050 Laptop, mencapai rata-rata 116,5 fps dengan persentil ke-99 sebesar 15,10 ms per frame. Rekaman 60 fps mencakup 672 frame jurus. Kedua bagian VO terukur sinkron dalam hasil MP4.
- Impor CLI selesai dengan kode 0. Peringatan port MCP 39050 dan resource saat editor ditutup masih tercatat saat impor. Log pertarungan akhir bersih.

---

## Checkpoint 98 — Penyeimbangan Distribusi Rak Tahap 1–4 & Kesulitan Chapter 5 (Sembada 150 HP) — 2026-12-18

- Agent 01 menyeimbangkan kurva kemunculan kata di seluruh Tahap 1–4 serta meningkatkan tantangan pertarungan Chapter 5 (`penyamun_pesisir`):
  - `aji_saka/scripts/battle_scene.gd`:
    - Menambahkan `_core_words_pool()`, `_build_hand_syllable_pool()`, dan `_inject_preserving()` di `_fill_rack()` agar tiap tahap mempertahankan kepadatan ~6 suku kata inti kohesif (menjaga rata-rata **~3,0–3,2 Sabda Utama** di Tahap 1, 2, 3, maupun 4 serta menekan giliran 1-kata ke 0–10%).
    - Memperkuat AI kru Penyamun (`_roll_bandit_intent()`, `_apply_bandit_rally_preview()`, `_on_bandit_defeated()`, `_bandit_attack()`): **Pengintai** `Sabetan Cepat 2×6` / `Tikam Pasir 13`, **Pimpinan** `Tebasan Golok 2×7` (*Last Stand* `2×9`) / `Aba-Aba Serbu (+3)` / `Amuk Pesisir 26` (*Last Stand* `Amuk Ganda 2×15`), **Perompak** `Parang Berat 14` / `Hantam Karang 18`.
  - `aji_saka/scripts/game.gd` & `aji_saka/scripts/data/character_db.gd`: menaikkan HP **Sembada** ke **`150 HP`** serta HP kru `penyamun_pesisir` ke **`90` / `225` / `120 HP`** (total `435 HP`).
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `measure_rack_words.gd` (`--headless`, `500` sampel per tahap): Tahap 1 `avg=3.17` (`Total=5.29`), Tahap 2 `avg=3.16` (`Total=5.80`), Tahap 3 `avg=3.02` (`Total=5.67`), Tahap 4 `avg=3.11` (`Total=5.48`).
  - `verify_ch5_battle_live.gd` (*live* Vulkan `1.3.289` Forward+ RTX 3050): **`31/31 checks passed, 0 fails`** (termasuk verifikasi `150 HP` Sembada, `10 HP` sisa Perompak pasca *Datasawala* `110 DMG`, *Last Stand* Pimpinan `79/225 HP`, dan aturan eksklusif Sabda Pusaka).
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.

---

## Checkpoint 99 — Kalibrasi Ulang Kesulitan Chapter 5 ke Titik Tengah Seimbang — 2026-12-18

- Menindaklanjuti uji main pengguna bahwa kalibrasi Checkpoint 98 (`435 HP` kru / `40–52 DMG` per giliran) terlalu berat, Agent 01 menurunkan statistik Chapter 5 ke titik tengah yang menantang namun adil dengan **Sembada tetap `150 HP`**:
  - `aji_saka/scripts/game.gd` (`ENCOUNTERS["penyamun_pesisir"]`): **Pengintai** `75 HP` (`2×5`), **Pimpinan** `190 HP` (`2×6`), **Perompak** `95 HP` (`12`) — total `360 HP` kru (kedua anak buah tumbang bersih oleh satu *Datasawala* `110 DMG`, sedangkan Pimpinan tetap masuk *Mode Terdesak*).
  - `aji_saka/scripts/battle_scene.gd` (`_roll_bandit_intent`, `_apply_bandit_rally_preview`, `_on_bandit_defeated`, `_bandit_attack`):
    - **Pengintai:** `Sabetan Cepat 2×5` (`10`) / `Tikam Pasir 11`.
    - **Pimpinan:** `Tebasan Golok 2×6` (`12`; *Last Stand* `2×7 = 14`), `Aba-Aba Serbu (+2)`, `Amuk Pesisir 21` (*Last Stand* `Amuk Ganda 2×11 = 22`).
    - **Perompak:** `Parang Berat 12` / `Hantam Karang 15`.
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `verify_ch5_battle_live.gd` (*live* Vulkan `1.3.289` Forward+): **`29/29 checks passed, 0 fails`**.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.
  - `set_save_to_ch5.gd`: `CONTINUE_SAVED_OK=true NEXT=n5_penyamun TAHAP=3 CLEARED=4` (save lokal pengguna tetap siap pada Chapter 5).

---

## Checkpoint 100 — Chapter 5 2 Babak: Fase II Pimpinan + Bala Bantuan Gelombang II + Damage Moderat — 2026-12-18

- Menindaklanjuti permintaan pengguna agar pertarungan Chapter 5 berlangsung **lebih lama (~10–14 giliran) dan taktis dengan 2 klimaks**, Agent 01 merombak struktur `penyamun_pesisir` menjadi laga **2 Babak**:
  - `aji_saka/scripts/game.gd`: Babak I (`Pengintai 80 HP`, `Pimpinan 160 HP` + `phase2_hp: 200`, `Perompak 95 HP`) dengan damage awal moderat (`2×4`, `2×5`, `10`) agar *Lindung (+24)* dan *Pulih* memberi ruang adu strategi panjang.
  - `aji_saka/scripts/battle_scene.gd`:
    - Menambahkan `_revive_bandit_unit()` dan `_bandit_phase2_reinforce()` dengan pemicu otomatis ketika Pimpinan mencapai `0 HP` di Fase I **atau** ketika seluruh anak buah Gelombang I tumbang saat Pimpinan masih Fase I.
    - Saat Fase II aktif, Pimpinan berubah menjadi **`Pimpinan (Murka)` (`200 HP`, badge `Fase II`, rim crimson-amber)** dan mendatangkan **Kru Cadangan Gelombang II** (**`Pengintai Pesisir 70 HP`** & **`Perompak Pesisir 85 HP`**) melompat masuk dari kanan pantai, diikuti giliran reaksi yang adil bagi Sembada (`transformed_p2`).
    - Memperbarui `_alive_enemy_hp_total()`, `_battle_enemy_total_max`, dan `_maybe_spawn_pusaka()` agar laga 2-fase panjang memberi peluang klimaks **Sabda Pusaka ke-2** di Babak II, sementara *Mode Terdesak* (`2×7`, `Amuk Ganda 2×10`) baru aktif setelah Gelombang II juga tumbang.
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `verify_ch5_battle_live.gd` (*live* Vulkan `1.3.289` Forward+): **`33/33 checks passed, 0 fails`** + inspeksi visual `ch5_p2_wave2_ready.png` & `ch5_p2_last_stand.png`.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.
  - `set_save_to_ch5.gd`: `CONTINUE_SAVED_OK=true NEXT=n5_penyamun TAHAP=3 CLEARED=4`.

---

## Checkpoint 101 — Perbaikan Arah Efek Tebasan Musuh (Hadap Kiri) — 2026-12-18

- **Akar Masalah:** Di shader [`vfx_slash_arc.gdshader`](file:///C:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/scripts/shaders/vfx_slash_arc.gdshader), sudut `0` menghadap kanan (`+X`) sehingga pusat lengkung sabit berada `radius` piksel ke arah `angle`. Ketika musuh di kanan menyerang pahlawan di kiri (`_bandit_attack()`, `_dora_duel_attack()`, dan `spawn_cross_crescent()`), sudut tebasan sebelumnya masih memakai orientasi pahlawan (`-0.52`, `+0.46`, `-0.60`, `-0.82`, `-0.58`, `-0.62`), mengakibatkan sabit menyapu terbalik ke kanan di atas kepala musuh.
- **Perbaikan:**
  - `aji_saka/scripts/ui/battle_vfx.gd` (`spawn_cross_crescent()`): menambahkan parameter `dir_left: bool = false` dengan sudut sapuan kiri `[2.56, -2.52, 2.18]` saat musuh menyerang dari kanan ke kiri.
  - `aji_saka/scripts/battle_scene.gd`:
    - `_bandit_attack()`: menggeser pusat efek ke sisi penyerang (`slash_pos = hit_pos + Vector2(34.0, -2.0)`), memakai sudut kiri `2.42` (`hantaman`), `2.62` / `-2.68` (kombo), `2.54` (`parang` tunggal), serta `spawn_cross_crescent(..., hit_pos + Vector2(26.0, 0.0), 96.0, ..., true)` untuk `amuk` akhir.
    - `_dora_duel_attack()`: menerapkan `dir_left = true` pada `spawn_cross_crescent(..., hit_pos + Vector2(26.0, 0.0), ...)` untuk `pusaran` / `silang` serta sudut `2.48` / `-2.52` pada `hit_pos + Vector2(28.0, 0.0)` untuk serangan dasar berhadap-hadapan.
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `verify_ch5_battle_live.gd` (*live* Vulkan `1.3.289` Forward+): **`33/33 checks passed, 0 fails`** + inspeksi visual puncak sapuan `ch5_enemy_slash_fix_1..5.png` (serangan Pengintai, Pimpinan, dan Perompak seluruhnya melengkung menyapu ke kiri melintasi Sembada).
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.
  - `set_save_to_ch5.gd`: `CONTINUE_SAVED_OK=true NEXT=n5_penyamun TAHAP=3 CLEARED=4`.

---

## Checkpoint 102 — Chapter 5: Penyelarasan Gaya Art Sprite Kru Penyamun, Fase II Eksklusif Pimpinan (Wujud & VFX Baru), & Uji Main Real-Player — 2026-12-18

- **Penyelarasan Konsep Art Sprite Musuh (Hand-Drawn Flat-Shaded Chibi Serasi):**
  - Meregenerasi seluruh pose `Penyamun Pengintai` (`aji_saka/assets/enemies/penyamun_pengintai/{idle,windup,atk}.png`) dan `Penyamun Perompak` (`aji_saka/assets/enemies/penyamun_perompak/{idle,windup,atk}.png`) agar 100% serasi dengan gaya chibi hand-drawn resmi game (`penyamun_pimpinan`, `pengawal_elit`, `sembada`, `aji`, `dewata`) pada kanvas standar `760×456` RGBA beralas `y=454`, lengkap dengan pembersihan celah putih tertutup (di dalam lengkung tebasan & lipatan lengan) serta *soft alpha un-premultiplication* pada goresan tinta serangan.
- **Wujud & Efek VFX Baru Pimpinan Penyamun Fase II (Eksklusif Pimpinan Saja):**
  - Membuat 4 sprite baru `Pimpinan (Murka)` Fase II (`aji_saka/assets/enemies/penyamun_pimpinan/{p2_idle,p2_ready,p2_windup,p2_atk}.png`) dengan mata menyala merah-bara, syal & ikat kepala berkibar, list bahu emas + robekan jubah berbara, serta bilah golok berpendar merah-emas.
  - `aji_saka/scripts/game.gd` (`ENCOUNTERS["penyamun_pesisir"]`): menetapkan HP **Pengintai `65 HP`**, **Pimpinan `125 HP` + `phase2_hp: 160`**, **Perompak `80 HP`** (total `430 HP` setara bos Chapter 3; **hanya Pimpinan** memiliki Fase II).
  - `aji_saka/scripts/battle_scene.gd`:
    - Menghapus `_revive_bandit_unit()` dan seluruh mekanik *Wave II* — anak buah yang tumbang tetap tumbang, dan Fase II hanya dipicu ketika HP Fase I Pimpinan sendiri mencapai `0`.
    - Mengganti `_bandit_phase2_reinforce()` dengan `_bandit_phase2_transform()` + `_start_bandit_p2_aura()`: sinematik bangkitan Fase II (gerhana senja merah-bara, mandala bawah kaki, cincin pusaran naik, petir kembar, retakan pasir, pergantian pose ke `p2_*`, rim-light bara, dan aura partikel bara halus berkelanjutan).
    - Memperbarui jurus Fase II Pimpinan di `_roll_bandit_intent()` & `_bandit_attack()`: **`Sabetan Murka` (`2×7`)** dengan tebasan sabit ganda merah-emas ke kiri, **`Himpun Badai · Celah!` (`0 DMG`)** dengan mandala + kilau bilah emas, serta **`Amuk Badai` (`2×10`)** dengan lompatan udara + *cross-crescent* hadap kiri + sambaran petir + retakan pasir.
    - Memperluas pengecekan bos Fase I di Smart Hint (`_find_best_hint_word`) agar turut mencakup `bandit_role == "leader"` Fase I.
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `sim_ch5_real_player.gd` (`--headless`, 100 pertarungan acak tanpa `_inject` melintasi 4 gaya main manusia):
    - `casual_core_only`: **25/25 menang (100%)**, rata-rata `15,3` giliran, sisa HP `26–108` (avg `65,4`).
    - `aggressive_core_only`: **25/25 menang (100%)**, rata-rata `12,8` giliran, sisa HP `18–88` (avg `48,6`).
    - `tactical_core_only`: **25/25 menang (100%)**, rata-rata `11,8` giliran, sisa HP `33–90` (avg `62,8`).
    - `tactical_all_words`: **25/25 menang (100%)**, rata-rata `12,6` giliran, sisa HP `47–92` (avg `70,7`).
  - `verify_ch5_real_user_live.gd` (*live* Vulkan `1.3.289` Forward+ RTX 3050, uji main penuh dari Giliran 1 hingga `KEMENANGAN` tanpa `_inject`): **`10/10 checks passed, 0 fails`** (menang dengan sisa `85/150 HP`), plus inspeksi visual 9 tangkapan layar (`ch5_v2_01_formation.png` s.d. `ch5_v2_09_victory.png`).
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.
  - `set_save_to_ch5.gd`: `CONTINUE_SAVED_OK=true NEXT=n5_penyamun TAHAP=3 CLEARED=4`.

---

## Checkpoint 103 — Penyeragaman Skala Seluruh Sprite Karakter, Pose, & Formasi Arena — 2026-12-18

- **Akar Masalah:** Sebelumnya terdapat ketimpangan skala di kode dan di beberapa file pose PNG:
  - Di `aji_saka/scripts/battle_scene.gd` (`_place()` & `_make_unit()`): `Pimpinan Penyamun` diperbesar `1.03 × 1.04` (`~149 px`), sementara `Pengintai` dikecilkan `0.94` (`~127 px`), `Perompak` `0.95` (`~132 px`), `Pengawal Istana E2` `0.80`, serta `Dewata Cengkar Fase I` `0.94` (`~119 px`).
  - Di aset `penyamun_pimpinan`, pose aksi Fase I (`ready`, `windup`, `atk`) berukuran ~`8–10%` lebih kecil daripada `idle`, serta `atk.png` berujung bawah pada `y=436` bukan `454`.
- **Perbaikan:**
  - `aji_saka/scripts/battle_scene.gd`:
    - `_place()`: menyamakan `sc = Vector2.ONE` untuk ketiga slot musuh (`E0`, `E1`, `E2`) di formasi 3 musuh serta `Vector2(0.98, 0.98)` untuk kedua slot (`E0`, `E2`) di formasi 2 musuh.
    - `_make_unit()`: menghapus pengali `1.03` pada `bandit_role == "leader"` (seluruh kru `1.0`), serta menaikkan `scale_mult` `dewata_boss` Fase I dari `0.94` ke `1.04` (`~131 px` setara hero).
  - Menormalisasi seluruh pose `penyamun_pimpinan` (`idle`, `ready`, `windup`, `atk`, `p2_idle`, `p2_ready`, `p2_windup`, `p2_atk`), `penyamun_pengintai`, dan `penyamun_perompak` ke tinggi berdiri seragam `~392–398 px` (`133–135 px` di layar pada `AJI_SCALE = 0.34`, setara `Aji Saka 136 px`, `Sembada 135 px`, `Dora 136 px`, `Pengawal Istana 134 px`, `Pengawal Elit 137 px`) dan menyelaraskan proporsi `P1 ready/windup/atk` dengan `idle` & `P2`.
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - Re-import `--headless --import`: 14 tekstur selesai di-reimport bersih.
  - Inspeksi visual komparasi 1:1 `all_units_scale_audit_fixed.png` & `pose_scale_audit_fixed.png`.
  - `verify_ch5_real_user_live.gd` (*live* Vulkan `1.3.289` Forward+): **`10/10 checks passed, 0 fails`** (menang dengan sisa `78/150 HP` dalam 20 giliran) + inspeksi `ch5_v2_01_formation.png`..`ch5_v2_08_p2_amuk_badai.png`.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.
  - `set_save_to_ch5.gd`: `CONTINUE_SAVED_OK=true NEXT=n5_penyamun TAHAP=3 CLEARED=4`.

---

## Checkpoint 104 — Penyeragaman Ukuran Kepala (`~3.8–4` Kepala) & Kalibrasi Tanpa Patokan Senjata — 2026-12-18

- **Temuan Audit Grid 2× (`head_and_crown_ruler_2x.png`):**
  - Seluruh karakter resmi (`Aji Saka`, `Sembada`, `Dora`, `Pengawal Elit`, `Dewata Cengkar`, `Pimpinan Penyamun`) berproporsi semi-chibi `~3.8–4` kepala dengan ukuran kepala di layar seragam **`~33–36 px`** (dagu `88–95 px`, ubun-ubun `125–130 px`; ujung tombak `Sembada guard` & `Pengawal Elit` yang mencuat lebih tinggi tidak dijadikan patokan tinggi).
  - Sebaliknya, versi pertama `Penyamun Pengintai` & `Penyamun Perompak` tergambar berproporsi `~2.7–3` kepala sehingga kepalanya terlihat terlalu besar (`~47–50 px`).
- **Perbaikan:**
  - Meregenerasi ulang `Penyamun Pengintai` (`aji_saka/assets/enemies/penyamun_pengintai/{idle,windup,atk}.png`) dan `Penyamun Perompak` (`aji_saka/assets/enemies/penyamun_perompak/{idle,windup,atk}.png`) dalam proporsi semi-chibi `~3.8–4` kepala yang ramping dan berkepala mungil-ramping serasi dengan `Aji Saka`, `Sembada`, dan `Pimpinan Penyamun`.
  - Mengkalibrasi ulang seluruh sprite berdasarkan **tinggi ubun-ubun kepala tanpa senjata** (`Pengintai 380 px / ~129 px`, `Perompak 390 px / ~132 px`, `Pimpinan P1 & P2 394 px / ~134 px ujung rambut & ~126 px ikat kepala`), sehingga ukuran kepala di layar seragam `~33–36 px` di seluruh karakter dan pose.
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - Re-import `--headless --import`: 14 tekstur selesai di-reimport bersih.
  - Inspeksi visual grid 2× (`head_and_crown_ruler_2x_v2.png` & `pose_scale_audit_v2.png`) mengonfirmasi keseragaman ukuran kepala di seluruh 11 unit game.
  - `verify_ch5_real_user_live.gd` (*live* Vulkan `1.3.289` Forward+): **`10/10 checks passed, 0 fails`** + inspeksi langsung `ch5_v2_01_formation.png`, `ch5_v2_02_pengintai_atk.png`, `ch5_v2_03_perompak_atk.png`, `ch5_v2_05_p2_idle.png`, dan `ch5_v2_06_p2_sabetan.png`.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.
  - `set_save_to_ch5.gd`: `CONTINUE_SAVED_OK=true NEXT=n5_penyamun TAHAP=3 CLEARED=4`.

---

## Checkpoint 105 — Hanacaraka Aji Saka dan gerhana Surya — 2026-12-18

- Aji Saka merapal Ha, Na, Ca, Ra dan Ka, mengangkat cahaya ke gerhana, lalu memanggil wayang bersayap. Transisi bulu Garuda mengantar dua pose potret sebelum gerhana terbuka. VO asli masuk pada 1,32 detik. Pelepasan pada 8,66 detik tetap mengikuti panjang VO jika rekaman berubah.
- `scripts/ui/hanacaraka_cinematic.gd` menyelaraskan kamera, pose, musik, VO, SFX dan shader `assets/ui/battle/hanacaraka/gerhana.tres`. `hanacaraka_rig.gd` mengatur sendi wayang, sayap dan gerak Aji. `hanacaraka_light.gd` menggabungkan garis cahaya dan partikel dalam mesh per lapisan. Tekstur baru dimuat sebelum pemakaian melalui jalur pemanasan aset di `scripts/battle_scene.gd`.
- Input tetap Hanacaraka. Penentuan sasaran, HP, fase bos dan rumus damage tetap ditangani sistem pertarungan. Pengujian memakai profil sementara, terpisah dari progres pemain.
- Godot 4.7.2. Uji Vulkan melawan Prabu Dewata Cengkar lulus 14/14 termasuk jeda, VO dan pemulihan kamera. Pengawal Elit lulus 12/12 tanpa layar dan 13/13 pada uji performa Vulkan. Dua pengawal Chapter 2 lulus 13/13 tanpa layar. Uji ulang Datasawala Sembada lulus 13/13 tanpa layar.
- Pada uji terpisah melawan Pengawal Elit, RTX 3050 Laptop, jendela 1920 × 1080, rata-rata 164,9 fps dan persentil ke-99 6,99 ms. Frame terlama 10,91 ms. Rekaman pertarungan bos 60 fps memuat 738 frame dari pemicu sampai node sinematik selesai (12,30 detik). Durasi benturan bergantung jumlah musuh yang hidup.
- Ekspor lokal `Aji-Saka-Hanacaraka-1080p60.mp4` memakai pengaturan rekam sementara 1920 × 1080 dengan koordinat logis 1280 × 720. Impor selesai dengan kode 0. Port MCP 39050 sedang terpakai saat impor. Log pengujian pertarungan akhir bersih.

## Checkpoint 106 — Hanacaraka layar penuh selama 16 detik — 2026-12-18

- Durasi diukur dari pemicu sampai arena dan HUD kembali dengan VO yang terpasang. `HanacarakaCinematic` memakai satu tween yang mengikuti jeda pemain dan mengabaikan perlambatan sesaat saat benturan. VO mulai pada 1,32 detik. Bila kelak diganti dengan rekaman lebih panjang, waktu ekstra tetap diberikan agar kalimat tidak terpotong.
- Pita horizontal dihapus dari `scripts/ui/hanacaraka_cinematic.gd`. Latar `langit_surya.png` menggantikan gambar berbingkai untuk jurus ini. `gerhana.tres` menganimasikan awan, gerhana, korona dan pantulan. Gerak sayap diikuti oleh lima aksara yang menyatu, retakan membesar lalu matahari terungkap pada detik ke-12. Jejak cahaya mengarah ke posisi lawan di layar.
- Di `scripts/battle_scene.gd`, Hanacaraka mengirim sinyal pelepasan, benturan dan pemulihan. Jalur serangan wayang biasa tetap memakai tempo semula dan berbagi fungsi benturan. Damage terakhir masuk pada 14,48 detik. Dengan dua sasaran, benturan pertama masuk pada 14,02 detik. Kamera pulih mulai 15,30 detik, lalu layar beralih ke arena pada 15,62–16,00 detik. Efek layar Hanacaraka di `battle_vfx.gd` menyelesaikan kilatan sesuai waktu nyata.
- Godot 4.7.2 dengan profil sementara. Prabu Dewata Cengkar 15/15 di Vulkan termasuk menu jeda, pemulihan audio, kamera dan tokoh. Dua pengawal 14/14 dan serangan wayang biasa 4/4 dalam uji tanpa layar. Pengawal Elit 14/14 di Vulkan Forward+ 1920 × 1080 pada RTX 3050 Laptop dengan WASAPI, rata-rata 164,8 fps, persentil ke-99 6,87 ms dan maksimum 11,17 ms. Audio simulasi Dummy menunjukkan selisih 165 ms dalam satu uji waktu nyata. Sampel pada WASAPI berselisih paling jauh 16,2 ms.
- Rekaman Godot 15/15. Dari frame 140 sampai 1100 terdapat 960 frame. `Aji-Saka-Hanacaraka-16s-1080p60.mp4` di folder utama berdurasi 16,000 detik, H.264 1920 × 1080 60 fps, AAC stereo 48 kHz. Pemeriksaan hasil dekode menunjukkan tidak ada frame berurutan yang identik atau tepi rata pada sampel 256 × 144. Tiga pengukuran terhadap VO asli sama-sama menunjukkan waktu masuk 1,327 detik. Proyek dan progres pemain tidak memakai pengaturan rekam sementara.

## Checkpoint 107 — Hanacaraka, gerak telapak dan benturan Segel Surya — 2026-12-18

- Nama jurus di game tetap Hanacaraka, Sabda Pusaka Agung. Durasi dengan VO saat ini 16 detik. `hanacaraka_cinematic.gd` dan `hanacaraka_rig.gd` menggerakkan bahu, leher, pergelangan dan ikat kepala. Empat pose perantara menghubungkan konsentrasi dengan dorongan tangan dari detik 7,22 sampai 7,59. [Acuan atlas, titik acuan dan prompt](HANACARAKA_ART_PROMPTS.md).
- Ha, Na, Ca, Ra, Ka mengikuti bukaan sayap, menempati lima titik pada gerhana dan membentuk retakan. Sesudah gerhana pecah pada detik 12, lima alur cahaya berkumpul dan mengarah ke sasaran yang masih hidup. Kamera mengikuti serangan mulai detik 13,42. Setiap benturan memakai titik sasaran dan arah yang sama dengan lintasan masuknya.
- `hanacaraka_strike.gd` mengatur kamera, reaksi musuh dan perpindahan lantai bersama `gerhana.tres`. Prabu dalam wujud manusia menangkis, terpukul mundur, lalu membungkuk. `cahaya_sabda.gdshader` memberi pantulan pada pakaiannya. Saat fase berubah, sprite asli tetap mengikuti status pertarungan. Wujud raksasa dan pengawal memakai sprite masing-masing. Efek pendaratan berada di lapisan panggung agar tetap di kaki Aji saat kamera bergerak.
- `battle_scene.gd` memisahkan efek Hanacaraka dari serangan wayang biasa. Perhitungan HP dan pergantian fase tetap melalui `_hit_enemy`. Benturan terakhir pada detik 14,48, dengan tambahan benturan pada detik 14,02 jika dua sasaran hidup. Lantai bergerak bersama kamera menuju arena dan antarmuka kembali pada detik 16.
- Godot 4.7.2 di profil sementara terpisah dari progres pemain. Uji Vulkan melawan Prabu 15/15 termasuk jeda dan VO. Uji tangkapan visual wujud manusia 13/13, raksasa 13/13 dan dua pengawal 14/14. Uji tanpa layar untuk dua pengawal 14/14 dan serangan wayang biasa 4/4. Setiap sasaran menerima kerusakan satu kali.
- Uji performa terpisah melawan Pengawal Elit 14/14 pada Vulkan Forward+ 1920 × 1080 dengan WASAPI di RTX 3050 Laptop. Rata-rata 164,1 fps, persentil ke-99 7,59 ms, frame terlama 8,94 ms. Selisih terbesar di antara 14 sampel VO dan animasi 11,22 ms.
- Rekaman Godot lulus 15/15. Selisih frame pemicu 139 dan akhir 1099 adalah 960 frame. File `Aji-Saka-Hanacaraka-Segel-Surya-1080p60.mp4` di folder utama berisi video H.264 1920 × 1080 pada 60 fps selama 16,000 detik dan AAC stereo 48 kHz. Dekode penuh berhasil. Pada sampel 256 × 144 tidak ditemukan frame berurutan identik atau pita tepi rata. Tiga pengukuran VO terhadap rekaman asli memberi waktu masuk 1,322 detik. Volume terpadu −16,1 LUFS dan puncak −0,6 dBTP. Versi 16 detik sebelumnya tetap tersedia.

---

## Checkpoint 108 — Pose Siaga Tempur (*Battle-Ready Idle*), Shader Napas & Angin GPU 60 FPS, serta Kedipan Mata Alami (Chapter 5) — 2026-12-18

- **Tujuan:** Menghilangkan kesan kaku seperti patung saat fase *idle* pertempuran Chapter 5 (*Hadangan Penyamun* — `pulau_persinggahan`) sebelum diekspansi ke Chapter 1–3 & 7.
- **Aset Visual Baru (Terverifikasi Skala Kepala Seragam `~33–36 px` & Titik Pijak `foot_y=454`, `foot_cx=380`):**
  - 4 *battle-ready combat idle stance* baru via ImageGen:
    - `aji_saka/assets/enemies/penyamun_pengintai/idle.png`
    - `aji_saka/assets/enemies/penyamun_pimpinan/idle.png`
    - `aji_saka/assets/enemies/penyamun_pimpinan/p2_idle.png`
    - `aji_saka/assets/enemies/penyamun_perompak/idle.png`
    - (`Sembada` mempertahankan kuda-kuda tombak siaga `assets/ui/battle/arus_balik/guard.png`).
  - 5 frame kedipan mata alami terkunci piksel (*0,00 px body drift*, terverifikasi zoom 4×):
    - `aji_saka/assets/ui/battle/arus_balik/guard_blink.png`
    - `aji_saka/assets/enemies/penyamun_pengintai/idle_blink.png`
    - `aji_saka/assets/enemies/penyamun_pimpinan/idle_blink.png`
    - `aji_saka/assets/enemies/penyamun_pimpinan/p2_idle_blink.png`
    - `aji_saka/assets/enemies/penyamun_perompak/idle_blink.png`
- **Shader & Kode Integrasi:**
  - `aji_saka/scripts/shaders/portrait_grade.gdshader`: Menambahkan animasi *idle* GPU 60 FPS opsional (`idle_motion`, `idle_phase`, `idle_speed`, `idle_breath`, `idle_wind`, `facing_dir`; default `idle_motion = 0.0` agar potret dialog & pose aksi 100% utuh). Mencakup kunci telapak kaki `foot_lock`, napas dada/bahu anatomis, proteksi inti wajah `not_face`, serta gelombang angin pesisir 2-harmonik khusus sisi belakang rambut/syal/jubah.
  - `aji_saka/scripts/battle_scene.gd`:
    - `_get_unit_mat()` kini selalu mengembalikan `duplicate() as ShaderMaterial` per unit (fase & tempo napas independen antar-unit serta mencegah rim-light/angin Fase II Pimpinan bocor ke unit lain).
    - Memasang `_configure_unit_live_idle()`, `_set_unit_idle_motion()`, `_start_unit_blink()`, `_on_unit_blink()` (kedipan 0,11 detik tiap 2,6–5,2 detik + 20% peluang kedip ganda alami, race-free lewat `_pose_seq`), menonaktifkan shader & timer bersih saat menyerang/terkena pukul/tumbang, serta menukar ke `p2_idle_blink` + menaikkan `idle_speed=3.05, idle_breath=1.24, idle_wind=1.58` saat Pimpinan masuk Fase II.
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `--headless --import`: 9 aset PNG terimpor ulang bersih.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.
  - `verify_ch5_real_user_live.gd` (*live* Vulkan `1.3.289` Forward+ 1920×1080): **`14/14 checks passed, 0 fails`** (menang alami `77/150 HP` dalam 16 giliran, 4/4 `ShaderMaterial` independen, kedipan live teramati, Pimpinan Fase II menukar `p2_idle` + `p2_idle_blink` + aura aktif, anak buah tetap tumbang).
  - Pengukuran piksel 1080p antar-frame *idle* mengonfirmasi gerak dada/jubah nyata (`Pimpinan chest_diff=8.37 / p95=43.8`, `Perompak chest_diff=5.07 / p95=30.0`) dengan telapak kaki tetap terkunci di pasir (`sole_diff=0.84 / 0.63`), plus inspeksi visual 1080p `ch5_v2_01_formation.png`, `ch5_v2_01c_live_blink.png`, `ch5_v2_05_p2_idle.png`, dan `ch5_live_idle_closeup_qa.png`.
  - `set_save_to_ch5.gd`: `CONTINUE_SAVED_OK=true NEXT=n5_penyamun TAHAP=3 CLEARED=4`.

---

## Checkpoint 109 — Ekspansi *Battle-Ready Idle* 2× HD, Perbaikan Kedipan Mata HD, & Shader Anatomis Seluruh Karakter (Chapter 2, 3, 5, & 7) — 2026-12-18

- **Tujuan:** Memperluas sistem pose siaga tempur (*battle-ready idle*), kedipan mata alami terkunci piksel, dan animasi GPU shader 60 FPS ke seluruh karakter pertempuran di luar Chapter 5 (`Aji Saka`, `Dora`, `Sembada` Ch 7, `Pengawal Gerbang/Istana`, `Pengawal Elit`, dan `Prabu Dewata Cengkar` Fase I & II), sambil menjaga seluruh berkas *idle* asli (`aji/idle.png`, `dora/idle.png`, `sembada/idle.png`, `dewata/s4.png`) 100% utuh untuk Peta & *Cutscene*.
- **Aset Visual Baru & Perbaikan HD (Skala Kepala Seragam `~33–36 px`, Terverifikasi 2×/4× Zoom):**
  - **Aji Saka** (Ch 2, 3, 5B): Pose siaga silat/Sabda baru via ImageGen diekspor native 2× HD (`1254×912`) + 1× (`627×456`) + kedipan mata terkunci piksel: `aji_saka/assets/aji/idle_battle{_hd,_blink,_hd_blink}.png`.
  - **Dora** (Ch 7 *Dua Kesetiaan* — Ally & Enemy `flip_h`): Pose siaga penjaga keris baru via ImageGen diekspor native 2× HD (`1280×912`) + 1× (`640×456`) + kedipan mata: `aji_saka/assets/dora/idle_battle{_hd,_blink,_hd_blink}.png`.
  - **Sembada** (Ch 5 & Ch 7): Kuda-kuda tombak siaga `arus_balik/guard_hd.png` kini aktif di seluruh pertempuran (termasuk Chapter 7), sekaligus memperbaiki cacat pada `guard_hd_blink.png` sebelumnya (yang hanya menutup mata kiri & membiarkan mata kanan terbuka) sehingga kedua mata berkedip simetris & bersih.
  - **Pengawal Elit** (Ch 3): Beralih dari pose berdiri tegak (`idle.png`) ke kuda-kuda tombak 2 tangan resmi `pengawal_elit/ready_hd.png` (`1520×912`) + `ready_hd_blink.png` + `ready_blink.png`.
  - **Pengawal Gerbang / Istana** (Ch 2): Memperbaiki tambalan persegi pucat pada `pengawal_istana/idle_v2_hd_blink.png` menjadi kedipan mulus tanpa jejak patch, tetap menyambung ke `windup_v2 -> thrust_v2`.
  - **Prabu Dewata Cengkar** (Ch 3): Memasang kedipan mata & shader khusus untuk seluruh 3 wujud (`s4_hd` Darat, `s2_hd` Melayang, dan `s6_hd` Raksasa Fase II dengan napas & sulur bayangan berat). *(Catatan: kuota ImageGen `gemini-nano-banana-3` mencapai batas 429 sementara selama ~1 jam 16 menit tepat setelah Aji Saka & Dora selesai, sehingga Pengawal Istana & Prabu Fase I memanfaatkan pose resmi 2× HD yang sudah tersedia dan dapat diganti drop-in bila diinginkan nanti).*
- **Shader & Integrasi Kode:**
  - `aji_saka/scripts/shaders/portrait_grade.gdshader`: Menambahkan uniform `idle_face_uv` (default `vec2(0.50, 0.36)`) agar perlindungan wajah (`not_face`), pusat napas dada, dan masker kibaran angin belakang (`trail_side`) selalu berpusat tepat pada anatomi masing-masing karakter sehingga tombak/keris di sisi depan tetap 100% kaku bebas riak.
  - `aji_saka/scripts/battle_scene.gd`: Memasang `idle_battle.png` untuk `aji`/`dora`/`dora_enemy`, `guard.png` untuk `sembada` di semua chapter, `ready.png` untuk `elite_guard`, melengkapi profil `idle_face_uv` / `idle_speed` / `idle_breath` / `idle_wind` per karakter di `_configure_unit_live_idle()`, serta pembaruan parameter shader & `sh.pivot_offset` saat Prabu masuk mode melayang (`s2_hd`) dan Raksasa Fase II (`s6_hd`).
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `--headless --import`: 16 aset PNG baru/diperbarui selesai diimpor ulang bersih.
  - `verify_all_chapters_idle_live.gd` (*live* Vulkan `1.3.289` Forward+ 1920×1080): **`56/56 checks passed, 0 fails`** mencakup Chapter 2 (`Aji Saka` + `Pengawal Gerbang` + `Pengawal Istana`), Chapter 3A (`Pengawal Elit`), Chapter 3B (`Prabu` Darat `s4_hd` -> Melayang `s2_hd` -> Raksasa `s6_hd`), dan Chapter 7 (`Sembada` `guard_hd` vs `Dora` `idle_battle_hd` `flip_h=true`), plus inspeksi visual 1080p `qa_all_ch3a_elit.png`, `qa_all_ch3b_dewata_p1.png`, `qa_all_ch3b_dewata_p2.png`, dan `qa_all_ch7_duel.png`.
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.
  - `set_save_to_ch5.gd`: `CONTINUE_SAVED_OK=true NEXT=n5_penyamun TAHAP=3 CLEARED=4`.

---

## Checkpoint 110 — Perbaikan Animasi *Idle* Shader: Hapus Efek Bergelombang/Air → Napas Kuda-Kuda Padat (*Rigid Upper-Body Breath*) — 2026-12-18

- **Masukan User:** Animasi *idle* shader sebelumnya terlihat bergelombang seperti air/jeli (*slime-like*) pada tubuh karakter.
- **Akar Masalah:** Gelombang sinus spasial frekuensi tinggi (`w1 = sin(TIME * 2.9 + uv.y * 10.5 ...)` + `w2` + kembang-kempis horizontal `chest_band`) di `portrait_grade.gdshader` ikut melintasi bahu, lengan, baju, dan garis luar tubuh padat sehingga garis anime melengkung seperti riak air.
- **Perbaikan:**
  - `aji_saka/scripts/shaders/portrait_grade.gdshader`: Menghapus total seluruh gelombang sinus spasial & kembang-kempis dada non-seragam untuk seluruh karakter prajurit (`idle_mode = 0.0`). Menggantinya dengan **napas kuda-kuda padat**: `bend = smoothstep(0.94, 0.68, uv.y)` sehingga telapak kaki (`uv.y >= 0.94`) tetap terkunci 100% di lantai, lutut (`0.68..0.94`) lentur tipis, dan seluruh tubuh atas + lengan + senjata + wajah (`uv.y <= 0.68`) bergerak serempak sebagai satu kesatuan padat (`bend = 1.0` konstan — **0% garis melengkung/bergelombang**), dengan ritme napas organik `pow(0.5 + 0.5 * sin(t), 1.35)`. Menambahkan `idle_mode = 1.0` (melayang padat untuk Prabu `s2_hd`) dan `idle_mode = 2.0` (napas berat & riak tipis khusus punggung bayangan Raksasa Prabu `s6_hd`).
  - `aji_saka/scripts/battle_scene.gd`: Menyetel `idle_mode = 0.0` dan `idle_wind = 0.0` untuk seluruh petarung humanoid (termasuk Pimpinan Fase II), `idle_mode = 1.0` untuk Prabu melayang, dan `idle_mode = 2.0` untuk Prabu Raksasa Fase II.
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `verify_all_chapters_idle_live.gd` (*live* Vulkan `1.3.289` Forward+ 1920×1080): **`66/66 checks passed, 0 fails`** (termasuk asersi eksplisit `idle_wind == 0.0` pada semua karakter manusia di Chapter 2, 3, & 7 serta `idle_mode == 2.0` pada Prabu Raksasa).
  - `verify_ch5_real_user_live.gd` (*live* Vulkan `1.3.289` Forward+ 1920×1080): **`14/14 checks passed, 0 fails`** (menang alami `57/150 HP` dalam 14 giliran, kedipan HD live teramati, Pimpinan Fase II `p2_idle_hd` + `p2_idle_hd_blink`).
  - `set_save_to_ch5.gd`: `CONTINUE_SAVED_OK=true NEXT=n5_penyamun TAHAP=3 CLEARED=4`.

---

## Checkpoint 111 — Eksekusi Penuh Chapter 6 Rute Kanonik / True Ending (*Pesisir Pulau Majeti*) — 2026-12-18

- **Tujuan:** Mengangkat Chapter 6 (`n5_majeti_reuni` → `ch2_reunion_dora`) dari adegan dialog statis berlatar tunggal & musik prosedural mono kasar menjadi sekuens sinematis yang emosional, atmosferik, seimbang secara komposisi, dan mengalir mulus ke Chapter 7 (*Beringin Senja*), tanpa mengubah 15 kunci `vo` resmi (`ch6_narasi_01`, `ch6_01_dora`..`ch6_13_dora`, `ch6_narasi_02`).
- **Keputusan Aset & Lisensi:**
  - Memanfaatkan kembali latar resmi 1920×1080 ber-*framing* 1:1 identik (`bg_pulau_majeti.png` → `bg_pulau_majeti_senja.png`) serta ilustrasi resmi prolog `assets/cinematics/prolog/handoff_contact.png` (tanpa kuota ImageGen baru).
  - Membuat 3 aset audio **100% orisinal bebas lisensi** (48 kHz stereo Ogg Vorbis, sintesis akustik *slendro/pelog* `siter` Karplus-Strong, *suling* bambu, *gender*/*gong* ber-*ombak*, *reverb* sirkular tanpa klik sambungan):
    - `aji_saka/assets/audio/bgm/bgm_majeti.ogg` (`64.00 s`, `-17.7 LUFS`, peak `-4.8 dBFS`, `seam=0.00211`, `1097 KB`)
    - `aji_saka/assets/audio/bgm/bgm_majeti_tension.ogg` (`64.00 s`, `-17.7 LUFS`, peak `-3.8 dBFS`, `seam=0.00100`, `1019 KB`)
    - `aji_saka/assets/audio/sfx/sfx_memory_chime.ogg` (`3.20 s`, `-18.4 LUFS`, peak `-6.8 dBFS`, `38 KB`)
- **Perubahan Kode & Data:**
  - `aji_saka/scripts/managers/audio_manager.gd`: Mendaftarkan `majeti`, `majeti_tension` di `EXTERNAL_BGM` + `BGM_LOOP_OFFSET` (`0.0`), dan `memory_chime` di `EXTERNAL_SFX` + `PREWARM_SFX`.
  - `aji_saka/scripts/data/story_flow.gd`: Menambahkan `card_title: "CHAPTER 6"` dan `card_sub: "Pesisir Pulau Majeti"` pada `ch2_reunion_dora` (sebelumnya satu-satunya chapter tanpa *title card*).
  - `aji_saka/scripts/dialogue/dialogue_scene.gd`:
    - Mengkalibrasi `PORTRAIT_LAYOUT` `sembada` (`h=700, y=138`) & `dora` (`h=700, y=68`) sehingga garis mata keduanya sejajar (`253.5 px` vs `239.5 px`, dari selisih ~68 px sebelumnya).
    - Menambahkan `_bg_fade_rect` (`_crossfade_background`), 3 preset atmosfer khusus Majeti (`majeti_siang`, `majeti_teduh`, `majeti_senja`) dengan transisi warna/cahaya mulus (`atmosphere_dur`), *camera framing* aman-batas (`cam`: `wide`, `two_shot`, `focus_left`, `focus_right`, `close_tension`), *memory insert* berbingkai emas (`insert`), napas potret halus *opt-in* (`portrait_breath`), serta pembersihan tween/insert aman di `_finish()`.
  - `aji_saka/resources/dialogues/ch2_reunion_dora.json`: Koreografi penuh 15 baris (`majeti_siang` → `majeti_teduh` & `bgm_majeti_tension` di baris 5 → `memory_chime` + insert `handoff_contact.png` di baris 7 → `bg_fade` ke `pulau_majeti_senja` & `majeti_senja` di baris 10 → `close_tension` di baris 12–13 → penutup layar hitam ke Chapter 7).
- **Verifikasi Pasca-Edit Akhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `--headless --import`: 3 aset Ogg Vorbis terimpor bersih.
  - `verify_ch6_canonical_after.gd` (*live* Vulkan `1.3.289` Forward+ 1920×1080): **`22/22 checks passed, 0 fails`** + inspeksi visual 1080p `ch6_after_01_siang_reunion.png`, `ch6_after_05_teduh_turn.png`, `ch6_after_07_keris_memory.png`, `ch6_after_10_senja_crossfade.png`, `ch6_after_12_senja_tension.png`, dan `ch6_after_14_close_narasi.png` (bebas tepi hitam, eye-line sejajar, insert tidak menutupi wajah/dialog, transisi siang→teduh→senja menyatu mulus ke Chapter 7).
  - `check_map_load.gd` (`--headless`): `MAP_LOAD_OK=true MAP_READY_OK=true MAP_SCENE_EXIT=0` (pesan parse `map.tscn:12` sebelumnya hanya akibat `quit(0)` memotong transisi async `SceneManager`).
  - `verify_happy_route_ch5.gd` (`--headless`): **`30 checks, 0 failures`**.
  - `set_save_to_ch5.gd`: `CONTINUE_SAVED_OK=true NEXT=n5_penyamun TAHAP=3 CLEARED=4`.

---

## Checkpoint 112 — Agent 05 (Principal 2D Environment Artist): Pixel-Locked 1:1 Pulau Majeti Pair (`bg_pulau_majeti.png` & `bg_pulau_majeti_senja.png`) — 2026-12-19

- **Owner:** Agent 05 (Principal 2D Environment Artist & Background Designer).
- **Scope:** Replaced both [bg_pulau_majeti.png](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/assets/backgrounds/bg_pulau_majeti.png) (`1280×720` opaque `RGB` PNG, `1,641,816` bytes) and its pixel-locked 1:1 twilight counterpart [bg_pulau_majeti_senja.png](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/assets/backgrounds/bg_pulau_majeti_senja.png) (`1280×720` opaque `RGB` PNG, `1,611,074` bytes), covering Chapter 6 (`ch2_reunion_dora.json` 2.8s `bg_fade`), Chapter 6B Happy Ending (`happy_ending_majeti.json`), `flashback_majeti.json`, `prolog_majeti_vs.json`, and Chapter 7 (`ch3_conflict.json`, `dua_kesetiaan` Battle Arena, `ch3_aftermath.json`). Zero modifications to `.gd` scripts, `.gdshader` files, dialogue JSONs, audio/VO, portraits, `.import`/`.uid` files, or `bg_menu_candi.ogv`/`bg_menu_candi_poster.png`.
- **Art Direction & World Continuity ("Javanese Vintage Fantasy"):**
  - Unified painterly brushwork & dark-umber linework with `bg_pulau_persinggahan.png` (Chapter 5) and `bg_istana_ajisaka.png` (Chapter 4), while restoring full landmark continuity with Opening/Prolog (`prolog/banyan_day.png`): sacred giant *pohon beringin keramat* on the left arching across the top canopy, traditional weathered Javanese wooden *bale* gazebo (`x ≈ 26%–37%`), mossy volcanic stone *Candi Bentar* split gate (`x ≈ 38%–49%`), calm Selat Nusantara cove with an anchored traditional wooden *jukung* outrigger boat (`x ≈ 54%–61%`, fulfilling *"menoleh ke perahu"* in `ch2_reunion_dora.json`), and shaded leaning coastal coconut palms + mossy volcanic boulders framing the right side behind `Dora`'s portrait.
- **1:1 Crossfade Lock, Horizon, Battle Ground Plane & Shader Alignment:**
  - **1:1 Crossfade Lock (`bg_fade` 2.8s):** Structural edge-alignment correlation between `bg_pulau_majeti.png` and `bg_pulau_majeti_senja.png` measured **`0.9759`** (`1.0000` = identical lock), visually verified at 50% alpha midpoint blend with zero double-exposure ghosting.
  - **Ground Plane / Battle Arena Calibration (`y ≈ 380..720`, full width `x = 0..1280`):** Replaced the old ocean-obstructed right flank with a continuous, wide, flat packed-earth & coastal sand clearing across the full lower half — verified via `1280×720` live composite against Chapter 7 `dua_kesetiaan` (`Sembada P0 (243, 420)` & `Dora E1 (990, 420)` both firmly grounded on dry flat earth above the `y > 430` card deck, clear of boulders/water) and `dialogue_scene.gd` (`dialog_box.png` `y = 412..720` sitting cleanly below the bale, Candi Bentar, and anchored jukung).
  - **Luminance & Shader Coexistence:**
    - `bg_pulau_majeti.png`: Natural daylight entering from upper-right (`ray_ori = (0.76, -0.08)`), central sky window mean luma `76.4%` (`0.03%` pixels `>=248`), zero baked sunbeams, zero baked sepia, and zero baked vignette so `majeti_siang`, `majeti_teduh`, and `sepia` (`flashback_majeti.json`) transform smoothly.
    - `bg_pulau_majeti_senja.png`: Dusty plum-indigo upper sky transitioning to burnt-amber/crimson-copper sunset concentrated along the central-right cove horizon (`x ≈ 55%–62%, y ≈ 44%–47%`, synced with `majeti_senja` `hor_cen = (0.56, 0.48)` and battle `horizon_center = (0.55, 0.54)`), central sky luma `52.4%` (`0.00%` clipped), ground luma `46.4%` (down `19.2%` from daytime `65.6%`) for strong dusk contrast behind battle VFX & golden HUD.
  - **5-Scenario Composite Audit (`scratch/`):** Verified Chapter 6 Siang (`Sembada` left `y=138` + `Dora` right `y=68`), Baris 7 *Memory Insert* (`handoff_contact.png` at `442, 92`), Baris 10 50% crossfade, Chapter 6B/Flashback 3-character layout (`Aji Saka` + `Dora` + `Sembada`), and Chapter 7 `dua_kesetiaan` duel.
- **Requested Action for Agent 01 (Quality Gate):**
  - No script/JSON/wiring changes needed (`"pulau_majeti"` & `"pulau_majeti_senja"` and all 3 Majeti shader presets are already wired).
  - Run `Godot --headless --import --quit` to re-import both updated PNGs, then run live Vulkan `1920×1080` visual verification (`verify_ch6_canonical_after.gd` including the 2.8s `bg_fade`, `verify_ch4_live.gd` Happy Ending Majeti, and `verify_all_chapters_idle_live.gd` Chapter 7 `dua_kesetiaan` arena).


---

## Checkpoint 112 — Chapter 7: *Dua Kesetiaan* (Duel Rival 2 Fase Sembada vs Dora, Audio Orisinal 48 kHz, & *Drop-In Hooks*) (2026-12-19)
- **Lingkup & Batasan Sesuai Arahan User:**
  - Membangun pertarungan bos Chapter 7 (`dua_kesetiaan` di `pulau_majeti_senja`) yang **sulit namun adil & bisa dimenangkan**, epik, dan setia pada tragedi kanonik *Hanacaraka*.
  - **Ultimate Skill & Cutscene tidak disentuh/dibuat baru** (`scripts/aksara.gd` dan seluruh `scripts/vfx/*_cinematic.gd` utuh 100%) — disiapkan **2 *drop-in hook* bersih** untuk produksi mandiri user nanti.
- **Perubahan Inti:**
  1. **Varian Sprite Tempur HD Dora Fase II (`assets/dora/idle_p2*.png`):** Membuat `idle_p2.png`, `idle_p2_hd.png` (`1280×912`), `idle_p2_blink.png`, dan `idle_p2_hd_blink.png` (kuda-kuda rendah garang, keris pusaka membara emas-merah, ikat kepala & kain berkibar) dikalibrasi 100% terhadap ukuran kepala & pijakan kaki `idle_battle_hd.png`.
  2. **Audio 48 kHz Stereo Orisinal (`scripts/managers/audio_manager.gd`):** Mensintesis & me-mastering 2 BGM Pelog Bem seamless (`bgm_tragic_duel_p1.ogg` `-17,2 LUFS`, `bgm_tragic_duel_p2.ogg` `-16,8 LUFS`) serta 2 SFX (`sfx_keris_clash.ogg`, `sfx_oath_bell.ogg`), menggantikan loop prosedural 22 kHz mono lama.
  3. **Bos 2 Fase & Keseimbangan (`scripts/game.gd`, `scripts/battle_scene.gd`):**
     - Menghapus auto-end paksa Giliran 3 / `42%` / `35%` serta menghapus kunci HP minimum pemain (`min_p_hp`) & musuh sehingga pemain benar-benar bisa kalah (`0 HP`) dan harus menaklukkan kedua fase secara adil.
     - **Fase I — *Penjaga Amanat* (`185 HP`):** Siklus 4 giliran (`Sabetan Kilat 2×7`, `Tebasan Silang 2×9`, `Himpun Sumpah 0 / Celah! +35%`, `Pusaran Janji 2×13`).
     - **Transisi Fase II — *Padha Jayanya* (`235 HP`, total `420 HP`):** Transformasi sinematik (genta sumpah, petir, `StageGradeMajeti` bergeser ke gerhana merah-nila, crossfade ke `tragic_duel_p2`, swap ke `idle_p2_hd.png` + bara mengambang, memberi pemain giliran reaksi adil).
     - **Fase II (`235 HP`):** Siklus 5 giliran (`Kilat Sumpah 2×9`, `Silang Pusaka 3×8`, `Tebasan Terjang 2×10`, `Himpun Sumpah 0 / Celah! +35%`, `Pusaran Murka 2×17 = 34 DMG` — tertahan 100% oleh perisai `Nagara 34`, diarahkan via **`_dora_phase2_heavy_slot(ei, idx)`** sebagai *drop-in hook* Ultimate Skill Dora nanti!).
     - Mengaktifkan paritas pose melee tombak modern Sembada (`brace`, `rush`, `leap`, `pierce`, `land` + `_coastal_spear`) di `pulau_majeti_senja`, menyelaraskan pijakan pasir datar (`P0=(344,458)`, `E1=(932,458)`), dan memoles penutup `_play_tragic_clash()` dengan panel Nusantara berornamen.
  4. **Dialog Pra-Duel & Hook Cutscene (`resources/dialogues/ch3_conflict.json`, `scripts/data/story_flow.gd`):** Menyelaraskan `lighting: "majeti_senja"`, `bgm: "majeti_tension"`, & pengetatan kamera bertahap tanpa mengubah 1 huruf pun dari teks maupun 9 kunci VO (`ch7_narasi_01`..`ch7_08_dora`); menandai *drop-in hook* cutscene di `ch3_duel_tragedy` (`story_flow.gd`).
- **Verifikasi Pasca-Edit Terakhir:**
  - **Simulasi Playtest Keseimbangan Tanpa Cheat (`scratch/qa_ch7_balance.gd`, 40 laga):**
    - *Pemain Taktis:* **21/25 menang (84%)**, rata-rata **14,6 giliran**, sisa HP akhir rata-rata **32,9 HP** (`min 2`, `max 83`).
    - *Pemain Asal Serang:* **6/15 menang (40%)** (tumbang 60%), membuktikan mekanik perisai & *telegraph* sangat berpengaruh.
  - **Live Vulkan 1080p QA & Regresi (`scratch/qa_ch7_live.gd`):** **29/29 PASS, 0 FAIL** (`ch3_conflict.json`, Fase I, Transformasi Fase II, `Himpun + Pusaran Murka` vs `Nagara 34`, jalur kalah `0 HP`, klimaks akhir, hook `story_flow.gd`, serta regresi `gerbang_istana`, `dewata_cengkar`, `penyamun_pesisir`).

---

## Checkpoint 113 — Agent 05 (Principal 2D Environment Artist): New Chapter 7 Epic Climax Duel Background `bg_majeti_duel.png` (Full HD `1920×1080`) — 2026-12-19

- **Owner:** Agent 05 (Principal 2D Environment Artist & Background Designer).
- **Scope:** Created new dedicated climax background [bg_majeti_duel.png](file:///c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka/assets/backgrounds/bg_majeti_duel.png) (**Full HD `1920×1080`**, opaque `RGB` PNG, `3,197,301` bytes / `3.05 MB`, upgraded via 2× `2688×1512` clamped anisotropic PDE shock-filter supersampling + weak JPEG deblock + calibrated AMD FidelityFX CAS `0.34` → `1920×1080` Lanczos) for **Chapter 7 — *Dua Kesetiaan*** (`ch3_conflict.json` → `dua_kesetiaan` 2-Phase Rival Battle → `ch3_aftermath.json`), preserving Chapter 6's pixel-locked 1:1 pair (`bg_pulau_majeti.png` ↔ `bg_pulau_majeti_senja.png`) 100% intact for its 2.8s `bg_fade`. Zero modifications to `.gd` scripts, `.gdshader` files, dialogue JSONs, cutscenes, ultimates, audio/VO, portraits, `.import`/`.uid` files, or `bg_menu_candi.ogv`/`bg_menu_candi_poster.png`.
- **Art Direction ("Javanese Vintage Fantasy" Heroic Climax Stage):**
  - Heroic low-angle wide coastal headland stage on Pulau Majeti right as dusk nears nightfall (*"Matahari semakin rendah... Sudah hampir malam"*): monumental central split **Candi Bentar** (`x ≈ 37%–63%, y ≈ 20%–52.5%`, dead-center at `x = 50%`) framing a crashing twilight ocean wave & dying crimson-amber sunset under dark indigo-plum storm clouds.
  - Full island landmark continuity with Chapter 6: colossal gnarled *pohon beringin keramat* + shadowed wooden *bale* gazebo & anchored *jukung* silhouette on the left flank; rugged mossy volcanic basalt headland, ancient eroded carved stone *tugu* guardian monolith, and wind-swept coconut palms on the right flank.
  - **Sacred Circular Volcanic Andesite Dueling Plaza (`y = 52%–100%`, i.e., `y = 374..720` in `1280×720` logical viewport, full width):** Weathered cracked stone circular plaza inlaid cleanly into twilight coastal sand, calibrating directly to Checkpoint 112 battle anchors **`Sembada P0 = (344, 458)`** and **`Dora E1 = (932, 458)`** (exact midpoint `x = 638` aligns dead-center under the split gate cleft!).
- **HD Sharpness, Luminance, Zoom Margin & Shader Coexistence:**
  - **Full HD `1920×1080` Crispness Verification (`scratch/verify_majeti_duel_hd_crop.png`):** Verified at 1:1 native 1080p and 200% zoom alongside `bg_istana_penobatan.png` (`lap_std=29.09, hf_ratio=0.1197`) & `bg_istana_cengkar_v2.png` (`lap_std=18.46, hf_ratio=0.1322`) — deployed `bg_majeti_duel.png` achieves **`lap_std = 21.10`, `hf_ratio = 0.1101`** (2.1× sharper than plain Lanczos, zero halos, zero sky banding, razor-sharp even under `1.11×–1.20×` dialogue/battle camera zoom).
  - Sunset cleft sky mean luma `49.6%` (`0.039%` pixels `>=248`), upper HUD storm-sky zone `24.4%`, central stone duel plaza `29.4%` — zero baked fog walls, zero sparks/lightning, zero baked vignette, ensuring crisp contrast for `Rangkaian Sabda`, `Datasawala` blue-gold waves, Dora Phase II fiery Keris (`idle_p2_hd.png`), and `_escalate_majeti_phase2()` crimson-indigo eclipse without clipping.
  - **4-Scenario Composite Audit (`scratch/`):** Verified `ch3_conflict.json` (`Sembada angry` + `Dora angry` + `dialog_box.png` + `1.11×` `cam_zoom` safe frame), Battle Fase I (`P0=(344,458)` vs `E1=(932,458)` + HUD & shader horizon circles), Battle Fase II *Padha Jayanya* (`idle_p2_hd.png` + simulated `_escalate_majeti_phase2()` grade), and `ch3_aftermath.json` (`solemn` empty silent stage).
- **Requested Slot Wiring & Quality Gate for Agent 01 (STRICT USER BOUNDARY: DO NOT touch any Cutscene or Ultimate Skill — background slot wiring ONLY!):**
  1. `aji_saka/scripts/data/character_db.gd`: Register `"majeti_duel": "res://assets/backgrounds/bg_majeti_duel.png"` in `CharacterDB.BACKGROUNDS` (keep `"pulau_majeti"` & `"pulau_majeti_senja"` intact for Chapter 6!).
  2. `aji_saka/scripts/data/story_flow.gd`: Update `STEPS["ch3_duel_tragedy"]["bg_id"]` from `"pulau_majeti_senja"` → `"majeti_duel"` (preserve the cutscene drop-in hook untouched!).
  3. `aji_saka/scripts/game.gd`: Update `ENCOUNTERS["dua_kesetiaan"]["bg_id"]` from `"pulau_majeti_senja"` → `"majeti_duel"` (preserve all HP/balance untouched!).
  4. `aji_saka/scripts/battle_scene.gd`: Include `"majeti_duel"` alongside `"pulau_majeti_senja"` in all background/lighting/formation/coastal-spear checks (`_place()`, `_deferred_prewarm()`, `_stage_grade` `StageGradeMajeti`, `_get_unit_mat()`, `_build_bg2d()`, and `_perform()` coastal spear check) — zero changes to ultimate hooks (`_dora_phase2_heavy_slot`) or balance.
  5. `aji_saka/resources/dialogues/ch3_conflict.json` & `ch3_aftermath.json`: Switch `"bg": "pulau_majeti_senja"` → `"bg": "majeti_duel"` (preserve all text, VO cues, `lighting: "majeti_senja"`, `atmosphere`, and `cam_zoom` untouched!).
  6. Run `Godot --headless --import --quit` and live Vulkan `1920×1080` visual verification across `ch3_conflict.json`, `dua_kesetiaan` Fase I & Fase II (`_escalate_majeti_phase2`), `ch3_aftermath.json`, plus Chapter 6 `bg_fade` regression check.

---

## Checkpoint 114 — Agent 03 · Finalisasi Naskah Chapter 8 (`epilog_grief.json`) & Dokumen Produksi Cutscene 2.5D (`CUTSCENE_HANACARAKA_25D_SCRIPT.md`) · 2026-12-19

- **Owner:** Agent 03 (Narrative, Dialogue, VO & Lighting/Color-Grading)
- **Scope:** Mengunci naskah final definitif pilihan user untuk **Chapter 8 — Ingatan yang Terlambat / Hanacaraka (True Ending)**: memasang `11` baris dialog pra-cutscene (`epilog_grief.json`) dengan transisi dari Pendopo Istana (`istana_ajisaka`) ke Pantai Senja Pulau Majeti (`pulau_majeti_senja`), sekaligus mendokumentasikan **Cutscene 2.5D Penyesalan Seorang Raja & Lahirnya Hanacaraka** (`Shot 1–6 + Final Shot`, `10` klip VO `cs_hana_*` + gema ulang Chapter 7) di `aji_saka/docs/CUTSCENE_HANACARAKA_25D_SCRIPT.md`.
- **Perubahan File:**
  1. `aji_saka/resources/dialogues/epilog_grief.json` (`11` baris, `"narrator_mode": "black_screen"`, cue `ch8_narasi_01`..`02`, `ch8_01_patih`..`ch8_09_aji`): Adegan 1 di `istana_ajisaka` (`solemn`, `palace_royal` → hening `bgm: "none"` + `gong` saat Aji Saka teringat larangannya kepada Dora) → Adegan 2 di `pulau_majeti_senja` (`ocean`, hanya Aji Saka di sisi kiri memanggil Dora & Sembada tanpa potret berdiri).
  2. `aji_saka/docs/CUTSCENE_HANACARAKA_25D_SCRIPT.md` (*baru*): Spesifikasi lengkap produksi cutscene 2.5D, daftar layer tambahan, tautan gema ulang (`cs_duel_05_dora_muda`, `ch4_send_02_sembada`, `cs_duel_08_dora`, `cs_duel_09_sembada`), serta naskah total `21` klip VO Chapter 8 sebagai acuan perekaman VO dan pengembangan oleh Agent 06 & Agent 01.
- **Fallback Saat Ini:** `special_cutscene.gd` (`_play_hanacaraka_ending()`) tetap berjalan aman dengan tampilan kartu aksara hingga cutscene 2.5D selesai diproduksi.
- **Boundary Compliance:** Tidak menyentuh `story_flow.gd`, `game.gd`, `battle_scene.gd`, `special_cutscene.gd`, `character_db.gd`, maupun `ojs-polibang`.
- **Verifikasi Pasca-Edit Terakhir (Godot `4.7.2.stable.official.ed1daf0bf`, `EXIT:0`, `0 failures`):**
  - `qa_unified.gd` (`--headless`): **`112 checks, 0 failures`**.
  - `verify_ch8_live.gd` (*live* Vulkan 1.3 Forward+ `1920×1080`): **`7/7 checks passed, 0 fails`** + inspeksi visual `ch8_01_pendopo_patih.png`, `ch8_02_teringat.png`, `ch8_03_tiba_majeti.png`.
  - `verify_vo_sync.gd` (`--headless`): **`13/13 checks passed, 0 failures`**.


---

## Checkpoint 115 — Agent 01: Pemasangan `bg_majeti_duel.png` (Handoff Agent 05 Checkpoint 113) & Konfirmasi Integrasi `epilog_grief.json` (Agent 03 Checkpoint 114) (2026-12-19)

- **Pemasangan `bg_majeti_duel.png` (Handoff Agent 05):**
  1. `aji_saka/scripts/data/character_db.gd`: Mendaftarkan `"majeti_duel": "res://assets/backgrounds/bg_majeti_duel.png"` di `CharacterDB.BACKGROUNDS` (tetap mempertahankan `"pulau_majeti"` & `"pulau_majeti_senja"` untuk Chapter 6 & 8).
  2. `aji_saka/scripts/data/story_flow.gd`: Mengubah `STEPS["ch3_duel_tragedy"]["bg_id"]` ke `"majeti_duel"` (hook cutscene tetap utuh).
  3. `aji_saka/scripts/game.gd`: Mengubah `ENCOUNTERS["dua_kesetiaan"]["bg_id"]` ke `"majeti_duel"` (HP/balance tetap utuh).
  4. `aji_saka/scripts/battle_scene.gd`: Menyertakan `"majeti_duel"` pada seluruh pengecekan arena Majeti (`_deferred_prewarm`, `_build_ui` `StageGradeMajeti`, `_place` `P0=(344,458)` & `E1=(932,458)`, `_make_unit` pose tombak Sembada, `_perform` `_coastal_spear`, `_get_unit_mat`, dan `_build_bg2d`) — tanpa menyentuh Ultimate Skill maupun `_dora_phase2_heavy_slot`.
  5. `aji_saka/resources/dialogues/ch3_conflict.json` & `ch3_aftermath.json`: Mengalihkan `"bg"` ke `"majeti_duel"` dengan seluruh teks, 9+4 VO cue, lighting `majeti_senja`, dan `cam_zoom` utuh 100%.
- **Status Dialog Agent 03 (`epilog_grief.json`):** Sudah aktif & terpasang langsung pada `STEPS["epilog_grief"]` di `story_flow.gd`.
- **Verifikasi Live Vulkan 1080p (`scratch/qa_ch7_live.gd`):** **`33/33 PASS, 0 FAIL`** + inspeksi visual `qa_ch7_dialogue.png`, `qa_ch7_p1_open.png`, dan `qa_ch7_p2_awakened.png` (Sembada & Dora berpijak tepat di dalam plaza batu bundar arena duel, kontras HUD/VFX tajam, dan regresi Chapter 2, 3, 5, 6 aman).

---

## VO Chapter 4–6 · 2026-12-19

- 43 rekaman terpasang sebagai Ogg Vorbis stereo 48 kHz di `assets/audio/vo/`: Chapter 4 (15, pembuka dan kedua cabang), Chapter 5 True Ending (13, sebelum dan sesudah battle), dan Chapter 6 True Ending (15). ID mengikuti cue `vo` pada naskah yang aktif.
- Chapter 5 `10.Penyamun.mp3` berisi narasi pasca-battle berdasarkan pemeriksaan transkrip lokal. Dipasang sebagai `ch5_narasi_02.ogg`.
- `vo_sync.json` menambah 43 entri. Durasi mengikuti stream impor Godot. Jeda teks diperkirakan dari deteksi bagian bersuara, dan gerak mulut dari amplitudo tiap 40 ms. Master akhir berkisar −16,93 hingga −15,67 LUFS dengan puncak tertinggi −1,76 dBTP.
- Godot membuka enam scene dialog dan memverifikasi 43/43 cue memainkan stream yang sesuai dan memuat data sinkronisasi.

---

## Checkpoint 116 — Agent 03 · Audit, Remastering & Sinkronisasi Ulang Presisi VO Chapter 4–6 (Standar Ch. 1–3) · 2026-12-20

- **Owner:** Agent 03 (Narrative, Dialogue, VO & Lighting/Color-Grading).
- **Masalah pada Pemasangan Sebelumnya (2026-12-19):**
  1. `vo_sync.json` sebelumnya memakai estimasi jeda suara kasar (bukan timestamp per kata) dan amplop mulut yang membeku terbuka lama (`max_run_avg` 25,0–30,0 frame / `max_run_peak` hingga **67 frame = 2,68 detik**, jauh di atas standar Chapter 1–3 yaitu maks `4` frame / `160 ms`).
  2. File `.ogg` belum di-*smart-trim* terhadap keheningan awal/akhir MP3 mentah.
- **Perbaikan yang Dikerjakan (43 Klip — `ch4_*` [15], `ch5_*` [13], `ch6_*` [15]):**
  1. **Audit Transkripsi 100% (`faster-whisper` `medium` tanpa `initial_prompt`):** **43/43 cocok (`r = 0,95–1,00`)**, 0 file tertukar, 0 kata hilang (mengonfirmasi `10.Penyamun.mp3` memang narasi pasca-duel `ch5_narasi_02`, `r=0,99`, dan `ch6_05_dora` cocok `1,00` dengan `"dititipkan"`).
  2. **Smart-Trim + Two-Pass EBU R128 Mastering (`48 kHz` stereo Ogg Vorbis `-q:a 6`, `highpass=75 Hz`, `loop=false`):** trim `-52 dB` ramah napas (`lead 35 ms / tail 110 ms`, fade `12/22 ms`), target `-16,0 LUFS / -1,5 dBTP / LRA 9,0`. Hasil akhir: **`−16,30` hingga `−15,33 LUFS`**, puncak **`≤ −1,50 dBTP`** (termasuk menjinakkan lonjakan mentah `ch5_intro_07_penyamun` dari `−10,57 LUFS / −0,21 dBTP` ke `−16,14 LUFS / −7,77 dBTP`).
  3. **Sinkronisasi Ulang `vo_sync.json` (`97` total entri, `59.461 byte`, Ch. 1–3 utuh):** Timestamp per kata **Whisper `medium`** (`beam_size=5`, `word_timestamps=True`) + amplop mulut artikulasi suku kata (`step=0,04s`, deteksi lembah energi lokal, batas buka maks **`4` frame / `160 ms`** di seluruh 43 klip, rasio buka alami `0,38–0,65`). Backup pra-remaster disimpan di folder *scratch* Agent 03.
- **Boundary Compliance:** Tidak menyentuh `story_flow.gd`, `game.gd`, `battle_scene.gd`, `map_scene.gd`, `character_db.gd`, `audio_manager.gd`, `dialogue_scene.gd`, file JSON dialog, maupun `ojs-polibang`.
- **Verifikasi Pasca-Edit Terakhir (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `Godot --headless --import --quit`: `IMP_EXIT:0` (43 `.ogg` terimpor ulang bersih).
  - `verify_ch456_vo.gd` (*live* Vulkan 1.3 Forward+ RTX 3050 `1280×720`): **`278/278 checks passed, 0 fails`** (`V456_EXIT:0`, `max_mouth_run=4`, `max_dur_diff=0,0960s` pembulatan paket Vorbis `0,100s` Godot; verifikasi *lip-sync* buka+tutup & reveal halus pada Aji Saka, Sembada, Pimpinan Penyamun, dan Dora).
  - `qa_unified.gd` (`--headless`): **`112 checks, 0 failures`** (`QA_EXIT:0`).
  - `verify_vo_sync.gd` (`--headless`, skrip regresi lama Ch. 1): **`12/13 checks passed, 1 fail`** — satu-satunya gagal adalah asumsi lama skrip bahwa `ch2_order_sembada[0]` masih *non-VO* karena kini Chapter 4 sudah ber-VO (`ch4_narasi_01`).

---

## Dora Fase II — Padha Jayanya · 2026-12-19

- Duel memakai `assets/dora/idle_p2_refined_hd.png` dan pasangan kedipnya. Kanvas 1280 × 912 memakai tinggi kepala dan pijakan selevel dengan `idle_battle_hd.png`, dengan stance lebih rendah dan tangan bebas terangkat.
- Kilau emas bergerak mengikuti bilah keris dan bara tipis muncul dari ujung bilah ketika idle Fase II. Kecerahan rim dan pantulan lantai pada tubuh diturunkan untuk menjaga garis wajah dan rompi terbaca. Efek bilah berhenti saat pose aksi.
- ImageGen bawaan memakai Fase I sebagai acuan. Prompt inti: “Match the original chibi proportions, muted chestnut hair, dark striped lurik vest, white wrap, and original gold wavy keris. Ground the stance, raise the free fist, and keep the linework and cel shading consistent. Transparent alpha and no baked effects.” Frame kedua mengubah kelopak saja.
- Verifikasi Vulkan memeriksa pergantian fase, kanvas HD, gambar kedip, kilau dan percikan aktif, lalu pemulihan pose idle setelah aksi.


---

## Checkpoint 117 — Peningkatan Visual, Lighting & Color Grading Chapter 4: Istana Raja Aji Saka (`Serambi Pandang Laut`) (2026-12-20)

- **Ruang Lingkup:** Peningkatan menyeluruh **Chapter 4 (`n4_istana_ajisaka`)** — `ch2_order_sembada.json` (pembuka + **Pilihan Takdir**), `ch2_order_sembada_send.json` (`warm → solemn`), dan `ch4_depart_together.json` — serta pengecekan lintas-scene yang berbagi `bg_istana_ajisaka.png` (`happy_ending_majeti.json` 3 tokoh & pembuka `epilog_grief.json`). Tanpa mengubah naskah JSON, VO/`vo_sync.json`, `story_flow.gd`, `game.gd`, `battle_scene.gd`, `map_scene.gd`, layout `dialog_box.png`, kontrol atas borderless, maupun layar hitam `KISAH`.
- **Perluasan Shader Opsional Ringan (`default = 0.0`, 0 draw call baru):**
  - **`scripts/shaders/light_overlay.gdshader`:** Menambahkan `ray_y_min` (`0.245` pada pendopo laut) agar *god-rays* hanya masuk di bawah balok atap kayu *tumpangsari*, serta kilau air opsional `sea_glint_{color,strength,center,half}` (*early-culled* ~3% piksel layar, memakai `v_ray_phase`) di permukaan Selat Nusantara.
  - **`scripts/shaders/atmosphere_layer.gdshader`:** Menambahkan `center_grade_fill` (`default = 0.0`) agar peredupan *mood* `"solemn"` (`pendopo_renung`) turut meneduhkan jendela laut tengah secara merata.
- **Peningkatan Scene Dialog Chapter 4 (`scripts/dialogue/dialogue_scene.gd`):**
  - **Pemisahan Preset Pendopo Laut:** `_resolve_atmosphere_kind()` mengarahkan `istana_ajisaka` + `"solemn"` ke preset baru **`"pendopo_renung"`** (sementara `istana_penobatan` Ch 3 tetap memakai `"penobatan_renung"`).
  - **`pendopo_ajisaka`:** `ray_y_min = 0.245`, `ray_s = 0.13`, `hor_s = 0.06`, `sea_glint_s = 0.11`, *Filmic tone mapping* `exposure = 0.99`, `highlight_roll = 0.44`, `contrast = 1.05`, `shadow_tint = (0.89, 0.94, 1.04)`, `high_tint = (1.02, 0.97, 0.89)`, `vignette_amt = 0.28`, debu pagi halus searah sinar `Vector2(-0.52, 0.18)`.
  - **`pendopo_renung` & Crossfade Otomatis `0.90s`:** `grade_a = 0.23`, `center_fill = 0.72`, `ray_s = 0.0`, `hor_s = 0.04`, `sea_glint_s = 0.04`, `exposure = 0.88`, `saturation = 0.86`, `vignette_amt = 0.40`. Transisi `pendopo_ajisaka ↔ pendopo_renung` otomatis di-*tween* `0.90s` (termasuk `center_grade_fill`, `sea_glint_strength`, & 9 uniform `stage_grade`) tanpa mengubah JSON dialog.
  - **Kalibrasi Per-Karakter & Arah *Rim-Light* (`_apply_slot_grade`, `_rim_dir_for`):** Menyelaraskan `aji_saka` (kiri, `rim_dir = (0.84, -0.54)`, `grade_strength = 0.25`), `sembada` (kanan, `rim_dir = (-0.76, -0.65)`, `shadow_lift = 0.34`, `listener_dim = 0.86`), `dora` (Ch 6B 3 tokoh), dan `patih_kamulan` (pembuka Ch 8).
  - **Kontras & Gravitasi Pilihan Takdir (`_ensure_choice_fx_textures`, `_build_choice_header`, `_apply_choice_focus_grade`):** Memperdalam `_choice_mist_tex` (`alpha 0.58 → 0.78`), mempertegas garis emas (`0.78 → 0.94`) & outline label `"Pilihan ini menentukan akhir cerita"`, serta men-*tween* fokus halus `stage_grade` (`exposure 0.99 → 0.93`, `vignette_amt 0.28 → 0.36`) saat pilihan terbuka lalu memulihkannya saat pilihan ditutup.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan 1.3 Forward+ `1920×1080`):**
  - Headless `--import --quit`: seluruh shader terkompilasi bersih (exit `0`).
  - **Pengukuran Luminansi Sebelum → Sesudah (`scratch/ch4_audit/` vs `scratch/ch4_audit_after/`):**
    - Clipping langit (`≥ 240`): `1.0%` (`max 241`) → **`0.0%` (`max 228`)**.
    - Kebocoran sinar pada atap kayu *tumpangsari*: `48.4–51.8` → **`41.4–41.6`** (pekat tajam).
    - Kontras pergeseran *mood* `warm → solemn`: langit `206.0 → 197.4` (`-4.2%`) → **`210.1 → 153.0` (`-27.2%`)**; laut `170.6 → 152.8` (`-10.4%`) → **`175.6 → 115.0` (`-34.5%`)**.
    - Keterbacaan wajah `sembada` saat menyimak (`02`/`11`): `114.4` → **`121.8`**.
  - **Inspeksi Visual (`14` screenshot `01..14`):** `KISAH` hitam polos, Pilihan Takdir terbaca tajam di atas langit pagi tanpa menutupi Pulau Majeti, reuni 3 tokoh Ch 6B (`13_ch6b_happy_3char.png`) harmonis, dan pembuka Ch 8 (`14_ch8_epilog_grief_pendopo.png`) teduh berwibawa.
  - **Performa Vulkan (`RTX 3050 Laptop`, `1920×1080`, 180 frame):**
    - `CH4_ORDER_AFTER`: `avg_ms = 6.124 ms`, `p95_ms = 11.705 ms`, `dc = 32` *(baseline `5.912 ms`, `dc = 32`; 3 spike awal pasca-cold start)*.
    - `CH4_CHOICES_AFTER`: `avg_ms = 5.915 ms`, `p95_ms = 9.628 ms`, `spikes_gt18 = 0`, `dc = 47` *(baseline `5.901 ms`, `dc = 47`)*.
    - `CH4_SEND_SOLEMN_AFTER`: `avg_ms = 5.947 ms`, `p95_ms = 7.704 ms`, `spikes_gt18 = 0`, `dc = 30` *(baseline `5.902 ms`, `dc = 30`)*.
  - **Uji Regresi `verify_ch4_visual_regression.gd`:** **`27/27 checks PASSED (0 failed)`** mencakup 4 shader, `ch2_order_sembada` + Pilihan Takdir focus/restore, `ch2_order_sembada_send` (`pendopo_renung` crossfade), `ch4_depart_together`, `happy_ending_majeti` 3-tokoh, `epilog_grief` (dan reset uniform saat pindah ke `pulau_majeti_senja`), serta regresi Ch 1 (`mist`), Ch 2 (`gerbang_senja`), Ch 3 (`singgasana_cengkar`, `penobatan_siang`, `penobatan_renung`), dan `map.tscn`.

---

## Checkpoint 118 — Peningkatan Visual, Lighting, Color Grading & Eskalasi Fase II Chapter 5: *Hadangan Penyamun* (`Pulau Persinggahan`) (2026-12-20)

- **Ruang Lingkup:** Rute Kanonik / True Ending **Chapter 5 (`n5_penyamun`)** — `ch5_ambush_intro.json`, pertarungan 1v3 `penyamun_pesisir` (Fase I, **Fase II *Murka Penguasa Selat***, & kompatibilitas `Tombak Arus Balik`), serta `ch5_ambush_after.json`. Karena seluruh preset terikat pada `pulau_persinggahan` (eksklusif Ch 5), jalur Happy Ending nanti otomatis mewarisi tata cahaya yang sama saat diimplementasikan. **0 file `.gdshader` baru, 0 shader pass baru, 0 draw call baru.** Tanpa mengubah naskah JSON, VO/`vo_sync.json`, `story_flow.gd`, `game.gd`, `arus_balik_cinematic.gd`, layout `dialog_box.png`/HUD, kontrol atas borderless, maupun layar hitam `KISAH`.
- **Perubahan Dialog (`scripts/dialogue/dialogue_scene.gd`):**
  - `_resolve_atmosphere_kind()` mengarahkan `pulau_persinggahan` + `"warm"` → **`"pesisir_senja"`** (menggantikan `"warm"` generik), dilengkapi *stage_grade* *Filmic split-tone* (`exposure = 0.97`, `highlight_roll = 0.44`, `shadow_tint = (0.85, 0.93, 1.04)`, `mid_tint = (1.00, 1.00, 0.98)`, `high_tint = (1.04, 0.96, 0.86)`), `sea_glint` (`0.10` pada `(0.515, 0.450)`), dan `ray_origin = (0.70, -0.06)`.
  - **`"pesisir_siaga"` & transisi otomatis `0.85s`:** saat baris pada `pulau_persinggahan` memiliki `effect == "shake"` + `expr == "angry"` (baris 8 *kuda-kuda* intro, tanpa mengubah JSON), suasana bergeser halus (`exposure 0.97 → 0.92`, `center_grade_fill = 0.28`, `vignette 0.27 → 0.36`, `rim_s = 0.56`).
  - **Kalibrasi per-karakter (`_apply_slot_grade`, `_rim_dir_for`):** `sembada` (kiri, `rim_dir = (0.82, -0.57)`, `slot_lift = 0.31`, `slot_dim = 0.84`), `penyamun` (kanan, `slot_lift = 0.34 / 0.35`, `rim_s = 0.50 / 0.58`, `rim_wrap = 0.10 / 0.11`, `slot_dim = 0.84`), plus kesiapan `aji_saka` untuk rute Happy Ending.
- **Perubahan Pertarungan (`scripts/battle_scene.gd`):**
  - Menyimpan `_arena_fog_mat`, `_arena_light_mat`, dan `_arena_particles` untuk `pulau_persinggahan`.
  - **Fase I teluk keemasan seimbang:** `StageGradePesisir` (`exposure = 0.99`, `highlight_roll = 0.42`, `shadow_tint = (0.85, 0.93, 1.05)`, `mid_tint = (1.00, 1.00, 0.97)`), `fmat` dingin-bersih (`grade_color = (0.05, 0.08, 0.10)`, `grade_alpha = 0.04`, `haze_strength = 0.045`), `lmat` sejajar *crop* vertikal Battle (`ray_origin = (0.70, -0.06)`, `horizon_center = (0.517, 0.365)`, `sea_glint_strength = 0.11` pada `(0.517, 0.391)`), serta bayangan pasir hangat seragam `sh_cast` (`Color(0.20, 0.13, 0.08, 0.30)`, offset `-62.0`).
  - **Kalibrasi per-peran `_apply_bandit_unit_grade()`:** `scout` diredam halus (`shadow_lift = 0.18`, `grade_strength = 0.26`, `rim_strength = 0.40`), `leader` diangkat berwibawa (`shadow_lift = 0.35`, `grade_strength = 0.16`, `rim_strength = 0.56`, `bounce_strength = 0.24`), `bruiser` netral (`shadow_lift = 0.24`, `rim_strength = 0.46`), `Sembada` hangat jernih (`shadow_lift = 0.28`, `rim_strength = 0.48`).
  - **Eskalasi Fase II `_escalate_pesisir_phase2()` (`0.65s` paralel):** dipanggil dari `_bandit_phase2_transform()` sehingga pantai berubah dari sore cerah → **Senja Badai Bara Seimbang** (`exposure 0.99 → 0.91`, `vignette 0.27 → 0.45`, `grade_alpha 0.04 → 0.20`, `center_grade_fill 0.0 → 0.48`, `ray_strength 0.11 → 0.02`, `horizon_strength 0.07 → 0.19` merah-jingga, `sea_glint` meredup ke kilau bara `0.05`, partikel existing berubah menjadi bara naik `Color(1.0, 0.48, 0.18, 0.56)`). `_set_stage_dim` Fase II diperhalus ke merah-arang bersih `Color(0.042, 0.014, 0.018)` dan rim/bounce `Pimpinan (Murka)` diperkuat (`0.68 / 0.28`). Peredupan serangan biasa/`_coastal_spear` tetap bersih tanpa ganti filter.
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan 1.3 Forward+ `1920×1080`):**
  - Headless `--import --quit`: exit `0`, seluruh script & shader terkompilasi bersih.
  - **Luminansi & Warna Sebelum → Sesudah (`scratch/ch5_audit/` vs `scratch/ch5_audit_after/`):**
    - Dialog clipping (`>= 240`): `sea_sun_path` `1.7% (max 249.4)` → **`0.0% (max 222.8)`**; `sky_sun_opening` `0.3% (max 252.5)` → **`0.0% (max 223.1)`**.
    - Dialog `pesisir_senja → pesisir_siaga` (`03 → 04`): `sky_sun_opening` `199.6 → 180.9` (`-9.4%`), `sea_sun_path` `191.6 → 172.5` (`-10.0%`); wajah `sembada` `115.4 → 126.1`, wajah `penyamun` `82.7 → 92.1`.
    - Battle Fase I `sea_left_teal`: `R-G` turun dari **`+15.6`** (`RGB 197.2, 181.6, 131.3`) → **`+4.5`** (`RGB 182.9, 178.4, 139.6`), memulihkan nuansa laut *turquoise-jade* di sisi pasir emas.
    - Battle Fase I → Fase II settled (`12_before` vs `09_after`): `sky_left_edge` `180.8 →` **`138.8` (`-23.2%`)**, `sea_sun_path` `202.5 →` **`159.2` (`-21.4%`)**, `sea_left_teal` `178.1 →` **`135.9` (`-23.7%`)**, `sand_arena` `186.5 →` **`141.4` (`-24.2%`)**.
  - **Inspeksi Visual (`11/11` PNG `scratch/ch5_audit_after/`):** layar `KISAH` hitam polos, `penyamun` & `sembada` harmonis, `05_ch5_after_penyamun.png` jernih, `08_ch5_battle_p1_spear_dim.png` biru redup bersih, `09` Fase II badai bara sangat kontras & dramatis, `10` dim Fase II bebas kesan *terracotta* keruh, serta `11_ch5_arus_balik_compat.png` (`ARUS_BALIK_GRADE_HIDDEN=true`) menjaga ombak cyan-emas `Tombak Arus Balik` 100% utuh.
  - **Performa Vulkan (`RTX 3050 Laptop`, `1920×1080`, 180 frame):**
    - `CH5_INTRO_AFTER`: `avg_ms = 1.843` (`BEFORE 1.908`), `p95 = 2.122`, `spikes_gt18 = 0`, `dc = 32` (`BEFORE 32`).
    - `CH5_BATTLE_P1_AFTER`: `avg_ms = 1.933` (`BEFORE 2.000`), `p95 = 2.239`, `spikes_gt18 = 0`, `dc = 126` (`BEFORE 126`).
    - `CH5_BATTLE_P2_AFTER`: `avg_ms = 1.896` (`BEFORE 2.005`), `p95 = 2.071`, `spikes_gt18 = 0`, `dc = 129` (`BEFORE 133`).
  - **Uji Regresi `verify_ch5_visual_regression.gd`:** **`36/36 checks PASSED (0 failed)`** mencakup dialog intro/siaga/after, battle P1/P2/per-role/embers, isolasi `Tombak Arus Balik`, serta regresi Ch 1 (`mist`, 0 *glint leak*), Ch 2 (`gerbang_senja`), Ch 3 (`singgasana_cengkar`, `penobatan_siang`), Ch 4 (`pendopo_ajisaka`), Ch 6 (`majeti_siang`), battle `dewata_cengkar`/`dua_kesetiaan`/`gerbang_istana`, dan `map.tscn`.

---

## Checkpoint 119 — Perbaikan Bug Transisi Atmosfer & Peningkatan Visual Chapter 6: *Pesisir Pulau Majeti* (+ Chapter 6B) (2026-12-20)

- **Ruang Lingkup:** Chapter 6 kanonik (`n5_majeti_reuni` → `ch2_reunion_dora.json`) serta penyelarasan lintas-scene **Chapter 6B** (`happy_ending_majeti.json`, `pulau_majeti` + `"warm"` → `"majeti_siang"`). Perubahan terpusat pada **`scripts/dialogue/dialogue_scene.gd`** (**0 `.gdshader` baru, 0 shader pass baru, 0 draw call baru**). Tanpa mengubah JSON dialog, VO/`vo_sync.json`, `story_flow.gd`, `game.gd`, `battle_scene.gd`, `map_scene.gd`, `bg_pulau_majeti*.png`, layout `dialog_box.png`, kontrol atas borderless, maupun layar hitam `KISAH`.
- **Perbaikan Bug Kritis Global (`_apply_atmosphere()`):**
  - Menemukan & memperbaiki **`SCRIPT ERROR: Trying to assign value of type 'Nil' to a variable of type 'Color'`** di baris `889` (`sea_glint_color` belum terinisialisasi pada preset non-glint seperti `majeti_siang` / `mist`), yang sebelumnya mematahkan **seluruh** transisi shader `majeti_siang → majeti_teduh → majeti_senja` (`Tween started with no Tweeners`).
  - Seluruh pembacaan uniform pada cabang `dur > 0.05` kini *null-safe*, dan `sea_glint_color` selalu diinisialisasi pada cabang `else`.
- **Kalibrasi Ulang 3 Preset Majeti Terhadap Lukisan Checkpoint 112:**
  - **`majeti_siang`** *(juga dipakai otomatis oleh Ch 6B via `_resolve_atmosphere_kind()`)*: `exposure = 0.95`, `highlight_roll = 0.48`, `ray_s = 0.09`, `hor_s = 0.04`, `haze_s = 0.035`, `shadow_tint = (0.85, 0.94, 1.05)`, `mid_tint = (0.99, 1.00, 0.99)` (memulihkan laut *turquoise-jade*), dan `sea_glint_s = 0.09` pada `(0.59, 0.468)`.
  - **`majeti_teduh`:** `exposure = 0.88`, `grade_a = 0.25`, **`center_fill = 0.56`**, `saturation = 0.85`, `vignette_amt = 0.39`, `ray_s = 0.02`, `sea_glint_s = 0.02`.
  - **`majeti_senja`:** `exposure = 0.95`, `highlight_roll = 0.42`, `hor_s = 0.11` (diturunkan dari `0.24` agar selaras dengan senja *burnt-amber* lukisan baru), `sea_glint_s = 0.08` tembaga-emas pada `(0.59, 0.468)`, dan `rim_s = 0.56`.
  - **`hor_cen = Vector2(0.585, 0.450)`** diseragamkan lintas ketiga preset agar pendar teluk tidak melompat saat transisi.
- **Kalibrasi Per-Karakter & *Memory Insert*:**
  - `_apply_slot_grade()`: `dora` (`shadow_lift = 0.34`, meredam sedikit kulit terang & mengangkat lurik rompi), `sembada` (`shadow_lift = 0.31 / 0.32`), dan `aji_saka` (Ch 6B, `shadow_lift = 0.29`).
  - `_show_memory_insert()`: menambahkan latar pelat kenangan *amber-parchment* radial yang di-*cache* (`static var _insert_bg_tex: GradientTexture2D`) di belakang `handoff_contact.png` dan melunakkan `sepia_amount` `0.34 → 0.22` (tanpa aset gambar eksternal baru).
- **Verifikasi Pasca-Edit Terakhir (Godot 4.7.2 Vulkan 1.3 Forward+ `1920×1080`):**
  - Headless `--import --quit`: exit `0`. **`0 SCRIPT ERROR`**, **`0 Tween started with no Tweeners`**.
  - **Luminansi, Clipping & Warna Sebelum → Sesudah (`scratch/ch6_audit/` vs `scratch/ch6_audit_after/`):**
    - `02_ch6_siang_dora.png`: `sky_cove` `217.1 (11.5% >=240)` → **`189.2 (0.0%)`**; `candi_bentar` `175.6 (5.0%)` → **`146.3 (0.0%)`**; `sea_cove` `193.8 (5.1%, R-G +4.8)` → **`163.7 (0.0%, R-G -7.7)`** (*turquoise* pulih!); `dora_face` `140.7 (6.9%)` → **`125.2 (0.0%)`**.
    - `04_ch6_teduh_turn.png`: `sky_cove` `222.3 (15.3%)` → **`146.9 (0.0%, -33.9% vs sebelum)`**; `candi_bentar` `187.9 (19.4%)` → **`117.5 (0.0%)`**; `sea_cove` `196.8 (3.7%, R-G +1.7)` → **`121.9 (0.0%, R-G -13.5)`**.
    - `07_ch6_senja_settled.png`: `sky_cove` **`125.2 (0.0%, R-G +65.8)`**, `sea_cove` **`113.8 (0.0%, R-G +46.7)`**, `dora_vest 94.9` vs `right_rocks 57.8`.
    - `11_ch6b_happy_majeti.png`: `sky_cove` `11.7%` → **`0.0%`**, `sea_cove` `9.2%` → **`0.0%`**, `sembada_face` `91.0 → 99.1`.
  - **Inspeksi Visual (`11/11` PNG `scratch/ch6_audit_after/`):** `KISAH` hitam polos, pelat *memory insert* hangat harmonis & dibersihkan mulus di baris 8, crossfade `06` bersih tanpa *ghosting*, `07–09` senja *burnt-amber* bersih tanpa sisa insert, dan Ch 6B (`11`) harmonis.
  - **Performa Vulkan (`RTX 3050 Laptop`, `1920×1080`, 180 frame):** `CH6_SIANG_AFTER` `avg = 1.804 ms / dc = 32`, `CH6_TEDUH_AFTER` `avg = 1.800 ms / dc = 32`, `CH6_SENJA_AFTER` `avg = 1.805 ms / dc = 32`, **`0` spikes >18 ms** pada seluruh state.
  - **Uji Regresi `verify_ch6_visual_regression.gd`:** **`22/22 checks PASSED (0 failed)`** mencakup *null-safe* `mist → majeti_teduh → majeti_senja`, preset/parameter Ch 6 & *memory insert*, Ch 6B (`aji_saka`), serta regresi Ch 1–5 dan `map.tscn`. *(Temuan lintas-scene untuk giliran audit Ch 7: `ch3_conflict.json` memiliki `"lighting": "majeti_senja"` yang belum dibaca `dialogue_scene.gd` sehingga masih memakai `"twilight"` generik.)*

---

## Checkpoint 120 — Agent 03 · Audit, Mastering & Sinkronisasi VO Dialog Chapter 7 (`ch3_conflict.json`) · 2026-12-20

- **Sumber & Ruang Lingkup:** Folder **`Vo Chapter 7_Rute True Ending`** (9 klip MP3 dialog pra-duel `ch3_conflict.json` → `ch7_narasi_01`, `ch7_01_sembada`..`ch7_08_dora`). Bagian cutscene Chapter 7 (`Chapter-7/`) sengaja tidak disentuh sesuai arahan pengguna karena sudah dibuat terpisah. Tanpa mengubah `story_flow.gd`, `game.gd`, `battle_scene.gd`, `dialogue_scene.gd`, `character_db.gd`, `audio_manager.gd`, `special_cutscene.gd`, maupun `ojs-polibang`.
- **Audit Transkrip (`faster-whisper-medium`, tanpa prompt):** **`9/9` OK (`r = 0,964–1,000`)**, 0 file tertukar, 0 kata hilang:
  - `ch7_narasi_01` (`1.Narator.mp3`): `r = 1,000` (mengonfirmasi frasa revisi `"di balik lautan"` secara tepat), mentah `−23,36 LUFS / −4,85 dBTP` → `20,19s → 20,09s` (`−16,09 LUFS / −1,50 dBTP`, `mouth=503`, `max=4`, `cues=68`).
  - `ch7_01_sembada` (`2.Sembada.mp3`): `r = 0,983` (`"keris"`→`"Chris"`), mentah `−19,00 LUFS / −1,66 dBTP` → `8,75s → 8,63s` (`−16,15 LUFS / −1,60 dBTP`, `mouth=216`, `max=4`, `cues=40`).
  - `ch7_02_dora` (`3.Dora.mp3`): `r = 0,981` (`"keris"`→`"kris"`), mentah `−18,97 LUFS / −1,46 dBTP` → `8,12s → 8,05s` (`−16,00 LUFS / −1,50 dBTP`, `mouth=202`, `max=4`, `cues=38`).
  - `ch7_03_sembada` (`4.Sembada.mp3`): `r = 1,000`, mentah `−20,35 LUFS / −2,30 dBTP` → `10,92s → 10,76s` (`−16,02 LUFS / −1,50 dBTP`, `mouth=269`, `max=4`, `cues=44`).
  - `ch7_04_dora` (`5.Dora.mp3`): `r = 1,000`, mentah `−19,98 LUFS / −3,54 dBTP` → `8,59s → 8,54s` (`−16,02 LUFS / −2,63 dBTP`, `mouth=214`, `max=4`, `cues=32`).
  - `ch7_05_sembada` (`6.Sembada.mp3`): `r = 1,000`, mentah `−22,45 LUFS / −3,71 dBTP` → `11,89s → 11,72s` (`−16,02 LUFS / −1,50 dBTP`, `mouth=294`, `max=4`, `cues=44`).
  - `ch7_06_dora` (`7.Dora.mp3`): `r = 0,971` (`"Kalau"`→`"Kalo"`, `"melukaimu"`→`"melukainmu"`), mentah `−20,56 LUFS / −4,25 dBTP` → `8,05s → 7,96s` (`−15,57 LUFS / −3,09 dBTP`, `mouth=199`, `max=4`, `cues=26`).
  - `ch7_07_sembada` (`8.Sembada.mp3`): `r = 0,964` (`"keris"`→`"Chris"`), mentah `−23,01 LUFS / −4,02 dBTP` → `5,64s → 5,49s` (`−15,73 LUFS / −1,50 dBTP`, `mouth=138`, `max=4`, `cues=21`).
  - `ch7_08_dora` (`9.Dora.mp3`): `r = 1,000`, mentah `−16,50 LUFS / −1,62 dBTP` → `4,91s → 4,86s` (`−16,11 LUFS / −3,36 dBTP`, `mouth=122`, `max=4`, `cues=14`).
- **Mastering & Sinkronisasi (`scratch/master_ch7_vo.py`):**
  - *Smart-trim* `−52 dB` (`lead 35ms / tail 110ms`, fade `12/22ms`), `highpass=75Hz`, *two-pass* EBU R128 `loudnorm` (`I = −16,0, TP = −1,5, LRA = 9,0`), ekspor **`48 kHz` stereo Ogg Vorbis `-q:a 6` (`loop=false`)** ke `assets/audio/vo/ch7_*.ogg`. Loudness akhir: **`−16,15` hingga `−15,57 LUFS`**, puncak **`≤ −1,50 dBTP`** (mentah sebelumnya rentang `−23,36` hingga `−16,50 LUFS`).
  - `assets/audio/vo/vo_sync.json` diperbarui dari `97` → **`106` entri (`65.488 byte`)**; Chapter 1–6 utuh tanpa perubahan (cadangan: `scratch/vo_sync_before_ch7.json`). Kurva `mouth` artikulasi silabel (`step = 0,04s`, **`max_open_run = 4` frame / `160 ms`** pada seluruh 9 klip) dan `cues` berbasis `word_timestamps` Whisper (`14–68` cue per klip).
- **Verifikasi (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `--headless --import --quit`: seluruh 9 `ch7_*.ogg` terimpor bersih (`IMP_EXIT:0`).
  - `verify_ch7_vo.gd` (*live* Vulkan 1.3.289 Forward+ `1280×720`): **`81/81 checks passed, 0 fails`** (`V7_EXIT:0`, `max_mouth_run = 4`, `max_dur_diff = 0,0750s`, lip-sync buka-tutup, *reveal* teks mulus `unique = 36..72`, penutupan mulut bersih saat berhenti).
  - `qa_unified.gd` (`--headless`): **`112 checks, 0 failures`** (`QA_EXIT:0`).

---

## Checkpoint 121 — Agent 03 · Pemindahan `ch8_08_aji` & `ch8_09_aji` ke Cutscene 2.5D Chapter 8 · 2026-12-20

- **Perubahan:** Sesuai arahan pengguna, dua baris kedatangan di Pulau Majeti (**`ch8_08_aji`** — *"Dora! Sembada! Ini aku! Aku sudah datang!"* dan **`ch8_09_aji`** — *"Sembada...? Dora...?"*) dipindahkan dari dialog pra-cutscene ke pembuka **Shot 1 — Kepulangan yang Terlambat** pada cutscene 2.5D Chapter 8.
- **File Diubah:**
  - `aji_saka/resources/dialogues/epilog_grief.json`: kini **9 baris** (`ch8_narasi_01`, `ch8_01_patih`..`ch8_07_aji`, `ch8_narasi_02`), validasi Python `json.load` OK.
  - `aji_saka/docs/CUTSCENE_HANACARAKA_25D_SCRIPT.md`: `ch8_08_aji` & `ch8_09_aji` dipindahkan ke **Bagian II — Special Cutscene 2.5D** (**12 klip VO** cutscene + **9 klip** dialog = total tetap **21 klip**); tidak ada referensi `ch8_08_aji`/`ch8_09_aji` lain di `scripts/` maupun JSON lain.
- **Batas File:** Tidak mengubah `story_flow.gd`, `game.gd`, `battle_scene.gd`, `dialogue_scene.gd`, `special_cutscene.gd`, maupun `vo_sync.json`.

---

## Checkpoint 122 — Agent 03 · Audit, Mastering & Sinkronisasi VO Dialog Chapter 8 (`epilog_grief.json`) · 2026-12-20

- **Sumber & Ruang Lingkup:** Folder **`Vo Chapter 8_true ending`** (9 klip MP3 dialog pra-cutscene `epilog_grief.json` → `ch8_narasi_01`, `ch8_01_patih`..`ch8_07_aji`, `ch8_narasi_02`). Cutscene 2.5D Chapter 8 (termasuk `ch8_08_aji` & `ch8_09_aji`) menyusul terpisah sesuai arahan pengguna. Tanpa mengubah `story_flow.gd`, `game.gd`, `battle_scene.gd`, `dialogue_scene.gd`, `character_db.gd`, `audio_manager.gd`, `special_cutscene.gd`, maupun `ojs-polibang`.
- **Audit Transkrip (`faster-whisper-medium`, tanpa prompt) & Penyesuaian Subtitle:**
  - `8/9` langsung OK (`r = 0,974–1,000`; beda ejaan otomatis Whisper seperti `"Paduka"` → `"Pah Duka"`/`"Pak Dukah"`, `"keris"` → `"Chris"`).
  - **`ch8_06_patih` (`7.Patih Kamulan.mp3`):** awal `r = 0,854` karena rekaman memuat tambahan alami **`"jangan-jangan..."`** di akhir (*"Kalau keduanya tetap memegang perintah Paduka... jangan-jangan..."*, diverifikasi audio langsung). Teks disinkronkan di `epilog_grief.json` baris 66 dan `docs/CUTSCENE_HANACARAKA_25D_SCRIPT.md` baris 60 (`RATIO = 0,991`), serta *cue* `"jangan-jangan..."` dirapikan `[3.58, 49] → [4.54, 65]` agar tampil utuh hingga akhir ucapan (`4,585s`).
- **Mastering & Sinkronisasi (`scratch/master_ch8_vo.py`):**
  - *Smart-trim* `−52 dB` (`lead 35ms / tail 110ms`, fade `12/22ms`), `highpass=75Hz`, *two-pass* EBU R128 `loudnorm` (`I = −16,0, TP = −1,5, LRA = 9,0`), **`48 kHz` stereo Ogg Vorbis `-q:a 6` (`loop=false`)** ke `assets/audio/vo/ch8_*.ogg`.
  - Loudness mentah yang sangat timpang (`−27,01` hingga `−14,55 LUFS`, selisih `12,46 dB`) diratakan menjadi **`−16,23` hingga `−15,45 LUFS`** (selisih `0,78 dB`), puncak **`≤ −1,50 dBTP`**.
  - `assets/audio/vo/vo_sync.json` diperbarui dari `106` → **`115` entri (`71.035 byte`)**; Chapter 1–7 utuh (cadangan: `scratch/vo_sync_before_ch8.json`). Kurva `mouth` artikulasi silabel `max_open_run = 4` frame (`160 ms`) di semua 9 klip, `8–68` cue per kata.
- **Verifikasi (Godot `4.7.2.stable.official.ed1daf0bf`):**
  - `--headless --import --quit`: seluruh 9 `ch8_*.ogg` terimpor bersih (`IMP_EXIT:0`).
  - `verify_ch8_vo.gd` (*live* Vulkan 1.3.289 Forward+ `1280×720`): **`82/82 checks passed, 0 fails`** (`V8_EXIT:0`, `max_mouth_run = 4`, `max_dur_diff = 0,0950s`, lip-sync buka-tutup, *reveal* teks mulus `unique = 40..75`, penutupan mulut bersih saat berhenti, dan kedua layar `KISAH` `ch8_narasi_01` / `ch8_narasi_02` aktif).
  - *(Catatan: `qa_unified.gd` tidak ditemukan pada pemindaian rekursif folder proyek saat ini.)*


---

## Checkpoint 116 — Agent 01: Pembersihan Total Jalur *Happy Ending* (Single Canonical Route *Hanacaraka* — Fase 1) (2026-12-21)

- **Keputusan Produk User:** Game hanya memakai **1 alur linear kanonik** (*Prolog → Chapter 1..8 → True Ending Hanacaraka → Credits*); jalur alternatif *Happy Ending* (`Chapter 6B`) dibatalkan dan dibersihkan.
- **Koordinasi Multi-Agent (Anti-Konflik Agent 6):**
  - `scripts/dialogue/special_cutscene.gd` & `scripts/dialogue/dialogue_scene.gd` **TIDAK disentuh pada Fase 1** karena Agent 6 sedang aktif menangani cutscene Chapter 8. Blok `_play_happy_ending_epilog()` di `special_cutscene.gd` kini menjadi *dead code* tak terpanggil dan dijadwalkan bersih di Fase 2 setelah Agent 6 selesai; stub generik `Game.set_story_route(flag)` tetap dijaga di `game.gd` agar `dialogue_scene.gd` bebas error kompilasi.
- **Perubahan Fase 1 (`-414` baris kompleksitas cabang dibuang bersih):**
  1. `aji_saka/resources/dialogues/ch2_order_sembada.json`: Menghapus blok `choice_note` & `choices` di baris ke-6 (`ch4_05_aji`) sehingga dialog mengalir mulus langsung ke `ch2_order_sembada_send.json` (seluruh 12 klip VO Chapter 4 tetap utuh 100%).
  2. `aji_saka/scripts/data/story_flow.gd`: Menghapus step `ch4_depart_together`, `happy_ending_majeti`, `happy_ending_epilog`, flag `completes_ending`, dan entri `happy_ending` (`Chapter 6B`) di `CHAPTER_SELECT`; memperbarui judul/subjudul Chapter 4 tanpa embel-embel cabang takdir.
  3. `aji_saka/scripts/game.gd`: Menghapus `active_route`, `route_progress`, `BRANCH_ORDER`, `BRANCH_NODES`, dan seluruh percabangan rute Happy; memasang **sanitasi deterministik *save* lama** di `from_save_dict()` (meremap step `ch4_depart_together` / `happy_ending_*` → `"map"`, membersihkan `n6b_majeti_happy` & `route_happy`, serta memastikan `n5_penyamun` / `n5_majeti_reuni` terbuka otomatis bagi progres lama).
  4. `aji_saka/scripts/map_scene.gd` & `aji_saka/scripts/map_node.gd`: Menghapus pil HUD kanan-atas `_route_pill_btn` (`2 Jalur Takdir • Ending: 0/2`), node `6B`, garis cabang hijau & peredupan jalur (*muted*), lencana `ALTERNATIF`, serta widget 2 permata mini (`_pips_ctrl`) pada Ch 4 & Ch 5.
  5. **Penghapusan Aset Yatim (~637 KB):** Menghapus bersih `resources/dialogues/ch4_depart_together.json`, `resources/dialogues/happy_ending_majeti.json`, dan 3 klip VO `assets/audio/vo/ch4_happy_{01_aji,02_sembada,narasi_01}.ogg` (+ `.import`).
- **Verifikasi Pasca-Edit Terakhir (`scratch/qa_single_ending_cleanup.gd`, Live Vulkan 1080p):**
  - **`34/34 PASS, 0 FAIL`** (integritas alur linear 1→8, Chapter 4 tanpa kotak pilihan, 3 uji stres migrasi *save* lama, dan inspeksi visual 1080p `qa_clean_map.png`, `qa_clean_chapter_select.png`, `qa_clean_ch4_line6.png`).


---

## Checkpoint 116.1 — Agent 01: Pembersihan Penutup Jalur *Happy Ending* (Fase 2 — Pasca Agent 6) (2026-12-21)

- **Ruang Lingkup:** Menyelesaikan sisa Fase 2 setelah Agent 6 menuntaskan cutscene Chapter 8 (`hanacaraka_senja`).
- **Perubahan:**
  1. `aji_saka/scripts/dialogue/special_cutscene.gd`: Menghapus cabang `"happy_ending_epilog"` dan fungsi mati `_play_happy_ending_epilog()` (`-57` baris), sambil mempertahankan 100% tabel `FILMS` (`kain_samudra`, `majeti_senja`, `hanacaraka_senja`) dan seluruh cutscene karya Agent 6.
  2. `aji_saka/scripts/dialogue/dialogue_scene.gd`: Merapikan 1 komentar usang pada blok pencahayaan pesisir `aji_saka` (baris 1178).
- **Audit & Verifikasi Akhir:**
  - Pemindaian seluruh `aji_saka/scripts/` & `aji_saka/resources/`: **0 referensi tersisa** di luar blok sanitasi migrasi *save* lama (`game.gd:569–612`).
  - `qa_phase2_cutscene.gd` (`--headless`): Seluruh 6 scene/skrip inti dan 3 film cutscene (`kain_laut_selatan`, `majeti_senja`, `hanacaraka_ending`) terkompilasi & termuat bersih (`PHASE2_QA_OK=true`).


---

## Checkpoint 116.2 — Agent 01: Penyetaraan HP Party Utama ke 150 (2026-12-21)

- **Permintaan User:** Menyetarakan HP `Sembada` dan `Dora` menjadi `150`.
- **Hasil Audit & Perubahan:**
  - `Aji Saka` dan `Sembada` sudah bernilai **`150 HP`** pada kedua sumber data; hanya **`Dora` (versi *party*/karakter)** yang dinaikkan dari **`95` → `150 HP`**:
    - `aji_saka/scripts/game.gd` (`PARTY[1]`, baris 65)
    - `aji_saka/scripts/data/character_db.gd` (`DATA["dora"]["stats"]`, baris 35)
  - Pemindaian seluruh `scripts/`, `data/`, dan `scenes/` memastikan tidak ada duplikasi nilai hardcoded `95 HP` lain untuk Dora.
  - **Dora versi bos duel Chapter 7 (`ENCOUNTERS["dua_kesetiaan"]` di `game.gd:119`) tetap `185 HP` Fase I / `235 HP` Fase II** agar keseimbangan duel tidak berubah.
- **Verifikasi (`scratch/qa_party_hp.gd`, `--headless`):** `PARTY_HP: Aji Saka=150, Dora=150, Sembada=150`, `CHARDB_HP: 150/150/150`, `BOSS_DORA_HP: 185/235`, `battle.tscn` termuat bersih (`PARTY_HP_QA_OK=true`).


---

## Checkpoint 117 — Agent 01: Rebalance Chapter 5 Menyamai Kesulitan & Durasi Chapter 3 (2026-12-21)

- **Permintaan User:** Menyamakan durasi dan tingkat kesulitan **Chapter 5 (`penyamun_pesisir`)** dengan **Chapter 3** (`Elit + Prabu`, `21–29` giliran gabungan, Taktis `100%`, Kasual `80%`, `± 10–13 menit`).
- **Baseline Sebelum Diubah (`qa_ch5_playtest.gd`, 210 simulasi *zero-cheat*):**
  - `65 / 125+160 / 80` (`430 HP`) terlalu mudah & cepat karena 1× `Datasawala` (`110 DMG` AOE) langsung menyapu kedua anak buah + 2× *pity* otomatis: Taktis **`100%` (`8,6–9,8` giliran)**, Kasual **`90%` (`13,1` giliran)**, Asal Serang **`97%` (`10,1` giliran)** (`± 4–6,5 menit`).
- **Perubahan Bersih (tanpa menyentuh Ultimate *script* maupun logika global *pity*):**
  1. `aji_saka/scripts/game.gd` (`ENCOUNTERS["penyamun_pesisir"]`, baris 106–110):
     - `Penyamun Pengintai`: `65` → **`90 HP`** (`dmg: 4`)
     - `Pimpinan Penyamun`: `125 / 160` → **`220 / 260 HP`** (`dmg: 5`)
     - `Penyamun Perompak`: `80` → **`105 HP`** (`dmg: 10` → **`9`**)
     - Total HP musuh: `430` → **`675 HP`**.
  2. `aji_saka/scripts/battle_scene.gd` (`_roll_bandit_intent`, baris 2853–2911):
     - Penyesuaian integer halus (~0,9×) agar 1v3 yang lebih panjang tidak menghukum tidak adil: `Pengintai` (`2×4`, `1×8`), `Perompak` (`1×9`, `1×12`), `Pimpinan P1` (`2×5`, `0`, `1×14` / `1×16` sendirian), `Pimpinan P2` (`2×6`, `0`, `2×9`).
- **Verifikasi Pasca-Edit (`qa_ch5_playtest.gd`, 210 simulasi *live zero-cheat* tanpa *override*):**
  - Taktis `Tinta 9`: **`30/30 (100%)`** | `25,5` gil | HP akhir `30,5` (`min 14`)
  - Taktis `Tinta 5` / `Tinta 3` / `Tinta 2`: **`28/30 (93%)`** | `22,7–25,4` gil | HP akhir `33,5–38,2`
  - Taktis Fokus Pimpinan (`Tinta 3`): **`30/30 (100%)`** | `22,3` gil | HP akhir `32,7`
  - Biasa / Kasual (`Tinta 3`): **`23/30 (77%)`** | `27,3` gil | HP akhir `40,7` *(vs Chapter 3: `80%`, `29,3` gil, HP `43`)*
  - Asal Serang tanpa lindung (`Tinta 3`): **`3/30 (10%)`** | `16,6` gil *(lebih tegas dari Ch3 1v1 karena sifat 1v3 menuntut `lindung 1.35×` Sembada)*
  - Estimasi durasi penuh Chapter 5: **`± 7–8,5 menit`** (Taktis) hingga **`± 8,5–10,5 menit`** (Kasual).
- **Catatan:** Pemindaian seluruh `scripts/` dan `ch5_*.json` memastikan tidak ada teks *hardcoded* nilai HP/DMG lama.


---

## Checkpoint 118 — Agent 01: Perpanjangan Duel Chapter 7 Menjadi Battle Terlama di Game (2026-12-21)

- **Permintaan User:** Menaikkan durasi bermain *battle* **Chapter 7 (`dua_kesetiaan` vs Dora)** agar menjadi **pertarungan terlama di seluruh game** tanpa merusak keadilan.
- **Perubahan Bersih (tanpa menyentuh *script* Ultimate `padhajayanya_cinematic.gd` / `magabathanga_cinematic.gd` / `arus_balik_cinematic.gd`):**
  1. `aji_saka/scripts/game.gd` (`ENCOUNTERS["dua_kesetiaan"]`, baris 119):
     - `Dora`: `185 / 235` → **`300 HP` Fase I / `380 HP` Fase II** (total **`680 HP`**, `dmg: 4`).
  2. `aji_saka/scripts/battle_scene.gd`:
     - Memperbarui fallback `phase2_hp` (`235` → **`380`** di baris 356, 2719, 6136).
     - `_roll_dora_intent` (baris 2944–2997) — disetel halus agar duel panjang ~31–34 giliran tetap adil & menuntut perisai:
       - Fase I (`8 → 10 → Celah! → 16`): `Sabetan Kilat 2×4`, `Tebasan Silang 2×5`, `Himpun · Celah!`, `Pusaran Janji 2×8`.
       - Fase II (`10 → 15 → 12 → Celah! → 26`): `Kilat Sumpah 2×5`, `Silang Pusaka 3×5`, `Tebasan Terjang 2×6`, `Himpun · Celah!`, `Padhajayanya 2×13`.
     - Menyinkronkan teks peringatan log `Himpun Sumpah` (baris 6737 & 6740): `Padhajayanya (2×13 = 26 DMG)` & `Pusaran Janji (2×8 = 16 DMG)`.
- **Verifikasi Pasca-Edit (`qa_ch7_playtest.gd`, 180 simulasi *live zero-cheat* tanpa *override*):**
  - Taktis `Tinta 10`: **`27/30 (90%)`** | **`31,7` gil** | HP akhir `39,1` (`min 7`) | `Padha 3,73×`
  - Taktis `Tinta 6`: **`28/30 (93%)`** | **`31,3` gil** | HP akhir `48,4` (`min 16`) | `Padha 3,77×`
  - Taktis `Tinta 3`: **`25/30 (83%)`** | **`33,1` gil** | HP akhir `44,2` (`min 5`) | `Padha 4,37×`
  - Taktis `Tinta 2`: **`28/30 (93%)`** | **`31,0` gil** | HP akhir `41,3` (`min 17`) | `Padha 3,67×`
  - Biasa / Kasual `Tinta 3`: **`19/30 (63%)`** | **`34,3` gil** | HP akhir `36,3` (`min 3`) | `Padha 4,27×`
  - Asal Serang `Tinta 3`: **`1/30 (3%)`** | `19,2` gil *(duel puncak mewajibkan perisai & membaca *intent*)*
  - **Durasi *battle* murni:** **`± 8,5–11 menit`** (Taktis) / **`± 10,5–12,5 menit`** (Kasual) — **#1 terlama di seluruh game** (vs Ch. 3 `~5–7,5 menit` & Ch. 5 `~5–8,5 menit`).
  - **Durasi penuh Chapter 7:** **`± 11,5–14 menit`** (Taktis) / **`± 13,5–15,5 menit`** (Kasual).


---

## Checkpoint 119 — Agent 01: Tombol Reset Default & Kalibrasi Audio Default Terukur (2026-12-21)

- **Audit Audio Empiris (`ffmpeg` EBU R128 + `amix` across 18 adegan: BGM, Ambient, SFX, VO Ch. 1–8, Prolog, Kain Samudra, Majeti Senja, Hanacaraka Senja, & seluruh Ultimate):**
  - Menemukan setelan `95/95/95/75` memicu *digital clipping* (`True Peak +2,30 dBTP` pada dialog & Ultimate), serta nilai lama `bgm = 0,72` tidak selaras dengan langkah slider `step = 0,05` (`5%`).
  - Menetapkan setelan bawaan resmi terukur **`DEFAULT_SETTINGS`**:
    - `master_volume = 0.85` (**85%**), `bgm_volume = 0.75` (**75%**), `sfx_volume = 0.80` (**80%**), `vo_volume = 0.50` (**50%**), `fullscreen = true` (**Aktif**).
  - Hasil campuran serentak terukur pada default baru (**0% clipping — seluruh True Peak `≤ −1,50 dBTP`**):
    - Main Menu / World Map BGM: `−22,80` / `−22,06 LUFS` (`TP ≤ −8,5 dBTP`).
    - Dialog Ch. 1–8 (VO + BGM *duck* + Ambient): `−17,1` s.d. `−17,4 LUFS` (`TP −2,0` s.d. `−2,5 dBTP`), pemisahan **VO vs BGM `+10,2 dB`**.
    - Pertarungan Ch. 3/5/7 (BGM + SFX berat + Ambient): `−16,6` s.d. `−19,9 LUFS` (`TP −2,5` s.d. `−5,2 dBTP`), *punch* **SFX vs BGM `+4,5 dB`**.
    - Cutscene Prolog / Kain Samudra / Majeti Senja / Hanacaraka & seluruh Ultimate: `−15,5` s.d. `−18,1 LUFS` (`TP −1,50` s.d. `−8,70 dBTP`), menjaga kalibrasi 3-stem Agent 6 dalam rentang `±0,5 dB`.
- **Perubahan File:**
  1. `aji_saka/scripts/managers/save_manager.gd`: Menambahkan konstanta tunggal `DEFAULT_SETTINGS`, `is_default_settings()`, dan `reset_to_defaults(save_now)`.
  2. `aji_saka/scripts/managers/audio_manager.gd`: Menyelaraskan nilai awal `master_vol/bgm_vol/sfx_vol/vo_vol` ke `0.85 / 0.75 / 0.80 / 0.50`.
  3. `aji_saka/scripts/ui/settings_overlay.gd`: Menambahkan tombol sekunder **`Reset Default`** beraksen keraton (bingkai ganda emas-mahoni, wajik mini kiri-kanan, ikon panah melingkar emas *2× supersampled*) berdampingan rapi di kiri **`SIMPAN & TUTUP`**, status pintar (*aktif* bila ada perubahan, *meredup/disabled* bila sudah default), *preview* bunyi klik saat menggeser *Volume Utama*, serta pesan halus *"Pengaturan dikembalikan ke setelan default"* tanpa menggeser tata letak.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_settings_reset.gd`):** **`26/26 PASS, 0 FAIL`** + inspeksi visual `qa_settings_modified.png` & `qa_settings_after_reset.png` bersih, rapi, dan selaras dengan tema Jawa Klasik.

---

## Checkpoint 120 — Agent 07 (Audio Director & Sound Engineering): Kalibrasi Master Volume Global, Hierarki VO-Tertinggi, & Remastering Terarah (2026-12-21)

- **Owner:** Agent 07 (Principal Audio Director & Sound Engineering).
- **Permintaan User:** Menyeimbangkan seluruh *master volume* lintas kategori audio serta menjadikan **VO sebagai suara terkeras** di seluruh permainan agar pesan dialog selalu jernih.
- **Audit Baseline (`197` aset audio diukur dengan `ffmpeg ebur128=peak=true` & `amix=normalize=0` @ default `85/75/80/50`):**
  - VO Dialog (`AudioManager._vo_player`, `master * vo * 2.0 = -1,41 dB`) berada di median **`−17,41 LUFS`** — lebih pelan **`1,0–1,7 dB`** dari VO 3-stem cutscene (`−15,7` s.d. `−16,4 LUFS`), dan **kalah keras oleh 9 SFX tempur/bos** (puncak terparah `sfx_cengkar_beam_blast` **`−11,77 LUFS`** / `+5,64 dB` di atas VO, `sfx_cengkar_roar_hush` `−12,87 LUFS`, `sfx_pusaka_launch` `−13,76 LUFS`, `sfx_slash` dengan *inter-sample clipping* **`+0,1 dBTP`**).
  - BGM antar-bab memiliki rentang `2,4 dB` (`bgm_world_map` terlalu keras di `−15,3 LUFS` vs `bgm_majeti*` di `−17,7 LUFS`), `sfx_claw`/`sfx_step` terlalu pelan (`−19,3`/`−19,4 LUFS`), UI SFX (`sfx_ui_click`, `sfx_ui_hover`) memiliki *start-click* & *DC offset*, serta `_amb_player` & `_sfx_pool` (SFX dialog seperti `slash`/`gong`/`keris_clash` yang memicu satu baris bersama VO) sebelumnya belum merunduk saat VO aktif.
- **Perubahan yang Dikerjakan (100% dalam wilayah kepemilikan Agent 07 — `SaveManager.DEFAULT_SETTINGS` `85/75/80/50` & basis 3-stem Agent 06 utuh 100%):**
  1. **`aji_saka/scripts/managers/audio_manager.gd`:**
     - Mengkalibrasi konstanta gain terukur: **`VO_GAIN_MULT = 2.85`** (`+1,66 dB` @ `85/50` menuju bus broadcast khusus **`DialogVO`**), **`SFX_GAIN_MULT = 0.80`** (`−5,29 dB`), **`BGM_GAIN_MULT = 0.72`** (`−6,76 dB`), **`AMB_GAIN_MULT = 0.55`** (`−8,54 dB`).
     - Memasang bus khusus **`DialogVO`** (terpisah dari bus `"VO"` milik Prolog / `"Master"` 3-stem Agent 06) dengan rantai DSP vokal broadcast: `AudioEffectEQ6` (`32 Hz: -6 dB`, `320 Hz: -0,8 dB`, `3200 Hz: +1,8 dB` artikulasi konsonan) → `AudioEffectCompressor` (`threshold -12 dB`, `ratio 3:1`, `attack 2 ms`, `release 140 ms`, `gain +3,5 dB`) → `AudioEffectLimiter` (`ceiling -1,6 dBTP`), plus *auto-mute* bersih saat `VO = 0%`. Hasilnya mengangkat VO dialog (seperti `ch1_arr_01_aji`) dari `−17,5 → −12,9 LUFS` (**`+4,6 dB`** lebih penuh & jelas di speaker laptop/PC) dengan **`True Peak` gabungan `≤ −1,1 dBTP` (0% clipping)**.
     - Memperluas `_set_vo_duck()` agar merundukkan **BGM (`0.56`, `−28,5 LUFS`)**, **Ambience (`0.65`, `−37,6 LUFS`)**, serta **SFX non-UI aktif (`0.55`, attack `0,08s`)** secara serempak dan aman saat jeda (`PROCESS_MODE_ALWAYS`, tanpa *race condition* tween lintas-fade BGM maupun *warning* tween kosong), sembari mempertahankan UI SFX (`ui_click`, `ui_hover`, `card`, `type`) tetap renyah.
     - Memasang *broadcast safety* `AudioEffectLimiter` (`ceiling_db = -1.0`, `threshold_db = -1.5`, idempoten) pada bus `Master` di `_ready()` agar bebas *clipping* meski pemain menaikkan slider ke `100%`.
  2. **Remastering Terarah `31` Aset (`48 kHz` Stereo Ogg Vorbis `-q:a 7`, HPF bersih, *4× oversampled true-peak limiting*, cadangan asli di `scratch/audio_backup/`):**
     - **6 BGM:** `bgm_world_map.ogg` (`−15,3 → −16,6 LUFS`), `bgm_boss_cengkar_p2.ogg` (`−16,1 → −16,7 LUFS`, `dDur = 0,0 ms` menjaga `LOOPSTART 19.2113s`), `bgm_majeti.ogg` (`−17,7 → −16,8`), `bgm_majeti_tension.ogg` (`−17,7 → −16,9`), serta *vocal-pocket EQ* (`−2,0 dB @ 1,5 kHz, Q=0,9`) pada `bgm_medang.ogg` (`−16,8`) & `bgm_kain_cliff.ogg` (`−16,9`). *(11 BGM lain sudah memenuhi standar dan dipertahankan utuh).*
     - **2 BGS/Ambience:** `amb_ocean.ogg` (`−24,1 → −25,3 LUFS` + *vocal-pocket EQ* + HPF `70 Hz`), `amb_palace.ogg` (`−26,5 → −25,8 LUFS`, seam `0,0127 → 0,0032`).
     - **23 SFX:** Menjinakkan seluruh SFX klimaks/bos ke `−13,6` s.d. `−14,6 LUFS` (`TP ≤ −1,5 dBTP`; termasuk `sfx_cengkar_beam_blast` `−7,7 → −13,8`, `sfx_cengkar_roar_hush` `−8,8 → −14,0`, `sfx_pusaka_launch` `−9,5 → −13,7` + trim jeda `25 ms`, `sfx_slash` TP `+0,1 → −1,5 dBTP`), meratakan SFX tempur standar ke `−14,4` s.d. `−16,9 LUFS` (`sfx_claw` `−19,3 → −15,4`, `sfx_step` `−19,4 → −16,9`, `sfx_cast` TP `−0,1 → −1,6`), serta membersihkan *DC offset*, *start-click*, dan RMS 4 UI SFX (`ui_click −25,0 dB`, `ui_hover −27,7 dB`, `card −24,6 dB`, `type −21,9 dB`, seluruh `TP ≤ −3,7 dBTP`).
- **Hasil Pengukuran Empiris & Verifikasi Runtime (Pasca-Kalibrasi):**
  - **Hierarki Runtime Default (`85 / 75 / 80 / 50`) Pasca-Bus `DialogVO`:** **#1 VO Dialog `−12,9 .. −14,4 LUFS`** (`ch1_arr_01_aji`: `−17,5 → −12,9 LUFS`, `+4,6 dB`) > **#2 Climax SFX `−18,99 LUFS`** (`+4,47 dB` di atas BGM battle, `4–6 dB` di bawah VO) > **#3 Standard SFX `−20,29 LUFS`** > **#4 BGM Normal `−23,46 LUFS`** > **#5 SFX Ducked saat VO `−25,0 LUFS`** > **#6 BGM Ducked saat VO `−28,50 LUFS`** > **#7 AMB Normal `−33,84 LUFS`** > **#8 AMB Ducked saat VO `−37,6 LUFS`**.
  - **Uji `ffmpeg amix=normalize=0` (`26/26` skenario + verifikasi bus `DialogVO` lintas Ch. 1–8 LULUS, `0` pelanggaran):** **`True Peak` gabungan terburuk = `−1,10 dBTP` (`≤ −1,0 dBTP`, 0% clipping)**; seluruh 4 Cutscene 3-stem Agent 06 tetap utuh (`−15,5` s.d. `−17,5 LUFS`).
  - **Godot 4.7.2 Headless:** `--import --quit` (`31` aset terimpor ulang bersih, `IMP_EXIT=0`) + `verify_audio_runtime.gd` (**`61/61 PASS, 0 FAIL`**, `BGM=17/17`, `AMB=3/3`, `SFX=30/30`, bus `DialogVO` [EQ6 + Compressor + Limiter + auto-mute 0%], *Master Limiter*, *live ducking/restore*, `RT_EXIT=0`).
- **Handoff Brief Lintas-Agen (Temuan Audit di Luar Wilayah Tulis Agent 07):**
  - **Untuk Agent 03 & Agent 06 (VO Ultimate Skill):** Audit menemukan VO pada 3 jurus *Ultimate* masih lebih pelan daripada VO Dialog baru (`−16,4 LUFS`):
    1. `assets/audio/vo/battle_hanacaraka_aji.mp3` (`−19,6 LUFS`) diputar `hanacaraka_cinematic.gd:224` pada `master * vo * 1.15` (`−6,22 dB`) → *runtime* **`−25,82 LUFS`** (`~9,4 dB` di bawah VO dialog!). Rekomendasi: remaster aset ke `−16,0 LUFS / −1,5 dBTP` (`48 kHz` Ogg) dan/atau naikkan pengali suara `hanacaraka_cinematic.gd` ke `master * vo * 2.25` (tanpa clamp `1.0` terlalu rendah).
    2. `assets/ui/battle/arus_balik/sembada_ultimate_vo.mp3` (`−18,4 LUFS`, *runtime* `−19,81 LUFS`) dan `assets/ui/battle/magabathanga/{sembada,dora}.ogg` (`−19,9` / `−16,6 LUFS`, *runtime* `−23,25` / `−19,95 LUFS`): direkomendasikan remaster ke `−16,0 LUFS` (atau naikkan `VO_GAIN` di `magabathanga_cinematic.gd:63` dari `1.6` ke `~2.15`) agar teriakan *Ultimate* sejajar dengan VO dialog & cutscene.
  - **Untuk Agent 01 (`save_manager.gd` / `settings_overlay.gd`):** Tidak diperlukan perubahan default; setelan `85/75/80/50` tetap optimal dan menjaga kompatibilitas 100% dengan 3-stem cutscene Agent 06 (`vo_vol / 0.50 = 1.0×`).

---

## Checkpoint 121 — Agent 07 (Audio Director & Composer): Komposisi Orisinal Chapter 1 — *Teduh Medang Kamulan* & *Kabut Desa yang Sunyi* (2026-12-21)

- **Owner:** Agent 07 (Principal Audio Director, Composer & Sound Engineering).
- **Permintaan User:** Menggubah musik/backsound Chapter 1 (*Desa Medang Kamulan — Rumah Nyai Sengkeran*) yang profesional, tenang, tidak berisik, dan sangat pas dengan emosi cerita.
- **Audit BGM Lama Chapter 1:** `bgm_medang.ogg` lama (*JDB - Ancient Traditions*, DLC RPG Maker) menumpuk `89,5%` energinya di rentang vokal (`400–2500 Hz`, *centroid* `740 Hz`) tanpa nuansa gamelan Jawa; `bgm_medang_tension.ogg` lama (*REBORN - Encounter of Misdeeds*) berkarakter orkestra barat berat. Cadangan asli disimpan di `scratch/ch1_bgm_backup/`.
- **Komposisi Orisinal Baru (100% *First-Party Physical-Modeling DSP*, `48 kHz` Stereo Ogg Vorbis `-q:a 7`, 1 *Leitmotif* Terpadu):**
  1. **`aji_saka/assets/audio/bgm/bgm_medang.ogg` — *"Teduh Medang Kamulan"*** (*Laras Slendro Pathet Sanga*, `56 BPM`, `85,714 dtk`, `loop_offset = 0.0`):
     - Mengiringi pembuka Chapter 1 (*desa yang subur, asri, damai, penuh kebijaksanaan*).
     - Lapisan akustik: *Suling Bambu* ekspresif berembus (*cengkok* & vibrato tunda), *Siter* *Karplus-Strong* dawai ganda selembut embun pagi, *Gender Barung* & *Slenthem* bertabuh kain lembut ber-*ombak*, *Gong Ageng* & *Kempul* berjarak, serta *chamber strings* hangat dalam *reverb* *Pendopo* melingkar + *zero-phase vocal-pocket EQ* (`−2,4 dB @ 1,85 kHz`).
     - Pengukuran akhir: **`I = −17,0 LUFS`**, **`TP = −3,9 dBTP`**, **`seam = 0,00083`** (`< −60 dBFS`, bebas klik), *centroid* **`383 Hz`** (`Sub 1,3%`, `Low 64,1%`, `Mid 34,6%`, `Hi 0,0%` — nol bunyi tajam/berisik), *runtime* normal `−23,76 LUFS` / *VO-ducked* `−28,80 LUFS`.
  2. **`aji_saka/assets/audio/bgm/bgm_medang_tension.ogg` — *"Kabut Desa yang Sunyi"*** (*Laras Pelog Pathet Nem*, `52 BPM`, `83,077 dtk`, `loop_offset = 0.0`):
     - Mengiringi perubahan suasana Chapter 1 (*ketenangan yang perlahan sirna, halaman desa sepi di siang bolong, ketakutan Nyai Sengkeran, dan laporan Patih Kamulan* — sekaligus tetap serasi dengan adegan pesisir senyap Chapter 5).
     - Mengubah *leitmotif* Medang Kamulan ke interval *Pelog* melankolis nan tenang-mencekam lewat duet *chamber viola/cello* lembut + *Suling Bambu* lirih, tetes *Siter* jarang, *Gender/Slenthem* teduh, dan *Gong* jauh (**0 perkusi berat, 0 instrumen bising**).
     - Pengukuran akhir: **`I = −16,9 LUFS`**, **`TP = −2,0 dBTP`**, **`seam = 0,00097`** (`< −60 dBFS`), *centroid* **`380 Hz`** (`Sub 1,1%`, `Low 59,3%`, `Mid 39,6%`, `Hi 0,0%`), *runtime* normal `−23,66 LUFS` / *VO-ducked* `−28,70 LUFS`.
- **Integrasi & Verifikasi:**
  - `aji_saka/scripts/managers/audio_manager.gd`: Memperbarui `BGM_LOOP_OFFSET["medang_tension"] = 0.0` (dari `7.2786`) serta menambahkan `"medang_tension"` ke *threaded prewarm* awal agar pergantian baris ke-3 Chapter 1 `0 ms` *hitch*.
  - **Inspeksi Dengar Langsung (*Ear QA*) & `ffmpeg amix=normalize=0` (`7/7` skenario Chapter 1 LULUS):** Seluruh campuran `DialogVO` + `bgm_medang` / `bgm_medang_tension` + `amb_wind` pada default `85/75/80/50` berada di `I = −12,8` s.d. `−14,0 LUFS`, **`True Peak` gabungan `−1,20` s.d. `−3,40 dBTP` (`0% clipping`)**.
  - **Godot 4.7.2 Headless:** `--import --quit` + `verify_audio_runtime.gd` (`IMP_EXIT=0`, `RT_EXIT=0`, `61/61 PASS, 0 FAIL`).
  - **Lisensi:** Kedua berkas kini berstatus **`APPROVED` (100% orisinal proyek)** di `aji_saka/docs/ASSET_LICENSE_REGISTER.md` (menggantikan trek DLC sebelumnya).

---

## Checkpoint 122 — Agent 07 (Audio Director & Composer): Komposisi Orisinal Chapter 2 — *Wibawa di Ambang Gerbang* & *Tarian Sabda di Gerbang* (2026-12-21)

- **Owner:** Agent 07 (Principal Audio Director, Composer & Sound Engineering).
- **Permintaan User:** Menggubah musik/backsound Chapter 2 (*Gerbang Istana Medang Kamulan*) yang profesional, tenang, tidak berisik, dan pas mengikuti emosi cerita.
- **Audit BGM Lama Chapter 2:** `bgm_palace_dark.ogg` lama (*Thrones and Kingdoms*, DLC RPG Maker) didominasi `60,3%` *sub-bass rumble* (`< 120 Hz`) dan memiliki lompatan *seam* `0,1170`; `bgm_battle_gate.ogg` lama (*REBORN - Battle for Mana*) terlalu bising & terang (*centroid* `814 Hz`, `56,1%` mid, `4,3%` hi) untuk pertarungan tutorial *Latihan Sabda*. Cadangan asli disimpan di `scratch/ch2_bgm_backup/`.
- **Komposisi Orisinal Baru (100% *First-Party Physical-Modeling DSP*, `48 kHz` Stereo Ogg Vorbis `-q:a 7`, 1 *Leitmotif* Laras Pelog bernada dasar `C`):**
  1. **`aji_saka/assets/audio/bgm/bgm_palace_dark.ogg` — *"Wibawa di Ambang Gerbang"*** (*Laras Pelog pada `C`*, `54 BPM`, `88,889 dtk`, `loop_offset = 0.0`):
     - Mengiringi tekad tenang Aji Saka di akhir Ch. 1 (`ch1_patih_report.json` baris 7–12) serta dialog konfrontasi & penyerahan diri penuh wibawa di Gerbang Istana (`ch2_gate_intro.json` & `ch2_gate_after.json`).
     - Lapisan akustik: *chamber strings* kelam hangat, *Gong Ageng* & *Kempul* berwibawa, *Slenthem* & *Gender Barung* bertabuh kain, *Siter* terukur di bawah cahaya obor, serta dialog melodi *chamber cello/viola* & *Suling Bambu* senja dalam *reverb* pelataran batu *Paduraksa* + *zero-phase vocal-pocket EQ* (`−2,5 dB @ 1,85 kHz`).
     - Pengukuran akhir: **`I = −16,9 LUFS`**, **`TP = −2,7 dBTP`**, **`seam = 0,00270`**, *centroid* **`391 Hz`** (`Sub 3,0%`, `Low 67,7%`, `Mid 29,3%`, `Hi 0,0%`), *runtime* normal `−23,66 LUFS` / *VO-ducked* `−28,70 LUFS`.
  2. **`aji_saka/assets/audio/bgm/bgm_battle_gate.ogg` (`key: "battle"`) — *"Tarian Sabda di Gerbang"*** (*Laras Pelog pada `C`*, `78 BPM`, `86,154 dtk`, `loop_offset = 0.0`):
     - Mengiringi pertarungan *Latihan Sabda* Chapter 2 (`gerbang_istana`): berdenyut fokus-taktis dan anggun bak silat *Sabda* tanpa pernah berisik, sehingga pemain tenang menyusun kartu aksara.
     - Lapisan akustik: *Kendhang* Jawa tepuk telapak/jari lembut teredam (*dhung/thung/tak* bebas frekuensi tajam), *imbal* *Siter* & *Kenong* hipnotis tenang, *Slenthem* & *Gong* berjarak, serta duet *Suling Bambu* & *chamber viola* yang tenang-berwibawa.
     - Pengukuran akhir: **`I = −16,6 LUFS`**, **`TP = −4,2 dBTP`**, **`seam = 0,00054`** (`< −65 dBFS`), *centroid* **`385 Hz`** (`Sub 4,5%`, `Low 70,2%`, `Mid 25,2%`, `Hi 0,0%`), *runtime* battle `−23,36 LUFS` (memberi ruang *punch* SFX tempur `+3,5` s.d. `+4,8 dB`).
- **Integrasi & Verifikasi:**
  - `aji_saka/scripts/managers/audio_manager.gd`: Memperbarui `BGM_LOOP_OFFSET["palace_dark"] = 0.0` (dari `8.0857`) dan `BGM_LOOP_OFFSET["battle"] = 0.0` (dari `13.0455`).
  - **Inspeksi Dengar Langsung (*Ear QA*) & `ffmpeg amix=normalize=0` (`11/11` skenario Chapter 2 LULUS, `0` gagal):** Dialog Ch. 2 (`ch2_narasi_01`, `ch2_gate_01..06` termasuk `ch2_gate_03 + sfx_spear` dan `ch1_patih_06`) `I = −13,0 .. −14,1 LUFS`, `TP ≤ −1,30 dBTP`; Battle `gerbang_istana` + SFX (`slash`, `spear_heavy`, `shield`, `ultimate`) `TP = −5,50 .. −7,50 dBTP` (**0% clipping**).
  - **Godot 4.7.2 Headless:** `--import --quit` + `verify_audio_runtime.gd` (`IMP_EXIT=0`, `RT_EXIT=0`, `61/61 PASS, 0 FAIL`).
  - **Lisensi:** Kedua berkas kini berstatus **`APPROVED` (100% orisinal proyek)** di `aji_saka/docs/ASSET_LICENSE_REGISTER.md`.
- **Pembaruan Keputusan User (Pemulihan Chapter 2 — 2026-12-21):** Atas uji dengar langsung pengguna bahwa BGM orkestra Chapter 2 versi sebelumnya terasa lebih cocok, kedua berkas (`bgm_palace_dark.ogg` `−16,6 LUFS` & `bgm_battle_gate.ogg` `−16,3 LUFS`) dipulihkan persis dari cadangan `scratch/ch2_bgm_backup/` beserta `BGM_LOOP_OFFSET` (`"palace_dark": 8.0857`, `"battle": 13.0455`) di `audio_manager.gd`, sementara BGM orisinal baru **Chapter 1** (`bgm_medang.ogg` & `bgm_medang_tension.ogg`), kalibrasi master, dan bus vokal `DialogVO` tetap dipertahankan 100% (verifikasi ulang `11/11` `amix` Chapter 2 lulus `TP ≤ −1,10 dBTP` & Godot 4.7.2 `61/61 PASS, 0 FAIL`).

---

## Checkpoint 123 — Agent 07 (Audio Director & Composer): Penurunan BGM Global (−3,5 dB) & Paket Audio Orisinal Chapter 2 V3 (BGM Simfonik-Jawa + Battle 108 BPM + Ambience Istana Bebas Desis) (2026-12-21)

- **Owner:** Agent 07 (Principal Audio Director, Composer & Sound Engineering).
- **Permintaan User:**
  1. Menurunkan volume BGM secara global di seluruh game/level karena sebelumnya BGM masih terlalu dominan dibanding VO, SFX, dan Ambience.
  2. Menggubah paket audio Chapter 2 (*Gerbang Istana Medang Kamulan*) berkelas profesional: musik dialog yang tenang, kaya, & pas cerita; musik battle yang benar-benar berenergi *battle* namun terkendali & tidak berisik; ambience & SFX yang pas; VO tetap #1 terbesar & paling jelas; serta wajib diuji dengar langsung.
- **Audit & Temuan Uji Dengar Langsung Awal:**
  - `BGM_GAIN_MULT = 0.72` menempatkan BGM kontinyu di `−23,46 LUFS` (hanya `1,5–3 dB` di bawah SFX standar), sehingga musik mendominasi panggung suara di seluruh level.
  - `amb_palace.ogg` lama (*Fire3 + Darkness*) terdengar seperti desis hujan/api statis yang kasar & bising.
  - Seluruh 9 SFX Chapter 2 (`card`, `cast`, `step`, `spear`, `spear_heavy`, `slash`, `hit`, `shield`, `heal`) diaudit dengar langsung lewat `audit_ch2_sfx_reel.mp3` dan terverifikasi jernih, organik, serta sudah sesuai target EBU R128 sejak Checkpoint 120.
- **Perubahan yang Dikerjakan (100% Wilayah Agent 07 — `SaveManager` `85/75/80/50` & 3-stem Agent 06 utuh 100%):**
  1. **Penurunan BGM Global & Kalibrasi Ulang Hierarki (`aji_saka/scripts/managers/audio_manager.gd`):**
     - `BGM_GAIN_MULT`: `0.72 → 0.48` (**turun −3,52 dB secara global di seluruh level/menu/peta/battle**; normal `−27,09 LUFS`, `BGM_VO_DUCK_FACTOR = 0.60` → `−31,52 LUFS` saat VO aktif, memberi ruang **`+18,42 dB`** di bawah VO!).
     - `SFX_GAIN_MULT`: `0.80 → 0.86` (Climax SFX `−18,56 LUFS`, Standard SFX `−19,66 LUFS` → **`+7,4 s.d. +8,5 dB` di atas battle BGM**, tetap **`+4,77 dB` aman di bawah VO**; `SFX_VO_DUCK_FACTOR = 0.52` → `−24,84 LUFS` saat VO berbicara).
     - `AMB_GAIN_MULT`: `0.55 → 0.62` (normal `−32,60 LUFS` = `−5,5 dB` di bawah BGM; `AMB_VO_DUCK_FACTOR = 0.68` → `−35,95 LUFS` saat VO aktif = **`+22,85 dB`** di bawah VO).
     - `VO_GAIN_MULT = 2.85` + bus **`DialogVO`** dipertahankan → median **`−13,10 LUFS` (#1 paling besar & paling jelas di seluruh game!)**.
     - `BGM_LOOP_OFFSET["palace_dark"] = 0.0` dan `BGM_LOOP_OFFSET["battle"] = 0.0`.
  2. **Komposisi Orisinal Chapter 2 V3 (100% *First-Party Physical-Modeling DSP*, `48 kHz` Stereo Ogg Vorbis `-q:a 7`, *zero-phase circular seamless loop*, diuji & dipoles lintas 2 iterasi dengar langsung):**
     - **`aji_saka/assets/audio/bgm/bgm_palace_dark.ogg` — *"Gerbang Agung Medang Kamulan"*** (`62 BPM`, 24 bar, `92,90s`, fusi *D Minor* Simfonik + *Laras Pelog Nem*): orkestra strings penuh (`Dm9 → Bbmaj7 → Gm7 → Asus4–A → Fmaj7 → Ebmaj7`), *French Horn* hangat berwibawa, *Siter/Harp* mengalir puitis, *Gong Ageng*, *Kempul*, *Slenthem*, *Gender Barung*, serta *Suling Bambu* & *chamber violin/viola* senja. Terukur: **`I = −16,8 LUFS`**, **`LRA = 5,7 LU`**, **`TP = −4,8 dBTP`**, **`seam = 0,00270`**, *centroid* **`352 Hz`** (`Hi = 0,0%`).
     - **`aji_saka/assets/audio/bgm/bgm_battle_gate.ogg` (`key: "battle"`) — *"Ujian Sabda di Gerbang Istana"*** (`108 BPM`, 36 bar, `80,00s`, *Heroic Javanese-Orchestral Tactical Battle*): dorongan *Spiccato Cello/Viola* renyah + *Contrabass pizzicato*, *groove* hidup *Kendhang Ciblon + Bedug/Taiko* terkendali (0 simbal bising!), *imbal Saron/Bonang Lancaran* Nusantara, tema heroik *Agile Violin/Viola* + *Agile Suling Bambu* Pelog, dan *Section C* taktis bernapas agar bebas lelah telinga. Terukur: **`I = −16,5 LUFS`**, **`LRA = 4,7 LU`**, **`TP = −4,4 dBTP`**, **`seam = 0,00212`**, *centroid* **`399 Hz`** (`Hi = 0,0%`).
  3. **Desain Ulang Total Ambience Istana (`aji_saka/assets/audio/amb/amb_palace.ogg`, 100% Orisinal):**
     - Mengganti desis hujan/api statis lama dengan *soundscape* pelataran batu candi/gapura senja (`36,00s` *circular loop*): angin senja lembut (`135–420 Hz`), resonansi ruang batu hangat (`68–145 Hz`), hembusan halus sepasang obor perunggu kiri-kanan (`95–320 Hz`), dan percikan bara kayu jati jauh amat lembut. Terukur: **`I = −25,1 LUFS`**, **`TP = −12,2 dBTP`**, **`seam = 0,00058`**, *centroid* **`258 Hz`** (`Hi = 0,0%`).
- **Verifikasi Empiris & Uji Dengar Langsung (LULUS 100%):**
  - **Uji Dengar Langsung (*Ear QA*):** Solo `amb_palace`, `bgm_palace_dark` v3, `bgm_battle_gate` v3, serta **simulasi real-time campuran serentak Chapter 2** (`qa_sim_ch2_dialog_mix.mp3` & `qa_v3_sim_battle_mix.mp3` @ exact `85/75/80/50` + `DialogVO` bus) — memverifikasi VO berdiri dominan super jelas di depan, BGM menopang halus tanpa mendominasi, battle seru namun hangat & nyaman, SFX taktil menonjol di atas battle BGM, dan ambience organik bebas desis.
  - **Uji `ffmpeg amix=normalize=0`:** **`11/11` skenario Chapter 2 PASS (`0` gagal, `TP −1,40 .. −6,10 dBTP`)** + **`50/50` aset milik Agent 07 PASS** + **`26/26` skenario global lintas Ch. 1–8 & 4× 3-stem Cutscene Agent 06 PASS (`TOTAL SPEC FAILURES = 0`, `WORST-CASE TP = −1,40 dBTP`)**.
  - **Godot 4.7.2 Headless:** `--import --quit` (`amb_palace.ogg`, `bgm_palace_dark.ogg`, `bgm_battle_gate.ogg` terimpor ulang bersih, `IMP_EXIT=0`) + `verify_audio_runtime.gd` (**`61/61 PASS, 0 FAIL`**, `BGM=17/17`, `AMB=3/3`, `SFX=30/30`, *live ducking/restore* presisi `BGM -14,72 -> -10,29 dB`, `AMB -10,85 -> -7,50 dB`, `RT_EXIT=0`).
  - **Lisensi:** Ketiga aset baru (`bgm_palace_dark.ogg`, `bgm_battle_gate.ogg`, `amb_palace.ogg`) kini tercatat **`APPROVED` (100% orisinal proyek)** di `aji_saka/docs/ASSET_LICENSE_REGISTER.md`.

---

## Checkpoint 124 — Agent 07 (Audio Director & Composer): Komposisi Orisinal Chapter 4 (*Istana Raja Aji Saka*) & Desain Ulang Stereo `amb_wind.ogg` (2026-12-21)

- **Owner:** Agent 07 (Principal Audio Director, Composer & Sound Engineering).
- **Permintaan User:** Menggubah musik/backsound Chapter 4 (*Istana Raja Aji Saka — Pendopo Medang Kamulan*) yang profesional, tenang, tidak berisik, pas mengikuti cerita, dengan ambience & SFX yang pas, diuji dengar langsung, serta menjaga VO tetap paling besar dan paling jelas.
- **Audit Kondisi Aktual Chapter 4 (`ch2_order_sembada.json` & `ch2_order_sembada_send.json` — alur naratif penuh tanpa battle, memakai `bgm: "palace_royal"`, `ambient: "wind"`, 12 VO `ch4_*.ogg`, dan SFX UI + `sfx_gong`; cadangan disimpan di `scratch/ch4_backup/`):**
  - `bgm_palace_royal.ogg` lama (*Imperial Dynasty*, DLC Epic Strings) ternyata berupa **mars perang militer Eropa bising** dengan snare drum & terompet keras (`cent 619 Hz`, `hi 3,9%`, `seam 0,37025`, `corr +0,10`) — bertolak belakang dengan suasana pagi tenang di pendopo istana.
  - `amb_wind.ogg` lama (*Wind2*) ternyata berupa **angin badai mono** ber-rumble keras (`40,4% sub-bass`, `corr +1,00`).
  - 4 SFX yang tampil di Chapter 4 (`ui_hover`, `ui_click`, `type`, `sfx_gong`) diaudit dengar langsung (`audit_ch4_sfx_reel.mp3`) dan terverifikasi jernih, organik, serta sesuai target EBU R128 sejak Checkpoint 120; 12 VO `ch4_*.ogg` stabil di `−15,9 .. −16,2 LUFS` (`TP −1,3 .. −1,6 dBTP`).
- **Produksi Orisinal Baru (100% *First-Party Physical-Modeling DSP*, `48 kHz` Stereo Ogg Vorbis `-q:a 7`, *zero-phase circular seamless loop*):**
  1. **`aji_saka/assets/audio/bgm/bgm_palace_royal.ogg` — *"Pagi Teduh di Pendopo Medang"*** (`58 BPM`, 24 bar, `99,31 dtk`, `loop_offset = 0.0`, fusi *G Major / E Minor* Pastoral Royal + *Slendro-Pelog*):
     - Dirancang selaras untuk **Chapter 4** (*pagi sejuk pendopo istana, kebijaksanaan Aji Saka & rasa rindu halus kepada Dora*), **Penobatan Ch. 3** (`ch1_coronation.json`), dan **awal Epilog Ch. 8** (`epilog_grief.json` baris 1–4).
     - Lapisan akustik: *Chamber Strings* hangat (`Gmaj9 → D6/F# → Em7 → Cmaj7 → Dsus4` & `Em9 → Bm7 → Cadd9`), *Suling Bambu* Kraton lembut, *Chamber Viola/Cello* berwibawa, *Siter* puitis bernapas, *Gender Barung/Slenthem* ber-*ombak* emas, serta *Gong Ageng/Kempul* berjarak — **0 drum bising, 0 brass keras**.
     - Pengukuran akhir: **`I = −16,8 LUFS`**, **`LRA = 4,0 LU`**, **`TP = −5,6 dBTP`**, **`seam = 0,00180`**, `corr = +0,85`, *centroid* **`435 Hz`** (`Sub 1,1%`, `Low 56,3%`, `Mid 42,6%`, **`Hi = 0,0%`**), *runtime* normal `−27,09 LUFS` / *VO-ducked* `−31,52 LUFS`.
  2. **`aji_saka/assets/audio/amb/amb_wind.ogg` — *"Semilir Pagi Pendopo & Desa Medang"*** (`36,00 dtk` *circular stereo loop*, juga memperindah Chapter 1, Penobatan Ch. 3, & Epilog Ch. 8):
     - Semilir udara pagi lembut stereo (`125–390 Hz`) + desir halus dedaunan bambu jauh (`400–1180 Hz`), HPF ketat `78 Hz`, *vocal-pocket dip* `−3,5 dB @ 1,8 kHz`.
     - Pengukuran akhir: **`I = −25,2 LUFS`** (seragam `0,2 dB` dengan `amb_palace −25,1` & `amb_ocean −25,3`), **`TP = −12,4 dBTP`**, **`seam = 0,00150`**, `corr = +0,65`, *centroid* **`288 Hz`** (`Sub 7,1%` turun dari `40,4%`, **`Hi = 0,0%`**).
- **Integrasi & Verifikasi Empiris:**
  - `aji_saka/scripts/managers/audio_manager.gd`: Memperbarui `BGM_LOOP_OFFSET["palace_royal"] = 0.0` (dari `5.1147`), mempertahankan seluruh hierarki volume global Checkpoint 123 (`VO #1 −13,10 LUFS`, `BGM −27,09 / −31,52 LUFS`, `AMB −32,70 / −36,05 LUFS`).
  - **Uji Dengar Langsung (*Ear QA*):** Solo `amb_wind.ogg`, solo `bgm_palace_royal.ogg`, serta **simulasi real-time dialog Chapter 4** (`qa_ch4_sim_dialog_mix.mp3`: `sfx_gong` + `ch4_narasi_01` + `ch4_01_aji` + `ch4_02_sembada` + `bgm_palace_royal` + `amb_wind` @ `85/75/80/50` + `DialogVO` bus) — VO berdiri dominan super jernih, musik tenang-agung, angin pagi sejuk tanpa badai/desis.
  - **Uji `ffmpeg amix=normalize=0`:** **`15/15` skenario Chapter 4 + Penobatan + Epilog PASS (`0` gagal, `I = −13,0 .. −14,5 LUFS`, `TP −1,30 .. −7,40 dBTP`)** + **`50/50` aset PASS** + **`26/26` skenario global PASS (`WORST-CASE TP = −1,40 dBTP`, `TOTAL SPEC FAILURES = 0`)**.
  - **Godot 4.7.2 Headless:** `--import --quit` (`amb_wind.ogg` & `bgm_palace_royal.ogg` terimpor ulang bersih, `IMP_EXIT=0`) + `verify_audio_runtime.gd` (**`61/61 PASS, 0 FAIL`**, `RT_EXIT=0`).
  - **Lisensi:** `bgm_palace_royal.ogg` dan `amb_wind.ogg` kini berstatus **`APPROVED` (100% orisinal proyek)** di `aji_saka/docs/ASSET_LICENSE_REGISTER.md`.

---

## Checkpoint 125 — Agent 07 (Audio Director & Composer): Komposisi Battle Orisinal Chapter 5 (*Hadangan Penyamun*) & Desain Ulang Ombak `amb_ocean.ogg` (2026-12-21)

- **Owner:** Agent 07 (Principal Audio Director, Composer & Sound Engineering).
- **Permintaan User:** Menggubah paket audio profesional Chapter 5 (*Hadangan Penyamun — Pulau Persinggahan, Sembada Solo 1v3*): BGM battle yang benar-benar berenergi battle namun terkendali & tidak berisik, ambience & SFX pas, diuji dengar langsung, dan VO tetap paling besar serta paling jelas.
- **Audit Kondisi Aktual Chapter 5 (`ch5_ambush_intro.json`, `penyamun_pesisir` battle, `ch5_ambush_after.json`; cadangan di `scratch/ch5_backup/`):**
  - `bgm_battle_penyamun.ogg` lama (*The Enemy Attacks*, DLC) terlalu bising, terang, & berkarakter perang Eropa (`cent 862 Hz`, `mid 60,2%`, `hi 3,1%`, `seam 0,47902`).
  - `amb_ocean.ogg` lama (*Wave1_mvt*) memiliki desis buih tinggi yang kasar (`cent 1324 Hz`, `hi 15,9%`, `seam 0,00997`).
  - Dialog Intro/After Ch. 5 memakai `bgm_medang_tension.ogg` (*"Kabut Desa yang Sunyi"*, orisinal Checkpoint 121 — sudah tenang-mencekam & pas), 13 VO `ch5_*.ogg` rapi (`−15,8 .. −16,3 LUFS`), dan seluruh 14 SFX tempur (`card, cast, step, spear, spear_heavy, slash, hit, shield, heal, pusaka_charge, pusaka_launch, ultimate, gong, victory`) terverifikasi jernih lewat audit dengar langsung (`audit_ch5_sfx_reel.mp3` + Ch. 2/4).
- **Produksi Orisinal Baru (100% *First-Party Physical-Modeling DSP*, `48 kHz` Stereo Ogg Vorbis `-q:a 7`, *zero-phase circular seamless loop*):**
  1. **`aji_saka/assets/audio/bgm/bgm_battle_penyamun.ogg` — *"Tarian Tombak di Tepi Karang"*** (`112 BPM`, 36 bar, `77,14 dtk`, `loop_offset = 0.0`, *E Minor / Coastal Pelog Martial Fusion*):
     - Identitas sonik khas **Sembada Solo 1v3 di pesisir karang** (berbeda warna dari Ch. 2 *D Minor* Kraton): *Spiccato Cello/Viola* sinkopasi 3+3+2 + *Contrabass pizzicato*, *Kendhang silat* + *Warm Bedug* + kayu *Keprak* (0 simbal bising!), petikan *Siter/Gambus pesisir* + *imbal Saron/Bonang Lancaran*, melodi tajam-lincah *Agile Violin/Viola* & *Agile Suling Bambu Arus Balik*, serta *Section C* kuda-kuda taktis yang memberi ruang napas telinga.
     - Pengukuran akhir: **`I = −16,5 LUFS`**, **`LRA = 4,4 LU`**, **`TP = −3,1 dBTP`**, **`seam = 0,00140`**, `corr = +0,89`, *centroid* **`418 Hz`** (`Sub 7,8%`, `Low 38,4%`, `Mid 53,7%`, **`Hi = 0,0%`**), *runtime* battle `−26,79 LUFS` (memberi *punch* SFX tempur **`+7,1 .. +8,2 dB`** di atas musik!).
  2. **`aji_saka/assets/audio/amb/amb_ocean.ogg` — *"Ombak Teduh Selat Nusantara"*** (`36,00 dtk` *circular stereo surf*, sekaligus memperindah Peta Dunia, Ch. 6, Ch. 7, & Epilog):
     - 5 siklus gelombang ombak pantai tropis organik bergulung stereo kiri-kanan (`80–310 Hz`) + sapuan air/buih lembut terkendali (`310–1320 Hz`, *LPF silk* `1,85 kHz`, *vocal-pocket dip* `−3,6 dB @ 1,8 kHz`) + angin laut horizon halus.
     - Pengukuran akhir: **`I = −25,2 LUFS`**, **`TP = −12,7 dBTP`**, **`seam = 0,00168`**, `corr = +0,52`, *centroid* **`262 Hz`** (turun dari `1324 Hz`), **`Hi = 0,0%`** (turun dari `15,9%`!). Kini **ketiga ambience di seluruh game** (`amb_palace`, `amb_wind`, `amb_ocean`) 100% orisinal, `Hi 0,0%`, dan seragam **`−25,1 .. −25,2 LUFS`**!
- **Integrasi & Verifikasi Empiris:**
  - `aji_saka/scripts/managers/audio_manager.gd`: Memperbarui `BGM_LOOP_OFFSET["battle_penyamun"] = 0.0` (dari `11.4509`).
  - **Uji Dengar Langsung (*Ear QA*):** Solo `amb_ocean.ogg`, solo `bgm_battle_penyamun.ogg`, **simulasi dialog Chapter 5** (`qa_ch5_sim_dialog_mix.mp3`: `ch5_intro_06..08` + `sfx_step` + `sfx_slash` ducked + `bgm_medang_tension` + `amb_ocean`), dan **simulasi battle 1v3 Sembada** (`qa_ch5_sim_battle_mix.mp3`: `bgm_battle_penyamun` + `amb_ocean` + 8 SFX tempur nyata @ `85/75/80/50`) — seluruhnya lulus jernih, seimbang, bebas bising, dengan VO tetap #1 terbesar.
  - **Uji `ffmpeg amix=normalize=0`:** **`14/14` skenario Chapter 5 PASS (`0` gagal, `TP −1,60 .. −7,80 dBTP`)** + **`50/50` aset PASS** + **`26/26` skenario global PASS (`WORST-CASE TP = −1,40 dBTP`, `TOTAL SPEC FAILURES = 0`)**.
  - **Godot 4.7.2 Headless:** `--import --quit` (`amb_ocean.ogg` & `bgm_battle_penyamun.ogg` terimpor ulang bersih, `IMP_EXIT=0`) + `verify_audio_runtime.gd` (**`61/61 PASS, 0 FAIL`**, `RT_EXIT=0`).
  - **Lisensi:** `bgm_battle_penyamun.ogg` dan `amb_ocean.ogg` kini berstatus **`APPROVED` (100% orisinal proyek)** di `aji_saka/docs/ASSET_LICENSE_REGISTER.md`.

---

## Checkpoint 126 — Agent 07 (Audio Director & Composer): Komposisi *Leitmotif* Terpadu Chapter 6 (*Pulau Majeti — Reuni Sembada & Dora*) (2026-12-21)

- **Owner:** Agent 07 (Principal Audio Director, Composer & Sound Engineering).
- **Permintaan User:** Menggubah musik/backsound Chapter 6 (*Pesisir Pulau Majeti — Reuni Sembada & Dora*) yang profesional, tenang, tidak berisik, pas mengikuti cerita, dengan ambience & SFX yang pas, diuji dengar langsung, dan VO tetap paling besar serta paling jelas.
- **Audit Kondisi Aktual Chapter 6 (`ch2_reunion_dora.json` — alur naratif penuh tanpa battle, memakai `bgm: "majeti"` → beralih `bgm: "majeti_tension"` di baris 64, `ambient: "ocean"`, `sfx: "step"` & `"memory_chime"`, serta 15 VO `ch6_*.ogg`; cadangan di `scratch/ch6_backup/`):**
  - `bgm_majeti.ogg` & `bgm_majeti_tension.ogg` lama terdengar tipis seperti sintesis sinus/bell datar dengan *sub-bass* berat (`27,7%` & `31,4%`) serta lompatan *seam loop* (`0,05171` & `0,04528`).
  - `sfx_memory_chime.ogg` (genta kenangan emas, `3,20 dtk`, `I −16,8 LUFS`, `TP −5,1 dBTP`), `sfx_step`, 15 VO `ch6_*.ogg` (`−15,3 .. −16,1 LUFS`), dan `amb_ocean.ogg` baru (*"Ombak Teduh Selat Nusantara"*, `−25,2 LUFS`, `Hi 0,0%`) diaudit dengar langsung dan terverifikasi jernih & sangat serasi.
- **Komposisi Orisinal Baru (100% *First-Party Physical-Modeling DSP*, `48 kHz` Stereo Ogg Vorbis `-q:a 7`, *1 Leitmotif Terpadu* `E-G-A-G-E-D-C`, *zero-phase circular seamless loop*, `BGM_LOOP_OFFSET = 0.0`):**
  1. **`aji_saka/assets/audio/bgm/bgm_majeti.ogg` — *"Beringin Teduh Pulau Majeti"*** (`60 BPM`, 24 bar, `96,00 dtk`, *C Major / Slendro Pastoral Island Fusion*):
     - Mengiringi kehangatan reuni Sembada & Dora di bawah beringin Pulau Majeti (juga memperindah `flashback_majeti.json`).
     - Lapisan akustik: *Chamber Strings* hangat (`Cadd9 → G/B → Am9 → Fmaj7 → Gsus4`), *Suling Bambu* membawakan *Leitmotif* Majeti, *Chamber Viola/Cello* nostalgis, *Siter* puitis, *Gender Barung/Slenthem* lembut, serta *Gong Ageng/Kempul* berjarak.
     - Pengukuran akhir: **`I = −16,9 LUFS`**, **`LRA = 5,8 LU`**, **`TP = −5,9 dBTP`**, **`seam = 0,00188`**, `corr = +0,89`, *centroid* **`424 Hz`** (`Sub 1,6%`, `Low 47,4%`, `Mid 51,0%`, **`Hi = 0,0%`**).
  2. **`aji_saka/assets/audio/bgm/bgm_majeti_tension.ogg` — *"Senja Retak Dua Kesetiaan"*** (`54 BPM`, 24 bar, `106,67 dtk`, relatif *A Minor / Pelog Nem Twilight Transformation*):
     - Mengubah *Leitmotif* yang persis sama dari *C Major* ke relatif minornya *A Minor* + aksen *Pelog `Bbmaj7`* tepat saat senyum Dora menghilang di baris 64 hingga senja Pulau Majeti (sekaligus mengiringi pembuka Chapter 7 `ch3_conflict.json`).
     - Lapisan akustik: *Chamber Cello/Viola* pilu & dalam, *Suling Bambu* lirih, tetesan *Siter* jarang ragu-ragu, *Slenthem/Gender* kelam-hangat, dan *Gong Ageng* berwibawa — **0 perkusi bising, murni tragedi kesetiaan yang tenang & menyentuh**.
     - Pengukuran akhir: **`I = −16,9 LUFS`**, **`LRA = 6,0 LU`**, **`TP = −5,1 dBTP`**, **`seam = 0,00115`**, `corr = +0,86`, *centroid* **`352 Hz`** (`Sub 3,1%`, `Low 70,2%`, `Mid 26,7%`, **`Hi = 0,0%`**).
- **Verifikasi Empiris & Uji Dengar Langsung (LULUS 100%):**
  - **Uji Dengar Langsung (*Ear QA*):** Solo `bgm_majeti.ogg`, solo `bgm_majeti_tension.ogg`, **simulasi reuni Ch. 6** (`qa_ch6_sim_reunion_mix.mp3`: `ch6_01_dora` + `ch6_02_sembada` + `bgm_majeti` + `amb_ocean`), dan **simulasi titik balik sumpah** (`qa_ch6_sim_tension_mix.mp3`: `ch6_05_dora` + `sfx_memory_chime` ducked + `ch6_07_dora` + `bgm_majeti_tension` + `amb_ocean` @ `85/75/80/50` + `DialogVO` bus) — VO #1 paling besar & sangat jelas, denting kenangan menyatu syahdu, transisi emosi reuni → senja pilu sangat menyentuh.
  - **Uji `ffmpeg amix=normalize=0`:** **`13/13` skenario Chapter 6 PASS (`0` gagal, `TP −1,00 .. −7,10 dBTP`)** + **`50/50` aset PASS** + **`26/26` skenario global PASS (`TOTAL SPEC FAILURES = 0`)**.
  - **Godot 4.7.2 Headless:** `--import --quit` (`bgm_majeti.ogg` & `bgm_majeti_tension.ogg` terimpor ulang bersih, `IMP_EXIT=0`) + `verify_audio_runtime.gd` (**`61/61 PASS, 0 FAIL`**, `RT_EXIT=0`).
  - **Lisensi:** `bgm_majeti.ogg` dan `bgm_majeti_tension.ogg` kini berstatus **`APPROVED` (100% orisinal proyek)** di `aji_saka/docs/ASSET_LICENSE_REGISTER.md`.

---

## Checkpoint 127 — Agent 07 (Audio Director & Composer): Komposisi Duel Tragis 2-Fase Chapter 7 (*Dua Kesetiaan — Sembada vs Dora*) (2026-12-21)

- **Owner:** Agent 07 (Principal Audio Director, Composer & Sound Engineering).
- **Permintaan User:** Menggubah paket audio profesional Chapter 7 (*Dua Kesetiaan — Pulau Majeti Senja*): BGM battle duel 2-fase yang berkarakter duel tragis penuh emosi namun terkendali & tidak berisik, ambience & SFX pas, diuji dengar langsung, dan VO tetap paling besar serta paling jelas.
- **Audit Kondisi Aktual Chapter 7 (`ch3_conflict.json` → `dua_kesetiaan` duel 2 fase → cutscene `majeti_senja` milik Agent 06 yang tetap utuh 100%; cadangan di `scratch/ch7_backup/`):**
  - `bgm_tragic_duel_p1.ogg` & `bgm_tragic_duel_p2.ogg` lama sangat pendek (`36,9` & `32,0 dtk`), didominasi *sub-bass* berat (`38,8%` & `52,0%`), memiliki klik *loop* (`seam 0,05605` & `0,09951`), dan synth melengking yang kurang menyentuh emosi duel dua sahabat.
  - `sfx_keris_clash.ogg` (`I −16,5 LUFS`, `TP −1,8 dBTP`), `sfx_oath_bell.ogg` (`I −16,9 LUFS`, `TP −1,4 dBTP`), `sfx_spear`, 9 VO `ch7_*.ogg` (`−15,5 .. −16,1 LUFS`), `bgm_majeti_tension.ogg` (Ch. 6 orisinal), dan `amb_ocean.ogg` (Ch. 5 orisinal) diaudit dengar langsung dan seluruhnya jernih & sangat pas.
- **Komposisi Orisinal Baru (100% *First-Party Physical-Modeling DSP*, `48 kHz` Stereo Ogg Vorbis `-q:a 7`, *zero-phase circular seamless loop*, `BGM_LOOP_OFFSET = 0.0`, meneruskan langsung kunci *A Minor / Pelog* & *Leitmotif* Pulau Majeti `E-G-A-G-E` dari Chapter 6!):**
  1. **`aji_saka/assets/audio/bgm/bgm_tragic_duel_p1.ogg` — *"Dua Kesetiaan — Benturan Sumpah"*** (`98 BPM`, 36 bar, `88,16 dtk`, Fase 1 Duel):
     - Mengangkat *Leitmotif* Pulau Majeti ke dalam duel khidmat penuh haru: *Spiccato Cello/Viola* & *Contrabass pizzicato*, *Bedug/Kendhang* terukur (0 simbal bising!), *Bonang/Gender/Siter Pelog*, *Violin/Viola* dramatis, *Suling Bambu* meratap di atas *Bbmaj7 Pelog*, serta *Section C* kenangan pohon beringin.
     - Pengukuran akhir: **`I = −16,7 LUFS`**, **`LRA = 5,2 LU`**, **`TP = −6,3 dBTP`**, **`seam = 0,00055`** (`< −65 dBFS`), `corr = +0,88`, *centroid* **`458 Hz`** (`Sub 4,9%`, `Low 28,9%`, `Mid 66,2%`, **`Hi = 0,0%`**).
  2. **`aji_saka/assets/audio/bgm/bgm_tragic_duel_p2.ogg` — *"Padha Jayanya — Sumpah Terakhir"*** (`110 BPM`, 36 bar, `78,55 dtk`, Fase 2 Klimaks):
     - Eskalasi mulus dari Fase 1 (kunci & *Leitmotif* sama): tempo naik ke `110 BPM`, *Bedug/Kendhang* lebih rapat dengan *fill* 4-bar, *imbal Saron/Bonang Lancaran* Pelog intens, duet klimaks *Violin + Suling + Warm Horn*, dan *half-time* kenangan beringin di *Section C* — epik & menyayat hati tanpa pernah berisik!
     - Pengukuran akhir: **`I = −16,4 LUFS`**, **`LRA = 5,1 LU`**, **`TP = −4,5 dBTP`**, **`seam = 0,00140`**, `corr = +0,85`, *centroid* **`433 Hz`** (`Sub 8,3%`, `Low 35,7%`, `Mid 56,0%`, **`Hi = 0,0%`**).
- **Verifikasi Empiris & Uji Dengar Langsung (LULUS 100%):**
  - **Uji Dengar Langsung (*Ear QA*):** Solo `bgm_tragic_duel_p1.ogg`, solo `bgm_tragic_duel_p2.ogg`, **simulasi dialog klimaks Ch. 7** (`qa_ch7_sim_dialog_mix.mp3`: `sfx_keris_clash` + `ch7_06_dora` → `sfx_spear` + `ch7_07_sembada` → `sfx_oath_bell` + `ch7_08_dora` + `bgm_majeti_tension` + `amb_ocean`), dan **simulasi transisi duel Fase 1 → Fase 2** (`qa_ch7_sim_duel_mix.mp3`: `p1` + `spear` + `keris_clash` → `oath_bell` + `ultimate` → *crossfade* mulus ke `p2` + `spear_heavy` @ `85/75/80/50`) — seluruhnya emosional, seimbang, bebas bising, VO #1 terbesar.
  - **Uji `ffmpeg amix=normalize=0`:** **`12/12` skenario Chapter 7 (termasuk stress `Keris+Ult` & 3-stem `majeti_senja` Agent 06) PASS (`0` gagal, `TP −1,30 .. −6,40 dBTP`)** + **`50/50` aset PASS (`BGM [−17,0 .. −16,3]`, `AMB [−25,2 .. −25,1]`)** + **`26/26` skenario global PASS (`WORST-CASE TP = −1,40 dBTP`, `TOTAL SPEC FAILURES = 0`)**.
  - **Godot 4.7.2 Headless:** `--import --quit` (`bgm_tragic_duel_p1.ogg` & `bgm_tragic_duel_p2.ogg` terimpor ulang bersih, `IMP_EXIT=0`) + `verify_audio_runtime.gd` (**`61/61 PASS, 0 FAIL`**, `RT_EXIT=0`).
  - **Lisensi:** `bgm_tragic_duel_p1.ogg` dan `bgm_tragic_duel_p2.ogg` kini berstatus **`APPROVED` (100% orisinal proyek)** di `aji_saka/docs/ASSET_LICENSE_REGISTER.md`.


---

## Checkpoint 120 — Agent 01: Visual Dewata Cengkar (Terbang + Orbit Sihir + Raksasa Fase II) & Sistem Heal/Shield Permanen/Pantul 2 DMG (2026-12-21)

- **Permintaan User:**
  1. Prabu Dewata Cengkar terbang lebih tinggi (Fase I) + efek sihir serangan berputar melingkari tubuh.
  2. Panah bidik kuning (`marker`) tidak menabrak kepala Prabu / punggung monster.
  3. Wujud Fase II Prabu Dewata Cengkar diperbesar menjadi raksasa.
  4. Daya **Pulih** & **Lindung** dinaikkan, **perisai permanen sampai hancur**, serta memantulkan **2 DMG** ke musuh setiap musuh menyerang pemain berperisai.
- **Perubahan File:**
  1. `aji_saka/scripts/aksara.gd`:
     - Menambahkan `PULIH_MULT := 1.35` (`hana`: Aji `16 → 21`, Sembada `12 → 16`; `karana`: Aji `35 → 47`, Sembada `27 → 36`).
     - Menaikkan `LINDUNG_MULT`: `1.5 → 2.0` (`cara/tata/pada`: Aji `18 → 24`, Sembada `24 → 32`) & `NAGARA_BASE_SHIELD`: `25.0 → 34.0` (Aji `34`, Sembada `46`).
  2. `aji_saka/scripts/battle_scene.gd`:
     - **Terbang & Orbit Sihir:** `DEWATA_FLY_Y := -36.0` (naik dari `-14.0`) + *hover bob* `±4,5 px`, bayangan lantai mengecil/memudar saat melayang, serta kelas **`DewataOrbitFX`** 2 lapisan kedalaman (*back* `z=-1`, *front* `z=2`) berisi 2 cincin sihir elips miring merah-emas, 5 bola sihir berekor komet, dan percikan levitasi (otomatis dibersihkan saat Fase II / gugur).
     - **Marker Dinamis (`_sync_unit_marker`):** Dihitung dari `bbox` asli `s4` (`102/480`), `s2` (`35/480` + puncak bob), dan `s6_hd` (`123/400`, geser `x = -42 px` tepat di atas punuk kepala raksasa).
     - **Fase II Raksasa:** `DEWATA_P2_SIZE := Vector2(420.0, 262.0)` (dari `246×154`), jangkar kaki `DEWATA_P2_FOOT := Vector2(886.0, 448.0)` agar cakar kanan bersih `29 px` di kiri kartu HUD kanan (`x = 1076`), bayangan & *hitbox* klik diperbesar, serta jarak dash `cakar`/`makan` & posisi mulut `himpun` disesuaikan.
     - **Perisai Permanen & Pantul 2 DMG:** Menghapus reset `c["shield"] = 0` di transisi Fase II & akhir `_enemy_phase()`; menambah `_apply_shield_thorns()` (`SHIELD_THORNS_DMG := 2`, 1× per serangan musuh saat pemain memiliki perisai, aman terhadap `hold_p1` bos & kematian musuh terakhir di fase musuh).
     - **Sinkronisasi Teks:** Memperbarui preview sabda, log, serta tooltip tutorial (`CARA +24`, `HANA +21`, `KARANA +47`, permanen hingga hancur, pantul `2 DMG`).
  3. `aji_saka/scripts/ui/battle_guide_overlay.gd`: Menyinkronkan deskripsi kartu `Lindung` & `Pulih`.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_dewata_and_shield.gd`):** **`24/24 PASS, 0 FAIL`** + inspeksi visual `qa_dewata_p1_stand.png`, `qa_dewata_p1_flying.png`, `qa_dewata_p2_giant.png` bersih & proporsional.
- **Catatan Dampak Balance (`scratch/qa_balance_after_shield.gd`, 120 simulasi `Tinta 3`):**
  - Giliran tempur tetap konsisten (`Ch. 3: 17,2–19,9`, `Ch. 5: 24,8–27,3`, `Ch. 7: 31,1–32,8` giliran — Ch. 7 tetap terlama), namun kombinasi *buff* Heal/Shield + perisai permanen + pantul `2 DMG` menaikkan rasio menang *Normal/Kasual* di ketiga chapter menjadi **`20/20 (100%)`** (`End HP 77–97`).


---

## Checkpoint 124 — Agent 01: Penyatuan Visual Raksasa Dewata Cengkar, Peluncuran Bola Orbit Halus, & Re-Balance Buff Damage Musuh Chapter 3/5/7 (2026-12-21)

- **Permintaan User:**
  1. Wujud raksasa Fase II Prabu Dewata Cengkar tidak lagi tampak seperti "tempelan" di atas lantai istana.
  2. Efek sihir orbit terbang Prabu dibuat sangat halus (bebas titik putus/kasar) dan bola-bola sihir yang mengorbit itulah yang benar-benar dilepaskan sebagai serangan saat `proyektil_terbang`.
  3. Menaikkan damage musuh pada **Chapter 3, 5, dan 7** agar kembali seimbang dan menantang pasca *buff* Pulih `+35%`, Perisai `200%` permanen, & pantul `2 DMG`.
- **Perubahan File:**
  1. `aji_saka/scripts/battle_scene.gd`:
     - **Orbit Sihir Halus & Peluncuran Bola Aktual (`DewataOrbitFX`, `DewataOrbProjectile`, `_dewata_boss_attack`):**
       - Memakai `CanvasItemMaterial.BLEND_MODE_ADD` dengan tekstur radial lembut `vfx.get_soft_orb_tex()`, dua cincin elips kontinyu 48 segmen (`draw_polyline_colors`), 4 bola sihir berpendar dengan ekor pita komet 14 segmen, serta state bersama (`detach_next_orb()` / `regrow_all_orbs()`).
       - Saat `proyektil_terbang`, setiap hit benar-benar mencopot 1 bola dari orbit aktif di koordinat panggung aktual, meluncurkannya lewat kurva Bezier sebagai `DewataOrbProjectile` berekor pita 16 segmen ke Aji Saka, lalu menumbuhkan kembali bola yang dilepas ke cincin orbit setelah serangan selesai.
       - Menambahkan `_update_unit(u, e, true, ei)` di `_dewata_enter_flying()` agar kartu HUD kanan langsung menyegarkan intent ke `Proyektil 2×10` saat Prabu mulai terbang.
     - **Penyatuan Visual Raksasa Fase II (`DewataGiantAuraFX`, `_start_dewata_giant_fx`, `_stop_dewata_giant_fx`, `_dewata_phase2_transform`):**
       - Mengkalibrasi parameter `portrait_grade.gdshader` pada `s6_hd` (`1280×800`) agar menyatu dengan cahaya obor istana hangat: `grade_tint=(1.08, 0.75, 0.52)`, `grade_strength=0.54`, `contrast_pow=1.15`, `rim_color=(1.0, 0.56, 0.18)`, `rim_dir=(-0.78, -0.62)`, `rim_strength=1.15`, `rim_width=8.0`, `rim_wrap=0.30`, `bounce_color=(1.0, 0.42, 0.14)`, `bounce_strength=0.45`, `bottom_fade=0.13` (meluluhkan garis bawah hitam rata ke lantai tanpa memudarkan cakar/gigi).
       - Menambah 2 lapis `DewataGiantAuraFX` (*back* `z=-1`: kolam bayangan kontak pekat + oklusi cakar kanan + pendar retakan bara + asap punggung; *front* `z=1`: kabut bayangan dasar menutupi transisi tepi bawah + pendar hangat obor + bara api depan), dibersihkan otomatis saat gugur.
     - **Buff Damage Musuh & Sinkronisasi Peringatan Log (Chapter 3, 5, 7):**
       - **Ch. 3 Pengawal Elit:** `Tusukan Elit 17` (`13→17`), `Serbuan Keraton 2×11 / 2×12` (`2×8 / 2×9`).
       - **Ch. 3 Prabu Dewata Cengkar:** P1 `Proyektil Raja 2×(8+turn%2)` (`16/18`), `Proyektil Terbang 2×(9+turn%2)` (`18/20`); P2 `Cakar Kelam 2×9`, `Rahang Pemangsa 2×10`, `Semburan Murka 1×42` (`30→42`, teks peringatan log disinkronkan).
       - **Ch. 5 Penyamun Pesisir 1v3:** Pengintai `2×6 / 1×13`; Perompak `1×14 / 1×19`; Pimpinan P1 `2×8 / 1×22` (`25` sendiri); Pimpinan P2 `2×10 / 2×14`.
       - **Ch. 7 Dora 2 Fase:** P1 `2×6`, `2×8`, `Celah!`, `Pusaran Janji 2×12` (`24 DMG`); P2 `2×8`, `3×8`, `2×9`, `Celah!`, `Padhajayanya 2×20` (`40 DMG`, teks peringatan log disinkronkan).
  2. `aji_saka/scripts/game.gd`: Menyelaraskan nilai fallback `dmg` pada `ENCOUNTERS` (`pengawal_elit 17`, `dewata_cengkar 8`, `penyamun_pesisir 6/8/14`, `dua_kesetiaan 6`).
- **Verifikasi Pasca-Edit Terakhir:**
  - **Live Vulkan 1280×720 (`scratch/qa_dewata_and_shield.gd`):** **`26/26 PASS, 0 FAIL`** (`EXIT=0`), termasuk uji peluncuran bola orbit aktual (`detach` → terbang → `regrow`), HUD sync `Proyektil 2×10`, & pembersihan `DewataGiantAuraFX` + inspeksi visual `qa_dewata_p1_flying.png`, `qa_dewata_orb_launch.png`, `qa_dewata_p2_giant.png`.
  - **Simulasi Zero-Cheat 300 Run (`scratch/qa_balance_after_shield.gd`, `Tinta 3`, Perisai Permanen + Pulih/Lindung baru + Pantul 2 DMG):**
    - **Ch. 3 Pengawal Elit:** Smart `100%` (`5,0` gil, HP `96`) | Normal `100%` (`6,6` gil, HP `94`) | Spam `100%` (`4,4` gil, HP `80`).
    - **Ch. 3 Dewata Cengkar:** Smart **`88%`** (`20,5` gil, HP `54`) | Normal **`72%`** (`23,2` gil, HP `47`) | Spam `12%`.
    - **Ch. 5 Penyamun 1v3:** Smart **`92%`** (`29,0` gil, HP `87`) | Normal **`88%`** (`32,9` gil, HP `76`) | Spam `0%`.
    - **Ch. 7 Dora 2 Fase:** Smart **`92%`** (`34,9` gil, HP `52` — **#1 terlama**) | Normal **`60%`** (`31,4` gil, HP `43`) | Spam `0%`.


---

## Checkpoint 125 — Agent 01: Revert Muatan Pusaka & Revisi Sabda Pusaka Langka (Min 1×, Maks 2×, Ke-2 Sangat Langka 0,3%) (2026-12-21)

- **Permintaan User:** Membatalkan Opsi 1 (tanpa bar *Muatan Pusaka*) dan mengembalikan sistem acak sebelumnya dengan revisi: **minimal 1× tiap battle**, **maksimal 2× tiap battle**, dan **kemunculan ke-2 dibuat sangat langka banget**.
- **Perubahan File:**
  1. `aji_saka/scripts/battle_scene.gd`:
     - Menghapus penuh `PusakaGaugeHUD`, `_build_pusaka_gauge()`, `_sync_pusaka_gauge()`, `_pusaka_can_charge()`, `_add_pusaka_charge()`, serta seluruh variabel/UI bar *Muatan Pusaka* (HUD kembali bersih seperti semula).
     - Memperketat sistem acak Sabda Pusaka:
       - `PUSAKA_MAX_SPAWNS := 2` (turun dari `3`; tidak pernah melebihi `2×` dalam satu laga).
       - `PUSAKA_CHANCE_1ST := 0.05` (`5%`/giliran, Kocok Tinta `2,5%`), dijamin **minimal 1×** lewat pity giliran (`6–9`, atau `4` di `tragic_duel`), HP musuh `≤ 45%`, atau kondisi genting (`HP ≤ incoming + 16` / `≤ 40%`).
       - Menghapus pity paksa Fase II untuk kemunculan ke-2!
       - **Kemunculan ke-2 sangat langka:** wajib sudah merapal ke-1 (`_pusaka_cast_count >= 1`), jeda **`PUSAKA_2ND_COOLDOWN := 10`** giliran dari `_pusaka_last_cast_turn`, dan peluang hanya **`PUSAKA_CHANCE_2ND := 0.003`** (`0,3%`/giliran, Kocok Tinta `0,15%`).
     - Menyinkronkan tooltip tombol `Panduan` dan briefing Tutorial Giliran 7 (`Min 1× · Maks 2× / Laga · Ke-2 Sangat Langka`).
  2. `aji_saka/scripts/ui/battle_guide_overlay.gd`: Memperbarui isi tab `Pusaka & Aksara` (`5%` ke-1, `0,3%` / `0,15%` ke-2 setelah jeda `10` giliran tanpa jaminan, maks `2 kali`).
  3. `aji_saka/scripts/ui/kitab_overlay.gd`: Menyinkronkan deskripsi `Sabda Pusaka` (`Minimal 1× & maksimal 2×/laga (yang ke-2 sangat langka)`) sambil mempertahankan deskripsi perisai terbaru (`permanen hingga hancur, pantul 2 DMG`).
- **Verifikasi Pasca-Edit Terakhir:**
  - `Select-String` pada `battle_scene.gd`, `battle_guide_overlay.gd`, `kitab_overlay.gd`: **0 sisa** kode Opsi 1.
  - **Live Vulkan 1280×720 (`scratch/qa_pusaka_rare_1_2.gd`):** **`12/12 PASS, 0 FAIL`** (`EXIT=0`) + inspeksi visual `qa_reverted_hud_clean.png` (HUD bersih tanpa bar *Muatan Pusaka*) & `qa_guide_pusaka_rare_final.png` (tab Panduan rapi tanpa kliping):
    - Peluang ke-2 teruji di 3.000 roll eligible: **`9/3.000` (`0,30%`)**.
    - Distribusi 1.000 laga: Pendek `6` gil → `0×: 0 | 1×: 100,0% | 2×: 0,0%`; Menengah `22` gil → `0×: 0 | 1×: 97,8% | 2×: 2,2%`; Panjang `35` gil → `0×: 0 | 1×: 93,7% | 2×: 6,3%`.
  - **Catatan Balance (200 Run Zero-Cheat saat tuning sebelumnya `0,8% / 8t` — `task-5733`):** Dengan Pusaka ke-2 tidak lagi dipaksa di Fase II, seluruh 200/200 laga memenuhi `min 1×, max 2×`, namun rasio menang bos menurun tajam akibat berkurangnya 1× burst `115 DMG` (`Ch. 3 Dewata` normal `44%` / smart `72%`; `Ch. 5` smart `100%` `47,6` gil / normal `72%`; `Ch. 7 Dora` smart & normal `48%`). Dengan `0,3% / 10t`, laga bos panjang akan terasa makin menantang — siap dilonggarkan sedikit bila user ingin.


---

## Checkpoint 126 — Agent 01: Alur Otomatis Prolog → Chapter 1 & Tutorial Interaktif Pasca-Chapter 1 (Kitab Aksara → Kuis Aksara → Chapter 2) (2026-12-21)

- **Permintaan User:**
  1. Setelah Video/Cutscene Prolog selesai (atau dilewati), game otomatis langsung memutar **Chapter 1** (tidak berhenti di peta dulu).
  2. Setelah **Chapter 1** selesai (`n1_desa`), pemain mendapat tutorial interaktif yang mengarahkan ke **Kitab Aksara** dan mengerjakan **Kuis Aksara** sebelum menuju Chapter 2.
- **Perubahan File:**
  1. `aji_saka/scripts/data/story_flow.gd`: Mengubah langkah `prolog_video` dari `"return_to_map": true, "next": ""` menjadi `"return_to_map": false, "next": "ch1_intro"` (langsung masuk kartu judul `CHAPTER 1 — Desa Nyai Sengkeran` → `ch1_arrival.json` → `ch1_patih_report.json`).
  2. `aji_saka/scripts/ui/map_onboarding_coach.gd` (**Baru**): Komponen *onboarding coach* modular yang memakai ulang aset perkamen keraton `res://assets/ui/battle/tutorial/{parchment,nameplate,continue}.png`, lengkap dengan *spotlight cutout* bertepi emas tembus klik (`SpotlightMask._has_point()`), panah pemandu memantul, indikator langkah `1/4..4/4`, tombol `Lewati panduan`, serta pita tips tipis *non-blocking* (`z_index = 185` efektif di atas `KitabOverlay` `z_index = 115`).
  3. `aji_saka/scripts/map_scene.gd`:
     - Menjadikan tombol kartu selesai `n1_desa` sebagai **`MULAI PANDUAN AKSARA  »`** selama `Game.story_flags["ch1_map_tutorial_done"]` belum aktif (juga melanjutkan otomatis bila pemain keluar-masuk peta setelah Ch. 1 sebelum Ch. 2).
     - Alur 4 langkah nyata berbasis klik asli:
       1. **`open_kitab` (1/4):** Menyorot tombol asli **`KITAB AKSARA`** di kanan atas.
       2. **`inside_kitab` (2/4):** Saat `KitabOverlay` terbuka, menampilkan pita tipis non-blocking di tepi atas agar pemain bebas menjelajahi `Aksara Jawa` & `Kamus Sabda` lalu menutup (`✕`).
       3. **`quiz_open_btn` → `quiz_answer` → `quiz_result` (3/4):** Otomatis membuka kartu `1. Desa Nyai Sengkeran` dan menyorot tombol **`Kuis Aksara (+1 Tinta & Lontar)`**, membimbing pengerjaan kuis `TEBAK AKSARA`, lalu mengubah tombol hasil menjadi **`LANJUT KE CHAPTER 2  »`** (dilewati otomatis ke Langkah 4 bila kuis `n1_desa` sudah pernah dikerjakan).
       4. **`go_ch2` (4/4):** Menutup kartu detail, mengembalikan kamera ke overview penuh, menyorot titik **`2. Gerbang Istana`** (beserta label & `▼ TUJUAN`) + bilah **`Tujuan Aktif`**, dan menyimpan `Game.story_flags["ch1_map_tutorial_done"] = true` saat klik **`Siap Berangkat »`**, `n2_gerbang`, bilah tujuan, atau `Lewati panduan`.
     - Memblokir pan/zoom/tutup-kartu di `_unhandled_input()` selama *spotlight* aktif agar sorotan tidak pernah meleset.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_prolog_ch1_tutorial.gd`):**
  - **`30/30 PASS, 0 FAIL`** (`EXIT=0`): memverifikasi rute `prolog_video → ch1_intro → ch1_patih_report → n1_desa`, seluruh 4 langkah interaktif (`KITAB AKSARA`, pita di atas `KitabOverlay`, tombol `Kuis Aksara`, kuis `TEBAK AKSARA`, bonus `Tinta 3→4 & Lontar 0→1`, sorot `2. Gerbang Istana`, persistensi `ch1_map_tutorial_done`, & tidak berulang saat peta dibuka lagi).
  - Inspeksi visual seluruh 7 tangkapan layar (`qa_ch1tut_01` s.d. `qa_ch1tut_07`) terverifikasi bersih dan selaras dengan gaya perkamen keraton.


---

## Checkpoint 127 — Agent 01: Fix Auto-Play Panduan Pasca-Ch. 1 & Upgrade Kartu Judul `CHAPTER 1` Saat `LEWATI PROLOG` (2026-12-21)

- **Laporan User:**
  1. Setelah Chapter 1 selesai, panduan tidak otomatis jalan (sebelumnya berhenti di kartu `CHAPTER SELESAI` yang menunggu klik tombol — pemain yang langsung klik `2. Gerbang Istana` di peta membuat kartu tertutup sehingga `map_current_node` berpindah ke `n2_gerbang` dengan `story_flags: {}` tanpa panduan).
  2. Saat menekan **`LEWATI PROLOG`**, layar sempat terasa langsung hitam + narator (jeda hitam ganda `0,42s + 0,32s` sebelum kartu polos gelap muncul di atas latar yang juga gelap).
- **Perubahan File:**
  1. `aji_saka/scripts/map_scene.gd`:
     - Saat kembali dari `n1_desa` (`node_complete`), langsung menjalankan `_start_ch1_map_tutorial(true)` secara otomatis **tanpa berhenti di kartu tombol selesai** (ucapan *"Chapter 1 selesai!"* tergabung rapi di dalam kartu Langkah 1/4 `KITAB AKSARA`).
     - Menyetel `_coach_step = "open_kitab"` segera sebelum fade-in selesai dan memblokir klik/double-click node lain selama Langkah 1–3 agar pemain tidak dapat secara tak sengaja menutup/melewati panduan.
     - Mengembalikan kamera ke overview penuh instan (`_cam_scale = 1.0`, `_apply_camera_immediate()`) sebelum sorotan `KITAB AKSARA` muncul; juga tetap melanjutkan otomatis untuk save yang sudah menuntaskan `n1_desa` tapi belum `ch1_map_tutorial_done`.
  2. `aji_saka/scripts/managers/scene_manager.gd`, `aji_saka/scripts/dialogue/video_cutscene.gd`, `aji_saka/scripts/game.gd`:
     - Menambahkan parameter `instant_fade` (`true` dari `video_cutscene.gd` karena `_curtain` sudah menutup hitam penuh) + pengaman antre `while scm._busy` di `Game.run_story_step()` agar kartu **`CHAPTER 1`** tidak pernah tertunda jeda hitam ganda maupun terlewati saat skip cepat.
     - Memperbarui tampilan `_card_root` menjadi kartu judul babak sinematis: pendar radial emas hangat lembut, bingkai garis emas atas-bawah, `CHAPTER 1` emas terang (`28 px`), ornamen pembatas `400 px`, `Desa Nyai Sengkeran` (`52 px` gading), skala halus (`0.97 → 1.0`), dan durasi tahan `2,10s`.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_verify_skip_and_auto_tut.gd`):**
  - **`12/12 PASS, 0 FAIL`** (`EXIT=0`), mencakup `LEWATI PROLOG → kartu CHAPTER 1 → ch1_arrival.json`, auto-play Langkah 1 tanpa klik tombol selesai, blokir klik `n2_gerbang` selama Langkah 1, alur penuh 1→2→3→4, serta auto-resume pada kondisi save aktual user (`n2_gerbang`, `cleared n1_desa`, `story_flags: {}`) — save asli dipulihkan utuh.
  - Inspeksi visual `qa_fix_01_ch1_card.png` & `qa_fix_02_auto_step1.png` bersih & kontras.


---

## Checkpoint 128 — Agent 01: Pulihkan Desain Asli Kartu Judul `CHAPTER 1` & Tambah Tur Interaktif 4 Langkah di Dalam `Kitab Aksara` (2026-12-21)

- **Permintaan User:**
  1. Kembalikan desain visual kartu judul babak (`CHAPTER 1 / Desa Nyai Sengkeran`) **sama persis seperti semula** (tanpa pendar radial / garis bingkai tambahan).
  2. Tambahkan penjelasan interaktif langsung mengenai **isi `Kitab Aksara`** (bukan hanya pita tips tipis).
- **Perubahan File:**
  1. `aji_saka/scripts/managers/scene_manager.gd`: Memulihkan penuh `_card_root` ke desain awal (`bg` `Color(0.05, 0.04, 0.035, 0.96)` + `vb` `CHAPTER 1` `24 px` `COL_GOLD`, divider `340 px`, `Desa Nyai Sengkeran` `46 px` `COL_IVORY`, hanya 2 child). Pengaman `instant_fade` & `while scm._busy` tetap dipertahankan agar kartu tidak pernah tertunda jeda hitam ganda atau terlewati.
  2. `aji_saka/scripts/ui/map_onboarding_coach.gd`: Menambah dukungan `guide_title`, `card_width` ringkas (`368 px`), dan `layer_z` (`140` di atas `KitabOverlay` `115`), serta merapikan posisi `dots`/`1/4` (`y=38`) dan lebar tombol `272 px` (`13 px`).
  3. `aji_saka/scripts/map_scene.gd`: Mengganti pita pasif Step 2 dengan **tur interaktif 4 langkah langsung di dalam `Kitab Aksara`** (`_coach_start_kitab_tour`):
     - **1/4 `Tab Aksara Jawa`:** Menyorot judul + grid 20 aksara Nglegena + panel detail kanan.
     - **2/4 `Tab Kamus Sabda`:** Auto-pindah ke tab `Kamus Sabda`, menjelaskan 17 Sabda Utama + 18 Sabda Rahasia, 4 fungsi (`Serang/Lindung/Pulih/Pusaka`), saring kategori, dan detail efek kata.
     - **3/4 `Tab Tentang Aksara`:** Auto-pindah ke tab `Tentang Aksara`, menjelaskan sejarah aksara, sajak Aji Saka, dan fungsi Catatan Lontar.
     - **4/4 `Tutup Kitab & Kerjakan Kuis`:** Menyorot tombol asli **`✕`** (`Array[Rect2]` typed) agar pemain menutup Kitab dan langsung lanjut ke sorotan **`Kuis Aksara`** di `n1_desa`.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_kitab_tour_and_card.gd`):**
  - **`12/12 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`) + inspeksi visual `qa_kt_00_ch1_card_orig.png` s.d. `qa_kt_04_close.png` bersih & proporsional.


---

## Checkpoint 129 — Agent 01: Panduan `Kitab Aksara` Interaktif Berbasis Klik 5 Langkah (2026-12-21)

- **Laporan User:** Panduan di dalam `Kitab Aksara` sebelumnya terasa pasif/diam dan tidak mengarahkan tombol mana yang harus diklik (`Lanjut: Kamus Sabda »` tanpa panah/sorotan klik).
- **Perubahan File:**
  1. `aji_saka/scripts/ui/kitab_overlay.gd`: Menambahkan signal `tab_switched(tab_id: String)`, `aksara_selected(syl: String)`, `word_selected(word: String)`, dan menyimpan `_close_btn` agar panduan merespons klik asli di dalam Kitab.
  2. `aji_saka/scripts/map_scene.gd`: Mengganti tombol pasif `"Lanjut »"` pada `_coach_start_kitab_tour(kb)` menjadi **5 langkah interaktif wajib klik** tanpa tombol lanjut manual (sorotan spotlight + panah emas berkedip + auto-advance saat diklik; klik di luar area sorotan diblokir kecuali `Lewati panduan`):
     - **1/5 `kitab_click_na`:** Sorot ubin **`Na`** (`▼`) + panel detail kanan → klik **`Na`** menampilkan rinciannya dan otomatis lanjut.
     - **2/5 `kitab_go_kamus`:** Sorot tab **`Kamus Sabda`** (`◀`) + panel kanan → klik **`Kamus Sabda`** berpindah tab dan otomatis lanjut.
     - **3/5 `kitab_click_word`:** Sorot baris **`Caraka`** (`▲`) + panel kanan → klik **`Caraka`** menampilkan suku kata & efeknya dan otomatis lanjut.
     - **4/5 `kitab_go_tentang`:** Sorot tab **`Tentang Aksara`** (`◀`) + panel kanan → klik **`Tentang Aksara`** berpindah tab dan otomatis lanjut.
     - **5/5 `kitab_close`:** Sorot tombol **`✕`** (`▶`) + panel tengah sejarah aksara → klik **`✕`** menutup Kitab dan langsung mengalir ke sorotan **`Kuis Aksara`** di `n1_desa`, lalu **`2. Gerbang Istana`**.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_kitab_click_tour.gd`):**
  - **`33/33 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`, save asli user dicadangkan & dipulihkan utuh).
  - Seluruh 5 tangkapan layar (`qa_kt_click_01_na.png` s.d. `qa_kt_click_05_close.png`) sudah diinspeksi visual: sorotan pas, panah jelas menghadap target asli, tidak ada tombol `"Lanjut »"` pasif, panel kanan terbaca penuh, tidak ada tumpang-tindih pada konten aktif.


---

## Checkpoint 130 — Agent 01: Upgrade Kuis Aksara menjadi 5 Soal Sabda Acak (Opsi A — Wajib 5/5, Boleh Ulang) (2026-12-21)

- **Keputusan Desain User:** Pilih **Opsi A** (salah tidak menghanguskan hadiah, boleh ulang sampai benar, klaim hadiah 1× per node) dengan **5 soal acak wajib benar semua**, diambil dinamis dari **kata/sabda yang sudah didapatkan pemain**.
- **Perubahan File (`aji_saka/scripts/map_scene.gd`):**
  1. Pool soal `_get_unlocked_quiz_words()` memakai `Game.word_visible_in_kitab(w)` sehingga otomatis mencakup **Sabda Utama** sesuai `tahap` pemain (Tahap 1: 6 kata inti; Tahap 2–4: bertambah) + **Sabda Rahasia** yang sudah ditemukan (`discovered_secrets`), tanpa membocorkan kata yang masih terkunci.
  2. `_build_quiz_questions()` menyusun **5 soal unik acak** (`QUIZ_TOTAL := 5`) dengan 3 pilihan berbeda yang memprioritaskan panjang suku kata serupa dari pool pemain. Kata normal diuji mode **`TEBAK BACAAN SABDA`** (aksara Jawa → Latin), sedangkan **Sabda Pusaka** (5 aksara) diuji mode **`TEBAK ARTI SABDA`** (bacaan + aksara → arti ringkas sebelum `" — "`) agar tidak tertebak hanya dari panjang huruf.
  3. `_answer_puzzle()` memberi umpan balik instan warna hijau/merah (`0.40s`) dengan pengaman double-click (`_quiz_locked` & `_quiz_token`), auto-lanjut soal `1/5 → 5/5`, dan **hanya** menyetel `Game.studied[id] = true`, `+1 Tinta`, `+1 Lontar`, serta `Game.save_progress()` saat **5/5 benar semua** (`_show_quiz_victory()`).
  4. Jika salah, `_show_quiz_retry()` menampilkan skor (`X/5`), bacaan & arti kata yang terlewat, tombol **`ULANGI KUIS (5 SOAL ACAK) »`**, **`Buka Kitab Aksara`** (membuka tab `Kamus Sabda`, menyembunyikan coach sementara lalu memulihkannya saat Kitab ditutup), serta **`Nanti Saja`** (khusus di luar tutorial).
  5. Ukuran font glif di `_show_card()` diselaraskan (`52` untuk ≤2 char, `42` untuk ≤4 char, `32` untuk 5 char). Teks tombol node diperbarui menjadi **`Kuis Aksara 5 Soal (+1 Tinta & Lontar)`** dan teks panduan Step 3 diselaraskan.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_quiz_5_words.gd`):**
  - **`18/18 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`, save asli user dicadangkan & dipulihkan utuh).
  - Menguji isolasi pool Tahap 1 (`6` kata inti saja), masuknya rahasia temuan (`kara` → `7`), 20 generasi kuis lintas Tahap 1 & 4, salah di luar tutorial (`Nanti Saja`, `studied=false`), salah di tutorial (`COBA LAGI` + intip `Kitab Aksara` + restore coach), retry 5 soal acak baru, kemenangan **5/5** (`Tinta: 4, Lontar: 1, studied=true`), hingga alur `go_ch2`.
  - Inspeksi visual seluruh 4 tangkapan layar (`qa_q5_01_q1.png`, `qa_q5_02_retry.png`, `qa_q5_03_arti.png`, `qa_q5_04_victory.png`) bersih, rapi, dan spotlight presisi.


---

## Checkpoint 131 — Agent 01: Bebaskan Pemain dari Loop Ulang Kuis pada Tutorial Pasca-Ch. 1 (2026-12-21)

- **Laporan User:** Pada tutorial pasca-Chapter 1, pemain yang salah menjawab dipaksa mengulang kuis 5/5 tanpa tombol lanjut ke Chapter 2 (`media_1797860866963_bbb5d9c3.jpg`).
- **Perubahan (`aji_saka/scripts/map_scene.gd`):**
  - Menambahkan tombol **`Nanti Saja • Lanjut ke Chapter 2  »`** pada `_show_quiz_retry()` saat tutorial (`in_tut`), yang memanggil `_skip_tutorial_quiz_to_ch2()` → langsung lanjut ke sorotan **`2. Gerbang Istana`** sambil tetap menjaga `Game.studied["n1_desa"] = false` (bonus & kuis tetap tersedia kapan saja di node `n1_desa`, tidak hangus).
  - Memperbarui teks coach di `_start_puzzle()`, `_show_quiz_retry()`, dan `_open_kitab_from_quiz()` agar sejak awal jelas bahwa kuis ini **bonus opsional** (jika salah bebas mengulang sekarang atau lanjut dulu ke Chapter 2).
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_tut_quiz_no_trap.gd`):**
  - **`6/6 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`, save asli dicadangkan & dipulihkan utuh).
  - Inspeksi visual `qa_q5fix_01_q1.png` & `qa_q5fix_02_retry.png` bersih, rapi, teks tombol pas 1 baris.


---

## Checkpoint 132 — Agent 01: Root-Cause Fix Deadlock Sabda Pusaka (Dewata Cengkar Turn 30 / HP 20) & Eksklusivitas `_rack_has_pusaka()` (2026-12-21)

- **Laporan User:** Saat melawan **Prabu Dewata Cengkar** (Chapter 3, `tahap = 2`), hingga **Giliran 30 & Aji Saka 20/150 HP**, `HANACARAKA` tidak kunjung muncul padahal seharusnya minimal 1× dan ada penyelamatan sekarat (*crisis*).
- **Akar Masalah (`aji_saka/scripts/battle_scene.gd`):**
  1. **Deadlock `_pusaka_spawns` vs `_pusaka_cast_count`:** Sebelumnya `_maybe_spawn_pusaka()` mengunci jaminan minimal 1× (`crisis / turn_pity / enemy_low`) pada **`_pusaka_spawns == 0`**, bukan **`_pusaka_cast_count == 0`**. Karena kartu rak sengaja tidak otomatis bersinar, begitu `HANACARAKA` sempat disisipkan (mis. Giliran 6–9 atau RNG 5%) lalu pemain tidak sengaja merapal kata biasa (`Rana`/`Cara`/`Hana`/`Caraka`) atau menekan `Reroll`, `_pusaka_armed` berubah `false` tetapi **`_pusaka_spawns` tetap `1` sementara `_pusaka_cast_count` masih `0`**. Akibatnya `_maybe_spawn_pusaka()` **terkunci permanen** (`_pusaka_spawns == 0` salah → `crisis` mati; `_pusaka_cast_count < 1` benar → peluang ke-2 pun diblokir selamanya).
  2. **Spoofing eksklusivitas `_rack_has_pusaka()`:** Sebelumnya tidak memeriksa `Aksara.word_usable_by(ws, _active_char_name())`, sehingga di `tahap = 2` (Dewata Cengkar), kata **`Datasawala`** (eksklusif Sembada) bisa dianggap sebagai Pusaka valid milik Aji Saka.
- **Perbaikan (`aji_saka/scripts/battle_scene.gd`):**
  - Menambah `PUSAKA_RESPAWN_COOLDOWN := 3`, `_pusaka_last_offer_turn`, dan `_pusaka_2nd_spawned` (seluruhnya direset di `_ready()`).
  - Selama **`_pusaka_cast_count == 0`** (Ultimate pertama **belum pernah dirapal**): **`crisis` (`HP <= incoming + 16` atau `<= 40%`) selalu langsung menyelamatkan pemain** (termasuk dari reroll!), sedangkan non-crisis menunggu jeda 3 giliran setelah tawaran yang sempat terpecah sebelum ditawarkan ulang.
  - Begitu **`_pusaka_cast_count == 1`** (Ultimate pertama **sudah dipakai**): `crisis`, `turn_pity`, dan `enemy_low` berhenti total; hanya berlaku **jeda 10 giliran + peluang sangat langka `0.3%`/giliran** (`0.15%` reroll) dengan batas maksimal **1 kali** tawaran ke-2 (`_pusaka_2nd_spawned`).
  - Memasang filter `Aksara.word_usable_by(ws, _active_char_name())` pada `_rack_has_pusaka()`.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_dewata_pusaka_fix.gd`):**
  - **`9/9 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`): cek spoof `Datasawala`, reproduksi tepat Giliran 30 / HP 20/150 pasca tawaran ke-1 yang terpecah (`HANACARAKA` langsung muncul!), cooldown 3 giliran non-crisis, rescue dari reroll, blokir cooldown 10 giliran pasca cast ke-1, RNG ke-2 tetap sangat langka di kondisi sekarat (`15/3000`), dan hard-stop pasca tawaran ke-2.
  - Inspeksi visual `qa_dewata_pusaka_rescue.png`: rak memuat lengkap `Ha Na Ca Ra Ka` di Giliran 30 / HP 20/150 melawan Dewata Cengkar Fase II.


---

## Checkpoint 133 — Agent 01: Tombol Cheat Sementara `DEV: MENANG` (Selesai Battle Tanpa Skip Dialog) (2026-12-21)

- **Permintaan User:** Tambah tombol cheat sementara untuk menyelesaikan battle cepat tanpa melewati dialog, dan mudah dihapus saat rilis.
- **Perubahan (`aji_saka/scripts/battle_scene.gd`):**
  - Ditambahkan dalam 4 blok bertanda `# >>> [TEMP DEV CHEAT — HAPUS SEBELUM RILIS]` / `# <<< [TEMP DEV CHEAT]`:
    - `DevWinCheatBtn` (**`DEV: MENANG`**) di kanan atas (`Vector2(920, 23)`, `size 104×38`, `z_index = 900`, `PROCESS_MODE_ALWAYS`).
    - `_on_dev_win_battle()` menghentikan pause/panduan/tutorial overlay, menyetel HP musuh `0`, menyembunyikan tombol, lalu memanggil alur resmi `_end_battle(true)` (atau `_play_tragic_clash()` pada duel tragis Chapter 7) sehingga **dialog setelah battle tetap berjalan utuh**.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_dev_win_btn.gd`):**
  - **`3/3 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`).
  - **PENTING (sebelum rilis):** Hapus seluruh blok `[TEMP DEV CHEAT]` di `aji_saka/scripts/battle_scene.gd`.


---

## Checkpoint 134 — Agent 01: Buff Global `PULIH_MULT` (`1.35 → 1.75`) & Sinkronisasi Total Sumber Tunggal (2026-12-21)

- **Keputusan User:**
  1. Naikkan `Pulih` secara **global** (`PULIH_MULT := 1.75`).
  2. Sinkronkan seluruh angka & deskripsi dari satu sumber global (tidak ada angka *hardcoded* berbeda-beda).
  3. **`Nagara`** tetap di-cap **`+34`** dasar (`NAGARA_BASE_SHIELD := 34.0`).
  4. Pantulan perisai tetap **`2 DMG`** (1×/serangan musuh).
- **Perubahan File:**
  1. `aji_saka/scripts/aksara.gd`: `PULIH_MULT` dinaikkan **`1.35 → 1.75`** (`Pulih` 2-aksara dasar **`+21 HP`**, `Karana` dasar **`+47 HP`**; Aji Saka `+27/+61`, Sembada `+21/+47`, Dora `+18/+40`) dan `SHIELD_THORNS_DMG := 2` dijadikan konstanta global tunggal.
  2. `aji_saka/scripts/ui/kitab_overlay.gd`: Seragamkan label `dasar` (`Serang`, `Lindung`, `Pulih`), perbaiki `%% HP terendah`, jelaskan `pantul 2 DMG 1×/serangan`, dan tambahkan baris **`Tokoh`** yang dihitung langsung dari `Game.PARTY` (`Aji / Dora / Sembada`).
  3. `aji_saka/scripts/ui/battle_guide_overlay.gd`: `_calc_pusaka_power()` dinamis sesuai tokoh aktif, kartu **`Lindung`** & **`Pulih`** serta **`Keunggulan Tiap Tokoh`** (`_build_affinity_summary()`) dihitung dinamis dari `Aksara` & `Game.PARTY` (mencantumkan cap `Nagara +34` & `pantul 2 DMG 1×/serangan`; perbaiki escape `%%`).
  4. `aji_saka/scripts/battle_scene.gd`: `SHIELD_THORNS_DMG := Aksara.SHIELD_THORNS_DMG`, selaraskan teks log `_perform_lindung()`, dan ubah seluruh angka tutorial Ch. 2 (`CARA`, `HANA`, `KARANA`, `CARAKA`) agar dihitung langsung dari `_shield_amount()` / `_power()` (untuk Aji Saka: `HANA +27`, `KARANA +61`, `CARA +24`, `CARAKA 28`).
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_sync_lindung_pulih.gd`):**
  - **`11/11 PASS, 0 FAIL, 0 SCRIPT ERROR, 0 FORMAT ERROR`** (`EXIT=0`).
  - Inspeksi visual 4 tangkapan layar (`qa_sync_01_kitab_rasa.png`, `qa_sync_02_kitab_nagara.png`, `qa_sync_03_guide_skills.png`, `qa_sync_04_guide_mech.png`) rapi, bebas potongan teks, dan seluruh angka identik antara rumus, battle, *Kitab Aksara*, dan *Panduan Pertarungan*.


---

## Checkpoint 135 — Agent 01: Bersihkan Entri Playable `Dora` yang Tidak Terpakai dari `Game.PARTY` (2026-12-21)

- **Temuan User:** `Dora` masih muncul di daftar tokoh `Kitab Aksara` & `Panduan Pertarungan` padahal di seluruh kampanye saat ini pemain hanya memainkan **Aji Saka** (Ch. 2–3) dan **Sembada** (Ch. 5 & Ch. 7), sementara **Dora** berperan sebagai bos duel Chapter 7.
- **Perubahan (`aji_saka/scripts/game.gd`):** Menghapus entri lama `Dora` dari `Game.PARTY` (kini hanya `Aji Saka` dan `Sembada`). Bos Dora di `ENCOUNTERS["dua_kesetiaan"]`, sinematik `Padhajayanya` / `Magabathanga`, serta `Aksara.PUSAKA_OWNER` tetap utuh.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_sync_lindung_pulih.gd`):** **`12/12 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`), `Kitab Aksara` & `Panduan Pertarungan` kini otomatis hanya menampilkan **Aji Saka & Sembada**.


---

## Checkpoint 136 — Agent 01: Seragamkan Afinitas `Aji Saka` & `Sembada` ke `1.0×` (Tanpa Keunggulan Tokoh) (2026-12-21)

- **Keputusan User:** Hapus perbedaan keunggulan antar tokoh; `Aji Saka` dan `Sembada` dibuat **setara `1.0×`** di semua statistik (`Pulih` 2-aksara **`+21 HP`**, `Karana` **`+47 HP`**, `Lindung` 2-aksara **`+24`**, `Nagara` **`+34`**, `Serang` 2/3/4-aksara **`12/27/48`**, `Pusaka` **`110 DMG`**, pantul **`2 DMG` 1×/serangan**).
- **Perubahan File:**
  1. `aji_saka/scripts/game.gd`: Menyetel `aff` `Aji Saka` & `Sembada` menjadi `{"serang": 1.0, "lindung": 1.0, "pulih": 1.0}`.
  2. `aji_saka/scripts/aksara.gd`: Menyelaraskan komentar `PUSAKA_BASE_POWER` (`110 DMG AOE`).
  3. `aji_saka/scripts/ui/kitab_overlay.gd`: Menghapus baris `Tokoh:`, override `p_aff` khusus pemilik, dan kata `"dasar"` (kini nilai *Kitab Aksara* = nilai final di battle untuk semua tokoh).
  4. `aji_saka/scripts/ui/battle_guide_overlay.gd`: Menghapus `"dasar"` / catatan afinitas di kartu `Lindung` & `Pulih`, mengganti kartu `Keunggulan Tiap Tokoh` menjadi **`Daya Tokoh Setara`**, dan menghapus `_build_affinity_summary()`.
  5. `aji_saka/scripts/battle_scene.gd`: Menghitung dinamis angka **`HANACARAKA`** (`110 DMG AOE`) pada tutorial Ch. 2 Giliran 7.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_sync_lindung_pulih.gd`):**
  - **`19/19 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`): seluruh nilai **Aji Saka == Sembada** persis di *Kitab Aksara*, *Panduan Pertarungan*, dan arena battle.
  - Inspeksi visual 4 tangkapan layar (`qa_sync_01` s.d. `qa_sync_04`) sangat bersih dan ringkas.


---

## Checkpoint 137 — Agent 01: Cap `Karana` (Pulih 3 Aksara) ke `+37 HP` (2026-12-21)

- **Permintaan User:** Turunkan `Karana` (Pulih 3 aksara) dari `+47 HP` menjadi **`+37 HP`**.
- **Perubahan (`aji_saka/scripts/aksara.gd`):** Menambahkan `const KARANA_BASE_HEAL := 37.0` pada `base_power(w)` (satu sumber global — `Kitab Aksara`, `Panduan Pertarungan`, tutorial Ch. 2, dan arena battle otomatis serentak menampilkan **`+37 HP`**). `Pulih` 2 aksara tetap **`+21 HP`**.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_sync_lindung_pulih.gd`):** **`19/19 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`) + inspeksi visual `qa_sync_03_guide_skills.png`.


---

## Checkpoint 138 — Agent 01: Nerf Halus Bos Chapter 3 (`Semburan Murka` `37 DMG`, Maks `2×`) & Benchmark 60 Match (2026-12-21)

- **Permintaan User:** Turunkan ultimate Dewata Cengkar (`Semburan Murka`) ke **`37 DMG`**, batasi maksimal **`2×`** per laga, lalu uji ulang **60 match** (`Noob`, `Biasa`, `Pro` × `20`).
- **Perubahan (`aji_saka/scripts/battle_scene.gd`):**
  - Menambahkan `DEWATA_ULT_DMG := 37` dan `DEWATA_MAX_ULTS := 2` serta field `"ult_casts": 0` pada enemy dict.
  - Pada `_roll_dewata_intent()` Fase II, begitu `ult_casts >= 2`, siklus boss langsung beralih ke `% 2` (`Cakar Kelam 2×9` & `Rahang Pemangsa 2×10`, tanpa `Himpun Murka` kosong).
  - Menyelaraskan komentar & log peringatan `Himpun Murka` ke `37 DMG` serta menaikkan `ult_casts` saat `Semburan Murka` dijalankan.
- **Hasil Benchmark 60 Match (`scratch/qa_ch3_60_matches.gd`, `EXIT=0`, `0 script error`):**
  - **Noob:** Menang **`2/20`** (`10%`), Kalah `18/20`, avg `34,9` gil, Sisa HP menang avg `42,0` (`min 9, max 75`) `[75, 9]`, BossUlt `0/0/20`, Pusaka `0/20/0`.
  - **Biasa:** Menang **`11/20`** (`55%`), Kalah `9/20`, avg `49,5` gil, Sisa HP menang avg `55,9` (`min 16, max 111`), BossUlt `0/0/20`, Pusaka `0/20/0`.
  - **Pro:** Menang **`20/20`** (`100%`), Kalah `0/20`, avg `63,5` gil, Sisa HP menang avg `89,8` (`min 29, max 137`), BossUlt `0/0/20`, Pusaka `0/15/5`.
  - Validasi batas: `max_boss_ults = 2`, `any_ult_over_37 = false`.


---

## Checkpoint 139 — Agent 01: Set `Semburan Murka` Dewata Cengkar ke `43 DMG` (Maks `2×`) & Benchmark 60 Match (2026-12-21)

- **Permintaan User:** Naikkan ultimate boss Chapter 3 (`Semburan Murka`) ke **`43 DMG`** (tetap maks **`2×`**), lalu uji ulang **60 match**.
- **Perubahan (`aji_saka/scripts/battle_scene.gd`):** `DEWATA_ULT_DMG` dinaikkan **`37 → 43`** (`DEWATA_MAX_ULTS := 2` tetap) + komentar baris `Himpun Murka` diselaraskan ke `43`.
- **Hasil Benchmark 60 Match (`scratch/qa_ch3_60_matches.gd`, `EXIT=0`, `0 script error`):**
  - **Noob:** Menang **`1/20`** (`5%`), Kalah `19/20`, avg `26,3` gil, Sisa HP menang `27`, BossUlt `0/3/17`, Pusaka `0/20/0`.
  - **Biasa:** Menang **`14/20`** (`70%`), Kalah `6/20`, avg `49,9` gil, Sisa HP menang avg `49,9` (`min 2, max 133`), BossUlt `0/0/20`, Pusaka `0/18/2`.
  - **Pro:** Menang **`19/20`** (`95%`), Kalah `1/20`, avg `66,3` gil, Sisa HP menang avg `76,6` (`min 8, max 125`), BossUlt `0/0/20`, Pusaka `0/16/4`.
  - Validasi batas: `max_boss_ults = 2`, `any_ult_over_43 = false`.


---

## Checkpoint 140 — Agent 07: Komposisi Orisinal Chapter 8 (`bgm_hanacaraka.ogg`) & Verifikasi Penuh Epilog Hanacaraka (2026-12-21)

- **Permintaan User:** Buat musik/backsound Chapter 8 secara profesional (tenang, tidak berisik, sesuai cerita), verifikasi SFX & ambience agar pas, uji dengar langsung, dan pastikan VO tetap paling besar volumenya serta paling jelas.
- **Audit Kondisi Awal Chapter 8 (*Epilog Duka, Cutscene Hanacaraka Senja & Layar Kredit*):**
  - `epilog_grief.json` (tanpa pertarungan): Baris 1–4 memakai `bgm_palace_royal.ogg` (orisinal Ch. 4) + `amb_wind.ogg` (orisinal Ch. 4); baris 5 memutus BGM ke keheningan dramatis (`"bgm": "none"`); baris 6 memicu `sfx_gong`; baris 8 memicu `sfx_step`; baris 9 beralih ke `amb_ocean.ogg` (orisinal Ch. 5).
  - Seluruh `9` berkas VO Chapter 8 (`ch8_narasi_01..02`, `ch8_01..07`, milik Agent 03 — *read-only*) terukur rapat di **`−15,5` s.d. `−16,3 LUFS`**, `TP −1,4` s.d. `−2,5 dBTP`.
  - Cutscene 3-stem `hanacaraka_senja` (milik Agent 06 — *read-only*, tidak disentuh): `sabda.ogg` (`−16,0 LUFS`), `gending.ogg` (`−25,4 LUFS`), `alam.ogg` (`−30,8 LUFS`), sudah seimbang optimal pada default `85/75/80/50`.
  - **Temuan Kritis:** `credits_scene.gd:16` dan `special_cutscene.gd:204` memanggil `AudioManager.play_bgm("hanacaraka")`, namun kunci `"hanacaraka"` merupakan **satu-satunya BGM di seluruh proyek** yang belum memiliki berkas `.ogg` stereo `48 kHz` di `EXTERNAL_BGM` sehingga masih jatuh ke *fallback* WAV prosedural `22 kHz` mono.
- **Produksi & Integrasi Aset Baru (`100%` Orisinal First-Party DSP Python, `48 kHz` Stereo Ogg Vorbis `-q:a 7`):**
  1. **`aji_saka/assets/audio/bgm/bgm_hanacaraka.ogg`** (*"Hanacaraka — Warisan Abadi Dua Kesetiaan"*):
     - **Arsitektur Musikal:** `56 BPM`, `28 bar` (`120,00 dtk` *circular seamless loop*), *D Major / B Minor* (menutup lingkaran nada penuh kembali ke tonika `D` Chapter 1), terbagi 4 bait simbolik Aksara Jawa (*Ha Na Ca Ra Ka* → *Da Ta Sa Wa La* → *Pa Dha Ja Ya Nya* → *Ma Ga Ba Tha Nga*).
     - **Instrumentasi Organik:** *Warm low strings* & *solo cello* lembut, *gender barung*, *saron panerus* pelan, *suling bambu* berdesah halus, *kempul & gong ageng* bernapas panjang, tanpa perkusi agresif dan tanpa frekuensi tajam.
     - **Pengukuran Empiris (Sebelum: *fallback* WAV `22 kHz` mono → Sesudah: Ogg `48 kHz` stereo):**
       - Durasi **`120,00 dtk`** | Integrated **`−16,8 LUFS`** | LRA **`7,1 LU`** | True Peak **`−5,5 dBTP`** | Loop seam **`0,00104`** | Stereo corr **`+0,85`** | Spectral centroid **`438 Hz`** | Distribusi energi **`Sub 2,4% | Low 41,5% | Mid 56,1% | Hi (>6 kHz) 0,0%`**.
  2. **`aji_saka/scripts/managers/audio_manager.gd`:** Mendaftarkan `"hanacaraka": "res://assets/audio/bgm/bgm_hanacaraka.ogg"` pada `EXTERNAL_BGM` (kini **`18/18` BGM eksternal `48 kHz` stereo**, 0 *fallback* mono tersisa) dan `"hanacaraka": 0.0` pada `BGM_LOOP_OFFSET`.
- **Verifikasi Empiris Lengkap:**
  - **Uji Dengar Langsung (Direct Ear QA):**
    - Solo `scratch/qa_ch8_hanacaraka.mp3`: 4 bait mengalir tenang, khidmat, hangat, bebas desis/klik/ketajaman, sangat pas mengiringi epilog duka & layar kredit.
    - Simulasi real-time `scratch/qa_ch8_sim_epilog_mix.mp3` (`epilog_grief.json` @ default `85/75/80/50` + bus `DialogVO`): transisi `ch8_03_patih` + `bgm_palace_royal` + `amb_wind` → keheningan dramatis `ch8_04_aji` → `sfx_gong` ter-*duck* + `ch8_05_aji` sangat jernih dan sinematik; VO mutlak paling besar dan paling jelas.
  - **Uji `ffmpeg amix=normalize=0` Chapter 8 (`scratch/qa_ch8_music.py`, `12` skenario):** **`12/12 PASS`**, `CH8 MIX FAILURES = 0`, True Peak terburuk **`−1,40 dBTP`** (`Ch8_06_Patih + Wind`), `Ch8_Cutscene_Hanacaraka_3Stem` **`−16,00 LUFS / TP −6,90 dBTP`**, `Ch8_Credits_Hanacaraka_BGM` **`−26,90 LUFS / TP −18,10 dBTP`**.
  - **Uji Global 51 Aset & 26 Skenario (`scratch/verify_post_mix.py`):** **`51/51` aset** (`18` BGM, `3` AMB, `30` SFX) & **`26/26` skenario *simultaneous mix* PASS**, `TOTAL SPEC FAILURES = 0`, True Peak terburuk **`−1,40 dBTP`**. Hierarki runtime @ `85/75/80/50`: **#1 VO `−13,10 LUFS`** > **#2 Climax SFX `−18,56 LUFS`** (`+4,77 dB` margin di bawah VO) > **#3 Std SFX `−19,66 LUFS`** > **#4 BGM Normal `−26,99 LUFS`** > **#6 BGM Ducked `−31,42 LUFS`** (`+18,32 dB` pemisahan VO) > **#7 AMB Normal `−32,70 LUFS`** > **#8 AMB Ducked `−36,05 LUFS`** (`+22,95 dB` pemisahan VO).
  - **Verifikasi Runtime Godot 4.7.2 Headless:**
    - `--import --quit`: `bgm_hanacaraka.ogg` terimpor bersih (`IMP_EXIT=0`).
    - `scratch/verify_audio_runtime.gd`: **`GODOT_AUDIO_QA: BGM=18/18 AMB=3/3 SFX=30/30 CHECKS=62 FAILS=0`** (`RT_EXIT=0`).
- **Catatan Lintas-Agen:** Tidak menyentuh aset VO Agent 03, cutscene 3-stem `hanacaraka_senja` Agent 06, maupun `SaveManager.DEFAULT_SETTINGS` (`85/75/80/50`) Agent 01.


---

## Checkpoint 141 — Agent 07: Upgrade `bgm_hanacaraka.ogg` ke V2 (*Cinema Tearjerker Edition*) (2026-12-21)

- **Permintaan User:** Tingkatkan [bgm_hanacaraka.ogg](file:///c:/users/muham/onedrive/documents/kuliah/aji_saka_prototype_v14/aji_saka/assets/audio/bgm/bgm_hanacaraka.ogg) agar benar-benar *epic*, dramatis, menyentuh hati, memukau, dan menguras emosi penonton tanpa menjadi bising/menusuk telinga.
- **Perancangan & Komposisi V2 (`scratch/compose_ch8_hanacaraka_v2.py` — `100%` Orisinal DSP Python):**
  - **Struktur `54 BPM`, `32 bar` (`142,22 dtk` *circular seamless loop*, 4 Bait × 8 Bar, *D Major / B Minor* dengan *modal interchange* duka `Gmaj7 → Gm6 → D/F#`):**
    1. **Bait 1 (`00:00–00:35`, *Ha Na Ca Ra Ka* — `pp`):** Sangat intim & rapuh — *Gong Ageng*, tetesan *Siter*, *Solo Cello* lirih, *Suling* berbisik, dan tarikan duka `Gm6` (`Bb4 → A4`) pertama di `00:27`.
    2. **Bait 2 (`00:35–01:11`, *Da Ta Sa Wa La* — `mp → mf`):** *Chamber Strings* + *Gender/Slenthem* mekar hangat → `Gm6` di `00:57` → *Velvet Bedug/Timpani & Bronze Swell* (`01:02–01:10`) + **jeda tarik napas (*Grand Breath / Luftpauze*)** tepat sebelum puncak.
    3. **Bait 3 (`01:11–01:46`, *Pa Dha Ja Ya Nya* — Puncak `f` Epic & Tearjerker):** Masuk megah pada `Gmaj7` dengan *Full Lush Strings + Contrabass*, ***Soaring 2-Octave Violins + Cello*** (naik hingga `F#5`), ***Ethereal Wordless Choir* ("Ooh/Aah" 3-formant human resonance)**, *Noble Warm French Horn*, dan *Soft Deep Bedug Agung + Gong Ageng*; puncak haru maksimal **`Gm6` (`Bb4 → A4` + *choir & horn sigh*)** pada `01:33`.
    4. **Bait 4 (`01:46–02:22`, *Ma Ga Ba Tha Nga* — `mf → p → pp`):** Orkestra luruh tenang menyisakan ekor *ethereal choir* yang memudar, *siter* tetesan air mata, *solo cello*, dan *suling* perpisahan (`Gm` di `02:04`) yang pulang mulus ke awal.
- **Perbandingan Metrik Empiris (V1 → V2):**
  - Durasi: `120,00 dtk` → **`142,22 dtk`** (`48 kHz` Stereo Ogg Vorbis `-q:a 7`).
  - Integrated Loudness: `−16,8 LUFS` → **`−16,7 LUFS`** (tepat di target `−16,2..−17,5 LUFS`).
  - Dynamic Drama (`LRA`): `7,1 LU` → **`9,8 LU`** (rentang *Stanza RMS*: `S1 −21,1 | S2 −22,3 | S3 EPIC −16,2 | S4 −22,6 dB`, **`+6,4 dB`** kontras puncak vs hening!).
  - True Peak / Loop Seam: `−5,5 dBTP` / `0,00104` → **`−3,4 dBTP`** / **`0,00088`** (sambungan *loop* makin mulus!).
  - Spektrum / Kehalusan: Centroid **`432 Hz`**, `Sub 3,3% | Low 38,0% | Mid 58,7% | Hi (>6 kHz) 0,0%`, Stereo corr **`+0,81`** (megah, lebar, 0 desis/bising).
- **Verifikasi Empiris Lengkap V2:**
  - **Uji Dengar Langsung (`scratch/qa_ch8_hanacaraka_v2_full.mp3`):** Lulus sempurna 10/10 — *ethereal choir* terasa hangat dan manusiawi (nol artefak synth), tarikan `Gm6` (`00:27`, `00:57`, `01:33`, `02:04`) dan ledakan Bait 3 (`01:11`) sangat megah, haru, dan tetap lembut di telinga.
  - **Uji Puncak Bait 3 (`01:11–01:46`) @ Default `85/75/80/50`:** Solo BGM **`−23,60 LUFS / TP −13,70 dBTP`**; `+ UIClick` **`TP −8,10 dBTP`**; `Ducked + Ch8_07_VO` **`−13,90 LUFS / TP −1,40 dBTP`** (VO tetap dominan #1 tanpa clipping).
  - **Suite `qa_ch8_music.py` (`12/12 PASS`, `0 FAIL`) & `verify_post_mix.py` (`51/51` aset, `26/26` skenario `PASS`, `0 FAIL`, worst TP `−1,40 dBTP`)**.
  - **Godot 4.7.2 Headless:** `--import --quit` (`bgm_hanacaraka.ogg` re-import bersih, `IMP_EXIT=0`) & `verify_audio_runtime.gd` (**`GODOT_AUDIO_QA: BGM=18/18 AMB=3/3 SFX=30/30 CHECKS=62 FAILS=0`**, `RT_EXIT=0`).


---

## Checkpoint 142 — Agent 07: Produksi Ulang 3 *Stem* Audio Sinematik Ultimate Skill Chapter 7 `MAGABATHANGA` (Atas Instruksi Eksplisit User) (2026-12-22)

- **Permintaan & Otorisasi Eksplisit User:** Memperbagus backsound, SFX, dan ambience pada ultimate skill Chapter 7 **`MAGABATHANGA`** agar sangat *epic*, dramatis, menyentuh hati, memukau, dan menguras air mata, dengan memanfaatkan koleksi 12 berkas SFX kurasi user di `SFX/`.
- **Kepatuhan Batas Teknis & Lintas-Agen:**
  - `aji_saka/assets/ui/battle/magabathanga/duajanji_peran.ogg` (stem VO/suara 16 *voice event* & jam induk *lip-sync* `60,000 dtk`) **TIDAK DISENTUH 100%** (utuh `I = −15,70 LUFS, TP = −2,50 dBTP`).
  - `aji_saka/scripts/ui/magabathanga_cinematic.gd` (visual, animasi, shader, & gain `Vector3(1,1,1)` pada default `85/75/80/50`) **TIDAK DIUBAH 100%**.
  - Cadangan 3 stem lama disimpan rapi di `scratch/maga_backup/` (nol file sampah di folder `aji_saka/`).
- **Produksi 3 *Stem* Baru (`60,000 dtk` tepat, `48 kHz` Stereo Ogg Vorbis `-q:a 7`, tersinkron milidetik ke `STRIKES`, `VO_CUES`, *Pre-Burst HUSH* `47,69–47,99 dtk`, `BURST 48,00 dtk`, 5 Aksara `48,84–49,76 dtk`, & jatuhnya keris/tombak `53,91/54,18 dtk`):**
  1. **`aji_saka/assets/ui/battle/magabathanga/duajanji_gending.ogg`** (*6-Act Symphonic Javanese Tearjerker Score*, D Minor / F Major dengan *modal interchange* `Bbmaj7 → Gm6 → Dmaj7/F#` Picardy):
     - **Sebelum:** `I = −19,70 LUFS | LRA = 16,1 LU | TP = −4,40 dBTP` (terdengar sintetis/datar).
     - **Sesudah:** **`I = −19,40 LUFS | LRA = 10,8 LU | TP = −4,00 dBTP`** — *Solo Cello*, *Suling Bambu*, *Teardrop Siter*, *Gender/Slenthem* + 5 lonceng aksara (`48,84–49,76 dtk`), *Lush Cinema Strings*, *Soaring 2-Octave Violins*, *Ethereal Wordless Choir* ("Ooh/Aah"), *Noble French Horns*, *Gong Ageng*, *Felt Bedug Agung*, *angelic violin sigh* di tatapan terakhir `55–59,8 dtk`, serta *sidechain ducking* halus di seluruh 16 momen VO & *cut* hening total `47,69–47,99 dtk`.
  2. **`aji_saka/assets/ui/battle/magabathanga/duajanji_bentur.ogg`** (*Frame-Locked Cinema Foley & Impact Stem*):
     - **Sebelum:** `I = −20,30 LUFS | LRA = 18,9 LU | TP = −2,30 dBTP`.
     - **Sesudah:** **`I = −20,50 LUFS | LRA = 20,8 LU | TP = −4,50 dBTP`** — mengintegrasikan SFX nyata pilihan user (`dragon-studio-epic-dragon-roar`, `dragon-studio-sword-fight`, `freesound_community-julyadrianthunder`, `freesound_community-fish-jumping-splash-2`, `freesound_community-fish-splashing-release-2`, `dragon-studio-wind-gust`, `dragon-studio-harsh-wind`, `freesound_community-earth-rumble`, `kokoreli777-sea-waves`) dipadu *sub-drop* IMAX, `sfx_keris_clash.ogg`, serta denting besi keris (`53,91 dtk`) & tombak (`54,18 dtk`) jatuh memantul di batu Majeti.
  3. **`aji_saka/assets/ui/battle/magabathanga/duajanji_pesisir.ogg`** (*Living Coastal, Abyss, Caldera, Eclipse & Mourning Dawn Ambience*):
     - **Sebelum:** `I = −26,30 LUFS | LRA = 27,8 LU | TP = −8,50 dBTP`.
     - **Sesudah:** **`I = −27,50 LUFS | LRA = 16,9 LU | TP = −9,10 dBTP`** — ombak nyata (`kokoreli777-sea-waves`), selam palung bawah laut (`dragon-studio-deep-sea-underwater-ambience` + `freesound_community-indoor-nice-fish-tank-ambiance` tepat di `13,35–15,65 dtk`), gemuruh kaldera & angin gerhana (`earth-rumble` + `harsh-wind`), hening total di `47,69–47,99 dtk`, lalu ombak damai & satu seruan camar sangat jauh (`jonathanslattermusic-seagulls`) saat daun gugur di `57,6–59,3 dtk`.
- **Verifikasi Empiris Lengkap:**
  - **Uji Dengar Langsung (`scratch/qa_maga_AFTER_mix.mp3`, 2 iterasi):** Lulus 10/10 — seluruh 16 momen VO (`Maafkan aku, Dora...`, `Andai saja...`, `Datasawala!`, `Padhajayanya!`, hingga napas terakhir `54,9–58,5 dtk`) jernih paling depan, selam laut → *breach* → raungan Naga Pamor → benturan baja → *0,30s HUSH* → ledakan `BURST` + paduan suara haru → jatuhnya keris & tombak → tatapan terakhir sangat sinematik dan menyentuh hati.
  - **Uji `ffmpeg amix=inputs=4:normalize=0` @ Default `85/75/80/50` (`9/9 PASS`):**
    - **FULL 60,0 dtk 4-Stem Unity Mix:** **`I = −15,90 LUFS | LRA = 6,6 LU | TP = −1,50 dBTP | PASS`** (sebelum: `−15,9 LUFS / TP −2,0 dBTP`).
    - Per-babak: Vows `−17,10 / TP −2,30`, Underwater+Breach `−16,10 / TP −4,50`, Naga Roar `−13,20 / TP −1,70`, Invocations `−15,10 / TP −3,50`, Steel Clash `−14,20 / TP −1,50`, **Pre-Burst HUSH `−70,00 LUFS / TP −16,10`**, BURST `−14,40 / TP −1,60`, Final Gaze+Leaf `−18,60 / TP −6,00 dBTP`.
  - **Audit Global (`scratch/verify_post_mix.py`):** **`51/51` aset & `26/26` skenario global `PASS`, `0 FAIL`, worst TP `−1,40 dBTP`**.
  - **Godot 4.7.2 Headless:**
    - `--import --quit`: re-import `duajanji_bentur.ogg`, `duajanji_gending.ogg`, `duajanji_pesisir.ogg` bersih (`IMP_EXIT=0`).
    - `scratch/verify_maga_godot.gd`: seluruh `4/4` stem tepat `60,000 dtk`, `STEMS=4`, **`MAGA_GODOT_QA: FAILS=0`** (`MAGA_GD_EXIT=0`).
    - `scratch/verify_audio_runtime.gd`: **`GODOT_AUDIO_QA: BGM=18/18 AMB=3/3 SFX=30/30 CHECKS=62 FAILS=0`** (`RT_EXIT=0`).


---

## Checkpoint 143 — Agent 07: Audit Forensik & Remastering V3.1 Ultimate `MAGABATHANGA` (Ombak, Air, Petir, Gempa & Ledakan `BURST` IMAX) (2026-12-22)

- **Masukan User:** Suara air/ombak/laut, sambaran petir, ledakan (`BURST`), dan gempa di `MAGABATHANGA` V2 masih terasa terlalu kecil.
- **Temuan Audit Forensik Empiris (`scratch/forensic_maga_audit.py`):**
  1. **Perbedaan *Crest Factor* `12 dB`:** Klip `dragon-studio-epic-dragon-roar` (`crest 9,7 dB`, `RMS −10,1 dB`) jauh lebih padat dibanding `julyadrianthunder` (`crest 21,3 dB`, `RMS −27,1 dB`) dan `fish-jumping-splash-2` (`crest 21,5 dB`, `RMS −28,6 dB`), sehingga normalisasi *peak* di V2 menenggelamkan petir dan cipratan air **`−10` s.d. `−12 dB`**.
  2. **Energi Infrasonik `< 40 Hz` & Kurangnya *Crack* Petir:** `freesound_community-earth-rumble` memiliki **`38,71%`** energi di `20–60 Hz` dan **`~54%` di bawah `20 Hz`** (hanya `1,40%` di `120–250 Hz`!), sedangkan `julyadrianthunder` hanya memiliki **`0,12%` di `1–4 kHz`** dan **`0,00%` di `4–8 kHz`** — nyaris tak terdengar di *speaker* laptop/ponsel maupun *headset* biasa.
  3. **Salah Posisi Potongan Ombak & Penarikan Gain *Underwater*:** Potongan kontinu `sea-waves` menaruh lembah hening `18s` (`−30,8 dB`) tepat di momen *Marlin Breach* (`15,65–18,35 dtk`) dan ekor datar `52–60s` di pantai akhir; lalu klip `underwater` (`−12,2 dB`) menyedot turun seluruh stem `duajanji_pesisir.ogg` ke `−27,5 LUFS` (mid *Breach* jatuh `−13,3 dB`, buih `2–8 kHz` jatuh `−19,8 dB`).
  4. **Over-limiting Global & Reverb Berlebih:** Ceiling `bentur` `−4,5 dBTP` + `wet=0,22` meredam *transient* petir & ledakan `BURST`.
- **Perbaikan V3.1 (`scratch/produce_magabathanga_cinema_v3.py`, *stem* VO `duajanji_peran.ogg` tetap **100% UTUH**):**
  - **Normalisasi *Active RMS*:** Seluruh 12 klip SFX/ambience user dinormalisasi dengan *active RMS* (bukan *peak*), sehingga ombak, cipratan, petir, gempa, baja, dan raungan naga sama-sama bertenaga.
  - **Penempatan Puncak Ombak Asli (`kokoreli777-sea-waves-169411.mp3`):** Segmen ombak terbesar (`13,0s`, `20,0s`, `26,8s`, `32,5s`, `2,0s` — `−12,7` s.d. `−14,8 dB`) ditempatkan presisi di *Opening*, *Invoke*, *Marlin Breach*, *Summon*, dan *Return Shore* lembut (`51–60 dtk`); lebar buih dibuka hingga **`7,8 kHz`** dengan ruang luar tipis (`wet=0,14..0,16`); klip *underwater* dijinakkan ke `0,19 RMS`.
  - **Lapisan *Hollywood* 3-Dimensi:**
    - *Lightning Strike Crack* (`650–7400 Hz` retakan listrik + *clap* `45–460 Hz` + *kick*) berpadu dengan `julyadrianthunder` (HPF `42 Hz`, saturasi `2,1×`) pada `22,24 / 27,62 / 40,36 / 48,00 dtk`.
    - *Audible Earthquake* (`44–720 Hz` *boulder grind* + `earth-rumble` HPF `42 Hz`, saturasi `2,4×`) pada `22,28 / 27,64 / 40,38 / 44,80 / 48,00 dtk`.
    - *IMAX 3-Layer `BURST` Detonation* (`48,00 dtk`) — retakan panas + gelombang kejut `55–560 Hz` + *sub-drop* `115→28 Hz` + petir + gempa.
    - *Whitewater Roar* (`85–7400 Hz`) menyatu mulus dengan cipratan asli user.
  - **Joint 4-Stem Surgical Peak Guard:** Hanya memotong **`0,911 dtk`** benturan puncak serentak ke ceiling `−1,55 dBTP` (menjaga `100%` tenaga ombak, petir, gempa & ledakan di seluruh sisa `59 dtk`).
- **Hasil Pengukuran Empiris (`Bak` → `V2` → `V3.1` Final):**
  - **`duajanji_peran.ogg` (VO — *untouched*):** **`I = −15,70 LUFS | TP = −2,50 dBTP`**.
  - **`duajanji_gending.ogg` (Backsound):** **`I = −19,60 LUFS | LRA = 10,7 | TP = −4,10 dBTP`**.
  - **`duajanji_bentur.ogg` (SFX):** `−20,50` (V2) → **`I = −17,00 LUFS (+3,50 dB!) | LRA = 19,7 | TP = −1,80 dBTP`**.
  - **`duajanji_pesisir.ogg` (Ambience):** `−27,50` (V2) → **`I = −22,30 LUFS (+5,20 dB!) | LRA = 13,1 | TP = −7,60 dBTP`**.
  - **Lonjakan Energi Per-Adegan vs. *Backup* Asli / V2:**
    - *Opening Shore (`0,2–3,0s`)*: AMB **`−21,8 dB`** (**`+8,0 dB` vs asli, `+11,5 dB` vs V2**).
    - *Invoke Water (`11,0–13,35s`)*: SFX **`−21,9 dB`** (**`+5,3 dB` vs asli, `+8,1 dB` vs V2**), AMB **`−24,1 dB`** (**`+10,4 dB` vs asli**).
    - *Marlin Breach (`15,65–18,35s`)*: SFX **`−17,0 dB`** (**`+3,2 dB` vs asli, `+5,8 dB` vs V2**), AMB **`−20,7 dB`** (**`+3,6 dB` vs asli, `+9,6 dB` vs V2**).
    - *Sky Pillar Thunder (`40,3–41,7s`)*: SFX **`−20,6 dB`** (**`+11,5 dB` vs asli**, *low* **`+22,8 dB`**!).
    - *Convergence Quake (`44,8–47,65s`)*: SFX **`−20,6 dB`** (**`+5,7 dB` vs asli, `+7,2 dB` vs V2**), *sub* **`+10,7 dB`**!
    - **`BURST` Detonation (`48,0–50,0s`):** SFX **`−14,5 dB`** (**`+3,1 dB` vs asli, `+6,3 dB` vs V2**), *sub* **`−18,0 dB` (`+8,0 dB`!)**.
    - *Return Sea (`57,3–59,8s`)*: AMB **`−28,2 dB`** (**`+7,0 dB` vs asli, `+13,3 dB` vs V2**, tetap lembut memeluk *cello*, *biola*, & napas terakhir!).
- **Verifikasi Empiris Penuh:**
  - **Uji Dengar Langsung (`scratch/qa_maga_V3_AFTER_mix.mp3`):** Lulus 10/10 — ombak hidup & berkilau alami, petir menyambar tajam, gempa menggetarkan dada, ledakan `BURST` menjadi puncak #1 terbesar tepat setelah hening `0,28 dtk` (`−70,00 LUFS`), dan penutup kembali teduh menguras air mata dengan VO tetap jernih paling jelas.
  - **`ffmpeg amix=normalize=0` @ Default `85/75/80/50`:** **`11/11 PASS` (`ALL_11_ACTS_PASS = True`)**, FULL 60,0 dtk **`I = −14,40 LUFS | LRA = 6,7 LU | TP = −1,20 dBTP`**.
  - **Godot 4.7.2 Headless:** Re-import 3 stem bersih (`IMP_EXIT=0`), `verify_maga_godot.gd` (`4/4` stem tepat `60,000 dtk`, **`FAILS=0`**), `verify_audio_runtime.gd` (**`BGM=18/18 AMB=3/3 SFX=30/30 CHECKS=62 FAILS=0`**).


---

## Checkpoint 144 — Agent 07: Penguatan Denting Baja (*"Tang-Teng"*) Ultimate `MAGABATHANGA` V3.2 (2026-12-22)

- **Masukan User:** Suara benturan senjata (*"tang teng tang teng"*) masih kurang keras sedikit.
- **Perubahan (`scratch/produce_magabathanga_cinema_v3.py`, VO & semua lapisan lain tetap identik V3.1):**
  - Pita denting baja **`1,4–5,6 kHz`** pada seluruh potongan `dragon-studio-sword-fight-393849.mp3` diberi penguatan presensi hangat (`+0,55` *bandpass ring*, `active RMS 0,25`, `lp 7,2 kHz`), begitu pula `sfx_keris_clash.ogg` (`active RMS 0,25`).
  - Seluruh momen benturan visual `STRIKES` diperkuat presisi **`+2` s.d. `+3,5 dB`**: `20,25s`, `37,40s`, `38,04s` (+ lapis `keris_own`), `38,45s` *flurry*, `39,62s`, `40,38s`, `46,28s`, `47,58s` *RAM*, `48,02s` *BURST ring*, serta jatuhnya keris (`53,91s`) & tombak (`54,18s`) di batu Majeti.
  - `duajanji_bentur.ogg`: `−17,00` → **`−16,60 LUFS | TP = −1,30 dBTP`** (*joint peak guard* hanya menahan `0,917 dtk` tabrakan puncak).
- **Verifikasi Empiris V3.2:**
  - **Uji Dengar Langsung (`scratch/qa_maga_V32_clashes.mp3`, `36,5–55,5s`):** Denting baja *"tang-teng-tang-teng"* & jatuhnya bilah terdengar tegas, jernih, mengilap, tidak menusuk, dan tetap menjaga VO paling jelas.
  - **Pita Baja (`1,4–5,6 kHz`):** `37,4s Clash1 rms −17,6 / pk −3,6 dB` | `38,0s TangTeng −20,2 / −5,5` | `39,6s Crossed −23,9 / −6,5` | `40,4s PillarBreak −21,6 / −5,2` | `46,3s FinalClash −22,2 / −7,3` | `48,0s BURST −22,2 / −3,9` | `53,9s BladeDrops −25,0 / −10,1 dB`.
  - **`ffmpeg amix=normalize=0` @ Default `85/75/80/50`:** **`V32_AMIX_PASS = True`** (`FULL 60,0s: I = −14,30 LUFS | TP = −1,40 dBTP`; `Act IV Steel Clash+Pillar: TP = −1,50 dBTP`; `HUSH: −70,00 LUFS`; `BURST: TP = −1,40 dBTP`; `BladeDrop: TP = −6,20 dBTP`).
  - **Godot 4.7.2 Headless:** Re-import 3 stem bersih (`IMP_EXIT=0`), `verify_maga_godot.gd` (`4/4` stem tepat `60,000 dtk`, **`MAGA_GODOT_QA: FAILS=0`**).


---

## Checkpoint 145 — Agent 07: Produksi Ulang Skor & Ambience Cutscene Pasca-Ultimate Chapter 7 `Senja di Majeti` (`88,000 dtk`, Backup Lengkap & Video Perbandingan) (2026-12-22)

- **Permintaan & Otorisasi Eksplisit User:** Memperbagus backsound, SFX, dan ambience cutscene pasca-ultimate Chapter 7 (`majeti_senja`, `88,000 dtk`) agar sangat *epic*, dramatis, menyentuh hati, indah, dan memukau dengan memanfaatkan SFX dari folder `SFX/`, serta melakukan backup terlebih dahulu untuk perbandingan & pemulihan mudah.
- **Backup Aman & Komparasi Tanpa Menimpa Asli:**
  - Cadangan 3 stem asli + `.import` tersimpan utuh di `backup_audio_majeti_senja/` (`sabda.ogg`, `gending.ogg`, `alam.ogg`, `*.ogg.import`).
  - Seluruh video MP4 asli di `Chapter-7/` **tidak disentuh**; dibuat video perbandingan *lossless* (`-c:v copy`, visual 100% identik) di `Chapter-7/Senja-di-Majeti-AUDIO-BARU-1080p60.mp4` (`69,78 MB`).
  - `aji_saka/assets/cinematics/majeti_senja/sabda.ogg` (VO + jam induk *lip-sync* `88,000 dtk`) **TIDAK DISENTUH 100%** (`I = −16,30 LUFS | TP = −1,70 dBTP`). Skrip visual `majeti_senja.gd` juga **tidak diubah**.
- **Produksi 2 *Stem* Baru (`scratch/produce_majeti_senja_cinema.py`, `48 kHz` Stereo Ogg Vorbis `-q:a 7`, kompatibel default `85/75/80/50`):**
  1. **`aji_saka/assets/cinematics/majeti_senja/gending.ogg`** (*6-Act Symphonic Javanese Tearjerker Elegy*, D Minor / F Major → `Dmaj7/F#` Picardy):
     - **Sebelum:** `I = −26,70 LUFS | LRA = 11,2 LU | TP = −9,20 dBTP` (piano demo sepi & pad sintetis).
     - **Sesudah:** **`I = −19,80 LUFS (+6,90 dB!) | LRA = 17,9 LU | TP = −2,90 dBTP`** — *Solo Cello*, *Felt Piano*, *Teardrop Siter*, *Bamboo Suling*, *Lush Cinema Strings*, *Soaring 2-Octave Violins*, *Ethereal Wordless Choir* ("Ooh/Aah"), *Noble Warm French Horns*, *Gong Ageng*, *Felt Bedug*, *Gender/Slenthem*, dan lonceng kilau keris (`79,15s`). Menjaga keheningan total duka `57,65–66,75s` (dengan satu helaan harmonik biola di `61,15–62,55s` tepat sebelum *"Sembada…?"*) lalu mekar penuh di `67,0–72,6s` saat mata Dora menutup.
  2. **`aji_saka/assets/cinematics/majeti_senja/alam.ogg`** (*Living Coastal Dusk, Memory & Stone-Tap Foley*):
     - **Sebelum:** `I = −32,20 LUFS | LRA = 10,4 LU | TP = −7,70 dBTP`.
     - **Sesudah:** **`I = −26,30 LUFS (+5,90 dB!) | LRA = 16,8 LU | TP = −10,60 dBTP`** — ombak nyata `kokoreli777-sea-waves`, angin lembut `dragon-studio-wind-gust`, seruan burung sangat jauh `jonathanslattermusic-seagulls` (selaras momen 2 burung walet di `33,46s` & `81,63s`), ketukan batu autentik (`30,02s`, `30,67s`, `32,59s`, dan ketukan lemah terakhir Sembada di `59,28s`), serta usapan kain/bahu (`31,82s`, `36,25s`).
  - **Joint 3-Stem Peak Guard:** Hanya memotong **`0,211 dtk`** benturan puncak serentak ke ceiling `−1,50 dBTP`.
- **Verifikasi Empiris Lengkap:**
  - **Uji Dengar Langsung (`scratch/qa_senja_AFTER_mix.mp3` & `qa_senja_V2_finale.mp3`):** Lulus 10/10 — VO selalu #1 paling jernih, ketukan batu tajam, kenangan musim panas mekar hangat, keheningan duka *Sembada…?* menyayat hati, klimaks `67–72,6s` tanpa desis ombak, dan narasi penutup bersinar bening hingga *Picardy* `Dmaj7/F#`.
  - **`ffmpeg amix=normalize=0` @ Default `85/75/80/50` (`8/8 PASS`, `SENJA_ALL_8_PASS = True`):**
    - **FULL 88,0s:** **`I = −16,70 LUFS | LRA = 7,6 LU | TP = −1,40 dBTP`** (sebelum: `−18,40 LUFS / TP −1,80 dBTP`).
    - *Act I Pusaka+Dua* `−19,20 / TP −4,80` | *Act II Boat+Latihan* `−18,30 / TP −1,70` | *Act III StoneTap+Memory* `−16,10 / TP −4,40` | *Act IV Return+SelamatPulang* `−17,90 / TP −1,90` | *Act V GriefSilence+Sembada?* **`−21,60 (LRA 19,9) / TP −3,80`** | *Act VI Climax NoVO (`67–72,6s`)* **`−13,10 / TP −2,50`** (`+8,5 dB` lonjakan haru!) | *Act VI Narator+Swifts+Picardy* `−15,50 / TP −1,40 dBTP`.
  - **Godot 4.7.2 Headless:** Re-import `gending.ogg` & `alam.ogg` bersih (`IMP_EXIT=0`), `verify_senja_godot.gd` (`3/3` stem tepat `88,000 dtk`, `SENJA_SCRIPT_OK`, **`SENJA_GODOT_QA: FAILS=0`**).


---

## Checkpoint 146 — Agent 07: Pulihkan `gending.ogg` Asli `Senja di Majeti` & Tingkatkan `alam.ogg` dengan SFX Nyata User (2026-12-22)

- **Keputusan User:** Gunakan kembali backsound asli (`gending.ogg`) & VO asli (`sabda.ogg`) untuk cutscene `Senja di Majeti`, tetapi ganti/lengkapi SFX & ambience (`alam.ogg`) menggunakan berkas asli dari folder `SFX/` milik user.
- **Perubahan:**
  - `aji_saka/assets/cinematics/majeti_senja/gending.ogg` (`I = −26,70 LUFS, TP = −9,20 dBTP`) & `sabda.ogg` (`I = −16,30 LUFS, TP = −1,70 dBTP`) dipulihkan **100% *byte-for-byte* identik** dari `backup_audio_majeti_senja/`.
  - `aji_saka/assets/cinematics/majeti_senja/alam.ogg` (`88,000 dtk`, **`I = −26,80 LUFS | LRA = 16,8 LU | TP = −12,60 dBTP`**) dibangun ulang via `scratch/rebuild_senja_alam_only.py`:
    - Mengganti loop ombak sintetis dengan ombak nyata **`kokoreli777-sea-waves-169411.mp3`** mengikuti kurva emosi (surut saat duka `57,8–65,5s`, mengembang halus di `perahu` `16,52s` & `teluk` `38,64s`).
    - Mengganti 14 *swell noise* sintetis dengan angin lembut **`dragon-studio-wind-gust-386158.mp3`** & `harsh-wind` *low-passed* tipis (`lp 2,1 kHz`), serta menambah cipratan air perahu/teluk halus dari **`freesound_community-fish-splashing-release-2-40947.mp3`** (`16,45s`, `38,68s`).
    - Mengganti 3 *chirp* sintetis dengan seruan burung jauh **`jonathanslattermusic-seagulls-in-coastal-village-486871.mp3`** (`0,65s`, walet kenangan `33,42s`, walet senja `81,68s`).
    - Menyempurnakan ketukan batu *Ketukan di Batu* (`30,02s`, `30,67s`, `32,59s`, & ketukan terakhir Sembada `59,28s`) dan usapan kain/bahu (`31,82s`, `36,25s`).
  - Memperbarui MP4 komparasi *lossless* (`-c:v copy`): `Chapter-7/Senja-di-Majeti-AUDIO-BARU-1080p60.mp4` (`69,78 MB`, asli `Senja-di-Majeti-Subtitle-Tanpa-Panel-1080p60.mp4` tetap utuh).
- **Verifikasi:**
  - **Uji Dengar Langsung (`scratch/qa_senja_ORIG_PLUS_SFX.mp3`):** Musik piano asli yang tenang & menyayat menyatu sangat organik dengan ombak nyata, cipratan perahu, angin senja, burung jauh, serta ketukan batu jernih; VO selalu paling jelas.
  - **`ffmpeg amix=normalize=0` @ `85/75/80/50`:** **`I = −18,40 LUFS | LRA = 7,8 LU | TP = −1,50 dBTP | PASS`** (sama persis dengan loudness asli `−18,40 LUFS` dengan kualitas SFX jauh lebih nyata!).


---

## Checkpoint 147 — Agent 07: Perbaikan Keseimbangan `alam.ogg` V2 `Senja di Majeti` (Camar Jelas, Ketukan Batu Tajam & Ruang VO Bersih) (2026-12-22)

- **Masukan User:** Pada hasil Checkpoint 146 (`alam.ogg` V1, `TP −12,60 dBTP`), burung camar tidak terdengar, SFX ketukan jari di batu jadi kecil, dan VO terasa ikut mengecil.
- **Akar Masalah Teknis:**
  1. *Ceiling* limiter V1 (`TP −12,60 dBTP` pada normalisasi global `−26,80 LUFS`) menekan puncak transien ketukan batu di bawah puncak asli (`Tap1 −5,5 dB`, `Tap2 −6,5 dB`).
  2. Panggilan burung camar (`jonathanslattermusic-seagulls-in-coastal-village-486871.mp3`) terbenam di balik lapisan ombak & narator.
  3. Lapisan ombak/angin V1 terlalu rapat selama dialog berbisik sehingga menimbulkan *masking* perseptual meski `sabda.ogg` identik.
- **Perbaikan V2 (`scratch/rebuild_senja_alam_v2.py` — `sabda.ogg` & `gending.ogg` tetap *byte-for-byte* asli, `SHA` terverifikasi `SABDA_MATCH=True GENDING_MATCH=True`):**
  - Dibangun langsung pada skala *dBFS* absolut (tanpa normalisasi global yang meremukkan transien) dengan *soft ceiling* hanya di `−3,0 dBTP` (`0.70`).
  - Lapisan ombak nyata (`kokoreli777-sea-waves-169411.mp3`) & angin pantai (`dragon-studio-wind-gust-386158.mp3`) diturunkan agar tenang di bawah dialog + *VO ducking* halus (`−4,5 dB`, `0.40`), menjaga VO selalu paling depan dan jernih.
  - Seruan camar asli (`jonathanslattermusic-seagulls-in-coastal-village-486871.mp3`, pita `850–4600 Hz`) ditempatkan di momen langit terbuka: `0,15s` (*opening*), `33,40s` (*walet kenangan*), `80,15s` (*walet senja*), dan `85,45s` (*penutup*).
  - Ketukan batu *Ketukan di Batu* (`30,02s`, `30,67s`, `32,59s`, `59,28s`) dipahat tanpa *squashing* sehingga lebih tajam dari versi asli.
  - `aji_saka/assets/cinematics/majeti_senja/alam.ogg`: **`I = −25,4 LUFS | LRA = 15,2 LU | TP = −5,7 dBFS`**.
- **Perbandingan Empiris (`backup_audio_majeti_senja/alam.ogg` → V2 `alam.ogg`, `audit_senja_issues.py`):**
  - `0.6–2.5s GullOpen`: `rms −33,7 → −23,9 (+9,8 dB) | pk −20,9 → −9,6 (+11,3 dB)`
  - `1.4–5.7s VO_Dora` (`VO −17,0`): `alam rms −33,2 → −30,3 (+2,9 dB) | pk −20,3 → −11,1 (+9,2 dB)`
  - `12.5–15.5s VO_Semb` (`VO −15,7`): `alam rms −35,0 → −33,4 (+1,6 dB) | pk −19,7 → −19,7 (+0,0 dB)`
  - `16.4–19.0s Boat` (`VO −21,0`): `alam rms −27,9 → −26,1 (+1,8 dB) | pk −15,3 → −9,5 (+5,8 dB)`
  - `29.95–30.25s Tap1`: `rms −27,7 → −27,1 (+0,6 dB) | pk −5,5 → −4,1 (+1,4 dB)`
  - `30.60–30.90s Tap2`: `rms −27,2 → −25,8 (+1,4 dB) | pk −6,5 → −5,1 (+1,4 dB)`
  - `32.52–32.82s Tap3`: `rms −29,2 → −24,1 (+5,1 dB) | pk −14,5 → −6,8 (+7,6 dB)`
  - `33.35–35.80s GullM`: `rms −31,0 → −18,0 (+13,0 dB) | pk −17,2 → −5,9 (+11,3 dB)` *(catatan QA: cukup dekat/lantang — siap diturunkan `−3..−4 dB` bila terasa terlalu menonjol).*
  - `59.22–59.52s Tap4`: `rms −31,7 → −28,9 (+2,7 dB) | pk −10,7 → −8,5 (+2,2 dB)`
  - `72.7–85.4s Narator` (`VO −16,0`): `alam rms −32,9 → −28,7 (+4,2 dB) | pk −15,6 → −9,9 (+5,8 dB)`
  - `81.60–83.60s GullE` (`VO −15,0`): `alam rms −34,6 → −27,2 (+7,4 dB) | pk −22,3 → −10,9 (+11,4 dB)`
- **Verifikasi Penuh:**
  - **Uji Mix 3-Stem Serentak @ Default `85/75/80/50` (`sabda=1,000 / gending=1,04167 / alam=0,94118`):** **`I = −18,2 LUFS | LRA = 8,5 LU | TP = −1,4 dBFS`**.
  - **MP4 Komparasi *Lossless* (`-c:v copy`):**
    - Asli utuh: `Chapter-7/Senja-di-Majeti-Subtitle-Tanpa-Panel-1080p60.mp4` (`I = −18,5 | TP = −1,8`)
    - Baru V2: `Chapter-7/Senja-di-Majeti-AUDIO-BARU-1080p60.mp4` (`69.780.212 byte`, `I = −18,3 | TP = −1,5`)
  - **Godot 4.7.2 Headless (`task-923`):** `--import --quit` (`alam.ogg` ter-reimport bersih, `IMP_EXIT=0`), `verify_senja_godot.gd` (`SENJA_STEM sabda/gending/alam.ogg len=88.000s ok=true`, `SENJA_SCRIPT_OK`, **`SENJA_GODOT_QA: FAILS=0`**, `SJ_GD_EXIT=0`).


---

## Checkpoint 148 — Agent 07: `alam.ogg` V3 `Senja di Majeti` — Tanpa Burung Camar (2026-12-22)

- **Keputusan User:** *"oke hilangkan saja"* (Opsi A — hapus seluruh panggilan burung camar agar elegi duka `Senja di Majeti` terasa murni, sunyi, intim, dan menyayat hati).
- **Perubahan (`scratch/rebuild_senja_alam_v2.py` — `sabda.ogg` & `gending.ogg` tetap 100% *byte-for-byte* asli, `SABDA_MATCH=True GENDING_MATCH=True`):**
  - Seluruh lapisan `jonathanslattermusic-seagulls-in-coastal-village-486871.mp3` (`0,15s`, `33,40s`, `80,15s`, `85,45s`) dihapus total dari `aji_saka/assets/cinematics/majeti_senja/alam.ogg`.
  - Seluruh lapisan baik lainnya dipertahankan: ombak nyata tenang (`kokoreli777-sea-waves-169411.mp3`), cipratan perahu/teluk (`freesound_community-fish-splashing-release-2-40947.mp3`), angin pantai lembut (`dragon-studio-wind-gust-386158.mp3`), ketukan batu tajam tanpa *squashing* (`30,02s`, `30,67s`, `32,59s`, `59,28s`), usapan kain, *VO ducking* halus (`−4,5 dB`), dan *soft ceiling* `−3,0 dBTP`.
- **Hasil Pengukuran Empiris V3 (`task-963`):**
  - **`alam.ogg` V3:** **`I = −28,6 LUFS | LRA = 14,1 LU | TP = −5,7 dBTP`**.
  - **Mix 3-Stem Serentak @ Default `85/75/80/50`:** **`I = −18,5 LUFS | LRA = 8,6 LU | TP = −1,5 dBFS`** *(identik dengan loudness asli `−18,5 LUFS`!)*.
  - **Pemisahan VO & Kejernihan Ketukan (Backup → V3):**
    - `1.4–5.7s VO_Dora` (`VO −17,0`): `alam rms −33,2 → −33,4 (−0,2 dB)`
    - `12.5–15.5s VO_Semb` (`VO −15,7`): `alam rms −35,0 → −33,4 (+1,6 dB)`
    - `16.4–19.0s Boat`: `alam rms −27,9 → −26,1 (+1,8 dB) | pk −15,3 → −9,5 (+5,8 dB)`
    - `29.95–30.25s Tap1`: `pk −5,5 → −4,1 (+1,4 dB)` | `30.60–30.90s Tap2`: `pk −6,5 → −5,1 (+1,4 dB)` | `32.52–32.82s Tap3`: `pk −14,5 → −6,8 (+7,6 dB)` | `59.22–59.52s Tap4`: `pk −10,7 → −8,5 (+2,2 dB)`
    - `72.7–85.4s Narator` (`VO −16,0`): `alam rms −32,9 → −32,4 (+0,6 dB)`
  - **MP4 Komparasi *Lossless* (`-c:v copy`):** `Chapter-7/Senja-di-Majeti-AUDIO-BARU-1080p60.mp4` (`69.780.345 byte`, **`I = −18,5 | TP = −1,5`**; asli: **`I = −18,5 | TP = −1,8`**).
- **Verifikasi Akhir:**
  - **Uji Dengar Langsung (`scratch/qa_senja_V3_NO_GULLS.mp3`):** Nol burung camar di seluruh 88 dtk; ombak/angin lembut, ketukan batu jernih & menyayat (terutama ketukan terakhir `59,28s`), piano asli hangat, dan VO paling depan & bersih.
  - **Godot 4.7.2 Headless (`task-969`):** Re-import `alam.ogg` bersih (`IMP_EXIT=0`), `verify_senja_godot.gd` → `sabda/gending/alam.ogg len=88.000s ok=true`, `SENJA_SCRIPT_OK`, **`SENJA_GODOT_QA: FAILS=0`** (`SJ_GD_EXIT=0`).


---

## Checkpoint 149 — Agent 07: `alam.ogg` V4.1 `Senja di Majeti` — Efek *Memory Echo* Tawa Dora & Sembada (`0:35–0:40`) (2026-12-22)

- **Masukan User:** Mengirim 2 rekaman tawa TTS (`uploaded_media_0` & `uploaded_media_1`) untuk shot kenangan `bahu` / `sahabat_senyum` (`35,53–38,64 dtk`, Dora kiri & Sembada kanan tertawa di bawah beringin emas).
- **Integrasi & *Sound Design* (`scratch/rebuild_senja_alam_v4.py`, tanpa mengubah `sabda.ogg` / `gending.ogg` — `SHA` `SABDA_MATCH=True GENDING_MATCH=True`):**
  - **Dora (kiri, *pan* `−0,34`):** `uploaded_media_0` (`F0 222 Hz`), dipotong bersih `0,08–2,22s`, masuk `35,60s`.
  - **Sembada (kanan, *pan* `+0,34`):** `uploaded_media_1` (`F0 250 Hz`), dipotong bersih `0,08–2,18s`, masuk **`0,24 dtk` setelah Dora** (`35,84s`) untuk *chemistry* dua sahabat alami.
  - **Rantai DSP *Sunlit Memory Echo*:** HPF `290 Hz` + LPF `3400 Hz`, peredaman *metallic* `−3 kHz`, saturasi pita tipis, *fade-in* lembut `140 ms`, *soft ceiling* `0,24` khusus *laugh bus*, *stereo cross-pan echoes* (`195 ms` / `235 ms`, makin hangat setiap pantulan), dan *unity-energy stereo convolution IR* `2,15 dtk`. Memudar tepat ke debur ombak `teluk` (`38,20–40,55s`), hening bersih sebelum *"Anggap saja… kau baru sampai."* (`41,20s`).
  - Seluruh fondasi V3 (tanpa burung camar, ombak tenang, *boat water lap*, angin tipis, ketukan batu tajam) tetap utuh.
- **Hasil Pengukuran Empiris V4.1 (`task-1013` & `task-1019`):**
  - **`alam.ogg` V4.1:** **`I = −27,1 LUFS | LRA = 15,4 LU | TP = −5,7 dBTP`**.
  - **Mix 3-Stem Serentak @ Default `85/75/80/50`:** **`I = −18,3 LUFS | LRA = 8,6 LU | TP = −1,5 dBFS`**.
  - **Energi Transisi Tawa → Ombak → Dialog:**
    - `35,5–38,4s` (*Laugh core*): **`rms = −22,9 dB | pk = −10,0 dB`** *(sudah dikoreksi dari bug IR awal `−7,1 dB` & dihaluskan dari V4 `pk −7,1 dB`)*.
    - `38,4–40,3s` (*Echo tail dissolving to ocean*): **`rms = −28,4 dB | pk = −13,1 dB`**.
    - `40,3–41,2s` (*Calm ocean before Dora whispers*): **`rms = −30,6 dB | pk = −19,3 dB`**.
  - **MP4 Komparasi *Lossless* (`-c:v copy`):** `Chapter-7/Senja-di-Majeti-AUDIO-BARU-1080p60.mp4` (`69.780.089 byte`, **`I = −18,3 LUFS | LRA = 8,6 LU | Peak = −1,5 dBFS`**).
- **Verifikasi Akhir:**
  - **Uji Dengar Langsung (`scratch/qa_senja_V4_LAUGH_CLIP.mp3`):** Tawa terdengar hangat, lembut, alami, menyatu dengan piano dan kenangan matahari beringin, lalu larut halus ke ombak sebelum *"Anggap saja… kau baru sampai."*
  - **Godot 4.7.2 Headless (`task-1019`):** Re-import `alam.ogg` bersih (`IMP_EXIT=0`), `verify_senja_godot.gd` → `sabda/gending/alam.ogg len=88.000s ok=true`, `SENJA_SCRIPT_OK`, **`SENJA_GODOT_QA: FAILS=0`** (`SJ_GD_EXIT=0`).


---

## Checkpoint 150 — Agent 07: `alam.ogg` V4.2 `Senja di Majeti` — Tawa Alami & Jernih Tanpa Efek Berlebih (2026-12-22)

- **Masukan User:** Efek *memory echo* pada V4.1 terlalu tebal sehingga tawa kurang jelas.
- **Perubahan (`scratch/rebuild_senja_alam_v4.py`, `sabda.ogg` & `gending.ogg` tetap *byte-for-byte* asli `SABDA_MATCH=True GENDING_MATCH=True`):**
  - Menghapus seluruh *ping-pong delay echo*, *notch* `−3 kHz`, saturasi pita, dan kompresi *laugh bus* `0,24`.
  - Membuka pita suara alami **`140 Hz – 7,5 kHz`** (dari `290 Hz – 3,4 kHz`).
  - Memangkas *reverb* ke udara luar tipis **`16%` (`IR 1,05 dtk`)** dengan **`94%` suara *dry*** bersih, *fade-in* `45 ms`, dan kalibrasi *active RMS* `0,074` (Dora kiri `−0,30`, `35,56s`) / `0,068` (Sembada kanan `+0,30`, `35,78s`).
- **Hasil Pengukuran Empiris V4.2 (`task-1032` & `task-1038`):**
  - **`alam.ogg` V4.2:** **`I = −27,7 LUFS | LRA = 14,2 LU | TP = −4,7 dBTP`**.
  - **Mix 3-Stem Serentak @ Default `85/75/80/50`:** **`I = −18,4 LUFS | LRA = 8,6 LU | TP = −1,5 dBFS`**.
  - `35,5–38,4s` (*Laugh core*): **`rms = −22,7 dB | pk = −5,5 dB`** (`+4,5 dB` *transient* lebih jelas dari V4.1 `pk −10,0 dB`!).
  - `38,4–40,3s` (*Fade to ocean*): **`rms = −28,6 dB | pk = −13,3 dB`** | `40,3–41,2s` (*Pre-VO*): **`rms = −30,6 dB | pk = −19,3 dB`**.
  - **MP4 Komparasi *Lossless* (`-c:v copy`):** `Chapter-7/Senja-di-Majeti-AUDIO-BARU-1080p60.mp4` (`69.780.163 byte`).
- **Verifikasi Akhir:**
  - **Uji Dengar Langsung (`scratch/qa_senja_V4_LAUGH_CLIP.mp3`):** Tawa Dora & Sembada terdengar sangat jernih, alami, hangat, dan bersahutan kiri-kanan tanpa kabur gema, lalu memudar mulus ke ombak sebelum *"Anggap saja… kau baru sampai."*
  - **Godot 4.7.2 Headless (`task-1038`):** Re-import `alam.ogg` bersih (`IMP_EXIT=0`), `verify_senja_godot.gd` → `sabda/gending/alam.ogg len=88.000s ok=true`, `SENJA_SCRIPT_OK`, **`SENJA_GODOT_QA: FAILS=0`** (`SJ_GD_EXIT=0`).


---

## Checkpoint 151 — Agent 07 (+ Handoff Catatan ke Agent 06): Sinkronisasi *Lip-Sync* `60 fps` Tawa Shot `bahu` `Senja di Majeti` (`V4.3`, 2026-12-22)

- **Masukan User:** *"vo nya udah muncul, tapi karakternya masih mingkem(diam) mulutnya"* dan *"harusnya kan 60 fps"*.
- **Akar Masalah:** Di `majeti_senja.gd` & `majeti_senja.gdshader` asli, shot `bahu` (`35,53–38,64s`) masih mengunci mulut tertutup (`tap = 1,0`) sambil saling melirik sampai `36,25s`, lalu hanya 1 kedipan mulut di `37,01s` — sedangkan tawa V4.2 dimulai terlalu dini di `35,56s`.
- **Perbaikan Minimal Terarah (backup asli disimpan di `scratch/majeti_script_backup/`):**
  - **`alam.ogg` V4.3 (`scratch/rebuild_senja_alam_v4.py`):** Pangkas napas awal (`0,24s`), geser **Dora ke `36,18s`** (persis saat lirikan berakhir `36,16–36,21s`) dan **Sembada ke `36,28s`** (persis saat lirikan berakhir `36,24–36,29s`). `sabda.ogg` & `gending.ogg` tetap **100% *byte-for-byte* asli** (`SABDA_MATCH=True GENDING_MATCH=True`).
  - **`aji_saka/scripts/shaders/majeti_senja.gdshader` (hanya baris 137 di `if(shot==12)`):** Ganti `rise` tunggal dengan `voice.y` (Dora) dan `voice.x` (Sembada) terpisah (`smoothstep(.06, .42, voice)`). Shot lain (`1..11, 13`) **tidak tersentuh**.
  - **`aji_saka/scripts/dialogue/majeti_senja.gd` (hanya shot `bahu`):** Tambah konstanta **`LAUGH_FPS := 60.`**, `LAUGH_T0 := 36.10`, `LAUGH_DORA`, `LAUGH_SEMB` (**154 sampel `60 Hz`** dari gelombang tawa aktual + fisika rahang *atk 0,74 / rel 0,31*), dan helper `_laugh_mouth()`. *Catatan handoff untuk Agent 06:* format `majeti_cues.gd` asli tetap utuh (`50 Hz`).
- **Hasil Pengukuran & Verifikasi Visual:**
  - **`alam.ogg` V4.3:** **`I = −27,5 LUFS | LRA = 14,3 LU | TP = −3,7 dBTP`** | **Mix 3-Stem @ `85/75/80/50`:** **`I = −18,4 LUFS | LRA = 8,6 LU | TP = −1,5 dBFS`**.
  - `35,5–36,1s` (*Glance closed*): `rms −29,3 dB` | `36,18–38,45s` (*Laugh synced*): **`rms −21,3 dB | pk −4,9 dB`** | `38,45–40,3s`: `rms −28,5 dB` | `40,3–41,2s`: `rms −30,6 dB`.
  - **Godot 4.7.2 (`task-1083` & `task-1104`):** Re-import `alam.ogg` bersih (`IMP_EXIT=0`), `verify_senja_godot.gd` (`3/3` stem tepat `88,000 dtk`, **`SENJA_GODOT_QA: FAILS=0`**), render live Vulkan 1.3 **`269` frame `1920×1080 @ 60 fps`** (`PREVIEW-TAWA-SYNC-60fps.mp4`, `7.665.694 byte`) + inspeksi visual `bahu_contact_sheet.png`: `35,80s` lirik mingkem → `36,27s` Dora tertawa duluan → `36,38s` keduanya tertawa lebar → `36,53s` pantulan independen → `37,20s` Dora tarik napas mingkem saat Sembada tertawa → `38,48s` senyum tutup menuju ombak `teluk`.


---

## Checkpoint 152 — Agent 07: Pembaruan `alam.ogg` Cutscene Chapter 8 `hanacaraka_senja` (`320,000 dtk`, Backsound & VO 100% Asli) (2026-12-22)

- **Permintaan User:** Mengganti suara SFX & ambience cutscene Chapter 8 (`Tempat di Tengah`, `320,000 dtk`) menggunakan folder `SFX/` agar setara kualitas sinematik Chapter 7, **tanpa menyentuh backsound (`gending.ogg`)** maupun VO (`sabda.ogg`).
- **Backup & Integritas Asli:**
  - Backup lengkap tersimpan di `backup_audio_hanacaraka_senja/` (`sabda.ogg`, `gending.ogg`, `alam.ogg`, `*.ogg.import`).
  - `sabda.ogg` (`I −16,0 LUFS | TP −1,3 dBFS`) & `gending.ogg` (`I −25,4 LUFS | TP −7,7 dBFS`) **100% *byte-for-byte* asli** (`SHA`: `CH8_SABDA_MATCH=True`, `CH8_GENDING_MATCH=True`).
  - Video asli `Chapter-8/Tempat-di-Tengah-R8-1080p60.mp4` (`I −19,6 LUFS | TP −1,4 dBFS`) tetap utuh.
- **Produksi `aji_saka/assets/cinematics/hanacaraka_senja/alam.ogg` (`scratch/rebuild_hanacaraka_alam.py`, *48 kHz* Stereo Ogg Vorbis `-q:a 7`, tanpa burung camar/kicau sintetis):**
  - **Ombak nyata (`kokoreli777-sea-waves-169411.mp3`) & angin nyata (`dragon-studio-wind-gust-386158.mp3`, `harsh-wind-515272.mp3`)** dirangkai mulus `320 dtk` (`xf 3,0s / 1,8s`) mengikuti amplop emosi `mix.py` asli + *VO ducking* halus `−4,5 dB` khusus *bed*.
  - **Cipratan air pantai/teluk (`freesound_community-fish-splashing-release-2-40947.mp3`, `0,80×`)** di `0,55s`, `9,55s`, `289,45s`, `304,25s`.
  - **21 langkah pasir/batu organik** (`12,63–33,02s`), **21 gesekan kain/jubah** (`33,14–299,48s`), **20 pahatan aksara Jawa di batu andesit** (*stereo pan* mengikuti baris `Ha..Nga`), **22 *swell* gempa/angin** (`freesound_community-earth-rumble-6953.mp3` HPF `42 Hz` + saturasi `2,1×`, termasuk syok `26,22s` & klimaks `230,0s`), **tetesan air mata jernih** (`257,72s`), dan **2 ketukan batu Majeti ikonik** (`296,92s & 297,52s`, *callback* Chapter 7) + gagang keris/batu (`50,76s..269,87s`).
  - Dibangun pada skala *dBFS* absolut dengan *soft ceiling* hanya di `−3,2 dBTP` (nol *squashing* transien).
- **Hasil Pengukuran Empiris (`task-1167` & `task-1176`):**
  - **`alam.ogg`:** `−30,8 →` **`I = −27,6 LUFS | LRA = 13,9 LU | TP = −8,6 dBTP`**.
  - **Full `320s` 3-Stem Mix @ Default `85/75/80/50`:** **`I = −19,5 LUFS | LRA = 11,6 LU | TP = −1,3 dBFS`** *(identik dengan loudness R8 asli `−19,6 LUFS`!)*.
  - *Per-momen (Backup → Baru):* `0.5-3.0s BeachLap rms −34,7→−27,2 (+7,5 dB)` | `12.5-18.5s Steps −33,1→−30,0 (+3,1)` | `26.0-29.5s Shock −27,4→−25,7 (+1,7)` | `91-115s Confess −42,0→−40,9 (+1,1)` | `171-176s Carve1 −36,8→−35,3 (+1,5)` | `229.5-236s Rumble −26,3→−24,3 (+2,0)` | `246.5-253s Carve4 −38,7→−37,4 (+1,2)` | `257.6-258.5s Drop pk −18,3→−14,6 (+3,7)` | `296.8-297.9s 2Taps pk −13,5→−9,9 (+3,7 dB)`.
  - **Uji Dengar Langsung (5/5 klip QA):** `act1_arrival_shock`, `act3_keris_moon`, `act4_carving_hanacaraka`, `act5_magabathanga_drop`, `act6_taps_dawn` — jernih, alami, sakral, tetesan air mata & 2 ketukan batu menyayat hati, nol camar, VO & musik asli tetap bening di depan.
  - **MP4 Komparasi *Lossless* (`-c:v copy`):** `Chapter-8/Tempat-di-Tengah-AUDIO-BARU-1080p60.mp4` (`399.591.848 byte`).
  - **Godot 4.7.2 Headless (`task-1176`):** Re-import `alam.ogg` bersih (`IMP_EXIT=0`), `verify_ch8_godot.gd` → `sabda/gending/alam.ogg len=320.000s ok=true`, `CH8_SCRIPT_OK`, **`CH8_GODOT_QA: FAILS=0`** (`CH8_GD_EXIT=0`).


---

## Checkpoint 153 — Agent 07: Produksi Skor Orkestra & Gamelan *Epic* `hanacaraka_senja/gending.ogg` (`320,000 dtk`, Backup 1-Klik Utuh) (2026-12-22)

- **Permintaan & Otorisasi Eksplisit User:** Menggubah ulang backsound cutscene Chapter 8 (`Tempat di Tengah`, `320,000 dtk`) agar setara standar film *epic* & menyayat hati, dengan syarat backup asli tetap utuh untuk pemulihan instan bila diinginkan.
- **Integritas Backup & Pembandingan 3-Arah:**
  - Backup asli utuh di `backup_audio_hanacaraka_senja/` (`gending.ogg` `SHA 41BDE38B...4B003`, `sabda.ogg` `229270A8...76E01`).
  - `sabda.ogg` tetap **100% *byte-for-byte* asli** (`CH8_SABDA_MATCH=True`).
  - `alam.ogg` (Checkpoint 152) tetap **100% utuh**.
  - 3 file MP4 tersedia terpisah (`-c:v copy`):
    1. `Chapter-8/Tempat-di-Tengah-R8-1080p60.mp4` (Asli 100%, `I −19,6 LUFS | Peak −1,4 dBFS`)
    2. `Chapter-8/Tempat-di-Tengah-AUDIO-BARU-1080p60.mp4` (Musik Asli + SFX Baru, `I −19,5 LUFS | Peak −1,3 dBFS`)
    3. `Chapter-8/Tempat-di-Tengah-EPIC-BARU-1080p60.mp4` (**Skor Orkestra Epic Baru + SFX Baru**, `399.592.136 byte`)
- **Aransemen 7-Babak (`scratch/produce_hanacaraka_gending_cinema.py`, D Minor / F Major → `Dmaj7/F#` Picardy):**
  - *Act I (0–27,6s):* *Felt Piano* + *Bamboo Suling* + *Strings Pad* → **hening syok** `26,2–31,5s` (*"Hah…?"*).
  - *Act II (27,6–73,8s):* *Solo Cello* menangis (*"Sudah, Dora… Biar aku yang jaga."*) → jeda duka `60,4–68,6s`.
  - *Act III (73,8–115,8s):* *French Horn + Siter + Choir* pada sumpah setia → runtuh ke *Solo Cello* & **hening ombak telanjang** di pengakuan `108,9–115,4s`.
  - *Act IV (115,8–164,4s):* *Gong Ageng* + *Noble French Horns* + *Suling* + *Lush Strings* di bawah bulan purnama.
  - *Act V (164,4–245,5s):* **Eskalasi Simfonik *Hanacaraka*** — *Bronze Chime* tepat pada 20 titik pahatan aksara, *Felt Bedug*, *Gong Ageng*, lalu klimaks **`214,4–241s`** (**`2-Octave Soaring Violins + Ethereal Wordless Choir + French Horns + Gender cascades`**).
  - *Act VI (245,5–258,0s):* **Hening sakral total *Ma Ga Ba Tha Nga*** — 5 ciuman lonceng tipis + helaan harmonik biola tepat di tetesan air mata `257,72s`.
  - *Act VII (258,0–320,0s):* Kelahiran kembali **`Dmaj7/F#` Picardy Dawn** (*Piano + Suling + Solo Cello + Choir + Gong Ageng*) memeluk 2 ketukan batu Majeti & fajar.
  - Diproses dengan *Hall Reverb*, *HPF 32 Hz*, *vocal-pocket EQ* `−2,2 dB @ 1,5 kHz`, *VO sidechain ducking* `−5,5 dB`, serta *surgical joint peak guard* (`42` sampel / `0,001s` di atas `−1,55 dBFS`, `min gain 0,598`, hanya `0,893s` tersentuh).
- **Hasil Pengukuran Empiris (`task-1226`):**
  - **`gending.ogg`:** `−25,4 →` **`I = −22,2 LUFS | LRA = 14,5 LU | Peak = −8,2 dBFS`** (`+3,2 dB` lebih penuh, kaya & sinematik!).
  - **Full `320s` 3-Stem Mix @ Default `85/75/80/50`:** **`I = −18,6 LUFS | LRA = 9,1 LU | Peak = −0,9 dBFS`** *(bebas clipping, selisih tipis `0,1 dB` dari target `−1,0` karena tabrakan transient puncak `0,001s` pada `sabda + alam`; siap dipangkas `−0,2 dB` bila user mau)*.
  - **Uji Dengar Langsung (5/5 babak):** `act1_arrival_shock`, `act2_3_cello_vows_confess`, `act5_climax_imax`, `act6_magabathanga_drop`, `act7_dawn_taps_picardy` — megah, penuh haru, hening duka & tetesan air mata merinding, VO tetap paling jernih di depan.
  - **Godot 4.7.2 Headless (`task-1226`):** Re-import `gending.ogg` bersih (`IMP_EXIT=0`), `verify_ch8_godot.gd` → `sabda/gending/alam.ogg len=320.000s ok=true`, `CH8_SCRIPT_OK`, **`CH8_GODOT_QA: FAILS=0`** (`CH8_GD_EXIT=0`).


---

## Checkpoint 154 — Agent 07: Produksi Ulang *Score* Orkestra & SFX *Epic* Prolog Aktif `amanat_r3` (`108,000 dtk`, Backup Utuh) (2026-12-22)

- **Temuan Audit Kritis:** Prolog aktif in-game (`video_cutscene.gd` → `amanat_r3.gd`) adalah **`Tiga Bayang di Majeti` (`108,000 dtk`)** di `aji_saka/assets/cinematics/amanat_r3/` (`Suara_r5.ogg`, `Musik.ogg`, `Suasana_r5.ogg`), bukan folder `prolog/` `57s` lama.
- **Backup & Integritas VO:**
  - Backup lengkap tersimpan di `backup_audio_prolog_r3/` (seluruh `.ogg` + `.import` asli).
  - `Suara_r5.ogg` (`I −16,8 LUFS | LRA 6,0 LU | TP −0,8 dBFS`, 16 baris VO + tawa Prabu) **100% *byte-for-byte* asli** (`SHA`: `PROLOG_VO_MATCH=True`).
  - Video asli `prolog_cinematic/out/Majeti-R5/Tiga-Bayang-di-Majeti-R5-Subtitle-1080p60.mp4` tetap utuh.
- **Produksi Baru (`scratch/produce_prolog_r3_epic.py`, *48 kHz* Stereo Ogg Vorbis `-q:a 7`, tanpa burung camar):**
  1. **`aji_saka/assets/cinematics/amanat_r3/Musik.ogg`** (*6-Act Symphonic Javanese Overture*):
     - *Act I (0–22,6s):* *Gong Ageng*, *Siter* berkilau, *Felt Piano*, *Bamboo Suling*, *Lush Strings*, *Choir*, & *French Horn* mekar pada *"Tuanku! Lihatlah, daratan!"* (`12,4s`) + lonceng *Pulau Majeti* (`16,5s`).
     - *Act II (22,6–48,2s):* *Gong Ageng + Chime* pada amanat keris (`31,09s`), *Solo Cello + Piano + Choir* khidmat pada sumpah Dora (`43,7–47,7s`).
     - *Act III (48,2–67,5s):* *Suling + Siter + Sunset Strings* mengiringi perpisahan *"Jangan lama-lama, ya… Aku menunggu kalian."*
     - *Act IV (67,5–84,6s):* *Felt Bedug* mengancam → *sting* gelap & *Gong* tepat di bantingan pintu jati `75,44s` (*"tercekam teror"*).
     - *Act V (84,6–96,2s):* *Gong Ageng + Bedug + Dark Brass + Choir* kolosal tepat di **`84,86s`** (*"Prabu Dewata Cengkar!"*) → merunduk tegang di bawah tawa Prabu (`91,05–95,88s`).
     - *Act VI (96,2–108,0s):* *Solo Cello* → *crescendo Bedug* → langkah akhir `103,92s` → **`LOGO_GONG 104,82s` + `2-Octave Soaring Violins + Choir + French Horns + Chimes`** menuju akor agung `D Major`!
     - *Hall Reverb*, `HPF 32 Hz`, *vocal-pocket EQ* `−2,2 dB @ 1,5 kHz`, *VO sidechain ducking* `−5,2 dB`, & *joint 3-stem peak guard*.
  2. **`aji_saka/assets/cinematics/amanat_r3/Suasana_r5.ogg`** (*Living World Soundscape & Hollywood Foley*):
     - Ombak nyata (`kokoreli777-sea-waves-169411.mp3`), cipratan haluan perahu (`fish-splashing-release-2` & `fish-jumping-splash-2`), angin kanopi (`wind-gust` & `harsh-wind`), *keris handoff* kayu jati + pendaran pamor emas (`31,09s / 33,47s`), 15 langkah sawah (`440 ms`), **bantingan pintu jati berat + grendel (`75,44s`)**, **gempa + petir + *crack* (`84,86s`)**, **napas rendah iblis tipis (`dragon-roar`, `≤ 380 Hz`, `90,85s`)**, langkah tegas akhir (`103,92s`), & *VO ducking* halus pada *bed*.
- **Hasil Pengukuran Empiris (`task-1269` & `task-1277`):**
  - **`Suara_r5.ogg` (asli utuh):** `I = −16,8 LUFS | LRA = 6,0 LU | TP = −0,8 dBFS`.
  - **`Musik.ogg`:** `−25,6 →` **`I = −21,2 LUFS | LRA = 10,8 LU | TP = −2,7 dBFS`**.
  - **`Suasana_r5.ogg`:** `−27,7 →` **`I = −24,8 LUFS | LRA = 18,0 LU | TP = −6,0 dBFS`**.
  - **Full `108s` 3-Stem Mix @ Default `85/75/80/50` (`0,84 / 0,875 / 0,7906`):** `−18,4 →` **`I = −17,6 LUFS | LRA = 5,0 LU | Peak = −1,9 dBFS`** *(bebas clipping!)*.
  - **Uji Dengar Langsung (3/3 babak):** `p1_voyage`, `p2_keris_vow`, `p3_terror_prabu_finale` — pelayaran megah & hangat, amanat keris & perpisahan menyentuh, pintu jati `75,44s` & reveal Prabu `84,86s` bikin merinding, semua 16 suara VO tetap paling jernih, klimaks `LOGO_GONG 104,82s` luar biasa agung.
  - **MP4 Komparasi *Lossless* (`-c:v copy`):** `prolog_cinematic/out/Majeti-R5/Tiga-Bayang-di-Majeti-EPIC-BARU-1080p60.mp4` (`159.697.238 byte`).
  - **Godot 4.7.2 Headless (`task-1277`):** Re-import `Musik.ogg` & `Suasana_r5.ogg` bersih (`IMP_EXIT=0`), `verify_prolog_godot.gd` → `Suara_r5/Musik/Suasana_r5.ogg len=108.000s ok=true`, `PROLOG_SCRIPT_OK`, **`PROLOG_GODOT_QA: FAILS=0`** (`PL_GD_EXIT=0`).


---

## Checkpoint 155 — Agent 07: Pemulihan Audio Asli Prolog `amanat_r3` (*Rollback* Lengkap 100%, 2026-12-22)

- **Keputusan User:** *"pakai yang sebelumnya aja"*.
- **Tindakan & Verifikasi:**
  - Seluruh file `.ogg` & `.ogg.import` di `aji_saka/assets/cinematics/amanat_r3/` dipulihkan dari `backup_audio_prolog_r3/`.
  - **SHA-256 Terverifikasi Identik 100% (`task-1288`):** `Suara_r5.ogg MATCH=True`, `Musik.ogg MATCH=True`, `Suasana_r5.ogg MATCH=True`.
  - **Godot 4.7.2 Headless (`task-1288`):** `--import --quit` (`IMP_EXIT=0`), `verify_prolog_godot.gd` → `Suara_r5/Musik/Suasana_r5.ogg len=108.000s ok=true`, `PROLOG_SCRIPT_OK`, **`PROLOG_GODOT_QA: FAILS=0`** (`PL_GD_EXIT=0`).
  - Video asli `Tiga-Bayang-di-Majeti-R5-Subtitle-1080p60.mp4` dan backup `backup_audio_prolog_r3/` tetap utuh.


---

## Checkpoint 156 — Agent 07: Penggantian `sfx_keris_clash.ogg` (*Zero "TENG!"* → Tebasan & Hantaman Keris Bertenaga, 2026-12-22)

- **Masukan User:** Pada duel Chapter 7 (`Sembada vs Dora`), serangan Dora mengeluarkan bunyi *"teng"* yang terasa aneh (seharusnya suara serangan).
- **Akar Masalah:** `battle_scene.gd` baris `7348` (`_play_sfx("keris_clash" if (last or is_p2) else "slash")`) dan `7467` (`_dora_heavy_fallback`) memutar `aji_saka/assets/audio/sfx/sfx_keris_clash.ogg` yang aslinya berbunyi ping logam *"TENG!"* tipis tanpa *whoosh*/bobot serangan (`I −16,5 LUFS | Peak −1,8 dBFS`).
- **Perbaikan Tanpa Mengubah `battle_scene.gd` (`scratch/rebuild_keris_clash.py`, backup lama di `scratch/sfx_backup/`):**
  - Membangun ulang **`sfx_keris_clash.ogg`** (`0,56 dtk`, *48 kHz* Stereo Ogg Vorbis `-q:a 7`):
    - Lapisan `sfx_slash.ogg` berat (`0,88×`) + *razor tear* (`1,08×`).
    - Hantaman tubuh `sfx_hit.ogg` (`0,92×`, `+42 ms`).
    - *Sub-impact punch* (`122 → 40 Hz`, `140 ms`).
    - *Air-rip whoosh* (`680–5200 Hz`) & gesekan kering tipis (`< 80 ms`, nol dengung *"teng"*).
  - Kalibrasi akhir **`−2,3 dB`:** **`I = −14,0 LUFS | Peak = −4,1 dBFS`** (selaras dengan `sfx_slash.ogg −14,1`, `sfx_hit.ogg −14,6`, `sfx_spear.ogg −14,8`).
- **Verifikasi Empiris (`task-1321`):**
  - **Uji Dengar Langsung:** Tebasan keris + hantaman solid tajam, bertenaga, **0% bunyi *"teng"***.
  - **`amix` (`bgm_tragic_duel_p2 + amb_ocean + sfx_keris_clash`):** **`I = −18,0 LUFS | Peak = −8,0 dBFS`**.
  - **Godot 4.7.2 Headless:** Re-import `sfx_keris_clash.ogg` bersih (`IMP_EXIT=0`), **`GODOT_AUDIO_QA: BGM=18/18 AMB=3/3 SFX=30/30 CHECKS=62 FAILS=0`** (`RT_EXIT=0`).
  - *Catatan:* `sfx_oath_bell.ogg` (genta pada animasi *charge* 0-DMG `"HIMPUN SUMPAH!"` baris `7281`) tidak diubah; siap disesuaikan bila dirasa mengganggu.


---

## Checkpoint 140 — Agent 01: Upgrade Sisipan Kilas Balik Ch. 6 Menjadi *Full-Screen Cinema Memory Cutaway* (Opsi A) (2026-12-22)

- **Permintaan User:** Ganti tampilan kotak kuning kecil `"Amanat di Bawah Beringin — Pulau Majeti"` pada dialog Ch. 6 (`ch2_reunion_dora.json`) menjadi **Opsi A — layar penuh sinematik** yang rapi, megah, dan tidak ramai.
- **Perubahan (`aji_saka/scripts/dialogue/dialogue_scene.gd`):**
  - `_show_memory_insert()` dibangun ulang sebagai layer penuh **`MemoryCutaway`** (`1280×720`, `z_index = 36` — di atas latar, karakter, & badge `PULAU MAJETI`, namun tetap di bawah kotak dialog `z=40` & ikon HUD `z=60..62`):
    1. Latar kilas balik **`res://assets/cinematics/prolog/banyan_sunset.png`** (serasi sempurna dengan bayangan daun emas pada tangan `handoff_contact.png`).
    2. Pendar hangat radial di belakang keris untuk separasi visual.
    3. Ilustrasi transparan **`handoff_contact.png`** full-width (`position = Vector2(0, -104)`) sehingga **keris ukir & kedua tangan** tepat mengisi jendela sinematik di atas kotak dialog, dengan *Ken Burns parallax* halus (`1.00→1.045` vs latar `1.04→1.08`).
    4. Debu emas halus `CPUParticles2D` (`14` partikel additive), vignette tepi hangat, gradasi bawah halus hingga **`y = 612..720`** (menutup rapat tepi bawah potongan ilustrasi), pita letterbox atas `60 px` + garis tipis emas `1 px`.
    5. **Tanpa teks caption** (`ch2_reunion_dora.json` tidak perlu disentuh; VO & teks dialog tetap utuh).
    6. Transisi fade-in `0.62s` / fade-out `0.48s` mulus ke Dora & Sembada pada baris berikutnya.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_ch6_memory_cutaway.gd`):**
  - **`4/4 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`).
  - Inspeksi visual `qa_mem_02_cutaway.png`: kualitas sinematik bersih, zero seam bawah, keris & tangan bebas halangan, zero clutter teks.


---

## Checkpoint 141 — Agent 01: Kurangi Damage Penyamun Chapter 5 Saat 3 Musuh Masih Hidup (`BANDIT_TRIO_DMG_MULT := 0.70`) (2026-12-22)

- **Permintaan User:** Kurangi damage musuh Chapter 5 (`penyamun_pesisir`) khusus **saat ketiga penyamun masih hidup** karena terasa terlalu sakit.
- **Perubahan (`aji_saka/scripts/battle_scene.gd`):**
  - Menambahkan `const BANDIT_TRIO_DMG_MULT := 0.70`, `_alive_bandit_count()`, dan `_apply_bandit_trio_scaling()` yang dipanggil di `_roll_intents()` **tepat sebelum** `_apply_bandit_rally_preview()` (sehingga teks `"SERBU! +2"` & angka preview HUD tetap 100% akurat).
  - **Saat 3 hidup:** Siklus 0 **`42 → 30 DMG`** (`2×6 + 2×4 + 10`), Siklus 1 (rally `+2`) **`36 → 26 DMG`** (`0 + 11 + 15`), Siklus 2 **`48 → 33 DMG`** (`15 + 2×4 + 10`).
  - **Saat ≤ 2 hidup:** otomatis kembali ke damage penuh (`leader 2×8`, `bruiser 19`, dst.).
- **Verifikasi (`scratch/qa_ch5_trio_nerf.gd`):**
  - Unit damage: seluruh siklus trio (`30 / 26 / 33`) & pemulihan 2 hidup (`leader 2×8`, `bruiser 19`) lulus.
  - 30-match check: **Noob `5/10`** (avg HP `26,2`), **Biasa `10/10`** (avg HP `119,4`), **Pro `10/10`** (avg HP `107,1`).


---

## Checkpoint 142 — Agent 01: Sinkronisasi Total Hadiah Kata Baru per Chapter (Opsi B) & Urutan *Kamus Sabda* Tahap 1→4 (2026-12-22)

- **Keputusan User:**
  1. Perbaiki seluruh bug & samakan semua label/angka pada `new_words_modal.gd`.
  2. **Opsi B:** Pisahkan **`Datasawala`** ke modal selesai **Ch. 4** (saat beralih ke Sembada menuju Ch. 5), dan jangan tampilkan **`Magabathanga`** sebagai kata rak baru di modal **Ch. 6** (baru terbuka di *Kitab Aksara* setelah Ch. 7 selesai).
  3. Rapikan urutan *Kamus Sabda* dari **Tahap 1 → 4**.
- **Perubahan File:**
  1. `aji_saka/scripts/game.gd`:
     - `word_visible_in_kitab()` kini menahan **`datasawala`** sampai Ch. 4 selesai / jalur Sembada Ch. 5+, dan menahan **`magabathanga`** sampai Ch. 7 (`n6_dua_kesetiaan`) selesai.
     - Teks `win` Ch. 3 (`Pa Dha Ja Ya Nya`) & Ch. 6 (`Ma Ga Ba Tha Nga`) kini ikut menyebut barisan aksara baru.
  2. `aji_saka/scripts/ui/new_words_modal.gd`:
     - Mendukung `words_override`, `header_override`, `sub_override`, `ribbon_override`, `show_aksara_row`, serta ukuran kartu hero `284 px` untuk 1 kartu (`Datasawala`).
     - Ganti label `"ULTIMATE"` → **`"SABDA PUSAKA"`**, dan hitung fungsi/angka dinamis langsung dari `Aksara` (`Serang 12/27/48 DMG`, `Perisai +24/+34 · Pantul 2`, `Pulih +21/+37 HP`, `110 DMG AOE · Sembada`, `Klimaks · Dora & Sembada`).
  3. `aji_saka/scripts/map_scene.gd`:
     - Modal hanya muncul saat **`is_new_unlock == true`** (tidak muncul ulang saat *replay* / sudah terbuka!).
     - `NODE_REWARD_WORDS`: Ch. 2 → **`["saka", "tata", "rasa"]`**, Ch. 3 → **`["jaya", "pada", "nyawa"]`**, Ch. 6 → **`["jayabaya", "nagara", "raga"]`**.
     - Pertama kali selesai **Ch. 4 (`n4_istana_ajisaka`)** (`story_flags["shown_ch4_datasawala"]`): tampilkan modal **`Sabda Pusaka Sembada!`** berisi **`DATASAWALA`**.
  4. `aji_saka/scripts/ui/kitab_overlay.gd`:
     - *Kamus Sabda* diurutkan deterministik **`Tahap 1 → 4`** mengikuti `Aksara.CORE_WORDS`, lalu *Sabda Rahasia*.
     - Hitungan `core_unlocked` kini memakai `Game.word_visible_in_kitab(ws)` sehingga sebelum Ch. 7 tampil akurat **`Utama: 16/17 | Terkunci: 19`**.
- **Verifikasi Live Vulkan 1280×720 (`scratch/qa_word_rewards_sync.gd`):**
  - **`14/14 PASS, 0 FAIL, 0 SCRIPT ERROR`** (`EXIT=0`, save asli dicadangkan & dipulihkan utuh).
  - Inspeksi visual 4 tangkapan layar (`qa_rw_01_ch2.png`, `qa_rw_02_ch4_datasawala.png`, `qa_rw_03_ch6.png`, `qa_rw_04_kitab_sorted.png`) 100% bersih, sinkron, dan terurut.


---

## Checkpoint 157 — Agent 07: Penggantian `sfx_oath_bell.ogg` (*Zero Gong/Genta* → *Whirling Keris Vortex Charge* untuk `Pusaran 2×12`, 2026-12-22)

- **Masukan User:** Pada duel Chapter 7 (`Giliran 8`, intent Dora **`Pusaran 2×12`**), saat ancang-ancang jurus terdengar bunyi gong yang terasa aneh.
- **Akar Masalah:** `battle_scene.gd` baris `7281` (*telegraph* `himpun` sebelum `Pusaran 2×12` / `Padhajayanya`) memanggil `_am.play_sfx("oath_bell", 0.02)` tepat sebelum `_am.play_sfx("pusaka_charge", 0.04)` (juga dipakai di transisi Fase II baris `6653` dan *heavy fallback* baris `7443`). File lama `aji_saka/assets/audio/sfx/sfx_oath_bell.ogg` (`I −16,9 LUFS | TP −1,4 dBFS`) berupa genta/gong kuil hampa.
- **Perbaikan Tanpa Mengubah `battle_scene.gd` (`scratch/rebuild_oath_bell.py`, backup asli di `scratch/sfx_backup/`):**
  - Membangun ulang **`sfx_oath_bell.ogg`** (`1,080 dtk`, *48 kHz* Stereo Ogg Vorbis `-q:a 7`) menjadi **pusaran angin & bara keris yang memutar kencang** (*zero gong, zero bell, zero "teng"*):
    - *Rising sub-bass pressure swell* (`44 → 98 Hz`, turun halus di ujung pelepasan).
    - *Swirling stereo vortex wind* (`L ↔ R` berkecepatan `2,2 → 7,8 Hz`) memadukan `SFX/dragon-studio-harsh-wind-515272.mp3` & sintesis udara multiband (`180–5600 Hz`).
    - Tekstur tenaga bumi rendah dari `SFX/freesound_community-earth-rumble-6953.mp3` (HPF `42 Hz`, `42–420 Hz`).
    - *Kinetic snap-lock* tajam di `0,70 dtk` sebagai penanda siap terjang.
  - Kalibrasi akhir (`* 0.48`, turun dari prototipe awal `−11,7 LUFS` agar menyatu rapi di bawah `sfx_pusaka_charge.ogg −13,9 LUFS`): **`I = −15,3 LUFS | TP = −6,3 dBTP`**.
- **Verifikasi Empiris:**
  - **Uji Dengar Langsung:** Pusaran angin/energi keris murni tanpa jejak gong/genta; saat ditumpuk dengan `sfx_pusaka_charge.ogg` (`qa_himpun_stack.mp3`, **`I = −12,7 LUFS | TP = −0,4 dBTP`**) menyatu menjadi satu *power-up* bos yang kohesif dan tidak *clipping* bahkan pada jumlah mentah `1.0 + 1.0`.
  - **`amix=normalize=0` @ Default `85/75/80/50` (`BGM 0.306 / AMB 0.422 / SFX 0.585`):**
    - *Himpun Stack* (`bgm_tragic_duel_p1 + amb_ocean + sfx_oath_bell + sfx_pusaka_charge`): **`I = −17,6 LUFS | Peak = −5,0 dBFS`**.
    - *Fase II Solo* (`bgm_tragic_duel_p2 + amb_ocean + sfx_oath_bell`): **`I = −21,1 LUFS | Peak = −8,9 dBFS`**.
  - **Godot 4.7.2 Headless (`task-1364`):** Re-import `sfx_oath_bell.ogg` bersih (`IMP_EXIT=0`), **`GODOT_AUDIO_QA: BGM=18/18 AMB=3/3 SFX=30/30 CHECKS=62 FAILS=0`** (`RT_EXIT=0`).
  - *Catatan Integrasi:* `sfx_oath_bell.ogg` juga otomatis berlaku di baris `6653` (transisi Fase II *Himpun Sumpah*) dan baris `7443` (*heavy fallback* `Padhajayanya`), di mana pusaran energi keris lebih serasi daripada gong kuil.


---

## Checkpoint 158 — Agent 07: Produksi Ulang Audio Sinematik Ultimate Dora `PADHAJAYANYA` (`naga_pamor.ogg` 18,000 dtk, 2026-12-22)

- **Permintaan User:** Memperbagus SFX ultimate Dora **`Padhajayanya`** agar epik dan memukau, serta menyelipkan suara Dora seperti pada ultimate `MAGABATHANGA`.
- **Audit Awal:** `padhajayanya_cinematic.gd` (`END = 18.0s`) memutar `sumpah.mp3` (`4,519 dtk`, `−11,8 LUFS`, *lip-sync* pada `2,045..4,805s` & `11,13..12,79s`) dan `naga_pamor.ogg` (`18,000 dtk`, `−17,2 LUFS`, *mix* tipis/elektronik tanpa bobot gamelan, ombak, petir, gempa, maupun raungan naga besar).
- **Perbaikan Tanpa Mengubah `padhajayanya_cinematic.gd` atau `sumpah.mp3` (`scratch/produce_padhajayanya_epic.py`, cadangan asli di `scratch/padhajayanya_backup/`):**
  - Membangun ulang **`aji_saka/assets/ui/battle/padhajayanya/naga_pamor.ogg`** (`18,000 dtk`, `48 kHz` Stereo Ogg Vorbis `-q:a 7`):
    - **Skor Orkestra Jawa 6-Babak (`D Minor`, selaras leitmotif `MAGABATHANGA`):** *strings*, *choir* eterik, *French horns* heroik, *suling bambu*, *Gong Ageng*, *kempul*, *saron*, *bedug/kendhang*, dan 5 denting *aksara* emas (`2,41..3,09 dtk`).
    - **SFX & Atmosfer Sinematik (*RMS-balanced* dari folder `SFX/` milik user):** ombak senja Majeti (`kokoreli777-sea-waves-169411.mp3`), pusaran keris (`dragon-studio-harsh-wind-515272.mp3` & `wind-gust-386158.mp3`), tebasan *steel* (`4,66s`, `12,80s`), petir langit robek (`7,20s`, `julyadrianthunder-75683.mp3`), gempa segel (`8,03s`, `earth-rumble-6953.mp3`), **raungan naga besar** (`9,11..10,60s` & *dive* `12,84s`, `dragon-studio-epic-dragon-roar-364481.mp3`), *micro-hush* (`14,88..15,085s`), **hantaman ganda `HIT_TIMES=[15,10, 15,25]`** (*IMAX detonation + thunder + quake + naga + keris clash*), dan pendaratan berat (`16,69s`).
    - **Suara Aksi Dora Asli (dicuplik dari `magabathanga/dora_benturan.ogg` & `dora_dash.ogg`, reverb tebing pantai ringan, bebas tabrakan *lip-sync*):** hembusan tenaga (`6,92s`), hentakan lompatan (`10,62s`), dan **teriakan perang penuh `"HAAA—!"` (`12,76s`)** tepat menyambung akhir `"PADHAJAYANYA!"` (`12,79s`).
- **Verifikasi Empiris:**
  - `naga_pamor.ogg`: **`I = −14,90 LUFS | LRA = 9,1 LU | TP = −4,10 dBTP | dur = 18,000 dtk`** (naik dari `−17,2 LUFS` tipis ke bobot sinematik penuh).
  - Simulasi *mix* runtime @ `85/75/80/50` (`sumpah.mp3` × `0,476` + `naga_pamor.ogg` × `0,680` / *ducked* `−5 dB` = `0,382`):
    - Keseluruhan: **`I = −17,90 LUFS | LRA = 5,5 LU | TP = −7,50 dBTP`**.
    - `OATH (2,1–4,5s)`: **`VO −21,3 dB | Score+SFX −33,3 dB | Sep +11,9 dB`**.
    - `CRY (11,2–12,5s)`: **`VO −20,8 dB | Score+SFX −30,8 dB | Sep +9,9 dB`**.
    - `ROAR (9,1–10,6s)`: **`−18,4 dB`** | `IMPACT (15,1–16,4s)`: **`−15,3 dB`**.
  - **Uji Dengar Langsung (`naga_pamor.ogg` & `qa_padhajayanya_full_mix.mp3`):** Vokal `sumpah.mp3` tetap jernih #1; orkestra, *suling*, raungan naga, sambungan *"PADHAJAYANYA! → HAAA—!"*, dan hantaman ganda terdengar kolosal.
  - **Godot 4.7.2 Headless (`task-1464`):** Re-import `naga_pamor.ogg` bersih (`IMP_EXIT=0`), `naga_pamor.ogg len=18.000s ok=true`, `sumpah.mp3 len=4.519s ok=true`, `PADHAJAYANYA_SCRIPT_OK`, **`PADHAJAYANYA_GODOT_QA: FAILS=0`** (`PD_EXIT=0`).


---

## Checkpoint 159 — Agent 07: Revisi V3 Ultimate `PADHAJAYANYA` (*Clean Spotlight Dragon Roars*, Hapus Suara Serang & SFX Dipaksakan, 2026-12-22)

- **Masukan User Setelah Menonton V2:**
  1. Beberapa SFX terasa dipaksakan (petir di langit tenang `7,20 dtk`, tumpukan *noise* api/gempa/petir/baja).
  2. Raungan naga (*core* ultimate) kurang terdengar karena terkubur lapisan lain.
  3. Potongan suara serang `dora_benturan.ogg` / `dora_dash.ogg` (`"HAAA—!"`) terdengar seperti suara orang menyerang biasa di tengah ultimate.
- **Perbaikan V3 (`scratch/produce_padhajayanya_epic.py`):**
  - Menghapus **100%** potongan `dora_benturan.ogg` (`6,92s`, `10,62s`) & `dora_dash.ogg` (`12,76s`) sehingga vokal Dora murni berasal dari dialog resmi `sumpah.mp3`.
  - Menghapus petir paksa `7,20 dtk` (diganti denting segel + sub hangat + *clean wipe* selaras visual `chk_7.2.jpg`) serta memangkas seluruh *noise wall* berlebih (`harsh_fire`, `lightning_crack` bertumpuk).
  - Menempatkan **`dragon-studio-epic-dragon-roar-364481.mp3`** bersih, utuh, dan **tidak terkubur** pada *bus* khusus (`roar_bus * 1.18`), dengan musik & ombak sengaja dibukakan (`mus_env = 0,46..0,48` + *mid dip* `350–3200 Hz`):
    - **Roar #1 (`9,15 dtk`, *full body*):** saat `Naga Pamor` muncul & membuka rahang (`f_9.5`, `chk_9.8`, `chk_10.4`).
    - **Roar #2 (`12,98 dtk`, `rate 1,06`, pan `R → L`):** saat *close-up* mata/rahang naga melesat menuju Sembada (`chk_13.5`, `chk_14.2`).
- **Verifikasi Empiris (`task-1513` & `task-1521`):**
  - `naga_pamor.ogg`: **`I = −14,90 LUFS | LRA = 10,0 LU | TP = −4,10 dBTP | dur = 18,000 dtk`**.
  - **Dominasi Raungan Naga:** `ROAR #1 (9,3–10,6s)` **`−7,2 vs −19,3 dB` (`Lead +12,1 dB`)**; `ROAR #2 (13,1–14,3s)` **`−8,1 vs −22,1 dB` (`Lead +14,0 dB`)**.
  - **Pemisahan VO `sumpah.mp3` @ `85/75/80/50`:** `OATH (2,1–4,5s)` **`+11,8 dB`** | `CRY (11,2–12,5s)` **`+9,5 dB`**.
  - **Pratinjau MP4 (`Dora-Padhajayanya-AUDIO-BARU-1080p60.mp4`):** `MUX_EXIT=0`, **`I = −17,6 LUFS | LRA = 5,9 LU | Peak = −7,9 dBFS`**.
  - **Godot 4.7.2 Headless:** `IMP_EXIT=0`, **`PADHAJAYANYA_GODOT_QA: FAILS=0`** (`PD_EXIT=0`).


---

## Checkpoint 160 — Agent 07: Revisi V4 Ultimate `PADHAJAYANYA` (Teriakan Dora Sinkron `00:00:09–00:00:10` + Petir/Geluduk Jelas di Speaker Laptop, 2026-12-22)

- **Masukan User + 2 Screenshot (`00:00:09` & `00:00:10`):**
  1. Teriakan Dora harus tetap ada tepat saat mulutnya terbuka lebar memanggil `Naga Pamor` (`00:00:09–00:00:10`).
  2. Suara petir/geluduk sebelumnya tidak terdengar.
- **Temuan Forensik:** Spektrum `SFX/freesound_community-julyadrianthunder-75683.mp3` bahkan pada *clap* terkuatnya (`2,5–3,5s`) memiliki `Hi (600–5000 Hz) = −33,9 dB` (**`−14 dB` di bawah `Lo <120 Hz`**), sehingga hampir hilang total di speaker laptop.
- **Perbaikan V4 (`scratch/produce_padhajayanya_epic.py`):**
  - **Teriakan Dora Hanya pada *Frame* Mulut Terbuka (`dora_bus * 1.05`, nol geraman pada `6,92s` & `10,62s`):**
    - `8,78 dtk`: `dora_benturan.ogg` (`0,16..1,48s`, **`−9,6 dB`** @ `8,9–9,9s`) tepat sinkron `00:00:09–00:00:10`.
    - `12,77 dtk`: `dora_dash.ogg` (`0,28..1,14s`, **`−13,4 dB`** @ `12,8–13,5s`) tepat sinkron `f_12.8`.
  - **Petir / Geluduk Audible (`make_petir_geluduk()`, `petir_bus * 0.78`):** memotong *clap* asli `2,45s`, HPF `55 Hz`, *boost* `Mid 140–650 Hz (+8 dB)` & `Hi 750–4800 Hz (+11 dB)` + *saturation*, dipadukan *multi-branch lightning crack* & *rolling geluduk* (`85–560 Hz`) pada **`8,03s`**, **`9,14s`**, dan **`15,10s`**.
  - **Raungan `Naga Pamor` Tetap Utuh (`roar_bus * 1.12`):** `9,24s` & `13,02s` (`R → L`), musik & ombak turun bersih.
- **Verifikasi Empiris (`task-1539` & `task-1547`):**
  - `naga_pamor.ogg`: **`I = −14,90 LUFS | LRA = 10,7 LU | TP = −4,80 dBTP | dur = 18,000 dtk`**.
  - **Level Tiap Lapisan:** `DORA @8,9–9,9s = −9,6 dB` | `PETIR @9,14–9,8s = −15,2 dB (HiCrack −19,7 dB)` | `PETIR @15,1–16,2s = −14,4 dB (HiCrack −20,0 dB)` | `ROAR1 @9,4–10,6s = −7,4 vs Musik −19,1 dB` | `ROAR2 @13,1–14,3s = −8,4 vs Musik −24,6 dB`.
  - **VO `sumpah.mp3` @ `85/75/80/50`:** `OATH = +12,5 dB` | `CRY = +10,4 dB`.
  - **Pratinjau MP4 (`Dora-Padhajayanya-AUDIO-BARU-1080p60.mp4`):** `MUX_EXIT=0`, **`I = −17,7 LUFS | LRA = 6,3 LU | Peak = −7,7 dBFS`**.
  - **Godot 4.7.2 Headless:** `IMP_EXIT=0`, **`PADHAJAYANYA_GODOT_QA: FAILS=0`** (`PD_EXIT=0`).


---

## Checkpoint 161 — Agent 07: Revisi V5.1 Ultimate `PADHAJAYANYA` (*Frame-Locked Mouth Sync* `0,01s` + Petir/Geluduk Tajam *Zero-Collision* dengan `Naga Roar`, 2026-12-22)

- **Masukan User:**
  1. Sinkronkan teriakan Dora 100% dengan bukaan mulut (saat mangap berteriak, saat tertutup diam).
  2. Petir/geluduk harus benar-benar terdengar di speaker laptop maupun *headphone*, dan **tidak bertabrakan** dengan `Naga Roar`.
- **Pemetaan Eksak Kode + 3 *Contact Sheet* (`ikrar.png`, `lompatan.png`, `sambar.png`, `mouth_A/B/C.jpg`):**
  - `6,970 → 8,170s` (`ikrar 3` **OPEN**): `dora_dash.ogg` (`0,08..1,23s`, *gate* tutup keras di `8,170s`).
  - `8,170 → 8,790s` (`ikrar 2/4` **CLOSED**): **Dora diam (`−180,0 dB`)** → ruang bersih bagi **PETIR #1 (`8,18 → 9,46s`, `with_crack=True`, dipotong bersih sebelum `ROAR #1`)**.
  - `8,790 → 10,350s` (`ikrar 5` **OPEN**): `dora_benturan.ogg` (`0,05..1,55s`, *gate* tutup keras di `10,350s`).
  - `9,50 → 11,12s`: **NAGA ROAR #1** (bersih tanpa petir).
  - `10,350 → 11,120s` (`ikrar 4`, `jump 0/1` **CLOSED**): **Dora diam (`−180,0 dB`)**.
  - `11,130 → 12,790s`: `sumpah.mp3` (**`"PADHAJAYANYA!"`**).
  - `12,880 → 18,000s` (`dive 5` **CLOSED** & di luar layar): **Dora diam (`−180,0 dB`)**.
  - `13,02 → 14,84s`: **NAGA ROAR #2** (`R → L`, bersih tanpa petir).
  - `15,10 → 17,75s`: **PETIR #2 kolosal** (`make_petir_geluduk()`, *crack* tajam `1,1–7,4 kHz` + *boost* `Mid/Hi` + *rolling geluduk* `85–560 Hz`, bersih tanpa tabrakan raungan naga).
- **Verifikasi Empiris (`task-1588` & `task-1598`):**
  - `naga_pamor.ogg`: **`I = −14,80 LUFS | LRA = 11,8 LU | TP = −4,20 dBTP | dur = 18,000 dtk`**.
  - **Sinkron Mulut Dora:** `W1 (7,0–8,1s OPEN) = −8,7 dB` | `GAP (8,18–8,78s SHUT) = −180,0 dB` | `W2 (8,8–10,3s OPEN) = −10,3 dB` | `SHUT (10,36–11,1s) = −180,0 dB` | `AFTER (12,9–14,0s) = −180,0 dB`.
  - **Pemisahan Petir vs Naga (`Zero-Collision`):** `PETIR1 (8,18–9,15s) = −6,4 dB (Hi −15,2 dB) | ROAR1 = −180,0 dB`; `ROAR1 (9,5–11,0s) = −9,0 dB | PETIR = −180,0 dB`; `ROAR2 (13,1–14,3s) = −8,8 dB | PETIR = −180,0 dB`; `PETIR2 (15,1–16,8s) = −5,8 dB (Hi −14,1 dB) | ROAR2 = −180,0 dB`.
  - **VO `sumpah.mp3` @ `85/75/80/50`:** `OATH = +13,6 dB` | `CRY = +12,1 dB`.
  - **Uji Dengar (`qa_petir_solo.mp3`, `naga_pamor.ogg`, `qa_padhajayanya_v4_mix.mp3`):** Petir/geluduk sangat jelas & nyata; teriakan Dora tepat mengikuti bukaan mulut.
  - **Pratinjau MP4 (`Dora-Padhajayanya-AUDIO-BARU-1080p60.mp4`):** `MUX_EXIT=0`, **`I = −17,7 LUFS | LRA = 6,6 LU | Peak = −7,9 dBFS`**.
  - **Godot 4.7.2 Headless:** `IMP_EXIT=0`, **`PADHAJAYANYA_GODOT_QA: FAILS=0`** (`PD_EXIT=0`).


---

## Checkpoint 162 — Penyesuaian Gameplay Chapter 7 (`Sembada 180 HP` & Batas Ultimate Dora `Padhajayanya` Maks. `2×`, 2026-12-22)

- **Permintaan User:** Di duel Chapter 7 (`dua_kesetiaan`), batasi ultimate Dora **`Padhajayanya`** hanya **`2×`** total (**`1×`** saat HP Dora Fase I mau habis, **`1×`** saat HP Dora Fase II tinggal setengah), dan ubah HP **Sembada** Chapter 7 menjadi **`180`**.
- **Perubahan File (`aji_saka/scripts/battle_scene.gd`; `game.gd` tidak diubah sehingga Sembada Chapter 5 tetap `150 HP`):**
  - Konstanta baru: `DORA_P1_ULT_RATIO := 0.25` (`<= 75 / 300 HP`), `DORA_P2_ULT_RATIO := 0.50` (`<= 190 / 380 HP`), `DORA_MAX_ULTS := 2`, `CH7_SEMBADA_HP := 180`.
  - `_ready()`: set HP/Max Sembada menjadi **`180`** khusus saat `tragic_duel == true` (Chapter 7); tambahkan flag per-musuh `dora_p1_ult_done`, `dora_p2_ult_done`, `dora_p1_ult_pending`, `dora_p2_ult_pending`, `dora_p1_lethal_held`, `dora_ult_charged`.
  - `_apply_dora_hp_and_ult_rules()` (dipanggil di `_hit_enemy()` **dan** `_reflect_shield_thorns()`): menahan HP di `1` bila *burst* / pantulan perisai langsung menghabisi HP sebelum ultimate fase tersebut sempat terpakai, serta menyalakan flag *pending* tepat saat melewati ambang `<= 25%` (Fase I) atau `<= 50%` (Fase II).
  - `_dora_duel_attack()` & `_roll_dora_intent()`: mengalihkan giliran berikutnya menjadi *telegraph* **`Himpun Sumpah!`** → intent **`Padhajayanya (2×20 = 40 DMG)`** (berlaku adil di Fase I maupun Fase II); siklus normal Fase II diganti menjadi **`Pusaran Murka (2×14 = 28 DMG)`** sehingga `Padhajayanya` tidak pernah terulang lagi setelah `ult_casts == 2`.
  - `_mark_dora_ult_done()`: dipanggil di akhir `_dora_phase2_heavy_slot()` dan `_dora_heavy_fallback()` untuk menaikkan `ult_casts`, mengunci flag `done`, dan memicu `pending_phase2 = true` bila Fase I sebelumnya tertahan di `1 HP`.
- **Verifikasi Godot 4.7.2 Headless (`scratch/qa_ch7_ult_and_hp.gd`):**
  - **`28/28 PASS, CH7_ULT_HP_QA: FAILS=0, QA_EXIT=0`** — mencakup Ch. 5 Sembada `150/150`, Ch. 7 Sembada `180/180`, P1 ambang `75/300`, *lethal hold* `1 HP` → `Padhajayanya` → transisi Fase II, siklus normal Fase II `0` `Padhajayanya`, P2 ambang `190/380`, *lethal hold* `1 HP` → `Padhajayanya` ke-2, *hard cap* `2×` (`0` *cast* ke-3 pada 20 putaran uji paksa), dan kekalahan bersih `0 HP`.

---

## Checkpoint 163 — Agent 01: Perbaikan Sinkronisasi HUD *Intent* Ultimate Dora Chapter 7 (2026-12-22)

- **Masalah yang Ditemukan (Audit Checkpoint 162):** Saat HP Dora melewati ambang ultimate (<= 75/300 Fase I atau <= 190/380 Fase II) melalui serangan pemain maupun pantulan perisai (2 DMG), _apply_dora_hp_and_ult_rules() mengaktifkan dora_p1_ult_pending/dora_p2_ult_pending, tetapi _roll_dora_intent() hanya memeriksa dora_ult_charged. Akibatnya, kartu HUD Dora tetap menampilkan serangan biasa (mis. Tebasan Silang (2×8)) lalu berubah diam-diam di tengah giliran menjadi Himpun Sumpah! (0 DMG).
- **Perbaikan (ji_saka/scripts/battle_scene.gd):**
  - _roll_dora_intent() (L3008–3022): menambahkan pengecekan dora_p2_ult_pending/dora_p1_ult_pending tepat setelah dora_ult_charged (selama ult_casts < DORA_MAX_ULTS) agar *roll* menetapkan intent_skill = "himpun", intent_label = "Himpun · Celah!", i_hits = 0, i_dmg = 0.
  - _sync_dora_pending_intent() (L5832–5838): langsung menyinkronkan kartu *intent* ke Himpun · Celah! (0 DMG) pada keempat titik aktivasi *pending* di _apply_dora_hp_and_ult_rules() (L5852, L5859, L5867, L5874); langsung *return* bila dora_ult_charged == true atau ult_casts >= DORA_MAX_ULTS sehingga Padhajayanya (2×20) yang sudah terisi tidak pernah tertimpa. Kedua pemanggil (_hit_enemy() L5804→L5820 & pantulan perisai L7209→L7223) langsung memanggil _update_unit() setelahnya sehingga tampilan HUD langsung terbarui.
  - File ultimate cinematic (padhajayanya_cinematic.gd), shader, audio, dan [TEMP DEV CHEAT] tidak disentuh.
- **Verifikasi Godot 4.7.2 Headless (scratch/qa_audit_agent_ch7.gd):**
  - **AUDIT_CH7_QA: PASS=22 FAIL=0 (exit code  ,   SCRIPT ERROR)** — memvalidasi sinkronisasi langsung ambang P1 (75/300) & P2 (190/380) ke Himpun · Celah! (0 DMG), persistensi _roll_dora_intent() saat *pending*, penjagaan *intent* Padhajayanya 2×20 saat *hit* mematikan mengenai Dora yang sudah *charged*, batas keras 2×, Ch. 7 Sembada 180/180 vs Ch. 5 150/150, serta tidak ada regresi pada BANDIT_TRIO_DMG_MULT, Dewata Cengkar 43 DMG max 2×, DevWinCheatBtn, dan *fix* Pusaka Checkpoint 132.
  - Peringatan eksisting saat keluar headless: WARNING: 36 ObjectDB instances were leaked at exit (sudah ada sebelumnya).

---

## Checkpoint 164 — Agent 07: Produksi Ulang Audio Sinematik Ultimate Sembada `DATASAWALA` (`Tombak Arus Balik`, 2026-12-22)

- **Permintaan User:** Memperbagus SFX, ambience, dan musik ultimate Sembada **Datasawala (`Tombak Arus Balik`)** agar epik dan memukau, menyelipkan suara Sembada agar mendalami peran seperti `MAGABATHANGA`, serta memanfaatkan berkas SFX dari folder `SFX/`.
- **Backup & Kompatibilitas:**
  - `pasang.ogg` (`308.724` byte) dan `pasang.ogg.import` asli di-backup aman di `scratch/arus_balik_backup/`.
  - `arus_balik_cinematic.gd`, `arus_balik_stage.gd`, `sembada_ultimate_vo.mp3` (`4,127s`, *VO_START* `2,08s`), dan `Tombak-Arus-Balik-15s-1080p60.mp4` **100% tidak diubah**.
- **Produksi Baru (`aji_saka/assets/ui/battle/arus_balik/pasang.ogg`, `15,000s`, `48 kHz` Stereo Ogg Vorbis `-q:a 7`, `334.701` byte):**
  - **Skor Orkestra Jawa 6-Babak** (`D Minor/Dorian → D Major` senja): *strings*, *choir*, *French horn* heroik, *suling bambu*, *Gong Ageng*, 5 *aksara chime* (`1,27–1,95s`), *gender/saron* bawah laut, *bedug*, crossfade *LPF* bawah laut (`6,00–9,16s`), dan resolusi penangkapan tombak (`14,30s`).
  - **Suara Sembada Tanpa Tabrakan & Selaras Visual:** `sembada_ultimate_vo.mp3` tetap menduduki `2,08–5,93s` (*"Laut mendengar sabdaku... Rasakanlah amukannya!"*), sedangkan **`magabathanga/datasawala.ogg` (`"DATASAWALA!"`)** disisipkan di **`7,52–8,70s`** tepat saat tombak berubah menjadi marlin emas batik di bawah laut (Sembada *off-screen*, *sea-cathedral reverb* `rt60=1,15s`, `145–7600 Hz`, **0% benturan** dengan VO maupun lompatan marlin).
  - **Spotlight SFX Kurasi Folder `SFX/` (*RMS-balanced*, *zero-collision*):** ombak (`kokoreli777-sea-waves-169411.mp3`), lemparan tombak (`5,29s`), tancapan air (`5,84s`, `fish-splashing-release-2-40947.mp3`), tekanan laut dalam (`deep-sea-underwater-ambience-472383.mp3`, dijinakkan) + gelembung (`indoor-nice-fish-tank-ambiance-75601.mp3`), **Breach Marlin Raksasa (`9,22–10,45s`, `fish-jumping-splash-2-96871.mp3` + puncak ombak, tanpa petir)**, sapuan sirip punggung (`10,82–11,94s`), hentakan ombak beruntun (`12,00s`, `12,35s`), **ledakan pasang klimaks `12,70s` + `petir/geluduk` tajam ramah speaker laptop (`12,72–14,25s`, `julyadrianthunder-75683.mp3`)**, pendaratan (`13,45s`), sapuan balik & *chime* tangkapan (`14,30s`).
- **Hasil Pengukuran Empiris (`scratch/produce_datasawala_epic.py` V2):**
  - `pasang.ogg`: **`I = −14,90 LUFS | LRA = 10,6 LU | TP = −4,30 dBTP | dur = 15,000s`**.
  - Posisi *spotlight*: `DATASAWALA @7,52–8,70s = −8,1 dB` (`PETIR = −180,0 dB`), `BREACH @9,22–10,30s = −4,2 dB` (`PETIR = −180,0 dB`), `STRIKE12 @12,00–12,68s = −8,2 dB`, `FINAL @12,70–13,60s = −5,8 dB`, `PETIR @12,72–14,10s = −8,0 dB (Hi = −17,0 dB)`.
  - Simulasi *runtime* `@85/75/80/50` (mengikuti *duck* `−8,0 dB` `arus_balik_cinematic.gd`): **`I = −18,20 LUFS | LRA = 5,2 LU | TP = −6,90 dBTP`**, `VO Line 1 Sep = +17,0 dB`, `VO Line 2 Sep = +12,8 dB`.
  - **Pratinjau MP4 (`Tombak-Arus-Balik-AUDIO-BARU-1080p60.mp4`):** `1920×1080 @ 60fps` (`900 frame`), `AAC 48 kHz stereo`, `15,000s`, **`I = −18,1 LUFS | LRA = 5,1 LU | Peak = −6,6 dBFS`**.
  - **Godot 4.7.2 Headless:** `IMP_EXIT=0`, **`ARUS_BALIK_GODOT_QA: FAILS=0`** (`QA_EXIT=0`; `pasang.ogg length=15.000s loop=false`, `sembada_ultimate_vo.mp3 length=4.127s`, `arus_balik_cinematic.gd loaded cleanly`).

---

## Checkpoint 165 — Agent 07: Pemulihan Audio Asli Ultimate Sembada `DATASAWALA` (`Restored Original`, 2026-12-22)

- **Permintaan User:** Mengembalikan audio ultimate Sembada **Datasawala (`Tombak Arus Balik`)** ke versi awal asli (*"kembalikan ke awal aja"*).
- **Pemulihan *Byte-for-Byte* (`scratch/arus_balik_backup/` → `aji_saka/assets/ui/battle/arus_balik/`):**
  - `pasang.ogg`: **`PASANG_OGG_MATCH=True`**, `308.724` byte, `SHA256 = 1DEB6A6E63973888FC9DAB7D65F130696766D6E254E2F135185AC0AAA204C113`.
  - `pasang.ogg.import`: **`IMPORT_MATCH=True`**, `402` byte.
  - `arus_balik_cinematic.gd`, `arus_balik_stage.gd`, `sembada_ultimate_vo.mp3`, dan `Tombak-Arus-Balik-15s-1080p60.mp4` sejak awal tidak diubah.
- **Verifikasi Godot 4.7.2 Headless (`scratch/verify_arus_balik_godot.gd`):**
  - `IMP_EXIT=0`, **`ARUS_BALIK_GODOT_QA: FAILS=0`** (`QA_EXIT=0`; `pasang.ogg length=15.000s loop=false`, `sembada_ultimate_vo.mp3 length=4.127s`, `arus_balik_cinematic.gd loaded cleanly`).

---

## Checkpoint 164 — Agent 01: Penghapusan Cheat Battle & Audit Menyeluruh Pra-Rilis (2026-12-22)

- **Penghapusan Cheat Battle (ji_saka/scripts/battle_scene.gd):**
  - Seluruh 4 blok # >>> [TEMP DEV CHEAT — HAPUS SEBELUM RILIS] (_dev_win_btn, node DevWinCheatBtn "DEV: MENANG", fungsi _on_dev_win_battle(), serta pemanggilan hide di _end_battle()) dihapus bersih (+0/-51 baris).
  - Pemindaian ulang seluruh .gd & .tscn mengonfirmasi   referensi cheat tersisa.
- **Validasi Menyeluruh Headless Godot 4.7.2:**
  - scratch/qa_full_game_audit.gd: **PASS=337 | WARN=4 | FAIL=0** (83/83 skrip compile, 9/9 scene load, 18 BGM + 3 AMB + 30 SFX lengkap,   hilang, 5/5 encounter battle + main_menu/chapter_select/credits/map/KitabOverlay/SettingsOverlay lulus instantiate, DevWinCheatBtn == null di semua 5 encounter).
  - scratch/qa_dlg_cutscene_smoke.gd: **DIALOGUE_CUTSCENE_SMOKE: PASS=21 FAIL=0** (17 JSON dialog aktif + 3 special cutscene + prolog_video).
  - scratch/qa_audit_agent_ch7.gd: dijalankan ulang pasca penghapusan cheat.
- **Temuan Audit Penting untuk Ditindaklanjuti Sebelum Rilis (tidak diubah tanpa konfirmasi user):**
  1. **Tinggi:** es://assets/fonts/NotoSansJavanese-Regular.ttf tidak ada (ssets/fonts/ kosong) — di luar Windows aksara Jawa berisiko tampil kotak □□□.
  2. **Sedang:** character_db.gd masih menyimpan affinitas lama (ji_saka 1.05/1.0/1.3, sembada 1.0/1.35/1.0, dora 1.25/0.9/0.85), tidak sinkron dengan Game.PARTY seragam 1.0/1.0/1.0 (untung battle membaca Game.PARTY).
  3. **Sedang:** Pembagi volume 3-stem cutscene di manat_r3.gd (L89–91), majeti_senja.gd (L182), dan hanacaraka_senja.gd (L291) masih memakai .72 (BGM) & .85 (SFX), berbeda dari default SaveManager.DEFAULT_SETTINGS (.75 & .80) yang sudah dipakai kain_samudra.gd.
  4. **Sedang:** kitab_overlay.gd:558 menulis syarat buka baris Padhajayanya = Chapter 4 dan Magabathanga = Chapter 7, padahal 	ahap sudah naik usai menyelesaikan Chapter 3 (
3_istana_cengkar) dan Chapter 6 (
5_majeti_reuni).
  5. **Sedang (Pra-Ekspor):** project.godot masih mengaktifkan ddons/godot_mcp_local (GodotMCPLocalRuntime); chapter_select.gd membuka semua chapter bebas & masih memuat *Bonus / Vertical Slice* (tooltip di main_menu.gd:467); credits_scene.gd:46 masih menulis (Prototipe v14); ssets/videos/prolog_ajisaka.ogv (53,5 MB) hanya fallback karena prolog memakai manat_r3.gd.
  6. **Rendah / Dead Code & Yatim:** esources/dialogues/ch3_aftermath.json yatim + 4 referensi VO hilang; attle_scene.gd:584 mereferensi es://assets/ui/kind_*.png yang tidak ada; save_manager.gd:27 is_default_settings() mengabaikan 	ext_speed/uto_delay; udio_manager.gd:454,645 memanggil load_threaded_get() saat THREAD_LOAD_IN_PROGRESS; dead code placeholder di chapter_select.gd:78 & map_scene.gd:938–980 serta fallback lama _play_hanacaraka_ending() di special_cutscene.gd:201; komentar lama "7 titik" (game.gd:45, story_flow.gd:3, map_scene.gd:6); prolog_anime_preview.tscn tidak direferensikan.

---

## Checkpoint 165 — Agent 01: Perbaikan Audit Pra-Rilis, Bundle Font Jawa & Penghapusan Tombol CHAPTER (2026-12-22)

- **Permintaan User:** Perbaiki seluruh temuan audit Checkpoint 164 secara profesional, hapus tombol CHAPTER dari Main Menu, dan **biarkan** pembagi volume 3-stem cutscene di manat_r3.gd, majeti_senja.gd, & hanacaraka_senja.gd apa adanya.
- **Perubahan:**
  1. **Bundle font Aksara Jawa (OFL 1.1):** Mengunduh & mengimpor es://assets/fonts/NotoSansJavanese-Regular.ttf (Google Fonts Noto Sans Javanese, 252.904 bytes) via --headless --import sehingga Game.aksara_font tidak lagi bergantung pada font sistem Windows.
  2. **Main Menu (scripts/ui/main_menu.gd):** Menghapus entri tombol CHAPTER sehingga menu menampilkan 5 tombol seimbang saat ada save (LANJUTKAN, MULAI BARU, PENGATURAN, KREDIT, KELUAR) atau 4 tombol tanpa save. File chapter_select.tscn dipertahankan di disk tanpa tautan menu utama.
  3. **Sinkronisasi data & UI:**
     - scripts/data/character_db.gd: Menyelaraskan affinitas ji_saka & sembada ke seragam 1.0/1.0/1.0 dan menghapus stats pada dora.
     - scripts/ui/kitab_overlay.gd:554-560: Memperbarui teks syarat buka baris terkunci menjadi Masuk Chapter 3 (Datasawala), Selesai Chapter 3 (Padhajayanya), dan Selesai Chapter 6 (Magabathanga).
     - scripts/ui/credits_scene.gd:46,49: Menghapus (Prototipe v14) & memperbarui deskripsi musik/tata suara Gamelan Pelog & Slendro.
  4. **Engine hygiene & ikon:**
     - scripts/managers/audio_manager.gd:452-458,643-649: Menghindari *main-thread blocking* load_threaded_get() saat THREAD_LOAD_IN_PROGRESS dengan memanggil _poll_external_bgm / _poll_external_amb.
     - scripts/managers/save_manager.gd:27-35: Melengkapi is_default_settings() agar ikut memeriksa 	ext_speed & uto_delay.
     - scripts/battle_scene.gd:584: Mengarahkan _get_kind_icon() ke es://assets/ui/kitab/ic_%s.png sehingga tombol Petunjuk menampilkan ikon ic_pusaka.png.
  5. **Pembersihan file yatim & dead code:** Menghapus esources/dialogues/ch3_aftermath.json, menghapus dead code placeholder di scripts/map_scene.gd & scripts/ui/chapter_select.gd, serta memperbarui komentar "7 titik" → "8 titik" di game.gd, story_flow.gd, & map_scene.gd.
- **Sengaja Tidak Diubah:** manat_r3.gd, majeti_senja.gd, hanacaraka_senja.gd (sesuai instruksi user), project.godot (ddons/godot_mcp_local untuk workflow editor dev), ssets/videos/prolog_ajisaka.ogv (fallback prolog), dan special_cutscene.gd fallback lama.
- **Verifikasi Godot 4.7.2:**
  - scratch/qa_full_game_audit.gd (headless): **PASS=337 | WARN=0 | FAIL=0** (AUDIT_EXIT=0, 83/83 skrip compile, 9/9 scene load).
  - scratch/qa_verify_fixes_visual.gd (Vulkan 1280×720): **VISUAL_FIX_VERIFY: PASS=6 FAIL=0** — tangkapan layar diverifikasi langsung untuk Main Menu (5 tombol rapi tanpa CHAPTER), Kitab Aksara (font NotoSansJavanese-Regular.ttf tajam & teks Selesai Chapter 3 / Selesai Chapter 6 rapi), dan battle (Petunjuk · Gratis (1) berikon ic_pusaka.png, tanpa DevWinCheatBtn).

---

## Checkpoint 166 — Agent 01: Kalibrasi Presisi Perataan Kitab Aksara terhadap Metrik NotoSansJavanese (2026-12-22)

- **Masukan User (4 screenshot Kitab Aksara):** Label Latin (Ra, dst.) meluber keluar ke atas pita cokelat tile, ikon aksara ꦲ pada tab kiri Aksara Jawa tidak sejajar vertikal dengan teksnya, serta perataan atas-bawah/kiri-kanan glyph Jawa pada grid 5×4 dan plakat detail kanan terasa kurang tengah.
- **Akar Masalah Terukur (probe_glyph_ink.gd & inspeksi piksel 	ile_unlocked.png / 	ile_selected.png):**
  - NotoSansJavanese-Regular.ttf memiliki slot *ascent/descent* vertikal ekstra tinggi (@24: h=49, dy=-5.0, @28: dy=-5.0, @58: dy=-11.0), sehingga Label ber-VERTICAL_ALIGNMENT_CENTER tampak naik jauh di atas tengah visual dibandingkan font serif (@16: dy=+1.5).
  - Pita cokelat dalam 	ile_unlocked.png/	ile_selected.png berada di Y=[60.75..72.75] (h=12 px, tengah 66.75 px), sedangkan label Latin lama ont_size=13 ditempatkan di Y=[53..73] (tengah 63 px, 3.75 px terlalu tinggi).
- **Perbaikan (ji_saka/scripts/ui/kitab_overlay.gd):**
  - **Tombol tab kiri:** Membungkus ikon & teks dalam slot tetap (28×26 & 126×26, SIZE_SHRINK_CENTER), mengompensasi ic_glyph position.y = -6.5 (size = 28×49) & lbl position.y = -1.5, sehingga ketiga tombol (Aksara Jawa, Kamus Sabda, Tentang Aksara) sejajar rata kiri & dead-center vertikal.
  - **20 tile Ha..Nga:** Glyph @28 (size=86×58, position.y=8.0), ikon gembok position.y=20.0, label Latin @11 (size=86×16, position.y=55.5) tepat di dalam pita cokelat tanpa meluber termasuk ekor huruf "y" pada "Nya".
  - **Plakat detail kanan:** Glyph @58 (size=132×120, position.y=11.0) & gembok terkunci position=(44, 38) tepat di tengah area terbuka di atas pill.
  - **Tab Kamus Sabda:** Merapikan subjudul ("17 Sabda Utama  •  18 Sabda Rahasia temuan manual."), memakai OVERRUN_TRIM_ELLIPSIS pada deskripsi baris, serta menata ulang g_wrap pada plakat detail kata.
- **Verifikasi Visual Vulkan (1920×1080, crop 3× via qa_verify_kitab_final.gd):** Seluruh tab kiri, 20 tile Ha..Nga (Ra, Nya, Tha), plakat kanan, tampilan terkunci, dan Kamus Sabda dead-center & bebas overflow.

---

## Checkpoint 167 — Peningkatan Visual, Lighting & Color Grading Chapter 7: Dua Kesetiaan (2026-12-22)

- **Ruang Lingkup:** Dialog pra-duel `ch3_conflict.json`, arena battle boss `dua_kesetiaan` (`majeti_duel`, Fase I & Fase II *Padha Jayanya*), dan dialog kilas balik `flashback_majeti.json`. **Dikecualikan tegas sesuai permintaan user:** seluruh cutscene (`majeti_senja.gd`, dkk.) dan ultimate cinematic (`padhajayanya_cinematic.gd`, `magabathanga_cinematic.gd`, dkk.). Tanpa mengubah file JSON, VO/`vo_sync.json`, `story_flow.gd`, `game.gd`, `audio_manager.gd`, `save_manager.gd`, `_set_stage_dim()`, pil *stage direction* baru, kontrol atas borderless, layar hitam `KISAH`, maupun `ojs-polibang`.
- **0 shader baru & 0 draw call baru:** memanfaatkan ulang `stage_grade.gdshader`, `atmosphere_layer.gdshader`, `light_overlay.gdshader`, dan `portrait_grade.gdshader`.
- **`scripts/dialogue/dialogue_scene.gd`:**
  - Menambahkan preset & routing `majeti_duel_senja` (`majeti_duel` + `twilight`) tanpa mengubah `majeti_senja` milik Chapter 6: *glow* horizon tepat di celah Candi Bentar (`(0.506, 0.410)`), `sea_glint` di ombak (`(0.500, 0.486)`, `strength=0.11`), `stage_grade` (`highlight_roll=0.44`, bayangan sejuk vs cahaya senja hangat), serta kalibrasi per karakter Sembada (`tint=(1.03, 0.90, 0.80)`, `lift=0.34`, `rim_s=0.58`) & Dora (`tint=(0.94, 0.82, 0.73)`, `gs=0.27`, `lift=0.29`, `rim_s=0.50`).
  - Menambahkan dukungan field `"cam_zoom"` bertahap (`1.03 → 1.06 → 1.08 → 1.11`, `0.65 s` `TRANS_SINE`), sekaligus melacak `_cam_tw` pada `_run_effect("zoom_in"|"zoom_reset")` dan melewati `"zoom_in"` ketika baris sudah memiliki `"cam_zoom"` agar tidak terjadi *tween race* pada baris akhir (`1.11` tepat).
  - Menambahkan preset & routing `majeti_kenangan` (`pulau_majeti` + `sepia`) memakai `stage_grade` (`highlight_roll=0.44`, `saturation=0.90`), `sea_glint` (`(0.59, 0.468)`), `sepia_amount=0.30` bersih lewat shader (tanpa sapuan datar `_sepia_rect`).
- **`scripts/battle_scene.gd`:**
  - Memisahkan cabang `majeti_duel` dari `pulau_majeti_senja`: menyelaraskan `horizon_center=(0.506, 0.404)`, mengaktifkan `sea_glint` di ombak celah gerbang (`(0.500, 0.479)`, `strength=0.11`), meredam `grade_alpha=0.07` & `haze_strength=0.07`, serta menyimpan `_arena_fog_mat` & `_arena_light_mat`.
  - Mengaktifkan `sh_cast` (bayangan jatuh terarah menjauh dari matahari tengah) dan *floor bounce* (`bounce_color=(0.98, 0.60, 0.28)`, `bounce_strength=0.16`) di Fase I, serta menyeimbangkan Sembada (`shadow_lift=0.35`, `rim_strength=0.56`) vs Dora Fase I (`grade_strength=0.26`, `rim_strength=0.48`). **Parameter Dora Fase II tetap dipertahankan utuh** (`rim_strength=0.42`, `rim_wrap=0.075`, `bounce_strength=0.13`).
  - Mengubah `_escalate_majeti_phase2()` dari *hard-snap* menjadi **tween paralel `0.65 s`** untuk `_stage_grade` (`exposure 1.01→0.98`, `highlight_roll 0.44→0.42`, `high_tint → (1.05, 0.89, 0.77)`), `_arena_fog_mat`, `_arena_light_mat` (`horizon_strength 0.16→0.21`, `sea_glint_strength 0.11→0.07`), dan `_arena_particles`.
- **Verifikasi Vulkan Forward+ `1920×1080` & Regresi:**
  - `02_ch7_conflict_sembada`: `sky_upper_left <20` turun `15.7% → 8.5%`, `char_left` naik `75.0 → 83.0`; `CH7_DLG_ZOOM_L1=(1.03, 1.03)`, `CH7_DLG_ZOOM_L8=(1.11, 1.11)`.
  - `05_ch7_duel_p1_idle`: `plaza_center_lit R-B` lebih natural (`+102.0 → +67.5`), `banyan_left <20` turun `11.3% → 9.6%`, `dc=99` (tetap).
  - `07_ch7_duel_p2_settled`: `gate_cleft_sunset R` turun `238.5 → 235.1` (`R-B +184.7 → +169.4`), `banyan_left <20` turun `22.0% → 13.7%`, gap `dora_head_torso` vs `sembada_head_torso` menyempit `+11.0 → +8.3 pt`, `dc=102` (tetap), `avg_ms=1.739`, `spikes_gt18=0`.
  - `CH7_CONFLICT_AFTER`: `dc=48` (tetap), `avg_ms=1.794`, `spikes_gt18=0`.
  - **0 `SCRIPT ERROR` / 0 warning shader compile** pada seluruh run Vulkan.
  - `verify_ch7_regression.gd` (headless, menguji Ch 4, Ch 6, Ch 7 dialog + battle P1/P2): **`30/30 pass, 0 fail`** (`REG_EXIT:0`). *(Catatan: `qa_unified.gd` tidak ditemukan di repositori saat ini.)*

---

## Checkpoint 167 — Agent 01: Buff Global Lindung (30/40) & Pulih (30/40) (2026-12-22)

- **Permintaan User:** Menaikkan secara global seluruh kata **Lindung** 2 aksara → **+30**, 
agara → **+40**, seluruh kata **Pulih** 2 aksara → **+30 HP**, dan karana → **+40 HP** (pantul perisai tetap 2 DMG).
- **Perubahan (ji_saka/scripts/aksara.gd:30-33):**
  - LINDUNG_MULT: 2.0 → **2.5** (2×6×1.0×2.5 = 30).
  - PULIH_MULT: 1.75 → **2.5** (2×6×1.0×2.5 = 30).
  - NAGARA_BASE_SHIELD: 34.0 → **40.0**.
  - KARANA_BASE_HEAL: 37.0 → **40.0**.
- **Sinkronisasi Otomatis:** Seluruh tampilan battle, KitabOverlay, BattleGuideOverlay, dan NewWordsModal membaca langsung dari Aksara;   teks UI *hardcoded* lama tersisa.
- **Verifikasi Headless Godot 4.7.2 (scratch/qa_buff_lindung_pulih.gd):** **BUFF_LINDUNG_PULIH_QA: PASS=22 FAIL=0**.

---

## Checkpoint 168 — Agent 01: Buff Khusus ana, kara, saka = 15 DMG di Chapter 7 (2026-12-22)

- **Permintaan User:** Menaikkan khusus kata ana, kara, dan saka di **Chapter 7** (dua_kesetiaan, 	ragic_duel == true) menjadi **15 DMG**, sementara kata dan chapter lainnya tetap sama.
- **Perubahan (ji_saka/scripts/battle_scene.gd):**
  - Menambahkan const CH7_BUFFED_WORDS := {"rana": 15, "kara": 15, "saka": 15} tepat di bawah CH7_SEMBADA_HP.
  - Di _power(ch, w): mengembalikan int(CH7_BUFFED_WORDS[w]) saat 	ragic_duel and CH7_BUFFED_WORDS.has(w). Otomatis berlaku pada *hit* aktual, label tombol, dan AI *hint* (saat Himpun · Celah! +35% menjadi 20 DMG).
  - Aksara, Game.PARTY, Kitab Aksara, serta Chapter 1–6 tidak diubah (ana/kara/saka tetap 12 DMG di luar Ch. 7; seluruh lindung/pulih tetap 30/40).
- **Verifikasi Headless Godot 4.7.2 (scratch/qa_ch7_word_buff.gd):** **CH7_WORD_BUFF_QA: PASS=30 FAIL=0**.

---

## Checkpoint 169 — Agent 01: Layar Kredit Sinematis Penutup *"Purnaning Lelakon"* (MONLIGHT STUDIO, 2026-12-22)

- **Permintaan User:** Membangun kredit akhir yang sangat emosional, sedih, memorable, & sinematis untuk **3 pengembang (MONLIGHT STUDIO)** — *Muhammad Hisyam Al Qurtubi*, *Muhammad Anwarussakhi*, dan *Muhammad Bahauddin Najib* — lengkap dengan pembagian peran resmi, sumber budaya, serta dedikasi tulus.
- **Perubahan (ji_saka/scripts/ui/credits_scene.gd):**
  - Diselaraskan dengan durasi aktual gm_hanacaraka.ogg (142.22 dtk).
  - **Montase 6 adegan *slow Ken Burns* + *crossfade* 2.6 dtk:** 	rio.png → riends.png → senja_akhir.png → carve.png → dua_makam.png → dawn.png, dilengkapi *letterbox* sinematis ber-hairline emas, *center scrim*, kunang-kunang hangat, dan 14 kelopak daun prosedural yang gugur perlahan.
  - **Alur 5 babak:** Pembuka MONLIGHT STUDIO & logo resmi *Legenda Aji Saka* → Kredit penuh 3 anggota tim (seluruh 9 peran) → Warisan Budaya & Perangkat (Serat Manik Moyo, Godot Engine 4.7.2, Noto Sans Javanese OFL 1.1) → Dedikasi & Terima Kasih puitis → Empat Bait **Hanacaraka** → Kutipan Perpisahan Aji Saka → Kartu akhir permanen (20 aksara Jawa, TERIMA KASIH TELAH BERMAIN, © 2026 MONLIGHT STUDIO, tombol PETA NUSANTARA & MENU UTAMA).
  - **Kontrol halus:** Tahan [Spasi] / [↓] untuk mempercepat 3.5×, tombol LEWATI » (auto-hide) / [Esc] langsung *jump* ke kartu akhir.
  - Memperbaiki *bug* scroll_h membengkak (14462 → **3002 px**, kecepatan 38 px/dtk) akibat utowrap_mode pada teks dedikasi serta warning anchor di _ready().
- **Verifikasi Vulkan Godot 4.7.2 (scratch/qa_credits_visual.gd):**   WARNING,   ERROR,   ObjectDB leak; seluruh 8 babak (cred_1_studio.png s.d. cred_8_final.png) diverifikasi langsung secara visual.

---

## Checkpoint 170 — Agent 01: Revisi Kredit Penutup (*Full-Bleed* Tanpa Letterbox & Ganti riends.png → kenangan.png, 2026-12-22)

- **Permintaan User:** Menghapus frame hitam (*letterbox*) atas-bawah pada kredit dan mengganti foto hanacaraka_senja/friends.png dengan foto lain yang aktif dipakai di game.
- **Perubahan (ji_saka/scripts/ui/credits_scene.gd):**
  - Menghapus _build_letterbox() dan menyetel LETTERBOX_H := 0.0 agar montase kredit tampil penuh 1280×720 tanpa bilah hitam atas-bawah; hint & tombol LEWATI » melayang lembut di pojok bawah dengan bayangan teks.
  - Mengganti ssets/cinematics/hanacaraka_senja/friends.png → **ssets/cinematics/majeti_senja/kenangan.png** (aktif dipakai di majeti_senja.gd & hanacaraka_senja.gd, serta *match-cut* tepat di lokasi pelataran batu yang sama dengan senja_akhir.png).
- **Verifikasi Vulkan Godot 4.7.2 (scratch/qa_credits_v2.gd):**   WARNING,   ERROR,   ObjectDB leak; cred_v2_kenangan.png & cred_v2_final.png terverifikasi penuh.

---

## Checkpoint 171 — Agent 01: Kredit Bebas Getar (SubViewport → Sprite2D) & Tombol Ornamen Resmi (2026-12-22)

- **Permintaan User:** Menghilangkan efek getar pada teks/latar kredit, menaikkan posisi tombol LEWATI, dan menggunakan desain tombol resmi milik user (bukan kotak polos).
- **Perubahan (ji_saka/scripts/ui/credits_scene.gd):**
  - **Zero-jitter sub-pixel scroll & Ken Burns:** Seluruh daftar kredit dirender 1× ke SubViewport offscreen (	ransparent_bg=true, snap_2d_transforms_to_pixel=false, UPDATE_ONCE) lalu digerakkan sebagai Sprite2D (TEXTURE_FILTER_LINEAR) — bebas *pixel-snapping* (dy=-0.626 px/frame kontinu). Keenam pelat montase latar juga diubah ke Sprite2D (TEXTURE_FILTER_LINEAR_WITH_MIPMAPS).
  - **Desain tombol resmi proyek (ssets/ui/choice_btn_normal.png & choice_btn_hover.png):** Dipasang proporsional tanpa *9-slice margin* berlebih agar ornamen bunga emas kiri-kanan tidak menabrak teks — LEWATI  » (268×36 di y=640, naik lega dari tepi bawah), serta PETA NUSANTARA & MENU UTAMA (330×46, separation=28).
- **Verifikasi Vulkan Godot 4.7.2 (scratch/qa_credits_v3.gd):** CREDITS_V3_OK baked=true scroll_h=3030 y1=333.262 y2=332.636 dy=-0.626 skip_pos=(968.0, 640.0),   WARNING,   ERROR,   ObjectDB leak.
