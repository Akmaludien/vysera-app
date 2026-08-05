# CALENDAR & FILES MIGRATION ARCHITECTURE SPECIFICATION

> **Phase**: Phase 61–65 (Calendar & Files Flutter Feature Migration)  
> **Governance Standard**: Clean Architecture (Data, Domain, Presentation)  
> **Status**: `🔒 Locked` Implementation Reference

---

## 🏛️ 1. Overview

Modul **Calendar & Files** menyediakan kalender reaktif dengan switcher mode (Agenda, Day, Week, Month) dan penjelajah berkas lokal terenkripsi dengan pengelompokan tag.

---

## ⚙️ 2. Key Components

- **`CalendarViewScreen`** (`lib/features/calendar/views/calendar_view_screen.dart`): Segmented button mode switcher.
- **`FileExplorerScreen`** (`lib/features/files/views/file_explorer_screen.dart`): File explorer list tile & tag chips.
