# MASTER IMPLEMENTATION PLAN (PHASE 23 – PHASE 170)

> **Document Version**: v1.0  
> **Target Scope**: Detailed Implementation & Work Package Breakdown for Phase 23 through Phase 170  
> **Source of Truth**: `PRD.md`, `MASTER_ROADMAP.md v1.3`, `EXECUTION_PLAN.md v1.1`, `MASTER_EXECUTION_PLAN_PHASE1_170.md`  
> **Product Nature**: Personal AI Workspace & Second Brain (Solo User, Offline-First, Local Ownership, BYO Key, Non-SaaS, Non-Multi-User)  
> **Target Persona**: Solo User (Personal Desktop & Mobile Productivity)

---

## 🏛️ 1. Execution Architecture & Governance Standard

Dokumen ini merupakan **Panduan Eksekusi Sprint Resmi** yang membreakdown secara mendetail seluruh langkah implementasi teknis mulai dari **Phase 23 hingga Phase 170**. Seluruh alokasi tugas mengacu pada aturan **Primary Ownership** dan **Work Package (WP)** yang telah disahkan pada `EXECUTION_PLAN.md v1.1`.

### Matriks Alokasi Agen & Batas Ownership:
- **GPT (Technical Lead & Architect)**: Contract Interface Design, Sprint Planning, Code Review, Approval, Roadmap Management *(Non-coding)*.
- **Hermes CLI #1 (Flutter Feature Team - Claude Sonnet 4.6)**: Primary Owner `lib/features/`, `lib/presentation/`, UI Components, Riverpod Feature State.
- **Hermes CLI #2 (AI/Core Runtime Team - DeepSeek V4 Flash)**: Primary Owner `lib/core/`, Local Storage, AI Services, IPC Bus, Plugin Engine.
- **Antigravity (QA & Architecture Auditor - Gemini Flash)**: Primary Owner `Documentation/`, `docs/`, Audit Primary Ownership, QA Verification Checklist.
- **Codex CLI (Quality Engineer - GPT-5.5)**: On-demand Heavy Refactoring, IPC Memory/Deadlock Audit, Algorithmic Optimization.

---

## 📦 2. Comprehensive Phase Breakdown (Phase 23 – Phase 170)

---

### 🔹 KELOMPOK PHASE 23–30: Web Foundation & State Enhancement

#### Phase 23: Space & Workspace State Management
- **Deskripsi & Tujuan**: Konsolidasi state navigasi ruang kerja (Space Management) dan penyiapan konteks aktif untuk seluruh workspace.
- **Work Package Breakdown**:
  - `WP23-A: Space Context UI Widgets`
    - **Deliverables**: Space Switcher Dropdown, Active Space Indicator, Space Card.
    - **Primary Owner**: Hermes CLI #1 (`lib/features/spaces/widgets/`)
    - **Kompleksitas**: `Medium`
    - **Dependency**: Phase 22 Completed (`🔒`)
    - **Acceptance Criteria**: UI merespons perubahan space secara instan tanpa lag visual.
  - `WP23-B: Space Repository & Core State`
    - **Deliverables**: SpaceRepository Interface implementation, ActiveSpaceNotifier (Riverpod), Local Storage persistence adapter.
    - **Primary Owner**: Hermes CLI #2 (`lib/core/domain/`, `lib/core/state/`)
    - **Kompleksitas**: `Medium`
    - **Dependency**: Contract interface `lib/core/contracts/`
    - **Acceptance Criteria**: State space aktif tersimpan dan dipulihkan secara otomatis saat aplikasi dibuka kembali.
  - `WP23-C: Space Audit & QA Documentation`
    - **Deliverables**: Unit test space repository, `flutter analyze` clean, `SPACES_ARCHITECTURE.md`.
    - **Primary Owner**: Antigravity (`Documentation/Development/`, `test/`)
    - **Kompleksitas**: `Simple`
    - **Dependency**: WP23-A & WP23-B
    - **Acceptance Criteria**: 0 Error, 0 Warning pada `flutter analyze`.
