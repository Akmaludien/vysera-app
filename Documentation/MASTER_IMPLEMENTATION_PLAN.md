# MASTER IMPLEMENTATION PLAN VYSERA (Phase 23 – Phase 170)

> **Document Version**: v1.0  
> **Status Dokumen**: `APPROVED & ACTIVE — Sprint Guidance`  
> **Source of Truth**: `PRD`, `MASTER_ROADMAP.md v1.4`, `EXECUTION_PLAN.md v2.1`  
> **Karakter Produk**: Personal AI Workspace & Second Brain (Solo User, Offline-First, Local Ownership, BYO Key, Non-SaaS, Non-Multi-User)  
> **Dikelola oleh**: Technical Lead (perubahan scope) & Independent Feature Engineer (pembaruan WP detail)

---

## 🏛️ 1. Hirarki Dokumen Resmi Proyek Vysera

Dokumen ini adalah **dokumen ke-4 dan terakhir** dalam hierarki acuan proyek Vysera:

```
+-----------------------------------------------------------------------+
|                    PRD (Product Requirement Document)                  |
|          Mengatur: Spesifikasi fitur, UX flow, & user value           |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|              MASTER_ROADMAP.md v1.4 (Single Source of Truth)          |
|          Mengatur: Strategic goals, phase milestones, progress lock   |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|              EXECUTION_PLAN.md v2.1 (Single Source of Truth SOP)     |
|          Mengatur: Workflow, role ownership, WP, merge, quality gate  |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|    MASTER_IMPLEMENTATION_PLAN.md (Panduan Sprint Phase 23 – 170)     |
|    Mengatur: WP breakdown, dependency, deliverables, acceptance       |
|    criteria, exit criteria, risiko, & rekomendasi eksekusi paralel   |
+-----------------------------------------------------------------------+
```

> [!IMPORTANT]
> Dokumen ini **tidak mengulang** isi dari tiga dokumen di atasnya. Seluruh definisi role, SOP workflow, file ownership, dan quality gate mengacu ke `EXECUTION_PLAN.md v2.1`. Dokumen ini **hanya** membreakdown *apa* yang dieksekusi per-phase beserta parameter sprint.

---

## 🤖 2. Referensi Role Permanen

Seluruh penugasan dalam dokumen ini menggunakan **role generik permanen** sesuai `EXECUTION_PLAN.md v2.1`. Pemetaan role ke agen/model konkret diputuskan oleh Technical Lead setiap sprint — **tidak dikunci di sini**.

| Role | Ownership Utama | Coding |
| :--- | :--- | :---: |
| **Technical Lead** | Kontrak interface, `MASTER_ROADMAP.md`, keputusan arsitektur lintas-modul | ❌ |
| **Flutter Feature Engineer** | `lib/features/`, `lib/presentation/`, `test/features/` | ✅ |
| **Core Platform Engineer** | `lib/core/`, `test/core/` | ✅ |
| **Shared Component Engineer** | `lib/shared/`, `test/shared/` | ✅ |
| **Independent Feature Engineer** | `docs/`, `Documentation/`, `test/support/`, komponen mandiri | ✅ |

---

## 🌊 3. Strategic Wave Overview (Phase 1 – 170)

Seluruh 170 Phase dikelompokkan ke dalam **6 Gelombang Eksekusi Strategis**. Wave 1 (Phase 1–22) telah diselesaikan dan dikunci. Dokumen ini mengatur eksekusi dari **Wave 1 sisa (Phase 23–30) hingga Wave 6 (Phase 166–170)**.

```
+------------------------------------------------------------------------------------+
|                       GELOMBANG EKSEKUSI VYSERA (Phase 1–170)                      |
+------------------------------------------------------------------------------------+
| Wave 1: Foundation & Web Prototype       (Phase 1–30)    [✅ Phase 1–22 Locked]   |
| Wave 2: Core AI, Multi-Agent & Plugin    (Phase 31–50)   [⏳ Planned]             |
| Wave 3: Flutter Full Feature Migration   (Phase 51–75)   [⏳ Planned]             |
| Wave 4: Personal DB & AI Runtime         (Phase 76–100)  [⏳ Planned]             |
| Wave 5: Workspace Intelligence & Auto    (Phase 101–145) [⏳ Planned]             |
| Wave 6: Personal Knowledge & Release     (Phase 146–170) [⏳ Planned]             |
+------------------------------------------------------------------------------------+
```

---

## 📦 4. Phase Breakdown Detail (Phase 23 – Phase 170)

### 📋 Konvensi WP Suffix:
- **`-A`**: Feature / UI layer (primary: Flutter Feature Engineer)
- **`-B`**: Core / Storage / AI layer (primary: Core Platform Engineer)
- **`-C`**: QA, Audit & Documentation (primary: Independent Feature Engineer)

---

## 🌊 WAVE 1 SISA: Web Foundation & State Enhancement (Phase 23–30)

