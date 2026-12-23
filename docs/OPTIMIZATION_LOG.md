# OPTIMIZATION LOG — LEGENDA AJI SAKA

Catatan teknis seluruh perubahan optimasi performa yang diimplementasikan secara langsung pada proyek **Legenda Aji Saka** (Godot Engine 4.7.2).

---

## 1. Shader Preloaded & GPU Fragment Optimization (File Baru)

| File Baru | Alasan | Dampak |
| :--- | :--- | :--- |
| `scripts/shaders/hero_blend.gdshader` | Memindahkan shader backlight Aji Saka dari kompilasi string runtime `Shader.new()` ke resource `.gdshader` preloaded; pra-komputasi vektor arah `DIR_R`/`DIR_L` (menghapus `normalize()` per piksel) & `if (upper_mask > 0.001)` early skip. | Menghilangkan kompilasi ulang shader setiap masuk Main Menu & mengurangi beban ALU fragment. |
| `scripts/shaders/shadow_blur.gdshader` | Memindahkan shadow blur ke `.gdshader` preloaded & mengoptimalkan kernel dari 9-tap menjadi 5-tap diagonal lembut + early `discard` pada area transparan. | **-44% texture sampling** pada bayangan karakter dengan tampilan blur tetap lembut. |
| `scripts/shaders/sunbeam.gdshader` | Memindahkan volumetric sunbeam ke `.gdshader` preloaded; early skip saat `intensity <= 0.0005`, culling trig/atan di luar sudut kipas cahaya, dan mengganti `pow(w, 2.2)` dengan `w * w`. | Menghemat komputasi transendental pada 921.600 piksel/frame di Main Menu. |
| `scripts/shaders/logo_sheen.gdshader` | Memindahkan logo sheen ke `.gdshader` preloaded dengan guard `if (dist < sheen_width)` untuk menghindari perhitungan kilau di luar pita sapuan. | Menghilangkan kompilasi runtime & mengurangi beban piksel luar pita kilau. |
| `scripts/shaders/sea_shimmer.gdshader` | Memindahkan shader gelombang laut Peta Nusantara ke resource `.gdshader` preloaded. | Cache pipeline shader antar-kunjungan World Map. |
| `scripts/shaders/sun_glaze.gdshader` | Memindahkan shader pendar hangat matahari Peta Nusantara ke resource `.gdshader` preloaded. | Cache pipeline shader antar-kunjungan World Map. |

---

## 2. Optimasi Audio & Threading

### `scripts/managers/audio_manager.gd`
- **Masalah:** Sintesis WAV prosedural (176.400 sampel/BGM) berjalan sinkron di main thread, menyebabkan freeze 593–812 ms per BGM (total 5.592 ms).
- **Perubahan:**
  1. Mengoptimalkan DSP sintesis: mengganti `exp(-t * k)` di dalam inner loop dengan rekurensi perkalian tunggal (`env *= decay_step`), pra-komputasi fase inkremental `w = TAU * freq * INV_SR`, menghapus modulo `% n` di inner loop, serta memakai `PackedByteArray.encode_s16()`.
  2. Membangun **1 antrean worker serial berprioritas** pada `WorkerThreadPool` (maksimal 1 core CPU agar tidak berebut core dengan main/render thread) lengkap dengan `Mutex` dan shutdown bersih di `_exit_tree()`.
  3. Memulai `ResourceLoader.load_threaded_request()` untuk `bgm_menu.ogg` sejak `_ready()`.
  4. Memperbaiki warning shadowing variabel lokal `job` -> `promoted_job`.
- **Dampak Terukur:** Total pemblokiran audio main thread turun **-99,0%** (5.592,16 ms → 54,03 ms); seluruh BGM turun dari 593–812 ms menjadi **0,03–0,05 ms**.

---

## 3. Optimasi Rendering, Draw Calls & UI

