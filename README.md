# Road Management System (RMS)

A mobile-first Road Management System for reporting, triaging, dispatching, and tracking road defects, maintenance work orders, and road network health.

## Technology Stack

| Layer | Selected Technology | Role |
| :--- | :--- | :--- |
| **Frontend** | Flutter | Cross-platform mobile app (Android & iOS) for citizens, field crews, and inspectors, plus responsive web admin view |
| **Map SDK** | MapLibre | Interactive vector/raster map rendering, clustering, custom road-segment overlays, and location picking |
| **Map Data** | OpenStreetMap (OSM) | Base street network, road geometry, and reverse geocoding / address context |
| **Backend** | TypeScript | REST API server handling business rules, role-based workflows, notifications, and geospatial aggregation |
| **Database** | Supabase PostgreSQL (+ PostGIS) | Relational & geospatial data store with Row-Level Security (RLS) and authentication |
| **Image Storage** | Supabase Storage | Object storage for geolocated defect photos, inspection attachments, and repair verification proofs |

## Documentation Index

### 1. System Architecture
- [Architecture Overview](docs/architecture.md) — End-to-end system diagram, request flows, authentication, and non-functional requirements.

### 2. System Parts (Component Specifications)
- [Frontend — Flutter](docs/parts/frontend-flutter.md) — App modules, state management, user roles, camera/GPS capture, and offline draft queue.
- [Mapping — MapLibre & OpenStreetMap](docs/parts/mapping-maplibre-osm.md) — Tile styling, GeoJSON layers, defect clustering, OSM road snapping, and attribution.
- [Backend — TypeScript API](docs/parts/backend-typescript.md) — Service architecture, endpoints, Supabase JWT validation, state transitions, and background jobs.
- [Database — Supabase PostgreSQL & PostGIS](docs/parts/database-supabase.md) — Entity-relationship diagram, schema DDL, spatial indexes, and RLS policies.
- [Image Storage — Supabase Storage](docs/parts/storage-supabase.md) — Bucket layout, signed URLs, compression pipeline, EXIF handling, and storage policies.

### 3. Planning, Phases & Timelines
- [Development Phases](docs/phases.md) — Phase 0 through Phase 4 breakdown, deliverables, and exit criteria.
- [Feature Timelines](docs/feature-timelines.md) — 12-week feature schedule, sprint roadmap, dependency graph, and MVP vs. post-MVP scope.

### 4. Team Collaboration & Git Workflow
- [Team Collaboration Plan & Git Guide](docs/team-workflow.md) — Parallel track ownership, contract-first sync, branching rules, conflict prevention, and safe PR/merge workflow.
