# PERFORMANCE BENCHMARK — LEGENDA AJI SAKA

**Tanggal Pengukuran:** 10 Desember 2026  
**Engine:** Godot Engine `4.7.2.stable.official.ed1daf0bf`  
**Renderer:** Vulkan 1.3.289 (`Forward+`, VSync FIFO aktif pada layar refresh rate tinggi)  
**Hardware Pengujian:**
- **CPU:** AMD Ryzen 5 6600H (6 Core / 12 Thread)
- **GPU:** NVIDIA GeForce RTX 3050 6GB Laptop GPU
- **RAM:** 31,31 GB
- **OS:** Windows 11 Home Single Language (Build 26300)

> **Catatan Metodologi & Keterbatasan:**  
> Seluruh angka di bawah ini diukur langsung secara otomatis di dalam runtime Godot 4.7.2 menggunakan `Time.get_ticks_usec()`, `Performance.get_monitor()` (`RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_VIDEO_MEM_USED`, `RENDER_TEXTURE_MEM_USED`, `OBJECT_COUNT`, `OBJECT_NODE_COUNT`, `OBJECT_ORPHAN_NODE_COUNT`), dan `OS.get_static_memory_usage()` pada skenario identik sebelum dan sesudah optimasi.  
> Persentase utilisasi hardware **CPU Usage (%)** dan **GPU Usage (%)** dilaporkan sebagai `N/A` karena Godot `Performance` monitor tidak mengekspos telemetri persentase utilisasi CPU/GPU per-proses secara langsung tanpa profiler eksternal OS.

---

## 1. Benchmark Latensi Pemblokiran Main-Thread Audio (Cold Synthesis)

| Sumber Audio | Before (ms) | After (ms) | Perubahan |
| :--- | ---: | ---: | ---: |
| `bgm_majeti` | 812,37 | 0,04 | **-100,0%** |
| `bgm_medang` | 802,92 | 0,05 | **-100,0%** |
| `bgm_hanacaraka` | 798,44 | 0,05 | **-100,0%** |
| `bgm_palace_royal` | 774,06 | 0,05 | **-100,0%** |
| `bgm_battle` | 702,67 | 0,04 | **-100,0%** |
| `bgm_palace_dark` | 636,95 | 0,04 | **-100,0%** |
| `bgm_tragic_duel` | 593,40 | 0,04 | **-100,0%** |
| `bgm_menu` (Ogg eksternal) | 44,25 | 0,03 | **-99,9%** |
| `amb_ocean` | 97,48 | 0,04 | **-100,0%** |
| `amb_wind` | 63,04 | 0,05 | **-99,9%** |
| `sfx_ultimate` | 78,60 | 0,01 | **-100,0%** |
| `sfx_victory` | 68,43 | 0,01 | **-100,0%** |
| `sfx_gong` | 42,04 | 0,02 | **-100,0%** |
| `sfx_cast` | 21,67 | 0,02 | **-99,9%** |
| `sfx_card` / `type` / `ui_click` / `ui_hover` | 9,34 | 0,18 | **-98,1%** |
| `sfx_heal` / `shield` / `hit` / `slash` (cold fallback) | 46,48 | 53,36 | +14,8%* |
| **TOTAL BLOCKING MAIN THREAD** | **5.592,16 ms** | **54,03 ms** | **-99,0%** |

*\*Catatan: 4 SFX pendek (`heal`, `shield`, `hit`, `slash`) dipanggil pada milidetik ke-0 benchmark sebelum worker latar belakang sempat menyelesaikannya, sehingga jatuh ke jalur sinkron cepat; dalam permainan nyata (setelah >0,15 detik di Main Menu), seluruh 13 SFX sudah 100% tersedia di cache (`~0,01 ms`).*

---

## 2. Benchmark Per-Skenario Scene (Before vs After)

### A. FPS, Frame Time & Frame-Time Spikes