### `scripts/ui/main_menu.gd`
- Memakai 4 `.gdshader` preloaded (menghapus 4 `Shader.new()` inline).
- Menyembunyikan `_poster_rect` (1280×720) secara otomatis setelah `_bg_video` aktif memutar frame (menghapus 100% full-screen overdraw).
- Memasang `_logo_rect.material = _logo_mat` hanya saat animasi kilau berjalan, melepasnya (`null`) saat jeda 8,5 detik.
- Menambahkan dirty-check (`last_et`, `last_vis`) pada loop tombol menu agar `position`, `scale`, `modulate`, dan `add_theme_color_override("font_color", ...)` **tidak dipanggil setiap frame** saat idle.
- Meng-cache `GradientTexture2D` gradien sisi, bawah, dan halo matahari serta memakai `UITheme.get_orb_texture()` untuk partikel kunang-kunang.
- Menggabungkan `has_valid_save()` + `get_save_summary()` menjadi 1 kali baca file save.
- **Dampak Terukur:** Main Menu FPS naik **128,7 → 166,5 FPS (+29,4%)**, P95 frame time turun **20,24 → 6,48 ms (-68,0%)**, spikes >20 ms turun **6 → 0**, draw calls turun **14,5 → 10,3**.

### `scripts/map_scene.gd` & `scripts/map_node.gd`
- Memakai 2 `.gdshader` preloaded dan menghapus `backdrop` ColorRect overdraw bila tekstur laut tersedia.
- Memisahkan `_path_layer` menjadi `_static_path_layer` (hanya digambar ulang saat progres berubah) dan `_active_path_layer` (hanya 1 rute tujuan aktif dengan titik kontrol Bezier ter-cache).
- Mengganti ~150 pemanggilan `draw_circle()` dengan `draw_texture_rect()` memakai 1 `ImageTexture` titik lembut 16×16 ter-cache agar GPU menggabungkan seluruh titik ke dalam batch draw call tunggal.
- Di `map_node.gd`: meng-cache `StyleBoxFlat` bersama untuk seluruh status pill/lencana, meng-cache tekstur ikon per instance, menonaktifkan `_process(false)` pada node terkunci/idle, dan menghentikan redraw `_beacon` pada node `is_selected` statis.
- **Dampak Terukur:** Draw calls World Map turun **200,8 → 65,0 (-67,6%)**, max frame time turun **17,24 → 8,32 ms (-51,7%)**.

### `scripts/ui/ui_theme.gd` & `scripts/game.gd`
- Meng-cache singleton `Theme` di `Game.make_theme()`.
- Meng-cache tekstur radial vignette (64×64) per kekuatan, tekstur orb partikel bersama (`get_orb_texture()`), `StyleBoxEmpty` fokus, serta `StyleBoxFlat` tombol berdasarkan kombinasi warna/border/radius di `UITheme`.
- **Dampak Terukur:** Mempercepat pembangunan UI di seluruh scene/overlay dan mengurangi duplikasi resource GPU.

### `scripts/ui/settings_overlay.gd`
- Meng-cache 2 `ImageTexture` grabber medalion emas 26×26 secara `static` (menghapus 1.352 pemanggilan `set_pixel` setiap buka Pengaturan).
- Menggunakan ulang 2 `StyleBoxFlat` di `_draw_gold_toggle()` (menghapus alokasi per frame animasi toggle).
- Menambahkan dirty-flag pada animasi hover tombol `SIMPAN & TUTUP`.
- **Dampak Terukur:** Waktu buka Settings Overlay (`ready_ms`) turun **66,3 → 37,7 ms (-43,1%)**.

---

## 4. Optimasi Combat, Dialog, Cutscene & Scene Loading

