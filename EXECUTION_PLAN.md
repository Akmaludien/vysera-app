# EXECUTION PLAN VYSERA (Standard Operating Procedure for AI Agent Collaboration)

> **Document Version**: v1.1  
> **Single Source of Truth**: Standard Operating Procedure (SOP) Workflow & Eksekusi Kolaborasi Multi-Agent  
> **Karakter Proyek**: Personal AI Workspace & Second Brain (Solo User, Offline-First, Local Ownership, BYO Key, Non-SaaS, Non-Multi-User)

---

## 📌 1. Tujuan EXECUTION_PLAN.md

`EXECUTION_PLAN.md` dibuat sebagai **Dokumen SOP Resmi** yang mengatur tata cara, aturan main, pembagian peran, serta workflow eksekusi bagi seluruh AI Agent yang berkolaborasi dalam proyek **Vysera**.

### Tujuan Utama:
1. **Standarisasi Alur Eksekusi**: Menjamin seluruh agen AI bekerja dalam alur kerja yang seragam, terprediksi, dan dapat diverifikasi.
2. **Pencegahan Conflict & Redundancy**: Menghindari *merge conflict*, duplikasi kode, dan pembenturan tugas melalui aturan *Primary Ownership* dan koordinasi Work Package.
3. **Penjagaan Kualitas (Quality Assurance)**: Memastikan setiap potongan kode yang ditambahkan mematuhi standar *Clean Architecture*, lolos statis analisis (`flutter analyze`), serta lulus uji otomatis.
4. **Penjagaan Karakter Produk**: Memastikan seluruh agen tetap mematuhi batasan lingkup proyek Vysera sebagai **Personal AI Workspace & Second Brain** (bukan SaaS, bukan multi-user, tanpa marketplace publik, 100% offline-first).

---

## 🔗 2. Hubungan dengan MASTER_ROADMAP.md dan PRD