> **Fokus**: Konsolidasi state management workspace, integrasi storage lokal, global search, dan penguncian Web Foundation sebelum masuk ke AI Engine.  
> **Dependency masuk**: Phase 22 `🔒 Locked`

---

### Phase 23: Space & Workspace State Management

**Tujuan**: Mengimplementasikan manajemen ruang kerja (Space) termasuk state navigasi aktif dan persistensi context.

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP23-A** | Space Switcher Dropdown, Active Space Indicator Card, Space List Tile | Flutter Feature Engineer | `lib/features/spaces/widgets/`, `lib/features/spaces/screens/` | Medium |
| **WP23-B** | `SpaceRepository` implementation, `ActiveSpaceNotifier` (Riverpod), local storage adapter | Core Platform Engineer | `lib/core/domain/`, `lib/core/state/`, `lib/core/database/` | Medium |
| **WP23-C** | Unit test WP23-B, widget test WP23-A, `flutter analyze` clean, `SPACES_ARCHITECTURE.md` | Independent Feature Engineer | `test/features/spaces/`, `Documentation/Development/` | Simple |

**Dependency antar-WP**: WP23-B harus selesai sebelum WP23-A dapat diintegrasikan. WP23-C bisa dimulai paralel dengan WP23-A setelah WP23-B done.

**Acceptance Criteria**:
- Space aktif tersimpan dan dipulihkan secara otomatis saat aplikasi restart.
- Space switching tidak menyebabkan lag visual atau state leakage ke fitur lain.

**Exit Criteria**: Seluruh WP23 DONE, `flutter analyze` 0 error/warning, Phase 23 di-approve Technical Lead.

**Risiko**: Perubahan space merusak state global → Mitigasi via Riverpod Provider Scoping terisolasi per-feature.

---

### Phase 24–25: Notes & Tasks Core Integration

**Tujuan**: Integrasi penuh modul Catatan dan Tugas ke dalam storage engine lokal dengan filter dan query.

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP24-A** | Markdown Note Editor view, Task Checklist Item widget, Category Badge, Filter Status Tabs | Flutter Feature Engineer | `lib/features/notes/`, `lib/features/tasks/` | Medium |
| **WP24-B** | `NoteRepository`, `TaskRepository`, Local Filter Query Engine, Isar/SQLite schema | Core Platform Engineer | `lib/core/database/`, `lib/core/domain/` | Medium |
| **WP24-C** | Unit test repositories, feature test editor & checklist, `PHASE24_REPORT.md` | Independent Feature Engineer | `test/`, `docs/` | Simple |

**Acceptance Criteria**:
- Pengguna dapat membuat, mengedit, menghapus Catatan & Tugas secara offline tanpa koneksi internet.
- Filter query berjalan responsif (<100ms) pada dataset 1000+ item.

**Exit Criteria**: CRUD Notes & Tasks berfungsi penuh secara offline, Phase 24–25 di-approve Technical Lead.

**Risiko**: Schema database berubah di Phase 76 → Desain schema Notes & Tasks di Phase 24 harus sudah mengantisipasi kolom metadata tambahan (soft-delete, archive, tags).

---

### Phase 26–28: Calendar, Files & Storage Foundation

**Tujuan**: Penyiapan antarmuka Kalender harian/mingguan dan File Explorer internal beserta storage provider.

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP26-A** | Calendar Day/Week/Month View Scaffold, File Explorer List Tile, File Tag Chip | Flutter Feature Engineer | `lib/features/calendar/`, `lib/features/files/` | Medium |
| **WP26-B** | `CalendarRepository`, `FileMetadataIndexer`, Storage Provider adapter | Core Platform Engineer | `lib/core/services/`, `lib/core/database/` | Medium |
| **WP26-C** | Unit test indexer & repository, widget test calendar view, `PHASE26_REPORT.md` | Independent Feature Engineer | `test/`, `docs/` | Simple |

**Acceptance Criteria**:
- Kalender menampilkan event lokal secara akurat.
- File Explorer menampilkan metadata file tanpa memuat konten binary ke memori secara prematur.

**Exit Criteria**: Kalender & file metadata terbaca stabil, Phase 26–28 di-approve Technical Lead.

---

### Phase 29–30: Global Search Indexer & Web Parity Lock

**Tujuan**: Mesin pencarian global lintas seluruh modul (Notes, Tasks, Files, Spaces, Calendar) dan penguncian keseluruhan Wave 1.

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP29-A** | Global Search Dialog UI, Filter Chip (by type/space/date), Search Result Tile | Flutter Feature Engineer | `lib/features/search/` | Simple |
| **WP29-B** | `GlobalSearchIndexer`, multi-source matcher engine, debounce stream provider | Core Platform Engineer | `lib/core/services/search/` | Medium |
| **WP30-C** | Full regression test, parity audit vs Web MVP, `MASTER_ROADMAP.md` progress update | Independent Feature Engineer + Technical Lead | `test/`, `MASTER_ROADMAP.md` | Simple |

