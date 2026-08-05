# CALENDAR & FILES MODULE ARCHITECTURE SPECIFICATION

> **Phase**: Phase 26–28 (Calendar, Files & Storage Foundation)  
> **Governance Standard**: Clean Architecture (Data, Domain, Presentation)  
> **Status**: `🔒 Locked` Implementation Reference

---

## 🏛️ 1. Overview

Modul **Calendar** dan **Files** mengelola jadwal waktu dan berkas lokal pengguna pribadi Vysera.

---

## ⚙️ 2. Key Components

### 2.1 Calendar
- **`CalendarEventEntity`** (`lib/core/domain/entities/calendar_event_entity.dart`): Value object mewakili judul, waktu mulai/selesai, recurrence rule, dan space ID.
- **`CalendarRepository`** (`lib/core/domain/repositories/calendar_repository.dart`): Method signatures `getEvents()`, `createEvent()`, `updateEvent()`, `deleteEvent()`.
- **`CalendarViewScaffold`** (`lib/features/calendar/views/calendar_view_scaffold.dart`): Responsive Scaffold pendukung agenda, day, week, dan month view modes.

### 2.2 Files
- **`FileEntity`** (`lib/core/domain/entities/file_entity.dart`): Value object mewakili nama berkas, lokasi path, ekstensi, ukuran byte, dan tags.
- **`FileRepository`** (`lib/core/domain/repositories/file_repository.dart`): Method signatures `getFiles()`, `getFileById()`, `addFile()`, `deleteFile()`.
- **`FileExplorerListTile`** (`lib/features/files/widgets/file_explorer_list_tile.dart`): Tile berkas dengan format ukuran byte dan ikon tipe berkas.

---

## 🔒 3. Performance & Memory Guarantee

- **Lazy Loading**: File Explorer hanya memuat metadata berkas (nama, ukuran, path) ke memori.
- **Offline Storage**: Seluruh event kalender dan metadata berkas tersimpan 100% pada Isar local DB.
