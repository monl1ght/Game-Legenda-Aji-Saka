# Magabathanga
## Chapter 7 · True Ending · Versi 60 detik

[Putar sinematik lengkap dengan lip sync](../../Magabathanga/Magabathanga-60-Detik-LipSync-1080p60.mp4) · [Lihat dialog Sembada dan Dora](../../Magabathanga/Magabathanga-Dialog-LipSync-1080p60.mp4)

Sinematik mulai setelah serangan penentu terhadap Dora fase kedua dalam duel **Dua Kesetiaan**. Sembada tetap di kiri dan Dora di kanan. Kenangan saat mereka saling menggenggam tangan menjadi pembuka untuk tatapan terakhir di Majeti.

| Detik | Aksi dan isyarat visual |
| --- | --- |
| 0–5,30 | Kamera mendekat dari posisi sprite arena. Sehelai daun membawa penonton ke kenangan persahabatan. |
| 5,30–11 | Sembada dan Dora mengucapkan sumpah. Air mulai naik di belakang Sembada. Kilau pada keris Dora menjawabnya. |
| 11–18,35 | Tombak menyapu genangan, marlin berenang di bawah permukaan lalu membelah ombak. |
| 18,35–25 | Dora mengangkat keris. Pantulan cahaya berpindah ke mata Naga Pamor. Tubuh naga membuka lilitan di antara gerbang. |
| 25–31,30 | Kedua penjaga terlihat utuh, kemudian medan tempur menyatu di bawah gerhana. |
| 31,30–37,40 | Seruan Datasawala dan Padhajayanya, tumpuan kaki, lalu satu lompatan serang. |
| 37,40–41,70 | Bilah bertemu. Kedua petarung menahan tekanan. Kamera mendekati silang senjata pada 39,30–40,38. |
| 41,70–48 | Kamera mengikuti marlin dan naga bergantian. Pada 44,80 kedua lintasan menyatu dalam satu bidikan. Marlin menembus rahang, lalu kedua wujud terurai dari pusat benturan. |
| 48–53 | Satu ledakan bersama. Hanya Sembada dan Dora terpental. Lima nada mengiringi Ma, Ga, Ba, Tha, Nga. Bayangan gerhana surut. |
| 53–60 | Keris jatuh pada 53,91 dan tombak pada 54,18. Kamera menangkap tatapan terakhir sebelum kembali ke arena dalam skala permainan. |

### Rekaman suara

Trek stereo `pasang_senja_60.ogg` memuat musik, suasana, dan efek. Delapan rekaman VO yang dikirimkan telah diolah dan diimpor sebagai OGG ke `res://assets/ui/battle/magabathanga/`. Jeda senyap dirapikan, volume diseimbangkan, dan posisi stereo mengikuti karakter di arena. Musik turun secara bertahap ketika VO terdengar. Rekaman perpisahan menggantikan teks dialog masing-masing. Judul dua jurus tetap tampil.

| Mulai | Berkas | Kalimat |
| --- | --- | --- |
| 5,34 dtk | `sembada.ogg` | Maafkan aku, Dora… |
| 8,09 dtk | `dora.ogg` | Andai saja kita tak harus bertarung… |
| 31,33 dtk | `datasawala.ogg` | Datasawala! |
| 32,97 dtk | `padhajayanya.ogg` | Padhajayanya! |
| 36,36 dtk | `sembada_dash.ogg` | Seruan saat Sembada melesat |
| 36,43 dtk | `dora_dash.ogg` | Seruan saat Dora melesat |
| 46,22 dtk | `sembada_benturan.ogg` | Teriakan tenaga terakhir Sembada |
| 46,28 dtk | `dora_benturan.ogg` | Teriakan tenaga terakhir Dora |

Kedua teriakan terakhir berakhir sekitar 47,89 detik sehingga sumber suara ledakan pada detik ke-48 terdengar jelas.

Close-up pamitan menggunakan enam bentuk bibir yang dibuat untuk tiap potret, dengan penanda waktu berdasarkan ucapan pada VO yang sudah diimpor. Shader menyelaraskan kontur bibir dan menghaluskan perubahan bentuknya pada setiap frame. Intensitas bukaan mulut mengikuti energi rekaman suara. Bentuk mulut kembali tertutup pada jeda dan akhir dialog. Pose seruan kedua jurus mengikuti awal serta akhir suara masing-masing.

