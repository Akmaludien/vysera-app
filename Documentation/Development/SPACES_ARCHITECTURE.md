# SPACES MODULE ARCHITECTURE SPECIFICATION

> **Phase**: Phase 23 (Space & Workspace State Management)  
> **Governance Standard**: Clean Architecture (Data, Domain, Presentation)  
> **Status**: `🔒 Locked` Implementation Reference

---

## 🏛️ 1. Module Overview

Modul **Spaces** menyediakan isolasi ruang kerja (Work, Personal, Study, dll.) yang mengelompokkan catatan, tugas, berkas, dan konteks AI untuk solo user secara terisolasi dan Offline-First.

```
+-----------------------------------------------------------------------+
|                    PRESENTATION LAYER (UI & State)                    |
|   SpaceSwitcherDropdown | ActiveSpaceCard | SpaceListTile | Notifier |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                       DOMAIN LAYER (Use Cases & Contracts)            |
|   ISpaceRepository | GetSpacesUseCase | SetActiveSpaceUseCase | Entity|
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                    DATA LAYER (Persistence & Storage)                 |
|   IsarSpaceRepository | SettingsModel (ActiveSpaceId) | Local DB  |
+-----------------------------------------------------------------------+
```

---

## ⚙️ 2. Key Components & Responsibilities

### 2.1 Domain Layer
- **`SpaceEntity`** (`lib/core/domain/entities/space_entity.dart`): Value object murni mewakili ID, Nama, Deskripsi, Ikon, Warna, dan Kategori ruang kerja.
- **`ISpaceRepository`** (`lib/core/contracts/space_repository_contract.dart`): Kontrak interface publik yang di-export untuk modul lain.
- **`SpaceRepository`** (`lib/core/domain/repositories/space_repository.dart`): Method signatures `getSpaces()`, `getSpaceById()`, `createSpace()`, `updateSpace()`, `deleteSpace()`, `getActiveSpace()`, `setActiveSpace()`.

### 2.2 Presentation Layer
- **`ActiveSpaceNotifier`** (`lib/core/state/active_space_notifier.dart`): StateNotifier mengelola state ruang kerja aktif secara reaktif dan otomatis memulihkan pilihan saat aplikasi restart.
- **`SpaceSwitcherDropdown`** (`lib/features/spaces/widgets/space_switcher_dropdown.dart`): Pop-up menu switcher Material 3 yang cepat dan responsif.
- **`ActiveSpaceCard`** (`lib/features/spaces/widgets/active_space_card.dart`): Kartu status ruang kerja aktif dengan badge kategori.
- **`SpaceListTile`** (`lib/features/spaces/widgets/space_list_tile.dart`): Tile daftar ruang kerja dengan indikator aktif dan menu konteks.

---

## 🔒 3. Offline-First & Security Guarantee

1. **Local Storage Only**: Data space dan setting active space tersimpan 100% pada Isar local database.
2. **No Cloud Dependency**: Pengalihan space terjadi instan (<10ms) tanpa memanggil network call.
