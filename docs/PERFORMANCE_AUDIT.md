# PERFORMANCE AUDIT — LEGENDA AJI SAKA

**Tanggal Audit:** 10 Desember 2026  
**Engine Terverifikasi:** Godot Engine `4.7.2.stable.official.ed1daf0bf` (via Godot MCP `get_godot_version`)  
**Workspace Proyek:** `c:/Users/muham/OneDrive/Documents/Kuliah/aji_saka_prototype_v14/aji_saka`  
**Renderer Aktif:** Vulkan 1.3.289 (`Forward+`)  
**Spesifikasi Perangkat Pengujian:**
- **CPU:** AMD Ryzen 5 6600H with Radeon Graphics (6 Core / 12 Thread)
- **GPU:** NVIDIA GeForce RTX 3050 6GB Laptop GPU
- **RAM:** 31,31 GB
- **OS:** Windows 11 Home Single Language (Build 26300)

---

## 1. Verifikasi Keamanan Workspace & Inventaris Awal

- Workspace aktif terverifikasi sebagai proyek **Legenda Aji Saka** (`aji_saka/project.godot`). Tidak ada perubahan pada proyek lain di luar workspace.
- Repository Git belum diinisialisasi; salinan cadangan penuh untuk `project.godot`, `scripts/`, dan `scenes/` dibuat di direktori scratch sebelum modifikasi dilakukan.
- **Struktur Proyek (`get_project_info`):**
  - **Scene (`.tscn`):** 8 file (`main_menu`, `chapter_select`, `credits`, `map`, `battle`, `dialogue_scene`, `special_cutscene`, `video_cutscene`)
  - **Script (`.gd`):** 22 file (5 autoload: `AudioManager`, `SaveManager`, `QuestManager`, `Game`, `SceneManager`)
  - **Aset PNG:** 113 file (23,86 MB di disk; 121,24 MB bila seluruhnya dimuat tak terkompresi RGBA8 ke VRAM)
  - **Aset Audio/Video/Lain:** `bgm_menu.ogg` (4,01 MB), `bg_menu_candi.ogv` (3,32 MB), `prolog_ajisaka.ogv` (53,46 MB), `bg_hutan.jpg` (0,13 MB)

---

## 2. Temuan Audit Menyeluruh (Sebelum Optimasi)

### A. Audio & CPU Main-Thread Bottleneck (KRITIS — P0)
- `scripts/managers/audio_manager.gd` melakukan sintesis WAV prosedural (Gamelan Pelog/Slendro, ambient angin/laut, dan 13 SFX) **secara sinkron di main thread** saat pertama kali dipanggil.
- Setiap BGM berdurasi 6–8 detik @ 22.050 Hz (= 132.300–176.400 sampel) menjalankan ratusan ribu pemanggilan `sin()` dan `exp()` di GDScript murni, plus konversi bit-shift manual per sampel.
- **Bukti Pengukuran Baseline:** Total pemblokiran main thread mencapai **5.592,16 ms (5,59 detik)**, dengan setiap tema BGM membekukan layar selama **593–812 ms** (`bgm_majeti`: 812,37 ms; `bgm_medang`: 802,92 ms; `bgm_hanacaraka`: 798,44 ms; `bgm_battle`: 702,67 ms), `amb_ocean`: 97,48 ms, `sfx_ultimate`: 78,60 ms, `sfx_victory`: 68,43 ms, `sfx_gong`: 42,04 ms.

