# Feature Timelines & Sprint Schedule

This document breaks down every feature across a **12-week (6 two-week sprints)** execution timeline, detailing ownership across layers, dependencies, and MVP vs. post-MVP prioritization.

## 1. Visual 12-Week Roadmap

```mermaid
flowchart TD
    S1["Sprint 1 (Weeks 1-2): Foundation, Auth, PostGIS Schema, MapLibre Base"]
    S2["Sprint 2 (Weeks 3-4): Photo Compression, Signed Uploads, Report Submission, GeoJSON Map Feed"]
    S3["Sprint 3 (Weeks 5-6): Duplicate Proximity, My Reports, Admin Triage Inbox, Work Order Creation"]
    S4["Sprint 4 (Weeks 7-8): Crew Dispatch UI, After-Repair Proof, Inspector Verification, Audit Logs"]
    S5["Sprint 5 (Weeks 9-10): OSM Road Snapping, Condition Score Layer, Analytics KPIs, Offline Queue"]
    S6["Sprint 6 (Weeks 11-12): Notifications, Security/RLS Audit, Load & E2E Tests, Production Deploy"]

    S1 --> S2 --> S3 --> S4 --> S5 --> S6
```

---

## 2. Feature-by-Feature Timeline Matrix

| ID | Feature | Layer(s) | Phase | Target Window | Priority | Depends On |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **F-01** | Monorepo, CI, Env & Secret Management | All | Phase 0 | Week 1 | P0 (MVP) | — |
| **F-02** | Supabase Auth (Email/OTP) & JWT Middleware | Flutter, TS, Supabase | Phase 0 | Week 1–2 | P0 (MVP) | F-01 |
| **F-03** | PostGIS Schema, Indexes & Initial Migrations | Supabase DB | Phase 0 | Week 1–2 | P0 (MVP) | F-01 |
| **F-04** | MapLibre SDK + OSM Base Map & GPS Centering | Flutter, MapLibre/OSM | Phase 0 | Week 2 | P0 (MVP) | F-01 |
| **F-05** | Client Photo Capture & JPEG Compression | Flutter | Phase 1 | Week 3 | P0 (MVP) | F-01 |
| **F-06** | Signed Upload/Download URL Service | TS, Supabase Storage | Phase 1 | Week 3 | P0 (MVP) | F-02, F-03 |
| **F-07** | Defect Report Creation Wizard & API | Flutter, TS, DB | Phase 1 | Week 3–4 | P0 (MVP) | F-04, F-05, F-06 |
| **F-08** | Bounding-Box GeoJSON Feed & Map Clustering | Flutter, MapLibre, TS | Phase 1 | Week 4–5 | P0 (MVP) | F-03, F-04, F-07 |
| **F-09** | 25m Duplicate Proximity Check (`ST_DWithin`) | TS, PostGIS | Phase 1 | Week 5 | P0 (MVP) | F-07 |
| **F-10** | Citizen "My Reports" & Status Timeline | Flutter, TS | Phase 1 | Week 5 | P0 (MVP) | F-07 |
| **F-11** | Admin Triage Inbox (Verify / Reject / Merge) | Flutter, TS, DB | Phase 2 | Week 6 | P0 (MVP) | F-09 |
| **F-12** | Work Order Creation & Crew Assignment | Flutter, TS, DB | Phase 2 | Week 6–7 | P0 (MVP) | F-11 |
| **F-13** | Field Crew Work Order Map & Queue | Flutter, MapLibre, TS | Phase 2 | Week 7 | P0 (MVP) | F-12 |
| **F-14** | Repair Execution & Mandatory After-Photo Proof | Flutter, TS, Storage | Phase 2 | Week 7–8 | P0 (MVP) | F-06, F-13 |
| **F-15** | Inspector Verification & Auto-Resolve Reports | Flutter, TS, DB | Phase 2 | Week 8 | P0 (MVP) | F-14 |
| **F-16** | Immutable Audit Trail (`audit_logs`) | TS, DB | Phase 2 | Week 8 | P1 | F-12 |
| **F-17** | OSM Road Segment Import & `ST_ClosestPoint` Snapping | TS, PostGIS, OSM | Phase 3 | Week 9 | P1 | F-03 |
| **F-18** | Road Condition LineString Overlay & Heatmap | MapLibre, TS | Phase 3 | Week 9–10 | P1 | F-08, F-17 |
| **F-19** | Operational Analytics & SLA Dashboard | Flutter, TS, DB | Phase 3 | Week 10 | P1 | F-15 |
| **F-20** | Offline Draft Queue & Auto-Sync Worker | Flutter (Drift) | Phase 3 | Week 10 | P1 | F-07, F-14 |
| **F-21** | Status Push / In-App Notifications | Flutter, TS, Supabase | Phase 4 | Week 11 | P2 | F-15 |
| **F-22** | RLS Audit, Rate Limiting & Orphan Media Cron | TS, Supabase | Phase 4 | Week 11 | P0 (Launch) | F-06, F-15 |
| **F-23** | Integration, Spatial Load & E2E Tests | All | Phase 4 | Week 11–12 | P0 (Launch) | All Core |
| **F-24** | Production Deployment, Monitoring & Store Build | All | Phase 4 | Week 12 | P0 (Launch) | F-22, F-23 |

