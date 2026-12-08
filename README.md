# Road Damage Reporting and Repair Prioritization System (RDRPS)

**Institution**: Military College of Signals (MCS), National University of Sciences & Technology (NUST)  
**Course**: Software Construction (PBL) — Submitted to **Lec Fawad Khan**

A centralized, map-enabled Road Damage Reporting and Repair Prioritization System (RDRPS) for collecting road defect reports, calculating transparent risk-based priority scores, dispatching repair teams, tracking repair progress, and generating area-wise maintenance reports.

## Technology Stack (Finalized)

> **Note**: This implementation uses the finalized **Flutter + MapLibre + OpenStreetMap + TypeScript + Supabase** stack, superseding earlier exploratory mentions (React Native / SQLite / Java) in the initial proposal draft.

| Layer | Selected Technology | Role |
| :--- | :--- | :--- |
| **Frontend** | Flutter | Cross-platform mobile & web client for citizens, administrators, supervisors, and repair teams |
| **Map SDK** | MapLibre | Interactive map rendering, severity pins, clustering, and road-segment overlays |
| **Map Data** | OpenStreetMap (OSM) | Street network geometry, area/road context, and attribution |
| **Backend** | TypeScript | REST API for validation, risk-based priority scoring, team assignment, and area summaries |
| **Database** | Supabase PostgreSQL (+ PostGIS) | Relational & spatial storage for reports, areas, teams, assignments, and status history |
| **Image Storage** | Supabase Storage | Private object storage for defect evidence and repair completion photographs |

## Team Members

| S. No | Name | CMS ID | Role | Primary Ownership |
| :---: | :--- | :---: | :--- | :--- |
| **1** | **Abdul Mohiz** | `534658` | API & Backend Developer | `backend/` TypeScript REST API, priority scoring, task management, signed storage URLs |
| **2** | **Alyan Khan** | `534669` | Database Developer | `supabase/` schema, PostGIS, tables (`users`, `areas`, `reports`, `teams`, `assignments`, `status_history`), RLS |
| **3** | **Ammar Hassan** | `534672` | UI Designer & Developer | `mobile/` Flutter screens, MapLibre OSM integration, UI & workflow design |
| **4** | **Haseeb Ahmad** | `510771` | Testing & Documentation Lead | `tests/`, `docs/manual/`, test cases, feature validation, screenshots, user guide, final report |
| **5** | **Rafeeq u Zaman** | `511043` | Project Analyst | Requirements gathering, stakeholder mapping, acceptance criteria, `shared/` API contracts |

## Documentation Index

### 0. Flutter Frontend Handover
- [Flutter Mobile README](mobile/README.md) — Local setup, run, test, and APK commands.
- [Frontend Audit](docs/FRONTEND_AUDIT.md) — Audit findings and resolved/unresolved status.
- [Frontend Features](docs/FRONTEND_FEATURES.md) — Implemented screens and simulated behavior by role.
- [Frontend Architecture](docs/FRONTEND_ARCHITECTURE.md) — Active app structure, navigation, state, and mock repositories.
- [Backend Integration Guide](docs/BACKEND_INTEGRATION_GUIDE.md) — Integration seams and contracts pending agreement.
- [Testing Report](docs/TESTING_REPORT.md) — Actual command outcomes and verification blockers.
- [Handover Checklist](docs/HANDOVER_CHECKLIST.md) — Implemented, simulated, and pending responsibilities.

### 1. System Architecture
- [Architecture Overview](docs/architecture.md) — End-to-end architecture, RDRPS stakeholders, risk-scoring flow, and security boundaries.

### 2. System Parts (Component Specifications)
- [Frontend — Flutter](docs/parts/frontend-flutter.md) — Role-based UI (Citizen, Admin, Supervisor, Repair Team, Planning), report wizard, and area dashboard.
- [Mapping — MapLibre & OpenStreetMap](docs/parts/mapping-maplibre-osm.md) — OSM base map, GeoJSON layers, severity pins, clustering, and road snapping.
- [Backend — TypeScript API](docs/parts/backend-typescript.md) — REST endpoints, risk-based priority formula, status transitions, and area-wise aggregation.
- [Database — Supabase PostgreSQL & PostGIS](docs/parts/database-supabase.md) — Schema DDL (`areas`, `road_reports`, `repair_teams`, `repair_assignments`, `status_history`), spatial indexes, and RLS.
- [Image Storage — Supabase Storage](docs/parts/storage-supabase.md) — Private `road-media` bucket, signed URLs, compression, and cleanup.

### 3. Planning, Phases & Timelines
- [Development Phases](docs/phases.md) — Course-aligned PBL phases (Oct 20 – Dec 3, 2026) and engineering deliverables.
- [Feature Timelines](docs/feature-timelines.md) — Feature matrix (`F-01` to `F-24`), Gantt schedule mapped to PBL deadlines, and MVP scope.

### 4. Team Collaboration & Git Workflow
- [Team Collaboration Plan & Git Guide](docs/team-workflow.md) — Parallel tracks for all 5 members, branch naming, PR/rebase workflow, and conflict prevention.
