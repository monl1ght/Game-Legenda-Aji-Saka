# Tombak Arus Balik · Aset sinematik Sembada

[Rekaman 15 detik](../../Tombak-Arus-Balik-15s-1080p60.mp4) · [Rencana produksi](TOMBAK_ARUS_BALIK_RENCANA_PRODUKSI.md) · [Folder aset](../assets/ui/battle/arus_balik/)

Tujuh berkas PNG transparan dibuat dengan ImageGen bawaan menggunakan referensi visual dari proyek. Semua disimpan di `res://assets/ui/battle/arus_balik/`. Versi potret dengan tangan di dekat wajah ditolak. Adegan memakai `siaga.png`, dengan siku terbuka dan kedua genggaman setinggi pinggang. Judul dan aksara dirender di Godot.

## Gambar yang dipakai

| Aset | Isi | Penggunaan |
|---|---|---|
| [siaga.png](../assets/ui/battle/arus_balik/siaga.png) | 2 × 2 | Sembada menutup mata, menatap sasaran, menarik bahu dan berseru. Gerak rambut hanya diterapkan pada helai terurai. |
| [lontar.png](../assets/ui/battle/arus_balik/lontar.png) | 3 × 2 | Enam pose bertumpu, melompat dan melempar. Batang dan jari satu gambar hingga pelepasan. |
| [tangkap.png](../assets/ui/battle/arus_balik/tangkap.png) | 3 × 1 | Telapak kosong, tangkapan dua tangan dan kuda-kuda akhir. |
| [layar.png](../assets/ui/battle/arus_balik/layar.png) | 1 × 3 | Tiga sudut marlin dengan sirip bermotif emas. Ujung paruh menjadi titik acuan. |
| [buih.png](../assets/ui/battle/arus_balik/buih.png) | 1 gambar | Mahkota air berlapis. Lebar, tinggi dan waktu jatuh berubah mengikuti benturan. |
| [kru.png](../assets/ui/battle/arus_balik/kru.png) | 2 × 2 | Pengintai dan perompak bersiap menahan lalu terlempar. |
| [pemimpin.png](../assets/ui/battle/arus_balik/pemimpin.png) | 2 × 2 | Reaksi pemimpin dalam dua fase. |

## Suara dan gerak

Trek [pasang.ogg](../assets/ui/battle/arus_balik/pasang.ogg) memadukan ombak, gong, bunyi tombak dari proyek dan lapisan bunyi sintetis selama 15 detik. [VO Sembada](../assets/ui/battle/arus_balik/sembada_ultimate_vo.mp3) tetap terpisah agar pengaturan volume suara pemain berfungsi.

[Pengarah adegan](../scripts/ui/arus_balik_cinematic.gd) mengatur waktu. [Kamera](../scripts/ui/arus_balik_stage.gd) memetakan posisi musuh, kaki dan paruh ke koordinat layar. [Gerak air](../scripts/ui/arus_balik_water.gd), [laut](../assets/ui/battle/arus_balik/tide.tres) dan [lapisan pantai](../assets/ui/battle/arus_balik/shore.gdshader) menggunakan jam yang sama.

## Hasil pemeriksaan pada 19 Desember 2026

[Cuplikan genggaman pada detik 3,20](../../Tombak-Arus-Balik-Genggaman.jpg) berasal dari rekaman game. Untuk memeriksa gerak tangan, putar bagian 2,40–5,35 dan 13,78–14,65. Keempat gambar potret memakai satu batang tombak lurus. Pergantian pose menggunakan gambar kunci. Pergerakan kamera, rambut dan efek air mengikuti waktu setiap frame.

Pengujian memakai Godot 4.7.2, Vulkan Forward+ dan profil simpan sementara. Pengujian Chapter 5 dimulai dari kartu Da–Ta–Sa–Wa–La. Hasilnya sebagai berikut.

| Skenario | Hasil |
|---|---|
| Tiga penyamun | Daya 110 mengubah HP 65 / 125 / 80 menjadi 0 / 15 / 0. Kontak pada 12,00 / 12,35 / 12,70 detik, satu kali per sasaran. |
| Dua lawan dengan celah | Hanya indeks 0 dan 2 yang menerima serangan. |
| Pemimpin tunggal | Satu benturan pada akhir rangkaian. Diuji terpisah pada fase pertama dan kedua. Pemimpin dengan 5 HP pada fase pertama masuk fase kedua dengan 160 HP. |
| Aksi lain | Uji langsung Saka dan Caraka memakai jalur tombak biasa. Dalam duel Majeti, Datasawala mengenai Dora sekali dan kamera pulih. |
| Jeda | Jam, kamera dan suara efek berhenti pada 5,13 / 7,40 / 12,05 / 14,12 detik. Jeda saat VO aktif juga menghentikan pemutar suara. Kontrol volume VO dan efek diuji terpisah. |
| Kembali bermain | Unit Sembada terlihat, kamera normal, lapisan pantai dan pemutar VO dilepas, volume musik kembali. |

