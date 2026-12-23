# SCRIPT & KOREOGRAFI CUTSCENE 2.5D — PENYESALAN SEORANG RAJA & LAHIRNYA HANACARAKA (CHAPTER 8)

**Status Dokumen:** Naskah Final Produksi Cutscene 2.5D + VO (True Ending — *Hanacaraka*)  
**Target Pemutar Godot:** [`special_cutscene.gd`](../scripts/dialogue/special_cutscene.gd) (`hanacaraka_ending`, saat aset 2.5D selesai diproduksi; saat ini masih memakai tampilan kartu interaktif *Hanacaraka* yang sudah berjalan)  
**Titik Masuk Cerita:** Langsung menyambung sesudah baris penutup [`epilog_grief.json`](../resources/dialogues/epilog_grief.json) (`ch8_narasi_02`: *"...Menjelang senja, ia akhirnya tiba di pulau yang pernah ditinggalkannya."*), lalu cutscene dibuka di pantai senja Pulau Majeti saat Aji Saka melangkah cepat mencari Dora dan Sembada (`ch8_08_aji` → `ch8_09_aji`).

---

## 1. Visi Emosional & Struktur Chapter 8

Aji Saka meninggalkan Pulau Majeti sebagai seorang pengembara dan kembali sebagai seorang raja — namun ketika ia tiba di tempat semuanya bermula, kedua sahabatnya telah tiada.

- **Bagian I — Dialog `epilog_grief.json` (`9` klip VO):** Terpasang di dalam game. Penantian di pendopo istana (`istana_ajisaka`), ingatan yang menghantam terlambat, kepergian tergesa, serta narasi pelayaran hingga tibanya Aji Saka di Pulau Majeti saat senja (`ch8_narasi_02`).
- **Bagian II — Special Cutscene 2.5D (`12` klip VO + gema ulang Chapter 7):** Kedatangan Aji Saka memanggil kedua sahabatnya (`ch8_08_aji`), keterpakuannya menemukan tombak, keris, serta jasad Dora dan Sembada (`ch8_09_aji`), kepulangan yang terlambat, dua makam di bawah beringin, malam menulis di atas daun lontar, lahirnya 20 aksara Jawa dengan kilas balik perjalanan dari Chapter 4–7, hingga *match dissolve* kebersamaan tiga sahabat menjadi dua makam sunyi sebelum *Credits*.

---

## 2. Koreografi Shot Cutscene 2.5D

