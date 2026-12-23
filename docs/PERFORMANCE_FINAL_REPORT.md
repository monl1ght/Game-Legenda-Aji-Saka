# PERFORMANCE FINAL REPORT — LEGENDA AJI SAKA

**Tanggal Penyelesaian:** 10 Desember 2026  
**Tim:** Senior Game Performance Engineering (Audit, Optimasi, Profiling & Validasi)  
**Engine:** Godot Engine `4.7.2.stable.official.ed1daf0bf` | **Target Platform:** Windows PC (Vulkan Forward+)

---

## 1. Ringkasan Eksekutif

Optimasi performa berbasis bukti (*evidence-based*) telah selesai dilaksanakan pada seluruh sistem proyek **Legenda Aji Saka** tanpa mengorbankan kualitas visual *Javanese Vintage Fantasy*, animasi sinematis, audio Gamelan, maupun perilaku gameplay.

### Pencapaian Utama Terukur

1. **Eliminasi Freeze Audio Main-Thread (-99,0%):**
   - Pemblokiran main thread akibat sintesis audio prosedural turun dari **5.592,16 ms menjadi 54,03 ms**.
   - Setiap transisi BGM baru (sebelumnya membekukan layar **593–812 ms**) kini selesai di main thread dalam **0,03–0,05 ms** melalui 1 worker serial berprioritas pada `WorkerThreadPool` dan optimasi DSP rekurensi.
2. **Stabilitas & Kelancaran Main Menu (+29,4% FPS, 0 Spike):**
   - Average FPS meningkat dari **128,7 FPS → 166,5 FPS**.
   - P95 frame time turun **68,0%** (**20,24 ms → 6,48 ms**) dan Max frame time turun **51,2%** (**23,88 ms → 11,66 ms**).
   - Lonjakan frame >20 ms turun dari **6 → 0**, draw calls turun **29,0%** (**14,5 → 10,3**).
3. **Pengurangan Beban Render World Map (-67,6% Draw Calls):**
   - Rata-rata draw calls turun drastis dari **200,8 → 65,0 draw calls/frame** melalui pemisahan jalur statis/aktif, batching titik rute berbasis tekstur tunggal, serta penonaktifan `_process` pada `MapNode` idle.
   - Max frame time World Map turun **51,7%** (**17,24 ms → 8,32 ms**).
4. **Combat, Overlays & Transisi Scene Lebih Responsif:**
   - **Battle Duel (`dua_kesetiaan`):** Init turun **31,4%** (209,2 → 143,6 ms), first-frame turun **63,8%** (21,0 → 7,6 ms), Texture VRAM turun **2,4 MB** via deduplikasi pose identik.
   - **Battle Tutorial (`gerbang_istana`):** Max frame turun **45,4%** (20,52 → 11,20 ms), spikes >20 ms turun **1 → 0**, dan seluruh 13 tween glow tersembunyi + pembuatan tekstur orb GPU di tengah animasi telah dihilangkan.
   - **Settings Overlay:** Waktu buka turun **43,1%** (66,3 → 37,7 ms).
   - **Scene Transition Soak Test (3 siklus penuh):** Durasi siklus turun **18,3%** rata-rata (890,8 → 727,6 ms), didukung `ResourceLoader.load_threaded_request` di `SceneManager`, dengan **0 orphan nodes** dan RAM/VRAM 100% datar (zero memory leak).
5. **Validasi Kualitas & Regresi (100% Lolos):**
   - **19/19** pengujian regresi fungsional lolos.
   - **0 error** dan **0 warning** pada clean runtime boot Godot 4.7.2.
