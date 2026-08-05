# ACTIVE SPRINT BOARD VYSERA

> **Governance Standard**: `EXECUTION_PLAN.md v2.1` & `MASTER_IMPLEMENTATION_PLAN.md`  
> **Update Frequency**: Setiap kali status WP berubah atau ada keputusan baru.  
> **Dikelola oleh**: Independent Feature Engineer (harian) & Technical Lead (approval & lock).

---

## 📌 Sprint Metadata

| Field | Value |
| :--- | :--- |
| **Sprint** | Sprint 19 |
| **Phase** | Phase 61–65 — Calendar & Files Flutter Feature Migration |
| **Sprint Owner** | Technical Lead |
| **Current Branch** | `phase/61-calendar-files` |
| **Target Branch** | `main` |
| **Start Date** | 2026-08-06 |
| **Target Finish** | TBD |
| **Priority** | 🔴 High |
| **Risk** | Low — Calendar view switcher & File explorer list tiles |

---

## 🎯 Sprint Objective

CalendarViewScaffold (Day/Week/Month view switcher modes) dan File Explorer List dengan tag filter chips.

---

## 📋 Work Package Status

| WP ID | Deliverable | Assigned Role | Status | Dependency |
| :--- | :--- | :--- | :---: | :--- |
| **WP61-B** | Calendar & File Riverpod providers & state notifiers | Core Platform Engineer | `[ ] Planned` | Phase 56–60 `🔒 Locked` |
| **WP61-A** | `CalendarViewScaffold` dengan mode view switcher (Agenda, Day, Week, Month) | Flutter Feature Engineer | `[ ] Planned` | WP61-B Done |
| **WP64-A** | `FileExplorerScreen` dengan `FileExplorerListTile` & `FileTagChip` | Flutter Feature Engineer | `[ ] Planned` | WP61-A Done |
| **WP65-C** | Calendar & Files QA test suite, `CALENDAR_FILES_MIGRATION_ARCHITECTURE.md`, `PHASE61_REPORT.md` | Independent Feature Engineer | `[ ] Waiting` | WP64-A Done |

> **Merge Sequence**: WP61-B ➔ WP61-A ➔ WP64-A ➔ WP65-C

---

## 📦 Deliverables Checklist

- [ ] `flutter analyze` → 0 Errors, 0 Warnings
- [ ] `flutter test` → All tests passed
- [ ] Implementation Report (`docs/PHASE61_REPORT.md`) created
- [ ] WP61-B merged to `phase/61-calendar-files`
- [ ] WP61-A merged to `phase/61-calendar-files`
- [ ] WP64-A merged to `phase/61-calendar-files`
- [ ] WP65-C merged to `phase/61-calendar-files`
- [ ] `phase/61-calendar-files` merged to `main`
- [ ] `MASTER_ROADMAP.md` updated → Phase 61–65 `[x] Completed 🔒`
- [ ] `ACTIVE_SPRINT.md` rotated to Sprint 20 (Phase 66–75 AI & Search Migration)

---

## 🔍 Code Review Status

| Role | Status | Notes |
| :--- | :---: | :--- |
| **Flutter Feature Engineer** | `⏳ Pending` | Menunggu WP61-A & WP64-A selesai |
| **Core Platform Engineer** | `⏳ Pending` | Menunggu WP61-B selesai |
| **Independent Feature Engineer** | `⏳ Pending` | Menunggu WP65-C selesai |
| **Technical Lead** | `⏳ Waiting` | Final approval sebelum Phase 61–65 di-lock |

---

## 🚧 Blockers & Impediments

*Tidak ada blocker aktif saat ini.*

---

## 📝 Sprint Notes & Decision Log

| Timestamp | Decision |
| :--- | :--- |
| 2026-08-05 | Phase 56–60 (Notes & Tasks Flutter Migration) Resmi `🔒 Locked` — Sprint 18 Selesai |
| 2026-08-05 | Sprint 19 (Phase 61–65 Calendar & Files Flutter Migration) Resmi Dimulai |

---

## 🔀 Merge Log

| Entry | Status |
| :--- | :---: |
| Phase 56–60 Merged & `🔒 Locked` | `[x]` |
| WP61-B merged to `phase/61-calendar-files` | `[ ]` |
| WP61-A merged to `phase/61-calendar-files` | `[ ]` |
| WP64-A merged to `phase/61-calendar-files` | `[ ]` |
| WP65-C merged to `phase/61-calendar-files` | `[ ]` |
| `phase/61-calendar-files` merged to `main` | `[ ]` |
| Phase 61–65 `🔒 Locked` in MASTER_ROADMAP | `[ ]` |

---

## 🔭 Next Sprint Preview

**Sprint 20 — Phase 66–75: AI, Settings & Global Search Flutter Migration (Wave 3 Completion)**

| Field | Value |
| :--- | :--- |
| **Phase** | Phase 66–75 |
| **Focus** | AIAssistantView, SettingsScreen, GlobalSearchDialog & Web Parity Lock |
| **Primary Roles** | Flutter Feature Engineer & Technical Lead |
| **Branch** | `phase/66-ai-search` *(belum dibuat)* |
| **Waiting for** | ✅ Phase 61–65 `🔒 Locked` |
