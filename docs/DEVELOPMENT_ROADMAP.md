# Labo PPA — Development Roadmap

Principle: a **working, reliable local application first** (MVP = Phases 0–6), advanced features afterwards (Phases 7–10). Each phase ends with formatting, static analysis and tests passing. Task details are in [DEVELOPMENT_TASKS.md](DEVELOPMENT_TASKS.md).

## MVP definition

The first usable release (internal MSIX build, end of Phase 6) contains:

| Included in MVP | Source |
|---|---|
| Windows desktop app, sidebar navigation, French UI, prototype visual identity | Instructions §8 |
| SQLite/Drift persistence in `%APPDATA%`, migrations, single instance | Instructions §3, §7 |
| Team: practitioners and prosthetists — create, rename, activate/deactivate, view dossiers | Prototype §6.6 + instructions |
| Prosthesis types: create, rename, activate/deactivate, 6 seeded types | Prototype §6.7 |
| Dossiers: create, edit, auto-number, upper/lower prosthesis, assignment/reassignment, status, rework flag + reason, dates, archive/unarchive | Prototype §6.2–6.4 |
| Dossier list: search, filters (status, practitioner, prosthetist, rework, overdue, archived), sort | Prototype §6.5 + instructions |
| History: per-dossier timeline and global history page, append-only | Prototype §6.3 |
| Operator selection recorded in history | Prototype §6.1 |
| Basic dashboard: counts by status, overdue, rework, recent dossiers, upcoming deliveries, workload per prosthetist | Instructions §6 |
| JSON backup (manual + automatic daily copy), restore with preview, merge or replace, safety copy | Prototype §9 |
| **Import of the prototype's JSON backups** (legacy format) so existing data is not lost | Prototype §5, §9 |
| Settings: operator, backup folder, database info, version | Instructions §6 |

Not in the MVP (later phases): full statistics page, Excel/CSV import, Excel export, PDF/print, dark mode, final signed release. **Never in V1**: synchronization, multi-computer, any network feature.

---

## Phase 0 — Project setup

- **Objective**: a Flutter Windows project that builds, with the agreed architecture skeleton, theme and navigation shell.
- **Tasks**: SET-01 … SET-07, SET-09.
- **Dependencies**: approval of this plan.
- **Deliverables**: `flutter create` project (Windows only), `pubspec.yaml` with pinned versions, `analysis_options.yaml`, folder structure, GetIt bootstrap, go_router shell with 7 sidebar entries (placeholder pages clearly labelled "à venir"), theme with prototype colours and bundled *Instrument Sans*, logger, `Result`/`Failure` types, GitHub Actions Windows CI (build + analyze + test; CI only, not an app feature).
- **Acceptance criteria**: `flutter build windows` succeeds; `dart format --set-exit-if-changed` and `flutter analyze` are clean; the app opens on Windows with the sidebar and navigates between pages offline.

## Phase 1 — Database foundation

- **Objective**: reliable local storage with schema v1, migrations and data-safety primitives.
- **Tasks**: DB-01 … DB-07.
- **Dependencies**: Phase 0.
- **Deliverables**: Drift database with the 5 tables, converters (`LocalDate`, enums), indexes, foreign keys, history triggers, seed of 6 types, DB path resolution, pre-upgrade copy, schema snapshot + migration test harness, single-instance lock, settings repository.
- **Acceptance criteria**: database file created in the app-data folder; data persists across restart (test); UNIQUE, CHECK and FK constraints proven by tests; UPDATE/DELETE on `job_history` rejected; a second app instance refuses to start.

## Phase 2 — Reference data: team, prosthesis types, operator

- **Objective**: manage the people and types that dossiers depend on.
- **Tasks**: TEAM-01 … TEAM-03, TYPE-01 … TYPE-03, SET-08.
- **Dependencies**: Phase 1.
- **Deliverables**: Équipe page (two lists, create/rename/activate/deactivate), Types de prothèses page, operator selector in the sidebar footer, settings page (operator, version, DB info).
- **Acceptance criteria**: inactive members/types not offered for new assignments but still shown on existing dossiers; duplicate type labels refused (accent/case-insensitive); operator persisted across restart.

## Phase 3 — Dossiers core and history

