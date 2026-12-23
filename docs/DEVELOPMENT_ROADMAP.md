# DEVELOPMENT ROADMAP — LEGENDA AJI SAKA

Rencana produksi bertahap dari Milestone 1 hingga Milestone 11 untuk membangun **Legenda Aji Saka** pada **Godot Engine 4.7.2**.

---

## Ringkasan Tahapan Produksi

| Milestone | Fokus Utama | Deliverable Utama | Kriteria Selesai (DoD) |
| :--- | :--- | :--- | :--- |
| **M1 — Project Discovery & Audit** | Verifikasi workspace, Godot 4.7.2, MCP, dokumen cerita, aset lokal & DLC | `PROJECT_AUDIT.md`, `ASSET_INVENTORY.md`, `DLC_ASSET_INVENTORY.md`, `ASSET_LICENSE_REGISTER.md`, `STORY_ANALYSIS.md`, `DEVELOPMENT_ROADMAP.md` | Seluruh dokumen faktual tersedia, baseline runtime teruji via MCP |
| **M2 — Game Design Document** | Visi final, 3 lapisan gameplay, UI/UX, arsitektur Godot 4.7.2 | `GAME_DESIGN_DOCUMENT.md` | Konsisten dengan aset orisinal & kedua dokumen cerita |
| **M3 — Core Foundation** | Autoload modular, transisi scene, save/load, audio gamelan prosedural, Main Menu, Settings, Pause | `GameManager`, `SceneManager`, `AudioManager`, `SaveManager`, `QuestManager`, `MainMenu`, `SettingsUI`, `PauseMenu` | Game boot ke Main Menu, pengaturan tersimpan, save/load teruji |
| **M4 — Dialogue & Cinematic System** | Engine VN modular berbasis JSON, multi-potret + ekspresi (Aji Saka, Dora, Sembada, NPC), latar dinamis, cutscene kain & Hanacaraka | `DialogueScene`, `DialogueManager`, `resources/dialogues/*.json` | Dialog asli berjalan mulus, lip-sync & ekspresi aktif, log/auto/hide/skip berfungsi |
| **M5 — Exploration & Quest System** | Eksplorasi 2D interaktif (gerak karakter, NPC/objek interaktif, indikator, objective HUD) + Peta Ekspedisi Nusantara | `ExplorationScene`, `Interactable`, `MapScene` (refactored) | Pemain bisa berjalan, berinteraksi, memperbarui quest, dan berpindah lokasi tanpa softlock |
| **M6 — Turn-Based Aksara Combat** | Refactor sistem kartu aksara modular, integrasi sprite penuh Dora, musuh bervisual, duel tragedi Sembada vs Dora | `CombatScene`, `CombatVFX`, `Aksara`, `CharacterData` | Seluruh 3 encounter dapat dimainkan & diselesaikan; duel Dora vs Sembada mempertahankan akhir tragedi |
| **M7 — Vertical Slice** | Paket kualitas akhir **Prolog — Titipan di Pulau Majeti** | Latar Pulau Majeti, Aji Saka + Dora + Sembada, dialog penuh, cutscene keris, ambience laut/angin, transisi | Dapat dimainkan mandiri dari Bab Cerita & teruji tanpa error |
| **M8 — Full Story Production** | Seluruh 15 beat cerita dari Prolog Medang Kamulan hingga Hanacaraka True Ending | 10+ file JSON dialog, 3 area eksplorasi 2D, 3 combat encounter, 2 cutscene spesial, Credits | Alur lengkap dari New Game sampai Hanacaraka True Ending dapat ditamatkan |
| **M9 — Polishing** | Pencahayaan atmosfer, partikel, keseimbangan combat, audio crossfade, animasi transisi & UI | Polish lintas seluruh scene | Konsistensi visual *Javanese Vintage Fantasy*, zero visual clipping |
| **M10 — Quality Assurance** | Pengujian menyeluruh via Godot MCP & verifikasi script/scene/save/ending | `QA_TEST_REPORT.md` | Zero critical parser/runtime error, zero warning baru, semua jalur teruji |
| **M11 — Final Documentation** | Pembaruan README, kontrol, panduan instalasi & build, log integrasi aset | `README.md`, `ASSET_INTEGRATION_LOG.md`, `TECHNICAL_DOCS.md` | Dokumentasi lengkap dan sesuai kondisi build final |
