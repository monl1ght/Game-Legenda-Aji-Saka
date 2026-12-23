# PROJECT AUDIT — LEGENDA AJI SAKA

**Tanggal Audit:** 5 Desember 2026  
**Engine Terverifikasi:** Godot Engine `4.7.2.stable.official.ed1daf0bf` (via Godot MCP `get_godot_version`)  
**Workspace Aktif:** `C:\Users\muham\OneDrive\Documents\Kuliah\aji_saka_prototype_v14`  
**Root Proyek Godot:** `C:\Users\muham\OneDrive\Documents\Kuliah\aji_saka_prototype_v14\aji_saka\project.godot`

---

## 1. Verifikasi Keamanan Workspace

- Workspace aktif **terkonfirmasi** adalah `aji_saka_prototype_v14` (BUKAN `ojs-polibang`).
- Hanya ditemukan 1 file `project.godot` di dalam workspace, yakni pada subdirektori `aji_saka/`.
- Nama aplikasi pada `project.godot`: `"Legenda Aji Saka - Prototipe"`.
- Repository Git belum terinisialisasi pada folder proyek. Sebagai langkah pengamanan (Section 20), salinan cadangan ringan untuk seluruh file kode sumber dan scene prototipe awal (`project.godot`, `README.md`, `scenes/*`, `scripts/*`) telah disimpan di direktori scratch sebelum dilakukan modifikasi.

---

## 2. Verifikasi Godot MCP (`godot`)

Server MCP `godot` terhubung aktif dengan 14 tools resmi:
- Inspeksi & Proyek: `get_godot_version`, `list_projects`, `get_project_info`, `get_uid`, `update_project_uids`
- Runtime & Debugging: `launch_editor`, `run_project`, `get_debug_output`, `stop_project`
- Scene & Resource: `create_scene`, `add_node`, `load_sprite`, `save_scene`, `export_mesh_library`

Hasil pemeriksaan `get_project_info`:
- Nama: `aji_saka`
- Versi Godot: `4.7.2.stable.official.ed1daf0bf`
- Scene awal: `2` (`scenes/map.tscn`, `scenes/battle.tscn`)
- Script awal: `6` (`aksara.gd`, `battle_scene.gd`, `dialog.gd`, `game.gd`, `map_node.gd`, `map_scene.gd`)
- Aset awal di `res://assets/`: `61` file (plus file `.import`)

---

## 3. Kondisi Awal Proyek & Temuan Teknis

### A. Pengujian Runtime Baseline (via Godot MCP `run_project`)
- Proyek berhasil dibuka dan dijalankan di GPU Vulkan 1.3 (`Forward+`, NVIDIA GeForce RTX 3050 Laptop GPU) tanpa crash.
- **Warning Terdeteksi:**
  ```
  WARNING: The local variable "hidden" is shadowing an already-declared signal in the base class "CanvasItem".
     at: GDScript::reload (res://scripts/map_scene.gd:455)
  ```
  *Rencana perbaikan:* Ganti nama variabel lokal `hidden` pada `map_scene.gd` menjadi `hidden_count`.

### B. Evaluasi Arsitektur Prototipe Awal
| Komponen | Kondisi Saat Ini | Kekuatan | Kekurangan / Celah terhadap Target |
| :--- | :--- | :--- | :--- |
| `project.godot` | `1280x720`, `canvas_items`, main scene `map.tscn`, autoload `Game` | Resolusi 16:9 rapi, kompatibel Godot 4.7 | Belum ada Main Menu, AudioManager, SaveManager, SceneManager, QuestManager, dan InputMap custom |
| `scripts/aksara.gd` | 93 baris, 20 aksara Nglegena + Unicode U+A980..U+A9DF + kamus 30 sabda | Sistem mekanik orisinal & sangat edukatif berbasis budaya Jawa | Perlu ekspansi kamus kata yang mencerminkan cerita & terintegrasi dengan sistem skill combat |
| `scripts/game.gd` | 153 baris autoload monolitik | Menyimpan state peta, party, encounter | State peta hanya mencakup Bab 01 dengan node fiktif (Begal Hutan, Buta Gapura); tidak ada sistem save/load; tidak mencakup Bab 2, Bab 3, Flashback, dan Epilog Hanacaraka |
| `scripts/dialog.gd` | 296 baris VN dialog | Sudah mendukung `dialog_box.png`, log, hide, auto, skip, dan animasi mulut Aji Saka | Dialog hardcoded di konstanta `DATA`; **kesalahan lore fatal** (menitipkan pusaka ke Sembada, padahal dokumen sumber menyatakan dititipkan ke **Dora**); tidak mendukung potret Dora, ekspresi marah (`angry0/1`), multi-latar, dan transisi sinematis |
| `scripts/map_scene.gd` | 691 baris peta prosedural | Kabut penjelajahan, kamera zoom, pion wayang Aji Saka, Kitab Aksara, kuis aksara | Hanya Bab 01; palet gelap ala Limbus kurang selaras dengan arahan *Javanese Vintage Fantasy*; belum ada eksplorasi 2D lokasi interaktif |
| `scripts/battle_scene.gd` | 1.947 baris script monolitik | Mekanik kartu aksara + animasi keris, tombak, wayang AOE, hit-stop, cut-in sangat ekspresif | Terlalu monolitik; **Dora tidak memiliki sprite** (masih persegi oranye!); musuh masih persegi polos; tidak ada audio/SFX; belum ada pertarungan klimaks *Dua Kesetiaan* (Sembada vs Dora) yang wajib berakhir tragedi |

