# Flutter Frontend Audit

Audit scope: `mobile/` frontend sources, Android project configuration, tests, assets, and frontend documentation. Backend, database, and Supabase files were not modified.

## Checklist

| Finding | Resolution / current state |
| --- | --- |
| Android project scaffold absent at the start of frontend work | Android scaffold is present under `mobile/android/`; local properties point to the configured Flutter and Android SDK paths. |
| Default generated counter test did not match the RDRPS app | Replaced with RDRPS widget tests for access presentation, role navigation, reporting validation/search, admin verification, supervisor assignment, and crew progress. Tests are authored but not executed in this environment. |
| Citizen data and operations records were embedded in UI-facing static sample lists | Sample records now live in `MockCitizenReportRepository` and `MockRoadWorkRepository`, separate from presentation widgets. These repositories are in-memory demo sources. |
| Role screens lacked profile/notification access outside Citizen | Added mock notification sheets and profile/settings sheets to role navigation; Citizen profile and notification actions are interactive. |
| Citizen report list lacked search and report categories | Added search and category selection; category appears in report review/details. |
| Admin review lacked rejection reason and contextual previews | Added severity/safety-risk review, location/photo preview placeholders, duplicate-match preview, rejection reason validation, and queue search. |
| Supervisor lacked queue search/team overview | Added search and team workload chips; verified report assignment uses a team picker and date picker. |
| Crew lacked history, task details, and before/after evidence controls | Added task details/map preview, open/history tabs, progress notes, and local before/after photo toggles. |
| Planner lacked area filtering | Added an area selector that filters summary metrics, hotspot cards, and team work counts. |
| Existing disconnected legacy screens still import undeclared packages and include missing imports/routes | **Unresolved.** See `app/providers.dart`, `app/router.dart`, `core/network/api_client.dart`, `features/auth/`, `features/map/`, `features/reports/`, `features/admin_triage/`, and `features/assignments/`. These files are not imported by the current `main.dart` demo entry point. They were left intact to avoid discarding user work or enabling real services outside scope. |
| Legacy router references a missing Analytics screen and providers have an unimplemented router provider | **Unresolved in the disconnected legacy prototype.** The active demo navigation is the role selector in `features/dashboard/dashboard_screen.dart`. |
| Authentication/MapLibre/API packages are absent from `pubspec.yaml` | Intentionally not added: the active app uses mock presentation only; adding packages would not repair all disconnected legacy references and would introduce unused dependencies. |
| No image/font asset bundle exists | No bundled image or font assets are required by current UI; photos/maps use labeled local preview widgets. |
| Full responsive/device inspection | **Pending.** Flutter CLI commands stall in this execution environment; no APK/device verification is claimed. |

## Current active entry path

`lib/main.dart` → `RdrpsApp` → `DemoAccessScreen` → `DashboardScreen` → Citizen or Operations role workspace. This path uses Flutter Material widgets and local mock repositories only.
