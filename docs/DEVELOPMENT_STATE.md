# DEVELOPMENT STATE — LEGENDA AJI SAKA

**Last Updated:** 2026-12-17  
**Engine:** Godot Engine 4.7.2 (`4.7.2.stable.official.ed1daf0bf`) | Vulkan 1.3 Forward+ | Windows Desktop  
**Project Root:** `c:\Users\muham\OneDrive\Documents\Kuliah\aji_saka_prototype_v14\aji_saka\project.godot`

---

## 1. Current Project State
- **Core Game Loop:** Playable end-to-end across **Chapter 1 – Chapter 8 (+ 1 Cabang Alternatif: Happy Ending)** unified around the Living Cartographic World Map (`scenes/map.tscn`):
  - **Chapter 1 (`n1_desa`):** Desa Nyai Sengkeran (Story + VO)
  - **Chapter 2 (`n2_gerbang`):** Gerbang Istana (`bg_gerbang_istana.png` + VO + Tutorial Battle)
  - **Chapter 3 (`n3_istana_cengkar`):** Singgasana Dewata Cengkar (`bg_istana_cengkar.png` + 2-Phase Boss + Pengawal Elit 4-frame spear guard + `kain_laut_selatan` cutscene)
  - **Chapter 4 (`n4_istana_ajisaka`):** Istana Raja Aji Saka + Cabang Takdir (*True Ending* vs *Happy Ending*)
  - **Chapter 5 (`n5_penyamun`):** Penghadangan Penyamun (*non-blocking empty placeholder* `SEGERA HADIR` dengan pelacakan progres per-rute Kanonik/Alternatif sebelum bercabang di Peta ke `6. Pesisir Majeti` atau `6B. Reuni Majeti`)
  - **Chapter 6 (`n5_majeti_reuni`) & Chapter 6B (`n6b_majeti_happy`):** Pesisir Pulau Majeti (POV Sembada — jalur Kanonik) dan Cabang Alternatif **6B. Reuni Majeti** (Pulau Majeti bertemu Dora → Istana Medang Kamulan → Epilog *Tiga Sahabat Setia* — Happy Ending)
  - **Chapter 7 (`n6_dua_kesetiaan`):** Dua Kesetiaan (`Beringin Senja`, Sembada vs Dora tragic duel + flashback)
  - **Chapter 8 (`n7_hanacaraka`):** Hanacaraka (`Pendopo Hanacaraka`, True Ending + Moral Cerita + Credits)
- **Performance Baseline:** Dedicated Performance Engineering pass complete (`docs/PERFORMANCE_FINAL_REPORT.md`, `docs/OPTIMIZATION_LOG.md`, `PERFORMANCE_BENCHMARK.md`, `PERFORMANCE_REGRESSION_TEST.md`, 2026-12-13). All optimizations (`WorkerThreadPool` audio synth, threaded `SceneManager`, cached styles/textures/shaders, batched `VFXParticleLayer` + `ArrayMesh`, idle `set_process(false)`, map draw-call batching) are active and preserved.
- **Latest QA Status:** `qa_unified.gd` **112/112 checks PASSED (0 parse/runtime errors)** + live Vulkan 1.3 `1920×1080` GPU verification across Main Menu, Chapter Select (`Chapter 1–8`), World Map (`X/8`), Settings (`Volume Dialog` 50% default / 2× gain), Kitab Aksara, Dialogue `KISAH` + `vo_sync.json`, Chapter 2 & 3 arenas, 4-variant Aji Saka cut-ins + `BattleVFX` + 3-beat Hanacaraka SFX, `Pengawal Elit` 4-frame spear attack, and ornate `KEMENANGAN` popup (`popup_victory.png`).
- **Dialogue & Audio Readiness:** **Chapter 1** (`ch1_arrival.json`, `ch1_patih_report.json` — custom `nyai_sengkeran.png` portrait) and **Chapter 2** (`ch2_gate_intro.json`, `ch2_gate_after.json` — `pengawal_istana.png` + `bg_gerbang_istana.png`) run clean black-screen `KISAH` narration with mastered OGG VO (`25` synced cues in `assets/audio/vo/vo_sync.json`) and dedicated `Volume Dialog` slider (`vo_volume` = `0.5` default). Chapters 3 & 6–8 preserve classic card narration until Agent 03 upgrades their scripts/VO.

---