Dokumen ini melengkapi dokumen utama proyek Vysera dan membentuk hirarki acuan sebagai berikut:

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
|             EXECUTION_PLAN.md (Single Source of Truth Execution Workflow)|
|          Mengatur: SOP Multi-Agent, Work Package, File Ownership, QA   |
+-----------------------------------------------------------------------+
```

### Tabel Perbandingan Peran Dokumen:

| Dokumen | Peran & Tanggung Jawab Utama | Sifat & Perubahan |
| :--- | :--- | :--- |
| **PRD** | Menjelaskan kebutuhan fungsional produk, mockups visual, serta spesifikasi detail tiap modul. | Referensi konseptual jangka panjang. |
| `MASTER_ROADMAP.md` | **Single Source of Truth** untuk evolusi kapabilitas produk (Phase 1–170), progress tracking persentase, dan penguncian status phase (`🔒 Locked`). | Diperbarui **hanya oleh GPT Technical Lead** saat Phase selesai & di-approve. |
| `EXECUTION_PLAN.md` | **Single Source of Truth** untuk prosedur kerja teknis multi-agent, delegasi tugas, batas file, merge strategy, dan Definition of Done. | Panduan operasional eksekusi harian untuk seluruh AI Agent. |

---

## 🤖 3. Struktur Tim AI Agent

Untuk mengeksekusi proyek Vysera secara efektif tanpa pembenturan tugas, tim pengembang AI dibagi menjadi **5 Peran Spesifik**:

| Agent / Model | Peran Utama | Domain Spesialisasi |
| :--- | :--- | :--- |
| **GPT** *(GPT-5 / Technical Lead)* | **Product Architect & Technical Lead** | System Architecture, Sprint Planning, Prompt Engineering, Code Review, Approval, Merge Strategy, Roadmap Management *(Non-coding)*. |
| **Hermes CLI #1** *(Claude Sonnet 4.6)* | **Flutter Feature Team** | UI Components, Screens/Pages, Widgets, Riverpod State Management, Presentation Layer (`lib/features/`, `lib/presentation/`). |
| **Hermes CLI #2** *(DeepSeek V4 Flash)* | **AI/Core Runtime Team** | Core Domain, AI Engine, Local Database, Plugin Loader Engine, Multi-Agent IPC Bus (`lib/core/`). |
| **Antigravity** *(Gemini Flash)* | **Planning, QA, Documentation & Architecture Auditor** | Document Maintenance, Walkthrough, Architecture Audit, Checklist Verification, QA Support. |
| **Codex CLI** *(GPT-5.5)* *(Opsional)* | **On-demand Quality Engineer** | Deep Bug Audit, Refactoring Algoritma Kompleks, Profiling CPU/Memori, Security Inspection. |

---

## 📋 4. Tanggung Jawab Masing-Masing Agent Secara Rinci

### 1. GPT (Product Architect & Technical Lead)
> [!IMPORTANT]
> **GPT TIDAK MENGUBAH SOURCE CODE SECARA LANGSUNG.** Seluruh implementasi pengodean dilakukan oleh Hermes CLI #1, Hermes CLI #2, atau Codex CLI.

- **Tanggung Jawab Utama**:
  1. **Product Architect**: Merancang arsitektur makro, kontrak interface bersama (`abstract class`, API boundaries) di `lib/core/contracts/`.
  2. **Technical Lead**: Membagi fokus teknis, menetapkan standar pengodean, dan mengarahkan strategi tim AI.
  3. **Sprint Planning**: Menerjemahkan Phase pada `MASTER_ROADMAP.md` menjadi **Work Packages (WP)** atomic.
  4. **Prompt Engineering**: Menyusun instruksi prompt yang presisi untuk dieksekusi oleh Hermes #1, Hermes #2, Antigravity, dan Codex.
  5. **Code Review**: Memeriksa kelayakan kode, kepatuhan arsitektur, dan kualitas hasil kerja agen pengembang.
  6. **Approve / Reject**: Mengambil keputusan resmi kelulusan Work Package dan Phase berdasarkan *Definition of Done*.
  7. **Merge Strategy**: Menentukan urutan penggabungan kode dan menyelesaikan hambatan integrasi.
  8. **Roadmap Management**: Memperbarui status Phase pada `MASTER_ROADMAP.md` menjadi `[x] Completed 🔒` setelah pengujian dinyatakan sukses.

### 2. Hermes CLI #1 (Flutter Feature Team - Claude Sonnet 4.6)
- **Tanggung Jawab Utama**:
  - Mengimplementasikan komponen pada **Presentation Layer** (`lib/features/` & `lib/presentation/`).
  - Membangun UI Page, Widget, Form, Modal, dan Animasi yang presisi sesuai *M3 Design System* dan panduan estetik Vysera.
  - Mengelola *State Management* tingkat fitur menggunakan Riverpod (`NotifierProvider`, `AsyncNotifierProvider`).
  - Menulis Widget Test dan Feature Unit Test di `test/features/`.
  - Memastikan *responsivitas UI* untuk tampilan Desktop (Windows/macOS/Linux) dan Mobile (Android/iOS).

### 3. Hermes CLI #2 (AI/Core Runtime Team - DeepSeek V4 Flash)
- **Tanggung Jawab Utama**:
  - Mengimplementasikan logika bisnis tingkat inti pada **Core & Infrastructure Layer** (`lib/core/`).
  - Mengembangkan AI Runtime Engine, Abstraksi Provider LLM (BYO API Key & Local Model), serta Context Injector.
  - Mengembangkan Plugin Engine Loader, Multi-Agent IPC Bus, dan Local Storage Repository (SQLite / Isar / Hive).
  - Menjamin efisiensi pemrosesan data lokal, keamanan enkripsi data, dan eksekusi *Offline-First*.
  - Menulis Core Unit Test dan Integration Test di `test/core/` dan `test/services/`.

### 4. Antigravity (Gemini Flash - Planning, QA & Documentation Auditor)
- **Tanggung Jawab Utama**:
  - Memelihara dokumen eksekusi dan panduan operasional (`EXECUTION_PLAN.md`, `walkthrough.md`, `implementation_plan.md`).
  - Melakukan audit independen terhadap kepatuhan arsitektur (*Clean Architecture*, pemisahan layer, batas Primary Ownership).
  - Memeriksa konsistensi kode terhadap prinsip proyek (Non-SaaS, Solo User, Offline-First).
  - Menyiapkan checklist verifikasi sebelum GPT mengunci Phase.
  - Mengidentifikasi dan melaporkan potensi masalah performa atau ketidakcocokan dokumentasi dengan implementasi aktual.

### 5. Codex CLI (GPT-5.5 - On-demand Quality Engineer) *(Opsional)*
- **Tanggung Jawab Utama**:
  - Dipanggil **hanya secara khusus** ketika terjadi hambatan teknis tingkat tinggi (deadlock, memory leak, race condition IPC).
  - Melakukan audit mendalam pada algoritma kompleks (misalnya *local vector search*, *markdown AST parser*, *file stream indexing*).
  - Memberikan rekomendasi refactoring performa tinggi tanpa merusak kontrak interface yang ada.

---

## 🎯 5. AI Agent Decision Matrix

Tabel berikut menjadi panduan resmi penentuan AI Agent terbaik berdasarkan jenis dan kategori pekerjaan:

| Jenis Pekerjaan / Kategori Task | Agent Utama | Agent Pendukung | Keterangan & Batas Direktori Utama |
| :--- | :--- | :--- | :--- |
| **Flutter UI / Widgets** | Hermes #1 *(Claude Sonnet)* | Antigravity | Widget, layout, styling M3, animasi di `lib/features/` & `lib/presentation/`. |
| **Feature Development** | Hermes #1 *(Claude Sonnet)* | Hermes #2 | Presentation logic, screen navigation, feature state (Riverpod) di `lib/features/`. |
| **AI Runtime Engine** | Hermes #2 *(DeepSeek V4)* | Codex CLI | BYO Key abstraction, LLM provider adapter, streaming pipeline di `lib/core/`. |
| **Plugin Runtime** | Hermes #2 *(DeepSeek V4)* | Codex CLI | Plugin loader, sandboxed execution, internal IPC event bus di `lib/core/`. |
| **Sprint & Task Planning** | GPT *(Technical Lead)* | Antigravity | Breakdown Phase menjadi Work Packages (WP), alokasi task, penentuan dependency. |
| **Roadmap Management** | GPT *(Technical Lead)* | - | Pembaruan status Phase `[x] Completed 🔒` pada `MASTER_ROADMAP.md`. |
| **Documentation Maintenance** | Antigravity *(Gemini)* | GPT | Maintenance `EXECUTION_PLAN.md`, `walkthrough.md`, `implementation_plan.md`, API docs. |
| **QA & Compliance Audit** | Antigravity *(Gemini)* | Codex CLI | Audit kepatuhan arsitektur, checklist verifikasi, review hasil `flutter analyze` & test. |
| **Architecture Review** | GPT *(Technical Lead)* | Antigravity | Review interface contracts (`lib/core/contracts/`), structural design, non-SaaS compliance. |
| **Refactor Algoritma Kompleks**| Codex CLI *(GPT-5.5)* | Hermes #2 | Refactoring berat, optimasi data parser/vector indexer tanpa mengubah API public contract. |
| **Performance Optimization** | Codex CLI *(GPT-5.5)* | Hermes #2 | Memory leak investigation, CPU profiling, stream memory optimization. |
| **Bug Investigation (Deep/IPC)**| Codex CLI *(GPT-5.5)* | Hermes #2 | Pelacakan bug tingkat tinggi, deadlock IPC, race condition async state. |
| **Release Audit** | Antigravity *(Gemini)* | GPT | Audit kesiapan build rilis, verifikasi backward compatibility, final release checklist. |

---

## 📁 6. File Ownership & Dependency Rules (Primary Ownership)

Proyek Vysera menerapkan konsep **Primary Owner** (bukan *Exclusive Owner* mutlak). Setiap agen memiliki wilayah tanggung jawab utama, namun agen lain **diizinkan mengubah file milik domain lain** apabila file tersebut menjadi *dependency* dari Work Package yang sedang dikerjakannya.

> [!NOTE]
> **Ketentuan Primary Ownership**:
> 1. Agent yang mengubah berkas di luar domain utamanya **WAJIB** mematuhi *Merge Strategy* dan kontrak interface yang berlaku.
> 2. **DILARANG HARAM**: Dua agen bekerja atau mengedit berkas yang sama secara paralel (*concurrent parallel edits*) pada waktu bersamaan.

```
Vysera Root/
├── lib/
│   ├── main.dart                      --> PRIMARY OWNER: GPT (Technical Lead - Review Only)
│   ├── app.dart                       --> PRIMARY OWNER: GPT (Technical Lead - Review Only)
│   ├── core/                          --> PRIMARY OWNER: Hermes #2 (AI & Core Runtime)
│   │   └── contracts/                 --> PRIMARY OWNER: GPT (Interface Contracts Design)
│   ├── features/                      --> PRIMARY OWNER: Hermes #1 (Flutter Feature UI)
│   ├── presentation/                  --> PRIMARY OWNER: Hermes #1 (Presentation & App Shell)
│   └── shared/                        --> PRIMARY OWNER: Hermes #1 / Hermes #2 (Shared Utilities & Widgets)
├── test/
│   ├── features/                      --> PRIMARY OWNER: Hermes #1
│   ├── core/                          --> PRIMARY OWNER: Hermes #2
│   └── services/                      --> PRIMARY OWNER: Hermes #2
├── Documentation/ & *.md              --> PRIMARY OWNER: Antigravity (Dokumentasi & QA)
└── MASTER_ROADMAP.md                  --> EXCLUSIVELY OWNED BY: GPT (Architect)
```

---

## 📦 7. Pembagian Kerja Menggunakan Work Package (WP)

> [!IMPORTANT]
> **Aturan Wajib Phase 22+**: Seluruh phase setelah Phase 21 (Phase 22 hingga Phase 170) **WAJIB** menggunakan sistem **Work Package (WP)** agar beberapa AI Agent dapat bekerja secara paralel tanpa risiko *merge conflict*.

### Format Penamaan Work Package:
`WP<PhaseID>-<Letter/Code>: <Description>`  
*Contoh*: `WP22-A: Today View UI Layout Scaffold`, `WP22-B: Local Database Encrypted Storage Adapter`.

### Struktur Eksekusi Work Package (Contoh Nyata Phase 22):

| Work Package | Agent Penanggung Jawab | Deskripsi Tugas & Target Deliverable | Dependency |
| :--- | :--- | :--- | :--- |
| **WP22-A** | **Hermes CLI #1** *(Feature)* | Membangun UI Layout Scaffold & Riverpod State Consumer di `lib/features/today/`. | Interface Contract |
| **WP22-B** | **Hermes CLI #2** *(Core)* | Membangun Local Storage Repository & Encryption Layer di `lib/core/database/`. | Interface Contract |
| **WP22-C** | **Antigravity** *(QA/Docs)* | Memeriksa kepatuhan arsitektur, merunning `flutter analyze`, & update `walkthrough.md`. | WP22-A & WP22-B |
| **WP22-D** | **GPT** *(Technical Lead)* | Review akhir kode, approval WP22-A/B/C, dan tandai Phase 22 `[x] Completed 🔒` pada Roadmap. | WP22-C |

---

## 🔄 8. Workflow Resmi Eksekusi (Work Package Workflow)

Alur kerja berbasis Work Package menggantikan siklus berbasis hari dan berfokus pada tahapan pencapaian fungsional:

```
+-----------------------------------------------------------------------+
|                       1. PLANNING (GPT Architect)                     |
|         Analisis Phase -> Buat Interface Contract -> Breakdown WP     |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                    2. WORK PACKAGE ASSIGNMENT                         |
|         Alokasi WP22-A ke Hermes #1, WP22-B ke Hermes #2, dst.        |
+-----------------------------------+-----------------------------------+
                                    |
                 +------------------+------------------+
                 |                                     |
                 v                                     v
