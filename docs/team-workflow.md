# Team Collaboration Plan & Git Branching Guide (RDRPS)

This guide defines how all **5 team members** can work at the same time across `docs/`, `shared/`, `supabase/`, `backend/`, `mobile/`, and `tests/`—pushing, reviewing, and merging into `main` without overwriting each other's files or breaking builds.

---

## 1. Repository Layout & Member Ownership

Separating the repo by layer ensures that parallel work touches distinct directories:

```text
Road system/
├── README.md
├── docs/
│   ├── architecture.md
│   ├── phases.md
│   ├── feature-timelines.md
│   ├── team-workflow.md
│   ├── diagrams/        # Alyan Khan (UML use-case, class, sequence, deployment)
│   ├── manual/          # Ammar Hassan (User guide, test evidence, screenshots)
│   └── parts/           # Layer specifications
├── shared/              # Rafeeq u Zaman (API contracts, sample GeoJSON, priority formula spec)
├── supabase/            # Abdul Mohiz (SQL migrations, PostGIS, RLS policies, seed.sql)
├── backend/             # Haseeb Ahmad (TypeScript REST API, priority engine, area summaries)
├── mobile/              # Haseeb Ahmad + Alyan Khan (Flutter UI & MapLibre OSM integration)
└── tests/               # Ammar Hassan (End-to-end test cases, API & Flutter QA checklists)
```

### Parallel Ownership Matrix (All 5 Members)

| Member (CMS ID) | Role | Primary Folder(s) | Parallel Responsibilities |
| :--- | :--- | :--- | :--- |
| **Rafeeq u Zaman** (`511043`) | Project Analyst | `docs/`, `shared/` | Maintain requirements, stakeholder acceptance criteria, and JSON request/response contracts in `shared/` |
| **Alyan Khan** (`534669`) | System Designer | `docs/diagrams/`, `mobile/lib/features/map/` | Create UML diagrams, define workflow states, design Flutter UI screens & MapLibre layer styling |
| **Abdul Mohiz** (`534658`) | Database Developer | `supabase/` | Write SQL migrations (`areas`, `repair_teams`, `road_reports`, `repair_assignments`, `status_history`), RLS policies, and `seed.sql` |
| **Haseeb Ahmad** (`510771`) | Developer | `backend/`, `mobile/` | Implement TypeScript API, risk priority calculation, task assignment endpoints, and Flutter screens |
| **Ammar Hassan** (`534672`) | Testing & Documentation Lead | `tests/`, `docs/manual/` | Write test cases, pull latest `main` to test PRs, capture screenshots, and compile user manual & final report |

---

## 2. How Everyone Works Simultaneously Without Waiting

1. **Contract-First Sync (Day 1 of each sprint)**:
   - Rafeeq and Haseeb finalize the endpoint payloads and field names in `shared/` and merge to `main`.
   - Once merged, all 5 members branch off `main` at the same time:
     - **Abdul Mohiz** builds the exact SQL tables & seed data in `supabase/`.
     - **Haseeb Ahmad** builds the TypeScript API in `backend/` and Flutter forms in `mobile/`.
     - **Alyan Khan** prepares UML diagrams in `docs/diagrams/` and MapLibre UI components in `mobile/`.
     - **Ammar Hassan** writes test cases in `tests/` directly from the `shared/` contract and requirements.
2. **Mock Data Bridges**:
   - Flutter screens read mock JSON fixtures matching `shared/` while `backend/` endpoints are in progress, so UI and API never block each other.

---

## 3. Git Branching Model (Short-Lived Feature Branches)

We use **GitHub Flow**: one protected `main` branch + short-lived branches per task (1–2 days max). **Never create personal long-lived branches** like `haseeb-dev` or `mohiz-work`, and **never push code directly to `main`**.

```mermaid
gitGraph
    commit id: "main: docs & setup"
    branch db/schema-tables
    checkout db/schema-tables
    commit id: "Abdul Mohiz: postgis tables"
    checkout main
    branch docs/uml-diagrams
    checkout docs/uml-diagrams
    commit id: "Alyan: use-case & class UML"
    checkout main
    merge db/schema-tables id: "PR #1 (Squash)"
    branch feat/backend-reports
    checkout feat/backend-reports
    commit id: "Haseeb: POST /reports + score"
    checkout docs/uml-diagrams
    commit id: "Alyan: sequence diagram"
    checkout main
    merge docs/uml-diagrams id: "PR #2 (Squash)"
    checkout feat/backend-reports
    commit id: "Haseeb: rebase on main + tests"
    checkout main
    merge feat/backend-reports id: "PR #3 (Squash)"
```