## 2. Completed Systems
| System | Primary Files | Status |
| :--- | :--- | :---: |
| **Main Menu, Audio & Chapter 1–3 OST/SFX** | `scripts/ui/main_menu.gd`, `scripts/managers/audio_manager.gd`, `assets/audio/{bgm_menu,bgm/*,amb/*,sfx/*}.ogg` | Completed & Verified — Pemulihan SFX asli UI/kartu/tempur (`0` procedural shadowing), 10 BGM studio orkestra/Timur Ch 1–3 (`-16.0..-16.8 LUFS`, `BGM_LOOP_OFFSET`), ambience alami, & latensi boot `3 ms` (Checkpoint 77) |
| **Prolog 2.5D — Amanat di Pulau Majeti** | `scripts/dialogue/prolog_cinematic.gd`, `scripts/dialogue/prolog_acting.gd`, `scripts/shaders/prolog_{layer,grip}_motion.gdshader`, `scripts/shaders/prolog_dof.gdshader`, `assets/cinematics/prolog/` | Completed & Verified — Musik, ambience & SFX prolog 14 shot disinkronkan ulang (tanpa mengubah `narration.ogg`), hierarki fokus 3 bidang *Vogel bokeh DOF*, transisi `CanvasGroup` 1:1, & 60 FPS (Checkpoint 71) |
| **Royal Settings Overlay (`Volume Dialog`)** | `scripts/ui/settings_overlay.gd`, `scripts/managers/save_manager.gd`, `assets/ui/panel_pengaturan.png`, `assets/ui/btn_simpan_tutup.png` | Completed & Verified |
| **8-Chapter World Map & Chapter Select** | `scripts/map_scene.gd`, `scripts/map_node.gd`, `scripts/ui/chapter_select.gd`, `scripts/game.gd`, `scripts/data/story_flow.gd` | Completed & Verified |
| **Dialogue Engine, Choices & VO Lip-Sync** | `scripts/dialogue/dialogue_scene.gd`, `resources/dialogues/*.json`, `assets/audio/vo/*`, `vo_sync.json` | Ch 1–2 Polished; Ch 3+ Functional |
| **Aksara Card Combat, VFX, Cut-Ins & Enemies** | `scripts/battle_scene.gd`, `scripts/ui/battle_vfx.gd`, `scripts/aksara.gd`, `assets/ui/battle/*`, `assets/dewata/s1..s8.png`, `assets/enemies/pengawal_elit/*` | Completed & Verified |
| **Ornate Victory Popup (`KEMENANGAN`)** | `scripts/battle_scene.gd`, `assets/ui/battle/popup_victory.png` | Completed & Verified |
| **Special Cinematics & Credits** | `scripts/dialogue/special_cutscene.gd`, `scripts/ui/credits_scene.gd` | Completed & Verified |
| **Kitab Aksara & Kamus Sabda (`8` Chapters)** | `scripts/ui/kitab_overlay.gd`, `assets/ui/kitab/*` | Completed & Verified |
| **Redesigned Backgrounds (Ch 2 & Ch 3)** | `assets/backgrounds/bg_gerbang_istana.png`, `assets/backgrounds/bg_istana_cengkar.png` | Completed & Verified |
| **Boss Ultimate SEMBURAN MURKA (Dewata Cengkar Fase II)** | `scripts/ui/semburan_murka_cinematic.gd`, `scripts/shaders/cengkar_beam.gdshader`, `scripts/shaders/cengkar_eclipse_fx.gdshader`, `assets/ui/battle/semburan_murka/*`, `assets/dewata/cengkar_ult_*.png`, `assets/audio/sfx/sfx_cengkar_*.ogg` | Completed & Verified (Checkpoint 60) |
| **Smooth Combat VFX & Anti-Coarse Shaders (Basic vs Skill vs Ultimate)** | `scripts/ui/battle_vfx.gd`, `scripts/battle_scene.gd`, `scripts/ui/semburan_murka_cinematic.gd`, `scripts/shaders/vfx_{slash_arc,shield_dome,energy_pillar,wayang_backdrop}.gdshader` | Completed & Verified (Checkpoint 62–63) |

---

## 3. Active & Pending Tasks
### Ongoing Multi-Agent Pipelines
1. **Narrative & VO Expansion (Agent 03):** Upgrade remaining dialogue scripts & VO audio/sync (`Chapter 3` → `Chapter 8`).
2. **Environment Redesign (Agent 05):** Redesign remaining chapter backgrounds (`bg_desa_medang.png`, `bg_pulau_majeti_senja.png`, `bg_tebing_laut.png`, `bg_istana_ajisaka.png`, `bg_hanacaraka.png`) to match `bg_istana_cengkar.png` and `bg_gerbang_istana.png`.
3. **Characters, UI/UX Popups & Cinematics (Agent 06):** Optional companion UI popups (`GUGUR`, `DUA KESETIAAN`), enemy portrait for `Penyamun`, additional character expressions/cut-ins, and Prolog/Epilog cinematic polish (`prolog_cinematic/`).
4. **Chapter 5 Full Implementation (`n5_penyamun` — Penghadangan Penyamun):** Scheduled after Penyamun portrait/dialog/encounter assets are finalized (upper row of `Npc-20261213T165220Z-1-001/Npc/npc_sprite.png` reserved for this ambush).
5. **Final Release Prep & VRAM Pass (Agent 02 / Agent 01):** Final end-to-end playtest, texture VRAM compression review, and Windows desktop `.exe`/`.pck` export build.

---

## 4. Known Issues & Constraints
- **Chapter 5 (`n5_penyamun`) Intentionally Empty:** Acts as a clean `SEGERA HADIR` placeholder on the World Map (`TANDAI SELESAI & LANJUT »`) and Chapter Select (`SEGERA HADIR` disabled button) until battle/dialogue implementation is requested.
- **Chapter 1 Narasi vs Young `Nyai Sengkeran` Portrait:** `ch1_arrival.json` (`ch1_narasi_02`) & `vo_sync.json` still say *"janda tua"* to preserve existing VO audio cue timing until narrator line/VO is revised.
- **SEMBURAN MURKA Follow-ups:** goresan cakar Fase 3 tidak ikut membeku saat Predator Silence; animasi berbasis key pose (belum sprite sheet); SFX hasil sintesis; belum diprofiling Agent 02 (lihat `AGENT_HANDOFF.md` Checkpoint 60).
- **CLI Teardown Warnings (Benign):** Headless/scripted `SceneTree.quit(0)` occasionally prints `ObjectDB instances were leaked at exit` on Windows CLI teardown; interactive runtime exits cleanly (`PERFORMANCE_REGRESSION_TEST.md`).
- **Workspace & Licensing Isolation:** Unrelated `ojs-polibang` directory and unverified DLC folders must follow `docs/ASSET_LICENSE_REGISTER.md` rules.
