# AI MODULE ARCHITECTURE SPECIFICATION

> **Phase**: Phase 31–34 (AI Core Foundation & BYO LLM Adapters)  
> **Governance Standard**: Clean Architecture (Data, Domain, Presentation)  
> **Status**: `🔒 Locked` Implementation Reference

---

## 🏛️ 1. Overview

Modul **AI Engine** menyediakan abstraksi LLM terisolasi (Bring Your Own Key) untuk 4 provider utama:
1. **OpenAI** (gpt-4o / gpt-4o-mini)
2. **Anthropic Claude** (claude-3-5-sonnet)
3. **Google Gemini** (gemini-1.5-pro)
4. **Ollama Local** (llama3:8b — 100% Offline)

```
+-----------------------------------------------------------------------+
|                       PRESENTATION LAYER (UI & State)                 |
|            AIAssistantView | BYOKeyInputTile | Token Counter          |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                    DOMAIN & SERVICE LAYER (Adapters & Factory)         |
|   IAIProviderAdapter | AIServiceFactory | OpenAI | Claude | Gemini   |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                     SECURITY GUARANTEE (BYO Key)                      |
|       API Keys stored locally in Encrypted Secure Storage             |
|       Zero key leakage in console logs or error traces                |
+-----------------------------------------------------------------------+
```

---

## 🔒 2. Security & Local Guarantee

1. **No Intermediate Cloud**: Komunikasi terjadi langsung dari perangkat user ke API provider (atau Ollama lokal).
2. **Key Protection**: API Key tidak pernah dicatat dalam log file atau exception trace.