**Acceptance Criteria**:
- Search mengembalikan hasil dari semua modul dalam <200ms.
- Tidak ada data keluar dari perangkat selama pencarian.

**Exit Criteria**: Global search berfungsi, parity checklist Web MVP 100% terpenuhi, Phase 29–30 `🔒 Locked`.

---

## 🌊 WAVE 2: Core AI, Multi-Agent & Plugin Runtime (Phase 31–50)

> **Fokus**: AI Engine (BYO Key), Multi-Agent IPC Bus, Internal Plugin Loader, Fondasi Flutter Native App Shell.  
> **Dependency masuk**: Phase 30 `🔒 Locked`

---

### Phase 31–34: BYO LLM Provider Adapters

**Tujuan**: Abstraksi provider LLM menggunakan API Key pribadi pengguna. Tidak ada cloud Vysera yang menyimpan key.

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP31-A** | AI Chat UI, Provider Selection Tile, API Key Input Form (masked) | Flutter Feature Engineer | `lib/features/ai/` | Medium |
| **WP31-B** | `AIProviderAdapter` interface, adapters: OpenAI, Anthropic, Gemini, Ollama Local | Core Platform Engineer | `lib/core/services/ai/` | Heavy |
| **WP31-C** | Security audit BYO Key (no log leakage), `AI_ARCHITECTURE.md` | Independent Feature Engineer | `Documentation/Development/` | Simple |

**Acceptance Criteria**:
- API Key **tidak pernah** muncul di log, console output, atau error trace.
- Setiap adapter mengimplementasikan `AIProviderAdapter` contract secara konsisten.
- Pengguna dapat berganti provider tanpa restart aplikasi.

**Exit Criteria**: 4 adapters terimplementasi, security audit lulus, Phase 31–34 di-approve Technical Lead.

**Risiko**: Breaking change API provider eksternal → Mitigasi via version-pinned dependency dan adapter interface yang stabil.

---

### Phase 35–38: Streaming UI & Prompt Templates Engine

**Tujuan**: Real-time streaming AI response di UI, formatting prompt otomatis, dan error handling AI.

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP35-A** | Streaming chat bubble dengan token counter, retry UI, stop button | Flutter Feature Engineer | `lib/features/ai/widgets/` | Medium |
| **WP35-B** | Prompt Templates Engine, Context Injector service, error handling with fallback | Core Platform Engineer | `lib/core/services/ai/` | Medium |
| **WP38-C** | AI Engine test suite, memory leak check, `PHASE35_REPORT.md` | Independent Feature Engineer | `test/core/`, `docs/` | Simple |

**Acceptance Criteria**:
- Streaming response muncul token per token tanpa UI freeze.
- Memory tidak naik secara tak terbatas selama sesi chat panjang.

**Exit Criteria**: Streaming AI berjalan stabil, 0 memory leak, Phase 35–38 di-approve Technical Lead.

---

### Phase 39: Multi-Agent Coordinator Engine & IPC Message Bus

**Tujuan**: Sistem koordinasi subagent internal terisolasi dengan event bus yang thread-safe.

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP39-A** | `AgentCoordinator`, `IPCEventBus`, subagent lifecycle manager | Core Platform Engineer | `lib/core/agents/` | Heavy |
| **WP39-B** | Concurrency audit, deadlock detection, race condition test suite | Independent Feature Engineer (on-demand heavy QA) | `lib/core/agents/ipc/`, `test/core/agents/` | Heavy |
| **WP39-C** | Multi-Agent QA checklist, `MULTI_AGENT_ARCHITECTURE.md` | Independent Feature Engineer | `Documentation/Development/` | Simple |

**Acceptance Criteria**:
- Tidak ada deadlock atau race condition saat 3+ subagent mengirim event secara simultan.
- IPC bus terisolasi sempurna — failure satu subagent tidak merusak subagent lain.

**Exit Criteria**: Concurrency test 100% pass, Phase 39 `🔒 Locked`.

**Risiko**: Concurrency bugs sulit direproduksi → Wajib gunakan stress test dengan simulasi 100+ concurrent events.

---

### Phase 40: Sandboxed Plugin Loader Engine

**Tujuan**: Plugin internal terisolasi (100% lokal) yang dapat di-load/unload tanpa merusak runtime utama.

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP40-A** | `PluginLoader`, `PluginLifecycleManager`, sandbox isolate wrapper | Core Platform Engineer | `lib/core/plugins/` | Heavy |
| **WP40-B** | Plugin Management UI tile, enable/disable toggle di Settings | Flutter Feature Engineer | `lib/features/settings/widgets/` | Simple |
| **WP40-C** | Plugin encapsulation audit, `PLUGIN_RUNTIME.md` | Independent Feature Engineer | `Documentation/Development/` | Simple |

**Acceptance Criteria**:
- Plugin gagal tidak crash runtime utama.
- Plugin tidak dapat mengakses data modul lain tanpa kontrak eksplisit.