| Shot | Panggung & Pencahayaan | Arahan Visual, Kamera & Tata Suara | Cue VO |
|---|---|---|---|
| **Shot 1 — Kepulangan yang Terlambat** | Pantai senja Pulau Majeti (biru keabu-abuan dengan bias jingga tipis, tanpa musik) | Dibuka dengan perahu Sembada yang masih tertambat di tepi pantai. Aji Saka melangkah cepat menuju pohon beringin sambil memanggil keduanya (`ch8_08_aji`). Tidak ada jawaban — kamera menyorot tombak Sembada, lalu keris pusaka di pasir. Langkah Aji Saka melambat dan membeku melihat kedua sahabatnya (`ch8_09_aji`, tahan ~3 detik). *Wide shot* dari belakang Aji Saka (menyamakan komposisi akhir Chapter 7), lalu ia berlutut di samping Dora, menyentuh bahunya berharap ia hanya tertidur (`cs_hana_01_aji`); wajahnya gagal tersenyum lalu menoleh ke Sembada. **Keheningan ~4 detik.** Audio hanya ombak, angin, dan napas. | `ch8_08_aji`, `ch8_09_aji`, `cs_hana_01_aji` |
| **Shot 2 — Dua Amanat, Dua Sahabat** | Senja dingin ↔ *sepia* keemasan → kembali ke senja dingin | Aji Saka menggenggam tangan Sembada. Kenangan muncul: Dora tersenyum menerima keris di bawah beringin (`cs_hana_02_dora`), jeda ~2 detik, lalu berganti Sembada membungkuk di pendopo istana (`cs_hana_03_sembada`). Transisi kembali ke tubuh Sembada di pasir. Usai `cs_hana_04_aji`, Aji Saka mengambil keris pusaka dan mendekapnya — **musik `majeti` aransemen lambat pertama kali masuk**. | `cs_hana_02_dora`, `cs_hana_03_sembada`, `cs_hana_04_aji` |
| **Shot 3 — Perpisahan di Pulau Majeti** | Pagi tenang di bawah beringin (tanpa dialog & narasi) | Dua makam sederhana berdiri di bawah beringin; keris pusaka tersimpan di pinggang Aji Saka. Ia membungkuk memberi penghormatan terakhir, lalu berjalan sendirian menuju perahu dan berhenti menoleh sekali lagi (menggemakan adegan keberangkatan awal permainan). Kamera tetap di bawah beringin saat perahu menjauh. Musik `majeti` lirih + ombak pagi. | *(Tanpa VO)* |
| **Shot 4 — Malam yang Panjang di Medang Kamulan** | Pendopo istana malam hari, pelita hangat | Aji Saka duduk sendiri tanpa mahkota. Di meja kayu terletak keris pusaka, pelita, dan daun lontar kosong. Musik `hanacaraka` diawali petikan siter lembut saat kamera mendekati daun lontar. | `cs_hana_narasi_02` |
| **Shot 5 — Lahirnya Hanacaraka** | *Close-up* daun lontar ↔ kilas balik Chapter 4, 6, 7 | **4 bait aksara muncul berurutan** bersama musik yang berkembang:<br>• *Ha Na Ca Ra Ka* — ada utusan (kilas balik amanat Dora, perintah Sembada, pelayaran Sembada)<br>• *Da Ta Sa Wa La* — saling berselisih (reuni gembira → penolakan Dora → genggaman tombak)<br>• *Pa Dha Ja Ya Nya* — sama-sama sakti (duel & benturan akhir → *flash* putih, musik mereda)<br>• *Ma Ga Ba Tha Nga* — sama-sama menjadi mayat (momen akhir Ch. 7 + **gema ulang VO `cs_duel_08_dora` & `cs_duel_09_sembada`**). Pena diletakkan; **keheningan ~4–5 detik.** | `cs_hana_05a_aji`, `cs_hana_05b_aji`, `cs_hana_05c_aji`, `cs_hana_05d_aji` *(+ reuse Ch. 7)* |
| **Shot 6 — Sebuah Kisah yang Abadi** | Fajar Medang Kamulan → pagi Pulau Majeti | Cahaya pagi menyinari keris dan daun lontar yang selesai ditulis, lalu beralih ke dua makam berdampingan di bawah pohon beringin dengan ombak yang tenang. | `cs_hana_narasi_03` |
| **Final Shot — Ketika Mereka Masih Bersama** | Pagi hangat Pulau Majeti → hitam penuh → *Credits* | Tanpa dialog. Tema utama dalam aransemen hangat. Ketiga sahabat duduk bersama tersenyum di bawah beringin; ditahan beberapa detik lalu ***match dissolve*** ke posisi kamera yang sama — menyisakan pohon beringin dan dua makam. Layar memudar hitam menampilkan 20 aksara + *"Untuk Dora dan Sembada."* (**tahan 5–7 detik** → masuk *Credits*). | *(Tanpa VO)* |

---

## 3. Daftar Kebutuhan Layer & Aset Tambahan (Usulan Produksi)

1. Latar/komposisi belakang Aji Saka di bawah pohon beringin (serasi sudut kamera akhir Chapter 7) serta pose Aji Saka berlutut di samping Dora/Sembada & mendekap keris.
2. Komposisi **dua makam sederhana** di bawah pohon beringin Pulau Majeti (pagi tenang + versi senja/fajar) dan adegan Aji Saka menoleh seorang diri di tepi pantai.
3. Komposisi pendopo istana malam hari: Aji Saka tanpa mahkota, pelita hangat, keris pusaka, daun lontar kosong & terisi 20 aksara.
4. Komposisi kenangan hangat ketiga sahabat duduk bersama di bawah pohon beringin (selaras sudut kamera untuk *match dissolve* ke dua makam).
5. Integrasi potongan gambar/shot kilas balik dari Chapter 4, 6, dan 7 serta 20 kartu aksara yang sudah ada di `assets/kartu/*.png`.

*(Potongan suara masa lalu pada `ch8_04_aji`–`ch8_05_aji` dan gema Chapter 7 `cs_duel_08_dora` / `cs_duel_09_sembada` dapat memakai ulang rekaman yang ada.)*

---

## 4. Naskah Lengkap VO & Tag ElevenLabs (Total 21 Klip)

### A. Dialog Sebelum Cutscene — `epilog_grief.json` (9 Klip)
1. **`ch8_narasi_01` — NARATOR:**
   > Hari demi hari berlalu di Medang Kamulan. Kehidupan rakyat perlahan membaik di bawah pemerintahan Aji Saka. [pause] Namun, sejak keberangkatannya menuju Pulau Majeti, Sembada tak kunjung kembali. Tak ada pula kabar yang sampai ke istana.
2. **`ch8_01_patih` — PATIH KAMULAN:**
   > Paduka, hidangan sudah disiapkan sejak tadi. Apakah Paduka belum ingin makan?
