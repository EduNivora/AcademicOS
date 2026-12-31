# Actual Verification & Test Results

> **Golden Rule Compliance**: Only commands actually executed in this environment are marked PASS. Anything requiring Flutter/Dart SDK or `node_modules` is explicitly marked **UNVERIFIED (ENV BLOCKER)**.

## 1. Executed & Passed in This Environment
1. **`npm run check`** (Neon backend syntax check across all 6 `.mjs` files): **PASS (Exit 0)**.
2. **`node --test backend/neon/functions/ai/app.test.mjs`**: **PASS — 20/20 tests passed, 0 failed** (`227.6 ms`), verifying auth, JWT, Gemini payload, context bounds, secret masking, CORS, schedule image parsing, atomic minute/day quotas, rollback, and fail-closed behavior.
3. **Python Static Import & UTF-8 Integrity Audit** across all 12 created/modified Dart files: **PASS (0 broken relative imports)**.
4. **Hardcoded Secrets Regex Scan** across entire repository: **PASS (0 leaks found)**.

## 2. Blocked / Unverified (Require Local Flutter SDK & `npm install`)
- `flutter analyze`: **NOT RUN** (`flutter` binary not installed in VM).
- `flutter test`: **NOT RUN** (`flutter` binary not installed in VM — includes new `test/gpa_calculator_test.dart`).
- `flutter build apk --release`: **NOT RUN** (requires local Flutter + Android SDK + release keystore).
- `backend/neon/functions/notices/*.test.mjs`: **BLOCKED** (`ERR_MODULE_NOT_FOUND` for `hono`/`jose` because `node_modules` is not installed in VM; run `npm ci && npm test` locally on Node `>=24`).