- **Exit Criteria**: Seluruh WP23 berstatus DONE, Space switching berjalan tanpa bug.
- **Risiko & Mitigasi**: Perubahan space merusak state global -> Mitigasi via Riverpod Provider Scoping terisolasi.

#### Phase 24–25: Notes & Tasks Core Integration
- **Deskripsi & Tujuan**: Integrasi penuh modul Catatan (Notes) dan Tugas (Tasks) ke dalam storage engine lokal.
- **Work Package Breakdown**:
  - `WP24-A: Notes Editor & Task Item UI`
    - **Deliverables**: Markdown Note Editor View, Task Checklist Item, Category Badge.
    - **Primary Owner**: Hermes CLI #1 (`lib/features/notes/`, `lib/features/tasks/`)
    - **Kompleksitas**: `Medium`
    - **Dependency**: Phase 23
  - `WP24-B: Notes & Tasks Local Database`
    - **Deliverables**: NoteRepository, TaskRepository, Local Filter Query Engine.
    - **Primary Owner**: Hermes CLI #2 (`lib/core/database/`, `lib/core/services/`)
    - **Kompleksitas**: `Medium`
    - **Dependency**: Phase 23
  - `WP24-C: Notes & Tasks QA & Report`
    - **Deliverables**: Test suite notes & tasks, `PHASE24_REPORT.md`.
    - **Primary Owner**: Antigravity (`docs/`, `test/`)
    - **Kompleksitas**: `Simple`
    - **Dependency**: WP24-A & WP24-B
- **Exit Criteria**: Pengguna dapat membuat, mengedit, dan menghapus Catatan & Tugas secara offline.

#### Phase 26–28: Calendar, Files & Storage Foundation
- **Deskripsi & Tujuan**: Penyiapan antarmuka Kalender harian/mingguan dan File Explorer internal.
- **Work Package Breakdown**:
  - `WP26-A: Calendar Timeline View & File Explorer Scaffold`
    - **Primary Owner**: Hermes CLI #1 (`lib/features/calendar/`, `lib/features/files/`)
    - **Kompleksitas**: `Medium` | **Dependency**: Phase 24-25
  - `WP26-B: Storage Provider & File Metadata Indexer`
    - **Primary Owner**: Hermes CLI #2 (`lib/core/services/`)
    - **Kompleksitas**: `Medium` | **Dependency**: Phase 24-25
  - `WP26-C: QA Audit & Storage Test`
    - **Primary Owner**: Antigravity (`test/`, `docs/`)
    - **Kompleksitas**: `Simple` | **Dependency**: WP26-A & WP26-B
- **Exit Criteria**: Kalender dan berkas lokal dapat dibaca dan ditampilkan dengan stabil.

#### Phase 29–30: Global Search Indexer & Web Parity Lock
- **Deskripsi & Tujuan**: Mesin pencarian global lintas modul (Notes, Tasks, Files, Spaces) dan penguncian Phase Web Foundation (`🔒 Locked`).
- **Work Package Breakdown**:
  - `WP29-A: Global Search UI Dialog & Filter Chips` -> Hermes #1 (`lib/features/search/`) `[Simple]`
  - `WP29-B: Global Search Indexer & Matcher Engine` -> Hermes #2 (`lib/core/services/search/`) `[Medium]`
  - `WP30-C: Web Parity Audit & Phase Lock` -> Antigravity & GPT `[Simple]`
- **Exit Criteria**: Phase 21–30 selesai 100%, roadmap diperbarui menjadi `[x] Completed 🔒`.

---

### 🔹 KELOMPOK PHASE 31–38: AI Core Foundation