**Exit Criteria**: Plugin load/unload cycle berjalan stabil, Phase 40 `🔒 Locked`.

---

### Phase 41–50: Flutter Native Foundation

**Tujuan**: App Shell responsif (Desktop & Mobile), M3 Design Tokens, 25+ Atomic UI Components.

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP41-A** | Responsive App Shell, Navigation Rail, Top App Bar, M3 Color Scheme & Typography tokens | Flutter Feature Engineer | `lib/presentation/`, `lib/shared/theme/` | Medium |
| **WP41-B** | Core Domain contracts (`abstract class`), GoRouter configuration, App bootstrap | Core Platform Engineer + Technical Lead | `lib/core/contracts/`, `lib/app.dart` | Medium |
| **WP46-A** | 25+ Atomic UI Components: Button, Card, Input, Modal, Badge, Toast, Skeleton, Chip | Shared Component Engineer | `lib/shared/widgets/` | Heavy |
| **WP46-B** | Global Riverpod setup, Setup Wizard flow scaffold | Core Platform Engineer + Flutter Feature Engineer | `lib/core/state/`, `lib/features/onboarding/` | Medium |
| **WP50-C** | Component catalog audit, Storybook-style showcase screen, `FLUTTER_FOUNDATION_AUDIT.md` | Independent Feature Engineer | `Documentation/Development/` | Simple |

**Acceptance Criteria**:
- App Shell merender responsif pada Windows, macOS, Linux, Android, iOS tanpa layout overflow.
- Seluruh 25+ shared components tidak mengimpor dari `lib/features/` (zero feature dependency).

**Exit Criteria**: App Shell & shared components terstandarisasi M3, Phase 41–50 `🔒 Locked`.

---

## 🌊 WAVE 3: Flutter Full Feature Migration (Phase 51–75)

> **Fokus**: Migrasi 100% Feature Layer dari Web MVP ke Flutter Native dengan paritas fitur penuh.  
> **Dependency masuk**: Phase 50 `🔒 Locked`

---

### Phase 51–55: Today Dashboard & Spaces Migration

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP51-A** | Today Dashboard screen: greeting header, quick stat cards, shortcut grid, recent activity feed | Flutter Feature Engineer | `lib/features/today/` | Medium |
| **WP53-A** | Spaces list screen, Space Detail screen (tabs: Notes, Tasks, Files, AI, Activity) | Flutter Feature Engineer | `lib/features/spaces/screens/` | Medium |
| **WP55-B** | Dashboard data aggregator provider, Space Detail state management | Core Platform Engineer | `lib/core/state/`, `lib/core/services/` | Medium |
| **WP55-C** | Feature test Today & Spaces, `PHASE51_REPORT.md` | Independent Feature Engineer | `test/features/`, `docs/` | Simple |

**Acceptance Criteria**: Today Dashboard merender dalam <300ms. Space Detail tab switching tidak memicu rebuild seluruh screen.

---

### Phase 56–60: Notes & Tasks Migration

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP56-A** | Markdown Note Editor full (toolbar, preview mode, attachment placeholder), Note List with search | Flutter Feature Engineer | `lib/features/notes/` | Heavy |
| **WP58-A** | Task Board View (kanban-style), Task Detail screen, sub-task checklist, due date picker | Flutter Feature Engineer | `lib/features/tasks/` | Heavy |
| **WP60-B** | Notes & Tasks offline sync provider, conflict resolution (last-write-wins) | Core Platform Engineer | `lib/core/services/` | Medium |
| **WP60-C** | Feature test Notes & Tasks, edge case coverage, `PHASE56_REPORT.md` | Independent Feature Engineer | `test/features/`, `docs/` | Simple |

**Acceptance Criteria**: Note editor mendukung Markdown rendering. Task Board mendukung drag reorder secara smooth.

---

### Phase 61–65: Calendar Migration

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP61-A** | Agenda View, Day View, Week View, Month View dengan grid event | Flutter Feature Engineer | `lib/features/calendar/views/` | Heavy |
| **WP63-A** | Event creation/edit dialog, recurrence picker, reminder toggle | Flutter Feature Engineer | `lib/features/calendar/widgets/` | Medium |
| **WP65-B** | Calendar engine: timeline builder, conflict detector, recurrence expander | Core Platform Engineer | `lib/features/calendar/engine/` | Heavy |
| **WP65-C** | Calendar unit test (recurrence edge cases), widget test views, `PHASE61_REPORT.md` | Independent Feature Engineer | `test/`, `docs/` | Simple |

**Acceptance Criteria**: Kalender menampilkan event recurring secara akurat hingga 1 tahun ke depan. View switching animasi smooth.

---

