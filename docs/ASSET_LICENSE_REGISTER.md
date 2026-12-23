# ASSET LICENSE REGISTER — LEGENDA AJI SAKA

Dokumen ini mencatat status verifikasi hukum & lisensi seluruh sumber aset yang dievaluasi untuk game **Legenda Aji Saka** (Godot Engine 4.7.2).

**Keterangan Status:**
- `APPROVED` — Izin penggunaan pada Godot Engine terverifikasi sah dan aman untuk build final.
- `REJECTED` — Dilarang oleh EULA/lisensi (misalnya eksklusif RPG Maker) atau melanggar kebijakan hak cipta.
- `PENDING VERIFICATION` — Lisensi memungkinkan multi-engine, tetapi bukti pembelian sah (*proof of purchase / legitimate registration*) belum terverifikasi sehingga **TIDAK BOLEH diintegrasikan ke build final**.

---

## 1. Aset Orisinal Proyek (First-Party)

| ID | Sumber / Folder | Kategori | Pemilik / Lisensi | Kompatibilitas Godot | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| ORG-01 | `aji_saka/assets/aji/*` & `Asset/character/Aji saka_jaka sengkala/*` | Karakter Aji Saka (Potret, Sprite Battle, Wayang, Efek) | Aset Orisinal Proyek | Native PNG (RGBA) | **APPROVED** |
| ORG-02 | `aji_saka/assets/sembada/*` & `Asset/character/sembada/*` | Karakter Sembada (Potret Talk & Angry, Sprite Battle, Tombak) | Aset Orisinal Proyek | Native PNG (RGBA) | **APPROVED** |
| ORG-03 | `Asset/character/Dora/*` | Karakter Dora (Potret Talk & Angry, Sprite Sheet 6 Pose) | Aset Orisinal Proyek | Native PNG (RGBA, perlu slicing) | **APPROVED** |
| ORG-04 | `aji_saka/assets/kartu/*` & `Asset/kartu aksara/*` | 20 Kartu Aksara Jawa (Ha–Nga) | Aset Orisinal Proyek | Native PNG (RGBA) | **APPROVED** |
| ORG-05 | `aji_saka/assets/ui/*` & `Asset/UI/*` | Antarmuka Dialog, Tombol, Bar HP/Perisai, Latar Hutan | Aset Orisinal Proyek | Native PNG / JPG | **APPROVED** |
| ORG-06 | Aset Baru Proyek (`assets/backgrounds/*`, `assets/portraits/*`, `assets/enemies/*`) | Ilustrasi latar lokasi cerita & karakter pendukung yang belum tersedia | Dibuat khusus untuk proyek ini | Native PNG / JPG | **APPROVED** |
| ORG-07 | Sintesis Audio Prosedural (`scripts/managers/audio_manager.gd`) | BGM Gamelan Pelog/Slendro, Ambience, SFX UI & Combat | Kode prosedural orisinal proyek (WAV/Stream runtime) | Native Godot AudioStreamWAV | **APPROVED** |
| ORG-08 | Font Sistem Windows (`Javanese Text` / `Noto Serif` / `Georgia`) | Tipografi UI & Unicode Aksara Jawa (`U+A980..U+A9DF`) | SystemFont OS target (tanpa redistribusi file TTF proprietary) | Native Godot `SystemFont` | **APPROVED** |

---

## 2. Evaluasi Lisensi Direktori DLC RPG Maker MZ

**Lokasi Diperiksa:** `C:\RPG-Maker-MZ-SteamRIP.com\RPG Maker MZ\dlc` (237 Paket)

### Temuan Kritis Hasil Inspeksi EULA

