# Part 3: Backend — TypeScript API Service

## 1. Responsibilities
The TypeScript backend enforces all domain rules, geospatial workflows, authorization checks, and external integrations between Flutter clients and Supabase.

Key responsibilities:
- Validate incoming Supabase JWTs and enforce role-based access control (RBAC).
- Validate request payloads using strict runtime schemas (`zod`).
- Execute spatial queries against Supabase PostgreSQL + PostGIS (bounding box queries, duplicate detection, road snapping).
- Manage the lifecycle state machines for `RoadReport` and `WorkOrder`.
- Issue short-lived signed upload/download URLs for Supabase Storage.
- Emit audit logs for every status or assignment change.

## 2. Recommended Tech Stack & Project Structure

- **Runtime**: Node.js 22 LTS + TypeScript 5.x (strict mode)
- **Web Framework**: Fastify (high throughput, built-in schema hooks) or Express
- **Validation**: `zod`
- **Database Client**: `pg` / `postgres.js` (for raw PostGIS SQL) or Drizzle ORM + raw SQL helpers for spatial functions
- **Supabase Admin SDK**: `@supabase/supabase-js` (service role key, strictly server-side, for signed storage URLs & auth verification)

```text
backend/
├── src/
│   ├── server.ts
│   ├── app.ts
│   ├── config/
│   │   └── env.ts               # Validated environment variables
│   ├── middleware/
│   │   ├── auth.ts              # Supabase JWT verification
│   │   └── requireRole.ts       # RBAC guard (citizen, crew, inspector, admin)
│   ├── modules/
│   │   ├── reports/             # Report CRUD, duplicate check, GeoJSON feed
│   │   ├── work-orders/         # Triage, crew assignment, state transitions
│   │   ├── roads/               # Road segments, condition scoring, snapping
│   │   ├── uploads/             # Signed URL generation & photo metadata
│   │   └── analytics/           # SLA metrics, district heatmaps, KPIs
│   ├── db/
│   │   └── pool.ts              # PostgreSQL connection pool
│   └── utils/
│       ├── errors.ts            # Standardized RFC-7807 / JSON error responses
│       └── geojson.ts           # PostGIS row -> GeoJSON FeatureCollection mapper
├── package.json
└── tsconfig.json
```

## 3. Core REST API Endpoints (`/api/v1`)

| Method | Endpoint | Allowed Roles | Purpose |
| :--- | :--- | :--- | :--- |
| `GET` | `/health` | Public | Liveness & DB connectivity check |
| `POST` | `/uploads/sign` | Authenticated | Request signed Supabase Storage upload URL |
| `GET` | `/map/reports` | Authenticated | Fetch GeoJSON `FeatureCollection` within `bbox` & filters |
| `POST` | `/reports` | Citizen, Inspector, Admin | Create defect report + run 25m duplicate proximity check |
| `GET` | `/reports/:id` | Authenticated | Fetch full report details, photo URLs, and history |
| `PATCH` | `/reports/:id/triage` | Admin | Verify, mark duplicate (`duplicate_of_id`), or reject report |
| `POST` | `/work-orders` | Admin | Create work order from one or more verified reports |
| `GET` | `/work-orders` | Crew, Admin, Inspector | List work orders (crews see assigned; admins see all) |
| `PATCH` | `/work-orders/:id/status` | Crew, Admin, Inspector | Transition status (`assigned` -> `in_progress` -> `completed` -> `verified`) |
| `GET` | `/roads/segments` | Authenticated | GeoJSON of road segments with condition index |
| `GET` | `/analytics/summary` | Admin, Inspector | Open defects by severity, average resolution time, SLA compliance |

## 4. State Machines

### 4.1 Report Lifecycle
`submitted` -> `under_review` -> `verified` (or `duplicate` / `rejected`) -> `scheduled` -> `resolved`

### 4.2 Work Order Lifecycle
`open` -> `assigned` -> `in_progress` -> `completed` (requires >= 1 after-photo) -> `verified` (closed by Inspector/Admin) or `reopened`

Invalid transitions (e.g., a Citizen attempting to mark a Work Order `verified`, or a Crew marking `completed` without an after-photo) return `409 Conflict` or `403 Forbidden`.

## 5. Duplicate Detection & Road Snapping Logic
1. When `POST /reports` receives `(lat, lng, category)`:
   - Query `road_reports` using `ST_DWithin(location, ST_SetSRID(ST_MakePoint($lng, $lat), 4326)::geography, 25)` where `status NOT IN ('resolved', 'rejected')` and `category = $category`.
   - If matches exist, attach `possible_duplicate_ids` to the response/admin triage view (or increment `upvotes` / `confirmation_count` if confirmed by the user).
2. Simultaneously query `road_segments` for the nearest road within 30m (`ST_DWithin`) to auto-populate `road_segment_id` and `road_name`.