### Phase 66–70: Files & Media Migration

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP66-A** | Internal File Explorer (grid & list view), File Detail screen, File Tag UI | Flutter Feature Engineer | `lib/features/files/screens/`, `lib/features/files/widgets/` | Heavy |
| **WP68-A** | File type thumbnail generator, file preview widget (image, text, placeholder for PDF) | Flutter Feature Engineer | `lib/features/files/widgets/` | Medium |
| **WP70-B** | File metadata indexer, local file system scanner, file sort/filter engine | Core Platform Engineer | `lib/core/services/files/` | Medium |
| **WP70-C** | File explorer test, thumbnail edge cases, `PHASE66_REPORT.md` | Independent Feature Engineer | `test/`, `docs/` | Simple |

**Acceptance Criteria**: File Explorer tidak memuat konten binary ke memori saat scroll. Thumbnail di-cache lokal.

---

### Phase 71–75: AI Assistant UI, Profile, Search & Parity Lock

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP71-A** | AI Assistant Dashboard: conversation list, context panel, workspace context injector UI | Flutter Feature Engineer | `lib/features/ai/screens/` | Medium |
| **WP73-A** | Profile screen: avatar, local user info, usage stats, data export placeholder | Flutter Feature Engineer | `lib/features/profile/` | Simple |
| **WP73-B** | Global Search integration across all native features | Core Platform Engineer | `lib/core/services/search/` | Medium |
| **WP75-C** | Full Flutter vs Web MVP parity audit, `flutter analyze`, full test suite, `PHASE71_REPORT.md` | Independent Feature Engineer + Technical Lead | `test/`, `MASTER_ROADMAP.md` | Medium |

**Acceptance Criteria**: Paritas fitur Web MVP ke Flutter Native 100%. `flutter analyze` 0 errors, 0 warnings.

**Exit Criteria**: Parity audit lulus, Phase 51–75 `🔒 Locked`.

---

## 🌊 WAVE 4: Personal Database & AI Runtime Integration (Phase 76–100)

> **Fokus**: Local storage terenkripsi, schema migration engine, BYO Key GUI, Tool Calling Engine.  
> **Dependency masuk**: Phase 75 `🔒 Locked`

---

### Phase 76–80: Local Database Schema & Repository Pattern

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP76-A** | UI untuk database status, data export button placeholder | Flutter Feature Engineer | `lib/features/settings/screens/` | Simple |
| **WP76-B** | Full Isar/SQLite schema (Notes, Tasks, Spaces, Files, Calendar, Settings, AI History), Repository Pattern implementation | Core Platform Engineer | `lib/core/database/` | Heavy |
| **WP80-C** | Schema documentation, migration runbook, `DATABASE_SCHEMA.md` | Independent Feature Engineer | `Documentation/Development/` | Simple |

**Acceptance Criteria**: Semua entitas domain memiliki repository dengan kontrak `abstract class` terdefinisi di `lib/core/contracts/`.

---

### Phase 81–85: AES-256 Local Encryption & Schema Migration Engine

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP81-B** | AES-256 encryption layer, secure key storage (platform secure storage), encrypted backup writer | Core Platform Engineer | `lib/core/database/security/` | Heavy |
| **WP83-B** | Schema migration engine: versioned migrations, rollback support, zero-data-loss guarantee | Core Platform Engineer | `lib/core/database/migrations/` | Heavy |
| **WP85-C** | Encryption correctness test, migration stress test, backward compatibility audit, `DATABASE_MIGRATION.md` | Independent Feature Engineer | `test/core/database/`, `Documentation/` | Medium |

**Acceptance Criteria**: Data tidak dapat dibaca tanpa kunci enkripsi yang benar. Schema migration v1→v2→v3 berjalan tanpa kehilangan data.

**Exit Criteria**: Encryption & migration lulus semua test, Phase 76–85 `🔒 Locked`.

**Risiko**: Corruption data saat migration gagal di tengah proses → Wajib implementasi atomic migration dengan rollback otomatis.

---

### Phase 86–92: BYO Key Management GUI & Streaming Integration

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP86-A** | BYO Key Management screen, Model Switcher dropdown, Provider health check indicator | Flutter Feature Engineer | `lib/features/settings/screens/` | Simple |
| **WP88-A** | Full streaming AI conversation UI with token usage counter, multi-turn context window | Flutter Feature Engineer | `lib/features/ai/screens/` | Medium |
| **WP89-B** | Deep AI streaming integration with local DB (persist history), context window manager | Core Platform Engineer | `lib/core/services/ai/` | Heavy |
| **WP92-C** | AI runtime integration test, context window edge cases, `PHASE86_REPORT.md` | Independent Feature Engineer | `test/core/`, `docs/` | Simple |

---

### Phase 93–100: Tool Calling Engine & Plugin Bridge

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP93-B** | Function/Tool Calling Engine: tool registry, tool executor, result formatter | Core Platform Engineer | `lib/core/services/ai/tool_calling/` | Heavy |
| **WP96-B** | Plugin Bridge: AI tool ↔ plugin runtime integration | Core Platform Engineer | `lib/core/plugins/`, `lib/core/services/ai/` | Heavy |
| **WP98-B** | Tool calling concurrency & stream safety audit | Independent Feature Engineer (on-demand heavy QA) | `test/core/ai/`, `lib/core/` | Heavy |
| **WP100-C** | Full AI runtime QA, `PHASE93_REPORT.md`, roadmap progress update | Independent Feature Engineer + Technical Lead | `test/`, `MASTER_ROADMAP.md` | Simple |

