# LOCAL BACKUP & RESTORE TECHNICAL WORKFLOW

> **Document Version**: v1.0  
> **Target Scope**: Local Workspace Backup & Recovery Architecture  
> **Security Grade**: AES-256 Encrypted Local Storage  
> **Primary Ownership**: Antigravity (QA & Architecture Auditor)

---

## 📌 1. Overview

Sistem **Backup & Restore** pada Vysera dirancang untuk memberikan jaminan keamanan data pribadi pengguna tanpa tergantung pada server cloud pihak ketiga (*Offline-First & Local Data Ownership*). Pengguna dapat melakukan pencadangan otomatis maupun manual ke dalam berkas arsip lokal terenkripsi.

---

## 🏗️ 2. Backup File Manifest Schema

Setiap berkas pencadangan (`.vysera_backup`) dikemas dalam format arsip terenkripsi yang berisi Manifest Metadata:

```json
{
  "backupId": "vysera_backup_20260805_153000",
  "appVersion": "1.0.0+1",
  "createdAt": "2026-08-05T15:30:00Z",
  "scope": "fullWorkspace",
  "totalItems": 142,
  "sizeInBytes": 4587520,
  "isEncrypted": true,
  "checksumHex": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
}
```

---

## 🔄 3. Backup & Restore Execution Flow

```
[ User Requests Backup ]
          │
          ▼
[ Collect Workspace Data ] (SQLite/Isar DB + Settings + Custom Plugins)
          │
          ▼
[ Generate Manifest ] (Calculate checksum & items count)
          │
          ▼
[ AES-256 Encryption ] (User Local Key Derivation)
          │
          ▼
[ Write Archive File ] (.vysera_backup saved to Local Storage)
```

```
[ User Requests Restore ]
          │
          ▼
[ Select Archive File ] (.vysera_backup)
          │
          ▼
[ Decrypt & Verify Checksum ] (Fail-safe validation)
          │
          ▼
[ Atomic Transaction Restore ] (Rollback on error)
          │
          ▼
[ Reload Riverpod State & UI ]
```

---

## 🛡️ 4. Security & Privacy Guarantees

1. **AES-256 Encryption**: Seluruh arsip backup disandikan menggunakan kunci enkripsi simetris yang diturunkan secara lokal.
2. **Atomic Restore Guarantee**: Proses pemulihan data dilakukan dalam satu *database transaction atomic*. Jika terjadi kegagalan di tengah jalan, sistem akan melakukan *rollback* otomatis tanpa merusak data yang ada.
3. **No Cloud Dependency**: File backup disimpan langsung di direktori lokal pilihan pengguna (misal: USB Drive, folder dokumen lokal).