### Pengujian di Godot

- Jalankan duel hingga serangan penentu pada Dora fase pertama. Pastikan Dora memasuki fase kedua dengan `idle_p2_refined_hd.png` dan sinematik belum diputar.
- Saat Dora fase kedua kalah, jeda di 47,50 detik. Pastikan waktu gambar serta trek audio berhenti bersama, lalu lanjutkan.
- Pada detik ke-48 kedua senjata masih beradu. Lima frame kemudian pada 60 fps, kedua petarung mulai terpental. Kedua lapisan penjaga hilang pada frame 2896 dan tidak muncul lagi.
- Pastikan HP keduanya nol dan tombol **Lanjutkan Kisah** membuka **Keheningan Pulau Majeti**. Satu duel hanya boleh memunculkan satu sinematik.
- Setelah simpul `n6_dua_kesetiaan` selesai, tahan tombol lewati atau aksi `ui_accept` selama satu detik untuk melompati tayangan ulang. Tekanan singkat tidak mengubah urutan adegan.

### Arsip perencanaan dan evaluasi terdahulu

Catatan berikut merujuk pada versi yang lebih pendek. Acuan waktu aktif mengikuti tabel 60 detik di atas.

### Evaluasi versi sebelum revisi

Magabathanga pada evaluasi awal sudah punya identitas yang kuat. Marlin dan Naga Pamor datang dari dua arah, bertemu pada satu titik, lalu cerita ditutup di pelataran Majeti. **Perbaikan terbesar ada pada hubungan antara gerak karakter, benturan, dan akibatnya.** Dari sekitar detik 21,5 sampai 27,2, pembesaran kamera dan efek memberi banyak gerak visual, sementara perubahan tumpuan kedua tokoh sulit terlihat. Pada versi berikutnya, pemain harus bisa mengikuti bagaimana dua sahabat mengunci senjata, kehilangan pijakan, lalu sama-sama jatuh.

Pertahankan durasi **35 detik** dan gunakan Majeti sebagai tempat yang terus dikenali sepanjang adegan. Saat ombak naik, bara menjalar, dan gerhana muncul, siluet gapura serta arah nat batu menjaga orientasi. Semua kekuatan memuncak pada **satu benturan utama di 27,20 detik**. Dua senjata yang jatuh dan dua tubuh yang kehilangan tenaga menutup akibatnya.

## 1. Sumber dan cara pembandingan

- Referensi adalah video lokal **REVERSE-1999-Ultimate-Showcase-Ver-1-0-Part-1-2-TIMESTAMPS_001_1080p.mp4**, berdurasi 10 menit 34,79 detik. Pemindaian mencakup seluruh kompilasi, termasuk bagian menu. Analisis rinci memilih empat contoh dengan persoalan visual yang relevan untuk Magabathanga.
- Versi pembanding adalah [rekaman Magabathanga terbaru](../../Magabathanga/Magabathanga-1080p60.mp4). Keduanya tercatat 1920 × 1080 pada 60 fps. Kecepatan rekaman tidak menentukan berapa banyak pose berbeda yang terlihat atau seberapa jelas pembagian berat anggota tubuh.
- Tanda waktu referensi mengacu pada posisi di file kompilasi. Saya memeriksa frame dari file asli dan cuplikan pendek, lalu mencocokkan adegan Magabathanga dengan kode Godot. Analisis audio mengukur energi sinyal. Detail suara referensi tidak dinilai melalui pendengaran.

## 2. Yang dikerjakan referensi lebih baik