#### Phase 31–34: BYO LLM Provider Adapters & Context Engine
- **Deskripsi & Tujuan**: Abstraksi provider LLM (OpenAI, Anthropic, Gemini, Ollama Local) menggunakan API Key pribadi (BYO Key) tanpa ketergantungan server cloud Vysera.
- **Work Package Breakdown**:
  - `WP31-A: LLM Provider Adapters (OpenAI, Anthropic, Gemini, Ollama)`
    - **Primary Owner**: Hermes CLI #2 (`lib/core/services/ai/`)
    - **Kompleksitas**: `Heavy`
    - **Dependency**: Phase 30 `🔒`
    - **Acceptance Criteria**: Masing-masing adapter mengimplementasikan interface `AIProviderAdapter` secara konsisten.
  - `WP31-B: AI Assistant GUI & Prompt Template Picker`
    - **Primary Owner**: Hermes CLI #1 (`lib/features/ai/`)
    - **Kompleksitas**: `Medium`
    - **Dependency**: WP31-A
  - `WP31-C: Security Audit BYO Key & AI Docs`
    - **Primary Owner**: Antigravity (`Documentation/Development/AI_ARCHITECTURE.md`)
    - **Kompleksitas**: `Simple`
    - **Acceptance Criteria**: API Key tersimpan aman di secure storage dan tidak pernah dicetak dalam log.

#### Phase 35–38: Streaming UI & Prompt Templates Engine
- **Deskripsi & Tujuan**: Implementasi UI streaming balasan AI secara real-time, format prompt otomatis, dan error handling AI.
- **Work Package Breakdown**:
  - `WP35-A: Real-time Streaming UI Bubble & Token Counter` -> Hermes #1 (`lib/features/ai/widgets/`) `[Medium]`
  - `WP35-B: Prompt Templates Engine & Context Injector` -> Hermes #2 (`lib/core/services/ai/`) `[Medium]`
  - `WP38-C: AI Core QA Suite & Phase Lock` -> Antigravity & GPT `[Simple]`
- **Exit Criteria**: AI Engine dapat merespons balasan secara streaming dengan latency rendah dan tanpa memory leak.

---

### 🔹 KELOMPOK PHASE 39: Multi-Agent Runtime

#### Phase 39: Agent Coordinator Engine & IPC Message Bus
- **Deskripsi & Tujuan**: Sistem eksekusi Multi-Agent terisolasi untuk mengoordinasikan subagent internal secara aman.
- **Work Package Breakdown**:
  - `WP39-A: Agent Coordinator Engine & Event Bus`
    - **Primary Owner**: Hermes CLI #2 (`lib/core/agents/`)
    - **Kompleksitas**: `Heavy` | **Dependency**: Phase 38 `🔒`
  - `WP39-B: IPC Stream Memory & Concurrency Optimization`
    - **Primary Owner**: Codex CLI (`lib/core/agents/ipc/`)
    - **Kompleksitas**: `Heavy` | **Dependency**: WP39-A
    - **Acceptance Criteria**: Tidak ada race condition atau deadlock saat 3+ subagent mengirimkan event secara simultan.
  - `WP39-C: Multi-Agent QA Verification Checklist`
    - **Primary Owner**: Antigravity (`Documentation/Development/MULTI_AGENT_QA.md`)
    - **Kompleksitas**: `Simple`
- **Exit Criteria**: Subagent dapat berkomunikasi via IPC bus terisolasi, Phase 39 `🔒 Locked`.

---

### 🔹 KELOMPOK PHASE 40: Plugin Runtime

#### Phase 40: Sandboxed Plugin Loader Engine & Lifecycle Manager
- **Deskripsi & Tujuan**: Arsitektur plugin internal terisolasi (100% lokal) untuk mengekstensi kemampuan workspace.
- **Work Package Breakdown**:
  - `WP40-A: Sandboxed Plugin Loader & Lifecycle Manager` -> Hermes #2 (`lib/core/plugins/`) `[Heavy]`
  - `WP40-B: Plugin Management UI Tile & Status Toggle` -> Hermes #1 (`lib/features/settings/`) `[Simple]`
  - `WP40-C: Plugin Runtime Security Audit` -> Antigravity (`Documentation/Development/PLUGIN_RUNTIME.md`) `[Simple]`
- **Exit Criteria**: Plugin internal dapat di-load dan di-unload tanpa merusak runtime utama, Phase 40 `🔒 Locked`.

---

### 🔹 KELOMPOK PHASE 41–50: Flutter Foundation

