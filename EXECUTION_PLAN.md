# EXECUTION PLAN VYSERA (Execution Roadmap — Multi-Agent SOP)

> **Document Version**: v2.1  \
> **Single Source of Truth**: Standard Operating Procedure (SOP) Workflow & Eksekusi Kolaborasi Multi-Agent  \
> **Karakter Proyek**: Personal AI Workspace & Second Brain (Solo User, Offline-First, Local Ownership, BYO Key, Non-SaaS, Non-Multi-User)  \
> **Prinsip Refactor**: Fokus pada peningkatan *execution strategy* — tidak mengubah scope produk maupun penomoran Phase 1–170.

---

## 📌 1. Tujuan EXECUTION_PLAN.md

`EXECUTION_PLAN.md` adalah **Dokumen SOP Resmi** yang mengatur tata cara eksekusi multi-agent: workflow standar, pembagian peran permanen, pembagian Work Package berbasis file ownership, merge strategy, quality gate, dan Definition of Done.

### Tujuan Utama:
1. **Standarisasi Alur Eksekusi**: Menjamin seluruh agen bekerja dalam satu alur kerja 8-langkah yang seragam, terprediksi, dan dapat diverifikasi.
2. **Pencegahan Conflict & Redundancy**: Menghindari *merge conflict* dan duplikasi kode melalui **permanent role ownership** dan Work Package yang dipotong **berdasarkan batas file**.
3. **Penjagaan Kualitas**: Setiap kode wajib lolos *quality gate* (static analysis, automated test, backward compatibility, dokumentasi).
4. **Penjagaan Karakter Produk**: Seluruh agen wajib mematuhi batas scope Vysera (Personal Workspace, Offline-First, BYO Key, Non-SaaS, Non-Multi-User).

---

## 🔗 2. Hubungan dengan MASTER_ROADMAP.md dan PRD