### `scripts/battle_scene.gd` & `scripts/aksara.gd`
- **Aksara Cache:** Menambahkan `static var _parse_cache` dan `Aksara.word_needs(w)` sehingga `_possible_words()` dan `_power()` bekerja O(1) tanpa pemotongan string berulang.
- **Eliminasi Tween Tersembunyi:** Di `_make_tile()`, hanya membuat node `glow` & looping `Tween` bila mode tutorial aktif (`hint` / `allow_hint_glow`), serta mematikan tween saat petunjuk disembunyikan.
- **VFX Pooling/Cache:** Meng-cache 1 `GradientTexture2D` orb putih (64×64, diwarnai via `self_modulate`) dan 1 `CanvasItemMaterial` additive bersama untuk `_orb()` & `_keris_ghost()` — menghilangkan 20+ pembuatan & upload tekstur GPU 128×128 di tengah animasi jurus.
- **Deduplikasi Tekstur Pose:** Membagikan tekstur identik (MD5 sama) untuk `sembada/hit == charge`, `dora/heal == atk2a`, serta memakai `talk0.png` (identik dengan `portrait.png`) pada cut-in.
- Meng-cache `StyleBox` tombol, tekstur kartu/ikon per scene instance (sehingga dilepas penuh saat keluar battle), dan memakai `UITheme.add_vignette()`.
- **Dampak Terukur:** `battle_duel` init turun **209,2 → 143,6 ms (-31,4%)**, first frame turun **21,0 → 7,6 ms (-63,8%)**, Texture VRAM turun **-2,4 MB**; `battle_gerbang` max frame turun **20,52 → 11,20 ms (-45,4%)**.

### `scripts/dialogue/dialogue_scene.gd`, `scripts/dialog.gd` & `scripts/data/character_db.gd`
- Meng-cache hasil validasi path potret & latar di `CharacterDB` (menghapus `ResourceLoader.exists()` berulang).
- Di `dialogue_scene.gd`: pra-cache tekstur mulut tertutup/terbuka pembicara aktif di `_update_portraits()`, hanya mengganti `.texture` saat state `open_mouth` berubah (~8 Hz alih-alih ~170 Hz), serta mematikan `set_process(false)` saat tidak mengetik.
- Optimasi serupa diterapkan pada `scripts/dialog.gd`.

### `scripts/dialogue/special_cutscene.gd` & `scripts/dialogue/video_cutscene.gd`
- Di `special_cutscene.gd`: mengganti polling loop `while not _click_received: await get_tree().process_frame` dengan signal `_clicked` (`await _clicked`).
- Di `video_cutscene.gd`: melewatkan pembaruan progress bar, scale, modulate, dan alpha HUD saat HUD tersembunyi/stabil.

### `scripts/managers/scene_manager.gd`
- Mengintegrasikan `ResourceLoader.load_threaded_request(scene_path, "PackedScene")` di awal `transition_to()` sehingga scene berikutnya dimuat di background thread **selama** animasi fade-out (0,32 detik) dan kartu judul babak (2,35 detik), lalu berpindah dengan `change_scene_to_packed()` (dengan fallback aman ke `change_scene_to_file()`).
- **Dampak Terukur:** Siklus transisi 4 scene lebih cepat **12,2%–23,4%** dengan 0 orphan nodes.

---

## 5. Pass 2 — Deep Battle Performance Optimization (Zero Visual Compromise)