3. **`ch8_02_aji` — AJI SAKA:**
   > Nanti saja, Patih. Apa belum ada kabar dari Sembada? Seharusnya ia sudah kembali beberapa hari yang lalu.
4. **`ch8_03_patih` — PATIH KAMULAN:**
   > Belum, Paduka. Barangkali ia masih bersama Dora di Majeti. Sudah lama pula mereka tidak bertemu.
5. **`ch8_04_aji` — AJI SAKA:**
   > Dora... [pause] Pesanku waktu itu...
6. **`ch8_05_aji` — AJI SAKA:**
   > Aku melarang Dora menyerahkan keris itu kepada siapa pun selain diriku sendiri! [pause] Patih... dan aku yang menyuruh Sembada mengambilnya!
7. **`ch8_06_patih` — PATIH KAMULAN:**
   > Kalau keduanya tetap memegang perintah Paduka... jangan-jangan...
8. **`ch8_07_aji` — AJI SAKA:**
   > Siapkan perahu, Patih! Aku harus ke Majeti sekarang juga. Untuk sementara, kupercayakan kerajaan ini kepadamu.
9. **`ch8_narasi_02` — NARATOR:**
   > Aji Saka segera berlayar menuju Pulau Majeti. Sepanjang perjalanan, ia berharap kekhawatirannya tidak menjadi kenyataan. [pause] Menjelang senja, ia akhirnya tiba di pulau yang pernah ditinggalkannya.

### B. Special Cutscene 2.5D — *Penyesalan Seorang Raja & Lahirnya Hanacaraka* (12 Klip)
10. **`ch8_08_aji` — AJI SAKA *(Shot 1 — Pembuka Pantai Senja)*:**
    > Dora! Sembada! [pause] Ini aku! Aku sudah datang!
11. **`ch8_09_aji` — AJI SAKA *(Shot 1 — Menemukan Keduanya)*:**
    > Sembada...? [pause] Dora...?
12. **`cs_hana_01_aji` — AJI SAKA:**
    > Dora... aku sudah datang. [long pause] Kau tak perlu berjaga lagi, Dora...
13. **`cs_hana_02_dora` — DORA *(Gema Ingatan — dapat pakai ulang `cs_duel_05_dora_muda`)*:**
    > Aku akan menunggu kepulangan Paduka di sini.
14. **`cs_hana_03_sembada` — SEMBADA *(Gema Ingatan — dapat pakai ulang `ch4_send_02_sembada`)*:**
    > Baik, Tuanku. Aku akan berangkat hari ini juga.
15. **`cs_hana_04_aji` — AJI SAKA:**
    > Sembada... tugasmu sudah selesai. [long pause] Seharusnya aku sendiri yang datang ke sini. Bukan kau... Maafkan aku, Sembada.
16. **`cs_hana_narasi_02` — NARATOR:**
    > Aji Saka kembali ke Medang Kamulan seorang diri. [pause] Pada suatu malam, ia mengambil sehelai daun lontar dan mulai menuliskan kisah kedua sahabatnya, agar mereka tidak dilupakan.
17. **`cs_hana_05a_aji` — AJI SAKA** *(ꦲ ꦤ ꦕ ꦫ ꦏ — Ha Na Ca Ra Ka / Ada utusan)*:
    > Ha... Na... Ca... Ra... Ka. [pause] Ada utusan.
18. **`cs_hana_05b_aji` — AJI SAKA** *(ꦢ ꦠ ꦱ ꦮ ꦭ — Da Ta Sa Wa La / Saling berselisih)*:
    > Da... Ta... Sa... Wa... La. [pause] Saling berselisih.
19. **`cs_hana_05c_aji` — AJI SAKA** *(ꦥ ꦝ ꦗ ꦪ ꦚ — Pa Dha Ja Ya Nya / Sama-sama sakti)*:
    > Pa... Dha... Ja... Ya... Nya. [pause] Sama-sama sakti.
20. **`cs_hana_05d_aji` — AJI SAKA** *(ꦩ ꦒ ꦧ ꦛ ꦔ — Ma Ga Ba Tha Nga / Sama-sama menjadi mayat)*:
    > Ma... Ga... Ba... Tha... Nga. [long pause] Sama-sama menjadi mayat.  
    *(Gema ulang VO Chapter 7 di akhir shot: `cs_duel_08_dora` — "Sembada... Kau masih di situ?" & `cs_duel_09_sembada` — "Aku di sini, Dora... Aku di sini.")*
21. **`cs_hana_narasi_03` — NARATOR:**
    > Konon, dari kisah kedua utusan itulah lahir Hanacaraka. [pause] Dua puluh aksara yang menyimpan kisah Dora dan Sembada, dan terus diwariskan hingga hari ini.
