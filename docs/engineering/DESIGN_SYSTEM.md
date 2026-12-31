# UI Design System — EduNivora AcademicOS

## 1. Brand Color Tokens (`lib/core/theme/app_theme.dart` — Updated)
Aligned with EduNivora's brand Navy/Royal Blue + Amber/Orange identity on clean light surfaces (eliminating off-brand Indigo `#5B6CFF` and Green `#10B981`):

| Token | Hex | Role |
|---|---|---|
| `AppTheme.primary` | `#0F2958` | Deep Navy primary brand & headers |
| `AppTheme.primaryStrong` | `#1E3A8A` | Royal Blue interactive accents |
| `AppTheme.primarySoft` | `#DBEAFE` | Soft blue highlight surfaces |
| `AppTheme.accent` | `#E5850A` | Warm Amber/Orange brand accent |
| `AppTheme.warning` | `#D97706` | Amber warning & attention states |
| `AppTheme.success` | `#0284C7` | Sky/Royal confirmation (no green) |
| `AppTheme.danger` | `#DC2626` | Error & destructive actions |
| Light Scaffold | `#FFFFFF` | Clean high-contrast light surface |
| Dark Surface | `#0F172A` / `#1E293B` | High-contrast dark surfaces |

## 2. Shared Component Inventory (`lib/core/widgets/edunivora_ui.dart`)
- `EduSectionHeader`, `EduSurfaceCard`, `EduEmptyState`, `EduErrorState`, `EduDraftBanner`, `EduBrandMark`, `EduBrandFooter`.
- **Spacing & Radii**: `radiusSm=12`, `radiusMd=16`, `radiusLg=22`; `spacingSm=8`, `spacingMd=16`, `spacingLg=24`.

## 3. Remaining Visual Cleanup Backlog
- Replace remaining inline `Color(0x...)` (98 in `home_screen.dart`) and hardcoded `Colors.green`/`Colors.teal` calls across secondary screens with `AppTheme` tokens.
- Bundle Arabic/Latin font family (e.g., `Cairo` or `IBM Plex Sans Arabic` + `Inter`) in `pubspec.yaml`.
