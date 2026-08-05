# MASTER ROADMAP VYSERA (Project Bible & Single Source of Truth)

> **Single Source of Truth & Project Bible**  
> Dokumen ini adalah acuan resmi tunggal untuk seluruh perencanaan strategis, evolusi kapabilitas produk (*product capabilities evolution*), dan status progres pengembangan **Vysera** (Phase 1–170). Dokumen ini berfokus pada target, deliverable, dependency, dan penguncian status phase. Seluruh prosedur teknis eksekusi, workflow Multi-Agent, aturan Primary Ownership, dan Work Package diatur secara terpisah dalam `EXECUTION_PLAN.md`.

---

## 🏛️ Project Governance & Document Relationship

Untuk menjaga kejelasan tata kelola dan mencegah tumpang tindih informasi, proyek Vysera dikelola melalui **tiga dokumen acuan resmi** dengan fungsi terpisah yang saling melengkapi:

```
+-----------------------------------------------------------------------+
|                    PRD (Product Requirement Document)                  |
|          Mengatur: Spesifikasi Fitur, UX Flow, & User Value           |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|              MASTER_ROADMAP.md (Single Source of Truth Progress)      |
|          Mengatur: Strategic Goals, Phase Capabilities, Status Phase  |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|             EXECUTION_PLAN.md (Single Source of Truth Execution Workflow)|
|          Mengatur: SOP Multi-Agent, Work Package, File Ownership, QA   |
+-----------------------------------+-----------------------------------+
```

### Detail Hubungan Dokumen:
1. **PRD (Product Requirement Document)**: Acuan konseptual untuk spesifikasi fitur, nilai bagi pengguna (*user value*), dan kebutuhan antarmuka.
2. **`MASTER_ROADMAP.md`**: **Single Source of Truth** untuk arah strategis produk, urutan fase (Phase 1–170), deliverable utama, dependency antar-fase, persentase progres proyek, dan penguncian status phase (`🔒 Locked`). Roadmap tidak mengatur alur teknis harian maupun pembagian berkas.
3. **`EXECUTION_PLAN.md`**: **Single Source of Truth** untuk Prosedur Operasional Standar (SOP) eksekusi teknis, workflow kolaborasi Multi-Agent, aturan *Primary Ownership*, pembagian *Work Package* (WP), serta Quality Gate.

> ℹ️ **Referensi Silang Teknis**: Seluruh implementasi teknis wajib mengacu pada `EXECUTION_PLAN.md v1.1`. `MASTER_ROADMAP.md` hanya mengatur *apa* yang dibangun dan *kapan* status phase dikunci.

---

## 🤖 AI Team Structure Overview

Pengerjaan proyek Vysera dikerjakan oleh tim AI multi-agent dengan pembagian peran ringkas sebagai berikut (detail lengkap di `EXECUTION_PLAN.md`):

- **GPT (GPT-5)**: Product Architect & Technical Lead *(Non-coding: Planning, Contract Design, Code Review, Phase Approval, Roadmap Management)*.
- **Hermes CLI #1 (Claude Sonnet 4.6)**: Flutter Feature Team *(Presentation Layer, UI Components, Riverpod State di `lib/features/`, `lib/presentation/`)*.
- **Hermes CLI #2 (DeepSeek V4 Flash)**: AI/Core Runtime Team *(Core Domain, AI Engine, Local DB, Plugin Engine, IPC Bus di `lib/core/`)*.
- **Antigravity (Gemini Flash)**: Planning, QA, Documentation & Architecture Auditor *(Maintainer Dokumen, Audit Primary Ownership, QA Automation)*.
- **Codex CLI (GPT-5.5)** *(Opsional)*: On-demand Quality Engineer *(Deep Bug Audit, Refactoring Algoritma Kompleks, Profiling CPU/Memori)*.

---

## 👁️ Vision & Product Overview

**Vysera** adalah **Personal AI Workspace & Second Brain** yang dirancang khusus untuk penggunaan pribadi (solo user). 

