# ACTIVE SPRINT BOARD VYSERA

> **Governance Standard**: `EXECUTION_PLAN.md v2.1` & `MASTER_IMPLEMENTATION_PLAN.md`  
> **Update Frequency**: Setiap kali status WP berubah atau ada keputusan baru.  
> **Dikelola oleh**: Independent Feature Engineer (harian) & Technical Lead (approval & lock).

---

## 📌 Sprint Metadata

| Field | Value |
| :--- | :--- |
| **Sprint** | Sprint 09 |
| **Phase** | Phase 24–25 — Notes & Tasks Core Integration |
| **Sprint Owner** | Technical Lead |
| **Current Branch** | `phase/24-notes-tasks` |
| **Target Branch** | `main` |
| **Start Date** | 2026-08-06 |
| **Target Finish** | TBD |
| **Priority** | 🔴 High |
| **Risk** | Medium — Schema Notes & Tasks harus future-proof untuk Phase 76 |

---

## 🎯 Sprint Objective

Integrasi penuh modul Catatan (Notes) dan Tugas (Tasks) ke dalam storage engine lokal dengan filter, query engine, dan komponen antarmuka pendukung.

---

## 📋 Work Package Status

| WP ID | Deliverable | Assigned Role | Status | Dependency |
| :--- | :--- | :--- | :---: | :--- |
| **WP24-B** | `NoteRepository`, `TaskRepository`, Local Filter Query Engine | Core Platform Engineer | `[ ] Planned` | Phase 23 `🔒 Locked` |
| **WP24-A** | Markdown Note Editor view, Task Checklist Item widget, Category Badge | Flutter Feature Engineer | `[ ] Planned` | WP24-B Done |
| **WP24-C** | Unit test repositories, feature test editor & checklist, `PHASE24_REPORT.md` | Independent Feature Engineer | `[ ] Waiting` | WP24-A & WP24-B Done |

> **Merge Sequence**: WP24-B ➔ WP24-A ➔ WP24-C

---

## 📦 Deliverables Checklist

- [ ] `flutter analyze` → 0 Errors, 0 Warnings
- [ ] `flutter test` → All tests passed
- [ ] Implementation Report (`docs/PHASE24_REPORT.md`) created
- [ ] WP24-B merged to `phase/24-notes-tasks`
- [ ] WP24-A merged to `phase/24-notes-tasks`
- [ ] WP24-C merged to `phase/24-notes-tasks`
- [ ] `phase/24-notes-tasks` merged to `main`
- [ ] `MASTER_ROADMAP.md` updated → Phase 24–25 `[x] Completed 🔒`
- [ ] `ACTIVE_SPRINT.md` rotated to Sprint 10

---

## 🔍 Code Review Status

| Role | Status | Notes |
| :--- | :---: | :--- |
| **Flutter Feature Engineer** | `⏳ Pending` | Menunggu WP24-A selesai |
| **Core Platform Engineer** | `⏳ Pending` | Menunggu WP24-B selesai |
| **Independent Feature Engineer** | `⏳ Pending` | Menunggu WP24-C selesai |
| **Technical Lead** | `⏳ Waiting` | Final approval sebelum Phase 24 di-lock |

---

## 🚧 Blockers & Impediments

*Tidak ada blocker aktif saat ini.*

---

## 📝 Sprint Notes & Decision Log

| Timestamp | Decision |
| :--- | :--- |
| 2026-08-05 | Phase 23 `🔒 Locked` — Sprint 08 Selesai |
| 2026-08-05 | Sprint 09 (Phase 24–25 Notes & Tasks) Resmi Dimulai |

---

## 🔀 Merge Log

| Entry | Status |
| :--- | :---: |
| Phase 23 Merged & `🔒 Locked` | `[x]` |
| WP24-B merged to `phase/24-notes-tasks` | `[ ]` |
| WP24-A merged to `phase/24-notes-tasks` | `[ ]` |
| WP24-C merged to `phase/24-notes-tasks` | `[ ]` |
| `phase/24-notes-tasks` merged to `main` | `[ ]` |
| Phase 24–25 `🔒 Locked` in MASTER_ROADMAP | `[ ]` |

---

## 🔭 Next Sprint Preview

**Sprint 10 — Phase 26–28: Calendar, Files & Storage Foundation**

| Field | Value |
| :--- | :--- |
| **Phase** | Phase 26–28 |
| **Focus** | Calendar Day/Week/Month View Scaffold, File Explorer List Tile, Storage Provider Adapter |
| **Primary Roles** | Flutter Feature Engineer & Core Platform Engineer |
| **Branch** | `phase/26-calendar-files` *(belum dibuat)* |
| **Waiting for** | ✅ Phase 24–25 `🔒 Locked` |