---

## 4. Ringkasan Audit Aset & Sumber Cerita

1. **Aset Orisinal Terpakai (`aji_saka/assets/`):** 61 file (sprite & potret Aji Saka, sprite & 1 potret Sembada, 20 kartu aksara, 17 aset UI/efek, 1 latar hutan).
2. **Aset Orisinal Belum Terintegrasi (`Asset/`):**
   - **Dora:** 4 potret resolusi tinggi (`Dora_talk0/1`, `Dora_angry0/1`) dan 1 sprite sheet lengkap 6 pose (`dora_sprite.png`) — **belum masuk ke `aji_saka/assets/` sama sekali!**
   - **Sembada:** 4 potret ekspresi lengkap (`sembada_talk0/1`, `sembada_angry0/1`) — sebelumnya hanya 1 potret statis yang dipakai.
   - Dokumen teknis perancang: `penjelasan_efek_skill.txt` untuk Aji Saka dan Sembada.
3. **Aset yang Belum Tersedia (Gap Produksi):**
   - Latar belakang khusus lokasi cerita (Pulau Majeti pesisir/pohon, Desa Medang Kamulan / Rumah Nyai Sengkeran, Istana Prabu Dewata Cengkar, Tebing Laut Selatan, Istana Aji Saka, Epilog Hanacaraka).
   - Potret & sprite karakter pendukung/antagonis: Prabu Dewata Cengkar, Nyai Sengkeran, Patih Kamulan, Pengawal Istana Medang Kamulan.
   - Seluruh aset audio (BGM, ambient alam, SFX combat, SFX UI/dialog).
4. **Audit DLC RPG Maker MZ (`C:\RPG-Maker-MZ-SteamRIP.com\RPG Maker MZ\dlc`):**
   - Total **237 paket** terinventarisasi.
   - Hasil verifikasi lisensi ketat (lihat `ASSET_LICENSE_REGISTER.md`): mayoritas dibatasi EULA **khusus RPG Maker** (`REJECTED`), sementara paket berlisensi multi-engine (seperti seri KR/KOMODO) mensyaratkan kepemilikan pembelian resmi (*legitimate registered user*), sedangkan sumber direktori berasal dari repack tidak resmi (`SteamRIP.com`) sehingga berstatus `PENDING VERIFICATION`.
   - **Keputusan:** **0 aset DLC diintegrasikan** demi kepatuhan hukum 100%. Kekurangan latar/potret pendukung dan audio diisi menggunakan aset orisinal yang dibuat khusus untuk proyek ini serta sintesis audio prosedural bergaya Gamelan Jawa (Pelog/Slendro).
5. **Font Aksara Jawa:** Font sistem `javatext.ttf` (*Javanese Text*) dan `NotoSerif-Regular.ttf` terkonfirmasi tersedia pada sistem Windows target.

---

## 5. Kesimpulan & Rekomendasi Arsitektural

Proyek memiliki fondasi mekanik sabda aksara dan karya seni orisinal yang sangat kuat. Strategi pengembangan adalah **berevolusi dari prototipe yang ada (bukan membuangnya)** dengan:
1. Mengintegrasikan seluruh aset orisinal Dora & ekspresi Sembada dari `Asset/`.
2. Memecah arsitektur monolitik menjadi sistem modular (`GameManager`, `SceneManager`, `AudioManager`, `SaveManager`, `QuestManager`, `DialogueManager`, dan komponen Combat/Exploration terpisah).
3. Memindahkan seluruh naskah cerita dari `Percakapan.docx` dan `Script game.docx` ke data JSON modular dengan akurasi kronologi dan karakterisasi 100%.
4. Melengkapi seluruh 5 bagian cerita (Prolog/Bab 1, Bab 2, Bab 3, Flashback Pulau Majeti, Epilog Hanacaraka) lengkap dengan Main Menu, Eksplorasi 2D Interaktif, Peta Ekspedisi, Pertarungan Aksara, Cutscene Kain Ikat Kepala & Hanacaraka, Audio Gamelan, serta sistem Save/Load.
