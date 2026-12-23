# PERFORMANCE REGRESSION TEST — LEGENDA AJI SAKA

**Tanggal Pengujian:** 10 Desember 2026  
**Engine:** Godot Engine `4.7.2.stable.official.ed1daf0bf` (Vulkan 1.3.289 `Forward+`, RTX 3050 6GB)  
**Metode:** Suite pengujian regresi otomatis di runtime Godot 4.7.2 + verifikasi clean cold boot via Godot MCP (`run_project` & `get_debug_output`).

---

## 1. Hasil Pengujian Fungsional & Sistem Gameplay (19/19 PASS)

| # | Sistem / Fitur yang Diuji | Hasil | Catatan Verifikasi |
| :-: | :--- | :-: | :--- |
| 1 | Autoloads (`AudioManager`, `SaveManager`, `QuestManager`, `Game`, `SceneManager`) | **PASS** | Seluruh 5 autoload aktif & terinisialisasi tanpa error |
| 2 | `Game.make_theme()` Shared Theme Singleton | **PASS** | Referensi objek konsisten antar-scene |
| 3 | `Aksara.parse()` & `word_needs()` Cache | **PASS** | Pemecahan `hanacaraka` & `caraka` 100% akurat |
| 4 | `CharacterDB` Cached Portrait & Background Paths | **PASS** | `talk0.png`, `talk1.png`, `bg_istana_cengkar.png` tervalidasi |
| 5 | Save / Load Round-Trip (`SaveManager`) | **PASS** | Progres `tinta`, `tahap`, `cleared`, `get_save_summary()` akurat & save pengguna asli dipulihkan |
| 6 | Main Menu (Video, Poster Auto-Hide, 6 Tombol, 4 Shader, Intro/Sheen) | **PASS** | Seluruh tombol (`items=6`), `_hero_mat`, `_ray_mat` aktif tanpa glitch |
| 7 | World Map (7 Titik Kanonik, Jalur Statis+Aktif, Kartu Detail, Toast Terkunci) | **PASS** | 7 `MapNode`, `_static_path_layer`, `_active_path_layer`, panel detail & toast berfungsi penuh |
| 8 | Dialogue System (`ch1_patih_report.json`, Multi-Portrait, Lip-Sync, Log, Hide, Advance) | **PASS** | Log, hide UI, skip typing, `set_process(false)` saat idle, dan progres baris akurat |
| 9 | Battle Tutorial (`gerbang_istana`: Word Select, `_possible_words`, VFX `_orb`) | **PASS** | Kata `rana` terdeteksi, seleksi kartu & spawn tekstur VFX `_orb` berfungsi bersih |
| 10 | Battle Duel (`dua_kesetiaan`: Validasi & Deduplikasi Pose Sembada vs Dora) | **PASS** | Seluruh 8 pose Sembada & 7 pose Dora non-null; `hit==charge` & `heal==atk2a` berbagi tekstur VRAM |
| 11 | Settings Overlay (`SettingsOverlay`) | **PASS** | Panel, slider grabber ter-cache & toggle layar penuh tampil bersih |
| 12 | Kitab Aksara Overlay (`KitabOverlay`) | **PASS** | Grid 20 aksara & kamus sabda tampil lengkap |
| 13 | Special Cutscene (`hanacaraka_ending`) | **PASS** | Stage, latar & caption tampil normal dengan mekanisme tunggu klik berbasis signal |
| 14 | Video Cutscene (`prolog_ajisaka.ogv`, Playback & Pause Toggle) | **PASS** | Stream Ogg Theora aktif, toggle jeda (`P`) berfungsi bolak-balik |
| 15 | Chapter Select (`chapter_select.tscn`) | **PASS** | Seluruh kartu babak & Vertical Slice termuat tanpa error |
| 16 | Credits (`credits.tscn`) | **PASS** | Scroll box kredit & partikel tampil bersih |
| 17 | Global Pause Menu (`SceneManager.toggle_pause` & `close_pause`) | **PASS** | Pause & resume memulihkan `get_tree().paused = false` |
| 18 | Async Audio Worker (`AudioManager` BGM/Ambient/SFX Cache) | **PASS** | Worker serial mengisi cache `bgm=true`, `amb=true`, `sfx=true` di latar belakang |
| 19 | Memory & Lifecycle Hygiene (Orphan Nodes Check) | **PASS** | **0 orphan nodes** setelah seluruh 18 pengujian dijalankan |

