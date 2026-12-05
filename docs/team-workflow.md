# Team Collaboration Plan & Git Branching Guide

This guide explains how multiple developers can build the Road Management System **in parallel** across Flutter, MapLibre/OSM, TypeScript, and Supabase without overwriting each other's work or running into painful merge conflicts.

---

## 1. Monorepo Folder Isolation

Keeping each stack layer in its own top-level folder prevents developers on different layers from touching the same files:

```text
road-system/
├── mobile/          # Flutter app + MapLibre integration (Frontend & Map Devs)
├── backend/         # TypeScript REST API & business logic (Backend Devs)
├── supabase/        # SQL migrations, PostGIS functions, seed data (DB/Infra Devs)
├── shared/          # API contract specs (OpenAPI / JSON schemas / GeoJSON examples)
└── docs/            # Architecture, part specs, timelines, and workflow guides
```

**Golden Rule**: A single Pull Request (PR) should touch **one layer** whenever possible (for example, only `backend/` or only `mobile/`). Cross-layer changes should be split into two small PRs unless they are tightly coupled.

---

## 2. Parallel Work Plan (How Devs Work at the Same Time)

Before starting a sprint, the team spends **30–60 minutes** agreeing on the **API & Schema Contract** in `shared/` (request JSON, response JSON, status enums, and GeoJSON shape). Once the contract is merged into `main`, every developer works independently in parallel:

| Track / Role | Folder Ownership | Can Work Independently Using | Parallel Deliverables |
| :--- | :--- | :--- | :--- |
| **Track A: Database & Storage** | `supabase/` | Local Supabase CLI / Postgres | SQL migrations, PostGIS indexes, RLS policies, `road-media` bucket rules |
| **Track B: TypeScript Backend** | `backend/` | Agreed `shared/` contract + local Postgres | Zod schemas, JWT middleware, REST endpoints, `ST_DWithin` / GeoJSON queries |
| **Track C: Flutter Core & Auth** | `mobile/lib/core/`, `features/auth/`, `reports/` | Mock JSON fixtures matching `shared/` | Auth flow, photo capture + compression, report wizard, offline queue |
| **Track D: MapLibre & OSM** | `mobile/lib/features/map/` | Static GeoJSON sample file | OSM style JSON, clustering layer, severity pins, `bbox` debounce controller |

### Syncing Tracks Without Blocking
- **Frontend never waits for Backend**: Flutter developers build repositories against an interface (`ReportsDataSource`) with a `MockReportsDataSource` returning sample JSON from `shared/` until the TypeScript endpoint is merged.
- **Backend never waits for Frontend**: Backend developers verify endpoints using automated tests (`Vitest` + `Supertest`) or REST clients (`curl` / Bruno / Postman).
- **Integration happens via small PRs**: As soon as a backend endpoint is merged to `main`, the Flutter dev switches the repository flag from mock to live HTTP in a small follow-up PR.

---

## 3. Branching Strategy (Short-Lived Feature Branches)

Use **GitHub Flow** with a single always-deployable `main` branch and short-lived task branches. Avoid long-lived team branches (`dev-ali`, `frontend-v2`), which cause massive end-of-week merge conflicts.

```mermaid
gitGraph
    commit id: "main: initial docs"
    branch feat/supabase-schema
    checkout feat/supabase-schema
    commit id: "add postgis tables"
    checkout main
    branch feat/flutter-maplibre
    checkout feat/flutter-maplibre
    commit id: "add osm map view"
    checkout main
    merge feat/supabase-schema id: "PR #1 (Squash)"
    checkout feat/flutter-maplibre
    commit id: "rebase onto main + add clusters"
    checkout main
    merge feat/flutter-maplibre id: "PR #2 (Squash)"
```

### Branch Naming Convention
Format: `<type>/<scope>-<short-description>` (all lowercase, hyphens only)

| Prefix | When to Use | Example |
| :--- | :--- | :--- |
| `feat/` | New feature or endpoint | `feat/backend-report-endpoint`, `feat/mobile-map-clusters` |
| `fix/` | Bug fix | `fix/mobile-gps-permission`, `fix/backend-jwt-expiry` |
| `db/` | Supabase SQL migration or RLS update | `db/add-work-orders-table` |
| `docs/` | Documentation updates | `docs/update-api-endpoints` |
| `chore/` | Tooling, CI, dependency bumps | `chore/setup-eslint-ci` |

