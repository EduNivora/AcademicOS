# Multi-Layer Testing Strategy

## 1. Current Test Inventory
- **41 Dart test files** (`39` in `test/` including new `gpa_calculator_test.dart`, `2` in `integration_test/`), **197+ unit/widget test cases**.
- **3 Node.js backend test suites** (`backend/neon/functions/ai/app.test.mjs`, `notices/app.test.mjs`, `notices/token_verifier.test.mjs`).

## 2. Critical User Journeys (19 CUJs) Coverage Gaps to Close
- **Covered (Unit/Integration)**: Install/Init, Auth KDF/Neon mocks, Academic Profile, Add Course, Schedule Conflict, Create Task, Upload/View Doc, AI Action Executor, Language Locale, DB Restart Persistence, Logout.
- **Newly Covered**: GPA Calculation (`test/gpa_calculator_test.dart`).
- **Remaining Gaps**: Focus Timer widget/state tests, Theme persistence widget test, Exam CRUD/provider tests, Grade recording UI test, Full offline-mode E2E test. (CUJ #17 Restore Data is explicitly out of scope per `ARCHITECTURE.md`.)