### Scope Boundaries:
- 🟢 **Personal Workspace**: Fokus pada produktivitas pribadi, pemrosesan berkas lokal, manajemen pengetahuan, dan automasi individu.
- 🔴 **NOT SaaS**: Tidak dirancang sebagai platform multi-tenant, komersial, atau berlangganan.
- 🔴 **NOT Multi-User**: Tidak menyediakan manajemen tim, peran user (RBAC), atau kolaborasi real-time multi-pengguna.
- 🔴 **NOT Marketplace**: Tidak memiliki store/marketplace publik internal maupun eksternal. Sistem plugin bersifat 100% internal/lokal.
- 🔴 **NOT Play Store Target**: Tidak ditargetkan untuk publikasi toko aplikasi publik.

---

## 🛠️ Development Principles

1. **Clean Architecture**: Pemisahan lapisan yang tegas antara Data (Repositories/Providers), Domain (Use Cases/Entities), dan Presentation (UI/State Management).
2. **Flutter First**: Pengalaman aplikasi native lintas platform (Desktop & Mobile) menggunakan Flutter sebagai kerangka kerja utama.
3. **Offline First**: Seluruh data primer tersimpan dan dapat diakses penuh secara lokal tanpa ketergantungan koneksi internet.
4. **Local Data Ownership**: Pengguna memegang kendali 100% atas basis data, enkripsi, dan berkas pribadi.
5. **AI Optional (BYO Key)**: Fitur AI bersifat opsional dan fleksibel; pengguna menggunakan API Key pribadi (Bring Your Own Key) atau model lokal (LLM lokal).
6. **Plugin-based (Internal)**: Sistem ekstensibel berbasis plugin internal independen untuk menambah kemampuan workspace secara privat tanpa merusak core runtime.
7. **Modular**: Setiap komponen dibangun dalam modul decoupled yang terisolasi dengan kontrak interface yang jelas.
8. **Backward Compatible**: Perubahan arsitektur dan migrasi data wajib mempertahankan kompatibilitas ke belakang tanpa mengancam data pengguna.
9. **Work Package Driven (Phase 22+)**: Mulai Phase 22, seluruh implementasi wajib menggunakan sistem Work Package (WP) terisolasi sesuai ketentuan di `EXECUTION_PLAN.md` agar pengerjaan paralel multi-agent berjalan tanpa *merge conflict*.

---

## 📸 Current Project Status Snapshot

Ringkasan status kelompok fase proyek Vysera saat ini:

- 🟢 **Foundation (Phase 1–10)**: ✅ Completed `🔒 Locked`
- 🟢 **Product Design & Web Foundation (Phase 11–21)**: ✅ Completed `🔒 Locked` (Phase 21 Completed)
- 🟡 **Web Foundation & Enhancement (Phase 22–30)**: 🚧 In Progress (Current: Phase 22)
- ⏳ **AI Core Foundation (Phase 31–40)**: Planned
- ⏳ **Flutter Foundation & Migration (Phase 41–75)**: Planned
- ⏳ **Personal Database (Phase 76–85)**: Planned
- ⏳ **AI Runtime Integration (Phase 86–100)**: Planned
- ⏳ **Workspace Intelligence (Phase 101–115)**: Planned
- ⏳ **Advanced Productivity (Phase 116–125)**: Planned
- ⏳ **File Intelligence & Automation (Phase 126–145)**: Planned
- ⏳ **Personal Knowledge Engine (Phase 146–155)**: Planned
- ⏳ **Quality & Personal Release (Phase 156–170)**: Planned

---

## 🏷️ Progress Legend

| Simbol | Status | Keterangan |
| :---: | :--- | :--- |
| `[x]` | **Completed** | Selesai dikerjakan dan telah lolos pengujian/verifikasi. |
| `[/]` | **In Progress** | Sedang dalam proses pengerjaan/pengembangan aktif. |
| `[ ]` | **Planned** | Direncakan untuk dikerjakan pada fase mendatang. |
| `🔒` | **Locked** | Scope dikunci dan tidak boleh diubah tanpa persetujuan eksplisit. |

---

## 📊 Current Progress

```
Progress Bar: [██████░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░] 12.35%
```

