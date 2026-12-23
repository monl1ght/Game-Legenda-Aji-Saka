# STORY ANALYSIS — LEGENDA AJI SAKA

Dokumen ini menganalisis dua dokumen sumber utama cerita (`Percakapan.docx` dan `Script game.docx`), mencatat perbedaan kronologi serta temuan ketidaksesuaian pada prototipe lama, dan menetapkan struktur adaptasi resmi game **Legenda Aji Saka**.

---

## 1. Sumber Cerita

1. **`Percakapan.docx`** (9.834 karakter) — Sumber utama **dialog karakter**, arahan adegan (*stage directions*), dan interaksi emosional antartokoh.
2. **`Script game.docx`** (8.629 karakter) — Sumber utama **struktur kronologi**, narasi penceritaan, konteks historis (*Serat Manik Moyo* karya Karta Mursadah, terbit ulang 1852), dan arah emosional *True Ending*.

---

## 2. Analisis Perbandingan & Catatan Perbedaan Kronologi

### A. Perbedaan Penempatan Adegan Pulau Majeti (Titipan Keris)

| Aspek | `Percakapan.docx` | `Script game.docx` | Keputusan Adaptasi Game |
| :--- | :--- | :--- | :--- |
| Penempatan Adegan Pulau Majeti | **PROLOG** (di awal cerita, sebelum tiba di Medang Kamulan) | **Flashback before Ending — Titipan di Bawah Pohon** (ditempatkan menjelang akhir untuk memperdalam dampak tragedi) | **Mengikuti struktur `Script game.docx`** sebagai alur utama kampanye (*New Game*): cerita dibuka di Medang Kamulan (Prolog — Istana Pemakan Rakyat), berlanjut ke Bab 2, Bab 3 (duel tragis Dora vs Sembada), lalu **Flashback Pulau Majeti** tepat sebelum **Epilog Hanacaraka**. |
| Pelestarian Versi Prolog Dialog | Dialog lengkap Aji Saka, Dora, dan Sembada menitipkan keris | Dinarasikan sebagai adegan kilas balik | **Seluruh dialog dari `Percakapan.docx` Prolog dipertahankan utuh** di dalam adegan *Flashback*, **DAN** versi **Prolog — Titipan di Pulau Majeti** juga dapat dimainkan langsung sebagai mode pembuka/Vertical Slice melalui menu **Bab Cerita (Kilas Balik)** tanpa menghilangkan satu pun dialog aslinya. |

### B. Temuan Kesalahan Naratif pada Prototipe Lama (`scripts/dialog.gd`)

Pada prototipe v14 lama (`scripts/dialog.gd` baris 16–18), terdapat kekeliruan fatal yang bertentangan dengan kedua dokumen sumber:
- Prototipe lama menulis Aji Saka menitipkan pusaka kepada **Sembada**.
- **Fakta Dokumen Sumber (`Percakapan.docx` & `Script game.docx`):** Aji Saka menitipkan keris pusakanya kepada **Dora** di Pulau Majeti, lalu Aji Saka berangkat bersama **Sembada** ke Medang Kamulan. Kelak setelah menjadi raja, Aji Saka mengutus **Sembada** ke Pulau Majeti untuk mengambil keris dari **Dora**.
- **Tindakan Koreksi:** Seluruh dialog dan peran karakter diperbaiki 100% mengikuti dokumen sumber asli.

---

## 3. Profil Karakter Utama

| Karakter | Peran Naratif | Sifat & Motivasi Inti | Aset Orisinal |
| :--- | :--- | :--- | :--- |
| **Aji Saka** | Pemuda cakap dari Hindustan, pengajar ilmu luhur, Raja Medang Kamulan, pencipta Hanacaraka | Bijaksana, berani, peduli rakyat, namun kelalaian ingatannya atas janji awal memicu tragedi dua sahabat | Lengkap (Potret `talk0/1`, 8 sprite battle, wayang pion, keris & wayang VFX) |
| **Dora** | Abdi dan sahabat setia Aji Saka yang ditinggal di Pulau Majeti | Teguh memegang sumpah awal (*"Jangan pernah menyerahkan keris ini kepada siapa pun... Tunggu sampai aku sendiri datang"*), setia sampai mati | Lengkap di `Asset/` (Potret `talk0/1`, `angry0/1`, 6 pose sprite keris) — diintegrasikan penuh! |
| **Sembada** | Abdi dan sahabat setia Aji Saka yang mendampinginya ke Medang Kamulan | Taat mutlak pada titah terbaru Aji Saka sebagai raja, setia sampai mati, berduel dengan berat hati | Lengkap di `Asset/` (Potret `talk0/1`, `angry0/1`, 8 sprite tombak + proyektil) |
| **Prabu Dewata Cengkar** | Raja lalim Medang Kamulan pemakan manusia | Kejam, serakah, sombong, terperdaya keserakahannya sendiri hingga jatuh ke Laut Selatan menjadi buaya putih | Dibuat baru (kohesif *Javanese Vintage Fantasy*) |
| **Nyai Sengkeran** | Janda tua di desa Medang Kamulan tempat Aji Saka & Sembada menumpang | Ramah, cemas melihat desa semakin sepi akibat teror istana | Dibuat baru (kohesif) |
| **Patih Kamulan** | Patih kerajaan yang mewakili derita rakyat Medang Kamulan | Gelisah, tulus membela rakyat, berguru ilmu luhur kepada Aji Saka | Dibuat baru (kohesif) |

---