### Branch Naming Convention
Format: `<type>/<owner-or-scope>-<task>` (lowercase, hyphens only)

| Prefix | Use For | Example |
| :--- | :--- | :--- |
| `db/` | SQL migrations, PostGIS, RLS, seed data | `db/mohiz-core-schema` |
| `feat/` | New Flutter screens, MapLibre, TS API endpoints | `feat/haseeb-priority-engine`, `feat/alyan-maplibre-pins` |
| `fix/` | Bug fixes found during QA | `fix/haseeb-severity-filter` |
| `docs/` | UML diagrams, proposal docs, user manual | `docs/alyan-uml-diagrams`, `docs/rafeeq-requirements` |
| `test/` | QA test suites and validation reports | `test/ammar-report-flow-qa` |

---

## 4. Exact Daily Git Commands for Every Member

### 1. Start a New Task from Latest `main`
```bash
git checkout main
git pull origin main
git checkout -b feat/haseeb-report-api
```

### 2. Stage & Commit Only Your Task Files
```bash
git status
git add backend/src/modules/reports/
git commit -m "feat(backend): add report creation and priority calculation"
```
Use clear prefixes: `feat(...)`, `fix(...)`, `db(...)`, `docs(...)`, `test(...)`, `chore(...)`.

### 3. Sync with `main` Before Pushing (Prevents Merge Conflicts)
Whenever teammates merge PRs while you are working, update your branch cleanly before opening a PR:
```bash
git fetch origin
git rebase origin/main
```
- If Git pauses on a conflict, edit the file to keep the right changes, run `git add <file>`, then `git rebase --continue`.
- If anything feels confusing, run `git rebase --abort` to return safely to your pre-rebase state.

### 4. Push Your Branch
- First push:
  ```bash
  git push -u origin feat/haseeb-report-api
  ```
- After a `rebase` on your own feature branch (**never** use force push on `main`):
  ```bash
  git push --force-with-lease
  ```

### 5. Open Pull Request, Review & Merge
1. Open a Pull Request into `main` referencing the feature ID (e.g., `F-09`).
2. **Cross-Review Rule**:
   - Backend/DB PRs: reviewed by **Abdul Mohiz** or **Haseeb Ahmad**.
   - UI/Diagram PRs: reviewed by **Alyan Khan** or **Rafeeq u Zaman**.
   - Feature completion PRs: verified by **Ammar Hassan** against test cases.
3. Merge via **Squash and merge** so `main` stays clean (one commit per task).
4. Delete the merged branch and refresh local `main`:
   ```bash
   git checkout main
   git pull origin main
   git branch -d feat/haseeb-report-api
   ```

---

## 5. Rules to Prevent Merge Conflicts in This Stack

| Potential Conflict Area | Why It Happens | Team Rule |
| :--- | :--- | :--- |
| **`supabase/migrations/`** | Two people create `002_tables.sql` | Always use `supabase migration new <name>` for unique UTC timestamps. **Never edit an already-merged migration**—add a new migration file instead. |
| **`pubspec.lock` / `package-lock.json`** | Two PRs add packages at once | Put dependency additions in a tiny `chore/` PR first, or re-run `flutter pub get` / `npm install` after rebasing on `main`. |
| **`router.dart` & `app.ts`** | Multiple features register routes in one file | Keep routes modular per feature (`reportsRoutes`, `assignmentsRoutes`, `areasRoutes`) so `app.ts` and `router.dart` only add single import lines. |
| **`README.md` / Shared Docs** | Multiple members edit docs simultaneously | Coordinate doc edits by subfolder (`docs/diagrams/`, `docs/manual/`, `shared/`). |
| **`.env` & Supabase Keys** | Accidental secret commits or overwritten local configs | `.env` is ignored in `.gitignore`. Share placeholder variables only via `.env.example`. |

---

## 6. Pre-Merge Checklist (Required Before Merging to `main`)

Before clicking **Squash and merge**, confirm:
1. Branch is rebased onto latest `origin/main` with zero conflict markers (`<<<<<<<`).
2. `backend/` passes `npm run typecheck`, `npm run lint`, and `npm test` (when code is present).
3. `mobile/` passes `flutter analyze` and `flutter test` (when code is present).
4. `supabase/` migrations apply cleanly on a fresh local reset (`supabase db reset`).
5. At least **1 teammate** has reviewed and approved the PR.
