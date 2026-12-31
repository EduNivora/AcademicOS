# System Architecture, ADRs & Technical Debt

## 1. Current Layered Architecture
- **Presentation (`lib/presentation/`)**: 30 active screens (post-orphan removal). Uses mixed state management: Riverpod in 5 files, raw `setState()` (186 calls across 28 files).
- **Domain (`lib/domain/`)**: Entities (`CourseEntity`, `TaskEntity`, `ExamEntity`, `UserEntity`), Repository contracts, UseCases, and AI intent/action executor.
- **Data (`lib/data/`)**: `DatabaseHelper` (SQLite v14, WAL, `PRAGMA foreign_keys = ON`), Local & Neon Remote DataSources, Models, Repository Implementations.
- **Core (`lib/core/`)**: Academic engines (`GpaCalculator`, `AcademicDashboardService`, `AcademicReportService`, `AcademicAssistantService`, `ScheduleConflictValidator`), Documents (`PdfTextExtractionService`, `DocumentSummaryService`), Security (`AppLockService`, `AuthSecureStorageService`, `SecureStorageService`), Theme, Localization, Notifications.
- **Cloud Backend (`backend/neon/`)**: Hono/Node Edge Functions (`notices`, `ai`) + PostgreSQL migrations (`0001`–`0003`).

## 2. Key Architecture Decisions (ADRs)
- **ADR-0001 (Existing)**: Neon Managed Auth + Notices separated from local academic SQLite data.
- **ADR-0002 (New — Unified GPA Engine)**: Consolidated conflicting 30/30/40 (`home_screen.dart`) vs. 33/33/33 (`academic_dashboard_service.dart`) grade calculations into `lib/core/academic/gpa_calculator.dart` supporting 4.0, 5.0, and 100% scales.
- **ADR-0003 (New — Configurable API Endpoints)**: `EdunivoraApiConfig` now supports `--dart-define` overrides (`EDUNIVORA_NOTICES_BASE_URL`, `EDUNIVORA_AI_BASE_URL`, `EDUNIVORA_AUTH_BASE_URL`) with existing Neon URLs as safe defaults.

## 3. Technical Debt Register
1. **God-File `home_screen.dart` (3,311L)** and **`academic_assistant_action_executor.dart` (2,086L)**: Split into feature widgets/controllers in next sprint.
2. **DI Split-Brain**: Wire `ProviderScope(overrides: [...])` in `main.dart` so `task_providers.dart` overrides replace manual prop-drilling.
3. **25 Direct `lib/data/` Imports in Presentation**: Route through domain repositories/use cases.
4. **74 Unformatted Dart Files (`CI-03`)**: Run `dart format lib test integration_test` on a machine with Dart SDK.
