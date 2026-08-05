# AUTOMATION ENGINE & WORKFLOW BUILDER SPECIFICATION

> **Phase**: Phase 136–145 (Automation Engine & Workflow Builder)  
> **Governance Standard**: Clean Architecture (Data, Domain, Presentation)  
> **Status**: `🔒 Locked` Implementation Reference

---

## 🏛️ 1. Overview

Modul **Automation Engine** mengelola evaluasi aturan peristiwa lokal (*Rule Trigger Engine*), eksekusi alur kerja otomatisasi (*Workflow Engine*), dan penjadwalan cron lokal (*CronTaskScheduler*).

```
+-----------------------------------------------------------------------+
|                    PRESENTATION & WORKFLOW BUILDER                    |
|           WorkflowBuilderScreen | RuleTileCard Visual Pipeline        |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                 RULE TRIGGER & WORKFLOW EXECUTION ENGINE              |
|   RuleTriggerService | WorkflowEngine | CronTaskScheduler            |
+-----------------------------------------------------------------------+
```

---

## 🔒 2. Safety & Local Execution Guarantee

1. **Local Rule Pipeline**: Seluruh pemicu peristiwa (*onNoteCreated*, *onTaskOverdue*, *onFileUploaded*) dievaluasi secara lokal tanpa bergantung pada layanan eksternal.