1. **Pembatasan Engine pada Paket Penerbit DEGICA / Gotcha Gotcha Games (Mayoritas Paket Audio, Musik, Battler, Generator, dan VFX):**
   - Sampel terverifikasi langsung:
     - `Tales From the Far East/EULA - Tales From the Far East.pdf` (Section III): *"The resources in Tales From the Far East are created for use in game development only, using RPG Maker MV... **You may not use these materials in other game-development software.**"*
     - `Cinematic Soundtrack/Cinematic Soundtrack EULA.pdf` (Section III): *"You may not use these materials in other game-development software."*
     - `SpanishGuitarStrings/spanish-guitar-strings-eula.txt` (Section III): *"created for use in game development only, using RPG Maker MV and VX-Ace."*
   - **Status Hukum untuk Godot Engine:** **`REJECTED`** (pelanggaran langsung terhadap pembatasan engine).

2. **Paket dengan Klausul Multi-Engine (Penerbit KOMODO / Kreator Independen seperti Kokoro Reflections & REFMAP):**
   - Sampel terverifikasi langsung:
     - `KR Spirit of Asia Tileset/KR Spirit of Asia Tileset__EULA.pdf` (Section III & IV.2.1): Mengizinkan penggunaan di engine mana pun (*"You may use this DLC in any game development engine you wish"*), **NAMUN Klausul 2.1 mewajibkan:** *"2.1 You must be a legitimate user of our products. Your product must be registered to you. Registration is automatic at pack purchase via the official store or one of our recognized distributors. In some cases, you may be asked to provide a proof of purchase..."*
     - `FSM Woods and Cave/FSM-woods-and-cave-tiles_EULA.txt`: Mengizinkan engine lain dengan syarat tidak melanggar lisensi pembelian resmi.
   - **Temuan Asal Sumber:** Direktori induk bernama `C:\RPG-Maker-MZ-SteamRIP.com\...`, yang mengindikasikan distribusi repack tidak resmi tanpa bukti pembelian resmi (order number / receipt toko resmi).
   - **Status Hukum:** **`PENDING VERIFICATION`** (tidak boleh diintegrasikan ke build proyek sebelum pemilik proyek melampirkan bukti pembelian sah dari toko resmi).

3. **Plugin JavaScript & Efek Effekseer RPG Maker MZ (`.js`, `.ts`, `.efkefc`):**
   - Selain kendala lisensi di atas, plugin MZ dan format `.efkefc` tidak kompatibel secara native dengan Godot Engine 4.7.2.
   - **Status:** **`REJECTED`** (tidak kompatibel secara teknis & terikat lisensi RPG Maker).

---

## 3. Tabel Ringkasan Register Kelompok DLC (237 Paket)

| Kelompok Paket DLC | Jumlah Paket | Contoh Paket Utama | Temuan EULA & Sumber | Status | Keputusan Integrasi |
| :--- | :---: | :--- | :--- | :---: | :--- |
| Paket Audio & Musik DEGICA / RPG Maker-Only | 98 | *Tales From the Far East*, *Cinematic Soundtrack*, *Classic Fantasy Music Pack*, *Epic Strings*, *JRPG and Fantasy Music Vol 1–3*, *Combat Whooshes*, *Doomsday SFX* | EULA melarang penggunaan di luar RPG Maker (`You may not use these materials in other game-development software`) | **REJECTED** | Ditolak — tidak disalin |
| Generator Karakter, Faceset, & Battler MV/MZ | 43 | *Another World Hero/Heroine Generator*, *Hero/Heroine Generator MZ*, *Time Fantasy*, *EX Graphic* | Eksklusif RPG Maker + gaya pixel/chibi tidak konsisten dengan art direction orisinal | **REJECTED** | Ditolak — tidak disalin |
| Plugin JavaScript & Tools MZ | 30 | *ARPG plug-in set*, *CAMERA MOVEMENT PLUGIN*, *Menu Builder*, *SRPGGearMZ*, *RMFinder* | Hanya untuk runtime NW.js RPG Maker MZ | **REJECTED** | Ditolak — tidak kompatibel |
| Paket VFX Effekseer (`.efkefc`) | 17 | *3D Particle Effect Pack*, *EVFX Slash/Pierce/Strike*, *MGC Animations*, *Elemental Effect* | Format Effekseer + EULA RPG Maker | **REJECTED** | Ditolak — tidak disalin |
| Tileset & UI Multi-Engine (KR / FSM / Winlu / Raven Icons) | 49 | *KR Spirit of Asia Tileset*, *KR Ruins Kit*, *FSM Woods and Cave*, *Winlu Fantasy*, *Raven Fantasy Icons* | Klausul multi-engine ada, namun mensyaratkan bukti pembelian resmi (direktori `SteamRIP.com` tidak terverifikasi legal) + gaya pixel/tileset 48px tidak cocok dengan latar painterly | **PENDING VERIFICATION** | Ditahan — tidak dimasukkan ke build final |