### `scripts/ui/battle_vfx.gd` (GPU-Batched VFX Architecture)
- **Masalah Terukur:** Sebelum optimasi, efek jurus berat memicu ledakan draw calls hingga **1.180 draw calls/frame** (`SoftPillarNode` 140 `draw_polygon`/pilar, `CrescentSlashNode` 84 `draw_colored_polygon`/tebasan, `StarFlareNode` 24–32 poligon × 20 kunang-kunang + 20 node + 20 Tween) sehingga FPS anjlok ke **69,8 FPS** dengan **21 spike >16 ms** dan max frame **47,78 ms** pada RTX 3050.
- **Perubahan:**
  1. **Procedural Anti-Aliased VFX Texture Atlas (512×256) di `WorkerThreadPool`:** Membangun 8 sub-region tajam (Star4, StarCore, Star8Diag, PetalOuter, PetalInner+Vein, Orb, Ring, Streak) + 2 tekstur pilar cahaya Gaussian 128×64 pada background CPU core memakai `PackedByteArray` + simetri 4-lipat/2-lipat (**0 ms main-thread stall**).
  2. **`VFXParticleLayer` (Single-Draw-Call Batching):** Menggabungkan seluruh `spawn_sparks`, `spawn_shockwave`, 12 bintang kubah `spawn_shield_dome`, 10 kelopak teratai spiral + 20 kunang-kunang `spawn_heal_lotus`, serta 12 speedlines + 14 partikel `spawn_cutin_atmosphere` ke dalam **1 Control node + 1 Texture Atlas + 1 additive material = 1 GPU batch draw call** dengan auto-sleep (`set_process(false)` + `visible = false`) saat kosong.
  3. **Single-Draw-Call `ArrayMesh` + Bounded Cache (`_MeshUtil`):** Mengubah `CrescentSlashNode` (84 poligon → 1 `ArrayMesh`), `MandalaNode` (~28 primitif → 1 `ArrayMesh` + aksara), dan `ShieldDomeNode` (~10 primitif → 1 `ArrayMesh`) menjadi 1 `draw_mesh()` per efek dengan cache terbatas (maks 64 entri), serta `SoftPillarNode` (140 poligon → 2 textured Gaussian quads).
- **Dampak Terukur:** Peak Draw Calls turun **75,1%–88,6%** (1.180 → 135, 850 → 131, 638 → 133, 546 → 125, 518 → 129); FPS jurus berat melonjak **69,8–98,5 FPS → 165,7–167,7 FPS**; spikes >20 ms turun **18 → 0 (-100%)**.

### `scripts/shaders/light_overlay.gdshader`, `atmosphere_layer.gdshader`, `portrait_grade.gdshader`
- **`light_overlay.gdshader`:** Memindahkan 4 kalkulasi trigonometri kedip obor (`sin`/`cos`) dan fase cahaya miring dari `fragment()` (~1.003.200×/frame) ke `vertex()` (4×/frame) via `varying`, serta menambahkan early distance-squared culling (`d2 < threshold`) sebelum `sqrt()`/`exp()`.
- **`atmosphere_layer.gdshader`:** Memindahkan fase kabut (`TIME * mist_speed`) ke `vertex()` dan menambahkan vertical band early culling (`UV.y > haze_top`, `UV.y > 0.24 && UV.y < 0.98`).
- **`portrait_grade.gdshader`:** Melewati `pow()` saat `contrast_pow ≈ 1.0`, guard rim-light (`UV.y < 0.92`), dan menghindari sampling tekstur di luar batas UV.
- **Dampak Terukur:** 100% tampilan visual identik dengan beban ALU fragment shader full-screen jauh lebih ringan.

### `scripts/battle_scene.gd` (UI Widget Pooling, Staggered Prewarm & Clean Lifecycle)
- **Permanent UI Widget Pooling (Zero Node Churn):** Mempertahankan pool permanen untuk 5 slot Sabda (`_slot_pool`), 8 kartu rak (`_rack_pool`, menggunakan `b.flat = true`), 3 tab sabda cepat (`_suggest_pool`), dan 4 pip intent/aksi per kartu unit (`pip_nodes`) — menghapus `queue_free()` & pembuatan ulang puluhan node pada setiap klik kartu atau refresh rak.
- **Tween & Theme Guards:** Menjaga tween HP/Shield di `_update_unit()`, tween hover di `_tile_hover()`, dan override warna tema di `_refresh_slots()` / `_update_cast_ready_state()` agar hanya berjalan ketika nilai/status benar-benar berubah.
- **Staggered Async Prewarm + Clean `_exit_tree()` VRAM Release:** Memulai `BattleVFX.prewarm_async()` di `_ready()`, lalu memuat tekstur cut-in & senjata jurus secara bertahap (1/frame) setelah frame 2 via `ResourceLoader.load_threaded_request()`, pra-rasterisasi font cut-in (`_get_cutin_font()` + estimasi ukuran 1-langkah), dan membersihkan seluruh referensi tekstur instance di `_cleanup_battle_caches()` saat keluar battle.
- **Overdraw & Afterimage Hygiene:** Menghapus `ColorRect` penuh tersembunyi di bawah latar 1320×768 `bgt`, mengganti `_ghost()` (`Control.duplicate()` yang menggandakan `PORTRAIT_GRADE_SHADER`) dengan `TextureRect` ringan + additive material bersama, dan menghapus lookup `get_node_or_null("/root/AudioManager")` berulang serta seluruh warning GDScript.
- **Dampak Terukur:** `rack_refresh_10x` turun **93,0%–97,3%** (63–76 ms → 2,06–5,22 ms), `unit_update_20x` turun **83,0%–91,1%** (6,0–8,74 ms → 0,78–1,32 ms), `vfx_cutin_serang` spawn CPU turun **91,6%** (26,54 → 2,22 ms), idle draw calls turun **7,1%–11,6%**, 0 orphan nodes, dan 0 error/warning GDScript.

