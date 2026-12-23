# GAME DESIGN DOCUMENT — LEGENDA AJI SAKA

**Judul:** Legenda Aji Saka — Hikayat Aksara Jawa  
**Engine:** Godot Engine 4.7.2 (Windows PC/Desktop, `1280×720` widescreen `canvas_items`)  
**Bahasa:** Bahasa Indonesia  
**Genre:** 2D Story-Driven RPG · Cinematic Visual Novel Presentation · Tactical Turn-Based Aksara Card Combat  
**Arah Visual:** *Javanese Vintage Fantasy* (terinspirasi kualitas presentasi sinematis & atmosfer *Reverse: 1999*, dengan 100% identitas artistik dan budaya Jawa orisinal)

---

## 1. Visi Inti & Pengalaman Pemain

**Legenda Aji Saka** menyajikan kisah rakyat Jawa klasik tentang keberanian melawan tirani sekaligus tragedi kesetiaan mutlak dua sahabat (Dora dan Sembada) yang melahirkan 20 aksara **Hanacaraka**.

Prioritas utama pengalaman pemain:
- **Sinematis & Emosional:** Setiap percakapan terasa hidup dengan potret karakter beresolusi tinggi, animasi bicara (*lip-sync*), pergantian ekspresi (`talk` / `angry`), latar painterly berlapis atmosfer, pencahayaan dramatis, serta transisi halus.
- **Berakar pada Budaya Jawa:** Mekanik pertempuran menyusun kartu aksara Jawa (Nglegena: *Ha Na Ca Ra Ka* hingga *Ma Ga Ba Tha Nga*) menjadi *Sabda* bermakna, dipadukan ornamen wayang kulit, keris pusaka, tombak, dan alunan tangga nada gamelan *Pelog/Slendro*.
- **Setia pada Sumber Cerita:** Menggunakan struktur kronologi `Script game.docx` (menempatkan *Flashback Pulau Majeti* tepat sebelum *Epilog Hanacaraka* agar beban emosional tragedi memuncak) sekaligus mempertahankan seluruh naskah dialog dari `Percakapan.docx` (termasuk opsi memutar **Prolog Versi Dialog — Pulau Majeti** sebagai *Vertical Slice* di menu *Bab Cerita*).

---

## 2. Tiga Lapisan Gameplay Inti

### Lapisan 1 — Narrative & Cinematic Layer
- **Engine Dialog Modular (`DialogueScene` + `DialogueManager`):** Data naskah dimuat dari berkas JSON terpisah (`res://resources/dialogues/*.json`), tidak lagi hardcoded dalam satu script.
- **Panggung Karakter:** Hingga 3 slot potret (`left`, `right`, `center`) dengan sorotan otomatis pada pembicara aktif, peredupan karakter pasif, transisi masuk/keluar halus, ekspresi dinamis (`talk`, `angry`), dan lip-sync otomatis saat teks mengalir.
- **Kontrol Pemain:** Klik / `Space` / `Enter` untuk lanjut, tombol **Log** (riwayat percakapan), **Sembunyikan UI**, **Otomatis (Auto-Advance)**, dan **Lewati**.
- **Narator & Cutscene Khusus:**
  - Kotak narasi puitis berbingkai emas-parchment saat `NARATOR` berbicara.
  - **Cutscene Kain Ikat Kepala & Tebing Laut Selatan:** Animasi sinematis kain batik Aji Saka yang memanjang tanpa ujung memenuhi istana, menarik Prabu Dewata Cengkar mundur hingga terjerumus dari tebing ke Laut Selatan dan berubah menjadi buaya putih.
  - **Cutscene Epilog Hanacaraka:** Penulisan kaligrafi bercahaya 4 bait aksara Jawa (*Ha Na Ca Ra Ka*, *Da Ta Sa Wa La*, *Pa Dha Ja Ya Nya*, *Ma Ga Ba Tha Nga*) dengan gema suara Dora & Sembada dan teks filosofi *Serat Manik Moyo*.

### Lapisan 2 — Exploration, Interaction & Quest Layer
- **Eksplorasi 2D Lokasi Cerita (`ExplorationScene`):**
  - Pemain mengendalikan tokoh aktif (**Aji Saka** di Desa Medang Kamulan & Istana Aji Saka; **Sembada** di Pulau Majeti) berjalan di sepanjang bidang panggung ilustrasi 2D menggunakan tombol `A/D` atau `←/→` atau klik langsung ke titik tujuan (*point-and-click*).
  - **Sistem Interaksi Reusable (`InteractableHotspot`):** NPC dan objek penceritaan lingkungan menampilkan indikator interaksi elegan (`[E]` / Klik) saat didekati atau disorot.
  - **Quest & Objective Tracker (`QuestManager`):** Panel objektif minimalis di kiri-atas yang selalu diperbarui mengikuti progres cerita (misal: *"Temui Nyai Sengkeran"*, *"Dengarkan keluhan Patih Kamulan"*, *"Hadapi Prabu Dewata Cengkar"*, *"Utus Sembada ke Pulau Majeti"*, *"Temukan Dora di Pulau Majeti"*).