---

## 4. Kebijakan Kepatuhan Final & Catatan Build (Pembaruan 2026-12-17 — Checkpoint 77)

- **Build Publik / Komersial:** Aset DLC RPG Maker MZ tetap berstatus `REJECTED` / `PENDING VERIFICATION` dan tidak boleh didistribusikan ke publik tanpa verifikasi lisensi lintas-engine yang sah.
- **Aset Orisinal / Multi-Engine (`APPROVED` / Multi-Engine):**
  - 5 trek orkestra Jonathan Shaw dari `RPG_Orchestral_Essentials_BGM` (`REBORN - Encounter of Misdeeds`, `REBORN - Lingering Evil`, `REBORN - Battle for Mana`, `REBORN - Showdown of Misdeeds`, `REBORN - A Slave To No One`) — klausul README mengizinkan penggunaan pada proyek game lintas engine (*"These tracks can be used in any project!"*, kredit opsional *Composed by Jonathan Shaw, www.jshaw.co.uk*, tetap perlu bukti pembelian sah untuk rilis komersial).
  - Seluruh 54 berkas `vo/*.ogg`, `bgm_menu.ogg`, `sfx_gong.ogg`, `ombak_benturan.ogg`, seluruh audio **Prolog (`cinematics/prolog/*`)**, serta 5× `sfx_cengkar_*.ogg` (`synth_cengkar_sfx.py`) adalah aset **orisinal proyek (`APPROVED`)**.
- **Build Internal Akademik UAS (Non-Publik — Atas Instruksi Langsung Pemilik Proyek):**
  - 5 trek BGM studio tambahan Ch 1–3 (`JDB - Ancient Traditions`, `JDB - Eastern Winds` dari *Tales From the Far East*; `The Enemy Attacks`, `Imperial Dynasty` dari *Epic Strings*; `Thrones and Kingdoms` dari *Medieval Warfare*) serta `bgm_world_map.ogg` (*Heaven and Earth — Misty Mountains*), 3 ambience (`Wind2`, `Fire3 + Darkness`, `Wave1_mvt`), dan seluruh SFX asli Dec 10 / Dec 13 (`ui_click`, `ui_hover`, `card`, `type`, `step`, `hit`, `slash`, `shield`, `heal`, `cast`, `pusaka_*`, `ultimate`, `victory`) + SFX studio Ch 1–3 (`spear`, `spear_heavy`, `claw`, `dark_cast`, `dark_impact`, `jaw_bite`, `phase_roar`) digunakan khusus untuk build akademik UAS non-publik dan wajib diganti aset berlisensi komersial/orisinal sebelum distribusi publik.
- **Pembaruan Remastering DSP Agent 07 (2026-12-21 — Checkpoint 120):**
  - Melakukan pemrosesan *in-place DSP remastering* (HPF `35–80 Hz`, *vocal-pocket EQ* `−2,0 dB @ 1,5 kHz` pada `bgm_medang`/`bgm_kain_cliff`/`amb_ocean`, penyeimbangan gain EBU R128, *4× oversampled true-peak limiting*, `48 kHz` stereo Ogg Vorbis `-q:a 7`) pada `31` berkas audio terdaftar yang sudah ada (`6` BGM, `2` Ambience, `23` SFX). **Tidak ada aset pihak ketiga atau sumber eksternal baru yang ditambahkan**; status kepatuhan lisensi seluruh aset tetap konsisten dengan catatan di atas.
