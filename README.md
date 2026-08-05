# Vysera - Modular Productivity System

Vysera adalah **Personal AI Workspace & Second Brain** — sistem produktivitas modular yang menghubungkan ruang kerja (*Spaces*), tugas (*Tasks*), catatan (*Notes*), kalender (*Calendar*), berkas (*Files*), dan asisten AI (*AI Assistant*) dalam satu alur terpadu. Proyek berjalan **offline-first**, **local data ownership**, **BYO API Key**, **non-SaaS**, dan **non-multi-user**.

## 📚 Dokumen Fondasi (Single Source of Truth)

| Dokumen | Fungsi | Status |
| :--- | :--- | :--- |
| [MASTER_ROADMAP.md](MASTER_ROADMAP.md) | Single Source of Truth progres & phase (Phase 1–170) | `v1.4` |
| [EXECUTION_PLAN.md](EXECUTION_PLAN.md) | Single Source of Truth workflow eksekusi multi-agent | `v2.1` |
| [docs/](docs/) | Laporan implementasi per phase (rekam jejak teknis) | Aktif |

> **PRD**: Spesifikasi produk & UX flow berada pada referensi konseptual (`Stitch/Archive_all/`). Seluruh keputusan arsitektur & fase mengacu pada `MASTER_ROADMAP.md`; seluruh tata cara eksekusi mengacu pada `EXECUTION_PLAN.md`.

## 🚀 Versi Web (Clean Architecture & Flutter Ready)

Dokumentasi fondasi arsitektur Web, Design System v1.0, dan petunjuk pengembangan dapat dilihat di:

- 📖 [Web Architecture Documentation](web/README.md)
- 🎨 [Design System Audit v1.0](docs/Vysera_Design_System_Audit_Phase5.1.md)

## 🗺️ Roadmap & Execution

- 📋 [Master Roadmap (Phase 1–170)](MASTER_ROADMAP.md)
- 🔄 [Execution Plan (Workflow Multi-Agent)](EXECUTION_PLAN.md)
- 📦 Laporan per phase: `docs/PHASE*.md`

## 🛠️ Pengembangan

```bash
# Dapatkan dependencies
flutter pub get

# Analisis statis (quality gate)
flutter analyze

# Jalankan test
flutter test

# Jalankan aplikasi
flutter run
```

> Seluruh perubahan wajib memenuhi *Quality Gate* & *Definition of Done* sesuai `EXECUTION_PLAN.md v2.1`.
