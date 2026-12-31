# Project Overview — EduNivora AcademicOS

**AcademicOS** (by EduNivora) is a local-first, guest-first Personal Academic Workspace built with Flutter/Dart and backed by optional Neon PostgreSQL & Edge Functions for authentication, official announcements, and bounded AI assistance.

## Core Identity
- **Target User**: University student managing courses, schedules, tasks, exams, study plans, focus sessions, academic files, and progress from a single device.
- **Explicit Boundary**: Personal student workspace — NOT a university-wide institutional ERP.
- **Zero-Cost Local-First Architecture**: Core academic data resides in local SQLite (`DatabaseHelper`, schema v14) so students operate offline without mandatory cloud accounts.
- **Optional Cloud Layer**: Neon Auth (EdDSA/JWKS), Neon Notices (`backend/neon/functions/notices/`), and Neon AI Gateway (`backend/neon/functions/ai/` with Gemini Interactions API and `store: false`).
