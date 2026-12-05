# System Architecture Overview

## 1. High-Level Architecture

The Road Management System separates client presentation, map rendering, business logic, relational/geospatial persistence, and binary media storage into clear layers.

```mermaid
flowchart TB
    subgraph Client["Flutter Application (Android / iOS / Web)"]
        UI["Role-Based UI (Citizen, Field Crew, Dispatcher)"]
        MapSDK["MapLibre SDK"]
        LocalQueue["Local Offline Queue (SQLite / Hive)"]
    end

    subgraph ExternalMaps["Map & Geo Services"]
        OSM["OpenStreetMap Tile / Vector Server"]
        Nominatim["OSM Nominatim / Geocoding"]
    end

    subgraph Backend["TypeScript Backend (Node.js)"]
        API["REST API (Fastify / Express + Zod)"]
        Workflow["Work Order & Triage Engine"]
        GeoService["PostGIS Query & Snapping Service"]
    end

    subgraph Supabase["Supabase Platform"]
        Auth["Supabase Auth (JWT)"]
        PG["PostgreSQL + PostGIS"]
        Storage["Supabase Storage (Buckets)"]
    end

    UI --> MapSDK
    UI --> LocalQueue
    MapSDK -->|Fetch Map Tiles| OSM
    UI -->|Authenticate| Auth
    UI -->|Upload / Fetch Photos via Signed URLs| Storage
    UI -->|HTTPS JSON + Bearer JWT| API
    API -->|Verify JWT| Auth
    API -->|Reverse Geocode / Snap| Nominatim
    API --> Workflow
    API --> GeoService
    Workflow --> PG
    GeoService --> PG
```

## 2. Core User Roles

| Role | Primary Responsibilities | Primary Platform |
| :--- | :--- | :--- |
| **Citizen / Reporter** | Submit geolocated road issue reports (potholes, cracks, flooding, damaged signage), attach photos, track status | Flutter Mobile |
| **Dispatcher / Admin** | Review incoming reports, deduplicate nearby issues, assign priority, create and dispatch work orders | Flutter Web / Tablet |
| **Field Crew** | View assigned work orders on map, navigate to site, update repair progress, upload before/after proof photos | Flutter Mobile |
| **Road Inspector** | Conduct scheduled road condition audits, score road segments, close verified repairs | Flutter Mobile / Tablet |

## 3. End-to-End Request Flows

### 3.1 Defect Report Submission Flow

```mermaid
sequenceDiagram
    actor User as Citizen (Flutter)
    participant Auth as Supabase Auth
    participant API as TypeScript Backend
    participant Storage as Supabase Storage
    participant DB as Supabase PostgreSQL

    User->>Auth: Sign in (Email / OTP / OAuth)
    Auth-->>User: Access JWT
    User->>User: Capture photo + GPS coords + MapLibre pin
    User->>API: POST /api/v1/uploads/sign (file metadata)
    API->>Storage: Create signed upload URL
    Storage-->>API: Signed URL + object path
    API-->>User: Signed URL + object path
    User->>Storage: PUT compressed JPEG image
    User->>API: POST /api/v1/reports (category, severity, lat, lng, imagePath)
    API->>DB: Check nearby duplicates via PostGIS ST_DWithin
    API->>DB: Insert road_report + audit log
    DB-->>API: Created report record
    API-->>User: 201 Created (report ID & status)
```

### 3.2 Authentication & Authorization Boundary
1. **Authentication**: Handled by Supabase Auth. Clients sign in directly using the Supabase Flutter SDK and receive a short-lived JWT containing `sub` (user ID) and custom `app_metadata.role`.
2. **Backend Verification**: The TypeScript API validates the `Authorization: Bearer <jwt>` header against Supabase's JWT secret / JWKS endpoint on every protected route.
3. **Database Enforcement**: PostgreSQL Row-Level Security (RLS) acts as a second defense layer if direct Supabase client reads (e.g., Realtime subscriptions) are enabled. Write mutations requiring state-machine validation (e.g., closing a work order) go strictly through the TypeScript backend.

## 4. Key Architectural Decisions

- **TypeScript Backend over Pure BaaS**: Business logic such as duplicate-report clustering (`ST_DWithin`), work-order SLA calculation, state-machine validation, and signed URL issuance lives in TypeScript rather than scattered database triggers or client code.
- **PostGIS for Spatial Integrity**: All coordinates use `GEOGRAPHY(Point, 4326)` or `GEOMETRY(LineString, 4326)` so distance queries (meters), bounding-box viewport loading, and road-segment matching execute natively in PostgreSQL.
- **MapLibre + OSM Independence**: Decoupling the map renderer (MapLibre) from proprietary map SDKs avoids per-seat licensing lock-in and lets the app swap tile providers or serve self-hosted OSM vector tiles later.

## 5. Non-Functional Targets

| Attribute | Target |
| :--- | :--- |
| **Map Viewport Load** | < 500 ms for up to 1,000 clustered markers within bounding box |
| **Photo Upload Size** | Client-compressed to <= 800 KB per photo before upload |
| **API Availability** | Stateless TypeScript service ready for horizontal scaling behind TLS |
| **Offline Resilience** | Field crew & citizen drafts stored locally and synced when connectivity returns |