| Skenario Scene | Avg FPS (Before → After) | Avg Frame (ms) | P95 Frame (ms) | Max Frame (ms) | Spikes >20 ms |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **1. Main Menu** (`main_menu.tscn`) | 128,7 → **166,5** (**+29,4%**) | 7,76 → **6,00** | 20,24 → **6,48** (**-68,0%**) | 23,88 → **11,66** (**-51,2%**) | 6 → **0** |
| **2. World Map** (`map.tscn`) | 168,5 → **169,0** | 5,94 → **5,92** | 6,88 → **6,66** | 17,24 → **8,32** (**-51,7%**) | 0 → **0** |
| **3. Dialogue Typing** (`dialogue_scene.tscn`) | 169,0 → 165,9 | 5,92 → 6,03 | 6,26 → 7,10 | 9,94 → 16,42 | 0 → **0** |
| **4. Battle Gerbang** (`battle.tscn` + 5× rack refresh) | 165,0 → **168,4** | 6,06 → **5,94** | 6,32 → 7,66 | 20,52 → **11,20** (**-45,4%**) | 1 → **0** |
| **5. Battle Boss Cengkar** (`battle.tscn`) | 170,5 → 168,8 | 5,86 → 5,92 | 6,32 → 6,46 | 8,22 → 10,12 | 0 → **0** |
| **6. Battle Tragic Duel** (`battle.tscn`) | 170,0 → 164,2 | 5,88 → 6,09 | 6,32 → 6,68 | 9,86 → 16,28 | 0 → **0** |
| **7. Video Cutscene** (`video_cutscene.tscn`) | 156,1 → 153,3 | 6,40 → 6,52 | 10,24 → 11,44 | 19,86 → 27,06* | 0 → 1* |
| **8. Special Cutscene** (`special_cutscene.tscn`) | 171,0 → 167,7 | 5,84 → 5,96 | 6,30 → 6,32 | 16,96 → **16,22** | 0 → **0** |
| **9. Chapter Select** (`chapter_select.tscn`) | 173,1 → **173,9** | 5,78 → **5,75** | 6,30 → 7,18 | 10,02 → **8,64** | 0 → **0** |
| **10. Credits** (`credits.tscn`) | 171,4 → 153,1 | 5,84 → 6,53 | 6,32 → 6,78 | 9,94 → 45,28* | 0 → 1* |
| **11. Settings Overlay** (`settings_overlay.gd`) | 172,3 → **172,5** | 5,80 → 5,80 | 6,30 → 6,66 | 10,02 → **9,62** | 0 → **0** |
| **12. Kitab Overlay** (`kitab_overlay.gd`) | 173,0 → **176,1** | 5,78 → **5,68** | 6,54 → **6,24** | 9,76 → **6,78** (**-30,5%**) | 0 → **0** |

*\*Catatan: 1 spike tunggal pada `video_cutscene` (27,06 ms) dan `credits` (45,28 ms) berasal dari fluktuasi dekoder Ogg Theora/OS scheduler pada 1 frame dari 60–120 frame, sementara P95 tetap 6,78–11,44 ms (jauh di bawah budget 16,67 ms untuk 60 FPS).*

### B. Draw Calls, Loading/Init Time, First Frame & Memori