6. **Pass 2 — Deep Battle Performance Optimization (Zero Visual Compromise, 13 Desember 2026):**
   - **Draw Calls VFX Berat Turun 75,1%–88,6%:** `vfx_pusaka_beam` **1.180 → 135 DC**, `vfx_pulih_lotus` **850 → 131 DC**, `vfx_melee_combo_burst` **638 → 133 DC**, `vfx_cutin_serang` **546 → 125 DC**, `vfx_lindung_dome` **518 → 129 DC** melalui `VFXParticleLayer` (atlas 512×256 di `WorkerThreadPool`), `ArrayMesh` single-draw-call + cache terbatas, dan pilar Gaussian 2-quad.
   - **FPS Jurus Berat Melonjak Hingga +139,1% & 0 Spike >20 ms:** `vfx_pusaka_beam` **69,8 → 166,9 FPS** (max frame **47,78 → 6,56 ms**, spikes >16 ms **21 → 0**), `vfx_cutin_serang` **80,1 → 167,7 FPS** (spawn CPU **26,54 → 2,22 ms, -91,6%**), `vfx_melee_combo_burst` **90,3 → 166,0 FPS** (spikes >16 ms **14 → 0**), `vfx_pulih_lotus` **98,5 → 165,7 FPS** (max frame **28,50 → 7,36 ms**).
   - **Responsivitas UI Battle (Zero Node Churn):** Permanent pooling untuk 5 slot Sabda, 8 kartu rak, 3 tab cepat, dan 4 pip unit menurunkan `rack_refresh_10x` **93,0%–97,3%** (63–76 ms → 2,06–5,22 ms) dan `unit_update_20x` **83,0%–91,1%** (6,0–8,74 ms → 0,78–1,32 ms).
   - **Shader Battle & Memori Bersih:** Trigonometri & fase waktu `light_overlay.gdshader` dan `atmosphere_layer.gdshader` dipindahkan ke `vertex()` dengan early-culling di `fragment()`; seluruh referensi tekstur prewarm dibersihkan penuh di `_exit_tree()`.
   - **Regresi Battle 100% Lolos:** **27/27** pengujian regresi battle lolos, **0 orphan nodes**, **0 error**, dan **0 warning** pada seluruh script & shader battle.

7. **Pass 3 — Whole-Game Post-Overhaul Optimization (Zero Visual Compromise, 17 Desember 2026):**
   - **Percepatan Init Scene & Penghapusan Stutter Streaming (Async + Lazy Load):**
     - Init `cutscene_kain` turun **72,5%** (1.453,3 → **399,2 ms**), `prolog_cinematic` turun **68,8%** (1.598,3 → **498,7 ms**), `world_map` turun **43,1%** (1.040,5 → **591,7 ms**), `main_menu` turun **18,4%** (362,2 → **295,4 ms**), dan `battle_elite` turun **23,5%** (302,2 → **231,2 ms**).
     - `ResourceLoader.load_threaded_request` yang belum diambil kini dikuras tuntas di `_exit_tree()` (`prolog_cinematic`, `special_cutscene`, `battle_scene`), menurunkan peak Texture Memory soak 3 siklus sebesar **-35,7%** (**67,48 → 43,42 MB**) dengan tren 100% datar dan **0 orphan nodes**.
   - **Optimasi Shader GPU 2.5D & Climax Boss:**
     - Beban GPU `prolog_cinematic` `shot0_coast` turun hingga **-48% rata-rata / -76% puncak** (4,94/11,52 → **2,58/2,76 ms**, FPS naik **90,3 → 158,9 FPS**), GPU `cutscene_kain` turun **-65,3%** (0,98 → **0,34 ms**), dan GPU `semburan_murka_active` turun **-53,4%** (2,06 → **0,96 ms**, build time **91,78 → 39,78 ms**).
     - 3 shader inline di `battle_vfx.gd` diekstrak ke `.gdshader` preloaded (`vfx_gold_flow_add`, `vfx_gold_flow_mix`, `vfx_climax_screen`) dan 12 shader mendapat vertex-hoisting, tabel konstan Vogel Disk, atau early `discard`.
   - **VFX Pooling, Kitab & UI Battle:**
     - `VFXShaderDriver` mem-pool `ColorRect`+`ShaderMaterial` dan menyatukan tween ke 1 `_process()`: spawn CPU `lindung_dome` turun **-91,2%** (14,27 → **1,25 ms**), `pusaka_beam` turun **-89,6%** (16,11 → **1,68 ms**), `pulih_lotus` turun **-86,5%** (16,11 → **2,17 ms**).
     - `unit_update_20x` di `battle_scene.gd` turun **-91,3%** (10,97 → **0,95 ms**), `kitab ready` turun **-33,1%** (121,31 → **81,18 ms**), `settings ready` turun **-45,8%** (75,11 → **40,72 ms**).
   - **Validasi Regresi & Kesetaraan Visual Pass 3:** **16/16** pengujian regresi seluruh game lolos (`0` orphan nodes), inspeksi langsung 5 tangkapan layar 1920×1080 membuktikan tampilan visual identik 100%, dan clean boot via Godot MCP melaporkan `Errors: []`.