---

## 2. Verifikasi Clean Runtime Boot (Godot MCP `run_project`)

Setelah seluruh file sementara uji/benchmark dihapus, proyek dijalankan langsung melalui `godot.run_project` (main scene `res://scenes/menus/main_menu.tscn`) dan diperiksa melalui `godot.get_debug_output`:

```text
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org
Vulkan 1.3.289 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3050 6GB Laptop GPU
Errors: []
Warnings: []
```

- **Error Kritis Baru:** 0
- **Warning GDScript Baru:** 0 (1 warning shadowing variabel `job` di `audio_manager.gd` yang sempat muncul saat pengembangan telah diperbaiki dan diverifikasi bersih)
- **Kualitas Visual & Gameplay:** Terjaga 100% (seluruh aset ilustrasi, shader sunset backlight, video latar, partikel atmosfer, animasi jurus combat, dan alur cerita tidak dikurangi).

---

## 3. Pass 2 — Pengujian Regresi Khusus Battle System (27/27 PASS)

**Tanggal Pengujian:** 13 Desember 2026  
**Metode:** Suite regresi otomatis khusus battle pada Godot 4.7.2 + verifikasi live boot `res://scenes/battle.tscn` via Godot MCP.

| # | Skenario Uji Battle | Hasil | Detail Terverifikasi |
| :-: | :--- | :-: | :--- |
| 1–2 | Integritas VFX Atlas 512×256 & Pilar Gaussian 128×64 | **PASS** | `size=(512, 256)`, `outer=true`, `core=true` |
| 3–5 | Integritas `ArrayMesh` (`CrescentSlashNode`, `MandalaNode`, `ShieldDomeNode`) | **PASS** | Seluruh mesh memiliki `surface_count == 1` |
| 6–12 | Pool UI (`_slot_pool=5`, `_rack_pool=8`, `_suggest_pool=3`), Tutorial Hint, Klik Kartu, Hover Guard, Clear, Quick Tab, Reroll Tinta | **PASS** | Membentuk `rana` (`Ucapkan!`), hover guard aktif, reroll kurangi Tinta 6→5 & isi 8 kartu |
| 13–17 | Eksekusi Penuh 5 Jurus (`serang` 2-syl Keris, `serang` 3-syl Melee, `lindung`, `pulih`, `pusaka` 5-syl Wayang) | **PASS** | Damage (`500→486→464→419`), perisai (`+12`), pulih (`70→88`), & cut-in berjalan mulus |
| 18 | Auto-Sleep `VFXParticleLayer` saat Idle | **PASS** | `is_processing() == false`, `visible == false` setelah partikel selesai |
| 19–20 | Fase Musuh (`_enemy_phase`) & Hygiene `gerbang_istana` | **PASS** | Giliran naik `1→2`, `busy=false`, **0 orphan nodes** |
| 21–25 | Boss Dewata Cengkar (Transisi Terbang ≤50% HP, Pending Fase II di 1 HP, Transformasi Raksasa 130 HP, Serangan Fase II, Cleanup) | **PASS** | `flying=true`, `phase=2`, `hp=130`, `Dewata Cengkar (Raksasa)`, **0 orphan nodes** |
| 26–27 | Duel Tragedi `dua_kesetiaan` (Tombak Sembada, Fallback Cut-in Portrait, Cleanup) | **PASS** | HP Dora `140→125`, **0 orphan nodes** |

### Verifikasi Live Boot `res://scenes/battle.tscn` (Godot MCP)
- **Error Kritis:** **0**
- **Warning GDScript pada `battle_scene.gd`, `battle_vfx.gd`, dan 3 shader battle:** **0** *(2 warning yang muncul berasal dari file luar battle `kitab_overlay.gd:484, 985` yang sudah ada sebelumnya).*

---

## 4. Pass 3 — Pengujian Regresi Pasca-Overhaul & Verifikasi Visual (17 Desember 2026)

