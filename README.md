# LEGENDA AJI SAKA

**2D Story-Driven RPG · Cinematic Visual Novel · Tactical Turn-Based Aksara Card Combat**  
Dibangun menggunakan **Godot Engine 4.7.2** dengan arah visual **Javanese Vintage Fantasy**.

---

## Ringkasan Proyek

**Legenda Aji Saka** mengadaptasi cerita rakyat Jawa tentang kedatangan Aji Saka dan dua sahabat setianya (Dora dan Sembada), tumbangnya Prabu Dewata Cengkar yang lalim melalui siasat kain ikat kepala hingga ke Tebing Laut Selatan, serta tragedi dua kesetiaan di Pulau Majeti yang melahirkan 20 aksara Jawa (**Hanacaraka**).

Seluruh alur cerita dan percakapan diadaptasi secara setia dari dokumen sumber **`Script game.docx`** (struktur kronologi utama dengan *Flashback Pulau Majeti* menjelang akhir) dan **`Percakapan.docx`** (seluruh naskah dialog utuh, sekaligus dapat dimainkan sebagai **Vertical Slice: Prolog Pulau Majeti** di menu *Bab Cerita*).

---

## Fitur Utama

1. **Presentasi Sinematis *Javanese Vintage Fantasy***
   - Main Menu sinematis dengan latar Pulau Majeti, animasi kamera halus, filigri wayang, partikel emas, dan potret Aji Saka.
   - 7 ilustrasi latar lokasi khusus cerita (Pulau Majeti pagi & senja, Desa Medang Kamulan / Rumah Nyai Sengkeran, Istana Prabu Dewata Cengkar, Tebing Laut Selatan, Istana Raja Aji Saka, dan ruang Epilog Hanacaraka) ditambah latar hutan orisinal.
2. **Sistem Dialog & Cutscene Modular (`res://resources/dialogues/*.json`)**
   - 11 berkas naskah JSON terpisah, bebas hardcode.
   - Potret multi-karakter (`Aji Saka`, `Dora`, `Sembada`, `Prabu Dewata Cengkar`, `Nyai Sengkeran`, `Patih Kamulan`) dengan animasi bicara (*lip-sync*), pergantian ekspresi (`talk` / `angry`), kotak narator puitis, Log riwayat percakapan, Sembunyikan UI, Autoplay, dan Lewati.
   - **2 Cutscene Sinematis Khusus:** *Kain Ikat Kepala & Tebing Laut Selatan* (Dewata Cengkar menjadi buaya putih) serta *Epilog Hanacaraka True Ending* (kaligrafi 20 aksara Jawa & penghormatan *Serat Manik Moyo*).
3. **Eksplorasi 2D Interaktif & Peta Ekspedisi**
   - 4 area eksplorasi 2D (*Desa Medang Kamulan*, *Istana Aji Saka*, *Pulau Majeti POV Sembada*, dan *Vertical Slice Pulau Majeti POV Aji Saka*) dengan gerak karakter, objek penceritaan lingkungan, interaksi NPC, pelacak objektif (`QuestManager`), dan **Kitab Aksara**.
   - **Peta Ekspedisi Aksara (`scenes/map.tscn`)** tetap dapat diakses dari Main Menu dengan kabut penjelajahan, pion wayang Aji Saka, dan mini-kuis membaca aksara Jawa.
4. **Pertarungan Turn-Based Kartu Aksara Jawa (`scenes/battle.tscn`)**
   - Merangkai 2–5 kartu aksara Jawa (Nglegena) menjadi *Sabda* bermakna (*Serang Jarak Jauh*, *Kombo Jarak Dekat*, *Sabda Spesial / Pusaka AOE*, *Lindung*, dan *Pulih*).
   - Integrasi penuh sprite animasi **Aji Saka**, **Sembada**, **Dora** (6 pose keris), **Pengawal Istana**, dan **Prabu Dewata Cengkar**.
   - **Duel Klimaks Babak III (*Dua Kesetiaan* — Sembada vs Dora):** mempertahankan hasil tragedi cerita sumber melalui animasi benturan terakhir di mana keduanya sama-sama gugur (*Pa Dha Ja Ya Nya — Ma Ga Ba Tha Nga*).