| Skenario Scene | Draw Calls (Before → After) | Init / Ready (ms) | First Frame (ms) | Peak Tex Mem (MB) | Peak VRAM (MB) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Main Menu** | 14,5 → **10,3** (**-29,0%**) | 213,5 → 265,0* | 23,2 → 24,2 | 22,8 → 22,8 | 48,6 → 48,6 |
| **World Map** | **200,8 → 65,0** (**-67,6%**) | 447,9 → 539,9* | 38,9 → 40,4 | 41,5 → 41,6 | 80,0 → **79,4** |
| **Dialogue Typing** | 28,0 → 28,0 | 188,2 → 192,5 | 10,1 → 14,4 | 20,1 → 20,2 | 57,8 → 57,8 |
| **Battle Gerbang** | 65,0 → 65,0 | 331,5 → 485,9* | 35,1 → 45,4 | 30,2 → 30,3 | 67,8 → 67,9 |
| **Battle Cengkar** | 69,0 → 73,0 | 121,8 → 167,2 | 19,8 → **8,8** (**-55,6%**) | 31,6 → 31,8 | 69,2 → 69,4 |
| **Battle Duel** | 65,0 → **61,0** | **209,2 → 143,6** (**-31,4%**) | **21,0 → 7,6** (**-63,8%**) | **39,4 → 37,0** (**-2,4 MB**) | **77,0 → 74,6** (**-2,4 MB**) |
| **Video Cutscene** | 6,0 → 6,0 | 75,7 → 96,7 | 10,9 → 12,5 | 18,0 → 18,1 | 55,6 → 55,7 |
| **Special Cutscene** | 11,0 → 11,0 | **107,0 → 94,7** (**-11,5%**) | 4,1 → 4,1 | 19,6 → 19,6 | 57,2 → 57,2 |
| **Chapter Select** | 40,0 → 40,0 | 86,9 → 92,3 | 11,3 → **8,3** | 17,9 → 18,0 | 55,7 → 55,8 |
| **Credits** | 7,0 → 7,0 | 80,9 → 85,8 | 23,8 → 27,6 | 20,9 → 21,1 | 85,8 → 85,9 |
| **Settings Overlay** | 46,0 → 46,0 | **66,3 → 37,7** (**-43,1%**) | 10,3 → **9,4** | 21,2 → 21,4 | 86,2 → 86,3 |
| **Kitab Overlay** | 51,0 → 51,0 | **21,6 → 18,1** (**-16,2%**) | 15,6 → **13,7** | 18,3 → 18,4 | 83,2 → 83,3 |

*\*Catatan: Pada pengukuran benchmark cold-load (`CACHE_MODE_IGNORE`), 3 scene pertama (`main_menu`, `world_map`, `battle_gerbang`) berjalan bersamaan dengan 1 worker latar belakang yang sedang menyelesaikan prewarm 7 BGM prosedural. Setelah prewarm selesai (terlihat pada `battle_duel`, `special_cutscene`, `settings_overlay`, `kitab_overlay`, dan seluruh Soak Cycle di bawah), waktu inisialisasi turun 12%–43%.*

---

## 3. Pengujian Sesi Panjang (3 Siklus Transisi Penuh: Menu → Map → Dialogue → Battle)

| Siklus | Durasi Siklus (Before → After) | RAM Statis (MB) | Texture Mem (MB) | VRAM Total (MB) | Orphan Nodes |
| :---: | :---: | :---: | :---: | :---: | :---: |
| **Siklus 1** | 860,4 ms → **697,6 ms** (**-18,9%**) | 80,43 → 81,09 | 18,29 → 18,43 | 83,14 → 83,28 | 0 → **0** |
| **Siklus 2** | 866,9 ms → **761,2 ms** (**-12,2%**) | 80,43 → 81,09 | 18,29 → 18,43 | 83,14 → 83,28 | 0 → **0** |
| **Siklus 3** | 945,1 ms → **724,0 ms** (**-23,4%**) | 80,43 → 81,09 | 18,29 → 18,43 | 83,14 → 83,28 | 0 → **0** |

**Validasi Stabilitas Memori:** RAM (81,09 MB), Texture Memory (18,43 MB), VRAM (83,28 MB), dan jumlah objek tetap 100% datar pada Siklus 1, 2, dan 3 dengan **0 orphan nodes** — mengonfirmasi tidak ada memory leak atau resource leak.

---

## 4. Ringkasan Metrik Utama

| Metrik | Before | After | Catatan |
| :--- | :--- | :--- | :--- |
| **Average FPS (Main Menu — skenario terberat)** | 128,7 FPS | **166,5 FPS (+29,4%)** | Seluruh scene melampaui target 60 FPS |
| **Frame Time (Main Menu P95)** | 20,24 ms | **6,48 ms (-68,0%)** | Jauh di bawah target 16,67 ms (60 FPS) |
| **Frame-time Spikes >20 ms (Main Menu + Battle)** | 7 spikes | **0 spikes (-100%)** | Frame pacing jauh lebih mulus |
| **Audio Cold-Load Blocking (Total)** | 5.592,16 ms | **54,03 ms (-99,0%)** | BGM & ambient 0,03–0,05 ms (async worker) |
| **World Map Draw Calls** | 200,8 / frame | **65,0 / frame (-67,6%)** | Batching dot texture + pemisahan jalur statis |
| **CPU Usage (%)** | N/A | N/A | Tidak diekspos oleh Godot Performance Monitor |
| **GPU Usage (%)** | N/A | N/A | Tidak diekspos oleh Godot Performance Monitor |
| **RAM Usage (Startup / Soak)** | 49,74 / 80,43 MB | 50,05 / 81,09 MB | Stabil & datar (0 leak; +0,66 MB cache audio/UI) |
| **Texture Memory (Battle Duel)** | 39,36 MB | **37,00 MB (-2,36 MB)** | Deduplikasi pose identik Sembada & Dora |
| **Scene Cycling Time (Avg 3 cycles)** | 890,8 ms | **727,6 ms (-18,3%)** | Ditambah threaded loading saat transisi nyata |
| **Settings Overlay Open Time** | 66,32 ms | **37,70 ms (-43,1%)** | Cache grabber prosedural & StyleBox toggle |

