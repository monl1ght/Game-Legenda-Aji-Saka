# SCRIPT & KOREOGRAFI CUTSCENE 2.5D — GUGURNYA DUA KESETIAAN (CHAPTER 7)

**Status Dokumen:** Naskah & Rancangan Produksi Cutscene 2.5D + VO (setelah duel `dua_kesetiaan` berakhir)  
**Target Pemutar Godot:** [`special_cutscene.gd`](../scripts/dialogue/special_cutscene.gd) (cutscene berlapis 2.5D + subtitle tersinkron VO) / video 2.5D  
**Titik Masuk Cerita:** Dimulai sesudah [`ch3_conflict.json`](../resources/dialogues/ch3_conflict.json) dan duel `dua_kesetiaan` (ketika benturan akhir memutus musik dan layar beralih ke pantai senja tanpa banner kemenangan).

---

## 1. Visi Emosional & Struktur Chapter 7

1. **Bagian I — Dialog Sebelum Duel (`ch3_conflict.json`, 9 klip VO):** Terpasang di dalam game. Menekankan kelelahan batin dan rasa berat hati dua sahabat — bukan amarah atau kebencian.
2. **Bagian II — Gameplay Duel (`dua_kesetiaan`):**
   - *Fase 1 — Keraguan:* serangan hati-hati & bertahan dengan iringan musik muram.
   - *Fase 2 — Pertarungan Sesungguhnya:* tempo meningkat seiring kelelahan keduanya.
   - *Fase 3 — Benturan Terakhir:* serangan terakhir beradu di tengah layar (`flash`), seluruh musik terputus, dan alur masuk langsung ke Cutscene 2.5D tanpa perayaan kemenangan.
3. **Bagian III — Special Cutscene 2.5D (`12` klip VO):** Mengganti narasi laporan moral dengan **keheningan**, **penyesalan yang manusiawi**, **kilas balik hangat di bawah pohon yang sama**, dan **kesetiaan hingga napas terakhir**.

---

## 2. Koreografi 5 Shot Cutscene 2.5D

| Shot | Panggung & Pencahayaan | Arahan Kamera, Gerak & Suara | Cue VO |
|---|---|---|---|
| **Shot 1 — Benturan Terakhir** | Langit merah matahari terbenam di Pulau Majeti (`twilight`) | *Wide shot* siluet benturan terakhir tombak dan keris, *flash* putih singkat, getaran kamera, pasir beterbangan, lalu kamera turun saat keduanya jatuh. Dentuman gong memutus seluruh musik — biarkan ombak terdengar beberapa detik sebelum narator masuk. | `cs_duel_narasi_01` |
| **Shot 2 — Ketika Amarah Telah Hilang** | Akar pohon beringin senja (*tanpa musik BGM*) | Dora bersandar pada akar beringin memegang sarung keris; Sembada gagal menopang tubuhnya. Kamera mendekat pelan ke wajah Dora yang khawatir melihat sahabatnya. **Jeda sunyi ~3 detik** setelah baris `cs_duel_03_dora`, lalu angin menggugurkan helai daun beringin melintas di depan kamera. | `cs_duel_01_dora`, `cs_duel_02_sembada`, `cs_duel_03_dora` |
| **Shot 3 — Dahulu, di Bawah Pohon yang Sama** | Transisi senja dingin → pagi hangat keemasan (`sepia` / *golden morning*) | Posisi pohon beringin & pantai tetap sama, tetapi ketiga sahabat berdiri sehat dan tersenyum saat Aji Saka menitipkan keris kepada Dora dan Sembada menepuk bahu Dora. Masuk melodi siter/gamelan `majeti` lembut + *reverb* tipis pada VO masa lalu. Di akhir shot, tahan senyum Dora lalu *match dissolve* wajah Dora masa lalu ke wajah terluka masa kini. | `cs_duel_narasi_02`, `cs_duel_04_aji`, `cs_duel_05_dora_muda`, `cs_duel_06_sembada_muda`, `cs_duel_07_dora_muda` |
| **Shot 4 — Percakapan Terakhir** | Senja biru keabu-abuan (`solemn`), musik kilas balik memudar habis | Keris pusaka terlepas pelan dari genggaman Dora jatuh ke pasir. Kamera mendekati mata Dora yang mulai kabur, jeda ~2 detik, lalu bergeser lembut ke Sembada. Sesudah ucapan Sembada, Dora tenang dan memejamkan mata, disusul Sembada menjatuhkan lengan dan memejamkan mata. **Tahan keheningan ~4–5 detik penuh tanpa dialog sebelum gerak berikutnya.** | `cs_duel_08_dora`, `cs_duel_09_sembada` |
| **Shot 5 — Pantai yang Kembali Sunyi** | Pantai menjelang malam (*blue-grey dusk* → hitam penuh) | Dimulai dari *close-up* keris pusaka di atas pasir, kamera mundur perlahan dan naik memperlihatkan tubuh Dora dan Sembada di bawah pohon beringin serta perahu Sembada yang tertambat kosong. Ombak memudar, layar hitam ditahan ~3 detik sebelum Chapter 8. | `cs_duel_narasi_03` |

