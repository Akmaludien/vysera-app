# AI TOOL CALLING ENGINE SPECIFICATION

> **Phase**: Phase 86–100 (AI Runtime Deep Integration & LLM Tool Calling Engine)  
> **Governance Standard**: Clean Architecture (Data, Domain, Presentation)  
> **Status**: `🔒 Locked` Implementation Reference

---

## 🏛️ 1. Overview

Modul **AI Tool Calling Engine** memungkinkan AI Assistant memanggil fungsi internal aplikasi (Create Note, Add Task, Search Space) dan plugin terisolasi secara otomatis dengan jaminan persetujuan user.

```
+-----------------------------------------------------------------------+
|                       PRESENTATION & USER APPROVAL                    |
|           ToolExecutionTile | User Confirmation Modal Dialog          |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                    LLM TOOL CALLING & REGISTRY ENGINE                 |
|   `AITool` contract | LLMToolCallingEngine | PluginToolAdapter       |
+-----------------------------------------------------------------------+
```

---

## 🔒 2. Safety & Governance Guarantee

1. **User Confirmation**: Tindakan yang berpotensi merubah data memerlukan persetujuan user (*Approve & Execute*).
2. **Sandboxed Plugin Calling**: Eksekusi plugin dilakukan melalui `PluginToolAdapter` yang aman dari exception crash.