- **Current Phase**: Phase 22 (Web Foundation / Active WP Execution)
- **Completed Phases**: Phase 1 – Phase 21 (21 Phase Selesai & `🔒 Locked`)
- **Next Phase**: Phase 22 – Phase 30
- **Overall Progress**: **12.35%** (21 / 170 Phase Selesai)

---

## 📋 Phase Progress Table

| Phase Range | Nama Kelompok Phase | Status | Total Phase | Summary Deliverables |
| :--- | :--- | :---: | :---: | :--- |
| **Phase 1–5** | Foundation | `[x]` Completed `🔒` | 5 | Setup repositori Git, struktur folder dasar, environment setup. |
| **Phase 6–10** | Research & Discovery | `[x]` Completed `🔒` | 5 | Riset arsitektur lokal, evaluasi DB, dokumen spesifikasi. |
| **Phase 11–20** | Product Design | `[x]` Completed `🔒` | 10 | Design system audit, token visual, wireframe & mockup UI. |
| **Phase 21–30** | Web Foundation | `[/]` In Progress | 10 | Phase 21 Web MVP PoC Completed `🔒`, Phase 22 Active WP. |
| **Phase 31–38** | AI Core Foundation | `[ ]` Planned | 8 | AI Service Layer, adapter provider LLM, prompt formatting. |
| **Phase 39** | Multi-Agent Runtime | `[ ]` Planned | 1 | Agent Coordinator Engine & IPC message bus terisolasi. |
| **Phase 40** | Plugin Runtime | `[ ]` Planned | 1 | Plugin Loader Engine & Lifecycle Manager. |
| **Phase 41–50** | Flutter Foundation | `[ ]` Planned | 10 | Core Domain, Data Layer, Riverpod, M3 Tokens, App Shell, Navigation, Shared Components, Initial Feature Foundation. |
| **Phase 51–75** | Flutter Feature Migration | `[ ]` Planned | 25 | Feature Layer (Today, Spaces, Notes, Tasks, Calendar, Files, AI, Settings, Profile, Search, Plugin UI, Multi-Agent UI, Paritas Web MVP). |
| **Phase 76–85** | Personal Database | `[ ]` Planned | 10 | Local Storage (SQLite/Isar/Hive), Enkripsi data lokal & Repository Pattern. |
| **Phase 86–100** | AI Runtime Integration | `[ ]` Planned | 15 | BYO API Key, Provider Abstraction, Streaming UI, Tool Calling, Plugin Calling, Context Injection, Cloud/Local LLM. |
| **Phase 101–115** | Workspace Intelligence | `[ ]` Planned | 15 | Smart Auto-indexer, Auto-tagger, Local Semantic Search Engine. |
| **Phase 116–125** | Advanced Productivity | `[ ]` Planned | 10 | Fitur produktivitas lanjutan: Habit Tracker, Routine Manager, Focus Mode, Daily/Weekly Review, Pomodoro Timer. |
| **Phase 126–135** | File Intelligence | `[ ]` Planned | 10 | Internal File Explorer, Document Parser, PDF Viewer & Attachment AI. |
| **Phase 136–145** | Automation | `[ ]` Planned | 10 | Local Workflow Builder UI, Rule Trigger Engine & Scheduler. |
| **Phase 146–155** | Personal Knowledge | `[ ]` Planned | 10 | Knowledge Graph Visualizer, Backlink Manager, Obsidian Markdown Parser. |
| **Phase 156–165** | Quality & Optimization | `[ ]` Planned | 10 | Test Suite (Unit/Widget/Integration), Profiling Memori/CPU, UX Polish. |
| **Phase 166–170** | Personal Release | `[ ]` Planned | 5 | Desktop Installers, Auto Local Backup/Restore, Final Release Build. |

---

## 🗺️ Master Roadmap (Phase 1 - Phase 170)

### 🔹 Phase 1 - 5: Foundation `[x] 🔒` (Completed)
- **Tujuan Utama**: Meletakkan dasar repositori, struktur folder, konfig dasar, dan fondasi awal proyek.
- **Deliverables Utama**: Setup awal repositori Git, struktur proyek, analisis awal, dan environment base setup.
- **Status saat ini**: ✅ Completed (`🔒 Locked`)
- **Dependency**: Tidak ada.

