# STREAMING & PROMPT TEMPLATES ENGINE SPECIFICATION

> **Phase**: Phase 35–38 (Streaming UI & Prompt Templates Engine)  
> **Governance Standard**: Clean Architecture (Data, Domain, Presentation)  
> **Status**: `🔒 Locked` Implementation Reference

---

## 🏛️ 1. Overview

Modul **Prompt Templates & Context Injector** menyediakan formatting prompt otomatis dan injeksi metadata workspace (Spaces, Notes, Tasks) ke dalam LLM request stream.

---

## ⚙️ 2. Key Components

- **`PromptTemplatesEngine`** (`lib/core/services/ai/prompt_templates_engine.dart`): Template system prompt terdefinisi (Summarize, Task Extractor, Code Review).
- **`ContextInjector`** (`lib/core/services/ai/context_injector.dart`): Menggabungkan konteks aktif ke system prompt LLM.
- **`StreamingChatBubble`** (`lib/features/ai/widgets/streaming_chat_bubble.dart`): Bubble UI dengan animasi token stream dan tombol Stop/Retry.
- **`PromptTemplatePicker`** (`lib/features/ai/widgets/prompt_template_picker.dart`): Action chips picker template prompt.
