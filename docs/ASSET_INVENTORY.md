# ASSET INVENTORY — LEGENDA AJI SAKA

Inventarisasi lengkap seluruh aset proyek pada `aji_saka/assets/` (61 file) dan `Asset/` (51 file), lengkap dengan metadata dimensi, rasio aspek, transparansi alpha, ukuran file, dan status penggunaan.

## 1. Ringkasan Kategori Aset

| Kategori | Lokasi Utama | Jumlah File | Keterangan |
| :--- | :--- | :---: | :--- |
| Karakter — Aji Saka | `aji_saka/assets/aji/` & `Asset/character/Aji saka_jaka sengkala/` | 21 | Potret `talk0/1`, 8 pose battle sprite, 3 bagian wayang pion, efek keris & wayang, `penjelasan_efek_skill.txt` |
| Karakter — Sembada | `aji_saka/assets/sembada/` & `Asset/character/sembada/` | 16 | Potret 4 ekspresi (`talk0/1`, `angry0/1`) di `Asset/`, 8 pose battle sprite + tombak, `penjelasan_efek_skill.txt` |
| Karakter — Dora | `Asset/character/Dora/` | 5 | **Belum terintegrasi pada prototipe awal:** 4 potret (`talk0/1`, `angry0/1`) + 1 sprite sheet 6 pose (`dora_sprite.png`) |
| Kartu Aksara Jawa | `aji_saka/assets/kartu/` & `Asset/kartu aksara/` | 40 | 20 kartu resolusi game (`160x239`) + 20 master resolusi tinggi (`2304x3072`) |
| UI & Latar | `aji_saka/assets/ui/` & `Asset/UI/` | 30 | `dialog_box`, tombol dialog, bar HP/perisai, `btn_cast`, `btn_reroll`, `bg_hutan.jpg`, `preview_dialog.png` |

## 2. Daftar Lengkap Metadata Aset Proyek (112 File)

