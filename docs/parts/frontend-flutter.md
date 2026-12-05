# Part 1: Frontend — Flutter Application

## 1. Responsibilities
The Flutter application serves as the single client codebase for Citizens, Field Crews, and Dispatchers/Admins across Android, iOS, and Web.

Key responsibilities:
- Authenticate users via `supabase_flutter`.
- Render interactive road maps and overlays using MapLibre (`maplibre_gl`).
- Capture defect photos, compress images locally, and attach GPS coordinates.
- Support role-adaptive navigation and workflows.
- Queue draft reports and field updates offline when cellular coverage is poor.

## 2. Recommended Flutter Module Structure

```text
lib/
├── main.dart
├── app/
│   ├── router.dart              # Role-aware routing (go_router)
│   ├── theme.dart               # Design tokens & status color palette
│   └── providers.dart           # Dependency injection (Riverpod)
├── core/
│   ├── network/
│   │   ├── api_client.dart      # Dio HTTP client with Supabase JWT interceptor
│   │   └── connectivity.dart    # Network state listener
│   ├── storage/
│   │   └── offline_queue.dart   # Local SQLite/Drift store for pending reports
│   └── utils/
│       ├── image_compressor.dart
│       └── location_service.dart
├── features/
│   ├── auth/                    # Login, registration, role hydration
│   ├── map/                     # MapLibre controller, filters, marker sheets
│   ├── reports/                 # Report creation wizard, list, detail timeline
│   ├── work_orders/             # Crew task list, status updates, proof capture
│   └── admin_dashboard/         # Triage queue, assignment modal, SLA alerts
└── shared/
    └── widgets/                 # Status badges, photo viewer, loading states
```

## 3. Key Packages

| Capability | Package | Purpose |
| :--- | :--- | :--- |
| **Map Rendering** | `maplibre_gl` | Native OpenGL/Metal map rendering with GeoJSON sources |
| **State Management** | `flutter_riverpod` | Predictable async state, caching, and role-based provider scoping |
| **Navigation** | `go_router` | Deep links to reports/work orders and role-guarded routes |
| **HTTP Client** | `dio` | Interceptors for attaching Bearer JWT and retry/backoff |
| **Auth & Realtime** | `supabase_flutter` | Auth session persistence and optional status updates |
| **Location** | `geolocator` | High-accuracy GPS fix for defect pinning and crew check-in |
| **Camera & Compression** | `image_picker`, `flutter_image_compress` | Capture photos and resize to max 1600px / <= 800 KB |
| **Offline Persistence** | `drift` (or `hive_ce`) | Local storage for un-synced report drafts and crew updates |

## 4. Role-Based UI Flows

### 4.1 Citizen Flow
1. **Map Home**: Displays nearby reported issues clustered by density and filtered by status (`Open`, `In Progress`, `Resolved`).
2. **Report Defect Wizard**:
   - Step 1: Capture or select 1–3 photos.
   - Step 2: Confirm pin location on MapLibre (defaults to current GPS, draggable to exact road spot).
   - Step 3: Select category (`Pothole`, `Surface Crack`, `Drainage/Flooding`, `Damaged Sign`, `Road Marking`) and perceived severity (`Low`, `Medium`, `High`, `Critical`).
   - Step 4: Submit (or save to offline queue if offline).
3. **My Reports**: Track lifecycle timeline from submission through verification and repair completion.

### 4.2 Field Crew Flow
1. **Assigned Queue**: List and map view of work orders sorted by priority and distance.
2. **Site Check-In**: Verify proximity to the work order coordinates before starting work.
3. **Repair Execution**: Transition status (`Assigned` -> `In Progress` -> `Completed`) and attach mandatory "after repair" photos.

### 4.3 Dispatcher / Admin Flow
1. **Triage Inbox**: View unverified reports, inspect duplicate suggestions within 25 meters, and either merge, reject, or promote to a Work Order.
2. **Dispatch Board**: Assign work orders to crews, set target SLA deadlines, and filter by district or road class.

## 5. Offline-First Sync Strategy
- **Draft Creation**: When offline, the app writes the JSON payload and local compressed image path into the local `offline_queue` table with state `PENDING_UPLOAD`.
- **Background Sync**: When `connectivity` emits an online state, the sync worker processes queued items sequentially:
  1. Requests a signed upload URL from the TypeScript backend.
  2. Uploads the image to Supabase Storage.
  3. Submits the report payload with the returned storage path.
  4. Marks the local record `SYNCED` and clears temporary cached images.
