# Product Requirements Document (PRD), User Stories & Gap Analysis

## 1. Product Vision & Scope
AcademicOS is a personal, offline-capable university workspace combining Academic Organization, Productivity, Academic Intelligence, Performance Estimation, and Privacy.

## 2. Prioritized Functional Requirements
- **P0 (Critical)**: Offline SQLite CRUD for courses, schedule, tasks, exams; accurate multi-scale GPA estimation without fabricated defaults; secure PIN/biometric app lock; R8-safe Android release build.
- **P1 (High)**: Full Arabic (RTL) + English (LTR) localization across all 30+ active screens via ARB/`gen_l10n`; theme persistence + `ThemeMode.system`; persistent AI chat history; SQLite foreign-key constraints in schema v15.
- **P2 (Medium)**: Dedicated GPA & Target Grade Simulator UI; standalone Notes workspace; Focus timer background persistence; visual analytics charts; tablet/desktop `NavigationRail`.
- **P3 (Low / Deferred per `docs/PRODUCT_SCOPE.md`)**: Backup/restore (explicitly excluded in Release 1), Web/Cloudflare Pages deployment, SQLite3MC at-rest encryption (Release 2 gate).

## 3. Core User Stories & Acceptance Criteria
1. **Student Grade Estimation**: *As a student*, I want my estimated GPA computed according to my university's scale (4.0 / 5.0 / 100%) with `--` shown when no grades exist, *so that* I never see fabricated scores like `92%`. -> **Implemented in `GpaCalculator` & `HomeScreen`**.
2. **Exam Planning**: *As a student*, I want to access my exam countdowns and exam plan from navigation, *so that* upcoming tests are visible. -> **Implemented by wiring `ExamPlanScreen` into the Home drawer**.
3. **Theme Persistence**: *As a student*, I want my Dark/Light theme choice to persist across app restarts. -> **Implemented in `lib/main.dart`**.
4. **Secure App Lock**: *As a student*, I want PIN lockout enforced consistently even if biometrics are enabled, *so that* brute-force lockouts cannot be bypassed. -> **Implemented in `AppLockService`**.
