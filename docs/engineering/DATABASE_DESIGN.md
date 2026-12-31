# Database Design — SQLite (Local) & Neon PostgreSQL (Cloud)

## 1. Local SQLite (`lib/data/database/database_helper.dart`, Schema v14)
- **Engine**: `sqflite` (Android) / `sqflite_common_ffi` (Desktop/Tests) / `sqflite_common_ffi_web` (Web), WAL journal mode, `PRAGMA foreign_keys = ON`.
- **Core Tables**: `courses`, `tasks`, `exams`, `schedule`, `course_materials` (lazy BLOB reads), `academic_terms`, `student_profile`, `assistant_action_runs`, `assistant_action_steps`.
- **Verified Gaps for Next Schema Migration (v15)**:
  1. Add explicit `FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE` on `tasks`, `exams`, `schedule`, and `course_materials` (currently only `assistant_action_steps` declares a FK).
  2. Replace `ConflictAlgorithm.replace` with `ConflictAlgorithm.abort` on single-row inserts to prevent silent ID-collision overwrites.
  3. Normalize `courses.semester` string linkage to nullable `term_id INTEGER REFERENCES academic_terms(id)`.
  4. Consolidate duplicate `deleteCourse` and `deleteCourseCascade` methods.
- **Encryption at Rest**: Explicitly **NOT IMPLEMENTED** in Release 1 (`docs/SQLITE_ENCRYPTION_DECISION.md`); deferred to Release 2 pending SQLite3MC gate verification.

## 2. Cloud Neon PostgreSQL (`backend/neon/migrations/`)
- `0001_initial.sql`: `app_users`, `announcements`, `announcement_reads`, `announcement_admin_audit`.
- `0002_neon_auth_and_delivery.sql`: Neon Auth UUID linkage & delivery metrics.
- `0003_ai_usage_windows.sql`: Atomic per-account minute/day AI quota counters (pending production `psql` apply).
- `operations/bootstrap_first_admin.sql`: Transactional `EXCLUSIVE MODE` first-admin bootstrap.
