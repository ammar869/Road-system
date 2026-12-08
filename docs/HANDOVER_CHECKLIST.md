# Flutter Frontend Handover Checklist

## Implemented frontend responsibilities

- [x] Five-role demo navigation.
- [x] Citizen dashboard, report wizard, local validation, area/road/category/severity selection, location/photo previews, report search/filter/details/timeline.
- [x] Admin queue search, review, verify, reject reason, duplicate preview.
- [x] Supervisor prioritized and assigned work, search, team overview, team/date assignment.
- [x] Crew open tasks/history, task detail/map preview, progress notes, sample evidence toggles.
- [x] Planner metrics, area filtering, hotspots, and team workload.
- [x] Shared Stone/Graphite/Lime Material 3 theme, responsive role navigation, notifications and profile/settings previews.
- [x] User guide, architecture, integration guide, audit, and test report.
- [x] Widget tests authored for core user flows.

## Simulated

- [x] Sign-in/account creation presentation and demo continuation (no authentication).
- [x] Reports, assignments, task statuses, notifications, and analytics use in-memory sample state.
- [x] Map pins, location details, image evidence, and photo attachment are illustrative/local UI state.
- [x] Admin decisions and crew updates are not persisted or authoritative.

## Requires backend/service agreement

- [ ] Authentication, user identity, profile, and role authorization.
- [ ] Report retrieval/submission and persistent status history.
- [ ] Duplicate detection, verification decisions, priority score, assignment rules, and delayed-work authority.
- [ ] Repair team directory and work assignment/update persistence.
- [ ] Planner analytics and notification delivery.
- [ ] Approved request/response contracts; see `BACKEND_INTEGRATION_GUIDE.md`.

## Requires device/platform integration

- [ ] Real GPS/location permission and selected coordinates.
- [ ] Approved MapLibre/OSM map tiles and attribution.
- [ ] Camera/gallery permissions, image handling/compression, and storage upload.
- [ ] Install and inspect a freshly built debug APK on the target Android phone.

## Remaining blockers

- [ ] Flutter `analyze`, `test`, and APK build have not completed in this environment.
- [ ] Full-project analyzer reports unresolved dependencies/imports in disconnected legacy prototype files; see `FRONTEND_AUDIT.md`.
- [ ] Widget tests are authored but have not been executed.
- [ ] Physical device visual and interaction verification remains pending.

## Integration touchpoints

- Citizen mock source and submission UI: `mobile/lib/features/citizen/`
- Admin/Supervisor/Crew/Planner mock source and UI: `mobile/lib/features/operations/`
- Brand and shared theme: `mobile/lib/app/theme.dart`
- Active role shell: `mobile/lib/features/dashboard/`
- Test suite: `mobile/test/`
- Integration contract notes: `docs/BACKEND_INTEGRATION_GUIDE.md`