---

### 🔹 Phase 6 - 10: Research & Discovery `[x] 🔒` (Completed)
- **Tujuan Utama**: Riset teknis mengenai kebutuhan Personal AI Workspace, evaluasi arsitektur lokal, dan seleksi stack.
- **Deliverables Utama**: Dokumen spesifikasi kebutuhan, perbandingan database lokal, serta mitigasi risiko arsitektur.
- **Status saat ini**: ✅ Completed (`🔒 Locked`)
- **Dependency**: Phase 1 - 5.

---

### 🔹 Phase 11 - 20: Product Design `[x] 🔒` (Completed)
- **Tujuan Utama**: Perancangan sistem UI/UX, desain antarmuka, layout workspace, serta token desain visual.
- **Deliverables Utama**: Wireframe workspace, sistem warna/tipografi, mockup UI, dan alur interaksi pengguna.
- **Status saat ini**: ✅ Completed (`🔒 Locked`)
- **Dependency**: Phase 6 - 10.

---

### 🔹 Phase 21: Web MVP Proof of Concept `[x] 🔒` (Completed)
- **Tujuan Utama**: Pembangunan Web MVP sebagai pembuktian konsep (Proof of Concept) antarmuka dan interaksi dasar.
- **Deliverables Utama**: Prototype Web MVP fungsional, komponen dasar UI Web, dan validasi antarmuka workspace.
- **Status saat ini**: ✅ Completed (`🔒 Locked`)
- **Dependency**: Phase 11 - 20.

---

### 🔹 Phase 22 - 30: Web Foundation & Enhancement `[/]` (In Progress)
- **Tujuan Utama**: Pengembangan dan penyempurnaan pondasi Web MVP serta penyiapan modul fondasi teknis antarmuka.
- **Deliverables Utama**: Peningkatan stabilitas Web MVP, penyempurnaan UI layout, dan integrasi awal modul antarmuka.
- **Status saat ini**: 🚧 In Progress (Phase 22 Active)
- **Dependency**: Phase 21.

---

### 🔹 Phase 31 - 38: AI Core Foundation `[ ]` (Planned)
- **Tujuan Utama**: Integrasi pondasi AI Engine, penanganan API Key (BYO Key), prompt formatting, dan provider interface dasar.
- **Deliverables Utama**: AI Service Layer, adapter provider LLM, prompt templates engine, dan error handling AI.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 21 - 30.

---

### 🔹 Phase 39: Multi-Agent Runtime `[ ]` (Planned)
- **Tujuan Utama**: Pembangunan sistem eksekusi Multi-Agent terisolasi untuk menangani tugas spesifik/subagent.
- **Deliverables Utama**: Agent Coordinator Engine, IPC/Message Bus antar agent, dan pengelola context window subagent.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 31 - 38.

---

### 🔹 Phase 40: Plugin Runtime `[ ]` (Planned)
- **Tujuan Utama**: Arsitektur ekstensibilitas berbasis plugin internal untuk mendukung modul tambahan tanpa mengubah core.
- **Deliverables Utama**: Plugin Loader Engine, Plugin Lifecycle Manager, dan sandboxing interface plugin internal.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 39.

---

### 🔹 Phase 41 - 50: Flutter Foundation `[ ]` (Planned)
- **Tujuan Utama**: Pembangunan fondasi Flutter Native App secara menyeluruh, mencakup Clean Architecture layer, Core Domain, Data Layer abstractions, Riverpod State Management, M3 Design System Tokens, App Shell, Navigation, Shared Components, dan Initial Feature Foundation.
- **Deliverables Utama**: Clean Architecture folder hierarchy (`lib/core`, `lib/features`, `lib/shared`, `lib/presentation`), Core Domain contracts, Data Layer abstractions, Riverpod State Management setup, M3 Design System Tokens (`colors`, `typography`, `spacing`, `border_radius`), 25+ shared atomic UI components (`Buttons`, `Inputs`, `Cards`, `Layout`, `Indicators`, `States`), GoRouter navigation setup, Responsive App Shell, Setup Wizard onboarding flow, dan Initial Feature Foundation scaffolds.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 40.

