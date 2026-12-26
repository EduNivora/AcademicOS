# Known Limitations & Unverified Criteria

1. **Flutter/Dart Compilation & Tests Not Executed in Sandbox**: `flutter` and `dart` SDKs are absent from this VM; all Dart edits were statically verified for syntax and import integrity, and must be compiled/tested via `flutter analyze && flutter test` on your local machine.
2. **Neon `notices` Tests Pending `npm ci`**: `notices/app.test.mjs` and `token_verifier.test.mjs` require `hono` and `jose` from `node_modules` on Node `>=24`.
3. **Localization Incomplete**: 20 active screens remain Arabic-only and require migration to ARB/`gen_l10n` + `EdgeInsetsDirectional`.
4. **SQLite Unencrypted at Rest**: Deferred to Release 2 per `docs/SQLITE_ENCRYPTION_DECISION.md`.
5. **No Backup/Restore**: Explicitly excluded from Release 1 per `ARCHITECTURE.md`.
6. **God-File Decomposition Pending**: `home_screen.dart` (3,311L) and `academic_assistant_action_executor.dart` (2,086L) remain monolithic and should be split iteratively with widget tests.
7. **Neon AI Banned-User Check & Guest Rate-Limiting**: Recommended follow-up hardening before public scale.
