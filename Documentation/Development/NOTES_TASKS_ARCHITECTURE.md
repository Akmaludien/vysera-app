# NOTES & TASKS MODULE ARCHITECTURE SPECIFICATION

> **Phase**: Phase 24–25 (Notes & Tasks Core Integration)  
> **Governance Standard**: Clean Architecture (Data, Domain, Presentation)  
> **Status**: `🔒 Locked` Implementation Reference

---

## 🏛️ 1. Overview

Modul **Notes** dan **Tasks** mengelola pemrosesan catatan Markdown dan tugas offline-first untuk pengguna pribadi Vysera.

---

## ⚙️ 2. Key Components

### 2.1 Notes
- **`NoteEntity`** (`lib/core/domain/entities/note_entity.dart`): Value object mewakili judul, konten Markdown, tags, dan space ID.
- **`NoteRepository`** (`lib/core/domain/repositories/note_repository.dart`): Method signatures `getNotes()`, `getNoteById()`, `createNote()`, `updateNote()`, `deleteNote()`.
- **`NoteEditorView`** (`lib/features/notes/widgets/note_editor_view.dart`): Editor Markdown dengan preview mode toggle dan toolbar formatting.

### 2.2 Tasks
- **`TaskEntity`** (`lib/core/domain/entities/task_entity.dart`): Value object mewakili judul, status, prioritas, tanggal jatuh tempo, dan space ID.
- **`TaskRepository`** (`lib/core/domain/repositories/task_repository.dart`): Method signatures `getTasks()`, `getTaskById()`, `createTask()`, `updateTask()`, `deleteTask()`.
- **`TaskItemCard`** (`lib/features/tasks/widgets/task_item_card.dart`): Widget item tugas interaktif dengan checkbox, priority badge, dan action callback.

---

## 🔒 3. Performance & Offline Guarantee

- **Query Latency**: Filter query <100ms pada dataset 1000+ item.
- **Local Persistence**: Seluruh catatan dan tugas tersimpan 100% pada Isar local DB secara otomatis.
