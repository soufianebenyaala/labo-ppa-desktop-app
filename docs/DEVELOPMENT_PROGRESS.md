# Labo PPA — Development Progress

_Last updated: 2026-12-16_

## Current phase

**Phase 0 — Project setup** (plan approved 2026-12-16).

## Task board

### DONE
- [x] PLAN-01 … PLAN-05 — Analysis and planning documents
- [x] SET-02 — Dependencies and lint rules (strict analysis; packages added per task, see task text)
- [x] SET-03 — `Result`/`Failure`, French failure messages, rotating file logger, `Clock`, global error hooks
- [x] SET-04 — GetIt bootstrap (`configureDependencies` / `resetDependencies`)
- [x] SET-05 — Prototype palette theme, bundled *Instrument Sans* (static 400/500/600/700 instances generated from the OFL variable font), French locale, `StatusTag`
- [x] SET-06 — go_router shell with permanent sidebar (7 sections), explicit "Fonctionnalité à venir" pages, French not-found page

### IN PROGRESS
- [ ] SET-01 — Flutter Windows project created (`com.laboppa` / `labo_ppa`, title, 1280×800 window, 1100×700 minimum, `Labo PPA` company/product name). **Waiting for the Windows CI build** to confirm `flutter build windows`; the container is Linux and cannot build for Windows.
- [ ] SET-09 — CI workflow added (`.github/workflows/ci.yml`); done once its first run is green.
- [ ] SET-07 — Shared widgets: `PageHeader`, `EmptyState`, `StatusTag` done; data table, confirm dialog, loading/error states, KPI card and bars come with the first pages that use them.

### BLOCKED
- [ ] _none_

### TODO (next up, in order)
- [ ] DB-01 — Drift tables and converters
- [ ] DB-02 — Database opening and location
- [ ] DB-03 — Seed data and history protection triggers
- [ ] DB-04 — Migration infrastructure
- [ ] DB-05 — Single-instance lock
- [ ] DB-06 — Settings storage
- [ ] DB-07 — Text and date utilities

The full list is in `docs/DEVELOPMENT_TASKS.md`.

## Next task

**DB-01 — Drift tables and converters** (Phase 1).

## Notes

- The Windows app-data folder will be `%APPDATA%\Labo PPA\Labo PPA` (from `CompanyName`/`ProductName` in `windows/runner/Runner.rc`). Change these before the first real install if you prefer another company name; changing them later moves the data folder.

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

Phase 0 (2026-12-16, Flutter 3.50.3 / Dart 3.14.3 on Linux):
- `dart format lib test`: clean.
- `flutter analyze`: no issues.
- `flutter test`: 26 tests passed.
- `flutter build windows`: not possible on Linux; delegated to the Windows CI job.

Planning step: package versions and the `sqlite3_flutter_libs` deprecation verified on pub.dev.