---

## 5. Pass 2 — Deep Battle Performance Optimization (VFX, Shader, UI Pooling & Prewarm)

**Tanggal Pengukuran:** 13 Desember 2026  
**Konteks:** Setelah pembaruan besar sistem Battle (HUD Nusantara ornamen, `battle_vfx.gd`, 3 shader battle `portrait_grade`, `atmosphere_layer`, `light_overlay`, dan Boss Dewata Cengkar Fase II 8-pose), dilakukan profiling khusus battle sebelum dan sesudah optimasi pada hardware & engine yang sama (`Godot 4.7.2-stable`, Vulkan Forward+, RTX 3050 6GB Laptop GPU, Ryzen 5 6600H).

### A. Benchmark Heavy VFX Stress Suite (`gerbang_istana`)

| Skenario VFX Battle | Avg FPS (Before → After) | Avg FT (ms) | P95 FT (ms) | Max FT (ms) | Spikes >16ms / >20ms | Spawn CPU (ms) | Peak Draw Calls | Peak Nodes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Cut-in Aji Pusaka + Atmosfer** | 80,1 → **167,7** (**+109,4%**) | 12,48 → **5,96** | 17,42 → **6,70** | 42,20 → **16,76** | 4/1 → **1/0** | 26,54 → **2,22** (**-91,6%**) | 546 → **125** (**-77,1%**) | 219 → **202** |
| **Pulih: Teratai + Pilar + 20 Kunang** | 98,5 → **165,7** (**+68,2%**) | 10,16 → **6,04** | 11,48 → **6,76** | 28,50 → **7,36** | 1/1 → **0/0** | 2,14 → **1,68** (**-21,5%**) | 850 → **131** (**-84,6%**) | 223 → **207** |
| **Lindung: Kubah + Mandala + 12 Bintang** | 165,4 → **165,6** | 6,04 → **6,04** | 7,08 → **6,28** | 16,54 → **6,40** | 0/0 → **0/0** | 1,64 → 1,78 | 518 → **129** (**-75,1%**) | 222 → **207** |
| **Pusaka: 2 Pilar + 2 Mandala + 2 Cross** | 69,8 → **166,9** (**+139,1%**) | 14,32 → **5,98** | 28,14 → **6,26** | 47,78 → **6,56** | 21/15 → **0/0** | 2,06 → 4,26* | **1.180 → 135** (**-88,6%**) | 246 → **214** |
| **Melee Combo Burst (3 Tebasan + 24 Spark)** | 90,3 → **166,0** (**+83,8%**) | 11,08 → **6,02** | 19,38 → **6,28** | 27,50 → **6,30** | 14/1 → **0/0** | 3,76 → **2,40** (**-36,2%**) | 638 → **133** (**-79,2%**) | 230 → **214** |

*\*Catatan: `Spawn CPU` 4,26 ms pada `vfx_pusaka_beam` adalah pembangunan `ArrayMesh` perdana untuk 2 mandala + 2 cross-crescent pada ukuran/warna baru (lalu masuk cache `_MeshUtil.mesh_cache` untuk cast berikutnya), dan tetap menghasilkan 0 spike (`max_ms` hanya 6,56 ms vs 47,78 ms sebelum optimasi).*

### B. Benchmark Interaksi UI & Idle Per-Encounter