---

### 🔹 Phase 51 - 75: Flutter Feature Migration `[ ]` (Planned)
- **Tujuan Utama**: Migrasi penuh seluruh lapisan fitur (Feature Layer) dari Web MVP ke dalam Flutter Native app dengan paritas fitur 100% dan performa tinggi.
- **Deliverables Utama**: Implementasi penuh modul Today Dashboard, Spaces Workspace, Notes Editor, Tasks Management, Calendar View, Files Management, AI Assistant Dashboard, Settings Manager, User Profile, Global Search, UI Integrasi Plugin Internal, serta Antarmuka Multi-Agent UI.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 41 - 50.

---

### 🔹 Phase 76 - 85: Personal Database `[ ]` (Planned)
- **Tujuan Utama**: Implementasi penyimpanan data lokal (SQLite/Isar/Hive), skema relasional, dan enkripsi data pribadi.
- **Deliverables Utama**: Local Storage Layer, Repository Pattern, enkripsi database lokal, dan mekanisme migrasi skema data.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 51 - 75.

---

### 🔹 Phase 86 - 100: AI Runtime Integration `[ ]` (Planned)
- **Tujuan Utama**: Integrasi runtime AI tingkat lanjut ke dalam antarmuka dan alur kerja Flutter Native (menghubungkan AI Core Foundation Phase 31–40 dengan ekosistem aplikasi native).
- **Deliverables Utama**: Manajemen BYO API Key GUI, Provider Abstraction Layer (OpenAI, Anthropic, Gemini, Ollama/Local LLM), Real-time Streaming UI, Function/Tool Calling Engine, Plugin Calling Bridge, Dynamic Context Injection Engine, serta Cloud/Local Model Switcher.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 76 - 85.

---

### 🔹 Phase 101 - 115: Workspace Intelligence `[ ]` (Planned)
- **Tujuan Utama**: Kemampuan pintar workspace seperti prapemrosesan konteks, tagging otomatis, dan pengelompokan ide.
- **Deliverables Utama**: Auto-indexer, smart tagger, semantic search engine lokal, dan workspace summary provider.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 86 - 100.

---

### 🔹 Phase 116 - 125: Advanced Productivity `[ ]` (Planned)
- **Tujuan Utama**: Pengembangan alat produktivitas tingkat lanjut untuk optimasi alur kerja harian pengguna (melengkapi manajemen Task dan Calendar yang telah dimigrasikan di Phase 51–75).
- **Deliverables Utama**: Habit Tracker System, Routine Builder & Manager, Focus Mode Engine, Daily & Weekly Review Workflows, serta Pomodoro Timer & Interactivity Module.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 101 - 115.

---

### 🔹 Phase 126 - 135: File Intelligence `[ ]` (Planned)
- **Tujuan Utama**: Pengelolaan berkas pribadi, parsial pembacaan PDF/Markdown/TXT, dan ekstraksi informasi dokumen.
- **Deliverables Utama**: File Explorer internal, Document Parser engine, PDF reader & viewer, serta sistem lampiran berkas AI.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 116 - 125.

---

### 🔹 Phase 136 - 145: Automation `[ ]` (Planned)
- **Tujuan Utama**: Engine automasi lokal (Workflow automation, custom triggers, scheduled background tasks).
- **Deliverables Utama**: Workflow Builder UI, Local Trigger Engine, Rule Executor, dan notification integration.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 126 - 135.

---

### 🔹 Phase 146 - 155: Personal Knowledge `[ ]` (Planned)
- **Tujuan Utama**: Pengembangan Second Brain berbasis Knowledge Graph, bidirectional linking, dan pemetaan ide visual.
- **Deliverables Utama**: Graph View visualizer, Backlink Manager, Obsidian-style markdown link parser, dan Knowledge Analytics.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 136 - 145.

---