**Acceptance Criteria**: Tool calling mengeksekusi fungsi lokal dengan presisi. Plugin bridge tidak expose data antar-plugin.

**Exit Criteria**: Tool calling & plugin bridge stabil, Phase 86–100 `🔒 Locked`.

---

## 🌊 WAVE 5: Workspace Intelligence & Automation (Phase 101–145)

> **Fokus**: Kecerdasan lokal workspace, produktivitas tingkat lanjut, file intelligence, automasi lokal.  
> **Dependency masuk**: Phase 100 `🔒 Locked`

---

### Phase 101–108: Smart Auto-Indexer & Local Semantic Search

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP101-A** | Semantic search result UI: relevance score indicator, context snippet highlight | Flutter Feature Engineer | `lib/features/search/` | Medium |
| **WP101-B** | Smart Auto-Indexer engine (background isolate), content embedding pipeline | Core Platform Engineer | `lib/core/services/intelligence/` | Heavy |
| **WP105-B** | Local Vector Search engine, similarity scoring, index persistence | Core Platform Engineer | `lib/core/services/intelligence/search/` | Heavy |
| **WP108-C** | Semantic search accuracy test suite, performance benchmark, `INTELLIGENCE_ARCHITECTURE.md` | Independent Feature Engineer | `test/`, `Documentation/` | Medium |

**Acceptance Criteria**: Semantic search memberikan hasil relevan tanpa mengirim data keluar dari perangkat. Index update berjalan di background tanpa memblokir UI thread.

---

### Phase 109–115: Workspace Context Summary Engine

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP109-A** | Workspace Context Summary panel di Today Dashboard | Flutter Feature Engineer | `lib/features/today/widgets/` | Simple |
| **WP109-B** | Local Context Summarizer, Auto-Categorizer engine, daily digest builder | Core Platform Engineer | `lib/core/services/intelligence/` | Heavy |
| **WP115-C** | Intelligence module QA, `PHASE109_REPORT.md`, roadmap update | Independent Feature Engineer + Technical Lead | `test/`, `MASTER_ROADMAP.md` | Simple |

**Exit Criteria**: Workspace intelligence berjalan 100% offline, Phase 101–115 `🔒 Locked`.

---

### Phase 116–125: Advanced Productivity Suite

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP116-A** | Habit Tracker UI (streaks, calendar heatmap), Routine Builder drag-and-drop | Flutter Feature Engineer | `lib/features/productivity/` | Medium |
| **WP119-A** | Focus Mode UI (DND overlay, timer ring), Pomodoro Timer widget | Flutter Feature Engineer | `lib/features/productivity/` | Medium |
| **WP121-A** | Daily Review screen, Weekly Review template, reflection prompt UI | Flutter Feature Engineer | `lib/features/productivity/` | Medium |
| **WP120-B** | Focus Mode engine (notification suppressor, session logger) | Core Platform Engineer | `lib/core/services/productivity/` | Medium |
| **WP125-C** | Productivity module test, `PHASE116_REPORT.md` | Independent Feature Engineer | `test/`, `docs/` | Simple |

**Acceptance Criteria**: Habit streaks akurat meskipun pengguna melewatkan hari. Pomodoro timer tidak terpengaruh sistem suspend.

**Exit Criteria**: Productivity suite berjalan penuh offline, Phase 116–125 `🔒 Locked`.

---

### Phase 126–135: File Intelligence & Document Parser

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP126-B** | Document Parser Engine: PDF text extractor, Markdown parser, TXT reader | Core Platform Engineer | `lib/core/services/files/parser/` | Heavy |
| **WP130-A** | PDF Reader widget (internal viewer), file content AI attachment UI | Flutter Feature Engineer | `lib/features/files/widgets/` | Medium |
| **WP132-B** | AI Attachment Context Injection: parsed document → AI context pipeline | Core Platform Engineer | `lib/core/services/ai/context/` | Heavy |
| **WP135-C** | File intelligence test, parser edge cases (corrupt PDF, empty MD), `PHASE126_REPORT.md` | Independent Feature Engineer | `test/`, `docs/` | Medium |

**Acceptance Criteria**: PDF parsing tidak crash pada file corrupt. Parsed content dapat dijadikan AI context dalam <2s untuk dokumen 50 halaman.

**Exit Criteria**: File intelligence berjalan stabil, Phase 126–135 `🔒 Locked`.

---