---

## 3. Daftar Kebutuhan Layer Aset Visual (Usulan Produksi)

Seluruh layer karakter dipisahkan dari latar agar *parallax*, fokus kamera, dan transisi dapat diatur terpisah di Godot:

| Layer | Nama Aset Usulan | Kebutuhan Visual |
|---|---|---|
| `01` | `duel_final_clash` | Benturan terakhir, siluet karakter, pantai senja |
| `02` | `duel_twilight_background` | Laut, langit senja, garis cakrawala |
| `03` | `duel_banyan_midground` | Pohon beringin beserta akar |
| `04` | `duel_dora_wounded` | Dora terluka, bersandar pada akar |
| `05` | `duel_sembada_wounded` | Sembada terluka, menopang tubuh |
| `06` | `duel_flashback_background` | Pantai yang sama dalam suasana pagi |
| `07` | `duel_flashback_aji` | Aji Saka menyerahkan keris |
| `08` | `duel_flashback_dora` | Dora menerima keris |
| `09` | `duel_flashback_sembada` | Sembada berdiri dan tersenyum |
| `10` | `duel_keris_sand` | Keris pusaka tergeletak di pasir |
| `11` | `duel_dora_final` | Dora terbaring diam |
| `12` | `duel_sembada_final` | Sembada terbaring diam |
| `13` | `duel_night_background` | Pantai menjelang malam |
| `14` | `duel_foreground_particles` | Daun, pasir, dan partikel angin |

---

## 4. Naskah Lengkap VO & Tag ElevenLabs (Total 21 Klip)

> **Catatan Teknis ElevenLabs Eleven v3:** Berdasarkan pengujian di game ini, tag `[slowly]`, `[softly]`, dan `[weakly]` dapat mengecilkan volume keluaran suara. Khusus klip `19` dan `20`, uji hasil generasinya terlebih dahulu—bila suaranya terlalu pelan, hilangkan tag `[weakly]` / `[softly]` lalu atur jeda dengan `[pause]` serta tanda baca (`...`) agar volume tetap jelas sebelum tahap *mastering*.

### A. Sebelum Duel — `ch3_conflict.json` (9 Klip)
1. **`ch7_narasi_01` — NARATOR:**
   > Matahari semakin rendah di balik lautan. Sejak siang, Sembada telah berusaha membujuk Dora, tetapi sahabatnya itu tetap pada pendiriannya. [pause] Tak seorang pun menyangka bahwa pertemuan yang telah lama mereka nantikan akan berakhir seperti ini.
2. **`ch7_01_sembada` — SEMBADA:**
   > Sudah hampir malam, Dora. Apa kita harus terus berdebat seperti ini? Aku hanya ingin membawa keris itu pulang kepada Tuanku.
