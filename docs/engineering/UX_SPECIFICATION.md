# UX Audit, User Journeys & Specification

## 1. UX Friction Points Identified
1. **Unreachable Exams Screen**: `ExamPlanScreen` existed (602L) with 0 navigation entry points -> **Fixed** (wired into Home drawer).
2. **Mixed Bottom Navigation Semantics**: `home_screen.dart` bottom nav mixes in-place tab switches (Home, Tasks) with `Navigator.push` (Schedule, Reports) and Drawer open (More). Recommended target: `IndexedStack` for primary tabs + adaptive `NavigationRail` on widths `>= 720dp`.
3. **Localization Gap**: 20 active screens lack `isArabic` switching and remain Arabic-only when English is selected; 45 physical `EdgeInsets.only(left:/right:)` calls should migrate to `EdgeInsetsDirectional`.
4. **Hardcoded `TextDirection.ltr` Overrides**: 8 occurrences in `home_screen.dart` (including bottom nav row) should respect active `Directionality`.
5. **Responsive Breakpoints**: Only 15 `MediaQuery`/`LayoutBuilder` calls exist across 16,120 presentation lines; add tablet/desktop multi-column grids.
6. **Empty & Error States**: Adopt `EduEmptyState` and `EduErrorState` consistently inside `home_screen.dart`.
