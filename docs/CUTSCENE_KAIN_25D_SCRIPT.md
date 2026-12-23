# SCRIPT & KOREOGRAFI CUTSCENE 2.5D — KAIN IKAT KEPALA & TEBING LAUT SELATAN (CHAPTER 3)

**Status Dokumen:** Siap Produksi Video 2.5D + VO (pengganti *placeholder* sprite pada [`special_cutscene.gd`](../scripts/dialogue/special_cutscene.gd) saat aset video `.ogv` selesai dirender)  
**Target Pemutar Godot:** [`video_cutscene.gd`](../scripts/dialogue/video_cutscene.gd) (`"type": "video"`, `.ogv` `1920×1080` / `2560×1440` `16:9`)  
**Gaya Visual:** Hybrid 3D + 2.5D Cel-Shaded sinematik (mengikuti referensi resmi [`prolog_cinematic/SCRIPT.md`](../../prolog_cinematic/SCRIPT.md))  
**Titik Masuk Cerita:** Langsung menyambung sesudah baris penutup [`ch3_after_boss.json`](../resources/dialogues/ch3_after_boss.json) (`ch3_after_04_cengkar`) dan berakhir sebelum [`ch1_coronation.json`](../resources/dialogues/ch1_coronation.json).

---

## 1. Busur Emosi & Titik Kunci Adegan

1. **Prabu tidak sabar menyantap:** Setelah melihat Aji Saka berlutut berpura-pura kalah, nafsu dan rasa lapar Prabu Dewata Cengkar mengalahkan kewaspadaannya.
2. **Tertutup kesombongan & tawa meremehkan:** Baginya, kain ikat kepala kecil hanya formalitas remeh sebelum memangsa korbannya.
3. **Menarik sangat cepat — kain memanjang tak berujung:** Prabu menyambar dan menarik ujung kain dengan sangat cepat sambil tertawa angkuh; saking sombong dan tergesa-gesa, ia tidak sadar kain batik *parang* itu terus mengulur keluar balairung, gerbang istana, hingga bukit Medang Kamulan.
4. **Terlambat sadar di tepi jurang:** Ketika kain tak kunjung habis dan tawanya patah oleh amarah, pijakan tebing Laut Selatan di belakang tumitnya sudah hilang. Ia terjun ke ombak gelap dan menjelma menjadi Buaya Putih.

---

## 2. Peta Koreografi 7 Shot (2.5D / 3D Parallax)

Perkiraan durasi total video: **~32 – 38 detik** (16:9 sinematik, tanpa teks kotak dialog agar visual 2.5D tampil penuh; seluruh cerita dibawa oleh VO + SFX + musik).

| Shot | Perkiraan Waktu | Atmosfer & Panggung | Koreografi Visual & Kamera 2.5D | Cue VO |
|---|---|---|---|---|
| **Shot 1** | `00:00 – ~00:06` | **Singgasana Gelap** (`crimson` + bara api obor) | Aji Saka masih berlutut tenang di lantai batu memegang satu ujung ikat kepala. Dari sudut *low-angle*, Prabu Dewata Cengkar mencondongkan tubuh ke depan, mata oranye menyala buas, menyambar ujung kain lainnya tanpa ragu. | `cs_kain_narasi_01` |
| **Shot 2** | `~00:06 – ~00:11` | **Balairung Istana** (*camera whip-pan* cepat) | Close-up menyeringai Prabu sambil berbalik dan menghentak kain dengan cepat. Kain batik berkelebat memancarkan garis emas halus setiap kali disentak. | `cs_kain_01_cengkar` |
| **Shot 3** | `~00:11 – ~00:19` | **Koridor Pilar → Gerbang Istana → Tanah Lapang** (*2.5D multi-plane parallax speed-tracking*) | Kamera menyapu cepat di samping lembaran kain yang terulur bagai sungai cahaya menembus gerbang istana yang terbuka, melewati atap pendopo desa dan pepohonan yang melintas kabur (*motion speed-line* tipis). Prabu berjalan mundur kian cepat dan tergesa, masih tertawa angkuh. | `cs_kain_narasi_02` |
| **Shot 4** | `~00:19 – ~00:24` | **Langit Badai Tebing Karang** (`storm` + angin kencang + debur ombak) | Angin laut menerpa jubah dan rambut Prabu; obor istana jauh di belakang. Tawa Prabu berhenti tiba-tiba — ia menarik lebih keras, wajahnya menegang kaget menatap gulungan kain yang tetap utuh tak putus. | `cs_kain_02_cengkar` |
| **Shot 5** | `~00:24 – ~00:27.5` | **Ujung Awal Kain (Balairung / Halaman Istana)** (*depth-of-field* tajam) | *Cut* singkat ke Aji Saka yang kini sudah berdiri tegak, tatapannya dingin berwibawa. Ujung kain di tangannya bergetar pelan oleh tarikan angin sebelum ia melepaskan genggamannya. | `cs_kain_03_aji` |
| **Shot 6** | `~00:27.5 – ~00:30` | **Bibir Jurang Laut Selatan** (*Dutch roll* + pecahan batu karang) | Batu pijakan di belakang tumit Prabu runtuh ke jurang. Mata sang raja membelalak sesaat menatap langit badai sambil tangannya masih mencengkeram kain saat tubuhnya melayang jatuh. | `cs_kain_04_cengkar` |
| **Shot 7** | `~00:30 – ~00:37` | **Ombak Laut Selatan → Fajar Medang Kamulan** (`storm` → *golden dawn*) | Benturan ombak raksasa membubung putih; siluet Buaya Putih meluncur tenggelam di bawah permukaan air. Kamera mendongak ke cakrawala saat awan gelap terbuka oleh cahaya fajar keemasan, lalu *fade-out* ke hitam sebelum penobatan. | `cs_kain_narasi_03` |