### B. Rendering & Draw-Call Bottleneck — World Map (TINGGI — P1)
- `scenes/map.tscn` (`scripts/map_scene.gd` & `scripts/map_node.gd`) mencatat **200,8 draw calls/frame** dan `total_init_ms = 447,93 ms` (dengan `first_frame_ms = 38,85 ms` dan `peak_tex_mb = 41,54 MB`).
- **Penyebab Teridentifikasi:**
  1. `_path_layer.queue_redraw()` dipanggil **setiap frame** di `_process()`, menggambar ulang seluruh 6 rute (termasuk 5 rute yang 100% statis) dengan ~150+ pemanggilan `draw_circle()` yang memecah batch 2D.
  2. Seluruh 7 `MapNode` menjalankan `_process()` setiap frame dan memanggil `_beacon.queue_redraw()` bahkan pada node statis (`is_selected`).
  3. 2 shader (`SEA_SHIMMER_SHADER`, `SUN_GLAZE_SHADER`) dikompilasi dari raw string melalui `Shader.new()` setiap kali scene peta dibuka.
  4. `backdrop` (`ColorRect` 1280×720) selalu dirender di bawah `sea` yang buram (100% overdraw).
  5. `map_node.gd` mengalokasikan `StyleBoxFlat.new()` baru berulang kali setiap `_apply_visuals()`.

### C. Frame Pacing Spikes & GPU Overdraw — Main Menu (TINGGI — P2)
- `scenes/menus/main_menu.tscn` merupakan scene dengan FPS terendah di baseline (**128,7 FPS**, `avg_frame_ms = 7,76 ms`) dan satu-satunya scene dengan lonjakan frame-time berulang (**6 spike > 20 ms**, `p95 = 20,24 ms`, `max = 23,88 ms`).
- **Penyebab Teridentifikasi:**
  1. `_process()` memanggil `add_theme_color_override("font_color", ...)` pada seluruh 5–6 tombol menu **setiap frame** meski dalam kondisi idle, menginvalidasi cache tema & memaksa redraw label ~360+ kali/detik.
  2. `poster_rect` (1280×720) tetap visible di bawah `_bg_video` (1280×720) setelah video berjalan (100% overdraw).
  3. 4 shader (`HERO_BLEND_SHADER`, `SHADOW_BLUR_SHADER`, `SUNBEAM_SHADER`, `LOGO_SHEEN_SHADER`) dikompilasi dari string di `_ready()` setiap kunjungan.
  4. `SHADOW_BLUR_SHADER` melakukan 9 texture fetch/piksel; `HERO_BLEND_SHADER` menghitung `normalize()` per piksel; `SUNBEAM_SHADER` mengevaluasi `pow(x, 2.2)` & `atan()` pada seluruh 921.600 piksel; `LOGO_SHEEN_SHADER` tetap aktif selama jeda 8,5 detik saat sheen tidak berjalan.
  5. `_build_menu_buttons()` memanggil `has_valid_save()` lalu `get_save_summary()`, menyebabkan file save dibaca & di-parse JSON 2 kali berturut-turut.

### D. Combat System & Alokasi Resource Mid-Combat (TINGGI — P3)
- `scripts/battle_scene.gd` mencatat `battle_duel ready_ms = 207,35 ms`, `peak_tex_mb = 39,36 MB`, `battle_gerbang max_frame_ms = 20,52 ms`.
- **Penyebab Teridentifikasi:**
  1. `_make_tile()` memasang node `glow` + **infinite looping `Tween`** pada seluruh kartu rak & slot (hingga 13 tween aktif bersamaan) meski `gl.visible == false` (di luar tutorial!).
  2. `_orb()` membuat `Gradient.new()`, `GradientTexture2D` 128×128 (CPU rasterization + GPU upload), dan `CanvasItemMaterial.new()` baru di setiap orb/trail/ring saat jurus `_keris_throw`, `_wayang_charge`, `_energy_drop`, dan `_spear_throw` berjalan.
  3. Duplikasi tekstur identik (MD5 sama) dimuat ganda ke VRAM: `dora/atk2a.png == dora/heal.png`, `sembada/charge.png == sembada/hit.png`, serta `portrait.png == talk0.png` (Aji, Dora, Sembada).
  4. `_possible_words()` memanggil `Aksara.parse(w)` dengan pemotongan string berulang pada seluruh 35 kata setiap refresh rak/slot.
  5. Alokasi 5 `StyleBox` baru per tombol pada setiap `_refresh_rack()` / `_refresh_slots()`.