#### Phase 41–45: Native App Shell & Responsive Navigation
- **Deskripsi & Tujuan**: Fondasi aplikasi native Flutter lintas platform (Desktop & Mobile), App Shell responsif, Navigation Rail, Top App Bar, dan M3 Theme System Tokens.
- **Work Package Breakdown**:
  - `WP41-A: Responsive App Shell & M3 Design Tokens`
    - **Primary Owner**: Hermes CLI #1 (`lib/presentation/`, `lib/shared/theme/`)
    - **Kompleksitas**: `Medium` | **Dependency**: Phase 40 `🔒`
  - `WP41-B: Core Domain Contracts & App Router Configuration`
    - **Primary Owner**: Hermes CLI #2 & GPT (`lib/core/contracts/`, `lib/app.dart`)
    - **Kompleksitas**: `Medium`
- **Exit Criteria**: App Shell dapat dirender responsif pada Windows, macOS, Linux, Android, dan iOS.

#### Phase 46–50: Shared Atomic UI Components & Core State Setup
- **Deskripsi & Tujuan**: Pembangunan 25+ komponen UI atomik terstandar (`VyseraButton`, `VyseraCard`, `VyseraInput`, `VyseraModal`) dan setup Riverpod global.
- **Work Package Breakdown**:
  - `WP46-A: 25+ Shared Atomic UI Components Catalog` -> Hermes #1 (`lib/shared/widgets/`) `[Heavy]`
  - `WP46-B: Global State Providers & Setup Wizard Flow` -> Hermes #2 & Hermes #1 `[Medium]`
  - `WP50-C: Flutter Foundation QA Audit & Phase Lock` -> Antigravity & GPT `[Simple]`
- **Exit Criteria**: Seluruh komponen UI terstandarisasi M3, Phase 41–50 `🔒 Locked`.

---

### 🔹 KELOMPOK PHASE 51–75: Flutter Feature Migration

#### Phase 51–60: Today Dashboard, Spaces, Notes & Tasks Migration
- **Deskripsi & Tujuan**: Migrasi penuh lapisan fitur Today Dashboard, Spaces Workspace, Notes Editor, dan Task Management dari Web MVP ke Flutter Native.
- **Work Package Breakdown**:
  - `WP51-A: Today Dashboard Screen & Widget Grid` -> Hermes #1 (`lib/features/today/`) `[Medium]`
  - `WP53-A: Spaces Workspace Screen & Context Cards` -> Hermes #1 (`lib/features/spaces/`) `[Medium]`
  - `WP56-A: Markdown Note Editor & File Attachments` -> Hermes #1 & Hermes #2 `[Heavy]`
  - `WP58-A: Task Board View & Interactive Checklists` -> Hermes #1 & Hermes #2 `[Medium]`
  - `WP60-C: Feature Migration QA Check 1` -> Antigravity (`test/features/`) `[Simple]`

#### Phase 61–75: Calendar, Files, AI Assistant UI & Parity Lock
- **Deskripsi & Tujuan**: Migrasi fitur Kalender, Internal File Explorer, AI Assistant Dashboard, Profile, Settings, dan Global Search.
- **Work Package Breakdown**:
  - `WP61-A: Calendar Agenda, Day, Week, Month Views` -> Hermes #1 (`lib/features/calendar/`) `[Heavy]`
  - `WP66-A: Internal File Explorer & PDF Previewer` -> Hermes #1 & Hermes #2 `[Heavy]`
  - `WP71-A: AI Assistant Dashboard & Context Panel` -> Hermes #1 (`lib/features/ai/`) `[Medium]`
  - `WP75-C: Full Parity Audit & Phase Lock 51–75` -> Antigravity & GPT `[Simple]`
- **Exit Criteria**: Paritas fitur Web MVP ke Flutter Native 100% lengkap, Phase 51–75 `🔒 Locked`.

---

### 🔹 KELOMPOK PHASE 76–85: Personal Database

