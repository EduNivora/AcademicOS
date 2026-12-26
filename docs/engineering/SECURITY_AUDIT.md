# Security & Privacy Audit + Threat Model

## 1. Verified Strengths
- **Zero Hardcoded Secrets**: Regex scan across `lib/`, `backend/`, `scripts/`, `android/`, `web/`, `windows/` confirmed 0 leaked API keys, tokens, or DB credentials.
- **Strong Local KDF**: `AuthSecureStorageService` uses **Argon2id** (`m=19456 KiB, t=2, p=1, hashLength=32`), CSPRNG 16-byte salts, constant-time byte comparisons, and exponential PIN lockout (30s–900s).
- **Android Manifest Hygiene**: `android:allowBackup="false"`, `FileProvider` & notification receivers `exported="false"`, no cleartext HTTP traffic.
- **AI Privacy Boundary**: Gemini Interactions API uses `store: false`, excludes document BLOBs/raw text from default context, and local execution ledger stores metadata only.

## 2. Security Fixes Implemented in This Cycle
1. **Biometric Lockout Bypass Fixed (`lib/core/security/app_lock_service.dart`)**: `authenticateBiometric()` now checks `getPinLockoutRemaining()` before triggering biometric prompt; tightened Argon2id prefix check to `'argon2id$'`.
2. **EncryptedSharedPreferences Enforced (`secure_storage_service.dart` & `auth_secure_storage_service.dart`)**: Explicitly enabled `AndroidOptions(encryptedSharedPreferences: true)`.
3. **JWKS Key Rotation Resilience (`backend/neon/functions/ai/app.mjs`)**: Added forced 1-shot JWKS cache refresh on unknown `kid`.
4. **Payload Size Guard (`backend/neon/functions/notices/app.mjs`)**: Enforced 64 KB `Content-Length` limit (`413 payload_too_large`) on admin create/update endpoints.

## 3. Remaining Security Risks (Threat Model)
- **T1 — Device Physical Compromise**: SQLite database is unencrypted at rest (Release 2 SQLite3MC gate).
- **T2 — Banned User AI Access**: `backend/neon/functions/ai/app.mjs` does not yet query `neon_auth."user".banned` like `notices/app.mjs` does.
- **T3 — Guest Metric Abuse**: `/v1/announcements/:id/guest-view` and `guest-delivered` lack IP/rate limiting.