### 🔹 Phase 156 - 165: Quality & Optimization `[ ]` (Planned)
- **Tujuan Utama**: Peningkatan performa aplikasi, audit memori, pengujian komprehensif, dan polishing visual UX.
- **Deliverables Utama**: Automated test suite (Unit, Widget, Integration), profiling laporan memori/CPU, dan visual polish.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 146 - 155.

---

### 🔹 Phase 166 - 170: Personal Release `[ ]` (Planned)
- **Tujuan Utama**: Stabilisasi akhir untuk rilis penggunaan pribadi (Personal Production Build), installer lokal, dan backup system.
- **Deliverables Utama**: Desktop installer (Windows/macOS/Linux), strategi Automatic Local Backup/Restore, dan final release build.
- **Status saat ini**: ⏳ Planned
- **Dependency**: Phase 156 - 165.

---

## 🏛️ Architecture Status

| Komponen Arsitektur | Status Implementasi | Catatan Technical / Scope |
| :--- | :---: | :--- |
| **Web MVP PoC** | ✅ Completed | Prototype Web MVP terbukti fungsional (Phase 21). |
| **Flutter Foundation** | ⏳ Planned | Clean Architecture (`lib/core`, `lib/features`, `lib/shared`, `lib/presentation`), Core Domain, Data Layer abstractions, Riverpod setup, GoRouter (`app.dart`). |
| **Shared UI & Design System** | ⏳ Planned | M3 Design Tokens (`colors`, `typography`, `spacing`, `border_radius`) + 25+ shared components (`Buttons`, `Inputs`, `Cards`, `Layout`, `Indicators`, `States`). |
| **App Shell & Navigation** | ⏳ Planned | Responsive Desktop/Mobile App Shell dengan `VyseraTopAppBar`, `VyseraBottomNavBar`, `NavigationRail`, & Router setup. |
| **Hermes Runtime** | ⏳ Planned | Core execution engine & orchestration runtime untuk eksekusi tugas internal. |
| **Multi-Agent Runtime** | ⏳ Planned | Agent Coordinator Engine & IPC message bus terisolasi antar subagent (Phase 39). |
| **Plugin Runtime** | ⏳ Planned | Internal Plugin Loader Engine, Plugin Lifecycle Manager, & Sandboxing Interface (Phase 40). |
| **Workspace Engine** | 🚧 In Progress | Scaffolding awal workspace, space management, & initial feature foundation (Phase 22 Active). |
| **Personal Storage & DB** | ⏳ Planned | SQLite/Isar local encryption layer & repository pattern (Phase 76-85). |
| **AI Runtime Integration** | ⏳ Planned | BYO API Key, Provider Abstraction, Streaming, Tool/Plugin Calling, & Context Injector (Phase 86-100). |
| **Knowledge Engine** | ⏳ Planned | Local Knowledge Graph, Bidirectional Linking, & Backlink Parser (Phase 146-155). |
| **Automation Engine** | ⏳ Planned | Local Workflow Builder, Rule Trigger Engine, & Background Scheduler (Phase 136-145). |

---

## ✅ Definition of Done (DoD)

Sebuah phase dinyatakan **Selesai (Completed)** dan berhak dikunci (`🔒 Locked`) apabila telah memenuhi seluruh kriteria berikut:

1. 💻 **Implementasi Selesai**: Seluruh fitur, fungsi, antarmuka, dan struktur kode terkait phase tersebut telah dibangun sepenuhnya sesuai deliverables.
2. 🛡️ **Flutter Analyze Bersih**: Kode Dart/Flutter wajib passing static analysis `flutter analyze` dengan 0 error dan 0 warning kritis.
3. 📄 **Implementation Report Tersedia**: Dokumen laporan implementasi resmi (`.md`) telah dibuat dan disimpan di repositori sebagai rekam jejak teknis.
4. 🔍 **Review & Audit Selesai**: Hasil pekerjaan telah diaudit dan diverifikasi tanpa adanya kelemahan arsitektur atau regresi.
5. 🔄 **Roadmap Diperbarui**: Dokumen `MASTER_ROADMAP.md` telah disinkronkan (status phase, persentase progress, progress bar, dan changelog).
6. 🔒 **Phase Dikunci**: Status phase dalam roadmap diubah menjadi `[x] Completed` dan diberi label `🔒 Locked`.