### `scripts/map_scene.gd` & `scripts/map_node.gd` (Penghapusan Integer Pixel Snapping Animasi Peta)
- **Masalah Teridentifikasi:** Awan yang melintas pelan (`4,8–7,0 px/s`), bayangan awan, kapal, monster laut, dan pion wayang sebelumnya menggunakan node `TextureRect` (`Control`), yang secara bawaan di Godot 4 (`gui/common/snap_controls_to_pixels = true`) membundarkan koordinat posisi ke piksel bilangan bulat — membuat gerakan awan melompat ~5×/detik (*steppy/patah-patah*) walaupun FPS sebenarnya >150 FPS.
- **Perbaikan:** Mengonversi seluruh properti bergerak peta (`_clouds`, `_props` kapal/naga laut/kompas/gunungan, serta `_pv` pion wayang dan lengannya) dari `TextureRect`/`Control` ke `Node2D` + `Sprite2D` (`TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`) dengan skala & titik pusat identik.
- **Dampak Terverifikasi:** Gerakan sub-piksel mulus penuh di **159,6 FPS** (`avg_ft = 6,27 ms`, `max_ft = 12,38 ms`, `spikes >16ms = 0`, `0` error/orphan).

---

## 6. Pass 3 — Whole-Game Post-Overhaul Optimization (Shader, 2.5D Cinematics, Streaming & VFX Pooling)

### A. Optimasi Shader Fragment & Vertex Hoisting (`scripts/shaders/`)
- **`prolog_dof.gdshader`:** Mengganti loop per-piksel 24× `sqrt()`/`cos()`/`sin()` dengan tabel konstanta `const vec2 VOGEL_DISK[24]`, menambahkan 8-tap `PROBE_IDX` early `discard` pada area langit transparan (`premul_alpha == 1`), menghapus kalkulasi ulang `d_focus`, dan melewati grading saat tidak aktif. (**GPU `shot0_coast` max turun 11,52 → 2,76 ms (-76%)**, max FT 120,96 → 30,14 ms).
- **`prolog_layer_motion.gdshader`, `prolog_grip_motion.gdshader`, `kain_layer_motion.gdshader`, `kain_grip_motion.gdshader`:** Memindahkan seluruh operasi `TIME`/trigonometri murni ke `vertex()` via `varying` dan menambahkan early `discard` pada margin alfa transparan. (**`cutscene_kain` GPU turun 0,98 → 0,34 ms (-65,3%)**).
- **`prolog_grade.gdshader`, `map_grade.gdshader`, `stage_grade.gdshader`:** Mengganti `sin()` dither dengan *Interleaved Gradient Noise* bebas trigonometri.
- **`cengkar_eclipse_fx.gdshader`:** Menambahkan `render_mode unshaded;` dan mengganti sampler `hint_screen_texture` dari `filter_linear_mipmap` menjadi `filter_linear`. (**`semburan_murka_active` GPU turun 2,06 → 0,96 ms (-53,4%)**).
- **`vfx_slash_arc.gdshader`, `map_land_shade.gdshader`, `sea_shimmer.gdshader`:** Menambahkan early `if (arc_env <= 0.0005) { discard; }` sebelum `length`/`sin`/`pow`/`noise`, serta `render_mode unshaded;`.
- **Ekstraksi Shader VFX Inline → File Preloaded:** Memindahkan 3 shader string runtime `Shader.new()` di `battle_vfx.gd` menjadi file `.gdshader` preloaded (`vfx_gold_flow_add.gdshader`, `vfx_gold_flow_mix.gdshader`, `vfx_climax_screen.gdshader`).