+----------------------------------+ +----------------------------------+
|   3a. IMPLEMENTATION (Hermes #1) | |  3b. IMPLEMENTATION (Hermes #2)  |
|   Eksekusi WP Feature Layer      | |  Eksekusi WP Core/AI Runtime     |
|   (lib/features/, presentation/) | |  (lib/core/)                     |
+----------------+-----------------+ +-----------------+----------------+
                 |                                     |
                 +------------------+------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                     4. QA & AUDIT (Antigravity)                       |
|   Audit Primary Ownership, Verify `flutter analyze`, Update Docs      |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                     5. REVIEW & APPROVAL (GPT Lead)                   |
|   Review Kode & Verifikasi Quality Gate -> Decision: Approve/Reject    |
+-----------------------------------+-----------------------------------+
                                    |
               +--------------------+--------------------+
               |                                         |
          [APPROVED]                                 [REJECTED]
               |                                         |
               v                                         v
+----------------------------------+     +------------------------------+
| 6. PHASE LOCKED                  |     | Re-assign WP ke Hermes #1/#2 |
|    Update `MASTER_ROADMAP.md`    |     | dengan Feedback Perbaikan    |
|    menjadi `[x] Completed 🔒`    |     +------------------------------+
+----------------------------------+
```

---

## 💬 9. Aturan Komunikasi Antar Agent

1. **Handoff Berbasis Artifact**:
   - Agen yang mengimplementasikan WP wajib menyajikan ringkasan hasil pekerjaan dalam berkas `walkthrough.md` atau log artifact yang mencakup:
     - Daftar berkas yang ditambahkan/diubah.
     - Hasil eksekusi `flutter analyze`.
     - Hasil pengujian unit/widget test.
2. **Larangan Asumsi API**:
   - Hermes #1 DILARANG menebak struktur method/class dari Hermes #2. Selalu gunakan *abstract class* yang terdaftar di `lib/core/contracts/`.
3. **Escalation Protocol**:
   - Jika terdapat *breaking change* atau hambatan arsitektur, agen harus menghentikan pengerjaan dan meminta GPT Technical Lead memperbarui kontrak interface terlebih dahulu.

---

## ✍️ 10. Prompt Guideline Singkat

### 🔹 Prompt Hermes CLI #1 (Flutter Feature Team)
```text
Kamu adalah Hermes CLI #1 (Flutter Feature Team - Claude Sonnet 4.6).
Tugasmu: Eksekusi [WPXX-A: Nama Work Package].
Primary Ownership: Berkas di `lib/features/`, `lib/presentation/`, dan `test/features/`.
Persyaratan:
1. Gunakan M3 Design System & Riverpod State Management.
2. Pastikan UI mendukung Desktop & Mobile.
3. Selalu rujuk interface contract di `lib/core/contracts/`.
4. Jalankan `flutter analyze` dan pastikan 0 error sebelum melaporkan selesai.
```

### 🔹 Prompt Hermes CLI #2 (AI/Core Runtime Team)
```text
Kamu adalah Hermes CLI #2 (AI/Core Runtime Team - DeepSeek V4 Flash).
Tugasmu: Eksekusi [WPXX-B: Nama Work Package].
Primary Ownership: Berkas di `lib/core/` dan `test/core/`.
Persyaratan:
1. Pastikan arsitektur Offline-First, thread-safe, dan BYO Key compliant.
2. Terapkan Clean Architecture & Repository Pattern.
3. DILARANG menyentuh UI layer di `lib/features/` secara langsung.
4. Sertakan unit test di `test/core/`.
```

### 🔹 Prompt Antigravity (QA & Architecture Auditor)
```text
Kamu adalah Antigravity (Gemini Flash - QA & Documentation Auditor).
Tugasmu: Eksekusi [WPXX-C: Audit & Documentation].
Persyaratan:
1. Verifikasi bahwa tidak ada konflik parallel edits pada Primary Ownership.
2. Periksa bahwa prinsip Vysera (Personal Workspace, Solo User, Offline-First, Non-SaaS) dipatuhi 100%.
3. Perbarui `walkthrough.md` dan jalankan verifikasi `flutter analyze` & test suite.
```

### 🔹 Prompt Codex CLI (On-demand Quality Engineer)
```text
Kamu adalah Codex CLI (GPT-5.5 - Quality Engineer).
Tugasmu: Audit mendalam dan optimasi performa pada berkas [Path File].
Fokus Audit: Temukan potensi memory leak, race condition, atau kendala performa algoritma.
Persyaratan: Berikan usulan refactoring tanpa merusak kontrak interface publik yang ada.
```

---

## 🔀 11. Merge Strategy dan Dependency Rules

### Strategy Integrasi Kode:
1. **WP Isolation**: Setiap Work Package dikerjakan secara terisolasi berdasarkan kontrak.
2. **Order of Merging (Hirarki Integrasi)**:
   - **Langkah 1**: Interface Contracts (`lib/core/contracts/`) disetujui pertama oleh GPT.
   - **Langkah 2**: Core & Infrastructure Engine (`Hermes #2`) di-merge kedua.
   - **Langkah 3**: Feature UI Components (`Hermes #1`) di-merge ketiga.

### Dependency Rules:
- `Features` (`lib/features/`) ➡️ Bergantung pada ➡️ `Core Contracts` (`lib/core/contracts/`).
- `Core Infrastructure` (`lib/core/`) ➡️ Mengimplementasikan ➡️ `Core Contracts`.
- `Features` ❌ DILARANG TERGANTUNG LANGSUNG KEPADA ❌ `Core Concrete Implementation` (wajib via Dependency Injection / Riverpod Provider Abstraction).

---

## ✅ 12. Definition of Done (DoD)

### Kriteria Selesai untuk Work Package (WP):
- [ ] 100% spesifikasi fitur WP terimplementasi sesuai target deliverable.
- [ ] Perubahan berkas mematuhi aturan *Primary Ownership* tanpa parallel edit conflict.
- [ ] `flutter analyze` berjalan dengan **0 Error** dan **0 Warning** baru.
- [ ] Unit Test / Widget Test khusus WP dibuat dan **100% Lulus (Pass)**.
- [ ] Berkas `walkthrough.md` diperbarui dengan ringkasan perubahan.

### Kriteria Selesai untuk Phase (Phase Lock):
- [ ] Seluruh Work Package (misal: WP22-A, WP22-B, WP22-C, WP22-D) berstatus **DONE**.
- [ ] Integration Test antar-WP lulus tanpa kegagalan regresi.
- [ ] Antigravity menyetujui hasil audit kepatuhan arsitektur dan dokumentasi.
- [ ] GPT Technical Lead menyetujui integrasi akhir dan memperbarui `MASTER_ROADMAP.md` menjadi `[x] Completed 🔒`.

---

## 🛡️ 13. Quality Gate

Sebelum kode disetujui oleh GPT Lead, kode wajib melewai **4 Pilar Quality Gate**:

1. **Static Analysis (`flutter analyze`)**: 0 Error & 0 Warning baru sesuai `analysis_options.yaml`.
2. **Automated Testing**: Unit test & Widget test 100% Pass.
3. **Backward Compatibility**: Migrasi DB lokal (SQLite/Isar/Hive) & serialisasi data tidak merusak data pengguna existing.
4. **Documentation Standards**: Seluruh public class & method memiliki inline doc comment (`///`).

---

## 🔍 14. Kapan Codex Digunakan dan Kapan Tidak

### ✅ Kapan Codex DIBUTUHKAN:
- Terjadi bug rumit tingkat tinggi (misal: *deadlock race condition* pada IPC Bus).
- Refactoring algoritma berat (misal: *vector embedding math*, *local search indexer*, *markdown AST parser*).
- Audit keamanan dan optimasi memori/CPU skala besar.

### ❌ Kapan Codex TIDAK BOLEH Digunakan:
- Pembuatan layout UI standar, styling M3, atau penulisan widget dasar.
- Penulisan dokumentasi markdown harian atau penyusunan rencana WP.
- Tugas-tugas rutin yang dapat diselesaikan oleh Hermes #1 atau Hermes #2.

---

## 🕵️ 15. Kapan Antigravity Melakukan Audit

1. **Audit Rutin WP**: Memeriksa kepatuhan *Primary Ownership* dan kelengkapan test setiap WP diselesaikan.
2. **Pre-Lock Phase Audit**: Audit menyeluruh terhadap seluruh WP dalam satu Phase sebelum GPT menandai Phase `🔒 Locked`.
3. **Architecture Shift Audit**: Dilakukan jika ada penambahan dependensi baru pada `pubspec.yaml` atau perombakan struktur direktori.

---

## 📋 16. Checklist Sebelum Phase Dinyatakan LOCKED

- [ ] Seluruh Work Package (WP) di dalam Phase telah diselesaikan.
- [ ] Command `flutter analyze` mengembalikan status **No issues found!**
- [ ] Command `flutter test` lulus **100%** tanpa failure.
- [ ] Tidak ada pelanggaran batas arsitektur (misal: UI memanggil langsung query database tanpa Repository Layer).
- [ ] Berkas `walkthrough.md` berisi laporan pengujian lengkap.
- [ ] Antigravity memberikan konfirmasi kelayakan dokumentasi & arsitektur.
- [ ] GPT Technical Lead menyetujui penutupan Phase dan mengunci roadmap.

---

## 🚀 17. Checklist Sebelum Masuk Phase Berikutnya

- [ ] Phase sebelumnya telah berstatus `🔒 Locked` di `MASTER_ROADMAP.md`.
- [ ] Kebutuhan fungsional Phase baru telah diselaraskan dengan PRD.
- [ ] Breakdown Work Package (WP) baru telah dibuat oleh GPT.
- [ ] Contract Interface untuk Phase baru sudah di-commit di `lib/core/contracts/`.
- [ ] Lingkungan pengujian (`flutter clean && flutter pub get`) bersih.

---

## 📝 18. Changelog Dokumen

| Versi | Tanggal | Penulis / Agent | Perubahan Utama |
| :---: | :---: | :---: | :--- |
| **v1.0** | 2026-08-05 | Antigravity (Gemini Flash) | Rilis perdana `EXECUTION_PLAN.md` sebagai SOP Resmi Kolaborasi Multi-Agent. |
| **v1.1** | 2026-08-05 | Antigravity (Gemini Flash) | **CTO Review Revisions**: <br>1. Pembaruan struktur folder aktual (`lib/core/`, `lib/features/`, `lib/shared/`, `lib/presentation/`, menghapus `lib/src/`). <br>2. Penegasan peran GPT sebagai non-coding Architect/Lead. <br>3. Perubahan ownership dari Exclusive ke **Primary Ownership** (parallel edit restriction). <br>4. Penggantian workflow berbasis hari ke **Work Package Workflow**. <br>5. Penambahan **AI Agent Decision Matrix**. <br>6. Kewajiban sistem Work Package untuk seluruh Phase setelah Phase 21. |

---

## 🔖 19. Versioning

- **Current Version**: `v1.1`
- **Status Dokumen**: `APPROVED & ACTIVE (Post-CTO Review)`
- **Penanggung Jawab Perubahan**: GPT Technical Lead & Antigravity Documentation Auditor.
