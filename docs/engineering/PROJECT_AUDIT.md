# Complete Product & Codebase Audit (Phase 1)

## 1. Functionality Matrix (12 Product Modules)

| # | Module | Status | Primary Files | Verified Gaps & Fixes Applied |
|---|---|---|---|---|
| A | Dashboard | Working (Monolithic) | `lib/presentation/home/home_screen.dart` (3,311L), `academic_dashboard_service.dart` | **Fixed**: Removed fabricated `'92%'` GPA fallback; unified grade math via `GpaCalculator`; wired `ExamPlanScreen` into drawer. Remaining: decompose 3,311L monolith. |
| B | Courses | Working (Arabic-only) | `lib/presentation/course/{course_list,course_detail,add_edit_course}_screen.dart` | Full CRUD + tabs. Remaining: English localization (`isArabic` missing). |
| C | Timetable | Working (Arabic-only) | `lib/presentation/schedule/weekly_schedule_screen.dart` (853L), `schedule_conflict_validator.dart` | Conflict validation solid. **Fixed**: `AcademicActionExecutor` zero-duration schedule bug. Remaining: i18n & DST notification verification. |
| D | Tasks & Assignments | Working (Cleaned) | `lib/presentation/task/add_edit_task_screen.dart` (559L) | **Fixed**: Removed orphaned duplicate `lib/presentation/tasks/add_task_screen.dart` (0 imports). Remaining: i18n. |
| E | Exams & Grades | **Repaired (Exams wired + GPA Engine added)** | `lib/presentation/exam/exam_plan_screen.dart` (602L), `lib/core/academic/gpa_calculator.dart` | **Fixed**: Wired previously unreachable `ExamPlanScreen` into Home drawer; built multi-scale `GpaCalculator` (4.0, 5.0, 100%) with `0.0` failing floor + unit tests. Remaining: dedicated GPA/Grade Simulator UI screen. |
| F | Study Planner | Partial (Arabic-only) | `lib/presentation/study_plan/study_planner_screen.dart` (466L) | Routed from Home. Remaining: persistence verification & i18n. |
| G | Focus & Pomodoro | Partial (Arabic-only) | `lib/presentation/focus/focus_timer_screen.dart` (544L) | Routed from drawer. Remaining: timer state restoration across OS process kill & i18n. |
| H | Smart Academic Assistant | Working (Local + Neon) | `academic_ai_screen.dart` (1,172L), `academic_assistant_*`, `backend/neon/functions/ai/` | **Fixed**: Externalized `GEMINI_MODEL`, added forced JWKS refresh on key rotation, fixed `LocalSummarizerService` heading detection. Remaining: persistent chat history & Neon migration `0003` prod deploy. |
| I | Documents & Notes | Partial (Docs strong; standalone Notes missing) | `course/document_viewer_screen.dart`, `course_materials_tab.dart`, `core/documents/*` | **Fixed**: Removed 2 orphaned 3-line shims under `presentation/courses/`. Remaining: standalone Notes module. |
| J | Notifications | Partial | `communications_screen.dart`, `upcoming_notifications_screen.dart`, `notification_service.dart` | Remaining: i18n on sub-screens & exact-alarm Android 14+ device verification. |
| K | Analytics & Reports | Partial (Text Reports) | `academic_reports_screen.dart`, `academic_report_service.dart` | Evidence-based text reports with TXT export. Remaining: visual charts & i18n. |
| L | Settings & Personalization | Improved | `settings_screen.dart`, `lib/main.dart`, `app_lock_settings_screen.dart` | **Fixed**: Dark mode preference now persists via `SharedPreferences` (`edunivora_dark_mode_v1`). Remaining: `ThemeMode.system` UI selector. |

## 2. Known Issues & Stale Documentation Drift
1. `AGENTS.md` references non-existent legacy paths (`lib/services/database_helper.dart`, `lib/models/task_model.dart`).
2. `README.md` lists non-existent screens (`presentation/gpa/`, `presentation/grade_simulator/`, `presentation/terms/academic_terms_screen.dart`).
3. `docs/ANDROID_PRE_BUILD_AUDIT.md` references `.github/workflows/android-production-release.yml`, which is absent from the snapshot.
4. `lib/presentation/` contains 25 direct `lib/data/` imports violating Clean Architecture boundaries.
5. `lib/providers/task_providers.dart` defines `courseUseCasesProvider` / `authUseCasesProvider` throwing `UnimplementedError` while `main.dart` prop-drills instances manually.