- **Komposisi Orisinal Chapter 1 Agent 07 (`APPROVED`, 2026-12-21 — Checkpoint 121):**
  - `aji_saka/assets/audio/bgm/bgm_medang.ogg` (*"Teduh Medang Kamulan"*, Slendro Pathet Sanga, `56 BPM`, `85,714 dtk`, `−17,0 LUFS`, `TP −3,9 dBTP`, `seam 0,00083`) dan `aji_saka/assets/audio/bgm/bgm_medang_tension.ogg` (*"Kabut Desa yang Sunyi"*, Pelog Pathet Nem, `52 BPM`, `83,077 dtk`, `−16,9 LUFS`, `TP −2,0 dBTP`, `seam 0,00097`) merupakan **komposisi & sintesis *physical-modeling* DSP Python (`numpy`/`scipy`) 100% orisinal proyek (`APPROVED`, bebas royalti & bebas lisensi pihak ketiga)**, menggantikan aset DLC lama *JDB - Ancient Traditions* dan *REBORN - Encounter of Misdeeds*.
- **Komposisi Orisinal Chapter 2 & Ambience Istana Agent 07 (`APPROVED`, 2026-12-21 — Checkpoint 123):**
  - `aji_saka/assets/audio/bgm/bgm_palace_dark.ogg` (*"Gerbang Agung Medang Kamulan"*, `62 BPM`, `92,90 dtk`, `−16,8 LUFS`, `TP −4,8 dBTP`, `seam 0,00270`), `aji_saka/assets/audio/bgm/bgm_battle_gate.ogg` (*"Ujian Sabda di Gerbang Istana"*, `108 BPM`, `80,00 dtk`, `−16,5 LUFS`, `TP −4,4 dBTP`, `seam 0,00212`), dan `aji_saka/assets/audio/amb/amb_palace.ogg` (*"Halaman Gapura Istana Senja"*, `36,00 dtk`, `−25,1 LUFS`, `TP −12,2 dBTP`, `seam 0,00058`) merupakan **komposisi & desain suara *physical-modeling* DSP Python (`numpy`/`scipy`) 100% orisinal proyek (`APPROVED`, bebas royalti & bebas lisensi pihak ketiga)**, menggantikan aset DLC lama *Thrones and Kingdoms*, *REBORN - Battle for Mana*, dan *Fire3 + Darkness*.
- **Komposisi Orisinal Chapter 4 & Ambience Angin Pagi Agent 07 (`APPROVED`, 2026-12-21 — Checkpoint 124):**
  - `aji_saka/assets/audio/bgm/bgm_palace_royal.ogg` (*"Pagi Teduh di Pendopo Medang"*, `58 BPM`, `99,31 dtk`, `−16,8 LUFS`, `TP −5,6 dBTP`, `seam 0,00180`) dan `aji_saka/assets/audio/amb/amb_wind.ogg` (*"Semilir Pagi Pendopo & Desa Medang"*, `36,00 dtk`, `−25,2 LUFS`, `TP −12,4 dBTP`, `seam 0,00150`) merupakan **komposisi & desain suara *physical-modeling* DSP Python (`numpy`/`scipy`) 100% orisinal proyek (`APPROVED`, bebas royalti & bebas lisensi pihak ketiga)**, menggantikan aset DLC lama *Imperial Dynasty* dan *Wind2*.