8. **Kompresi Selektif VRAM BC7 High Quality (`s3tc_bptc`, 17 Desember 2026):**
   - **112 berkas PNG** latar & plate sinematik besar dikonversi ke `compress/mode=2` (`VRAM Compressed` / BC7) + `compress/high_quality=true` via `godot --import` (`176,8 detik`, 0 error import), dengan seluruh UI/HUD, kartu aksara, sprite karakter kecil, `map_frame.png`, serta `acting/*_walk.png` tetap *Lossless* (`compress/mode=0`).
   - **Penghematan Texture Memory & Waktu Muat Signifikan:** `cutscene_kain` Texture Mem turun **-63,8%** (`222,84 → 80,72 MB`, VRAM `-118,12 MB`), `prolog` turun **-55,6%** (`168,18 → 74,66 MB`, VRAM `-93,52 MB`), `battle_cengkar` turun **-17,8%** (`123,16 → 101,24 MB`), serta waktu init dingin turun **-45,3% hingga -66,0%** (`prolog` 896 → 305 ms, `world_map` 1.174 → 458 ms, `cutscene_kain` 808 → 389 ms, `battle_cengkar` 2.604 → 1.424 ms).
   - **Validasi Pasca-BC7:** **16/16** skenario regresi lulus dengan **0 orphan nodes**, inspeksi visual 1920×1080 membuktikan kejernihan gambar tetap terjaga (`prolog_shot11` PSNR `36,92 dB` / MAE `0,80/255`), dan uji *soak* 3 siklus mencatat memori datar tanpa *leak*.
9. **Stutter & Freeze Boss Ultimate *Semburan Murka* Teratasi Penuh Tanpa Pengurangan Visual (17 Desember 2026):**
   - Memperbaiki badai `SCRIPT ERROR` (`kind: 3 -> 5` di `semburan_murka_cinematic.gd`, membasmi `~206 KB` stderr `p2`), mem-*prewarm* teks Aksara/Latin bergaris tepi di `_deferred_prewarm()`, memindahkan `VFXShaderDriver.warmup()` & prewarm shader ulti ke `alpha = 1.0` / `z_index = -1` agar tidak di-*cull* Godot 4.7, mengoptimalkan `cengkar_beam.gdshader` (`unshaded`, *vertex hoisting*, `discard`), menambah `_sfx_pool`, `_h_fade_cache`, dan culling layer stage/viewport saat cut-in buram aktif.
   - Kompilasi pipeline mid-ulti turun **7 → 0 (`dp = 0`)**, `max_cpu_ms` turun **6,48 → 0,46 ms (-92,9%)**, serta freeze cut-in `274,62 ms` & hitch beam (`49,82 -> 72,52 ms`) tereliminasi (**90,6 FPS** pada 90 Hz VSync / **164,8 FPS** pada 165 Hz; `0` orphan nodes, **0** error boot via Godot MCP).

---

## 2. Rekomendasi Lanjutan (Persiapan Export Windows Release)

Beberapa optimasi aset dan build lanjutan:

1. **Kompresi VRAM (BC7/BPTC High Quality) — SUDAH DIIMPLEMENTASIKAN ✅:**
   - **112 aset** latar & sinematik besar telah diimpor ulang ke `.bptc.ctex` (`s3tc_bptc`). Cadangan penuh seluruh `.import` pra-BC7 tersimpan aman di scratch konversasi jika sewaktu-waktu perlu dikembalikan ke *Lossless*.
2. **Konfigurasi Export Windows Release (`export_presets.cfg`):**
   - Saat menyiapkan build distribusi Windows (`.exe`), gunakan template **Release** (bukan Debug) agar overhead debug GDScript & validator Vulkan hilang, aktifkan `Embed PCK` bila distribusi tunggal diinginkan, dan pastikan tidak menyertakan direktori sumber non-game (`Asset/`, `prolog_cinematic/`, `.docx`).
3. **Pemangkasan 5 Aset Kecil Tidak Terpakai (Opsional):**
   - Audit menemukan 5 file kecil (~85,5 KB total) yang belum direferensikan script mana pun (`assets/dora/guard.png`, `assets/map/jalur_putus.png`, `jalur_terkunci.png`, `jalur_tipis.png`, `persimpangan.png`). Aset asli dipertahankan utuh sesuai kebijakan keamanan; dapat diarsipkan saat final packaging bila memang tidak lagi dipakai.

---

## 3. Daftar Dokumentasi Terkait

- [PERFORMANCE_AUDIT.md](PERFORMANCE_AUDIT.md) — Hasil audit arsitektur, rendering, script, memori, dan audio.
- [PERFORMANCE_BENCHMARK.md](PERFORMANCE_BENCHMARK.md) — Tabel lengkap perbandingan pengukuran sebelum vs sesudah optimasi.
- [OPTIMIZATION_LOG.md](OPTIMIZATION_LOG.md) — Daftar rinci setiap file yang ditambah/diubah beserta alasan dan dampaknya.
- [PERFORMANCE_REGRESSION_TEST.md](PERFORMANCE_REGRESSION_TEST.md) — Laporan hasil 19 kasus pengujian regresi & clean boot.