| Sumber | Path Relatif | Format | Lebar | Tinggi | Rasio | Alpha | Ukuran (B) | Fungsi / Karakter Terkait |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| `aji_saka/assets` | `aji\arm_back.png` | `.png` | 319 | 420 | 0.76 | True | 16950 | Pion peta wayang Aji Saka |
| `aji_saka/assets` | `aji\arm_front.png` | `.png` | 319 | 420 | 0.76 | True | 17663 | Pion peta wayang Aji Saka |
| `aji_saka/assets` | `aji\atk.png` | `.png` | 627 | 456 | 1.38 | True | 167142 | Sprite pertempuran Aji Saka |
| `aji_saka/assets` | `aji\atk2a.png` | `.png` | 627 | 456 | 1.38 | True | 77137 | Sprite pertempuran Aji Saka |
| `aji_saka/assets` | `aji\atk2b.png` | `.png` | 627 | 456 | 1.38 | True | 77592 | Sprite pertempuran Aji Saka |
| `aji_saka/assets` | `aji\body.png` | `.png` | 319 | 420 | 0.76 | True | 90112 | Pion peta wayang Aji Saka |
| `aji_saka/assets` | `aji\charge.png` | `.png` | 627 | 456 | 1.38 | True | 68733 | Sprite pertempuran Aji Saka |
| `aji_saka/assets` | `aji\fly.png` | `.png` | 627 | 456 | 1.38 | True | 66310 | Sprite pertempuran Aji Saka |
| `aji_saka/assets` | `aji\heal.png` | `.png` | 627 | 456 | 1.38 | True | 76572 | Sprite pertempuran Aji Saka |
| `aji_saka/assets` | `aji\hit.png` | `.png` | 627 | 456 | 1.38 | True | 69553 | Sprite pertempuran Aji Saka |
| `aji_saka/assets` | `aji\idle.png` | `.png` | 627 | 456 | 1.38 | True | 73243 | Sprite pertempuran Aji Saka |
| `aji_saka/assets` | `aji\portrait.png` | `.png` | 377 | 700 | 0.54 | True | 259493 | Potret dialog/cut-in Aji Saka |
| `aji_saka/assets` | `aji\talk0.png` | `.png` | 377 | 700 | 0.54 | True | 259493 | Potret dialog/cut-in Aji Saka |
| `aji_saka/assets` | `aji\talk1.png` | `.png` | 377 | 700 | 0.54 | True | 259655 | Potret dialog/cut-in Aji Saka |
| `aji_saka/assets` | `kartu\ba.png` | `.png` | 160 | 239 | 0.67 | True | 30048 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\ca.png` | `.png` | 160 | 239 | 0.67 | True | 33461 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\da.png` | `.png` | 160 | 239 | 0.67 | True | 19798 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\dha.png` | `.png` | 160 | 239 | 0.67 | True | 35850 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\ga.png` | `.png` | 160 | 239 | 0.67 | True | 29700 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\ha.png` | `.png` | 160 | 239 | 0.67 | True | 32921 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\ja.png` | `.png` | 160 | 239 | 0.67 | True | 37297 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\ka.png` | `.png` | 160 | 239 | 0.67 | True | 33181 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\la.png` | `.png` | 160 | 239 | 0.67 | True | 18698 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\ma.png` | `.png` | 160 | 239 | 0.67 | True | 29786 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\na.png` | `.png` | 160 | 239 | 0.67 | True | 33767 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\nga.png` | `.png` | 160 | 239 | 0.67 | True | 30246 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\nya.png` | `.png` | 160 | 239 | 0.67 | True | 35870 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\pa.png` | `.png` | 160 | 239 | 0.67 | True | 36304 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\ra.png` | `.png` | 160 | 239 | 0.67 | True | 33279 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\sa.png` | `.png` | 160 | 239 | 0.67 | True | 19497 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\ta.png` | `.png` | 160 | 239 | 0.67 | True | 19570 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\tha.png` | `.png` | 160 | 239 | 0.67 | True | 30675 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\wa.png` | `.png` | 160 | 239 | 0.67 | True | 18863 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `kartu\ya.png` | `.png` | 160 | 239 | 0.67 | True | 35112 | Kartu Aksara Jawa (Combat & Kitab) |
| `aji_saka/assets` | `sembada\atk.png` | `.png` | 734 | 417 | 1.76 | True | 78980 | Sprite pertempuran Sembada |
| `aji_saka/assets` | `sembada\atk2a.png` | `.png` | 734 | 417 | 1.76 | True | 85641 | Sprite pertempuran Sembada |
| `aji_saka/assets` | `sembada\atk2b.png` | `.png` | 734 | 417 | 1.76 | True | 65435 | Sprite pertempuran Sembada |
| `aji_saka/assets` | `sembada\atk_b.png` | `.png` | 734 | 417 | 1.76 | True | 93284 | Sprite pertempuran Sembada |
| `aji_saka/assets` | `sembada\charge.png` | `.png` | 734 | 417 | 1.76 | True | 78907 | Sprite pertempuran Sembada |
| `aji_saka/assets` | `sembada\heal.png` | `.png` | 734 | 417 | 1.76 | True | 77432 | Sprite pertempuran Sembada |
| `aji_saka/assets` | `sembada\hit.png` | `.png` | 734 | 417 | 1.76 | True | 78907 | Sprite pertempuran Sembada |
| `aji_saka/assets` | `sembada\idle.png` | `.png` | 734 | 417 | 1.76 | True | 79464 | Sprite pertempuran Sembada |
| `aji_saka/assets` | `sembada\portrait.png` | `.png` | 425 | 700 | 0.61 | True | 153550 | Potret dialog Sembada |
| `aji_saka/assets` | `sembada\spear.png` | `.png` | 372 | 46 | 8.09 | True | 12510 | Proyektil tombak Sembada |
| `aji_saka/assets` | `ui\auto_off.png` | `.png` | 46 | 64 | 0.72 | True | 1947 | UI Sistem Dialog |
| `aji_saka/assets` | `ui\auto_on.png` | `.png` | 46 | 64 | 0.72 | True | 583 | UI Sistem Dialog |
| `aji_saka/assets` | `ui\bg_hutan.jpg` | `.jpg` | 1280 | 825 | 1.55 | False | 135718 | Latar lingkungan hutan painterly |
| `aji_saka/assets` | `ui\btn_cast.png` | `.png` | 201 | 200 | 1 | True | 18244 | UI Sistem Pertempuran |
| `aji_saka/assets` | `ui\btn_reroll.png` | `.png` | 201 | 200 | 1 | True | 19961 | UI Sistem Pertempuran |
| `aji_saka/assets` | `ui\def_fill.png` | `.png` | 135 | 180 | 0.75 | True | 4197 | UI Sistem Pertempuran |
| `aji_saka/assets` | `ui\dialog_box.png` | `.png` | 900 | 314 | 2.87 | True | 68723 | UI Sistem Dialog |
| `aji_saka/assets` | `ui\hide.png` | `.png` | 120 | 64 | 1.88 | True | 6612 | UI Sistem Dialog |
| `aji_saka/assets` | `ui\hp_border.png` | `.png` | 135 | 180 | 0.75 | True | 9543 | UI Sistem Pertempuran |
| `aji_saka/assets` | `ui\hp_fill.png` | `.png` | 135 | 180 | 0.75 | True | 7023 | UI Sistem Pertempuran |
| `aji_saka/assets` | `ui\hp_fill_enemy.png` | `.png` | 135 | 180 | 0.75 | True | 6421 | UI Sistem Pertempuran |
| `aji_saka/assets` | `ui\keris.png` | `.png` | 67 | 260 | 0.26 | True | 15953 | Efek visual serangan khusus Aji Saka |
| `aji_saka/assets` | `ui\log.png` | `.png` | 90 | 64 | 1.41 | True | 2505 | UI Sistem Dialog |
| `aji_saka/assets` | `ui\next.png` | `.png` | 89 | 64 | 1.39 | True | 2584 | UI Sistem Dialog |
| `aji_saka/assets` | `ui\skip.png` | `.png` | 56 | 64 | 0.88 | True | 2192 | UI Sistem Dialog |
| `aji_saka/assets` | `ui\wayang_fill.png` | `.png` | 456 | 600 | 0.76 | True | 46782 | Efek visual serangan khusus Aji Saka |
| `aji_saka/assets` | `ui\wayang_line.png` | `.png` | 456 | 600 | 0.76 | True | 113373 | Efek visual serangan khusus Aji Saka |
| `Asset` | `character\Aji saka_jaka sengkala\aji_wayang.png` | `.png` | 1440 | 2560 | 0.56 | True | 837165 | Efek skill/wayang Aji Saka |
| `Asset` | `character\Aji saka_jaka sengkala\potrait\aji_talk0.png` | `.png` | 2304 | 3072 | 0.75 | True | 2922190 | Potret dialog/cut-in Aji Saka |
| `Asset` | `character\Aji saka_jaka sengkala\potrait\aji_talk1.png` | `.png` | 2304 | 3072 | 0.75 | True | 2923499 | Potret dialog/cut-in Aji Saka |
| `Asset` | `character\Aji saka_jaka sengkala\sprite\efek_keris.png` | `.png` | 1280 | 1280 | 1 | True | 175750 | Efek skill/wayang Aji Saka |
| `Asset` | `character\Aji saka_jaka sengkala\sprite\efek_wayang.png` | `.png` | 1440 | 2560 | 0.56 | True | 520518 | Efek skill/wayang Aji Saka |
| `Asset` | `character\Aji saka_jaka sengkala\sprite\penjelasan_efek_skill.txt` | `.txt` | - | - | - | - | 870 | Sprite pertempuran Aji Saka |
| `Asset` | `character\Aji saka_jaka sengkala\sprite\sprite_ajisaka.png` | `.png` | 1536 | 1024 | 1.5 | True | 705147 | Sprite pertempuran Aji Saka |
| `Asset` | `character\Dora\Potrait_\Dora_angry0.png` | `.png` | 2304 | 3072 | 0.75 | True | 2297362 | Potret ekspresi marah/tegang Dora (Bab 3) |
| `Asset` | `character\Dora\Potrait_\Dora_angry1.png` | `.png` | 2304 | 3072 | 0.75 | True | 2302991 | Potret ekspresi marah/tegang Dora (Bab 3) |
| `Asset` | `character\Dora\Potrait_\Dora_talk0.png` | `.png` | 2304 | 3072 | 0.75 | True | 2297762 | Potret dialog normal Dora (Prolog/Bab 2/Flashback) |
| `Asset` | `character\Dora\Potrait_\Dora_talk1.png` | `.png` | 2304 | 3072 | 0.75 | True | 2300817 | Potret dialog normal Dora (Prolog/Bab 2/Flashback) |
| `Asset` | `character\Dora\Sprite\dora_sprite.png` | `.png` | 1536 | 1024 | 1.5 | True | 426852 | Sprite sheet 6 pose pertempuran Dora (perlu slicing) |
| `Asset` | `character\sembada\Potrait_\sembada_angry0.png` | `.png` | 2304 | 3072 | 0.75 | True | 1490178 | Potret ekspresi marah/tegang Sembada (Bab 3) |
| `Asset` | `character\sembada\Potrait_\sembada_angry1.png` | `.png` | 2304 | 3072 | 0.75 | True | 1497204 | Potret ekspresi marah/tegang Sembada (Bab 3) |
| `Asset` | `character\sembada\Potrait_\sembada_talk0.png` | `.png` | 2304 | 3072 | 0.75 | True | 1485514 | Potret dialog Sembada |
| `Asset` | `character\sembada\Potrait_\sembada_talk1.png` | `.png` | 2304 | 3072 | 0.75 | True | 1493443 | Potret dialog Sembada |
| `Asset` | `character\sembada\Sprite\penjelasan_efek_skill.txt` | `.txt` | - | - | - | - | 672 | Sprite pertempuran Sembada |
| `Asset` | `character\sembada\Sprite\sprite_sembada.png` | `.png` | 1536 | 1024 | 1.5 | True | 633066 | Sprite pertempuran Sembada |
| `Asset` | `kartu aksara\10_kartu_la.png` | `.png` | 2304 | 3072 | 0.75 | True | 410437 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\11_kartu_pa.png` | `.png` | 2304 | 3072 | 0.75 | True | 720242 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\12_kartu_dha.png` | `.png` | 2304 | 3072 | 0.75 | True | 702613 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\13_kartu_ja.png` | `.png` | 2304 | 3072 | 0.75 | True | 711651 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\14_kartu_ya.png` | `.png` | 2304 | 3072 | 0.75 | True | 680009 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\15_kartu_nya.png` | `.png` | 2304 | 3072 | 0.75 | True | 679122 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\16_kartu_ma.png` | `.png` | 2304 | 3072 | 0.75 | True | 457419 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\17_kartu_ga.png` | `.png` | 2304 | 3072 | 0.75 | True | 462861 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\18_kartu_ba.png` | `.png` | 2304 | 3072 | 0.75 | True | 449268 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\19_kartu_tha.png` | `.png` | 2304 | 3072 | 0.75 | True | 457819 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\1_kartu_ha.png` | `.png` | 2304 | 3072 | 0.75 | True | 613307 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\20_kartu_nga.png` | `.png` | 2304 | 3072 | 0.75 | True | 459917 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\2_kartu_na.png` | `.png` | 2304 | 3072 | 0.75 | True | 622615 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\3_kartu_ca.png` | `.png` | 2304 | 3072 | 0.75 | True | 598385 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\4_kartu_ra.png` | `.png` | 2304 | 3072 | 0.75 | True | 610473 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\5_kartu_ka.png` | `.png` | 2304 | 3072 | 0.75 | True | 593851 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\6_kartu_da.png` | `.png` | 2304 | 3072 | 0.75 | True | 421754 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\7_kartu_ta.png` | `.png` | 2304 | 3072 | 0.75 | True | 415612 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\8_kartu_sa.png` | `.png` | 2304 | 3072 | 0.75 | True | 418998 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `kartu aksara\9_kartu_wa.png` | `.png` | 2304 | 3072 | 0.75 | True | 422315 | Kartu Aksara Jawa (Combat & Kitab) |
| `Asset` | `UI\autoplay_off.png` | `.png` | 2048 | 2048 | 1 | True | 138390 | UI Sistem Dialog |
| `Asset` | `UI\autoplay_on.png` | `.png` | 2048 | 2048 | 1 | True | 118037 | UI Sistem Dialog |
| `Asset` | `UI\bg_dialog_hutan.png` | `.png` | 1682 | 1084 | 1.55 | True | 2233130 | Latar lingkungan hutan painterly |
| `Asset` | `UI\button_dialog.png` | `.png` | 2048 | 2048 | 1 | True | 136750 | UI Sistem Dialog |
| `Asset` | `UI\dialog_box.png` | `.png` | 1682 | 1084 | 1.55 | True | 202055 | UI Sistem Dialog |
| `Asset` | `UI\hide_ui_dialog.png` | `.png` | 2048 | 2048 | 1 | True | 158594 | UI Sistem Dialog |
| `Asset` | `UI\hp_and_shield_border.png` | `.png` | 1280 | 1280 | 1 | True | 88748 | UI Sistem Pertempuran |
| `Asset` | `UI\hp_bar.png` | `.png` | 1280 | 1280 | 1 | True | 53788 | UI Sistem Pertempuran |
| `Asset` | `UI\logs_dialog.png` | `.png` | 2048 | 2048 | 1 | True | 140467 | UI Sistem Dialog |
| `Asset` | `UI\preview_dialog.png` | `.png` | 1682 | 1084 | 1.55 | True | 1967829 | UI Sistem Dialog |
| `Asset` | `UI\reroll_card_button.png` | `.png` | 1280 | 1280 | 1 | True | 122116 | UI Sistem Pertempuran |
| `Asset` | `UI\shield_bar.png` | `.png` | 1280 | 1280 | 1 | True | 46957 | UI Sistem Pertempuran |
| `Asset` | `UI\skip_dialog.png` | `.png` | 2048 | 2048 | 1 | True | 148939 | UI Sistem Dialog |