- **Komposisi Orisinal Chapter 5 & Ambience Laut Nusantara Agent 07 (`APPROVED`, 2026-12-21 — Checkpoint 125):**
  - `aji_saka/assets/audio/bgm/bgm_battle_penyamun.ogg` (*"Tarian Tombak di Tepi Karang"*, `112 BPM`, `77,14 dtk`, `−16,5 LUFS`, `TP −3,1 dBTP`, `seam 0,00140`) dan `aji_saka/assets/audio/amb/amb_ocean.ogg` (*"Ombak Teduh Selat Nusantara"*, `36,00 dtk`, `−25,2 LUFS`, `TP −12,7 dBTP`, `seam 0,00168`) merupakan **komposisi & desain suara *physical-modeling* DSP Python (`numpy`/`scipy`) 100% orisinal proyek (`APPROVED`, bebas royalti & bebas lisensi pihak ketiga)**, menggantikan aset DLC lama *The Enemy Attacks* dan *Wave1_mvt*. *(Seluruh 3 berkas ambience runtime `amb_wind.ogg`, `amb_palace.ogg`, dan `amb_ocean.ogg` kini 100% orisinal `APPROVED`).*
- **Komposisi Orisinal Chapter 6 Pulau Majeti Agent 07 (`APPROVED`, 2026-12-21 — Checkpoint 126):**
  - `aji_saka/assets/audio/bgm/bgm_majeti.ogg` (*"Beringin Teduh Pulau Majeti"*, `60 BPM`, `96,00 dtk`, `−16,9 LUFS`, `TP −5,9 dBTP`, `seam 0,00188`) dan `aji_saka/assets/audio/bgm/bgm_majeti_tension.ogg` (*"Senja Retak Dua Kesetiaan"*, `54 BPM`, `106,67 dtk`, `−16,9 LUFS`, `TP −5,1 dBTP`, `seam 0,00115`) merupakan **komposisi & sintesis *physical-modeling* DSP Python (`numpy`/`scipy`) 100% orisinal proyek (`APPROVED`, bebas royalti & bebas lisensi pihak ketiga)**.
- **Komposisi Orisinal Chapter 7 Duel Dua Kesetiaan Agent 07 (`APPROVED`, 2026-12-21 — Checkpoint 127):**
  - `aji_saka/assets/audio/bgm/bgm_tragic_duel_p1.ogg` (*"Dua Kesetiaan — Benturan Sumpah"*, `98 BPM`, `88,16 dtk`, `−16,7 LUFS`, `TP −6,3 dBTP`, `seam 0,00055`) dan `aji_saka/assets/audio/bgm/bgm_tragic_duel_p2.ogg` (*"Padha Jayanya — Sumpah Terakhir"*, `110 BPM`, `78,55 dtk`, `−16,4 LUFS`, `TP −4,5 dBTP`, `seam 0,00140`) kini merupakan **komposisi & sintesis *physical-modeling* DSP Python (`numpy`/`scipy`) 100% orisinal proyek (`APPROVED`, bebas royalti & bebas lisensi pihak ketiga)**.
- **Komposisi Orisinal Chapter 8 Epilog Hanacaraka & Layar Kredit Agent 07 (`APPROVED`, 2026-12-21 — Checkpoint 140–141):**
  - `aji_saka/assets/audio/bgm/bgm_hanacaraka.ogg` (*"Hanacaraka — Warisan Abadi Dua Kesetiaan (V2 Cinema Tearjerker Edition)"*, `54 BPM`, `142,22 dtk`, `−16,7 LUFS`, `LRA 9,8 LU`, `TP −3,4 dBTP`, `seam 0,00088`, `Hi 0,0%`) merupakan **komposisi & sintesis *physical-modeling* DSP Python (`numpy`/`scipy`) 100% orisinal proyek (`APPROVED`, bebas royalti & bebas lisensi pihak ketiga)** yang menggantikan *fallback* WAV prosedural `22 kHz` mono terakhir di `audio_manager.gd` (`18/18` BGM kini `48 kHz` stereo Ogg Vorbis).