| Referensi dan bukti di layar | Pasangan di Magabathanga saat ini | Implikasi untuk produksi |
|---|---|---|
| **00:34–00:42 · Perubahan ruang melalui air.** Cahaya kecil memicu genangan dari titik yang dapat dilacak. Permukaan meluas dari kaki tokoh ke cakrawala, busa mendekat, sudut pandang masuk ke bawah permukaan, lalu ketiga target terlihat lagi di atas air saat ledakan. Pantulan dan garis permukaan mengikat beberapa sudut pandang. | **00:07–00:11.** Buih dan tubuh marlin bergerak, sementara gelombang besar sudah memenuhi layar sejak pergantian shot. Hubungan air di pelataran dengan bentuk arena laut baru lebih samar. | Mulai dari arus tipis di nat batu. Tampilkan satu gelombang yang datang dari celah gapura, melewati kaki Sembada, lalu membentuk marlin. Gunakan busa yang menghadap kamera sebagai transisi dan beri penonton satu tanda lokasi setelah busa lewat. |
| **01:31–01:38 · Sasaran menjadi pusat aksi.** Latar disederhanakan menjadi merah, tetapi posisi lawan tetap terbaca. Serangan masuk dari arah yang jelas, jejak melintasi sasaran, lalu tubuh bergeser dan siluet mendapat penekanan singkat. Pukulan penting diberi ruang sendiri. | **00:19,82–00:24.** Dash dan kontak pertama sudah punya arah. Sesudahnya, adegan menahan ilustrasi senjata beradu selama sekitar 2,44 detik dengan kamera, cahaya, dan aliran yang terus bergerak. Ketegangan pada tangan, bahu, dan tumpuan kurang berubah. | Pertahankan satu dash dan satu persilangan senjata dari sudut rendah. Tunjukkan Sembada menahan tombak lalu lututnya turun. Dora menekan dan pergelangannya berputar. Kedua arah gaya terbaca lewat posisi badan dan pijakan sebelum cahaya membesar. |
| **02:35–02:47 · Perubahan skala mengikuti gerak objek.** Sebuah benda besar mula-mula terlihat di tepi tebing, miring sedikit demi sedikit, jatuh, lalu kamera mengikuti tumbukannya. Gelombang melebar dan semburannya membawa sosok kembali ke atas. Durasi dipakai untuk beberapa perubahan keadaan yang berurutan. | **00:24–00:30.** Marlin dan naga benar-benar menuju titik yang sama. Pada 25,15 keduanya sudah tiba, lalu pose beradu ditahan menuju ledakan 27,16. Cincin, serpih, dan pijar bertambah, tetapi fase fisik setelah kedatangan mereka belum terbaca sama kuatnya. | Bedakan kedatangan, kompresi, tumbukan, dan pelepasan. Saat jarak menutup, air terdorong mundur dan bara tertarik ke persilangan. Bahu dan siku kedua tokoh ikut menerima tekanan. Kamera membuka ruang saat gelombang dilepaskan. |
| **06:40–06:44 · Reaksi dan bahaya tetap terlihat.** Tokoh mendekat, tebasan biru menyilang tubuh target, cahaya menyentuh lantai, angka muncul di lokasi benturan dan ledakan terakhir masih berpusat pada sasaran. Bayangan tetap memberi jarak terhadap tanah. | **00:27,16–00:35.** Ledakan, aksara, dan kembalinya arena sudah punya ritme. Saat Majeti terlihat lagi, senjata mulai terlepas tetapi tubuh yang menyerap benturan nyaris seluruhnya tersirat di balik cahaya. | Perlihatkan dua siluet terdorong setelah kontak, lalu kembali ke sprite arena pada arah dan posisi yang cocok. Pertahankan skala penutup yang telah diperbaiki. Buat mata pemain mengikuti satu jejak dari kontak ke kaki yang kehilangan tumpuan, lalu ke senjata yang jatuh. |

### Tiga temuan yang menentukan versi berikutnya

