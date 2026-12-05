# Part 4: Database — Supabase PostgreSQL & PostGIS

## 1. Responsibilities
Supabase PostgreSQL serves as the single source of truth for users, road network segments, defect reports, work orders, inspections, and audit history. Enabling the `postgis` extension allows native spatial indexing and distance calculations.

## 2. Entity-Relationship Model

```mermaid
erDiagram
    PROFILES ||--o{ ROAD_REPORTS : submits
    PROFILES ||--o{ WORK_ORDERS : assigned_to
    ROAD_SEGMENTS ||--o{ ROAD_REPORTS : located_on
    ROAD_SEGMENTS ||--o{ INSPECTIONS : audited_by
    ROAD_REPORTS ||--o{ REPORT_PHOTOS : has
    WORK_ORDERS ||--o{ ROAD_REPORTS : bundles
    WORK_ORDERS ||--o{ WORK_ORDER_PHOTOS : has
    WORK_ORDERS ||--o{ AUDIT_LOGS : tracks

    PROFILES {
        uuid id PK
        text full_name
        text role
        text phone
        timestamptz created_at
    }
    ROAD_SEGMENTS {
        uuid id PK
        bigint osm_way_id
        text road_name
        text road_class
        geometry geom
        int condition_score
        timestamptz last_inspected_at
    }
    ROAD_REPORTS {
        uuid id PK
        uuid reporter_id FK
        uuid road_segment_id FK
        uuid work_order_id FK
        uuid duplicate_of_id FK
        text category
        text severity
        text status
        geography location
        text address_label
        text description
        timestamptz created_at
    }
    WORK_ORDERS {
        uuid id PK
        uuid assigned_crew_id FK
        uuid created_by FK
        text title
        text priority
        text status
        timestamptz due_at
        timestamptz completed_at
    }
```

## 3. Core Schema DDL (PostgreSQL + PostGIS)

```sql
-- Enable PostGIS for spatial types and indexes
CREATE EXTENSION IF NOT EXISTS postgis;

-- User profiles linked 1:1 to auth.users
CREATE TABLE public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('citizen', 'crew', 'inspector', 'admin')) DEFAULT 'citizen',
    phone TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Road segments imported from OpenStreetMap
CREATE TABLE public.road_segments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    osm_way_id BIGINT UNIQUE,
    road_name TEXT,
    road_class TEXT NOT NULL DEFAULT 'residential',
    geom GEOMETRY(LineString, 4326) NOT NULL,
    condition_score INTEGER NOT NULL DEFAULT 100 CHECK (condition_score BETWEEN 0 AND 100),
    last_inspected_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_road_segments_geom ON public.road_segments USING GIST (geom);

-- Work orders grouping one or more road reports
CREATE TABLE public.work_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    assigned_crew_id UUID REFERENCES public.profiles(id),
    created_by UUID NOT NULL REFERENCES public.profiles(id),
    priority TEXT NOT NULL CHECK (priority IN ('low', 'medium', 'high', 'critical')),
    status TEXT NOT NULL CHECK (status IN ('open', 'assigned', 'in_progress', 'completed', 'verified', 'reopened')) DEFAULT 'open',
    due_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Citizen and inspector defect reports
CREATE TABLE public.road_reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reporter_id UUID NOT NULL REFERENCES public.profiles(id),
    road_segment_id UUID REFERENCES public.road_segments(id),
    work_order_id UUID REFERENCES public.work_orders(id),
    duplicate_of_id UUID REFERENCES public.road_reports(id),
    category TEXT NOT NULL CHECK (category IN ('pothole', 'crack', 'flooding', 'signage', 'marking', 'obstruction')),
    severity TEXT NOT NULL CHECK (severity IN ('low', 'medium', 'high', 'critical')),
    status TEXT NOT NULL CHECK (status IN ('submitted', 'under_review', 'verified', 'duplicate', 'rejected', 'scheduled', 'resolved')) DEFAULT 'submitted',
    location GEOGRAPHY(Point, 4326) NOT NULL,
    address_label TEXT,
    description TEXT,
    confirmation_count INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_road_reports_location ON public.road_reports USING GIST (location);
CREATE INDEX idx_road_reports_status_severity ON public.road_reports (status, severity);

-- Photo metadata referencing Supabase Storage object paths
CREATE TABLE public.report_photos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    report_id UUID NOT NULL REFERENCES public.road_reports(id) ON DELETE CASCADE,
    storage_path TEXT NOT NULL,
    photo_type TEXT NOT NULL CHECK (photo_type IN ('before', 'after', 'inspection')),
    uploaded_by UUID NOT NULL REFERENCES public.profiles(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Immutable audit trail for state & assignment changes
CREATE TABLE public.audit_logs (
    id BIGSERIAL PRIMARY KEY,
    entity_type TEXT NOT NULL,
    entity_id UUID NOT NULL,
    actor_id UUID NOT NULL REFERENCES public.profiles(id),
    action TEXT NOT NULL,
    old_state JSONB,
    new_state JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

## 4. Row-Level Security (RLS) Strategy
Even though mutations go through the TypeScript backend (using a privileged pool or service role), RLS is enabled on all `public` tables to prevent unauthorized direct reads via Supabase client SDKs:
- `profiles`: Users can read their own profile; `admin` and `inspector` can read crew profiles for assignment.
- `road_reports`: Authenticated users can read non-rejected reports; citizens can only view private drafts/rejected items they submitted.
- `work_orders`: Crews can read work orders where `assigned_crew_id = auth.uid()`; `admin` and `inspector` can read all.
- `audit_logs`: Readable only by `admin` and `inspector`; insert-only from backend.

## 5. Migrations & Seed Data
- Manage schema changes as sequential SQL migrations under `supabase/migrations/` (using Supabase CLI).
- Import initial OSM road network geometry for the target municipality/campus using `osm2pgsql` or `ogr2ogr` into `road_segments`.
