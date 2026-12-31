# Environment Audit — EduNivora AcademicOS (Phase 0)

## 1. Execution Environment Findings
- **Source Artifact**: `AcademicOS-main.zip` (GitHub snapshot; no `.git` directory included).
- **OS & Disk**: Linux x86_64 (`20G` volume, `18G` free).
- **Installed Toolchains**:
  - `node`: `v18.20.4` (`package.json` specifies `>=24`).
  - `npm`: installed (no `node_modules/` pre-installed in archive).
  - `python3`, `git`, `java`: installed.
- **Missing Toolchains (Hard Local Verification Blockers)**:
  - `flutter`: **NOT INSTALLED** (project requires Flutter `>=3.32.0`).
  - `dart`: **NOT INSTALLED** (project requires Dart `>=3.8.0 <4.0.0`).
  - `gradle` / `adb` / `sqlite3`: **NOT INSTALLED**.

## 2. Repository Inventory (Baseline vs. Post-Transformation)
- **Dart Source (`lib/`)**: 107 files baseline -> **105 files** post-cleanup (`+1` new `gpa_calculator.dart`, `-3` verified 0-import orphaned files removed).
- **Dart Tests (`test/` + `integration_test/`)**: 40 files baseline -> **41 files** (`+1` new `test/gpa_calculator_test.dart`).
- **Neon Backend (`backend/neon/`)**: 14 files (SQL migrations `0001`–`0003`, `notices` & `ai` Edge Functions, `bootstrap_first_admin.sql`).
- **Documentation (`docs/`)**: 18 baseline files preserved untouched + 17 new engineering documents in `docs/engineering/`.

## 3. Baseline Log Snapshots
- `analysis_log.txt`: UTF-16LE Windows snapshot listing 103 issues (1 error, 34 warnings, 68 infos). Verified stale against current source (`withOpacity`, `Color.value`, `print`, and `Map<String, dynamic>` error were already resolved in later commits).
- `test-output.txt`: Single-file test output (`database_schema_test.dart`: `+1: All tests passed!`).
- `testlog.txt`: Empty (0 bytes).