### B. Optimasi 2.5D Sinematik & Streaming Tekstur Asinkron
- **`scripts/dialogue/prolog_acting.gd` & `scripts/dialogue/prolog_cinematic.gd`:**
  - Memindahkan pemotongan spritesheet jalan (`_ensure_walk()`) & plate berdiri (`_ensure_stand()`) keluar dari `_init()` ke *lazy load* + `prefetch()` + `release()`.
  - Memuat sinkron hanya 4 plate awal saat `_ready()`, lalu men-stream 22 plate tersisa via `ResourceLoader.load_threaded_request`, meng-cache uniform lewat `_sp()` & `_grade_cache`, melewatkan redraw berlebih pada `bg_overlay`/`shadow_layer`, serta menguras antrean threaded di `_exit_tree()` agar tidak ada tekstur tersangkut di `ResourceLoader`.
  - Memperluas `_build_warmup_node()` dengan `CanvasGroup`, `hero_mat`, `bg_dof_mat`, `fg_dof_mat`, `grip_mat`, dan `LIGHT_FX_SHADER` di Frame 0 di bawah curtain.
  - **Dampak Terukur:** Init Prolog turun **1.598,26 → 498,65 ms (-68,8%)**, `shot1_2_dissolve` pipeline turun **6 → 4**, Texture Mem turun **169,5 → 146,4 MB**.
- **`scripts/dialogue/kain_layered_shots.gd`, `kain_cliff_cinematic.gd`, `kain_palace_grip.gd`, `special_cutscene.gd`:**
  - Memuat sinkron hanya 3 plate Shot 1, men-stream sisanya via threaded loader, mematikan `_process(false)` saat tidak aktif, menghapus top-level `preload()` yang menahan aset besar di `HEEL`/`SEA`, serta menguras antrean threaded di `_exit_tree()`.
  - **Dampak Terukur:** Init `cutscene_kain` turun **1.453,3 → 399,2 ms (-72,5%)**.
- **`scripts/map_scene.gd`:**
  - Mengubah top-level `preload()` overlay `KitabOverlay`, `SettingsOverlay`, dan `NewWordsModal` menjadi `load()` lazy agar map tidak mengompilasi & mem-preload skrip overlay bila belum dibuka.
  - **Dampak Terukur:** Init World Map turun **1.040,5 → 591,7 ms (-43,1%)**.

### C. Optimasi VFX Battle, UI, Kitab & Audio Deduplikasi
- **`scripts/ui/battle_vfx.gd`:**
  - Menambahkan pool node & animator terpusat `VFXShaderDriver` untuk `spawn_crescent_slash`, `spawn_celestial_beam`, dan `spawn_shield_dome` (mengganti pembuatan `ColorRect` + `ShaderMaterial` + multi-`Tween` berulang), pre-size `_MeshUtil.append_ring_mesh`, dan pemanasan `VFXShaderDriver.warmup()` termasuk `_MeshWarmupRect` (`draw_mesh` + `draw_string` + `ADD`), `TextureRect` soft orb, `WAYANG_BG_SHADER`, & `VFXParticleLayer`.
  - **Dampak Terukur:** Spawn CPU `lindung_dome` **14,27 → 1,25 ms (-91,2%)**, `pulih_lotus` **16,11 → 2,17 ms (-86,5%)**, `pusaka_beam` **16,11 → 1,68 ms (-89,6%)**.