#### Phase 76–85: Encrypted Local Storage & Schema Migration Engine
- **Deskripsi & Tujuan**: Implementasi basis data lokal (SQLite/Isar/Hive), skema relasional, enkripsi AES-256 lokal, dan migrasi skema tanpa kehilangan data.
- **Work Package Breakdown**:
  - `WP76-A: Local Database Schema & Repository Pattern`
    - **Primary Owner**: Hermes CLI #2 (`lib/core/database/`)
    - **Kompleksitas**: `Heavy` | **Dependency**: Phase 75 `🔒`
  - `WP81-A: AES-256 Local Encryption & Key Storage`
    - **Primary Owner**: Hermes CLI #2 & Codex CLI (`lib/core/database/security/`)
    - **Kompleksitas**: `Heavy`
  - `WP85-C: Database Migration & Backward Compatibility Audit`
    - **Primary Owner**: Antigravity (`Documentation/Development/DATABASE_MIGRATION.md`)
    - **Kompleksitas**: `Simple`
- **Exit Criteria**: Data tersimpan terenkripsi secara lokal, migrasi skema berjalan seamless, Phase 76–85 `🔒 Locked`.

---

### 🔹 KELOMPOK PHASE 86–100: AI Runtime Integration

#### Phase 86–100: Real-time Streaming, BYO Key GUI & Tool Calling Engine
- **Deskripsi & Tujuan**: Integrasi runtime AI tingkat lanjut ke dalam alur kerja aplikasi native (BYO Key GUI, Model Switcher, Tool Calling Engine, Plugin Bridge).
- **Work Package Breakdown**:
  - `WP86-A: BYO Key Management GUI & Model Switcher` -> Hermes #1 (`lib/features/settings/`) `[Simple]`
  - `WP89-A: Function/Tool Calling Engine & Context Injector` -> Hermes #2 (`lib/core/services/ai/`) `[Heavy]`
  - `WP95-B: Tool Calling Concurrency & Stream Audit` -> Codex CLI `[Heavy]`
  - `WP100-C: AI Runtime Integration QA Audit & Phase Lock` -> Antigravity & GPT `[Simple]`
- **Exit Criteria**: Tool calling dan context injection berfungsi presisi, Phase 86–100 `🔒 Locked`.

---

### 🔹 KELOMPOK PHASE 101–115: Workspace Intelligence

#### Phase 101–115: Auto-Indexer, Smart Tagger & Local Vector Search Engine
- **Deskripsi & Tujuan**: Kemampuan pintar lokal workspace seperti pemrosesan konteks, auto-tagging, dan mesin pencarian semantik lokal.
- **Work Package Breakdown**:
  - `WP101-A: Smart Auto-Indexer & Tagging Engine` -> Hermes CLI #2 (`lib/core/services/intelligence/`) `[Heavy]`
  - `WP105-A: Local Semantic Search Vector Engine` -> Hermes #2 & Codex CLI `[Heavy]`
  - `WP115-C: Workspace Intelligence QA Verification` -> Antigravity `[Simple]`
- **Exit Criteria**: Pencarian semantik lokal memberikan hasil relevan tanpa mengirim data keluar dari perangkat pengguna.

---

### 🔹 KELOMPOK PHASE 116–125: Advanced Productivity

#### Phase 116–125: Habit Tracker, Routine Manager, Focus Mode & Pomodoro
- **Deskripsi & Tujuan**: Alat produktivitas lanjutan untuk penggunan pribadi (Habit Tracker, Routine Builder, Focus Mode, Review Harian/Mingguan, Pomodoro Timer).
- **Work Package Breakdown**:
  - `WP116-A: Habit Tracker & Routine Builder UI` -> Hermes #1 (`lib/features/productivity/`) `[Medium]`
  - `WP120-A: Focus Mode Engine & Interactivity Blocker` -> Hermes #2 (`lib/core/services/`) `[Medium]`
  - `WP123-A: Daily/Weekly Review Workflows & Pomodoro` -> Hermes #1 & Hermes #2 `[Medium]`
  - `WP125-C: Advanced Productivity Audit & Phase Lock` -> Antigravity & GPT `[Simple]`
- **Exit Criteria**: Modul produktivitas harian beroperasi penuh secara offline.

---

### 🔹 KELOMPOK PHASE 126–135: File Intelligence