### Phase 136–145: Local Automation Engine

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP136-A** | Local Workflow Builder UI: visual canvas, trigger selector, action configurator | Flutter Feature Engineer | `lib/features/automation/` | Heavy |
| **WP139-A** | Automation rule list screen, rule status toggle, execution history log | Flutter Feature Engineer | `lib/features/automation/screens/` | Medium |
| **WP140-B** | Rule Trigger Engine: event listener, condition evaluator, action executor | Core Platform Engineer | `lib/core/automation/` | Heavy |
| **WP143-B** | Background Scheduler: time-based trigger, cron-style scheduler, system wake management | Core Platform Engineer | `lib/core/automation/scheduler/` | Heavy |
| **WP145-C** | Automation test suite, trigger reliability test, `AUTOMATION_ARCHITECTURE.md` | Independent Feature Engineer | `test/`, `Documentation/` | Medium |

**Acceptance Criteria**: Automation rules mengeksekusi aksi dengan akurasi 100% pada trigger terjadwal. Rule execution tidak memerlukan aplikasi aktif di foreground.

**Exit Criteria**: Automation engine berjalan stabil, Phase 136–145 `🔒 Locked`.

---

## 🌊 WAVE 6: Personal Knowledge, Quality & Personal Release (Phase 146–170)

> **Fokus**: Second Brain Knowledge Graph, pengujian menyeluruh, profiling performa, dan rilis personal.  
> **Dependency masuk**: Phase 145 `🔒 Locked`

---

### Phase 146–155: Personal Knowledge Engine

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP146-A** | Knowledge Graph View: interactive node canvas, zoom/pan, node detail tooltip | Flutter Feature Engineer | `lib/features/knowledge/screens/` | Heavy |
| **WP149-A** | Backlink Manager UI: referenced-by panel in Note Detail screen | Flutter Feature Engineer | `lib/features/notes/widgets/` | Medium |
| **WP150-B** | Obsidian-style `[[link]]` parser, bidirectional link index builder, graph data model | Core Platform Engineer | `lib/core/services/knowledge/` | Heavy |
| **WP153-B** | Graph persistence engine: incremental update, delta sync on note change | Core Platform Engineer | `lib/core/services/knowledge/` | Medium |
| **WP155-C** | Knowledge graph accuracy test, link parser edge cases (circular refs), `KNOWLEDGE_ARCHITECTURE.md` | Independent Feature Engineer | `test/`, `Documentation/` | Medium |

**Acceptance Criteria**: Graph view menampilkan 500+ node tanpa lag. Circular references tidak menyebabkan infinite loop di parser.

**Exit Criteria**: Knowledge graph berjalan stabil, Phase 146–155 `🔒 Locked`.

---

### Phase 156–165: Quality, Optimization & UX Polish

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP156-C** | Full automated test suite: Unit (domain logic), Widget (UI), Integration (end-to-end flows) | Independent Feature Engineer + All engineers | `test/` (seluruh) | Heavy |
| **WP160-C** | Code coverage report: target ≥80% coverage seluruh `lib/core/` dan `lib/features/` | Independent Feature Engineer | `test/` | Medium |
| **WP161-B** | Memory leak detection & fix (all screens), CPU profiling & hotspot optimization | Core Platform Engineer + Independent Feature Engineer (on-demand) | `lib/` (profiling focus) | Heavy |
| **WP163-A** | UX Polish pass: animation smoothness, transition timing, micro-interaction refinement | Flutter Feature Engineer + Shared Component Engineer | `lib/features/`, `lib/shared/` | Medium |
| **WP165-C** | Final quality certification checklist, `QUALITY_AUDIT_REPORT.md` | Independent Feature Engineer + Technical Lead | `Documentation/` | Simple |

**Acceptance Criteria**:
- Test suite 100% pass, 0 flaky tests.
- Memory stable selama 30 menit continuous use.
- Aplikasi berjalan pada ≥60 FPS di desktop (60Hz display).

**Exit Criteria**: Quality gate semua lulus, Phase 156–165 `🔒 Locked`.

---

### Phase 166–170: Personal Release

| WP | Deliverables | Primary Role | File Scope | Kompleksitas |
| :--- | :--- | :--- | :--- | :---: |
| **WP166-B** | Desktop installer pipeline: Windows (MSIX/EXE), macOS (DMG), Linux (AppImage/DEB) | Core Platform Engineer | `build/`, `windows/`, `macos/`, `linux/` | Medium |
| **WP168-B** | Auto Local Backup Engine: scheduled snapshot, AES-encrypted archive, restore wizard | Core Platform Engineer | `lib/core/backup/` | Medium |
| **WP169-A** | Restore Wizard UI, backup history timeline, manual backup trigger | Flutter Feature Engineer | `lib/features/settings/screens/` | Simple |
| **WP170-C** | Final release audit, `flutter analyze` 0 error/warning, full test suite green, `RELEASE_NOTES_v1.0.md`, roadmap final lock | Independent Feature Engineer + Technical Lead | `Documentation/`, `MASTER_ROADMAP.md` | Simple |