Dokumen ini melengkapi dokumen utama proyek dan membentuk hirarki acuan berikut:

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
|      EXECUTION_PLAN.md (Single Source of Truth Execution Workflow)    |
|   Mengatur: 8-Langkah Workflow, Role Ownership, WP, Merge, QA, DoD    |
+-----------------------------------------------------------------------+
```

### Tabel Perbandingan Peran Dokumen:

| Dokumen | Peran & Tanggung Jawab Utama | Sifat & Perubahan |
| :--- | :--- | :--- |
| **PRD** | Kebutuhan fungsional produk, mockups visual, spesifikasi detail tiap modul. | Referensi konseptual jangka panjang. |
| `MASTER_ROADMAP.md` | **Single Source of Truth** evolusi kapabilitas (Phase 1–170), progress, penguncian status phase (`🔒 Locked`). | Diperbarui **hanya oleh Technical Lead** saat Phase selesai & di-approve. |
| `EXECUTION_PLAN.md` | **Single Source of Truth** prosedur teknis multi-agent: workflow, role ownership, WP, merge strategy, quality gate, DoD. | Panduan operasional harian; diperbarui oleh Documentation & QA role. |

> ℹ️ **Tidak ada perubahan** pada scope produk, kelompok phase, maupun penomoran Phase 1–170. Dokumen ini hanya memutakhirkan *cara* eksekusi.

---

## 🤖 3. Struktur Tim AI Agent — Permanent Ownership Roles

Tim AI dibagi menjadi **5 peran permanen** (tidak berubah per-phase). Setiap peran memiliki *permanent ownership* atas sekelompok direktori/file tertentu; ini adalah fondasi utama untuk meminimalkan *merge conflict*. Peran bersifat **generik** (tidak terikat pada model AI tertentu); pemetaan ke agen/model konkret dikelola oleh Technical Lead saat sprint.

| Role | Peran Utama | Permanent Ownership (Utama) | Coding |
| :--- | :--- | :--- | :---: |
| **Technical Lead** | Product Architect, Sprint Planner, Code Reviewer, Merge Orchestrator, Phase Approver | `lib/core/contracts/` (desain kontrak), `MASTER_ROADMAP.md`, keputusan arsitektur lintas-modul | ❌ Non-coding (review only) |
| **Flutter Feature Engineer** | UI Components, Screens, Widgets, Riverpod Feature State | `lib/features/**`, `lib/presentation/**`, `test/features/**` | ✅ |
| **Core Platform Engineer** | Core Domain, AI Engine, Local DB, Plugin Runtime, IPC Bus, Settings/Search Core | `lib/core/**` (kecuali `contracts/`), `test/core/**` | ✅ |
| **Shared Component Engineer** | Shared UI primitives & shared utilities | `lib/shared/**`, `test/shared/**` | ✅ |
| **Independent Feature Engineer** | Dokumentasi, QA, arsitektur audit, model/feature pendukung mandiri | `docs/**`, `Documentation/**`, `test/support/**`, `lib/features/settings/models` & `widgets` (independen) | ✅ (independen) |

> [!IMPORTANT]
> **Permanent Ownership ≠ Exclusive Ownership.** Agen lain diizinkan menyentuh file di luar domain utamanya **hanya jika** file tersebut menjadi *dependency* Work Package-nya, dengan wajib mematuhi Merge Strategy (Bagian 11). Yang **DILARANG** adalah dua agen mengedit file yang sama secara paralel dalam satu waktu.

---

## 📋 4. Tanggung Jawab Permanen Masing-Masing Role

### 1. Technical Lead — Non-Coding
- Merancang arsitektur makro & kontrak interface bersama (`lib/core/contracts/`).
- Menerjemahkan Phase pada `MASTER_ROADMAP.md` menjadi Work Packages (WP) atomic.
- Menyusun prompt presisi untuk tiap role; memutuskan urutan merge.
- Melakukan code review, approve/reject WP & Phase, mengunci roadmap.

### 2. Flutter Feature Engineer
- Membangun UI Page, Widget, Form, Modal, Animasi sesuai M3 Design System.
- Mengelola Riverpod state tingkat fitur; menulis widget/feature test di `test/features/`.
- Menjamin responsivitas Desktop & Mobile.

### 3. Core Platform Engineer
- Membangun logika inti di `lib/core/` (domain, data, AI, DB, plugin, IPC, settings/search core).
- Menjamin Offline-First, thread-safe, BYO Key compliant, Clean Architecture.
- Menulis core unit/integration test di `test/core/`.

### 4. Shared Component Engineer (co-owner)
- Membangun shared UI primitives (`lib/shared/widgets`, `layouts`, `navigation`, `feedback`, `dialogs`) dan shared utils.
- Menjamin shared components bebas dependency fitur (tidak mengimpor `lib/features/`).

### 5. Independent Feature Engineer
- Memelihara dokumen (`docs/`, `Documentation/`), audit kepatuhan arsitektur, QA checklist.
- Membangun model/komponen pendukung yang **mandiri** (tidak bergantung pada fitur lain) — contoh nyata: model & widget settings independen pada WP22-C.

---

## 🎯 5. AI Agent Decision Matrix (Berbasis Role Permanen)

| Jenis Pekerjaan / Kategori Task | Role Utama | Role Pendukung | Batas Direktori Utama |
| :--- | :--- | :--- | :--- |
| Flutter UI / Widgets | Flutter Feature Engineer | Shared Component Engineer | `lib/features/`, `lib/presentation/` |
| Feature Development (state, screen) | Flutter Feature Engineer | Core Platform Engineer | `lib/features/` |
| AI Runtime Engine | Core Platform Engineer | Independent Feature Engineer | `lib/core/ai/` |
| Plugin Runtime | Core Platform Engineer | Independent Feature Engineer | `lib/core/plugins/`, `lib/core/hermes/` |
| Shared UI Primitives | Shared Component Engineer | Flutter Feature Engineer | `lib/shared/` |
| Settings/Search Core | Core Platform Engineer | Independent Feature Engineer | `lib/core/settings/`, `lib/core/search/` |
| Sprint & Task Planning | Technical Lead | Independent Feature Engineer | `EXECUTION_PLAN.md`, `MASTER_ROADMAP.md` |
| Roadmap Management | Technical Lead | — | `MASTER_ROADMAP.md` |
| Documentation Maintenance | Independent Feature Engineer | Technical Lead | `docs/`, `Documentation/` |
| QA & Compliance Audit | Independent Feature Engineer | Technical Lead | seluruh repo (read-only audit) |
| Architecture Review | Technical Lead | Independent Feature Engineer | `lib/core/contracts/` |
| Refactor Algoritma Kompleks | Core Platform Engineer | Independent Feature Engineer | `lib/core/` |
| Performance Optimization | Core Platform Engineer | Independent Feature Engineer | `lib/core/`, `lib/shared/` |
| Deep Bug Investigation | Core Platform Engineer | Independent Feature Engineer | sesuai lokasi bug |
| Release Audit | Independent Feature Engineer | Technical Lead | seluruh repo |

---

## 📁 6. File Ownership & Dependency Mapping (Permanent)

> **Prinsip**: *Primary Owner* menentukan siapa yang **paling berwenang** mengubah sebuah file. Agen lain hanya boleh menyentuh file milik domain lain jika file tersebut menjadi *dependency* WP-nya dan tidak ada agen lain yang sedang mengerjakannya secara paralel.

### 6.1 Ownership Map (Berdasarkan Struktur Repo Aktual)

```
Vysera Root/
├── lib/
│   ├── main.dart / app.dart                --> Technical Lead (Review Only)
│   ├── core/
│   │   ├── contracts/                      --> Technical Lead (Interface Contract Design)
│   │   ├── ai/                             --> Core Platform Engineer
│   │   ├── data/                           --> Core Platform Engineer
│   │   ├── domain/                         --> Core Platform Engineer
│   │   ├── hermes/                         --> Core Platform Engineer
│   │   ├── plugins/                        --> Core Platform Engineer
│   │   ├── router/                         --> Flutter Feature Engineer
│   │   ├── services/                       --> Core Platform Engineer
│   │   ├── settings/                       --> Core Platform Engineer (WP22-B)
│   │   ├── state/                          --> Core Platform Engineer (providers inti)
│   │   ├── storage/                        --> Core Platform Engineer
│   │   ├── theme/                          --> Shared Component Engineer
│   │   ├── utils/                          --> Shared Component Engineer
│   │   └── widgets/                        --> Shared Component Engineer
│   ├── features/
│   │   ├── <feature>/screens/              --> Flutter Feature Engineer
│   │   ├── <feature>/widgets/              --> Flutter Feature Engineer
│   │   ├── <feature>/providers/            --> Flutter Feature Engineer
│   │   ├── <feature>/models/               --> Flutter Feature Engineer (atau Independent Feature Engineer bila mandiri)
│   │   └── <feature>/engine/               --> Flutter Feature Engineer + Core Platform Engineer (co-owner)
│   ├── presentation/                       --> Flutter Feature Engineer
│   └── shared/
│       ├── widgets/ layouts/ navigation/   --> Shared Component Engineer
│       ├── feedback/ dialogs/ animations/  --> Shared Component Engineer
│       └── utils/                          --> Shared Component Engineer
├── test/
│   ├── features/                           --> Flutter Feature Engineer
│   ├── core/                               --> Core Platform Engineer
│   ├── shared/                             --> Shared Component Engineer
│   └── support/                            --> Independent Feature Engineer
├── docs/ & Documentation/ & *.md           --> Independent Feature Engineer
└── MASTER_ROADMAP.md                       --> EXCLUSIVE: Technical Lead
```

### 6.2 Dependency Rules (Tetap, Dipertegas)

| Dependency | Arah | Aturan |
| :--- | :--- | :--- |
| `lib/features/**` → `lib/core/contracts/` | Wajib | Feature layer **hanya** bergantung pada kontrak interface, bukan implementasi konkret. |
| `lib/core/**` → `lib/core/contracts/` | Wajib | Core mengimplementasikan kontrak. |
| `lib/features/**` → `lib/core/**` (konkret) | ❌ Dilarang | Wajib lewat Riverpod Provider / DI abstraction. |
| `lib/shared/**` → `lib/features/**` | ❌ Dilarang | Shared components bebas dependency fitur. |
| `test/**` → mengikuti pemilik direktori sumber | Wajib | Test fitur = Feature Engineer; test core = Core Engineer. |

---

## 📦 7. Pembagian Work Package (WP) Berdasarkan Ownership File

> [!IMPORTANT]
> **Aturan Wajib Phase 22+**: Seluruh phase setelah Phase 21 (Phase 22–170) **WAJIB** menggunakan sistem Work Package (WP). Setiap WP dipotong **berdasarkan batas file ownership** agar agen dapat bekerja paralel tanpa *merge conflict*.

### 7.1 Format Penamaan WP
`WP<PhaseID>-<Letter>: <Role> — <Description>`  \
*Contoh*: `WP22-B: Core Platform Engineer — Settings Core Module`.

### 7.2 Aturan Pemotongan WP Berdasarkan Ownership
1. **Satu WP = satu domain ownership utama** (Feature / Core / Shared / Docs).
2. **WP paralel hanya boleh berjalan bila tidak ada irisan file** antara dua WP.
3. **Kontrak interface** (`lib/core/contracts/`) dibuat **paling awal** oleh Technical Lead sebagai prasyarat semua WP.
4. **WP Core mendahului WP Feature** dalam urutan dependensi; WP Docs/QA berjalan paling akhir (setelah WP lain selesai).
5. Bila satu phase memiliki banyak fitur, alokasikan **satu WP per fitur** (misal WP23-A: Notes UI, WP23-B: Notes Core) — bukan satu WP raksasa.

### 7.3 Contoh Nyata: Phase 22 (Settings Module)

| WP | Role | File Scope (Ownership) | Deliverable | Dependency |
| :--- | :--- | :--- | :--- | :--- |
| **WP22-A** | Flutter Feature Engineer | `lib/features/settings/screens/`, `providers/` | Settings Screen & Riverpod state | Interface Contract |
| **WP22-B** | Core Platform Engineer | `lib/core/settings/**`, `test/core/settings/**` | Settings Core (domain/data/usecase) | Interface Contract |
| **WP22-C** | Independent Feature Engineer | `lib/features/settings/models/`, `widgets/`, `docs/**` | Model & widget settings pendukung + QA/docs | WP22-A & WP22-B |
| **WP22-D** | Technical Lead | Review-only | Final review, approval, phase lock | WP22-A/B/C |

> ✅ **Tidak ada irisan file** antar WP: A → screens/providers, B → core/settings, C → models/widgets/docs. Inilah kunci paralelisasi aman.

---

## 🔄 8. Workflow Standar Eksekusi (8 Langkah)

Seluruh phase wajib mengikuti **workflow 8-langkah** berikut. Setiap langkah memiliki *role penanggung jawab*, *artefak keluaran*, dan *gate* yang harus dipenuhi sebelum lanjut.

```mermaid
flowchart TD
    A[1. PLANNING<br/>Technical Lead] --> B[2. DEPENDENCY ANALYSIS<br/>Technical Lead + Core Engineer]
    B --> C[3. WORK PACKAGE BREAKDOWN<br/>Technical Lead]
    C --> D[4. PARALLEL DEVELOPMENT<br/>Feature / Core / Shared / Docs]
    D --> E[5. INTEGRATION<br/>Technical Lead orchestrates merge order]
    E --> F[6. VERIFICATION<br/>Independent Feature Engineer QA]
    F --> G{7. REVIEW<br/>Technical Lead}
    G -- Approve --> H[8. PHASE LOCK<br/>MASTER_ROADMAP.md]
    G -- Reject --> D
```

### 8.1 Rincian 8 Langkah

| # | Langkah | Role Penanggung Jawab | Artefak Keluaran | Gate |
| :---: | :--- | :--- | :--- | :--- |
| 1 | **Planning** | Technical Lead | Analisis Phase → daftar capability target | Scope fase disetujui |
| 2 | **Dependency Analysis** | Technical Lead + Core Platform Engineer | Peta dependency antar-modul, identifikasi kontrak interface | Semua kontrak teridentifikasi |
| 3 | **Work Package Breakdown** | Technical Lead | Daftar WP (lettered) + file scope per WP | Tidak ada irisan file antar WP |
| 4 | **Parallel Development** | Feature / Core / Shared / Docs roles | Implementasi WP sesuai ownership | Masing-masing WP lolos quality gate lokal |
| 5 | **Integration** | Technical Lead (merge orchestrator) | Kode ter-merge dengan urutan: Contracts → Core → Shared → Feature → Docs | Tidak ada konflik merge |
| 6 | **Verification** | Independent Feature Engineer | `flutter analyze` + `flutter test` + audit ownership | 0 error, 0 warning, test pass |
| 7 | **Review** | Technical Lead | Keputusan Approve / Reject per WP & per Phase | DoD terpenuhi |
| 8 | **Phase Lock** | Technical Lead | `MASTER_ROADMAP.md` → `[x] Completed 🔒` | Semua WP DONE + audit lulus |

> [!NOTE]
> **Langkah 4 (Parallel Development)** adalah satu-satunya langkah yang berjalan paralel. Langkah 1–3 bersifat sekuensial (dilakukan Technical Lead sebelum agen lain mulai), dan langkah 5–8 bersifat sekuensial (integrasi & penutupan). Ini mencegah konflik struktural sejak awal.

---

## 💬 9. Aturan Komunikasi Antar Agent

1. **Handoff Berbasis Artifact**: Setiap WP wajib menyajikan *implementation report* (`.md`) berisi:
   - Daftar file yang ditambahkan/diubah.
   - Hasil `flutter analyze`.
   - Hasil unit/widget test.
   - Konfirmasi tidak ada irisan file dengan WP lain.
2. **Larangan Asumsi API**: Agen DILARANG menebak struktur method/class milik role lain. Selalu gunakan kontrak interface di `lib/core/contracts/`.
3. **Escalation Protocol**: Jika terjadi *breaking change* atau hambatan arsitektur, agen **menghentikan pengerjaan** dan meminta Technical Lead memperbarui kontrak interface terlebih dahulu.
4. **Ownership Check-in**: Sebelum mulai mengerjakan WP, agen wajib memeriksa bahwa tidak ada agen lain yang sedang mengerjakan file dalam lingkupnya (dicek melalui status WP di dokumen plan).

---

## ✍️ 10. Prompt Guideline per Role

### 🔹 Flutter Feature Engineer
```text
Kamu adalah Flutter Feature Engineer.
Tugasmu: Eksekusi [WPXX-A: Nama Work Package].
Primary Ownership: `lib/features/**`, `lib/presentation/**`, `test/features/**`.
Persyaratan:
1. Gunakan M3 Design System & Riverpod State Management.
2. Pastikan UI mendukung Desktop & Mobile.
3. Selalu rujuk kontrak interface di `lib/core/contracts/`; JANGAN mengakses implementasi konkret `lib/core/**` secara langsung.
4. Jalankan `flutter analyze` dan pastikan 0 error sebelum melaporkan selesai.
```

### 🔹 Core Platform Engineer
```text
Kamu adalah Core Platform Engineer.
Tugasmu: Eksekusi [WPXX-B: Nama Work Package].
Primary Ownership: `lib/core/**` (kecuali `contracts/`), `test/core/**`.
Persyaratan:
1. Pastikan arsitektur Offline-First, thread-safe, dan BYO Key compliant.
2. Terapkan Clean Architecture & Repository Pattern.
3. DILARANG menyentuh UI layer di `lib/features/**` secara langsung.
4. Sertakan unit test di `test/core/**`.
```

### 🔹 Shared Component Engineer
```text
Kamu adalah Shared Component Engineer.
Tugasmu: Eksekusi [WPXX-C: Nama Work Package Shared].
Primary Ownership: `lib/shared/**`, `test/shared/**`.
Persyaratan:
1. Shared components TIDAK boleh mengimpor `lib/features/**`.
2. Pastikan komponen reusable, tidak punya state bisnis, dan mengikuti design token.
3. Jalankan `flutter analyze` dan test sebelum selesai.
```

### 🔹 Independent Feature Engineer
```text
Kamu adalah Independent Feature Engineer.
Tugasmu: Eksekusi [WPXX-C/D: Audit, Dokumentasi, atau Komponen Independen].
Primary Ownership: `docs/**`, `Documentation/**`, `test/support/**`, dan model/widget mandiri.
Persyaratan:
1. Verifikasi tidak ada konflik parallel edits pada Primary Ownership.
2. Periksa kepatuhan prinsip Vysera (Personal Workspace, Solo User, Offline-First, Non-SaaS).
3. Perbarui dokumen dan jalankan verifikasi `flutter analyze` & test suite.
```

---

## 🔀 11. Merge Strategy dan Dependency Rules

### 11.1 Order of Merging (Hirarki Integrasi — Wajib)
Technical Lead mengatur urutan merge **tetap** sebagai berikut untuk meminimalkan konflik:

| Urutan | Layer | Role | Catatan |
| :---: | :--- | :--- | :--- |
| 1 | **Interface Contracts** (`lib/core/contracts/`) | Technical Lead | Disetujui pertama; semua WP mengacu pada ini. |
| 2 | **Core Platform** (`lib/core/**`) | Core Platform Engineer | Di-merge kedua; feature bergantung pada ini. |
| 3 | **Shared Components** (`lib/shared/**`) | Shared Component Engineer | Di-merge ketiga; dipakai feature. |
| 4 | **Feature UI** (`lib/features/**`) | Flutter Feature Engineer | Di-merge keempat; konsumen dari core+shared. |
| 5 | **Docs & QA** (`docs/**`, `Documentation/**`) | Independent Feature Engineer | Di-merge terakhir; tidak memengaruhi runtime. |

### 11.2 Aturan Merge
1. **WP Isolation**: Setiap WP dikerjakan terisolasi; tidak ada merge sebagian di tengah paralel development.
2. **Merge Window**: Integration (Langkah 5) hanya dibuka setelah semua WP paralel dinyatakan DONE oleh masing-masing role.
3. **No Concurrent Edits**: Dua agen dilarang mengedit file yang sama dalam satu waktu. Jika terpaksa (dependency), wajib sequential handoff.
4. **Conflict Escalation**: Konflik merge diselesaikan oleh Technical Lead, bukan oleh agen pengembang, untuk menjaga konsistensi arsitektur.

### 11.3 Dependency Rules (Ringkas)
- `Features` → `Core Contracts` (wajib lewat kontrak/DI, bukan implementasi konkret).
- `Core` → mengimplementasikan `Core Contracts`.
- `Shared` → bebas dependency fitur.
- `Docs/QA` → read-only terhadap kode (hanya audit).

---

## ✅ 12. Definition of Ready (DoR) & Definition of Done (DoD)

### 12.0 Definition of Ready (DoR) — WP siap dikerjakan
Sebuah Work Package hanya boleh **mulai dikerjakan** (memasuki Langkah 4: Parallel Development) bila seluruh kondisi berikut terpenuhi:

- [ ] **Kontrak interface** yang menjadi dependency WP sudah di-commit di `lib/core/contracts/` oleh Technical Lead.
- [ ] **File scope** WP sudah didefinisikan eksplisit (daftar direktori/file) dan **tidak ada irisan** dengan WP lain dalam phase yang sama.
- [ ] **Dependency analysis** (Langkah 2) selesai: seluruh dependensi antar-WP teridentifikasi dan tidak ada dependensi melingkar.
- [ ] **Kriteria sukses** WP ditulis dalam bentuk terukur (deliverable + acceptance check).
- [ ] **Estimasi kapasitas** sesuai *Sprint Capacity Guideline* (Bagian 14) — WP tidak melebihi kapasitas satu sprint.
- [ ] **Risk assessment** awal dilakukan (lihat *Risk Classification*, Bagian 15); WP berisiko tinggi wajib mendapat review Technical Lead sebelum mulai.
- [ ] Role penanggung jawab sudah ditunjuk dan menyatakan siap.

### 12.1 DoD Work Package (WP)
- [ ] 100% spesifikasi WP terimplementasi sesuai target deliverable.
- [ ] Perubahan file mematuhi *Permanent Ownership* tanpa parallel edit conflict.
- [ ] `flutter analyze` 0 Error & 0 Warning baru.
- [ ] Unit/Widget test khusus WP dibuat dan 100% Pass.
- [ ] *Implementation report* (`.md`) dibuat berisi daftar file, hasil analyze, hasil test.

### 12.2 DoD Phase (Phase Lock)
- [ ] Seluruh WP dalam phase (misal WP22-A/B/C/D) berstatus **DONE**.
- [ ] Integration Test antar-WP lulus tanpa regresi.
- [ ] Independent Feature Engineer menyetujui audit kepatuhan arsitektur & dokumentasi.
- [ ] Technical Lead menyetujui integrasi akhir dan memperbarui `MASTER_ROADMAP.md` → `[x] Completed 🔒`.

---

## 🛡️ 13. Quality Gate

Sebelum kode disetujui, wajib melewati **4 Pilar Quality Gate**:

1. **Static Analysis**: `flutter analyze` → 0 Error & 0 Warning baru.
2. **Automated Testing**: Unit & Widget test 100% Pass; tidak ada regresi pada test existing.
3. **Backward Compatibility**: Migrasi DB lokal & serialisasi data tidak merusak data pengguna existing; API publik tidak berubah tanpa persetujuan Technical Lead.
4. **Documentation Standards**: Seluruh public class & method memiliki inline doc comment (`///`); perubahan terdokumentasi di report.

> **Gate Tambahan (WP22+)**: Tidak ada file yang diubah oleh dua WP berbeda dalam satu phase (verified oleh Independent Feature Engineer saat audit).

---

## ⏱️ 14. Sprint Capacity Guideline

Panduan kapasitas ini menjaga agar tiap sprint dapat diselesaikan dalam satu siklus tanpa *overload* agen dan tanpa menurunkan kualitas.

### 14.1 Prinsip Kapasitas
- **Satu fase = satu sprint** (kecuali fase besar yang dipecah Technical Lead menjadi beberapa sprint).
- **Satu role mengerjakan maksimal 2 WP paralel per sprint** — lebih dari itu berisiko *context switching* dan penurunan kualitas.
- **Satu WP idealnya selesai dalam 1–3 hari kerja agen**; WP yang diperkirakan >5 hari wajib dipecah menjadi sub-WP.

### 14.2 Estimasi Berdasarkan Jenis Perubahan

| Jenis Perubahan | Estimasi | Contoh |
| :--- | :---: | :--- |
| Dokumentasi / audit / checklist | 0.5–1 hari | WP22-C (QA & docs) |
| Core module (domain + data + usecase) | 2–3 hari | WP22-B (Settings Core) |
| Feature UI (screen + provider + widget) | 2–3 hari | WP22-A (Settings Screen) |
| Shared component | 1–2 hari | Shared primitives baru |
| Integrasi lintas-modul | 1–2 hari | Wiring core ↔ feature |

### 14.3 Aturan Penyesuaian
- Jika kapasitas sprint tidak mencukupi, Technical Lead **memindahkan WP** ke sprint berikutnya (tidak menambah beban sprint berjalan).
- Setiap role wajib melaporkan *remaining work* saat Integration (Langkah 5) agar Technical Lead dapat menilai kelayakan Phase Lock.

---

## ⚠️ 15. Risk Classification

Klasifikasi risiko membantu Technical Lead memprioritaskan review dan menentukan urutan merge.

| Level | Kriteria | Contoh | Tindakan |
| :---: | :--- | :--- | :--- |
| 🟢 **Low** | Perubahan lokal, tidak menyentuh file milik role lain, tanpa migrasi data | Widget UI baru, dokumentasi | Review normal; boleh paralel penuh. |
| 🟡 **Medium** | Menyentuh boundary antar-layer (core↔feature), menambah dependency `pubspec.yaml`, atau mengubah API internal modul | Repository baru, provider baru | Wajib lewat kontrak interface; review Technical Lead sebelum merge. |
| 🔴 **High** | Migrasi data/skema, breaking change API publik, perubahan arsitektur, atau menyentuh file milik role lain | Migrasi DB Isar, perubahan `SettingsEntity` | **Wajib stop & escalation** ke Technical Lead; dibuatkan kontrak/migrasi khusus; tidak boleh paralel dengan WP lain pada file yang sama. |

> **Aturan**: Semua WP 🟡 dan 🔴 wajib disebutkan pada saat *Dependency Analysis* (Langkah 2) dan mendapat persetujuan Technical Lead sebelum masuk Parallel Development (Langkah 4).

---

## 🔍 16. Kapan Role Spesialis Digunakan

### ✅ Core Platform Engineer — Dibutuhkan untuk:
- AI runtime engine, plugin runtime, local DB, IPC bus, settings/search core.
- Refactoring algoritma berat, optimasi performa inti.

### ✅ Independent Feature Engineer — Dibutuhkan untuk:
- Dokumentasi, audit kepatuhan arsitektur, QA checklist, komponen/model mandiri.
- Verifikasi `flutter analyze` & test suite sebelum phase lock.

### ❌ Yang TIDAK BOLEH:
- Flutter Feature Engineer mengerjakan core logic (`lib/core/`) tanpa koordinasi Core Platform Engineer.
- Core Platform Engineer membuat UI (`lib/features/`) tanpa koordinasi Flutter Feature Engineer.
- Shared Component Engineer membuat komponen yang mengimpor `lib/features/`.

---

## 🕵️ 17. Kapan Independent Feature Engineer Melakukan Audit

1. **Audit Rutin WP**: Memeriksa kepatuhan *Permanent Ownership* dan kelengkapan test setiap WP selesai.
2. **Pre-Lock Phase Audit**: Audit menyeluruh terhadap seluruh WP dalam satu phase sebelum Technical Lead mengunci phase.
3. **Architecture Shift Audit**: Dilakukan jika ada penambahan dependensi baru pada `pubspec.yaml` atau perombakan struktur direktori.

---

## 📋 18. Checklist Sebelum Phase Dinyatakan LOCKED

- [ ] Seluruh Work Package (WP) di dalam phase telah diselesaikan.
- [ ] Command `flutter analyze` mengembalikan **No issues found!**.
- [ ] Command `flutter test` lulus **100%** tanpa failure.
- [ ] Tidak ada pelanggaran batas arsitektur (misal: UI memanggil langsung query DB tanpa Repository Layer).
- [ ] Tidak ada irisan file antar WP (audit ownership clean).
- [ ] Implementation report per WP tersedia di `docs/`.
- [ ] Independent Feature Engineer memberikan konfirmasi kelayakan dokumentasi & arsitektur.
- [ ] Technical Lead menyetujui penutupan phase dan mengunci roadmap.

---

## 🚀 19. Checklist Sebelum Masuk Phase Berikutnya

- [ ] Phase sebelumnya telah berstatus `🔒 Locked` di `MASTER_ROADMAP.md`.
- [ ] Kebutuhan fungsional phase baru telah diselaraskan dengan PRD.
- [ ] **Dependency Analysis** (Langkah 2) telah dilakukan: peta dependency & kontrak interface teridentifikasi.
- [ ] Breakdown Work Package (WP) baru telah dibuat oleh Technical Lead **berdasarkan file ownership**.
- [ ] Kontrak interface untuk phase baru sudah di-commit di `lib/core/contracts/`.
- [ ] Lingkungan pengujian (`flutter clean && flutter pub get`) bersih.

---

## 📝 20. Changelog Dokumen

| Versi | Tanggal | Penulis / Role | Perubahan Utama |
| :---: | :---: | :---: | :--- |
| **v1.0** | 2026-08-05 | Independent Feature Engineer | Rilis perdana `EXECUTION_PLAN.md` sebagai SOP Resmi Kolaborasi Multi-Agent. |
| **v1.1** | 2026-08-05 | Independent Feature Engineer | **CTO Review Revisions**: struktur folder aktual, Technical Lead non-coding, Primary Ownership, Work Package Workflow, AI Agent Decision Matrix, kewajiban WP Phase 22+. |
| **v2.0** | 2026-08-05 | Technical Lead & Independent Feature Engineer | **Execution Strategy Refactor (Roadmap)**: <br>1. **8-Langkah Workflow Standar** (Planning → Dependency Analysis → Work Package → Parallel Development → Integration → Verification → Review → Phase Lock). <br>2. **Permanent Ownership Roles**: Technical Lead, Flutter Feature Engineer, Core Platform Engineer, Shared Component Engineer, Independent Feature Engineer. <br>3. **File Ownership Map** berdasar struktur repo aktual (`lib/core`, `lib/features`, `lib/shared`, `lib/presentation`, `test/`). <br>4. **Merge Strategy formal** (Contracts → Core → Shared → Feature → Docs) + aturan merge window & conflict escalation. <br>5. **Quality Gate** 4 pilar + gate anti-irisan file WP. <br>6. **DoD** dipecah menjadi DoD WP & DoD Phase. <br>7. **Dependency mapping** dipertegas (Features → Contracts via DI; Shared bebas fitur). <br>8. **WP breakdown berbasis ownership** (contoh Phase 22: A/B/C/D tanpa irisan file). <br>9. **Tidak mengubah** scope produk, kelompok phase, maupun penomoran Phase 1–170. |
| **v2.1** | 2026-08-05 | Technical Lead & Independent Feature Engineer | **Konsistensi Fondasi (Audit Sync)**: <br>1. **Penghapusan ketergantungan nama model AI** — seluruh role menjadi generik (Technical Lead, Flutter Feature Engineer, Core Platform Engineer, Shared Component Engineer, Independent Feature Engineer). <br>2. **Penambahan Definition of Ready (DoR)** — prasyarat WP sebelum masuk Parallel Development. <br>3. **Penambahan Sprint Capacity Guideline** (Bagian 14) — kapasitas per role per sprint. <br>4. **Penambahan Risk Classification** (Bagian 15) — level risiko Low/Medium/High + tindakan. <br>5. **Penomoran ulang bagian** 14–21 agar konsisten setelah penambahan. <br>6. **Sinkronisasi terminologi** dengan `MASTER_ROADMAP.md` & dokumen lain (role generik, workflow 8-langkah). |

---

## 🔖 21. Versioning

- **Current Version**: `v2.1`
- **Status Dokumen**: `APPROVED & ACTIVE (Execution Strategy Refactor + Audit Sync)`
- **Penanggung Jawab Perubahan**: Technical Lead (struktur/strategi) & Independent Feature Engineer (dokumentasi).
- **Scope Integrity**: Penomoran Phase 1–170 dan scope produk **tidak berubah** dari v1.1.