#### Phase 126–135: Document Parser Engine, PDF Viewer & AI Attachment
- **Deskripsi & Tujuan**: Parsial dokumen lokal (PDF, Markdown, TXT), pembaca PDF internal, dan ekstraksi informasi dokumen oleh AI.
- **Work Package Breakdown**:
  - `WP126-A: Document Parser Engine (PDF/MD/TXT)` -> Hermes CLI #2 `[Heavy]`
  - `WP130-A: PDF Reader & Viewer Widget Integration` -> Hermes CLI #1 `[Medium]`
  - `WP135-C: File Intelligence Audit & Phase Lock` -> Antigravity & GPT `[Simple]`
- **Exit Criteria**: Dokumen lokal dapat diparsing dan dijadikan konteks oleh AI secara instan.

---

### 🔹 KELOMPOK PHASE 136–145: Automation

#### Phase 136–145: Local Workflow Builder UI, Trigger Engine & Scheduler
- **Deskripsi & Tujuan**: Engine automasi lokal (Workflow automation, custom triggers, scheduled background tasks).
- **Work Package Breakdown**:
  - `WP136-A: Local Workflow Builder Visual UI` -> Hermes CLI #1 `[Heavy]`
  - `WP140-A: Rule Trigger Engine & Local Scheduler` -> Hermes CLI #2 `[Heavy]`
  - `WP145-C: Automation QA Audit & Phase Lock` -> Antigravity & GPT `[Simple]`
- **Exit Criteria**: Automasi lokal mengeksekusi aksi sesuai trigger yang ditentukan pengguna.

---

### 🔹 KELOMPOK PHASE 146–155: Personal Knowledge

#### Phase 146–155: Knowledge Graph Visualizer, Backlinks & Obsidian Parser
- **Deskripsi & Tujuan**: Second Brain berbasis Knowledge Graph visual, bidirectional linking, dan pemetaan ide.
- **Work Package Breakdown**:
  - `WP146-A: Knowledge Graph View Interactive Nodes` -> Hermes CLI #1 `[Heavy]`
  - `WP150-A: Backlink Manager & Obsidian Markdown Link Parser` -> Hermes CLI #2 `[Heavy]`
  - `WP155-C: Personal Knowledge QA Audit & Phase Lock` -> Antigravity & GPT `[Simple]`
- **Exit Criteria**: Graph view menampilkan keterhubungan ide secara visual dan responsif.

---

### 🔹 KELOMPOK PHASE 156–165: Quality & Optimization

#### Phase 156–165: 100% Automated Test Suite, Profiling CPU/Memory & UX Polish
- **Deskripsi & Tujuan**: Pengujian menyeluruh (Unit, Widget, Integration test), audit memori/CPU, dan penyempurnaan tampilan antarmuka.
- **Work Package Breakdown**:
  - `WP156-A: 100% Test Suite Coverage Execution` -> Antigravity & Hermes Team `[Heavy]`
  - `WP161-A: Memory Leak Hunting & CPU Profiling` -> Codex CLI & Hermes #2 `[Heavy]`
  - `WP165-C: Final UX Polish & Quality Gate Certification` -> Antigravity & GPT `[Medium]`
- **Exit Criteria**: Test suite 100% pass, 0 memory leak, aplikasi berjalan pada 60+ FPS di desktop.

---

### 🔹 KELOMPOK PHASE 166–170: Personal Release

#### Phase 166–170: Desktop Installers, Auto Local Backup & Final Release Build
- **Deskripsi & Tujuan**: Stabilisasi rilis produksi pribadi (Personal Production Build), installer desktop lokal, dan backup otomatis.
- **Work Package Breakdown**:
  - `WP166-A: Desktop Installers (Windows/macOS/Linux)` -> Hermes #2 & Antigravity `[Medium]`
  - `WP168-A: Auto Local Backup & Restore Engine` -> Hermes #2 `[Medium]`
  - `WP170-C: Personal Production Build & Project Lock (🔒)` -> All Agents & GPT Lead `[Simple]`
- **Exit Criteria**: Installer desktop lokal berfungsi penuh, seluruh 170 Phase berstatus `[x] Completed 🔒`.

---

## 📊 3. Matriks Kompleksitas & Estimasi Distribusi WP

