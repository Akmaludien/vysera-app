# ACTIVE SPRINT BOARD VYSERA

> **Governance Standard**: `EXECUTION_PLAN.md v2.1` & `MASTER_IMPLEMENTATION_PLAN.md`  
> **Update Frequency**: Setiap kali status WP berubah atau ada keputusan baru.  
> **Dikelola oleh**: Independent Feature Engineer (harian) & Technical Lead (approval & lock).

---

## 📌 Sprint Metadata

| Field | Value |
| :--- | :--- |
| **Sprint** | Sprint 20 |
| **Phase** | Phase 66–75 — AI, Settings & Global Search Flutter Feature Migration (Wave 3 Completion) |
| **Sprint Owner** | Technical Lead |
| **Current Branch** | `phase/66-ai-search` |
| **Target Branch** | `main` |
| **Start Date** | 2026-08-06 |
| **Target Finish** | TBD |
| **Priority** | 🔴 High |
| **Risk** | Medium — Global Search Dialog & Web Parity Audit |

---

## 🎯 Sprint Objective

AIAssistantView (Live Token Counter & BYO Key Mode), SettingsScreen (BYO Keys & Plugin Management), GlobalSearchDialog, dan Web MVP Parity Lock.

---

## 📋 Work Package Status

| WP ID | Deliverable | Assigned Role | Status | Dependency |
| :--- | :--- | :--- | :---: | :--- |
| **WP66-B** | Global Search Indexer & Settings Riverpod providers | Core Platform Engineer | `[ ] Planned` | Phase 61–65 `🔒 Locked` |
| **WP66-A** | `SettingsScreen` dengan `BYOKeyInputTile` & `PluginManagementTile` | Flutter Feature Engineer | `[ ] Planned` | WP66-B Done |
| **WP70-A** | `GlobalSearchDialog` dengan category filter chips | Flutter Feature Engineer | `[ ] Planned` | WP66-A Done |
| **WP75-C** | Web MVP Parity Audit, `FEATURE_MIGRATION_AUDIT.md`, `PHASE66_REPORT.md` | Independent Feature Engineer | `[ ] Waiting` | WP70-A Done |

> **Merge Sequence**: WP66-B ➔ WP66-A ➔ WP70-A ➔ WP75-C

---

## 📦 Deliverables Checklist

- [ ] `flutter analyze` → 0 Errors, 0 Warnings
- [ ] `flutter test` → All tests passed
- [ ] Implementation Report (`docs/PHASE66_REPORT.md`) created
- [ ] WP66-B merged to `phase/66-ai-search`
- [ ] WP66-A merged to `phase/66-ai-search`
- [ ] WP70-A merged to `phase/66-ai-search`
- [ ] WP75-C merged to `phase/66-ai-search`
- [ ] `phase/66-ai-search` merged to `main`
- [ ] `MASTER_ROADMAP.md` updated → Phase 66–75 & Wave 3 `[x] Completed 🔒`
- [ ] `ACTIVE_SPRINT.md` rotated to Sprint 21 (Phase 76–85 Personal Database - Wave 4 Start)

---

## 🔍 Code Review Status

| Role | Status | Notes |
| :--- | :---: | :--- |
| **Flutter Feature Engineer** | `⏳ Pending` | Menunggu WP66-A & WP70-A selesai |
| **Core Platform Engineer** | `⏳ Pending` | Menunggu WP66-B selesai |
| **Independent Feature Engineer** | `⏳ Pending` | Menunggu WP75-C selesai |
| **Technical Lead** | `⏳ Waiting` | Final approval sebelum Phase 66–75 & Wave 3 di-lock |

---

## 🚧 Blockers & Impediments

*Tidak ada blocker aktif saat ini.*

---

## 📝 Sprint Notes & Decision Log

| Timestamp | Decision |
| :--- | :--- |
| 2026-08-05 | Phase 61–65 (Calendar & Files Flutter Migration) Resmi `🔒 Locked` — Sprint 19 Selesai |
| 2026-08-05 | Sprint 20 (Phase 66–75 AI, Settings & Global Search Migration) Resmi Dimulai |

---

## 🔀 Merge Log

| Entry | Status |
| :--- | :---: |
| Phase 61–65 Merged & `🔒 Locked` | `[x]` |
| WP66-B merged to `phase/66-ai-search` | `[ ]` |
| WP66-A merged to `phase/66-ai-search` | `[ ]` |
| WP70-A merged to `phase/66-ai-search` | `[ ]` |
| WP75-C merged to `phase/66-ai-search` | `[ ]` |
| `phase/66-ai-search` merged to `main` | `[ ]` |
| Phase 66–75 & Wave 3 `🔒 Locked` in MASTER_ROADMAP | `[ ]` |

---

## 🔭 Next Sprint Preview

**Sprint 21 — Phase 76–85: Personal Local Database & Security Engine (Wave 4 Start)**

| Field | Value |
| :--- | :--- |
| **Phase** | Phase 76–85 |
| **Focus** | Local Database (Isar/SQLite), AES-256 local encryption, Secure Storage |
| **Primary Roles** | Core Platform Engineer & Technical Lead |
| **Branch** | `phase/76-local-database` *(belum dibuat)* |
| **Waiting for** | ✅ Phase 66–75 & Wave 3 `🔒 Locked` |
