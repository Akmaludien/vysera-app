# ACTIVE SPRINT BOARD VYSERA

> **Governance Standard**: `EXECUTION_PLAN.md v2.1` & `MASTER_IMPLEMENTATION_PLAN.md`  
> **Update Frequency**: Setiap kali status WP berubah atau ada keputusan baru.  
> **Dikelola oleh**: Independent Feature Engineer (harian) & Technical Lead (approval & lock).

---

## 📌 Sprint Metadata

| Field | Value |
| :--- | :--- |
| **Sprint** | Sprint 18 |
| **Phase** | Phase 56–60 — Notes & Tasks Flutter Feature Migration |
| **Sprint Owner** | Technical Lead |
| **Current Branch** | `phase/56-notes-tasks` |
| **Target Branch** | `main` |
| **Start Date** | 2026-08-06 |
| **Target Finish** | TBD |
| **Priority** | 🔴 High |
| **Risk** | Low — Feature UI reaktif & Markdown preview |

---

## 🎯 Sprint Objective

Notes List screen, Markdown Note Editor View, Task Checklist, Priority Filter, dan Board View.

---

## 📋 Work Package Status

| WP ID | Deliverable | Assigned Role | Status | Dependency |
| :--- | :--- | :--- | :---: | :--- |
| **WP56-B** | Notes & Tasks Riverpod providers & state notifier | Core Platform Engineer | `[ ] Planned` | Phase 51–55 `🔒 Locked` |
| **WP56-A** | `NoteListScreen` & `NoteEditorScreen` dengan Toolbar Markdown & Preview toggle | Flutter Feature Engineer | `[ ] Planned` | WP56-B Done |
| **WP58-A** | `TaskListScreen` dengan interactive TaskItemCard & Priority filter chips | Flutter Feature Engineer | `[ ] Planned` | WP56-A Done |
| **WP60-C** | Notes & Tasks QA test suite, `NOTES_TASKS_ARCHITECTURE.md`, `PHASE56_REPORT.md` | Independent Feature Engineer | `[ ] Waiting` | WP58-A Done |

> **Merge Sequence**: WP56-B ➔ WP56-A ➔ WP58-A ➔ WP60-C

---

## 📦 Deliverables Checklist

- [ ] `flutter analyze` → 0 Errors, 0 Warnings
- [ ] `flutter test` → All tests passed
- [ ] Implementation Report (`docs/PHASE56_REPORT.md`) created
- [ ] WP56-B merged to `phase/56-notes-tasks`
- [ ] WP56-A merged to `phase/56-notes-tasks`
- [ ] WP58-A merged to `phase/56-notes-tasks`
- [ ] WP60-C merged to `phase/56-notes-tasks`
- [ ] `phase/56-notes-tasks` merged to `main`
- [ ] `MASTER_ROADMAP.md` updated → Phase 56–60 `[x] Completed 🔒`
- [ ] `ACTIVE_SPRINT.md` rotated to Sprint 19 (Phase 61–65 Calendar & Files)

---

## 🔍 Code Review Status

| Role | Status | Notes |
| :--- | :---: | :--- |
| **Flutter Feature Engineer** | `⏳ Pending` | Menunggu WP56-A & WP58-A selesai |
| **Core Platform Engineer** | `⏳ Pending` | Menunggu WP56-B selesai |
| **Independent Feature Engineer** | `⏳ Pending` | Menunggu WP60-C selesai |
| **Technical Lead** | `⏳ Waiting` | Final approval sebelum Phase 56–60 di-lock |

---

## 🚧 Blockers & Impediments

*Tidak ada blocker aktif saat ini.*

---

## 📝 Sprint Notes & Decision Log

| Timestamp | Decision |
| :--- | :--- |
| 2026-08-05 | Phase 51–55 (Today Dashboard & Spaces Feature Migration) Resmi `🔒 Locked` — Sprint 17 Selesai |
| 2026-08-05 | Sprint 18 (Phase 56–60 Notes & Tasks Flutter Migration) Resmi Dimulai |

---

## 🔀 Merge Log

| Entry | Status |
| :--- | :---: |
| Phase 51–55 Merged & `🔒 Locked` | `[x]` |
| WP56-B merged to `phase/56-notes-tasks` | `[ ]` |
| WP56-A merged to `phase/56-notes-tasks` | `[ ]` |
| WP58-A merged to `phase/56-notes-tasks` | `[ ]` |
| WP60-C merged to `phase/56-notes-tasks` | `[ ]` |
| `phase/56-notes-tasks` merged to `main` | `[ ]` |
| Phase 56–60 `🔒 Locked` in MASTER_ROADMAP | `[ ]` |

---

## 🔭 Next Sprint Preview

**Sprint 19 — Phase 61–65: Calendar & Files Flutter Migration**

| Field | Value |
| :--- | :--- |
| **Phase** | Phase 61–65 |
| **Focus** | CalendarViewScaffold (Day/Week/Month views), File Explorer List, File Tag Chips |
| **Primary Roles** | Flutter Feature Engineer & Core Platform Engineer |
| **Branch** | `phase/61-calendar-files` *(belum dibuat)* |
| **Waiting for** | ✅ Phase 56–60 `🔒 Locked` |