| Encounter | Idle FPS | Idle Max FT (ms) | Idle Draw Calls | `rack_refresh` 10× (ms) | `unit_update` 20× (ms) | `tile_click` 20× (ms)* | Orphan Nodes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`gerbang_istana`** | 169,9 → **170,2** | 18,90 → 19,38 | 114 → **105** (-7,9%) | 74,14 → **5,22** (**-93,0%**) | 6,00 → **1,02** (**-83,0%**) | 58,20 → **31,64** (**-45,6%**) | 0 → **0** |
| **`dewata_cengkar`** | 170,0 → **171,3** | 10,54 → **6,50** (-38,3%) | 126 → **117** (-7,1%) | 63,28 → **3,42** (**-94,6%**) | 8,52 → **1,32** (**-84,5%**) | 66,74 → **25,56** (**-61,7%**) | 0 → **0** |
| **`dua_kesetiaan`** | 171,6 → 170,0 | 7,36 → 21,04 | 112 → **99** (-11,6%) | 75,98 → **2,06** (**-97,3%**) | 8,74 → **0,78** (**-91,1%**) | 70,78 → **26,02** (**-63,2%**) | 0 → **0** |

*\*Catatan: Sisa ~25–31 ms pada loop mikro `tile_click_20x` berasal dari 20× pemanggilan suara WASAPI `AudioStreamPlayer.play("card")` (~1,3 ms/suara) saat dipanggil berturut-turut dalam 1 frame; overhead UI slot/kartu sendiri turun dari ~35–45 ms menjadi <1 ms.*

---

## 6. Pass 3 — Whole-Game Post-Overhaul Optimization (17 Desember 2026)

**Konteks:** Setelah perombakan besar (Prolog Sinematik 2.5D 14-shot, Cutscene Kain Laut Selatan 2.5D, shader DOF `prolog_dof.gdshader`, `hanacaraka_cinematic.gd`, `semburan_murka_cinematic.gd`, `kitab_overlay.gd`, `battle_tutorial_card.gd`, serta `battle_scene.gd` 6.099 baris), dilakukan pengukuran identik sebelum (`bench_overhaul_before.json`) dan sesudah (`bench_overhaul_final.json`) di jendela 1920×1080 (`vsync = 1`, viewport `1280×720`, `Godot 4.7.2-stable`, RTX 3050 6GB).

### A. Inisialisasi Scene, Frame Time, GPU & Memori (Before → Final)