---

## 3. Sprint-by-Sprint Breakdown

### Sprint 1 (Weeks 1–2): Platform Skeleton
- **Week 1**: Repo structure, Docker/local PostgreSQL or Supabase dev project, TypeScript Fastify/Express setup, Zod config, Flutter project with Riverpod + `go_router`.
- **Week 2**: Supabase Auth integration, `profiles` + `road_reports` PostGIS tables, MapLibre rendering OSM tiles with live GPS location button.
- **Milestone 1 Demo**: Sign in on Flutter, view live OSM map, verify JWT round-trip to TypeScript API.

### Sprint 2 (Weeks 3–4): Capture & Map Visualization
- **Week 3**: `POST /uploads/sign` endpoint, `road-media` bucket setup, Flutter camera picker + image compressor, Report Wizard UI.
- **Week 4**: `POST /reports` persistence, `GET /map/reports?bbox=...` GeoJSON endpoint, MapLibre GeoJSON source with cluster circles and severity pin icons.
- **Milestone 2 Demo**: Submit a pothole report with photo from phone and see it clustered on the map.

### Sprint 3 (Weeks 5–6): Deduplication & Triage
- **Week 5**: PostGIS 25m duplicate suggestion query, Citizen "My Reports" list & photo detail screen, map category/status filter chips.
- **Week 6**: Admin/Dispatcher triage view (merge duplicate, reject spam, promote to Work Order), Work Order creation API.
- **Milestone 3 Demo**: Dispatcher merges two nearby pothole reports into a single Work Order.

### Sprint 4 (Weeks 7–8): Field Crew & Closure Loop
- **Week 7**: Crew role navigation, assigned work order list/map, site check-in and `in_progress` transition.
- **Week 8**: Mandatory after-repair photo upload on `completed`, Inspector `verified` / `reopened` actions, automatic `road_reports` -> `resolved` cascade, `audit_logs` recording.
- **Milestone 4 Demo**: End-to-end repair lifecycle from citizen submission to inspector sign-off.

### Sprint 5 (Weeks 9–10): Geospatial Intelligence & Offline
- **Week 9**: Import local OSM roads into `road_segments`, auto-snap reports to nearest road name/segment, render road condition `LineString` overlay on MapLibre.
- **Week 10**: Admin analytics endpoints & charts (open issues, MTTR, SLA breaches), Flutter Drift offline queue for poor-signal field areas.
- **Milestone 5 Demo**: Create report in airplane mode, reconnect to sync, and view updated road segment & SLA dashboard.

### Sprint 6 (Weeks 11–12): Hardening & Release
- **Week 11**: Notifications on status changes, RLS verification, API rate limiting, orphan storage cleanup job, PostGIS `EXPLAIN ANALYZE` tuning.
- **Week 12**: Automated API + Flutter integration tests, production TypeScript deployment, OSM tile/PMTiles CDN setup, Android release build & documentation handoff.
- **Milestone 6 Demo**: Production-ready release candidate with test report.

---

## 4. Critical Path & Risk Buffers

| Risk Area | Impact on Timeline | Mitigation |
| :--- | :--- | :--- |
| **OSM Public Tile Rate Limits** | Map tiles throttled during testing/demo | Switch early (Sprint 1/2) to Protomaps/PMTiles or OpenFreeMap vector style instead of `tile.openstreetmap.org` |
| **MapLibre Native Build Issues (Android/iOS)** | Delays Sprint 1–2 mobile builds | Pin compatible `maplibre_gl` & Flutter SDK versions in Week 1 and verify physical device builds early |
| **GPS Drift / Inaccurate Pins** | Wrong road segment linkage | Always allow manual pin drag on MapLibre + 30m `ST_ClosestPoint` snapping on backend |
| **Offline Image Sync Conflicts** | Duplicate uploads on flaky networks | Generate client-side idempotency key (`client_report_id` UUID) on each draft report |

---

## 5. MVP Cut-Line (If Schedule Tightens)
If the project needs to ship in **8 weeks** instead of 12 (e.g., for an academic capstone deadline):
- **Keep (Must-Have MVP)**: Phases 0, 1, and 2 (`F-01` through `F-16`) + basic security hardening (`F-22`).
- **Defer to v1.1**: Road-segment condition scoring (`F-17`, `F-18`), full offline sync (`F-20`), and push notifications (`F-21`).
