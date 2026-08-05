# GLOBAL SEARCH MODULE ARCHITECTURE SPECIFICATION

> **Phase**: Phase 29–30 (Global Search Indexer & Web Parity Lock)  
> **Governance Standard**: Clean Architecture (Data, Domain, Presentation)  
> **Status**: `🔒 Locked` Implementation Reference

---

## 🏛️ 1. Overview

Modul **Global Search** menyediakan fasilitas pencarian instan lintas seluruh modul workspace (Spaces, Notes, Tasks, Files, Calendar) tanpa mengirim data ke internet.

---

## ⚙️ 2. Key Components

- **`GlobalSearchIndexer`** (`lib/core/services/search/global_search_indexer.dart`): Engine pencarian multi-source dengan relevancy scoring.
- **`GlobalSearchDialog`** (`lib/features/search/dialogs/global_search_dialog.dart`): Dialog pencarian dengan filter chip (All, Spaces, Notes, Tasks, Files, Calendar).

---

## 🔒 3. Web Parity & Wave 1 Lock Certification

- **Zero Data Leakage**: Pencarian 100% lokal.
- **Wave 1 Completion**: Phase 1–30 resmi diselesaikan dan di-lock (`🔒 Locked`).
