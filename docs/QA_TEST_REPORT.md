# QA TEST REPORT — LEGENDA AJI SAKA

**Tanggal Pengujian:** 5 Desember 2026  
**Engine:** Godot Engine `4.7.2.stable.official.ed1daf0bf`  
**GPU Pengujian:** NVIDIA GeForce RTX 3050 6GB Laptop GPU (Vulkan 1.3.289 Forward+)  
**Proyek:** `aji_saka/project.godot`

---

## 1. Ringkasan Hasil Pengujian

| Kategori Pengujian | Jumlah Cek | Lulus | Gagal | Status |
| :--- | :---: | :---: | :---: | :---: |
| Automated SceneTree Integrity Suite (`qa_verify.gd`) | 255 | 255 | 0 | **PASSED** |
| Live Vulkan GPU Scene Runtime Tests (8 Scene Utama) | 8 | 8 | 0 | **PASSED** |
| Asset Headless Import Verification (`--headless --import`) | Semua aset baru | 100% | 0 | **PASSED** |
| Kepatuhan Lisensi DLC (0 file DLC tidak sah masuk build) | 237 paket diaudit | 100% | 0 | **PASSED** |

---

## 2. Pengujian Otomatis Godot 4.7.2 (`255/255 PASS`)

Dijalankan melalui `Godot_v4.7.2-stable_win64_console.exe --headless --path aji_saka --script qa_verify.gd`:

1. **Integritas Alur Cerita (`StoryFlow`):**
   - Seluruh rantai 19 langkah kampanye utama (`ch1_intro` → `ch1_explore_medang` → `ch1_patih_report` → `ch1_battle_vanguard` → `ch1_throne_dialogue` → `ch1_battle_cengkar` → `ch1_cutscene_kain` → `ch1_coronation` → `ch2_explore_palace` → `ch2_order_sembada` → `ch2_explore_majeti` → `ch2_reunion_dora` → `ch3_conflict_dialogue` → `ch3_duel_tragedy` → `ch3_aftermath` → `flashback_majeti` → `epilog_grief` → `epilog_hanacaraka_cutscene` → `credits`) terverifikasi tanpa broken link dan tanpa loop.
   - Jalur *Vertical Slice* (`vertical_slice_majeti` → `vertical_slice_dialogue` → `ch1_intro`) terverifikasi terhubung mulus.
2. **Validasi 11 Berkas JSON Dialog & Aset Karakter:**
   - Seluruh 11 berkas (`ch1_arrival`, `ch1_patih_report`, `ch1_throne`, `ch1_coronation`, `ch2_order_sembada`, `ch2_reunion_dora`, `ch3_conflict`, `ch3_aftermath`, `flashback_majeti`, `epilog_grief`, `prolog_majeti_vs`) terparsing sempurna.
   - Seluruh referensi latar belakang dan potret karakter (termasuk ekspresi `talk` dan `angry` untuk Dora dan Sembada) terverifikasi eksis di `res://`.
3. **Validasi 20 Kartu Aksara & Kamus Sabda:**
   - Seluruh 20 tekstur `res://assets/kartu/<suku>.png` valid dan seluruh kata pada `Aksara.WORDS` terurai bersih oleh `Aksara.parse()`.
4. **Validasi Sintesis Audio (`AudioManager`):**
   - Seluruh 8 tema BGM (`menu`, `majeti`, `medang`, `palace_dark`, `battle`, `tragic_duel`, `palace_royal`, `hanacaraka`) dan 13 SFX berhasil disintesis menjadi `AudioStreamWAV` tanpa error.
5. **Validasi Save/Load (`SaveManager`):**
   - Pengujian tulis → validasi skema → muat ulang → verifikasi kesamaan `current_step_id` & `tahap` → hapus bersih: **100% lulus**.