3. **`ch7_02_dora` — DORA:**
   > Kalau saja bukan keris itu yang kau minta, Sembada... Apa pun yang kumiliki di pulau ini akan kuberikan kepadamu.
4. **`ch7_03_sembada` — SEMBADA:**
   > Aku mengenalmu, Dora. Aku tahu kau tidak akan mengingkari janjimu. Tapi aku juga punya kewajiban kepada beliau. [pause] Jangan paksa aku mengambilnya sendiri.
5. **`ch7_04_dora` — DORA:**
   > Kau... sungguh akan melakukannya? Setelah sekian lama kita tidak bertemu, kau hendak menghunus senjata di hadapanku?
6. **`ch7_05_sembada` — SEMBADA:**
   > [sighs] Kau pikir aku menginginkan ini? Sepanjang perjalanan kemari, aku membayangkan kita akan bertemu lagi dan berbincang seperti dahulu. Bukan seperti ini, Dora.
7. **`ch7_06_dora` — DORA:**
   > Kalau begitu, jangan lakukan. Kumohon, Sembada... jangan maju lagi. Aku tidak ingin melukaimu.
8. **`ch7_07_sembada` — SEMBADA:**
   > [sighs] Maafkan aku, Dora. Aku tidak bisa kembali tanpa keris itu.
9. **`ch7_08_dora` — DORA:**
   > Mengapa harus begini, Sembada... [pause] Mengapa harus denganmu?

### B. Cutscene 2.5D Pasca-Duel (12 Klip)
10. **`cs_duel_narasi_01` — NARATOR:**
    > Satu benturan terakhir mengakhiri pertarungan mereka. [pause] Tombak Sembada terlepas dari genggamannya. Dora pun jatuh di dekat akar beringin. Keduanya terluka parah dan tak lagi sanggup berdiri.
11. **`cs_duel_01_dora` — DORA:**
    > [panting] Sembada... [pause] Kau masih bisa bangun?
12. **`cs_duel_02_sembada` — SEMBADA:**
    > [panting] Tidak... [pause] Dora, maafkan aku. Seharusnya aku tidak mengangkat senjata kepadamu.
13. **`cs_duel_03_dora` — DORA:**
    > Waktu melihat perahumu datang tadi... aku senang sekali, Sembada. [pause] Sudah lama aku menunggu kalian pulang.
14. **`cs_duel_narasi_02` — NARATOR:**
    > Dahulu, di bawah pohon yang sama, ketiga sahabat itu pernah berpisah. Saat itu, mereka masih berharap dapat bertemu kembali.
15. **`cs_duel_04_aji` — AJI SAKA:**
    > Dora, kutitipkan keris ini kepadamu. Jagalah baik-baik. Jangan kau serahkan kepada siapa pun sebelum aku sendiri datang mengambilnya.
16. **`cs_duel_05_dora_muda` — DORA:**
    > Baik, Tuanku. Berangkatlah dengan tenang. Aku akan menunggu kepulangan Paduka di sini.
17. **`cs_duel_06_sembada_muda` — SEMBADA:**
    > Jaga dirimu baik-baik, Dora. Kalau kami sudah kembali, kita duduk bersama lagi di bawah pohon ini.
18. **`cs_duel_07_dora_muda` — DORA:**
    > [chuckles] Jangan lama-lama. Aku bisa bosan sendirian di sini!
19. **`cs_duel_08_dora` — DORA:**
    > [weakly] Sembada... [pause] Kau masih di situ?
20. **`cs_duel_09_sembada` — SEMBADA:**
    > [softly] Aku di sini, Dora... Aku di sini.
21. **`cs_duel_narasi_03` — NARATOR:**
    > Malam pun tiba di Pulau Majeti. [pause] Sembada dan Dora telah mengembuskan napas terakhir mereka. Keris pusaka Aji Saka masih tergeletak utuh di antara keduanya. [long pause] Namun, tak seorang pun akan kembali untuk membawa kabar kepada beliau.