1. **Close-up perlu tindakan yang mengubah adegan.** Potret baru Sembada pada 00:03–00:04,85 sudah lebih tajam dan punya air serta rambut yang bergerak. Pada potret Dora, pijar masih lebih dominan daripada responsnya. Pertahankan arah tatap saling berhadapan. Pakai satu perubahan kecil yang terbaca di tiap shot, misalnya Sembada menghela napas dan Dora mengeratkan tangan pada gagang. Gerak mulut bergantung pada VO khusus dan bentuk mulut yang cocok dengan gambar.
2. **Pusat perhatian harus berpindah secara terencana.** Pada 00:25–00:26, marlin, naga, gerhana, wajah, cincin, dan titik benturan semuanya meminta perhatian. Kurangi cahaya di luar jalur serang saat senjata mendekat. Naikkan cahaya lokal di tangan dan sisi wajah yang menerima pantulan. Tempatkan momen paling terang pada tumbukan. Bentuk senjata dan dua karakter harus tetap dapat dibaca pada frame sesudahnya.
3. **Jeda audio sebelum puncak sudah efektif secara dinamika.** Pada MP4 Magabathanga, RMS sekitar −21 dBFS pada 26,20–26,70, turun ke sekitar −47 dBFS tepat sebelum benturan, lalu naik ke sekitar −8 dBFS pada 27,16–27,28. Pertahankan pola tenang lalu berat. Cocokkan transien benturan, hentakan tubuh, dan flash. Saat kedua karakter jatuh, pindahkan fokus suara ke logam menyentuh batu, kain, dan ombak pelan.

## 3. Rancangan 35 detik

| Waktu usulan | Gambar dan gerak utama | Kamera, cahaya, dan suara |
|---|---|---|
| **00:00–00:02,60** | Pelataran Majeti. Sembada di kiri dan Dora di kanan pada posisi sprite pertarungan. Mendekati akhir shot, Sembada memindahkan berat badan dan sehelai daun turun di tengah duel. | Bidikan lebar dengan kamera mendekat sedikit. Pertahankan garis laut, ukuran gapura, dan bayangan kontak. Ombak dan napas membuka ruang untuk VO. |
| **00:02,60–00:07,00** | Cut-in perpisahan Sembada dan jawaban Dora. Arah mata mengikuti sumbu arena. Sembada mengangkat pandangan sedikit, Dora menegaskan genggaman keris. | Pertahankan potret Sembada yang baru. Daun melintas atau kain bergerak di tepi frame untuk menyambung sudut pandang. Sisakan wajah bersih dan ruang emosional untuk dialog. Panjang kedua shot disesuaikan dengan rekaman aktual. |
| **00:07,00–00:12,00** | Arus memasuki pelataran dari arah laut dan pecah di kaki Sembada. Tombak naik dalam satu gerakan, marlin terangkat dari punggung ombak dan bergerak dari kiri ke tengah. | Kamera lebih rendah agar air punya tinggi terhadap kaki. Permukaan, buih, butiran air, dan pantulan bergerak dengan kecepatan berbeda. Puncak biru terlihat sebentar, kemudian mengendur untuk memberi giliran pada Dora. |
| **00:12,00–00:17,40** | Dora mengangkat keris. Cahaya pamor berjalan dari gagang ke ujung bilah dan bentuk naga tumbuh mengikuti jalur yang sama. Cerminkan cahaya pada air di sisi kanan. | Potongan mengikuti arah bilah. Gunakan bara tembaga dengan pusat gelap agar tekstur sisik terlihat. Gerhana dibuka pelan di celah gapura dengan perubahan langit dan laut yang menyatu. |
| **00:17,40–00:21,10** | Dua seruan disusul satu dash dari tiap petarung. Kaki menekan batu sebelum badan terangkat. Jejak air muncul setelah Sembada melesat, jejak bara mengikuti gerak keris Dora. | Gabungkan seruan dengan gerakan awal di shot yang sama bila durasi VO memungkinkan. Kamera membuka ruang untuk arah dash. Tetapkan satu titik temu pada ujung keris dan sisi tombak. |
| **00:21,10–00:24,00** | Kunci senjata dari depan dengan sudut rendah. Sembada berlutut sedikit untuk menahan tekanan, Dora mengubah sudut siku, dan tumpuan keduanya bergeser sedikit pada batu. | Pertahankan pertemuan senjata di pusat bidikan. Pakai pose antara pada bahu dan tangan, lalu percikan kecil ketika tekanan berpindah. Sisakan ruang untuk melihat perubahan posisi keris. |
| **00:24,00–00:27,20** | Marlin dan naga menutup jarak. Sesaat sebelum bertemu, arus dan bara tertarik ke ruang sempit antara bilah. Pada kontak, gelombang keluar dari satu titik dan dua tubuh tersentak ke arah berlawanan. | Gerak kamera melambat menjelang kontak. Redupkan pembiasan dan cincin agar masuknya kedua penjaga mudah diikuti. Pendekkan jeda secara visual menjadi sekitar 0,12–0,20 detik sebelum transien utama. |
| **00:27,20–00:30,30** | Kontak menghasilkan reaksi tubuh dalam siluet yang jelas. Marlin pecah menjadi buih, naga luruh menjadi bara, lalu keduanya membentuk **Ma Ga Ba Tha Nga** dari serpihan yang bergerak keluar dari titik temu. | Tahan pose dampak sekitar 3–5 frame visual, lanjutkan recoil dengan pelepasan cepat, lalu berikan aksara sekitar 1,4 detik terbaca. Turunkan gelombang ke garis lantai untuk menyambung kembali ke Majeti. |
| **00:30,30–00:35,00** | Sepasang senjata jatuh di lantai. Kaki, lutut, lalu tangan menyentuh batu sebelum mereka rebah. Daun berhenti dekat dua senjata. | Kamera mengikuti senjata sebentar lalu kembali memperlihatkan kedua tokoh di pelataran. Gunakan skala sprite aktif yang telah terukur. Sesudah benturan logam terakhir, biarkan ombak mengantar ke dialog **Keheningan Pulau Majeti**. |