**Metode:** Suite regresi otomatis `verify_overhaul.tscn` di runtime Vulkan `Forward+` (`1920×1080`, Godot `4.7.2-stable`, RTX 3050 6GB), inspeksi tangkapan layar 1920×1080 pada 5 adegan kunci, pengecekan *stderr* bebas error skrip/shader, dan verifikasi live boot proyek penuh via `godot.run_project` + `godot.get_debug_output`.

### A. Hasil Pengujian Regresi Seluruh Sistem (16/16 PASS, 0 Orphan Nodes)

| # | Skenario Uji (`verify_overhaul.gd`) | Hasil | Detail Terverifikasi |
| :-: | :--- | :-: | :--- |
| 1 | `menu_main_menu` | **PASS** | Load + mount + cleanup `orphans=0` |
| 2 | `menu_chapter_select` | **PASS** | Load + mount + cleanup `orphans=0` |
| 3 | `menu_credits` | **PASS** | Load + mount + cleanup `orphans=0` |
| 4 | `prolog_14shots` | **PASS** | Seluruh 14 shot (`t=1.2..54.5s`), `set_paused`, DOF, rim-light, `orphans=0` |
| 5 | `cutscene_kain` | **PASS** | Layered 2.5D & cliff/grip shots aktif, `orphans=0` |
| 6 | `map_kitab_settings` | **PASS** | World Map + `KitabOverlay` (tab `aksara`, `kamus`, `tentang`) + `SettingsOverlay`, `orphans=0` |
| 7 | `dialogue_ch1_throne` | **PASS** | Dialog & portrait Chapter 1 aktif, `orphans=0` |
| 8 | `dialogue_ch1_coronation` | **PASS** | Dialog & portrait penobatan aktif, `orphans=0` |
| 9 | `dialogue_ch2_gate_intro` | **PASS** | Dialog gerbang Chapter 2 aktif, `orphans=0` |
| 10 | `dialogue_ch3_boss_intro` | **PASS** | Dialog bos Chapter 3 aktif, `orphans=0` |
| 11 | `dialogue_happy_ending_majeti` | **PASS** | Dialog epilog/ending aktif, `orphans=0` |
| 12 | `battle_gerbang_istana` | **PASS** | Tutorial, `_on_tile`, `_refresh_rack`, `spawn_shield_dome`, `spawn_heal_lotus`, `spawn_celestial_beam`, `orphans=0` |
| 13 | `battle_pengawal_elit` | **PASS** | Encounter elit, tile interaction, `orphans=0` |
| 14 | `battle_dua_kesetiaan` | **PASS** | Duel tragedi Dora vs Sembada, `orphans=0` |
| 15 | `battle_dewata_cengkar` | **PASS** | Transisi Fase II (`_escalate_istana_phase2`) + shader `SemburanMurkaCinematic`, `orphans=0` |
| 16 | `savemanager_validate` | **PASS** | Validasi skema non-destruktif (`schema_version=1`) tanpa menimpa save pengguna |

### B. Verifikasi Kesetaraan Visual (Screenshot 1920×1080) & Clean Boot
- **Inspeksi Visual Langsung (5 Tangkapan Layar):**
  - Shot 0 Prolog (`01_prolog_shot0.png`): Bokeh 24-tap latar depan/belakang, sinar matahari, siluet pura/pohon beringin, & teks subtitle tajam.
  - Shot 11 Prolog (`02_prolog_shot11.png`): Potret Prabu Dewata Cengkar, rim-light keemasan, obor & bara api, serta latar singgasana gelap.
  - World Map (`03_world_map.png`): Lapisan peta Nusantara, shimmer laut, wayang penanda aktif, dan HUD ornamen kayu-emas utuh.
  - Battle Gerbang + VFX (`04_battle_gerbang_vfx.png`): Mandala kubah safir, teratai hijau & partikel bintang, pilar cahaya, serta panel `Panduan Bertarung`.
  - Battle Dewata Cengkar Fase II (`05_battle_semburan_murka.png`): Efek gerhana merah, distorsi kejut radial/chromatic, pancaran sinar puncak, & kartu rak aktif.