## 4. Struktur Alur Cerita Utama (15 Titik Peristiwa)

1. **Pembukaan & Kedatangan di Medang Kamulan** — Narasi negeri subur yang diliputi ketakutan; Aji Saka dan Sembada menetap di rumah Nyai Sengkeran.
2. **Rumah Nyai Sengkeran (Eksplorasi 1)** — Aji Saka berinteraksi dengan lingkungan desa yang sepi & berbicara dengan Nyai Sengkeran.
3. **Laporan Patih Kamulan** — Patih Kamulan datang gelisah menceritakan kekejaman Prabu Dewata Cengkar pemakan manusia; Aji Saka memutuskan menghadap sendiri meski Sembada ingin ikut.
4. **Gerbang Istana Medang Kamulan (Pertempuran Vanguard / Tutorial)** — Pengawal istana mencoba menghalangi langkah Aji Saka; pengenalan mekanik Sabda Aksara (*Ha Na Ca Ra Ka*).
5. **Istana Prabu Dewata Cengkar** — Aji Saka mengajukan diri sebagai santapan dengan satu syarat: tanah seluas kain ikat kepalanya.
6. **Konfrontasi Prabu Dewata Cengkar (Pertempuran Boss)** — Adu keteguhan batin dan sabda aksara (*Da Ta Sa Wa La* terbuka) menghadapi amarah sang raja lalim.
7. **Peristiwa Kain Ikat Kepala & Tebing Laut Selatan (Cutscene Sinematis)** — Kain memanjang tanpa ujung hingga memenuhi istana; Dewata Cengkar berjalan mundur serakah, terpeleset dari tebing Laut Selatan (*"Aaaaaaah!"*), dan berubah menjadi buaya putih.
8. **Penobatan Raja Aji Saka** — Rakyat bersorak (*"Hidup Raja Aji Saka! Hidup Medang Kamulan!"*), negeri kembali damai.
9. **Bab 2: Istana Aji Saka — Mahkota dan Ingatan (Eksplorasi 2)** — Di pendopo keraton yang tenang, Aji Saka teringat pada Dora dan keris pusaka, lalu memanggil dan mengutus Sembada ke Pulau Majeti.
10. **Perjalanan Sembada ke Pulau Majeti (Eksplorasi 3)** — Sembada berlayar dan menjelajahi pesisir Pulau Majeti hingga menemukan Dora (*Pa Dha Ja Ya Nya* terbuka).
11. **Pertemuan Dora dan Sembada** — Reuni hangat berubah tegang ketika Sembada menyampaikan titah raja dan Dora menolak karena terikat sumpah awal.
12. **Bab 3: Konflik Dua Kesetiaan** — Perdebatan memuncak (*"Kita sama-sama merasa benar"*, *"Maafkan aku, Dora"*, *"Maafkan aku juga, Sembada"*).
13. **Pertarungan Tragis Pulau Majeti (Pertempuran Klimaks Terkunci Tragedi)** — Sembada vs Dora; *Ma Ga Ba Tha Nga* menyala. Hasil pertarungan **wajib mempertahankan tragedi**: keduanya sama-sama sakti dan sama-sama gugur, meninggalkan keheningan di Pulau Majeti.
14. **Flashback Before Ending — Titipan di Bawah Pohon (Pulau Majeti)** — Kilas balik penuh kehangatan ke masa sebelum Medang Kamulan saat Aji Saka menitipkan keris kepada Dora dan Dora bersumpah menunggu tuannya sendiri. Menjadikan tragedi sebelumnya terasa menusuk batin pemain.
15. **Epilog — Hanacaraka True Ending** — Aji Saka di Istana Medang Kamulan mendengar kabar duka, larut dalam penyesalan (*"Kalian bukan pengkhianat..."*), mendengar gema suara Dora & Sembada (*"Aku menjalankan perintah, Tuanku."*), dan menciptakan 20 aksara **Hanacaraka** secara sinematis beserta catatan warisan *Serat Manik Moyo*.

---

## 5. Tiga Momen Emosional Kunci (Prioritas Arahan Sinematis)

1. **Penitipan Keris di Pulau Majeti (Flashback & Vertical Slice):** Pencahayaan hangat keemasan, alunan pelog lembut, efek angin & ombak tenang, sorotan khusus pada penyerahan keris pusaka dan janji suci Dora.
2. **Perselisihan & Gugurnya Dora dan Sembada:** Pergantian pencahayaan senja kelabu, peralihan ekspresi potret ke `angry0/1`, musik gamelan tegang yang mendadak hening saat senjata terakhir beradu dan keduanya tumbang bersamaan.
3. **Penyesalan Aji Saka & Penciptaan Hanacaraka:** Ruang keraton senyap bernuansa emas redup & gading hangat, gema suara bayangan kedua sahabat, lalu 4 bait aksara Jawa tampil satu per satu dalam kaligrafi emas bercahaya dengan maknanya:
   - **ꦲ ꦤ 🇨 ꦫ ꦏ — Ha Na Ca Ra Ka** (*ada utusan*)
   - **ꦢ ꦠ ꦱ ꦮ ꦭ — Da Ta Sa Wa La** (*saling berselisih pendapat*)
   - **ꦥ ꦝ ꦗ ꦪ ꦚ — Pa Dha Ja Ya Nya** (*sama-sama sakti*)
   - **ꦩ ꦒ ꦧ ꦛ ꦔ — Ma Ga Ba Tha Nga** (*sama-sama menjadi mayat*)