Adegan bentrok tampak atas dihilangkan sepenuhnya sesuai revisi sebelumnya. Gunakan sumbu depan yang sama sejak dash, adu senjata, hingga reaksi. Marlin dan naga menjadi perwujudan kekuatan kedua tokoh dan bergerak menuju persilangan senjata. Gerak kedua tokoh sesudahnya harus punya sebab yang terlihat.

## 4. Pekerjaan produksi menurut prioritas

### P0 · Gerak dan kontinuitas

- Buat gerak dengan siluet dan bayangan sederhana untuk **19,8–30,3 detik**. Kunci empat posisi untuk tiap petarung di koordinat pelataran, yakni kaki sebelum dash, kaki saat benturan, kaki setelah recoil, dan pijakan pertama saat kembali ke Majeti.
- Buat **dua sprite sheet aksi**, satu per karakter. Rencanakan 9–11 pose per karakter untuk persiapan, dash, kontak, tumpuan, lalu recoil. Sisipkan gerak pergelangan, bahu, dan kaki di antara pose kunci. Gambar tombak atau keris menyatu dengan genggaman. Tandai posisi ujung bilah dan telapak kaki pada setiap gambar. Fokus aset baru pada pose yang mengubah aksi.
- Gunakan sprite fase 2 Dora yang sedang dipakai game sebagai acuan. Pertahankan wajah, pakaian, dan orientasi tangan dari frame masuk sampai frame keluar. Gunakan ulang ilustrasi perpisahan Sembada, aset marlin, naga, dan lembar gugur. Tambahkan maksimal dua pose per tokoh untuk jatuh hanya jika perpindahan dari lutut ke tangan masih melompat saat uji gerak.
- Pakai satu titik kontak di Godot untuk ujung serangan kedua penjaga, percikan, dan awal gelombang. Pada adu keris dan tombak, posisikan kedua sprite dengan titik kontak masing-masing senjata. Gunakan satu jam adegan untuk pencahayaan, kamera, cuplikan VO, dan penanda efek. Pertahankan pemicu serangan penentu serta alur hasil duel di `battle_scene.gd`.

### P1 · Air, pencahayaan, dan komposisi