### E. Dialogue, Cutscene, Overlays & Shared Resources (MENENGAH — P4/P5)
- `scripts/dialogue/dialogue_scene.gd`: di `_process()`, memanggil `CharacterDB.get_portrait_path()` (yang memanggil `ResourceLoader.exists()`) + `load(p)` + `.texture = ...` **setiap frame** saat mengetik (~169×/detik) meski animasi mulut hanya berubah tiap 0,12 detik; serta tetap memproses `_process()` saat idle. Hal serupa ditemukan di `scripts/dialog.gd`.
- `scripts/dialogue/special_cutscene.gd`: menggunakan polling loop `while not _click_received: await get_tree().process_frame` setiap frame saat menunggu klik pemain.
- `scripts/dialogue/video_cutscene.gd`: menulis ulang transform/modulate tombol & progress bar setiap frame meski HUD tersembunyi.
- `scripts/ui/settings_overlay.gd` (`ready_ms = 66,32 ms`): membuat 2 `ImageTexture` 26×26 piksel-demi-piksel (1.352 `set_pixel`) setiap overlay dibuka, serta mengalokasikan 2 `StyleBoxFlat` di dalam `_draw_gold_toggle()`.
- `scripts/ui/ui_theme.gd` & `scripts/game.gd`: membuat `Theme.new()`, vignette `GradientTexture2D`, particle orb `GradientTexture2D`, dan 5 `StyleBox` tombol baru di setiap scene/overlay tanpa caching.
- `scripts/managers/scene_manager.gd`: memuat scene secara sinkron (`change_scene_to_file`) setelah fade-out selesai, bukan memanfaatkan waktu fade-out & kartu judul untuk threaded preloading.

### F. Audit Memori & Aset Tekstur
- Seluruh 113 PNG di `assets/` saat ini diimpor dengan `compress/mode=0` (Lossless tidak terkompresi di VRAM) dan `mipmaps/generate=false`, termasuk 3 tekstur peta 1920×1080 (`map_sea.png`, `map_land.png`, `map_frame.png` = 23,73 MB VRAM).
- Ditemukan 6 pasang file PNG identik (MD5 100% sama) dan 5 aset kecil tidak terpakai (`dora/guard.png`, `map/jalur_*.png`, `map/persimpangan.png`, total ~85,5 KB) — sesuai kebijakan keamanan aset, file asli tidak dihapus melainkan di-deduplikasi pada pemuatan runtime.
- Pengujian siklus 3 putaran (Menu -> Map -> Dialogue -> Battle) menunjukkan **0 orphan nodes** dan penggunaan RAM stabil (bebas memory leak).

---

## 3. Matriks Prioritas Perbaikan

| Prioritas | Area | Dampak | Risiko | Status |
| :--- | :--- | :--- | :--- | :--- |
| **P0** | AudioManager Async Serial Worker + Fast Recurrence DSP | Sangat Tinggi (-5,5 detik blocking) | Rendah | Diimplementasikan |
| **P1** | World Map Path Splitting/Batching, MapNode Idle Culling & Preloaded Shaders | Tinggi (-67,6% draw calls) | Rendah | Diimplementasikan |
| **P2** | Main Menu Label Dirty-Check, Poster Overdraw Removal & Shader Optimization | Tinggi (+29% FPS, 0 spike >20ms) | Rendah | Diimplementasikan |
| **P3** | Battle VFX Texture/Material Pooling, Pose Deduplication, Aksara Cache, Tween Fix | Tinggi (-31% init duel, -2,4 MB VRAM) | Rendah | Diimplementasikan |
| **P4** | Dialogue Lip-Sync Guard, `CharacterDB` Cache, Signal-based Cutscene Wait | Menengah | Sangat Rendah | Diimplementasikan |
| **P5** | Shared `UITheme`/`Game` Caches, `SettingsOverlay` Cache, `SceneManager` Threaded Load | Menengah (-43% open overlay, -18% soak) | Sangat Rendah | Diimplementasikan |
| **P6** | Re-import Tekstur Besar ke VRAM Compressed (BC7) via Godot Editor | Tinggi (VRAM) | Rendah | Rekomendasi Editor (CLI headless tidak di PATH) |