- **`scripts/managers/audio_manager.gd`, `scripts/ui/hanacaraka_cinematic.gd`, `scripts/ui/semburan_murka_cinematic.gd`:**
  - Mengekstrak `AudioManager.get_sfx_stream(sfx_name)` dan menghapus 10 `preload()` `.ogg` duplikat pada skrip jurus pamungkas.
  - Meng-gate `BackBufferCopy` & `_eclipse_rect` pada `_run_choreography()` di luar fase impact dan memperbaiki `_create_particle_layer()` (`_atlas` & `_add_mat`).
  - **Dampak Terukur:** `semburan_murka` build turun **91,78 → 39,78 ms (-56,7%)**.
- **`scripts/ui/battle_tutorial_card.gd`, `scripts/battle_scene.gd`, `scripts/ui/kitab_overlay.gd`:**
  - Mengubah top-level `preload()` (`BattleTutorialCard`, `BattleGuideOverlay`, `HanacarakaCinematic`, `SemburanMurkaCinematic`) ke lazy/threaded load, membuat `_guide_ov` lazy di `_toggle_guide()`, meng-cache `_static var _bold_font` & guard layout pada `BattleTutorialCard`, serta menambahkan equality guard di `_update_unit()` (`unit_update_20x`: **10,97 → 0,95 ms (-91,3%)**).
  - Di `kitab_overlay.gd`, menambahkan `_flat_cache`, `_style_cache`, dan `_tab_pages` caching per tab agar pergantian tab/seleksi tidak membongkar & membangun ulang seluruh subtree UI (**`kitab ready` 121,31 → 81,18 ms**, **`kamus` 110,76 → 73,61 ms**).

---

## 7. Kompresi Selektif Tekstur VRAM BC7 High Quality (`s3tc_bptc`)
- **Berkas `.png.import` Terpilih (112 Aset):**
  - 13 latar `assets/backgrounds/*.png`
  - 2 tekstur kartografi `assets/map/map_sea.png` & `map_land.png`
  - 41 plate sinematik besar `assets/cinematics/kain_laut_selatan/**/*.png`
  - 51 plate latar & *close-up* besar `assets/cinematics/prolog/**/*.png` (mengecualikan 18 berkas: sprite sheet berjalan `*_walk.png` yang dibaca CPU via `get_image()`, sprite berdiri `*_rest.png`, pintu terpisah, & karakter kecil)
  - 4 backdrop jurus puncak `ui/battle/hanacaraka/aji_cutin_bg.png`, `kelir_gerhana.png`, `ui/battle/semburan_murka/cengkar_cutin_bg.png`, `kelir_cengkar.png`
- **Konfigurasi Import:** Mengubah `compress/mode=2` (`VRAM Compressed`) dan `compress/high_quality=true`, menutup Godot Editor dengan aman, lalu menjalankan `godot --import` (`176,76 detik`, `0` error import) menghasilkan 112 artefak `.bptc.ctex` (**160,01 MB**). Seluruh UI/HUD, kartu aksara, sprite karakter battle, & `map_frame.png` dipertahankan *Lossless*.
- **Dampak Terukur:** `cutscene_kain` Texture Mem **222,84 → 80,72 MB (-63,8%)**, `prolog` Texture Mem **168,18 → 74,66 MB (-55,6%)**, `battle_cengkar` **123,16 → 101,24 MB (-17,8%)**, `init_ms` scene dingin **-45,3% hingga -66,0%**, dan `soak` 3 siklus lebih cepat **~25%** dengan `0` orphan nodes & `0` artefak visual.


---

