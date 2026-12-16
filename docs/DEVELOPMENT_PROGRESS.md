# Labo PPA — Development Progress

_Last updated: 2026-12-16_

## Current phase

**Phase 0 — Project setup** (plan approved 2026-12-16).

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
- [ ] _none_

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

## Checks performed for the planning step

- Documentation only; no Dart code, so `dart format` / `flutter analyze` / tests do not apply yet.
- Package versions and the `sqlite3_flutter_libs` deprecation verified on pub.dev (2026-12-16).