- **Peta Ekspedisi Nusantara (`MapScene`):**
  - Dapat diakses sebagai mode perjalanan / penjelajahan tambahan lengkap dengan kabut penjelajahan (*fog of war*), pion wayang Aji Saka, **Kitab Aksara**, dan mini-kuis membaca aksara Jawa.

### Lapisan 3 — Tactical Turn-Based Aksara Card Combat Layer
- **Konsep Inti:** Terinspirasi oleh ritme taktis *card-based turn-based RPG*, pemain merangkai 2 hingga 5 kartu aksara Jawa di tangan untuk membentuk **Sabda** (*kata bermakna*):
  - **Serang Jarak Jauh (2 aksara):** Aji Saka meluncurkan keris bercahaya 2x serangan bolak-balik; Sembada melempar tombak; Dora melesatkan tebasan keris cepat.
  - **Serang Jarak Dekat (3–4 aksara):** *Charge* energi → *dash* dengan bayangan sisa → rangkaian hantaman beruntun dengan *hit-stop* dan zoom kamera.
  - **Serang Spesial / Sabda Pusaka (5 aksara):** Aji Saka melayang memanggil siluet Wayang Emas yang melebur menjadi bola energi AOE; Sembada menancapkan tombak lalu menjatuhkan pilar energi dari langit; Dora melepaskan pusaran tebasan tinta keris pusaka.
  - **Lindung (Shield):** Memberikan perisai bagi seluruh anggota tim untuk menahan serangan musuh.
  - **Pulih (Heal):** Memulihkan HP anggota tim yang terluka paling parah.
  - **Tinta (Reroll Resource):** Mengocok ulang seluruh kartu di rak bila kata yang diinginkan belum muncul.
  - **Papan Saran Sabda:** Menampilkan otomatis daftar kata valid dari kartu di tangan agar ramah pemula, sambil tetap mendukung penyusunan manual.
- **Integrasi Cerita (3 Encounter Relevan):**
  1. **Gerbang Istana Medang Kamulan (`vanguard`):** Aji Saka (latihan terpandu) vs Pengawal Istana Dewata Cengkar — membuka *Ha Na Ca Ra Ka*.
  2. **Singgasana Medang Kamulan (`dewata_cengkar`):** Aji Saka vs Prabu Dewata Cengkar & Pengawal — membuka *Da Ta Sa Wa La*, berujung langsung ke cutscene Kain Ikat Kepala & Tebing Laut Selatan.
  3. **Pantai Senja Pulau Majeti (`dua_kesetiaan`):** **Sembada vs Dora** — membuka *Pa Dha Ja Ya Nya* & *Ma Ga Ba Tha Nga*. **Aturan Tragedi Terkunci:** Ketika pertarungan mencapai titik klimaks (HP kritis atau putaran klimaks tercapai), duel memicu animasi benturan terakhir yang setara — kedua sahabat sama-sama gugur, mempertahankan integritas tragedi asli tanpa mengubah ending.

---

## 3. Arah Visual, Palet Lokasi, & Desain UI/UX

### Identitas Visual: *Javanese Vintage Fantasy*
- Mengutamakan ilustrasi 2D painterly lembut, bingkai ornamen tipis berwarna emas redup (`#D4AF5A`) di atas bidang arang-kayu gelap (`#171311`) dan perkamen gading hangat (`#EFE5CF`).
- Menggunakan aset orisinal karakter Aji Saka, Dora, Sembada, 20 kartu aksara, kotak dialog wayang, dan latar hutan sebagai standar acuan proporsi dan warna.

### Palet Atmosfer 9 Lokasi
1. **Pulau Majeti (Pagi/Siang):** Hijau tropis alami, cahaya mentari hangat keemasan, biru samudra tenang.
2. **Desa Medang Kamulan & Rumah Nyai Sengkeran:** Cokelat tanah kayu jati, hijau meredup, kabut tipis penuh kegelisahan.
3. **Gerbang Istana Medang Kamulan:** Batu candi kelabu gelap, obor merah-jingga.
4. **Istana Prabu Dewata Cengkar:** Merah marun pekat (*dark crimson*), arang gelap, pencahayaan dramatis penuh teror.
5. **Tebing Laut Selatan:** Biru gelap badai, buih ombak perak, siluet tebing curam.
6. **Istana Aji Saka:** Gading hangat (*warm ivory*), emas lembut, kayu keraton anggun dan tenteram.
7. **Pulau Majeti (Senja — Dua Kesetiaan):** Jingga senja memudar menjadi biru kelabu muram, angin berhenti.
8. **Flashback Bawah Pohon Pulau Majeti:** Cahaya keemasan sepia lembut penuh nostalgia.
9. **Epilog Hanacaraka:** Latar gelap hening beraksen emas redup, motif wayang halus, dan kaligrafi aksara bersinar.