| Kelompok Phase | Rentang Phase | Total WP | Distribusi Kompleksitas | Primary Lead Agent |
| :--- | :---: | :---: | :--- | :--- |
| **Web Foundation** | Phase 23–30 | 12 WP | 4 Simple, 8 Medium | Hermes #1 & Hermes #2 |
| **AI Core Foundation** | Phase 31–38 | 10 WP | 2 Simple, 4 Medium, 4 Heavy | Hermes #2 (AI Core) |
| **Multi-Agent Runtime**| Phase 39 | 3 WP | 1 Simple, 2 Heavy | Hermes #2 & Codex CLI |
| **Plugin Runtime** | Phase 40 | 3 WP | 1 Simple, 1 Medium, 1 Heavy | Hermes #2 |
| **Flutter Foundation** | Phase 41–50 | 15 WP | 3 Simple, 8 Medium, 4 Heavy | Hermes #1 & Hermes #2 |
| **Feature Migration** | Phase 51–75 | 30 WP | 6 Simple, 14 Medium, 10 Heavy | Hermes #1 & Hermes #2 |
| **Personal Database** | Phase 76–85 | 12 WP | 2 Simple, 4 Medium, 6 Heavy | Hermes #2 & Codex CLI |
| **AI Runtime Integration**| Phase 86–100| 18 WP | 4 Simple, 6 Medium, 8 Heavy | Hermes #2 & Codex CLI |
| **Workspace Intelligence**| Phase 101–115| 15 WP | 3 Simple, 4 Medium, 8 Heavy | Hermes #2 & Codex CLI |
| **Advanced Productivity**| Phase 116–125| 12 WP | 3 Simple, 7 Medium, 2 Heavy | Hermes #1 & Hermes #2 |
| **File Intelligence** | Phase 126–135| 10 WP | 2 Simple, 4 Medium, 4 Heavy | Hermes #2 |
| **Automation** | Phase 136–145| 10 WP | 2 Simple, 4 Medium, 4 Heavy | Hermes #1 & Hermes #2 |
| **Personal Knowledge** | Phase 146–155| 10 WP | 2 Simple, 4 Medium, 4 Heavy | Hermes #1 & Hermes #2 |
| **Quality & Optimization**| Phase 156–165| 10 WP | 2 Simple, 4 Medium, 4 Heavy | Antigravity & Codex |
| **Personal Release** | Phase 166–170| 6 WP | 3 Simple, 3 Medium | Antigravity & GPT |

---

## 💡 4. Recommendations for Technical Lead Review

> [!NOTE]
> Rekomendasi di bawah ini disusun oleh Antigravity sebagai catatan pengamatan arsitektur tanpa memodifikasi dokumen acuan `MASTER_ROADMAP.md` maupun `EXECUTION_PLAN.md`.

1. **Rekomendasi 1 (Pengelompokan WP Paralel)**:
   - Disarankan agar eksekusi `Hermes #1` (Presentation Layer) dan `Hermes #2` (Core/AI Layer) pada Phase 51–75 selalu diawali oleh komitmen *Contract Interface* di `lib/core/contracts/` oleh GPT Technical Lead. Hal ini akan mencegah terjadinya *blocking dependency*.
2. **Rekomendasi 2 (Integrasi Codex CLI)**:
   - Codex CLI disarankan dipanggil secara fokus pada Phase 39 (IPC Concurrency), Phase 81 (Database Encryption), Phase 105 (Local Vector Search), dan Phase 161 (Memory Profiling) untuk menghindari penggunaan berlebih pada task rutin.
3. **Rekomendasi 3 (Struktur Folder Test)**:
   - Struktur folder `test/` disarankan mengikuti secara persis struktur `lib/` (`test/features/`, `test/core/`, `test/services/`) agar *code coverage verification* berjalan otomatis tanpa miskonfigurasi.

---

## 🔖 5. Document Sign-off & Status

- **Status Dokumen**: `APPROVED & ACTIVE (Sprint Guidance)`
- **Penanggung Jawab**: GPT Technical Lead & Antigravity Documentation Auditor
- **Target Eksekusi**: Langsung dapat dijadikan panduan sprint harian hingga rilis final Phase 170.