### Performa langsung

Tiga sesi baru memakai NVIDIA GeForce RTX 3050 Laptop GPU 6 GB. Ukuran jendela 1920 × 1080. Godot melaporkan tekstur viewport 2880 × 1620. Pengukuran hanya mencakup pemutaran sinematik, tanpa pengambilan tangkapan layar atau pembatasan 60 fps.

| Sesi | Rata-rata fps | Persentil ke-99 per frame | Frame terlama |
|---|---:|---:|---:|
| 1 | 139,85 | 13,65 ms | 21,10 ms |
| 2 | 137,76 | 13,05 ms | 24,22 ms |
| 3 | 139,31 | 12,35 ms | 21,47 ms |

Persentil ke-99 berada di bawah 16,67 ms pada ketiga sesi. Beberapa frame melampaui selang tersebut, terutama pada detik pertama. Hasil ini berlaku pada perangkat uji. Saat keluar dari proses uji, Godot mencatat peringatan ObjectDB, yang juga muncul pada pengujian pembanding versi awal. Pada sesi ekspor Godot melaporkan empat resource masih aktif ketika proses ditutup. Sumbernya belum terisolasi.

### Pemeriksaan berkas video

Rekaman Godot dipangkas mulai frame ke-117 dari berkas mentah, tepat ketika antarmuka kartu menghilang. MP4 hasil akhir berisi 900 frame H.264 pada 1920 × 1080, 60 fps, audio AAC stereo 48 kHz dan durasi 15,000 detik. Perbandingan luminans pada resolusi 192 × 108 tidak menemukan dua frame berurutan yang identik. Korelasi dengan rekaman asli menempatkan awal trek VO pada 2,091 detik, sekitar 11 milidetik dari target 2,08. Audio akhir terukur −16,5 LUFS dan puncak sejati −1,1 dBTP. Pengukuran sinyal tidak menilai kualitas akting suara.

## Prompt asli ImageGen

Semua gambar memakai `transparent_background=true`. Prompt di bawah dicatat persis seperti saat pembuatan. Dimensi dan posisi dalam kode mengikuti hasil impor aktual.

### siaga.png

Referensi [assets/ui/battle/arus_balik/cutin.png](../assets/ui/battle/arus_balik/cutin.png) dan [assets/ui/battle/arus_balik/brace.png](../assets/ui/battle/arus_balik/brace.png).

```text
Create a TRANSPARENT 2 by 2 atlas of four CLEAN ANIMATION KEY DRAWINGS for Sembada, a young adult male Javanese warrior. REFERENCE 1 is for facial DESIGN, colors, clothes and detailed cel-shaded anime style ONLY. Completely CHANGE THE POSE AND CAMERA. Do NOT use the foreground foreshortened fist or the dramatic perspective of reference 1. REFERENCE 2 shows sensible hand spacing on a spear but do not use chibi proportions. IMPORTANT: Camera at eye level looking side-on at an adult athlete, MEDIUM waist-up shot with both complete arms and BOTH ELBOWS AND BOTH HANDS clearly visible in every panel. Body facing right in 3/4 profile. Head upright, hair flowing left, brown cloth headband, maroon long sleeve tunic with gold guard on far shoulder. SPEAR HELD AT WAIST LEVEL BELOW CHEST, PARALLEL TO THE GROUND. One perfectly straight brown shaft across the entire lower part of each cell, silver blade at SCREEN RIGHT. Normal anatomical proportions. Rear right hand on viewer LEFT with palm down grips the rear half near hip; near elbow bends BEHIND the fist on viewer left. Forward left hand on viewer RIGHT cradles shaft from below palm up well away from blade, arm reaches gently forward and down from the far shoulder with some bend in elbow. Visible relaxed wrists aligned with forearms, shoulder-width hand spacing. Hands the same size. Nothing near the face. Maintain this exact grip, outfit, relative limb lengths and camera for each frame. Frame 1 eyes closed, low guard. Frame 2 eyes start to open, chin raises, leans slightly forward. Frame 3 eyes locked right, speaks, lowers into fighting stance with whole torso leaning slightly forward, arms pull shaft toward the hip. Frame 4 yells, turns his shoulders right drawing the pole backward with both hands in one motion, tip still points right, arms stay BELOW chest. All frames show same fluid action with same face. Four evenly sized landscape 16:9 cells on a wide landscape transparent canvas. High quality crisp Japanese anime feature film key drawings, subtle gold rim and cyan bounce light. Draw entire figure from hair to hips including both elbows completely inside each cell. Leave thin clear margins between cells. No giant fists, no extra arms, no overhead grip, no labels, no scenery, no frame, no text.
```