### Branch Lifetime Rule
- Keep each branch scoped to **1–2 days of work** (roughly **< 400 lines changed**).
- Never commit directly to `main`.
- Delete remote and local branches immediately after merging.

---

## 4. Step-by-Step Daily Git Workflow

### Step 1: Start Every Task from Latest `main`
```bash
git checkout main
git pull origin main
git checkout -b feat/mobile-report-wizard
```

### Step 2: Commit Small, Clear Changes
Use [Conventional Commits](https://www.conventionalcommits.org/) so history stays readable:
```bash
git status
git add mobile/lib/features/reports/
git commit -m "feat(mobile): add defect photo compression and wizard step 1"
```

### Step 3: Sync with `main` Before Pushing (Avoid Conflicts Early)
If other teammates merged PRs while you were coding, replay your commits cleanly on top of the latest `main`:
```bash
git fetch origin
git rebase origin/main
```
*(If a conflict appears during rebase, resolve the conflicted file, run `git add <file>`, then `git rebase --continue`. To abort safely at any time, run `git rebase --abort`.)*

### Step 4: Push Your Branch Safely
- First push:
  ```bash
  git push -u origin feat/mobile-report-wizard
  ```
- Pushing after a `rebase` (only on your own feature branch—**never** on `main`):
  ```bash
  git push --force-with-lease
  ```
  `--force-with-lease` fails safely if someone else pushed to that branch unexpectedly.

### Step 5: Open a Pull Request & Merge
1. Open a PR targeting `main` with a short summary, linked feature ID (e.g., `F-07`), and test proof (screenshot or test command output).
2. Wait for CI checks + at least **1 teammate approval**.
3. Merge using **Squash and merge** so `main` keeps one clean commit per feature.
4. Clean up locally:
   ```bash
   git checkout main
   git pull origin main
   git branch -d feat/mobile-report-wizard
   ```

---

## 5. High-Conflict Hotspots & How to Prevent Them

| Hotspot File / Folder | Why Conflicts Happen | Prevention Rule |
| :--- | :--- | :--- |
| **`supabase/migrations/`** | Two devs name migrations `0002_...sql` | Always generate migrations with `supabase migration new <name>` so UTC timestamps (`20261205195500_...sql`) are unique. **Never edit an already-merged migration**—create a new one instead. |
| **`mobile/pubspec.lock` & `backend/package-lock.json`** | Multiple devs add packages at once | Add dependencies in dedicated small `chore/` PRs, or after rebasing regenerate the lockfile cleanly (`flutter pub get` / `npm install`). |
| **`mobile/lib/app/router.dart` & `backend/src/app.ts`** | Every new screen or route registers in one file | Keep route definitions modular per feature (`reportsRoutes`, `workOrderRoutes`) so `app.ts` / `router.dart` only adds a single import line. |
| **Generated Code (`*.g.dart`, `*.freezed.dart`)** | Formatting/generator version diffs | Keep generated files out of Git (listed in `.gitignore`) and run `dart run build_runner build` locally/in CI, OR pin exact generator versions. |
| **`.env` & Secrets** | Devs commit local Supabase keys | `.env` is ignored in `.gitignore`. Commit only `.env.example` with placeholder keys. |

---

## 6. How to Resolve a Merge Conflict Safely

If Git reports `CONFLICT (content): Merge conflict in <file>`:

1. Open the file and locate the conflict markers:
   ```text
   <<<<<<< HEAD
   (Changes currently on main)
   =======
   (Your branch changes)
   >>>>>>> feat/your-branch
   ```
2. Keep the correct combined code and delete all `<<<<<<<`, `=======`, and `>>>>>>>` lines.
3. Re-run tests/checks locally (`flutter analyze`, `npm test`, etc.) to make sure the merged code compiles.
4. Stage and continue:
   ```bash
   git add <resolved-file>
   git rebase --continue   # or `git commit` if using `git merge`
   ```

---

## 7. Recommended GitHub / GitLab Branch Protection Rules

Configure these rules on `main` as soon as you add a remote repository:
- **Require a pull request before merging** (minimum 1 reviewer approval).
- **Require status checks to pass before merging**:
  - `backend`: `npm run typecheck && npm run lint && npm test`
  - `mobile`: `flutter analyze && flutter test`
  - `supabase`: Migration syntax / dry-run check
- **Require branches to be up to date before merging** (ensures latest `main` was tested with the PR).
- **Block force pushes and branch deletion** on `main`.
