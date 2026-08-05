# ACTIVE SPRINT BOARD VYSERA

> **Governance Standard**: `EXECUTION_PLAN.md v2.1` & `MASTER_IMPLEMENTATION_PLAN.md`  
> **Update Frequency**: Setiap kali status WP berubah atau ada keputusan baru.  
> **Dikelola oleh**: Independent Feature Engineer (harian) & Technical Lead (approval & lock).

---

## 📌 Sprint Metadata

| Field | Value |
| :--- | :--- |
| **Sprint** | Sprint 11 |
| **Phase** | Phase 29–30 — Global Search Indexer & Web Parity Lock |
| **Sprint Owner** | Technical Lead |
| **Current Branch** | `phase/29-global-search` |
| **Target Branch** | `main` |
| **Start Date** | 2026-08-06 |
| **Target Finish** | TBD |
| **Priority** | 🔴 High |
| **Risk** | Low — Multi-source Search Matcher Engine terisolasi |

---

## 🎯 Sprint Objective

Mesin pencarian global lintas seluruh modul (Notes, Tasks, Files, Spaces, Calendar) dan penguncian keseluruhan Wave 1 (`🔒 Locked`).

---

## 📋 Work Package Status

| WP ID | Deliverable | Assigned Role | Status | Dependency |
| :--- | :--- | :--- | :---: | :--- |
| **WP29-B** | `GlobalSearchIndexer`, multi-source matcher engine, debounce stream provider | Core Platform Engineer | `[ ] Planned` | Phase 26–28 `🔒 Locked` |
| **WP29-A** | Global Search UI Dialog, Filter Chip (by type/space/date), Search Result Tile | Flutter Feature Engineer | `[ ] Planned` | WP29-B Done |
| **WP30-C** | Full regression test, parity audit vs Web MVP, `MASTER_ROADMAP.md` progress update | Independent Feature Engineer + Technical Lead | `[ ] Waiting` | WP29-A & WP29-B Done |

> **Merge Sequence**: WP29-B ➔ WP29-A ➔ WP30-C

---

## 📦 Deliverables Checklist

- [ ] `flutter analyze` → 0 Errors, 0 Warnings
- [ ] `flutter test` → All tests passed
- [ ] Implementation Report (`docs/PHASE29_REPORT.md`) created
- [ ] WP29-B merged to `phase/29-global-search`
- [ ] WP29-A merged to `phase/29-global-search`
- [ ] WP30-C merged to `phase/29-global-search`
- [ ] `phase/29-global-search` merged to `main`
- [ ] `MASTER_ROADMAP.md` updated → Phase 29–30 `[x] Completed 🔒` (Wave 1 Complete)
- [ ] `ACTIVE_SPRINT.md` rotated to Sprint 12 (Wave 2)

---

## 🔍 Code Review Status

| Role | Status | Notes |
| :--- | :---: | :--- |
| **Flutter Feature Engineer** | `⏳ Pending` | Menunggu WP29-A selesai |
| **Core Platform Engineer** | `⏳ Pending` | Menunggu WP29-B selesai |
| **Independent Feature Engineer** | `⏳ Pending` | Menunggu WP30-C selesai |
| **Technical Lead** | `⏳ Waiting` | Final approval sebelum Wave 1 di-lock |

---

## 🚧 Blockers & Impediments

*Tidak ada blocker aktif saat ini.*

---

## 📝 Sprint Notes & Decision Log

| Timestamp | Decision |
| :--- | :--- |
| 2026-08-05 | Phase 26–28 `🔒 Locked` — Sprint 10 Selesai |
| 2026-08-05 | Sprint 11 (Phase 29–30 Global Search & Wave 1 Lock) Resmi Dimulai |

---

## 🔀 Merge Log

| Entry | Status |
| :--- | :---: |
| Phase 26–28 Merged & `🔒 Locked` | `[x]` |
| WP29-B merged to `phase/29-global-search` | `[ ]` |
| WP29-A merged to `phase/29-global-search` | `[ ]` |
| WP30-C merged to `phase/29-global-search` | `[ ]` |
| `phase/29-global-search` merged to `main` | `[ ]` |
| Phase 29–30 `🔒 Locked` in MASTER_ROADMAP | `[ ]` |

---

## 🔭 Next Sprint Preview

**Sprint 12 — Phase 31–34: AI Core Foundation & BYO LLM Adapters (Wave 2)**

| Field | Value |
| :--- | :--- |
| **Phase** | Phase 31–34 |
| **Focus** | AI BYO LLM Provider Adapters (OpenAI, Anthropic, Gemini, Ollama Local), AI Assistant GUI |
| **Primary Roles** | Core Platform Engineer & Flutter Feature Engineer |
| **Branch** | `phase/31-ai-adapters` *(belum dibuat)* |
| **Waiting for** | ✅ Wave 1 (Phase 29–30) `🔒 Locked` |
