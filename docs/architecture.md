# System Architecture Overview — RDRPS

## 1. High-Level Architecture

The Road Damage Reporting and Repair Prioritization System (RDRPS) separates client UI, interactive OpenStreetMap rendering, risk-prioritization business logic, relational/geospatial persistence, and binary photo storage into clean layers.

```mermaid
flowchart TB
    subgraph Client["Flutter Application (Mobile & Web)"]
        UI["Role-Based UI (Citizen, Admin, Supervisor, Repair Team, Planner)"]
        MapSDK["MapLibre SDK"]
        LocalQueue["Local Offline Draft Queue (Drift)"]
    end

    subgraph ExternalMaps["Map & Geo Services"]
        OSM["OpenStreetMap Tile / Vector Server"]
        Nominatim["OSM Nominatim / Reverse Geocoding"]
    end

    subgraph Backend["TypeScript Backend (Node.js)"]
        API["REST API (Fastify / Express + Zod)"]
        Priority["Risk-Based Priority Scoring Engine"]
        Workflow["Assignment & Status State Machine"]
        GeoService["PostGIS Query & Area Aggregation"]
    end

    subgraph Supabase["Supabase Platform"]
        Auth["Supabase Auth (JWT)"]
        PG["PostgreSQL + PostGIS"]
        Storage["Supabase Storage (road-media)"]
    end

    UI --> MapSDK
    UI --> LocalQueue
    MapSDK -->|Fetch OSM Tiles| OSM
    UI -->|Authenticate| Auth
    UI -->|Signed Photo Upload / Read| Storage
    UI -->|HTTPS JSON + Bearer JWT| API
    API -->|Verify JWT| Auth
    API -->|Road Context| Nominatim
    API --> Priority
    API --> Workflow
    API --> GeoService
    Priority --> PG
    Workflow --> PG
    GeoService --> PG
```

## 2. Stakeholders & System Roles

| Stakeholder | System Role Key | Core Responsibilities |
| :--- | :--- | :--- |
| **Citizens / Commuters** | `citizen` | Submit road defect reports (road name, area, description, severity, optional photo, map pin) and track status by unique report ID |
| **Municipal Administrator** | `admin` | Verify reports, adjust severity, manage users & areas, review priority scores, mark duplicates/rejected, and generate reports |
| **Road Maintenance Supervisor** | `supervisor` | Review prioritized cases, assign tasks to repair teams, set target dates, flag delayed tasks, and monitor workload |
| **Repair Team Members** | `crew` | View assigned tasks, update progress (`Assigned` -> `In Progress` -> `Completed`), record completion notes and proof photos |
| **Planning / Management Staff** | `planner` | View area-wise maintenance dashboards, recurring defect hotspots, and service performance summaries |

## 3. Core End-to-End Workflows

### 3.1 Reporting & Risk Prioritization Flow

```mermaid
sequenceDiagram
    actor Citizen
    participant Auth as Supabase Auth
    participant API as TypeScript Backend
    participant Storage as Supabase Storage
    participant DB as Supabase PostgreSQL

    Citizen->>Auth: Sign in (Email / OTP)
    Auth-->>Citizen: Access JWT
    Citizen->>Citizen: Enter road name, area, description, severity + pick MapLibre pin
    opt Optional Photo Attached
        Citizen->>API: POST /api/v1/uploads/sign
        API->>Storage: Create signed upload URL
        Storage-->>API: Signed URL + path
        API-->>Citizen: Signed URL + path
        Citizen->>Storage: PUT compressed image
    end
    Citizen->>API: POST /api/v1/reports
    API->>DB: Check nearby duplicates via PostGIS ST_DWithin (25m)
    API->>API: Calculate initial Priority Score (severity + area traffic + safety risk)
    API->>DB: Insert road_report + status_history (Pending Review)
    DB-->>API: Unique Report ID + Record
    API-->>Citizen: 201 Created (Report ID, status, priority)
```

### 3.2 Authentication & Authorization Boundary
1. **Authentication**: Supabase Auth issues signed JWTs containing user identity (`sub`) and role metadata (`citizen`, `admin`, `supervisor`, `crew`, `planner`).
2. **Backend Enforcement**: Every protected route in the TypeScript API verifies the `Authorization: Bearer <jwt>` token and enforces role permissions.
3. **Database Protection**: PostgreSQL Row-Level Security (RLS) restricts direct read access, while all state transitions, priority calculations, and assignments flow through the TypeScript API.

## 4. Risk-Based Repair Prioritization Overview
To help authorities address urgent defects first despite limited budgets and teams, RDRPS computes a transparent **Priority Score (0–100)** from configurable risk weights:
- **Defect Severity** (reported & admin-verified: `Low`, `Medium`, `High`, `Critical`)
- **Road / Traffic Importance** (highway, arterial, collector, or local/residential weight from `areas` / `road_segments`)
- **Safety Risk Factor** (e.g., hazard near schools/hospitals, flooding, or high pedestrian/cyclist exposure)
- **Age / Confirmation Boost** (duplicate confirmations or overdue days)

The resulting score maps to four priority tiers: **Critical** (`80–100`), **High** (`60–79`), **Medium** (`35–59`), and **Low** (`0–34`).

## 5. Key Architectural Decisions
- **Manual + Map Hybrid Location**: Supports both MapLibre GPS pinning and manual road/area entry so the prototype works reliably even without live sensor hardware or perfect GPS fixes.
- **TypeScript Domain Layer**: Centralizes the prioritization formula, assignment rules, delayed-task flagging, and area-wise summaries in strongly typed services.
- **PostGIS Spatial Readiness**: Stores optional/pinned coordinates as `GEOGRAPHY(Point, 4326)` for clustering and duplicate detection while keeping `area_id` and `road_name` first-class fields for structured area reporting.