## 3. Kebutuhan Aset Tambahan (Gap Produksi yang Diisi Secara Orisinal)

1. **Slicing & Optimasi Aset Orisinal `Asset/`:**
   - Slice `Asset/character/Dora/Sprite/dora_sprite.png` menjadi 6 pose terpisah sejajar garis kaki di `res://assets/dora/`.
   - Optimasi & impor 4 potret Dora (`talk0/1`, `angry0/1`) ke `res://assets/dora/` dan 4 potret Sembada (`talk0/1`, `angry0/1`) ke `res://assets/sembada/`.
2. **Latar Lokasi Cerita (Baru, gaya Painterly Javanese Vintage Fantasy):**
   - `bg_pulau_majeti.png`, `bg_pulau_majeti_senja.png`, `bg_desa_medang.png`, `bg_istana_cengkar.png`, `bg_tebing_laut.png`, `bg_istana_ajisaka.png`.
3. **Potret & Sprite NPC/Antagonis (Baru, selaras gaya potret orisinal):**
   - Potret & Sprite Battle: Prabu Dewata Cengkar, Pengawal Istana Medang Kamulan.
   - Potret Dialog: Nyai Sengkeran, Patih Kamulan.
4. **Audio (Baru, Sintesis Prosedural Gamelan Pelog/Slendro):**
   - 6 BGM tematik, ambient alam, serta SFX UI, dialog, dan combat di `AudioManager`.
