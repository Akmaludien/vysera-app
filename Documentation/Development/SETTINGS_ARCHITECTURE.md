# SETTINGS MODULE ARCHITECTURE DOCUMENTATION

> **Module Version**: v1.0  
> **Target Scope**: Phase 22 WP22-C (Settings Independent Support Module)  
> **Clean Architecture Layer**: Presentation / Feature Support Layer  
> **Primary Ownership**: Independent Feature Engineer & Flutter Feature Engineer

---

## 👁️ 1. Overview & Architectural Vision

Modul **Settings** pada aplikasi **Vysera Personal AI Workspace** bertanggung jawab mengelola konfigurasi pengguna secara terpusat, privat, dan offline-first. Modul ini didesain sesuai prinsip **Clean Architecture** dengan pemisahan tegas antara data, domain logic, state management, dan UI representation.

### Prinsip Utama Arsitektur Settings:
1. **Local Data Ownership & Privacy**: Seluruh preferensi pengguna tersimpan 100% secara lokal pada perangkat pengguna (SQLite / Isar / Encrypted Local Storage).
2. **BYO Key Security Boundary**: Kunci API AI (Bring Your Own Key) disimpan terpisah dalam secure storage terisolasi dan tidak boleh bocor ke log atau telemetry.
3. **Decoupled Support Components**: Komponen pendukung seperti Theme Settings, Accent Color Settings, Language Foundation, dan Backup/Restore dibuat terisolasi dalam modul terpisah untuk mencegah *merge conflict* pada tim pengembangan multi-agent.
4. **Reactive State via Riverpod**: Perubahan konfigurasi secara otomatis mendistribusikan pembaruan visual ke seluruh aplikasi menggunakan Riverpod providers.

---

## 🏛️ 2. Clean Architecture Layer Structure

```
lib/features/settings/
├── models/                                --> Support Data Models & Value Objects
│   ├── theme_settings_model.dart          --> Mode Tema (Light/Dark/System/PitchBlack)
│   ├── accent_color_settings_model.dart   --> Skema Warna Aksen (M3 Color Tokens)
│   ├── language_settings_model.dart       --> Pondasi Lokalisasi & Format Tanggal
│   └── backup_restore_manifest_model.dart --> Metadata Manifest Cadangan Lokal
├── widgets/                               --> Independent Reusable UI Components
│   ├── theme_settings_selector.dart       --> Card Pemilih Mode Tema
│   ├── accent_color_picker_grid.dart      --> Grid Pemilih Warna Aksen
│   ├── language_selector_tile.dart        --> Tile & Sheet Pemilih Bahasa
│   └── backup_restore_card.dart           --> Card Kontrol Backup & Restore Lokal
├── providers/                             --> Riverpod State Management (Core Settings)
│   └── settings_providers.dart            --> SettingsNotifier & UseCase Adapters
└── screens/                               --> Primary View Screens
    └── settings_screen.dart               --> Screen Utama Pengaturan Workspace
```

---

## 🔄 3. State Flow & Data Binding

```
+-----------------------------------------------------------------------+
|                       SettingsScreen (UI View)                         |
|   Mengombinasikan Core Settings & Independent Support Widgets         |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                    SettingsNotifier (Riverpod)                        |
|   Mengelola SettingsState & Memanggil Settings Use Cases               |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|             SettingsRepository & Local Persistent Storage            |
|   Eksekusi Simpan/Muat Konfigurasi Lokal (Isar/SQLite Encrypted DB)    |
+-----------------------------------------------------------------------+
```

---

## 🛡️ 4. Boundary & Merge Conflict Mitigation Rules

Untuk mendukung eksekusi Work Package (WP) secara paralel oleh beberapa agen AI:
1. **Core Settings Isolation**: `settings_screen.dart` dan `settings_providers.dart` dikelola oleh Flutter Feature Engineer / Core Platform Engineer.
2. **Support Module Independence**: Modul di `lib/features/settings/models/` dan `lib/features/settings/widgets/` bersifat independen dan modular.
3. **Zero Direct Coupling**: Support widgets tidak tergantung langsung pada concrete Repository implementation, melainkan berinteraksi melalui callback functions dan standard data models.

---

## 🔖 5. Compliance Checklist

- [x] Mendukung Material 3 Design System.
- [x] Mendukung Dark Mode & Pitch Black (OLED).
- [x] Lolos static analysis `flutter analyze`.
- [x] Mematuhi prinsip Non-SaaS & Offline-First.