- **Objective**: the main laboratory workflow, with complete traceability.
- **Tasks**: JOB-01 … JOB-08, HIST-01 … HIST-03, TEAM-04 (JOB-09 optional, P3).
- **Dependencies**: Phase 2.
- **Deliverables**: number generation, create/edit form (desktop layout), details view with history timeline, list page with search/filters/sort, archive/unarchive, change detection writing history in the same transaction, global Historique page.
- **Acceptance criteria**: all prototype form rules reproduced (§8 of the analysis) plus number uniqueness; every meaningful change produces the prototype-style history message; archived dossiers hidden from active lists and visible in the archive filter and history; overdue rule matches the prototype.

## Phase 4 — Dashboard

- **Objective**: at-a-glance view of the laboratory's work.
- **Tasks**: DASH-01 … DASH-03.
- **Dependencies**: Phase 3.
- **Deliverables**: KPI cards (total, received, in progress, completed, overdue, rework), recent dossiers, upcoming deliveries (next 7 days), workload per prosthetist; cards link to the pre-filtered dossier list.
- **Acceptance criteria**: figures match test fixtures exactly; archived dossiers excluded; updates live after a dossier change.

## Phase 5 — Backup, restore and legacy data import

- **Objective**: protect data and bring existing prototype data in.
- **Tasks**: BAK-01 … BAK-08.
- **Dependencies**: Phase 3 (Phase 4 not required).
- **Deliverables**: versioned JSON export, automatic daily copy, restore preview, merge and replace (file swap), safety copies, legacy prototype JSON import with renumbering of duplicates.
- **Acceptance criteria**: round-trip backup → restore yields identical data (test); corrupted/tampered/unknown-version files are refused without any change; a failed restore leaves the original database intact; a real prototype backup imports with all dossiers, people, types and history.

## Phase 6 — MVP hardening and internal release

- **Objective**: a dependable first build used in the lab.
- **Tasks**: TEST-01 … TEST-04, PKG-01, PKG-02.
- **Dependencies**: Phases 0–5.
- **Deliverables**: restart-persistence and end-to-end tests, performance check with 10 000 dossiers, empty/loading/error states reviewed, MSIX package (test certificate), installation guide in French.
- **Acceptance criteria**: all P0/P1 MVP tasks DONE; installs and runs on a clean Windows 10 and Windows 11 machine without internet; uninstall/reinstall procedure documented, including where data and backups live.

**→ MVP milestone.**

## Phase 7 — Statistics

- **Objective**: port all prototype statistics and add a date range.
- **Tasks**: STAT-01 … STAT-03.
- **Dependencies**: Phase 3.
- **Deliverables**: statistics page with all prototype panels (per prosthetist, per practitioner, per type, prosthetist × type matrix, by status, rework reasons) + date range + overdue statistics.
- **Acceptance criteria**: figures match prototype formulas on the same data; inactive members included.

## Phase 8 — Excel/CSV import

- **Objective**: port the prototype's tolerant import with safe transactions.
- **Tasks**: IMP-01 … IMP-05.
- **Dependencies**: Phases 3 and 5 (safety backup).
- **Deliverables**: XLSX and CSV parsing, header detection with aliases, plan with three modes (Q9: kept, with safety backup), preview, single-transaction apply, undo (restore of the pre-import safety copy), template download.
- **Acceptance criteria**: prototype fixtures produce the same plan as the prototype; any error rolls back completely; duplicates in file rejected.

## Phase 9 — Export, PDF and printing

- **Objective**: produce documents for the lab and practitioners.
- **Tasks**: EXP-01 … EXP-03 (add `pdf`, `printing` packages).
- **Dependencies**: Phase 3.
- **Deliverables**: styled Excel export (Dossiers + Historique), PDF report (A4 landscape) via `pdf`, printing via `printing`, per-practitioner scope.
- **Acceptance criteria**: columns and summary line match the prototype; French accents render in PDF; works offline.

## Phase 10 — Windows release

- **Objective**: a signed, installable Version 1.
- **Tasks**: PKG-03 … PKG-05, TEST-05.
- **Dependencies**: Phases 6–9.
- **Deliverables**: production MSIX (signing certificate decision), versioning scheme, release notes, user guide in French, upgrade test from the MVP database.
- **Acceptance criteria**: upgrade from the MVP build keeps all data; full test suite green; no network access required or attempted at runtime.