5. **Audio Prosedural Gamelan Jawa & Sistem Save/Load**
   - `AudioManager` mensintesis 8 tema BGM laras *Pelog/Slendro*, 2 ambient alam (angin & ombak laut), serta 13 SFX UI/dialog/combat secara 100% orisinal.
   - `SaveManager` menyimpan progres kampanye (`user://aji_saka_save.json` dengan cadangan validasi) dan pengaturan audio/tampilan (`user://aji_saka_settings.cfg`).

---

## Kontrol Permainan

| Konteks | Aksi | Tombol / Input |
| :--- | :--- | :--- |
| **Umum** | Jeda / Pause Menu | `ESC` |
| **Dialog & Cutscene** | Lanjutkan teks / lewati ketikan | `Klik Kiri` / `Spasi` / `Enter` |
| **Dialog** | Log / Sembunyikan UI / Otomatis / Lewati | Ikon pojok atas layar |
| **Eksplorasi 2D** | Berjalan ke kiri / kanan | `A` / `D`, `←` / `→`, atau `Klik Lantai` |
| **Eksplorasi 2D** | Interaksi NPC / Objek | `E`, `Spasi`, atau `Klik Penanda` |
| **Pertempuran** | Pilih kartu / saran sabda / target / Ucapkan | `Klik Kiri` pada kartu, papan sabda, musuh, dan tombol `UCAPKAN` / `KOCOK` |

---

## Instalasi, Menjalankan, & Build (Windows)

### Menjalankan di Godot Editor
1. Pastikan **Godot Engine 4.7.2** terpasang.
2. Buka Godot → *Import* → pilih `aji_saka/project.godot`.
3. Tekan **F5** untuk menjalankan dari Main Menu (`res://scenes/menus/main_menu.tscn`).

### Menjalankan via Command Line
```powershell
& "Godot_v4.7.2-stable_win64.exe" --path "path\to\aji_saka"
```

### Build / Export Windows PC
1. Di Godot Editor, buka **Project → Export → Add → Windows Desktop**.
2. Pastikan Export Templates untuk Godot `4.7.2.stable` telah terpasang.
3. Aktifkan *Embed PCK* (opsional) dan klik **Export Project** ke `LegendaAjiSaka.exe`.

---

## Struktur Proyek & Dokumentasi

- `scenes/` — Scene Main Menu, Bab Cerita, Kredit, Dialog, Cutscene Khusus, Eksplorasi 2D, Peta Ekspedisi, dan Pertempuran.
- `scripts/` — Autoload managers (`AudioManager`, `SaveManager`, `QuestManager`, `Game`, `SceneManager`), data karakter & alur cerita, dialog, eksplorasi, combat, dan UI.
- `resources/dialogues/` — 11 berkas JSON naskah cerita modular.
- `assets/` — Seluruh aset visual orisinal (0 aset DLC tidak berlisensi).
- `docs/` — Dokumentasi studio lengkap:
  - `docs/PROJECT_AUDIT.md`
  - `docs/ASSET_INVENTORY.md`
  - `docs/DLC_ASSET_INVENTORY.md`
  - `docs/ASSET_LICENSE_REGISTER.md`
  - `docs/ASSET_INTEGRATION_LOG.md`
  - `docs/STORY_ANALYSIS.md`
  - `docs/GAME_DESIGN_DOCUMENT.md`
  - `docs/DEVELOPMENT_ROADMAP.md`
  - `docs/QA_TEST_REPORT.md`

---

## Kepatuhan Lisensi & Known Issues

- **Lisensi Aset:** 100% aset dalam build adalah aset orisinal proyek dan audio prosedural. Seluruh 237 paket pada direktori DLC RPG Maker MZ eksternal telah diaudit dan **tidak diintegrasikan** karena keterbatasan EULA RPG Maker-only / status verifikasi pembelian (lihat `docs/ASSET_LICENSE_REGISTER.md`).
- **Known Issues:**
  - Rendering aksara Jawa Unicode bergantung pada font sistem Windows (`Javanese Text` / `Noto Sans Javanese`); jika dimainkan pada OS tanpa font aksara Jawa, letakkan `NotoSansJavanese-Regular.ttf` (OFL) pada `res://assets/fonts/` (kartu aksara di pertempuran tetap tampil penuh karena berbasis tekstur gambar).
  - Penghentian paksa window dengan `--quit-after` mencatat 2 objek cache Audio/Font pada cleanup exit Godot; tidak memengaruhi performa runtime permainan normal.