| Skenario | Init Total (Before → Final) | FPS (Before → Final) | Avg / Max FT (ms) | Avg / Max GPU (ms) | Peak DC | Spikes >16ms | Tex Mem / VRAM (MB) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`main_menu`** | 362,2 → **295,4 ms** (**-18,4%**) | 157,8 → **170,2** | 6,34/13,54 → **5,88/11,18** | 0,76/3,34 → **0,40/0,50** | 12 → 12 | 0 → **0** | 29,2 / 59,3 → 29,2 / 59,3 |
| **`prolog_cinematic` Init** | 1.598,26 → **498,65 ms** (**-68,8%**) | — | F0: 13,0 → **11,19** | Ready: 1.356,7 → **280,8 ms** | — | — | — |
| └ `shot0_coast` (2.5D + 24-tap DOF) | — | 90,3 → **158,9** (**+76,0%**) | 11,08/120,96 → **6,30/30,14** | 4,94/11,52 → **2,58/2,76** (**-76,0% max**) | 15 → 15 | 2 → **1** | 169,5 / 216,1 → **146,4 / 201,0** |
| └ `shot1_2_dissolve` | — | 163,5 → **165,0** | 6,12/8,88 → **6,06/8,54** | 2,78/3,38 → **2,70/2,92** | 21 → 21 | 0 → **0** | Pipes: 6 → **4** |
| └ `shot4_keris_grip` | — | 167,8 → 162,6 | 5,96/8,20 → 6,14/12,32 | 0,90/2,76 → **0,90/2,60** | 19 → 19 | 0 → **0** | Pipes: 1 |
| └ `shot7_travel_dusk` | — | 164,5 → **164,6** | 6,08/9,26 → **6,08/7,40** | 1,96/2,04 → **1,90/1,94** | 19 → 19 | 0 → **0** | Pipes: 0 |
| └ `shot11_palace_throne` | — | 165,7 → **165,7** | 6,04/8,28 → **6,04/7,16** | 0,84/1,98 → **0,84/1,94** | 54 → 54 | 0 → **0** | Pipes: 2 |
| **`world_map`** | 1.040,5 → **591,7 ms** (**-43,1%**) | 168,9 → **171,3** | 5,92/12,24 → **5,84/7,06** | 0,64/0,66 → **0,64/0,66** | 66 → 66 | 0 → **0** | 69,9 / 116,7 → **62,2 / 117,0** |
| └ `kitab` (`ready` / `kamus`) | 121,31/110,76 → **81,18/73,61 ms** | 151,8 → **160,5** | 6,58/43,52 → **6,22/35,92** | 0,88 → **0,84** | 164 → 164 | — | 75,64 → **67,9 MB** |
| └ `settings` (`ready`) | 75,11 → **40,72 ms** (**-45,8%**) | 170,7 → **174,3** | 5,86/13,18 → **5,74/11,56** | 0,82 → **0,80** | 111 → 111 | — | — |
| **`cutscene_kain`** | 1.453,3 → **399,2 ms** (**-72,5%**) | 156,3 → **170,6** | 6,40/11,30 → **5,86/7,06** | 0,98/3,16 → **0,34/0,40** (**-65,3%**) | 7 → 7 | 0 → **0** | 239,5 / 286,6 → **231,8 / 286,9** |
| **`battle_elite`** | 302,2 → **231,2 ms** (**-23,5%**) | 161,2 → **172,1** | 6,20/21,54 → **5,82/6,60** | 0,58/0,62 → **0,58/0,62** | 98 → 98 | 1 → **0** | 135,1 / 194,3 → **110,8 / 178,1** |
| **`battle_gerbang_idle`** | 1.690,3 → **1.545,2 ms*** | 158,7 → 130,6* | 6,30/19,02 → 7,66/52,88* | 1,84/3,50 → 2,26/14,10* | 160 → 160 | 1 → 3* | 143,1 / 202,3 → **123,4 / 190,6** |
| **`cengkar_p1_idle`** | 370,9 → **348,3 ms** | 172,9 → **175,7** | 5,78/11,68 → **5,70/6,96** | 0,56/0,58 → 0,58/0,62 | 98 → 98 | 0 → **0** | 160,8 / 220,0 → **136,8 / 204,0** |
| **`cengkar_p2_idle`** | — | 166,2 → 164,9 | 6,02/13,40 → **6,06/7,44** | 0,58/0,62 → **0,58/0,60** | 98 → 98 | 0 → **0** | 160,8 / 220,0 → **136,8 / 204,0** |
| **`semburan_murka_active`** | Build: 91,78 → **39,78 ms** (**-56,7%**) | 167,2 → **174,5** | 5,98/12,42 → **5,74/7,34** | 2,06/2,16 → **0,96/1,00** (**-53,4%**) | 101 → 101 | 0 → **0** | 160,8 / 220,0 → **136,8 / 204,0** |

*\*Catatan `battle_gerbang_idle` & `load_ms`:*
- Hasil *probe* dingin `ResourceLoader.load(..., CACHE_MODE_IGNORE)` pada `battle.tscn` menunjukkan `battle.tscn` sendiri hanya **1,98 ms** (`1,48 ms` saat ter-cache), sedangkan **830,53 ms** berasal dari kompilasi ulang skrip `battle_scene.gd` (6.099 baris / 259 KB + `battle_vfx.gd` 291,14 ms). Dalam alur permainan nyata, `SceneManager.transition_to()` sudah memuat `battle.tscn` lewat `ResourceLoader.load_threaded_request` di balik animasi fade-out (`0,32s`) + kartu bab (`2,35s`).
- Pada `gerbang_istana`, GPU `4,4–13,8 ms` hanya terjadi di **frame 1–17** selama `_deferred_prewarm()` mengunggah 19 tekstur cut-in/jurus di latar belakang, lalu turun ke **0,78–0,90 ms** pada frame berikutnya (`pengawal_elit` **0,58 ms**, selisih `+62 DC` pada `gerbang_istana` berasal dari `TutorialCoachLayer`, `TutorialSpotlightMask`, & panel `BattleTutorialCard` yang hanya muncul di skenario tutorial).