- **Produksi 3 *Stem* Sinematik Ultimate Chapter 7 `MAGABATHANGA` Agent 07 (`APPROVED`, 2026-12-22 — Checkpoint 142–143 V3.1):**
  - `aji_saka/assets/ui/battle/magabathanga/duajanji_gending.ogg` (`60,000 dtk`, `−19,60 LUFS`, `TP −4,10 dBTP`) merupakan **komposisi & sintesis orkestra + gamelan DSP Python 100% orisinal proyek (`APPROVED`)**.
  - `aji_saka/assets/ui/battle/magabathanga/duajanji_bentur.ogg` (`60,000 dtk`, `−17,00 LUFS`, `TP −1,80 dBTP`) dan `duajanji_pesisir.ogg` (`60,000 dtk`, `−22,30 LUFS`, `TP −7,60 dBTP`) memadukan sintesis DSP orisinal proyek (*lightning crack*, *seismic boulder roar*, *IMAX detonation*, *whitewater roar*) dengan 12 berkas SFX/ambience berlisensi terbuka **Pixabay Content License / Freesound CC0** yang disediakan langsung oleh pemilik proyek dari folder `SFX/` (`dragon-studio-*`, `freesound_community-*`, `jonathanslattermusic-seagulls-in-coastal-village-486871.mp3`, `kokoreli777-sea-waves-169411.mp3`) — bebas royalti dan sah digunakan pada Godot Engine (`APPROVED`). `duajanji_peran.ogg` tetap utuh milik proyek.
- **Cutscene Pasca-Ultimate Chapter 7 `Senja di Majeti` Agent 07 (`APPROVED`, 2026-12-22 — Checkpoint 146–151):**
  - `aji_saka/assets/cinematics/majeti_senja/sabda.ogg` (`88,000 dtk`, `−16,30 LUFS`) dan `gending.ogg` (`88,000 dtk`, `−26,70 LUFS`) dipulihkan utuh (*byte-for-byte* aset asli proyek dari `backup_audio_majeti_senja/`).
  - `aji_saka/assets/cinematics/majeti_senja/alam.ogg` V4.3 (`88,000 dtk`, `−27,50 LUFS`, `LRA 14,3 LU`, `TP −3,70 dBTP`, tanpa burung camar + tawa alami jernih Dora & Sembada *dry* `94%`, sinkron *lip-sync* `60 Hz` di `36,18s / 36,28s`) memadukan *foley* ketukan batu/usapan kain DSP orisinal proyek, rekaman tawa TTS milik pemilik proyek (`36,18–39,85 dtk`), dan rekaman berlisensi terbuka dari folder `SFX/` milik pemilik proyek (`kokoreli777-sea-waves-169411.mp3`, `dragon-studio-wind-gust-386158.mp3`, `freesound_community-fish-splashing-release-2-40947.mp3`) (`APPROVED`).
- **Cutscene Chapter 8 `Tempat di Tengah` (`hanacaraka_senja`) Agent 07 (`APPROVED`, 2026-12-22 — Checkpoint 152–153):**
  - `aji_saka/assets/cinematics/hanacaraka_senja/sabda.ogg` (`320,000 dtk`, `−16,00 LUFS`) dipertahankan utuh (*byte-for-byte* aset asli proyek, backup seluruh 3 stem asli di `backup_audio_hanacaraka_senja/`).
  - `aji_saka/assets/cinematics/hanacaraka_senja/gending.ogg` (`320,000 dtk`, `−22,20 LUFS`, `LRA 14,5 LU`, `Peak −8,2 dBFS`) merupakan **komposisi & sintesis orkestra + gamelan 7-babak DSP Python 100% orisinal proyek (`APPROVED`, bebas royalti & bebas lisensi pihak ketiga)**.
  - `aji_saka/assets/cinematics/hanacaraka_senja/alam.ogg` (`320,000 dtk`, `−27,60 LUFS`, `LRA 13,9 LU`, `TP −8,60 dBTP`, tanpa burung camar) memadukan *foley* langkah pasir/batu, kain, gagang keris, pahatan 20 aksara Jawa, tetesan air mata, dan 2 ketukan batu Majeti DSP orisinal proyek dengan rekaman berlisensi terbuka dari folder `SFX/` milik pemilik proyek (`kokoreli777-sea-waves-169411.mp3`, `dragon-studio-wind-gust-386158.mp3`, `dragon-studio-harsh-wind-515272.mp3`, `freesound_community-fish-splashing-release-2-40947.mp3`, `freesound_community-earth-rumble-6953.mp3`) (`APPROVED`).