### Sistem UI/UX
- **Main Menu:** Komposisi sinematis dengan latar Pulau Majeti/Keraton, partikel debu emas, siluet wayang, logo tipografi *Legenda Aji Saka*, serta tombol *Mulai Baru*, *Lanjutkan* (aktif jika save valid), *Bab Cerita*, *Pengaturan*, *Kredit*, dan *Keluar*.
- **Pause Menu (`ESC`):** *Lanjutkan*, *Simpan Permainan*, *Kitab Aksara*, *Pengaturan*, dan *Kembali ke Menu Utama*.
- **Settings UI:** Volume Master, BGM, SFX/Ambience, Kecepatan Teks, dan Mode Layar Penuh.

---

## 4. Desain Audio & Atmosfer

Karena seluruh paket audio DLC eksternal ditolak/ditahan demi kepatuhan lisensi, `AudioManager` menghasilkan **musik dan efek suara orisinal secara prosedural** di runtime menggunakan tangga nada autentik Jawa:
- **Laras Pelog & Slendro:** Instrumen sintetik bergaya *saron/gender* (metalofon harmonik lembut), *gong ageng* (resonansi bass dalam), *kendang* (perkusi taktis saat combat), serta *suling* halus.
- **6 Tema BGM Adaptif:** *Main Menu*, *Pulau Majeti (Tenang)*, *Medang Kamulan (Gelisah)*, *Istana Dewata Cengkar (Tegang)*, *Dua Kesetiaan (Emosional/Tragis)*, dan *Hanacaraka (Reflektif)*.
- **SFX Lengkap:** Klik UI kayu/gamelan, ketikan dialog lembut, langkah kaki, tebasan keris, lemparan tombak, gema wayang AOE, perisai, penyembuhan, hantaman, dan transisi bab.

---

## 5. Arsitektur Teknis Godot 4.7.2

```text
res://
├── assets/
│   ├── aji/            # Sprite, potret, pion wayang Aji Saka (orisinal)
│   ├── dora/           # Potret 4 ekspresi + 6 pose battle Dora (sliced dari Asset/)
│   ├── sembada/        # Potret 4 ekspresi + 8 pose battle + tombak Sembada
│   ├── portraits/      # Potret NPC/antagonis (Dewata Cengkar, Nyai Sengkeran, Patih Kamulan)
│   ├── enemies/        # Sprite battle musuh (Dewata Cengkar, Pengawal Istana)
│   ├── backgrounds/    # Latar 9 lokasi cerita (termasuk bg_hutan.jpg orisinal)
│   ├── kartu/          # 20 kartu aksara Jawa (orisinal)
│   └── ui/             # Aset UI dialog & combat (orisinal)
├── resources/
│   └── dialogues/      # Naskah cerita JSON per adegan (modular)
├── scenes/
│   ├── menus/          # main_menu.tscn, chapter_select.tscn, credits.tscn
│   ├── dialogue/       # dialogue_scene.tscn, special_cutscene.tscn
│   ├── exploration/    # exploration_scene.tscn
│   ├── combat/         # battle.tscn (dipertahankan juga di scenes/battle.tscn)
│   ├── ui/             # pause_menu.tscn, settings_overlay.tscn, transition_layer.tscn
│   └── map.tscn        # Peta Ekspedisi Nusantara
├── scripts/
│   ├── managers/       # game_manager.gd, scene_manager.gd, audio_manager.gd, save_manager.gd, quest_manager.gd
│   ├── data/           # story_flow.gd, character_db.gd, aksara.gd
│   ├── dialogue/       # dialogue_scene.gd, special_cutscene.gd
│   ├── exploration/    # exploration_scene.gd, interactable_hotspot.gd
│   ├── combat/         # combat_vfx.gd, battle_scene.gd
│   └── ui/             # ui_theme.gd, main_menu.gd, pause_menu.gd, settings_overlay.gd, kitab_overlay.gd
└── docs/               # Dokumentasi audit, lisensi, GDD, QA, roadmap
```

### Autoload Minimal & Terarah (`project.godot`)
1. `Game` (`scripts/game.gd` — bertindak sebagai `GameManager` & menjaga kompatibilitas penuh)
2. `AudioManager` (`scripts/managers/audio_manager.gd`)
3. `SaveManager` (`scripts/managers/save_manager.gd`)
4. `QuestManager` (`scripts/managers/quest_manager.gd`)
5. `SceneManager` (`scripts/managers/scene_manager.gd`)

### Sistem Save & Load (`SaveManager`)
- Menyimpan ke `user://aji_saka_save.json` dengan nomor versi skema (`schema_version: 1`) dan validasi integritas sebelum dimuat.
- Data tersimpan: `current_step_id`, `chapter_id`, `chapter_title`, `unlocked_chapters`, `tahap_aksara`, `tinta`, `lontar`, `active_quest`, `flags`, `map_state`, `timestamp`.
- Pengaturan disimpan terpisah di `user://aji_saka_settings.cfg` agar tidak hilang saat memulai *New Game*.