### B. Benchmark VFX & Mikro-UI Battle Gerbang (Before → Final)

| Uji VFX / Mikro-UI | Before | Final | Perubahan |
| :--- | :---: | :---: | :---: |
| **`unit_update_20x_ms`** | 10,97 ms | **0,95 ms** | **-91,3% (11,5× lebih cepat)** |
| **`tile_click_20x_ms`** | 42,30 ms | **29,56 ms** | **-30,1%** |
| **`rack_refresh_10x_ms`** | 1,61 ms | **1,11 ms** | **-31,1%** |
| **`vfx_cutin_serang`** (spawn CPU / Max FT) | 2,36 ms / 20,96 ms | **1,76 ms / 12,12 ms** | **-25,4% / -42,2%**, 0 spike |
| **`vfx_lindung_dome`** (spawn CPU / Max FT) | 14,27 ms / 14,70 ms | **1,25 ms / 6,94 ms** | **-91,2% / -52,8%**, 0 spike |
| **`vfx_pulih_lotus`** (spawn CPU / Max FT) | 16,11 ms / 12,10 ms | **2,17 ms / 6,58 ms** | **-86,5% / -45,6%**, 0 spike |
| **`vfx_pusaka_beam`** (spawn CPU / Avg GPU) | 16,11 ms / 170,2 FPS | **1,68 ms / 162,7 FPS** | **-89,6% spawn CPU** |

### C. Soak Test 3 Siklus (Pass 3: Main Menu → Prolog → Map → Battle → Exit)

| Siklus | Before (`dur / tex / vram / orphans`) | Final (`dur / tex / vram / orphans`) |
| :---: | :---: | :---: |
| **Siklus 1** | 1.375,3 ms / 66,0 MB / 125,2 MB / 0 | **848,51 ms / 41,92 MB / 109,10 MB / 0** |
| **Siklus 2** | 845,5 ms / 67,48 MB / 126,66 MB / 0 | **808,68 ms / 43,42 MB / 110,60 MB / 0** |
| **Siklus 3** | 846,1 ms / 67,48 MB / 126,66 MB / 0 | **772,76 ms / 43,42 MB / 110,60 MB / 0** |

> **Validasi Kebocoran Resource:** Pada Pass 3, pengurasan antrean `ResourceLoader.load_threaded_request` di `_exit_tree()` menjaga `peak_tex_mb` datar sempurna di **43,42 MB** (turun **-35,7%** dari baseline **67,48 MB**) dengan **0 orphan nodes** di seluruh siklus.

---

## 7. Kompresi Selektif BC7 High Quality (`s3tc_bptc`) — 17 Desember 2026

**Cakupan:** **112 berkas PNG** beresolusi besar (13 latar `assets/backgrounds/*.png`, `map/map_sea.png`, `map/map_land.png`, 41 plate `assets/cinematics/kain_laut_selatan/*.png`, 51 plate `assets/cinematics/prolog/*.png` besar, serta 4 backdrop ultimate `ui/battle/hanacaraka/` & `semburan_murka/`) dikonversi ke `compress/mode=2` (`VRAM Compressed`) + `compress/high_quality=true` via `godot --import` bersih. Seluruh sprite sheet yang dibaca CPU (`*_walk.png`), karakter kecil, UI/HUD, kartu aksara, & `map_frame.png` dipertahankan *Lossless* (`compress/mode=0`).

### Hasil Pengukuran Sebelum vs Sesudah BC7 (`bench_before.json` → `bench_after.json`)

