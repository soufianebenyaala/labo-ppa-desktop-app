# Labo PPA — Development Progress

_Last updated: 2026-12-19_

## Current phase

**Phase 1 — Database foundation.** Phase 0 is complete (Windows CI build green).

## Task board

### DONE
- [x] PLAN-01 … PLAN-05 — Analysis and planning documents
- [x] SET-02 — Dependencies and lint rules (strict analysis; packages added per task, see task text)
- [x] SET-03 — `Result`/`Failure`, French failure messages, rotating file logger, `Clock`, global error hooks
- [x] SET-04 — GetIt bootstrap (`configureDependencies` / `resetDependencies`)
- [x] SET-05 — Prototype palette theme, bundled *Instrument Sans* (static 400/500/600/700 instances generated from the OFL variable font), French locale, `StatusTag`
- [x] SET-06 — go_router shell with permanent sidebar (7 sections), explicit "Fonctionnalité à venir" pages, French not-found page
- [x] SET-01 — Flutter Windows project; `flutter build windows --release` passes in CI
- [x] SET-09 — Windows CI (generated-code check, format, analyze, test, release build)
- [x] DB-01 — Drift schema v1: 5 tables, CHECK/UNIQUE/FK constraints, 12 indexes, enum and date converters, `LocalDate`, minimal `AppDatabase`
- [x] DB-02 — Database opened at startup from `%APPDATA%\\Labo PPA\\Labo PPA\\labo_ppa.sqlite` on a background isolate (WAL, foreign keys, busy timeout); unsafe folders refused; French startup error screen that never touches the file; registered in GetIt, closed on exit

### IN PROGRESS
- [ ] SET-07 — Shared widgets: `PageHeader`, `EmptyState`, `StatusTag` done; data table, confirm dialog, loading/error states, KPI card and bars come with the first pages that use them.

### BLOCKED
- [ ] _none_

### TODO (next up, in order)
- [ ] DB-03 — Seed data and history protection triggers
- [ ] DB-04 — Migration infrastructure
- [ ] DB-05 — Single-instance lock
- [ ] DB-06 — Settings storage
- [ ] DB-07 — Text and date utilities

The full list is in `docs/DEVELOPMENT_TASKS.md`.

## Next task

**DB-03 — Seed data and history protection triggers**: insert the six initial prosthesis types and the dossier counter on database creation; SQLite triggers that reject UPDATE/DELETE on `job_history`. Waiting for your review of DB-02 before starting.

## Notes

- **Open item — data folder name:** the database is at `%APPDATA%\Labo PPA\Labo PPA\labo_ppa.sqlite` (from `CompanyName`/`ProductName` in `windows/runner/Runner.rc`). Not yet confirmed by you; change it before the first real install if needed, because changing it later moves the data folder.

## Resolved questions (defaults approved 2026-12-16)

You approved the plan ("auto approve") and asked me to go ahead with the recommended defaults. Each one keeps the prototype's behaviour unless the project rules require a change, and any of them can be revisited.

| ID | Decision | Affects |
|---|---|---|
| Q1 | **Archive only**, no permanent delete in V1 | JOB-08 |
| Q2 | Import of prototype JSON backups is **in the MVP** | BAK-07 |
| Q3 | Rework reason **optional**, as in the prototype ("sans motif") | JOB-04 |
| Q4 | Operator = Chef de laboratoire + any **active** team member, as in the prototype | SET-08 |
| Q5 | Status transitions **unrestricted**; flagging rework does not change status | JOB-04 |
| Q6 | Delivery before reception **allowed** (as prototype); "Terminé" = delivered; no separate delivery date in V1 | JOB-04 |
| Q7 | Practitioner and prosthetist **optional**, as in the prototype | JOB-04 |
| Q8 | Export scope: all or one practitioner (as prototype) | EXP-03 |
| Q9 | Keep "replace all" import mode, with an automatic safety backup and explicit confirmation | IMP-03 |
| Q10 | Global `PPA-NNNN` numbering | JOB-01 |
| Q11 | Statistics date range uses the reception date | STAT-03 |
| Q12 | No dark mode in V1 (could be a later P3 task) | SET-05 |

## Checks performed

DB-02 (2026-12-19):
- `dart format lib test`: clean.
- `flutter analyze`: no issues.
- `flutter test`: 68 tests passed (9 new), including the earlier navigation tests.
- Not executed here: launching the real app on Windows (the container is Linux). CI builds the Windows release; a manual start on your PC will confirm the file appears in `%APPDATA%`.

DB-01 (2026-12-16):
- `dart run build_runner build`: generated `app_database.g.dart`, no warnings.
- `dart format --set-exit-if-changed lib test`: clean.
- `flutter analyze`: no issues.
- `flutter test`: 59 tests passed (33 new).

Phase 0 (2026-12-16, Flutter 3.50.3 / Dart 3.14.3 on Linux):
- `dart format lib test`: clean.
- `flutter analyze`: no issues.
- `flutter test`: 26 tests passed.
- `flutter build windows`: passed in the Windows CI job.

Planning step: package versions and the `sqlite3_flutter_libs` deprecation verified on pub.dev.
