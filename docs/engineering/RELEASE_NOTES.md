# Release Notes — AcademicOS v1.0.0+2 (Engineering Transformation Pass)

## Highlights
- **Accurate Multi-Scale GPA Engine**: Replaced hardcoded `92%` fallback and buggy `1.0` failing floor with `GpaCalculator` supporting 4.0, 5.0, and 100% scales.
- **Exams Module Unlocked**: Wired the previously unreachable `ExamPlanScreen` into the main navigation drawer.
- **Theme Persistence & Brand Alignment**: Dark mode now persists across restarts; `AppTheme` aligned with EduNivora Navy (`#0F2958`) / Royal Blue (`#1E3A8A`) + Amber (`#E5850A`) on clean white light surfaces.
- **Security Hardening**: Closed biometric PIN-lockout bypass, enabled `encryptedSharedPreferences` on Android, added JWKS key-rotation refresh in Neon AI function, and added 64 KB payload guards in Neon Notices.
- **Bug Fixes & Cleanup**: Fixed `LocalSummarizerService` heading detection, `AcademicActionExecutor` zero-duration schedule bug, populated Android R8 ProGuard keep rules, rebranded Windows metadata, and removed 3 orphaned files.