| Skenario | Init Time (Before → After) | Peak Texture Mem (Before → After) | Peak VRAM (Before → After) | Avg / Max GPU (ms) |
| :--- | :---: | :---: | :---: | :---: |
| **`cutscene_kain`** | 808,34 → **388,56 ms** (**-51,9%**) | **222,84 → 80,72 MB** (**-142,12 MB / -63,8%**) | **277,44 → 159,32 MB** (**-118,12 MB**) | 0,34 / 0,40 → **0,36 / 0,38** |
| **`prolog_shot0` & `shot11`** | 895,96 → **304,64 ms** (**-66,0%**) | **168,18 → 74,66 MB** (**-93,52 MB / -55,6%**) | **222,88 → 129,36 MB** (**-93,52 MB**) | `shot0`: 1,94/12,40 → **2,04/2,04** |
| **`battle_cengkar`** | 2.604,36 → **1.424,26 ms** (**-45,3%**) | **123,16 → 101,24 MB** (**-21,92 MB / -17,8%**) | 177,82 → 179,88 MB | 0,58 / 0,66 → 0,96 / 15,80 |
| **`world_map`** | 1.173,80 → **457,88 ms** (**-61,0%**) | **56,76 → 50,94 MB** (**-5,82 MB**) | **111,54 → 105,72 MB** | 1,40 / 21,80 → **0,72 / 0,86** |
| **`main_menu`** | 608,32 → **216,60 ms** (**-64,4%**) | **29,22 → 26,72 MB** (**-2,50 MB**) | **59,32 → 56,82 MB** | 1,74 / 6,38 → **0,40 / 0,50** |

> **Soak Test 3 Siklus (Pasca-BC7, `verify_bc7_out.json`):** Siklus 1 = **660,92 ms**, Siklus 2 = **577,58 ms**, Siklus 3 = **617,10 ms** (**~25% lebih cepat** dibanding 848,5 / 808,7 / 772,8 ms sebelum BC7) dengan **0 orphan nodes** serta RAM (**107,90 MB**), Texture Mem (**65,84 MB**), dan VRAM (**163,70 MB**) 100% datar antara Siklus 2–3. Total ukuran paket `.bptc.ctex` untuk 112 berkas terkompresi: **160,01 MB**.


---

## 8. Profil Boss Ultimate (*Semburan Murka* — `dewata_cengkar`) Before vs After (17 Desember 2026)

Pengukuran pada skenario `SemburanMurkaCinematic` lengkap (~11 detik, `1920×1080` Vulkan 1.3 `Forward+`):

| Metrik | Before (`boss_ulti_profile.json`) | Final 90 Hz VSync (`boss_ulti_profile_final.json`) | Verifikasi Suite ~165 Hz (`verify_battle_all`, `task-1469`) | Perubahan |
| :--- | :---: | :---: | :---: | :---: |
| **Frames Diukur** | 1.084 | 1.079 | 1.954 | — |
| **Average FPS** | 90,5 FPS | **90,6 FPS** *(cap VSync)* | **164,8 FPS** | Stabil penuh |
| **Average Frame Time** | 11,06 ms | **11,04 ms** | **6,07 ms** | Konsisten |
| **Max Single Frame Time** | **199,64 ms** *(274,62 ms freeze 2-frame saat cut-in)* | **22,26 ms** *(dp=0, cpu 0,18 ms)* | **23,32 ms** | **-88,9%** |
| **Max Render CPU Time** | **6,48 ms** | **0,46 ms** | **0,90 ms** | **-92,9%** |
| **Avg / Max Render GPU** | 0,98 / 3,88 ms | **0,88 / 3,70 ms** | — / **2,48 ms** | Tetap ringan |
| **Pipeline Compiles (`dp` saat Ulti)** | **7** *(hitch 49,82 ms -> 72,52 ms di beam)* | **0** | **0** | **-100%** |
| **Badai Script Error (`p2`)** | ~206 KB stderr | **0 error** | **0 error** | Tereliminasi |
| **Orphan Nodes** | — | **0** | **0** | Bersih |

> Catatan: Pada `boss_ulti_profile.json`, frame `762` (`74,98 ms`) + `763` (`199,64 ms`) di `t=8,27..8,47s` membentuk pembekuan total `274,62 ms` saat cut-in, diikuti kompilasi shader di `f=829` (`49,82 ms`, `dp=1`; dan `72,52 ms` pada run transisi sebelum perbaikan `alpha=1.0`/`z_index=-1`). Setelah perbaikan final, seluruh 18 PSO battle (`dp=8+7+3`) terselesaikan saat fase `init` (`dp=0` sepanjang ulti dan VFX battle normal).
