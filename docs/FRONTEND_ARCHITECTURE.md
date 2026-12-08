# Flutter Frontend Architecture

## Active application structure

```text
mobile/lib/
  main.dart
  app/
    app.dart                 MaterialApp and shared theme hookup
    theme.dart               Central brand tokens and Material 3 styles
  features/
    auth/demo_access_screen.dart
    dashboard/dashboard_screen.dart
    citizen/                  Citizen widgets and mock report repository
    operations/               Role workspaces and mock work repository
```

There are older disconnected feature prototypes under `auth/`, `map/`, `reports/`, `admin_triage/`, `assignments/`, `app/router.dart`, `app/providers.dart`, and `core/network/`. They are not imported by the active entry path and have unresolved package/import issues. See [FRONTEND_AUDIT.md](FRONTEND_AUDIT.md).

## Navigation

`DashboardScreen` owns the active role selection. A NavigationRail is used at wider widths and a NavigationBar at compact widths. Citizen pages use Flutter `Navigator` routes for the report wizard and report details. The disconnected GoRouter prototype is not the active router.

## State and mock data

The active UI uses local widget state (`setState`, form state, tab controllers) and two mock repository objects:

- `MockCitizenReportRepository` owns sample citizen reports.
- `MockRoadWorkRepository` owns sample triage/assignment/task records and team labels.

Mutations are in-memory and reset when the process restarts. The repositories are the replacement seam for a later data-source/service implementation. Keep presentation screens independent of network response details.

## Reusable presentation

`AppTheme` defines shared color tokens, Material 3 surfaces, button styles, fields, navigation, and semantic colors. Citizen report tiles and operations status/severity/stat components are local feature-level widgets. Extract shared components into a `shared/widgets/` area if additional screens need the same presentation contract.

## Backend integration approach

1. Agree data contracts and status semantics with backend/database owners.
2. Introduce repository interfaces around the two mock repositories.
3. Implement remote repository adapters and loading/empty/error states without moving transport logic into widgets.
4. Preserve screen callbacks and model boundaries while replacing local mutations with async repository commands.
5. Add contract-level tests only after request/response definitions are approved.

No Riverpod provider or GoRouter is used by the active shell. Avoid adding either until shared state or deep-link requirements justify it. Do not wire the disconnected service prototype into the active app without reviewing its authentication and API behavior.