### lontar.png

Referensi [assets/ui/battle/arus_balik/brace.png](../assets/ui/battle/arus_balik/brace.png) dan [assets/ui/battle/arus_balik/leap.png](../assets/ui/battle/arus_balik/leap.png).

```text
Make one high-resolution square transparent PNG animation sprite atlas, EXACTLY THREE columns by TWO rows of SIX evenly spaced separate full-body key drawings. All six are Sembada, the same chibi spear fighter in the two original game art references, turned three quarters toward SCREEN RIGHT. Use exactly the reference costume, chibi 4-head proportions, thin dark outline and muted flat cel shading. Long loose dark brown hair swept left, plain copper brown cloth headband, maroon coat with split tails, brown sash and cross strap, one gold shoulder cap, dark cropped pants and dark boots. One single straight wood spear with a silver diamond spearhead on the RIGHT end only, in the hands in EVERY cell. It must stay dead straight and the complete shaft, silver tip, feet, hair and fingers must stay inside each cell with clear empty space to adjacent cells. No shadows no ground no labels no effects no grid lines. Draw a physically convincing sequence of athletic overarm spear throw anticipation. Center each inside their own equal cell; left to right top row: (1) half crouch, both hands rotate his spear from upright to diagonal across chest. (2) feet spread, knees deeply bent, low straight spear across knees, shoulders coiling. (3) twists sideways pulling the spear up toward his shoulder, weight on the rear foot. Bottom row: (4) launching off his back foot with other knee rising, throwing hand high above and behind hair, single spear nearly horizontal above head, other arm opening towards right. (5) in midair spear arm cocked back, opposite arm points right and knee raised. (6) instant before release, torso driving right, throwing elbow leads, grip extended high overhead pointing the spear DOWN 25 degrees toward the right, shaft CLEAR above forehead, other arm back. Strong action arcs. No extra limbs or weapons. This is one 3x2 grid with six equally sized sprites isolated by generous transparent gutters on all sides.
```

### tangkap.png

Referensi [assets/ui/battle/arus_balik/land.png](../assets/ui/battle/arus_balik/land.png) dan [assets/ui/battle/arus_balik/brace.png](../assets/ui/battle/arus_balik/brace.png).

```text
Produce a SINGLE wide (3:1 aspect) transparent game sprite sheet, one row with 3 separate full-body drawings, equally spaced, centered at x=16.67%,50%,83.33% in square cells. Same chibi male spear warrior Sembada in the two game reference images. Exact identity and clothing, simple muted cel shading and fine black outlines. Brown cloth headband, long loose dark brown hair flowing left, maroon coat, brown belt with diagonal leather strap, gold shoulder cap, dark trousers and boots. Faces SCREEN RIGHT in all 3. These are the 3 recovery frames after landing. Left drawing: still bent low rising from the first reference, open hands reaching up, looking to the right, both hands EMPTY, absolutely NO weapon. Center drawing: catches a single long straight brown wooden spear with a simple silver diamond steel spearhead pointing RIGHT diagonally up. Both hands close around it, feet still braced. Right drawing: standing after the catch, elbow bending to absorb the force, holds same spear diagonally across body close to upright, butt near front boot, tip high on the RIGHT. Slight settling hair movement. Keep WHOLE bodies and entire weapons and both boots in frame inside their own cells, well-separated by clear gutters. One coherent design and scale, 4 heads tall. Absolutely NO grid lines, text, scenery, ground, shadows, magic or effects. All transparent background.
```

### layar.png

Referensi [assets/ui/battle/arus_balik/marlin.png](../assets/ui/battle/arus_balik/marlin.png).

```text
Make a single transparent sprite sheet in PORTRAIT aspect ratio 2:3. Stack THREE ISOLATED richly detailed matching artworks of the magical MARLIN fish in the provided reference, one per full-width horizontal strip of equal height, each strip twice as wide as tall. Top middle bottom. Each fish is entirely inside its own row with a generous transparent margin on all sides. Full fish including sword tip and tail. A single long straight sharp golden bill pointing toward the RIGHT on each marlin. Preserve shape and style of the reference ornate Javanese turquoise indigo hydro marlin with huge sail fin, gold traditional batik ornament across dorsal fin, luminous eyes, strong blue-white reflective skin and crescent tail. Top: seen diagonally from underneath, dark backlit underside, heading right, tail curled down, bill angled slightly downward. Middle: side profile swimming to the RIGHT, bill pointed slightly UP, body in marked S bend rising, dorsal fin opening. Bottom: a spectacular dynamic forward foreshortened three-quarter angle seen from low in front looking up, big head and long golden bill point to upper RIGHT, sail stretched out behind it, tail receding toward lower left. Three strong different silhouettes for an action animation. NO scene, NO background, NO waves, NO bubbles, NO glows outside the fish, no frame/grid/letters. Body itself should look like rippling luminous water. High-end premium cel-painted anime RPG game illustration.
```