---

## 3. Naskah Resmi VO & Tag ElevenLabs (Eleven v3) — 7 Klip

*(Gunakan voice `NARATOR`, `Prabu Dewata Cengkar`, dan `Aji Saka` yang sama dengan naskah Chapter 3. Catatan arahan ElevenLabs Eleven v3: hindari tag `[slowly]` dan `[softly]` karena membuat volume suara mengecil; atur ketukan tenang memakai `[pause]` dan tanda baca.)*

1. **`cs_kain_narasi_01`** — *NARATOR* (Shot 1)
   ```text
   Didorong nafsu untuk segera menyantap mangsanya, [pause] Prabu Dewata Cengkar menyambar ujung kain itu dengan tawa meremehkan.
   ```

2. **`cs_kain_01_cengkar`** — *Prabu Dewata Cengkar* (Shot 2)
   ```text
   [laughing] Hahaha! [scoffing] Kain sejengkal begini... sekali hentak juga habis! [menacing] Bersiaplah jadi santapanku!
   ```

3. **`cs_kain_narasi_02`** — *NARATOR* (Shot 3)
   ```text
   Namun dibutakan nafsu dan kesombongan, langkahnya mundur kian cepat — [pause] tanpa sadar kain di genggamannya terus mengulur tak berujung, jauh keluar dari istana.
   ```

4. **`cs_kain_02_cengkar`** — *Prabu Dewata Cengkar* (Shot 4)
   ```text
   [panting] Tunggu... [angry] kenapa kain ini tak habis-habis?! Di mana ujungnya—?!
   ```

5. **`cs_kain_03_aji`** — *Aji Saka* (Shot 5)
   ```text
   Janji raja sudah terucap, Paduka. [pause] Terimalah batas tanahmu.
   ```

6. **`cs_kain_04_cengkar`** — *Prabu Dewata Cengkar* (Shot 6)
   ```text
   [gasping] Tidak! [angry] Kurang ajar kau, Aji Saka!
   ```

7. **`cs_kain_narasi_03`** — *NARATOR* (Shot 7)
   ```text
   Raja lalim itu terhempas ke ombak Laut Selatan dan menjelma menjadi buaya putih. [pause] Hari itu, ketakutan yang mencengkeram Medang Kamulan pun berakhir.
   ```

---

## 4. Rencana Integrasi Saat Video 2.5D Sudah Selesai Dirender

Jika kelak video `.ogv` (mis. `res://assets/videos/kain_laut_selatan.ogv`) sudah selesai dibuat lewat *pipeline* `prolog_cinematic`, Agen Global cukup mengganti langkah `ch1_cutscene_kain` di [`story_flow.gd`](../scripts/data/story_flow.gd) dari:
- `"type": "cutscene"`, `"cutscene_id": "kain_laut_selatan"`

menjadi:
- `"type": "video"`, `"video_path": "res://assets/videos/kain_laut_selatan.ogv"`, `"skip_label": "LEWATI ADEGAN"`, `"next": "ch1_coronation"`.
