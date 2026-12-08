# RDRPS Frontend Features

All listed interactions are local UI previews. They do not authenticate, call a server, persist after process exit, or perform real map/media operations.

## Access and shared shell

- Sign-in and account-creation presentation with basic name/email validation.
- Explore-demo action opens the role selector without creating an account.
- Responsive role navigation for Citizen, Admin, Supervisor, Repair Team, and Planner.
- Central Material 3 theme and Stone (`#F1EFE7`), Graphite (`#2B2B2B`), Lime (`#D0F04A`) tokens.
- Mock role notifications and profile/settings sheets.

## Citizen

- Dashboard activity summary and recent report cards.
- Three-step damage report flow: area/road, map pin preview, category/severity/description/photo preview, review and local submission confirmation.
- Report list with status filters and search by title, road, area, or report ID.
- Report details with location preview, category/severity information, and status timeline.
- Notifications and demo profile/settings sheet.

## Admin

- Verification queue statistics and search.
- Report review dialog with severity and safety-risk controls and location/photo preview placeholders.
- Verify, reject with reason, and duplicate actions with a sample possible-match preview.

## Supervisor

- Prioritized verified queue and assigned-work tabs.
- Report search, team open-work overview, target-date indicators, and assignment flow with team/date selection.

## Repair Team / Crew

- Open tasks and task-history tabs, delayed-task labels, task details and map preview.
- Start and completion dialogs with work notes and local before/after photo attachment toggles.

## Planner

- Total/open/completed/delayed summary cards.
- Area report bars, area selector, priority hotspots, and workload by team.

## Not implemented

- Real sign-in/account creation, backend submission, database persistence, push notifications, GPS, MapLibre tiles, camera/gallery access, image uploads, authoritative verification, assignment, status transitions, or analytics APIs.
