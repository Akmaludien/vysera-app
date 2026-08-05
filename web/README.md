# 🚀 Vysera Web Architecture & Foundation (Milestone 0)

Aplikasi Web Vysera dibangun dengan arsitektur **Modular Clean Layering** berbasis Javascript standar (ES Modules) dan Vanilla CSS Design System v1.0. Arsitektur ini dirancang secara terisolasi agar seluruh logika bisnis (*Domain & Data Layers*) dapat dimigrasikan 1:1 ke Flutter/Dart tanpa refactoring pada aturan bisnis.

---

## 📂 Struktur Folder Proyek & Layer Responsibilities

```
web/
├── index.html                  # App Entry Point & Native ImportMap (@/ -> ./src/)
├── package.json                # Dependencies, ESLint & Prettier scripts
├── .eslintrc.json              # Aturan Code Quality ESLint
├── .prettierrc                 # Aturan Formatter Prettier
└── src/
    ├── app.js                  # App Initializer & Bootstrapper
    │
    ├── core/                   # 🏛️ LAYER 1: DOMAIN & DATA (FRAMEWORK AGNOSTIC)
    │   ├── index.js            # Barrel Export untuk Core Contracts
    │   ├── domain/
    │   │   ├── Entity.js       # Base Domain Entity (Equatable-ready for Dart)
    │   │   ├── Result.js       # Functional Result<T, E> Pattern (fpdart/Either equivalent)
    │   │   ├── UseCase.js      # Business Logic Interactor Contract
    │   │   └── Repository.js   # Abstract Repository Base Interface
    │   └── data/
    │       └── LocalStore.js   # Local Storage / IndexedDB Provider
    │
    ├── design_system/          # 🎨 LAYER 2: DESIGN SYSTEM v1.0 & THEME
    │   ├── index.js            # Barrel Export untuk Design System
    │   ├── tokens.css          # Color, Typography, Spacing, Radius & Theme Tokens
    │   ├── theme_manager.js    # Theme Engine (Dark/Light mode + OS listener)
    │   └── components/         # Shared Component Primitives
    │       ├── Button.css / .js# Pill Buttons (Primary, Secondary, Outline, Ghost)
    │       ├── Card.css / .js  # Standard Card (16px), Bento Card (24px), Glassmorphic Card
    │       ├── Input.css / .js # Pill Input Fields & Search Bars
    │       └── Badge.css / .js # Status Badges & Pill Chips
    │
    └── presentation/           # 🖼️ LAYER 3: PRESENTATION (UI VIEWS & PAGES)
        └── views/
            └── DesignSystemCatalogView.js # Interactive Verification Catalog
```

---

## 🏛️ Tanggung Jawab Setiap Layer

### 1. Core Layer (`src/core/`)
* **Tanggung Jawab**: Menyimpan aturan bisnis murni (*business rules*), model entitas data, kontrak repositori, dan kelas utilitas logika.
* **Aturan Terlarang**: **Dilarang keras** mengimpor atau memanggil objek UI Browser (`document`, `HTMLElement`, `CSS`) di dalam layer ini.
* **Kesiapan Flutter**: Seluruh kelas di folder ini dapat ditranslasikan 1:1 menjadi kelas Dart (`class TaskEntity extends Entity`, `abstract class TaskRepository`).

### 2. Design System Layer (`src/design_system/`)
* **Tanggung Jawab**: Menyediakan fondasi visual yang sudah dikunci pada **Design System v1.0** (Audit Phase 5.1).
* **Fitur Utama**:
  - CSS Custom Variables terpusat (`tokens.css`).
  - *Automatic/Manual Dark Theme System* via `ThemeManager`.
  - Komponen dasar reusable (*Pill Buttons, Bento Cards, Pill Inputs, Badges*).
  - Barrel export (`@/design_system/index.js`).

### 3. Presentation Layer (`src/presentation/`)
* **Tanggung Jawab**: Menangani rendering tampilan HTML/DOM, interaksi tombol pengguna, dan mendengarkan perubahan state UI.
* **Aturan Flow**: Komponen UI di layer ini hanya diperbolehkan mengubah data melalui `UseCase` dari Core Layer.

---

## 🔗 Path Alias (`@/`)

Proyek menggunakan **Native Browser Import Map** (tanpa perlu bundler berat seperti Webpack/Vite) untuk mengarahkan `@/` langsung ke `./src/`:

```javascript
// Contoh Import yang Direkomendasikan:
import { themeManager, createButton } from '@/design_system/index.js';
import { Result, Entity } from '@/core/index.js';
```

---

## 🛠️ Perintah Pengembangan

```bash
# Menjalankan server pengembangan lokal (port 8080)
npm start

# Menjalankan ESLint Code Check
npm run lint

# Menjalankan Auto Fix ESLint
npm run lint:fix

# Format kode dengan Prettier
npm run format
```

---

## 📋 Environment Configuration Template
Salin file [.env.example](file:///d:/projects/Vysera/.env.example) ke `.env` untuk mengatur variabel konfigurasi lokal.
