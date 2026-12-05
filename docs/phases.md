# Development Phases & Delivery Roadmap

This roadmap organizes the Road Management System into five sequential phases (Phase 0 through Phase 4) designed for a 12-week delivery cycle. Each phase produces a testable, deployable increment.

```mermaid
flowchart LR
    P0["Phase 0: Foundation & Setup (Weeks 1-2)"] --> P1["Phase 1: Core Reporting MVP (Weeks 3-5)"]
    P1 --> P2["Phase 2: Triage & Work Orders (Weeks 6-8)"]
    P2 --> P3["Phase 3: Road Network, Analytics & Offline (Weeks 9-10)"]
    P3 --> P4["Phase 4: Hardening, QA & Launch (Weeks 11-12)"]
```

---

## Phase 0: Foundation & Environment Setup (Weeks 1–2)
**Goal**: Establish repositories, Supabase project, PostgreSQL/PostGIS schema, TypeScript API skeleton, and Flutter app shell with MapLibre rendering OSM tiles.

### Key Deliverables
- Monorepo or multi-repo workspace (`mobile/`, `backend/`, `supabase/`) with CI linting and typechecking.
- Supabase project provisioned with PostGIS enabled, initial migrations (`profiles`, `road_reports`, `road_segments`, `report_photos`), and `road-media` private storage bucket.
- TypeScript backend running locally/staging with `/health` endpoint and Supabase JWT verification middleware.
- Flutter app configured with `supabase_flutter`, Riverpod, `go_router`, and MapLibre rendering OpenStreetMap base map + attribution.

### Exit Criteria
- A test user can sign up/sign in via Supabase Auth in Flutter, receive a JWT, call an authenticated TypeScript `/me` endpoint, and view an OSM MapLibre map centered on their GPS coordinates.

---

## Phase 1: Core Defect Reporting MVP (Weeks 3–5)
**Goal**: Deliver the end-to-end citizen reporting loop—capturing defects with photos and map pins, storing them in PostGIS, and viewing them as clustered markers.

### Key Deliverables
- **Signed Upload Flow**: TypeScript `POST /uploads/sign` + Flutter image capture, compression (`<= 800 KB`), and direct upload to Supabase Storage.
- **Report Creation**: Flutter multi-step report wizard (photo, draggable MapLibre pin, category, severity, description) calling `POST /reports`.
- **Spatial Map Feed**: TypeScript `GET /map/reports?bbox=...` returning GeoJSON `FeatureCollection`; MapLibre clustering and severity-colored pins.
- **Duplicate Proximity Check**: PostGIS `ST_DWithin` check within 25 meters on report submission.
- **My Reports View**: List and detail view with signed thumbnail/full-res photos and status timeline.

### Exit Criteria
- A citizen can submit a geolocated defect report with a compressed photo and immediately see it appear on the MapLibre map for other users.

---

## Phase 2: Dispatch, Triage & Field Operations (Weeks 6–8)
**Goal**: Enable Admins/Dispatchers to triage reports into Work Orders and Field Crews to execute and document repairs.

### Key Deliverables
- **Admin Triage Queue**: Review `submitted` reports, verify or reject, merge nearby duplicates (`duplicate_of_id`), and bundle reports into a `WorkOrder`.
- **Work Order Management**: Assign work orders to crews, set priority and SLA due dates, and track state transitions in `audit_logs`.
- **Field Crew Mode**: Role-switched Flutter UI displaying assigned work orders on MapLibre, site proximity check-in, status updates (`assigned` -> `in_progress` -> `completed`), and mandatory after-repair photo upload.
- **Inspector Verification**: Inspector role ability to verify completed repairs (`completed` -> `verified`) or reopen defective work (`reopened`), automatically marking linked `road_reports` as `resolved`.

### Exit Criteria
- Full closed-loop lifecycle verified: Citizen report -> Admin triage -> Work order assignment -> Field crew repair + after photo -> Inspector verification -> Report marked `resolved`.

---

## Phase 3: Road Network Overlays, Analytics & Offline Support (Weeks 9–10)
**Goal**: Add road-segment intelligence from OpenStreetMap, operational analytics, and offline field resilience.

### Key Deliverables
- **OSM Road Segment Import & Snapping**: Seed `road_segments` from OSM regional extracts; snap incoming reports to nearest road segment via `ST_ClosestPoint`.
- **Road Condition Layer**: Color-coded `LineString` overlay in MapLibre showing `condition_score` per road segment and heatmap toggle for defect density.
- **Analytics Dashboard**: TypeScript `/analytics/summary` powering admin KPIs (open defects by severity, mean time to repair, SLA compliance rate, top recurring road segments).
- **Offline Draft Queue**: Flutter local persistence (`drift`) allowing citizens and crews to queue reports/updates without connectivity and auto-sync upon reconnection.
- **Push / In-App Notifications**: Notify citizens when their report moves to `scheduled` or `resolved`, and crews on new assignments.

### Exit Criteria
- Reports automatically link to named OSM road segments, offline drafts sync cleanly after toggling airplane mode, and admin analytics reflect live database metrics.

---

## Phase 4: Hardening, Testing & Production Launch (Weeks 11–12)
**Goal**: Validate security, performance, and reliability before production rollout.

### Key Deliverables
- **Security & RLS Audit**: Penetration/verification tests on Supabase RLS policies, signed URL expiration, role escalation guards, and API rate limiting.
- **Performance Tuning**: Verify PostGIS `GIST` index usage (`EXPLAIN ANALYZE`) under 10k+ seeded reports; validate MapLibre frame rates and tile bandwidth.
- **Automated Test Suite**: TypeScript unit + integration tests (Vitest/Supertest against test DB) and Flutter widget + golden/integration tests for core flows.
- **Deployment & Monitoring**: Deploy TypeScript backend (containerized/cloud run/fly.io), configure structured logging, error tracking, orphan-image cleanup cron, and build Android APK/AAB + Web Admin bundle.

### Exit Criteria
- Zero P0/P1 defects, all API state transitions and RLS checks covered by automated tests, and production environment live with backup/monitoring enabled.