- **Clean Runtime Boot (`godot.run_project` → `godot.get_debug_output` → `godot.stop_project`):**
  - `Errors: []`, `finalErrors: []` (**0 error skrip, 0 error shader, 0 asset gagal muat**).
  - Pada penutupan `verify_overhaul.tscn`, terdapat 1 pesan standar keluar proses Godot `WARNING: 22 ObjectDB instances were leaked at exit` (objek internal/cache statis yang dilepas oleh proses OS saat exit, `0` orphan node di seluruh 16 skenario).

---

## 5. Verifikasi Regresi & Visual Pasca-Kompresi BC7 High Quality (`verify_bc7.tscn`, 17 Desember 2026)

- **Regresi Fungsional Penuh (16/16 PASS, 0 Orphan Nodes):** Seluruh 3 scene menu, 14 shot Prolog 2.5D, Cutscene Kain Laut Selatan, World Map + Kitab + Settings, 5 dialog bab, seluruh 4 *encounter* battle (`gerbang_istana`, `pengawal_elit`, `dua_kesetiaan`, `dewata_cengkar`) + jurus puncak (`Hanacaraka` & `Semburan Murka`), serta `SaveManager._validate()` lulus tanpa 1 pun error skrip maupun error shader dengan tekstur `.bptc.ctex` aktif.
- **Kesetaraan Visual Sebelum vs Sesudah BC7:** Pemeriksaan tangkapan layar `1920×1080` pada `prolog_shot0`, `prolog_shot4`, `prolog_shot11` (PSNR `36,92 dB`, MAE `0,80/255`), `world_map`, `cutscene_kain`, dan `battle_cengkar` mengonfirmasi ketajaman garis tinta, gradasi warna, serta alpha cutout latar depan tetap bersih tanpa *blur* maupun artefak blok.
- **Soak Test 3 Siklus (Pasca-BC7):** `orphans = 0` di seluruh siklus, memori datar sempurna antara Siklus 2–3 (`RAM 107,90 MB`, `Tex 65,84 MB`, `VRAM 163,70 MB`).


---

## 6. Verifikasi Regresi Battle Penuh & Boss Ultimate (*Semburan Murka*, 17 Desember 2026)

- **Profil Khusus *Semburan Murka* (`boss_ulti_profile_final.json`, 1.079 frame):**
  - `total_pipes = 0`, `max_cpu_ms = 0,46 ms`, `max_gpu_ms = 3,70 ms`, `max_ft_ms = 22,26 ms`, `spikes_gt20 = 2` (keduanya `dp = 0`, `cpu_ms = 0,18 ms`), `[ORPHANS] 0`, dan **0 script/shader error**.
- **Suite Seluruh 4 Encounter & VFX Battle (`verify_battle_all`, `task-1469`, `EXIT=0`):**
  - `gerbang_istana` (`mount_ms: 422,28 ms`) + VFX normal (`spawn_crescent_slash`, `spawn_shield_dome`, `spawn_heal_lotus`): `50` frame, `avg_fps = 164,7`, `avg_ft_ms = 6,07 ms`, `max_ft_ms = 7,22 ms`, `max_cpu_ms = 0,76 ms`, `max_gpu_ms = 0,82 ms`, `spikes_gt20 = 0`, `dp = 0`.
  - `pengawal_elit`: `mount_ms = 218,04 ms`.
  - `dua_kesetiaan`: `mount_ms = 169,85 ms`.
  - `dewata_cengkar` (`mount_ms: 253,63 ms`):
    - `SemburanMurkaCinematic`: `1.954` frame, `avg_fps = 164,8`, `max_ft_ms = 23,32 ms`, `max_cpu_ms = 0,90 ms`, `max_gpu_ms = 2,48 ms`, `spikes_gt20 = 1`, `dp = 0`.
    - `HanacarakaCinematic`: `2.017` frame, `avg_fps = 164,6`, `max_ft_ms = 36,10 ms`, `max_cpu_ms = 1,12 ms`, `max_gpu_ms = 0,91 ms`, `spikes_gt20 = 2`, `dp = 3`.
  - `[ORPHANS] 0`, tanpa error skrip maupun shader (catatan keluar proses standar `WARNING: 22 ObjectDB instances were leaked at exit` untuk cache statis hingga pelepasan OS).
- **Verifikasi Clean Boot Godot MCP (`run_project` -> `get_debug_output` -> `stop_project`):**
  - `errors: []`, `finalErrors: []`.