- **Air dekat kaki.** Buat batas genangan mengikuti bidang pelataran. Arah arus ditentukan oleh gerak gelombang dari gapura. Gunakan aliran tekstur normal, distorsi lokal pada pantulan, dan busa yang terlihat saat air bertemu batu, kaki, atau tepi ombak. Satu lapis partikel mengikuti lintasan jatuh, satu lapis kabut berhenti lebih lama di dekat permukaan.
- **Air dan naga di puncak.** Gerakkan bagian ujung dan ekor dengan gelombang yang merambat, sementara kepala marlin dan moncong naga tetap mengikuti jalur kontak. Lakukan penutupan lapisan depan dan belakang agar kecepatan dan kedalaman terbaca. Batasi distorsi layar ke sekitar gelombang kejut. Wajah dan outline senjata menggunakan tekstur tajam.
- **Kontras.** Tentukan satu fokus tiap shot, dari mata Sembada ke ujung tombak, keris, pertemuan bilah, lalu kedua tokoh. Turunkan intensitas partikel dan cincin di sekitarnya. Manfaatkan pijar air pada perisai bahu dan bara pada ikat kepala Dora. Hubungkan gerak efek dengan pantulan dan bayangan.
- **Kualitas gambar.** Buat close-up sebagai ilustrasi tunggal yang cukup besar untuk crop aktual pada 1080p. Pakai shader rambut dengan area gerak terbatas dan isolasikan wajah dari pembiasan. Pakai bayangan jatuh yang cocok dengan kaki dan telapak tangan. Terapkan transform kamera yang sama ke panggung, bayangan, karakter, dan senjata pada shot Majeti.

### P2 · Suara, aksara, dan pengujian akhir

- Siapkan jalur VO pamitan dan seruan sebagai cue terpisah. Paskan gambar dengan durasi rekaman aktual saat klip diterima. Gunakan gerak mulut berbasis bentuk vokal dan jeda percakapan bila aset mendukung. Pertahankan ekspresi yang terkendali selama pose mulut belum siap.
- Turunkan musik secukupnya saat VO dan sisakan bunyi arena. Sinkronkan kontak utama ke puncak transien. Beri dua suara logam yang terpisah saat keris dan tombak mencapai lantai. Tulis lima aksara melalui font Javanese proyek dengan bentuk dan urutan yang diuji di game.
- Ukur kinerja dengan build Godot pada 1080p. Siapkan tekstur, shader, dan font sebelum adegan, lalu batasi efek yang membaca ulang layar pada benturan utama. Profilkan frame time pada putaran pertama dan kedua untuk membedakan kompilasi shader dari beban visual tetap.

## 5. Kriteria lulus sebelum render final

| Pemeriksaan | Kriteria |
|---|---|
| Keterbacaan | Pada pemutaran 1×, pemain dapat menunjukkan siapa bergerak dari sisi mana, titik kontak akhir, dan alasan keduanya terjatuh. Uji juga tanpa suara agar aksi terbaca dari gambar. |
| Gerak | Periksa per frame pada 20–22, 25–28, dan 31–34 detik. Ujung senjata tetap mengikuti genggaman, kaki tidak meluncur saat menahan beban, reaksi dimulai setelah kontak, dan tubuh tetap terlihat utuh ketika bukan close-up. |
| Proporsi | Bandingkan tiga frame penutup dengan frame pertarungan menggunakan patokan nat batu dan gapura. Skala tubuh, senjata, serta bayangan mengikuti kamera yang sama. |
| Ketajaman dan fokus | Periksa crop 1080p pada mata, tangan, bilah, sisik, dan buih. Efek cahaya meninggalkan cukup detail untuk membaca siluet. Nilai juga keterbacaan pada 720p. |
| Sinkronisasi | Cek pose kontak dan awal transien pada selisih maksimum satu frame untuk pratinjau 60 fps. Uji audio saat jeda dan lanjut. |
| Kinerja | Target frame time 16,67 ms untuk 60 fps pada perangkat pengujian. Catat median, p95, dan lonjakan di pergantian shot. Uji juga pada 30 fps untuk memastikan cue dan transisi tetap lengkap. |
| Integrasi Chapter 7 | Selesaikan fase 2 lewat jalur pertarungan, jalankan adegan hanya sekali, uji tombol Jeda, lalu verifikasi hasil dan perpindahan ke **Keheningan Pulau Majeti**. |

Urutan review adalah gerak tanpa efek, efek tanpa VO, lalu playback lengkap. Dahulukan potongan 19,8–30,3 detik sebelum membuat aset tambahan untuk pembuka. Setelah potongan utama lolos uji gerak, lanjutkan pada air, pencahayaan, dan penutup.

[Pengarah adegan Magabathanga](../scripts/ui/magabathanga_cinematic.gd) · [Integrasi pertarungan](../scripts/battle_scene.gd) · [Pratinjau sebelum revisi](../../Magabathanga/Magabathanga-1080p60.mp4)