---

## 📜 Roadmap Maintenance Rules

1. 🔄 **Mandatory Update**: Setiap kali sebuah phase memenuhi **Definition of Done (DoD)**, `MASTER_ROADMAP.md` **wajib langsung diperbarui**.
2. 📝 **Changelog Entry**: Setiap pembaruan roadmap wajib mencatat riwayat perubahan pada bagian **Roadmap Changelog**.
3. 📊 **Progress Metric Sync**: Perbarui persentase *Overall Progress*, visual *Progress Bar*, *Current Phase*, *Completed Phase*, dan *Next Phase* secara presisi.
4. 🔒 **Phase Locking**: Phase yang sudah selesai wajib ditandai `[x] Completed` dan diberi label `🔒 Locked`. Scope phase locked **dilarang diubah** tanpa persetujuan eksplisit.
5. 🎯 **Strict Reference**: Seluruh perencanaan strategis **wajib mengacu** pada `MASTER_ROADMAP.md`. Seluruh tata kelola eksekusi teknis mengacu pada `EXECUTION_PLAN.md`.
6. 🔢 **Strict Phase Integrity**: **Dilarang keras mengubah penomoran phase (Phase 1–170)** maupun menghapus kelompok phase yang sudah ada.

---

## 📜 Roadmap Changelog

- **v1.3** *(2026-08-05)*:  
  - Sinkronisasi resmi dengan `EXECUTION_PLAN.md v1.1` pasca CTO Review.
  - Menambahkan bagian **Project Governance & Document Relationship** di awal dokumen.
  - Menambahkan ringkasan **AI Team Structure** dan aturan **Work Package Driven (Phase 22+)**.
  - Menambahkan bagian **Current Project Status Snapshot**.
  - Memperbarui progres aktual proyek: Completed Phase 1–21 (`🔒 Locked`), Current Phase: 22, Overall Progress **12.35%** (21/170 Phase Selesai).
- **v1.2** *(2026-08-05)*:  
  - Resinkronisasi komprehensif dengan PRD & Arsitektur Runtime Aktual.
  - Memperbarui deskripsi Phase 41–50 (Flutter Foundation).
  - Memperjelas scope Phase 51–75 (Flutter Feature Migration).
  - Memperbarui Architecture Status & Future Ideas.
- **v1.1** *(2026-08-05)*:  
  - Sinkronisasi progres awal dan penambahan bagian DoD & Development Workflow.
- **v1.0** *(2026-08-05)*:  
  - Inisialisasi awal `MASTER_ROADMAP.md` sebagai Single Source of Truth proyek Vysera (Phase 1–170).

---

## 🚀 Future Ideas (Not Part of MVP Roadmap)

> **Catatan**: Fitur-fitur di bawah ini adalah ide pengembangan masa depan di luar cakupan Master Roadmap Phase 1-170 saat ini. Fitur ini tidak boleh dikerjakan sebelum Phase 170 selesai penuh.

- 🎙️ **Personal Voice Assistant**: Interaksi suara langsung dengan AI Workspace (STT & TTS lokal).
- 👁️ **Vision & Advanced OCR**: Analisis gambar langsung dari clipboard dan ekstraksi dokumen fisik via OCR tingkat tinggi.
- ☁️ **Cloud Sync Pribadi**: Opsional sinkronisasi terenkripsi via penyimpanan cloud pribadi (Self-hosted S3, WebDAV, atau Google Drive pribadi).
- 📱 **Multi-Device Sync**: Sinkronisasi P2P / lokal antar perangkat pribadi (Desktop ↔ Smartphone) tanpa server terpusat.
- ⌚ **Wearable Integration**: Quick capture audio/catatan ringkas melalui smart watch atau perangkat wearable pribadi.
- 🏠 **Smart Home Integration**: Hubungkan modul automasi pribadi dengan perangkat rumah pintar (Home Assistant API).