**Acceptance Criteria**:
- Installer berfungsi pada clean OS (Windows 10+, macOS 12+, Ubuntu 22+).
- Backup-restore tidak kehilangan satupun record data.
- MASTER_ROADMAP.md diperbarui: semua 170 Phase berstatus `[x] Completed 🔒`.

**Exit Criteria**: Personal release build berjalan, semua 170 Phase `🔒 Locked` — **proyek Vysera dinyatakan selesai**.

---

## 📊 5. Matriks Kompleksitas & Distribusi WP (Phase 23–170)

| Kelompok Phase | Rentang | WP Count | Simple | Medium | Heavy | Bottleneck Utama |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| Web Foundation | 23–30 | 12 | 4 | 8 | 0 | Space state design harus selesai sebelum WP-A lain bisa dimulai |
| AI Core | 31–38 | 9 | 2 | 4 | 3 | Adapter interface contract harus dikunci Technical Lead di awal |
| Multi-Agent | 39 | 3 | 1 | 0 | 2 | Concurrency test — harus stress-tested sebelum lock |
| Plugin Runtime | 40 | 3 | 2 | 0 | 1 | Isolate sandbox di Flutter harus divalidasi lintas platform |
| Flutter Foundation | 41–50 | 10 | 1 | 5 | 4 | Shared components harus selesai sebelum Wave 3 dimulai |
| Feature Migration | 51–75 | 20 | 4 | 10 | 6 | Calendar engine & Note Editor adalah WP paling kompleks |
| Personal DB | 76–85 | 8 | 2 | 2 | 4 | Migration engine — wajib atomic & rollback-safe |
| AI Runtime | 86–100 | 12 | 2 | 4 | 6 | Tool calling concurrency audit wajib selesai sebelum lock |
| Workspace Intel | 101–115 | 8 | 2 | 2 | 4 | Embedding pipeline — perlu benchmark performa di hardware rendah |
| Adv. Productivity | 116–125 | 10 | 2 | 6 | 2 | Focus Mode harus ditest di berbagai platform (notif behavior) |
| File Intelligence | 126–135 | 8 | 1 | 3 | 4 | PDF parser — wajib handle corrupt file gracefully |
| Automation | 136–145 | 10 | 1 | 4 | 5 | Background scheduler — reliability di sleep/resume OS |
| Knowledge Engine | 146–155 | 8 | 1 | 3 | 4 | Graph renderer performa dengan 500+ node |
| Quality & Polish | 156–165 | 8 | 2 | 3 | 3 | Full test suite — potensi flaky test paling tinggi |
| Personal Release | 166–170 | 5 | 2 | 3 | 0 | Installer pipeline — harus ditest di clean OS |

---

## 💡 6. Catatan & Rekomendasi untuk Technical Lead

> [!NOTE]
> Rekomendasi berikut disusun berdasarkan pengamatan arsitektural selama penyusunan dokumen ini. Tidak ada perubahan yang dibuat pada `MASTER_ROADMAP.md` maupun `EXECUTION_PLAN.md` tanpa persetujuan Technical Lead.

1. **Contract-First di Setiap Wave**: Technical Lead disarankan menetapkan dan mengunci seluruh `abstract class` di `lib/core/contracts/` **sebelum** Flutter Feature Engineer dan Core Platform Engineer mulai eksekusi paralel. Ini mencegah blocking dependency antar-role di tengah sprint.

2. **Stress Test Wajib di Phase 39**: IPC Bus (Phase 39) adalah WP dengan risiko tertinggi dalam seluruh roadmap. Disarankan mengalokasikan waktu stress test yang lebih panjang (simulasi 100+ concurrent events) sebelum Phase 39 dikunci.

3. **Schema Notes & Tasks di Phase 24 harus future-proof**: Schema yang dibuat di Phase 24 akan digunakan ulang di Phase 76 (Personal DB overhaul). Disarankan Technical Lead mereview desain schema Phase 24 secara lebih dalam agar tidak perlu destructive migration di Phase 76.

4. **Folder Test Mirror `lib/`**: Struktur `test/` disarankan mencerminkan `lib/` secara 1:1 (`test/features/`, `test/core/`, `test/shared/`) untuk memudahkan coverage report generation otomatis di Phase 156–160.

5. **Background Scheduler Platform Behavior**: Automation Scheduler di Phase 143 memiliki behavior yang berbeda di setiap OS (Windows Task Scheduler, macOS launchd, Linux systemd, Android WorkManager). Disarankan Technical Lead menetapkan strategi abstraksi scheduler sebelum WP143-B dimulai.

---

## 🔖 7. Document Changelog

| Versi | Tanggal | Perubahan |
| :--- | :--- | :--- |
| v1.0 | 2026-08-05 | Initial release: strategic overview + full WP breakdown Phase 23–170. Referensi MASTER_ROADMAP v1.4 & EXECUTION_PLAN v2.1. Seluruh ownership menggunakan role generik permanen. |