6. **Instansiasi & `_ready()` Seluruh Scene (17 Konfigurasi):**
   - `main_menu.tscn`, `chapter_select.tscn`, `credits.tscn`
   - `dialogue_scene.tscn` (uji 3 naskah berbeda termasuk Bab 3, Epilog, & Vertical Slice)
   - `exploration_scene.tscn` (uji seluruh 4 area: `desa_medang`, `istana_ajisaka`, `pulau_majeti_sembada`, `pulau_majeti_prolog`)
   - `battle.tscn` (uji seluruh 3 encounter cerita `gerbang_istana`, `dewata_cengkar`, `dua_kesetiaan` + encounter peta `begal` dengan Dora di party)
   - `special_cutscene.tscn` (uji kedua cutscene: `kain_laut_selatan` & `hanacaraka_ending`)
   - `map.tscn`

---

## 3. Pengujian Live GPU Vulkan Runtime (8 Scene)

Setiap scene dijalankan pada renderer **Vulkan 1.3.289 Forward+** nyata selama 45 frame penuh (`--quit-after 45`):

| Scene | Exit Code | Parser/Runtime Error | Catatan |
| :--- | :---: | :---: | :--- |
| `res://scenes/menus/main_menu.tscn` | `0` | 0 | Bersih tanpa warning |
| `res://scenes/menus/chapter_select.tscn` | `0` | 0 | Lulus penuh |
| `res://scenes/menus/credits.tscn` | `0` | 0 | Lulus penuh |
| `res://scenes/dialogue/dialogue_scene.tscn` | `0` | 0 | Lulus penuh |
| `res://scenes/exploration/exploration_scene.tscn` | `0` | 0 | Bersih tanpa warning |
| `res://scenes/battle.tscn` | `0` | 0 | Lulus penuh |
| `res://scenes/dialogue/special_cutscene.tscn` | `0` | 0 | Bersih tanpa warning |
| `res://scenes/map.tscn` | `0` | 0 | Warning lama `hidden` shadowing teratasi |

---

## 4. Bug & Masalah yang Ditemukan dan Diperbaiki

1. **Kesalahan Lore Prototipe Lama (`scripts/dialog.gd`):** Prototipe lama keliru menyebut pusaka dititipkan kepada Sembada; diperbaiki menjadi **Dora** sesuai `Percakapan.docx` dan `Script game.docx`.
2. **Baseline Warning Shadowing (`scripts/map_scene.gd:455`):** Variabel lokal `hidden` membayangi signal `CanvasItem.hidden`; diganti menjadi `hidden_count`.
3. **Global `class_name` Cache Dependency (`UITheme`, `CharacterDB`, `StoryFlow`):** Ditemukan saat pengujian MCP awal sebelum cache kelas global terbangun; diubah menggunakan `const ... = preload(...)` eksplisit agar 100% aman pada fresh checkout.
4. **Warning Layout Anchor Control (`main_menu.gd`, `chapter_select.gd`, `credits_scene.gd`):** Penghapusan penugasan `size = Vector2(1280, 720)` redundan pada root full-rect anchor.
5. **Proteksi Key Pose Combat (`battle_scene.gd`):** Penambahan penjagaan `u["poses"].has(pose_name)` pada `_pose()` serta jalur serangan khusus Dora agar tidak pernah memanggil pose/tombak milik karakter lain.
6. **Cleanup AudioManager (`audio_manager.gd`):** Menambahkan `_exit_tree()` untuk menghentikan pemutar audio dan mengosongkan cache stream saat keluar.

---

## 5. Known Issues

- Saat proses dihentikan paksa secara instan melalui flag CLI `--quit-after` ketika efek suara pendek (`type`/`bgm`) sedang aktif pada audio thread Windows, Godot melaporkan peringatan minor `2–6 ObjectDB instances (AudioStreamPlaybackWAV)` pada exit teardown. Tidak berdampak pada stabilitas gameplay maupun memori selama permainan berlangsung.
- Font Aksara Jawa Unicode mengandalkan `Javanese Text` (bawaan Windows) atau `NotoSansJavanese-Regular.ttf` opsional di `res://assets/fonts/`. Kartu aksara di pertempuran tetap tampil utuh melalui tekstur gambar `res://assets/kartu/*.png`.