### buih.png

Referensi [assets/ui/battle/arus_balik/wave.png](../assets/ui/battle/arus_balik/wave.png).

```text
A SINGLE wide transparent landscape high-resolution 2D VFX asset. Paint a spectacular thin breaking SHEET of turquoise sea water split into a crown of many curling tongues and iridescent translucent spray, exquisite tiny droplets and lacy irregular white foam isolated against alpha transparency. In the same detailed anime rendering as the reference's whitecap. Draw an explosive, semi-circular low crown with a valley in the middle and two rising curling walls left and right fanning outward, as if a giant fish just hit the water. Dramatic airborne laminated film of fluid, different sizes of dots, strong streaks and large negative spaces between tall tendrils. Flat thin narrow base on a horizontal line at bottom. Entire shape fully isolated inside canvas. Use white and aquamarine highlights, translucent sapphire shadows. No gold, no decorative designs, no fish or people, no waves behind the single burst, no lighting shafts, no glow, no scenery, no horizon, no text. Transparent background. No cutoffs on sides or top.
```

### kru.png

Referensi [assets/enemies/penyamun_pengintai/idle.png](../assets/enemies/penyamun_pengintai/idle.png) dan [assets/enemies/penyamun_perompak/idle.png](../assets/enemies/penyamun_perompak/idle.png).

```text
Create a square transparent 2x2 atlas of 4 chibi cartoon RPG enemy reaction sprites for this original game. Each hero is shown head to toe, single dagger held firmly in one hand throughout, and faces screen LEFT, same design as reference, 4 heads tall. Keep the EXACT same design, clean thin black contours and muted flat cel shading, super clear, match the head and body proportions. No effects no ground no shadow no frame no grid labels. Two columns and two rows with even transparent gutters, all bodies stay completely inside equally sized quadrants with enough empty alpha around. All feet at bottom of each respective cell. Upper row is the fighter in FIRST reference. Lower row is the fighter in SECOND reference. Left column in both rows: caught off guard as something surges UP from the floor on the LEFT, tense ready stance head lowered, eyes wide looking down-left, free forearm raised in defense, knees braced, knife held low. Right column: struck from left by a heavy wave, torso knocked far backwards toward RIGHT, boots lifted, face winces eyes tightly shut, hair and cloth trailing right, arms flung back, knife in fist, no injury. Clearly different poses. Absolutely no added visual effects, NO water. Top row: masked scout, gray head wrap, red mouth scarf, bandage forearms, sleeveless gray vest. Bottom row: unmasked bare-faced muscular bandit with spiky dark hair, red headband, black vest and brown belt.
```

### pemimpin.png

Referensi [assets/enemies/penyamun_pimpinan/idle.png](../assets/enemies/penyamun_pimpinan/idle.png) dan [assets/enemies/penyamun_pimpinan/p2_idle.png](../assets/enemies/penyamun_pimpinan/p2_idle.png).

```text
Create a square transparent 2x2 atlas of 4 chibi cartoon RPG enemy reaction sprites for this original game. Each hero is shown head to toe, single dagger held firmly in one hand throughout, and faces screen LEFT, same design as reference, 4 heads tall. Keep the EXACT same design, clean thin black contours and muted flat cel shading, super clear, match the head and body proportions. No effects no ground no shadow no frame no grid labels. Two columns and two rows with even transparent gutters, all bodies stay completely inside equally sized quadrants with enough empty alpha around. All feet at bottom of each respective cell. Upper row is the fighter in FIRST reference. Lower row is the fighter in SECOND reference. Left column in both rows: caught off guard as something surges UP from the floor on the LEFT, tense ready stance head lowered, eyes wide looking down-left, free forearm raised in defense, knees braced, knife held low. Right column: struck from left by a heavy wave, torso knocked far backwards toward RIGHT, boots lifted, face winces eyes tightly shut, hair and cloth trailing right, arms flung back, knife in fist, no injury. Clearly different poses. Absolutely no added visual effects, NO water. Both are the same bandit leader, spiky black hair. Both have a maroon scarf covering nose and mouth, charcoal cloak, double crossed leather straps, black boots. Top row plain silver dagger and no headband. Lower row upgraded gold trim shoulder pads, tan headband with two long trailing ends, red eyes, ember orange dagger.
```