## 8. Eliminasi Stutter & Freeze Boss Ultimate (*Semburan Murka* — `dewata_cengkar`)
- **Akar Masalah Terukur (Profiling Langsung Vulkan `Forward+`):**
  1. **Badai `SCRIPT ERROR` (`~206 KB` stderr dalam 11 detik):** `_spawn_horizontal_ash()` & `_spawn_suction_wave()` pada `semburan_murka_cinematic.gd` memasukkan partikel sekunder `"kind": 3` tanpa key `"p2"`/`"rot2"` ke `VFXParticleLayer`, sehingga memicu crash tiap frame di `battle_vfx.gd:555` sepanjang Fase 1–2 (`0.2s..6.2s`).
  2. **Freeze `274,62 ms` saat Cut-In (`f=762` `74,98 ms` + `f=763` `199,64 ms`):** Rasterisasi FreeType *outline* label `"ꦱꦼꦩ꧀ꦧꦸꦫꦤ꧀ꦩꦸꦂꦏ"` (`font_size=54`, `outline_size=8`) dan `"SEMBURAN MURKA"` (`font_size=48`, `outline_size=10`) serta pembuatan 3 `GradientTexture2D` pada frame pertama cut-in.
  3. **7 Kompilasi Pipeline Vulkan (`dp=7`, hitch `49,82 ms` hingga `72,52 ms`):** Item *warmup* lama memakai `modulate.a = 0.004` + `z_index = -100` sehingga di-*cull* Godot 4.7 sebelum mengompilasi PSO shader (`BEAM_SHADER` & `ECLIPSE_FX_SHADER`).
- **Perubahan yang Diimplementasikan:**
  - `aji_saka/scripts/ui/semburan_murka_cinematic.gd`: Mengubah `"kind": 3` menjadi `"kind": 5` (`REG_ORB`) untuk partikel abu/suction; menambahkan `static var _h_fade_cache`, `static var _shared_add_mat`, `_sfx_pool` (4 `AudioStreamPlayer` terpakai ulang), serta `static func prewarm(stage_host, vfx, cutin_font, aksara_font, assets)` untuk mem-bake teks Aksara/Latin bergaris tepi, `BEAM_SHADER`, `ECLIPSE_FX_SHADER` di belakang `BackBufferCopy`, dan `GroundCrackNode` pada `z_index = -1` / `alpha = 1.0` saat inisialisasi; menyusutkan `void_rect` menjadi `Rect2(-380, -260, 2040, 1240)` serta menyembunyikan `_stage` + `_viewport_layer` selama jendela cut-in buram (`cengkar_cutin_bg.png`).
  - `aji_saka/scripts/ui/battle_vfx.gd`: Menambahkan dukungan `kind == 5` (`REG_ORB`) serta guard `if kind == 3 and it.has("p2"):` pada `VFXParticleLayer._draw()`, dan memperbarui `VFXShaderDriver.warmup()` ke posisi `Vector2(200, 200)`, ukuran `Vector2(16, 16)`, `modulate = Color.WHITE`, `z_index = -1`.
  - `aji_saka/scripts/shaders/cengkar_beam.gdshader`: Menambahkan `render_mode blend_add, unshaded;`, melakukan *vertex hoisting* pada `v_prog`, `v_head_x`, dan `v_time_phases`, serta memakai `discard;` untuk area awal kosong.
  - `aji_saka/scripts/battle_scene.gd`: Di `_deferred_prewarm()`, meneruskan `stage` ke `_vfx.warmup_shader_pools(stage)`, menunggu `_threaded_scripts` bersama `_threaded_reqs`, lalu memanggil `SemburanMurkaCinematic.prewarm(...)` dan memanaskan 5 stream SFX (`cengkar_claw_slam`, `cengkar_absorb_pulse`, `cengkar_roar_hush`, `cengkar_cutin_slash`, `cengkar_beam_blast`) ketika `has_dewata_boss`.
- **Dampak Terukur:** `0` script/shader error, kompilasi pipeline Vulkan saat ulti turun **`7 → 0` (`total_pipes=0`)**, `max_cpu_ms` turun **6,48 → 0,46 ms (-92,9%)**, freeze cut-in `274,62 ms` & hitch beam `72,52 ms` tereliminasi (`max_ft_ms` **199,64 → 22,26 ms** pada VSync 90 Hz / **23,32 ms** pada ~165 Hz), serta `0` orphan nodes tanpa mengurangi satu pun partikel maupun efek visual.
