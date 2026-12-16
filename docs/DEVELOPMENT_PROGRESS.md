# Labo PPA — Development Progress

_Last updated: 2026-12-16_

## Current phase

**Planning review** — analysis and planning documents written; waiting for approval before Phase 0 (project setup). No Flutter code exists yet.

## Task board

### DONE
- [x] PLAN-01 — Prototype analysis (`docs/PROTOTYPE_ANALYSIS.md`)
- [x] PLAN-02 — Architecture (`docs/ARCHITECTURE.md`, `docs/ARCHITECTURE_DECISIONS.md`)
- [x] PLAN-03 — Roadmap and MVP (`docs/DEVELOPMENT_ROADMAP.md`)
- [x] PLAN-04 — Task list (`docs/DEVELOPMENT_TASKS.md`)
- [x] PLAN-05 — Prototype copied to `docs/prototype/labo-ppa-prototype.html` for reference

### IN PROGRESS
- [ ] _none_

### BLOCKED
- [ ] All implementation tasks — **blocked on your approval of the plan** and on answers to the open questions below (Q1 and Q2 first).

### TODO (next up, in order)
- [ ] SET-01 — Create the Flutter Windows project
- [ ] SET-02 — Dependencies and lint rules
- [ ] SET-03 — Core error handling, Result, logging, clock
- [ ] SET-04 — Dependency injection bootstrap
- [ ] SET-05 — Theme and bundled font
- [ ] SET-06 — Router and desktop shell

The full list is in `docs/DEVELOPMENT_TASKS.md`.

## Next task

**SET-01 — Create the Flutter Windows project**, once the plan is approved. Needs one input: the organisation/company identifier (e.g. `com.<lab>.labo_ppa`), which also determines the Windows app-data folder name.

## Open questions (from PROTOTYPE_ANALYSIS.md §12)

| ID | Question | Blocks |
|---|---|---|
| Q1 | Archive only, or also permanent delete? | JOB-08 |
| Q2 | Must existing prototype data be imported on day one? | BAK-07 priority |
| Q3 | Rework reason mandatory? | JOB-04 |
| Q4 | Who can be the operator (practitioners too)? Free-text name? | SET-08 |
| Q5 | Restrict status transitions? Auto status change on rework? | JOB-04 |
| Q6 | Delivery before reception allowed? Record actual delivery date? | JOB-04, schema |
| Q7 | Practitioner and prosthetist mandatory? | JOB-04 |
| Q8 | Export the filtered list too? | EXP-03 |
| Q9 | Keep "replace all" mode in Excel import? | IMP-03 |
| Q10 | Number format: global `PPA-NNNN` or per year? | JOB-01 |
| Q11 | Statistics date range based on reception date? | STAT-03 |
| Q12 | Dark mode in V1? | SET-05 |

## Checks performed for the planning step

- Documentation only; no Dart code, so `dart format` / `flutter analyze` / tests do not apply yet.
- Package versions and the `sqlite3_flutter_libs` deprecation verified on pub.dev (2026-12-16).
