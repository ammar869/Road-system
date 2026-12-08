# Backend Integration Guide

The current Flutter demo is intentionally local-only. It contains no active HTTP client, auth provider, database operation, or upload implementation. No API endpoint names or payload formats are assumed in this guide; contracts remain **pending backend agreement**.

## Replacement seams

| Frontend preview | Current location | Future integration responsibility | Contract |
| --- | --- | --- | --- |
| Demo identity and role selector | `features/auth/demo_access_screen.dart`, `features/dashboard/dashboard_screen.dart` | Replace demo entry with agreed sign-in/session UX and authoritative role loading. | Pending backend/auth agreement. |
| Citizen reports and local submit | `features/citizen/citizen_data.dart`, `report_wizard_screen.dart`, `my_reports_screen.dart` | Replace `MockCitizenReportRepository` with a report repository; map validated form fields to agreed submission contract. | Pending backend agreement. |
| Photo attachment preview | `features/citizen/report_wizard_screen.dart` | Request platform permission, capture/pick/prepare media, upload using the agreed storage flow, and associate returned media reference. | Pending storage/API agreement. |
| Location and map preview | `features/citizen/report_wizard_screen.dart`, `report_details_screen.dart` | Integrate selected location/coordinates and approved map source/attribution. | Pending map and location contract. |
| Admin triage | `features/operations/operations_workspace.dart` | Load review queue; submit severity, safety risk, approval/rejection, and duplicate decisions using approved status semantics. | Pending backend agreement. |
| Supervisor assignments | `features/operations/operations_workspace.dart` | Load teams and verified work; persist selected team and target date; refresh assignment state. | Pending backend agreement. |
| Crew task progress | `features/operations/operations_workspace.dart` | Load assigned tasks; persist status/notes and optional before/after evidence references. | Pending backend agreement. |
| Planner summaries | `features/operations/operations_workspace.dart` | Replace client-side sample aggregation with approved area, hotspot, delay, and workload summary contract. | Pending backend agreement. |

## Integration boundaries

- Authentication must be owned by the approved identity service; do not infer role solely from a client-side selection.
- Backend validation remains authoritative for report status, risk scoring, duplicate decisions, assignments, and analytics.
- Do not place credentials or privileged service keys in the Flutter app.
- Preserve loading, empty, retry, and error UI states when asynchronous repository methods are introduced.
- Keep sample repositories available for deterministic widget tests, with a documented choice between demo and remote repositories.

## Existing legacy code warning

The disconnected `app/providers.dart`, `app/router.dart`, `core/network/api_client.dart`, and old auth/map/report screens contain incomplete integrations and unresolved dependencies. Review and either migrate or retire them in a separately reviewed change before enabling any service integration. The active UI does not depend on them.
