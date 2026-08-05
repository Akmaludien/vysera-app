# ACTIVE SPRINT BOARD VYSERA

> **Governance Standard**: `EXECUTION_PLAN.md v2.1` & `MASTER_IMPLEMENTATION_PLAN.md`  
> **Update Frequency**: Setiap kali status WP berubah atau ada keputusan baru.  
> **Dikelola oleh**: Independent Feature Engineer (harian) & Technical Lead (approval & lock).

---

## 📌 Sprint Metadata

| Field | Value |
| :--- | :--- |
| **Sprint** | Sprint 12 |
| **Phase** | Phase 31–34 — BYO LLM Provider Adapters (Wave 2) |
| **Sprint Owner** | Technical Lead |
| **Current Branch** | `phase/31-ai-adapters` |
| **Target Branch** | `main` |
| **Start Date** | 2026-08-06 |
| **Target Finish** | TBD |
| **Priority** | 🔴 High |
| **Risk** | Medium — Provider API key security & adapter interface stability |

---

## 🎯 Sprint Objective

Abstraksi provider LLM menggunakan API Key pribadi pengguna (OpenAI, Anthropic, Gemini, Ollama Local) tanpa cloud server intermediate.

---

## 📋 Work Package Status

| WP ID | Deliverable | Assigned Role | Status | Dependency |
| :--- | :--- | :--- | :---: | :--- |
| **WP31-B** | `AIProviderAdapter` contract & adapters (OpenAI, Anthropic, Gemini, Ollama) | Core Platform Engineer | `[ ] Planned` | Wave 1 (Phase 30) `🔒 Locked` |
| **WP31-A** | AI Chat UI, Provider Selection Tile, API Key Input Form | Flutter Feature Engineer | `[ ] Planned` | WP31-B Done |
| **WP31-C** | Security audit BYO Key, `AI_ARCHITECTURE.md`, `PHASE31_REPORT.md` | Independent Feature Engineer | `[ ] Waiting` | WP31-A & WP31-B Done |

> **Merge Sequence**: WP31-B ➔ WP31-A ➔ WP31-C

---

## 📦 Deliverables Checklist

- [ ] `flutter analyze` → 0 Errors, 0 Warnings
- [ ] `flutter test` → All tests passed
- [ ] Implementation Report (`docs/PHASE31_REPORT.md`) created
- [ ] WP31-B merged to `phase/31-ai-adapters`
- [ ] WP31-A merged to `phase/31-ai-adapters`
- [ ] WP31-C merged to `phase/31-ai-adapters`
- [ ] `phase/31-ai-adapters` merged to `main`
- [ ] `MASTER_ROADMAP.md` updated → Phase 31–34 `[x] Completed 🔒`
- [ ] `ACTIVE_SPRINT.md` rotated to Sprint 13

---

## 🔍 Code Review Status

| Role | Status | Notes |
| :--- | :---: | :--- |
| **Flutter Feature Engineer** | `⏳ Pending` | Menunggu WP31-A selesai |
| **Core Platform Engineer** | `⏳ Pending` | Menunggu WP31-B selesai |
| **Independent Feature Engineer** | `⏳ Pending` | Menunggu WP31-C selesai |
| **Technical Lead** | `⏳ Waiting` | Final approval sebelum Phase 31–34 di-lock |

---

## 🚧 Blockers & Impediments

*Tidak ada blocker aktif saat ini.*

---

## 📝 Sprint Notes & Decision Log

| Timestamp | Decision |
| :--- | :--- |
| 2026-08-05 | Wave 1 (Phase 1–30 Web Foundation) Resmi `🔒 Locked` — Sprint 11 Selesai |
| 2026-08-05 | Sprint 12 (Wave 2: Phase 31–34 AI Core & BYO LLM Adapters) Resmi Dimulai |

---

## 🔀 Merge Log

| Entry | Status |
| :--- | :---: |
| Wave 1 (Phase 1–30) Merged & `🔒 Locked` | `[x]` |
| WP31-B merged to `phase/31-ai-adapters` | `[ ]` |
| WP31-A merged to `phase/31-ai-adapters` | `[ ]` |
| WP31-C merged to `phase/31-ai-adapters` | `[ ]` |
| `phase/31-ai-adapters` merged to `main` | `[ ]` |
| Phase 31–34 `🔒 Locked` in MASTER_ROADMAP | `[ ]` |

---

## 🔭 Next Sprint Preview

**Sprint 13 — Phase 35–38: Streaming UI & Prompt Templates Engine**

| Field | Value |
| :--- | :--- |
| **Phase** | Phase 35–38 |
| **Focus** | Streaming response UI, token counter, Prompt Templates Engine, Context Injector |
| **Primary Roles** | Flutter Feature Engineer & Core Platform Engineer |
| **Branch** | `phase/35-ai-streaming` *(belum dibuat)* |
| **Waiting for** | ✅ Phase 31–34 `🔒 Locked` |