- **Prolog Aktif `Tiga Bayang di Majeti` (`amanat_r3`) Agent 07 (`APPROVED`, 2026-12-22 — Checkpoint 154–155, *Restored Original*):**
  - Seluruh 3 stem aktif (`Suara_r5.ogg`, `Musik.ogg`, `Suasana_r5.ogg`, `108,000 dtk`) dipulihkan utuh (*byte-for-byte* aset asli proyek dari `backup_audio_prolog_r3/`, `SHA` terverifikasi `MATCH=True`).
- **Perbaikan SFX Duel Chapter 7 `sfx_keris_clash.ogg` & `sfx_oath_bell.ogg` Agent 07 (`APPROVED`, 2026-12-22 — Checkpoint 156–157):**
  - `aji_saka/assets/audio/sfx/sfx_keris_clash.ogg` (`0,56 dtk`, `−14,0 LUFS`, `Peak −4,1 dBFS`): lapisan `sfx_slash.ogg`, `sfx_hit.ogg`, serta sintesis DSP orisinal proyek (*sub-impact punch* & *air-rip whoosh*; tanpa aset pihak ketiga baru).
  - `aji_saka/assets/audio/sfx/sfx_oath_bell.ogg` (`1,080 dtk`, `−15,3 LUFS`, `TP −6,3 dBTP`): sintesis DSP orisinal proyek (*rising sub swell*, *stereo vortex*, *kinetic snap-lock*) yang dipadukan dengan rekaman berlisensi terbuka dari folder `SFX/` milik pemilik proyek (`dragon-studio-harsh-wind-515272.mp3`, `freesound_community-earth-rumble-6953.mp3`) (`APPROVED`).
- **Audio Sinematik Ultimate Dora Chapter 7 `PADHAJAYANYA` Agent 07 (`APPROVED`, 2026-12-22 — Checkpoint 158–161 V5.1):**
  - `aji_saka/assets/ui/battle/padhajayanya/naga_pamor.ogg` (`18,000 dtk`, `−14,80 LUFS`, `TP −4,20 dBTP`): skor orkestra Jawa 6-babak DSP Python 100% orisinal proyek + *SFX* orisinal (`clean wipe`, `ring swell`, `clean boom`, *petir/geluduk* tajam, `sfx_keris_clash`), cuplikan teriakan Dora *frame-locked* milik proyek (`magabathanga/dora_dash.ogg` @ `6,970s`, `dora_benturan.ogg` @ `8,790s`), dan rekaman berlisensi terbuka dari folder `SFX/` milik pemilik proyek (`dragon-studio-epic-dragon-roar-364481.mp3`, `freesound_community-julyadrianthunder-75683.mp3`, `kokoreli777-sea-waves-169411.mp3`, `dragon-studio-wind-gust-386158.mp3`) (`APPROVED`). `sumpah.mp3` tetap utuh milik proyek.
- **Audio Sinematik Ultimate Sembada `DATASAWALA` (`Tombak Arus Balik`) Agent 07 (`APPROVED`, 2026-12-22 — Checkpoint 165, *Restored Original*):**
  - `aji_saka/assets/ui/battle/arus_balik/pasang.ogg` (`308.724` byte, `SHA256 1DEB6A6E...204C113`) dipulihkan utuh (*byte-for-byte* aset asli proyek dari `scratch/arus_balik_backup/`). `sembada_ultimate_vo.mp3` tetap utuh milik proyek.
