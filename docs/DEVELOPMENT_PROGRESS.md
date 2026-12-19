# Labo PPA — Development Progress

_Last updated: 2026-12-19_

## Current phase

**All phases implemented (0 to 10).** Since 2026-12-19 you asked me to complete all remaining tasks without waiting for approval between them. What remains needs you: two manual checks on a Windows PC (PKG-02 install, EXP-03 printing), a decision on production signing (PKG-03) and your review of the user guide (PKG-05).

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
- [x] DB-03 — Six prototype prosthesis types, dossier counter and default settings seeded on creation; triggers make `job_history` append-only
- [x] DB-04 — Schema v1 snapshot, schema-validation tests, pre-upgrade copy, refusal of newer databases, integrity check after upgrade (`docs/DATABASE_MIGRATIONS.md`)
- [x] DB-05 — Single-instance lock (second window refused with a French message)
- [x] DB-06 — Settings repository (operator, delivery delay, backup folder/retention, last backup)
- [x] DB-07 — Text normalizer (prototype `nrm`/`pkN`), `LocalDate` formatting
- [x] DB-02 — Database opened at startup from `%APPDATA%\Labo PPA\Labo PPA\labo_ppa.sqlite` on a background isolate (WAL, foreign keys, busy timeout); unsafe folders refused; French startup error screen that never touches the file; registered in GetIt, closed on exit

- [x] TEAM-01 … TEAM-03 — Team domain (validation, similar-name warning), Drift repository without delete, Équipe page (two panels, add/rename/activate/deactivate, confirmation when dossiers are linked, inactive filter); operator follows a rename and falls back to Chef de laboratoire on deactivation
- [x] TYPE-01 … TYPE-03 — Types repository (unique normalised label, reorder), Types de prothèses page, `buildTypeOptions` keeping a dossier's historical label
- [x] SET-08 — Paramètres page (operator, default delivery delay, backup folder with chooser and reset, retention, last backup, database file/size/schema/dossier count with "Ouvrir le dossier", version, offline note); "Connecté en tant que" selector in the sidebar footer (Chef de laboratoire + active members, Q4); operator kept after restart
- [x] JOB-01 — Dossier entities (`Job`, `JobDraft`, `ArchProsthesis`, `JobFilter`, `JobListItem`), `OverdueRule`, `DossierNumberPolicy`, `ProsthesisDescription`
- [x] JOB-02 — `JobChangeDetector`: prototype French history messages plus number, patient, reception date and rework reason changes
- [x] JOB-03 — Dossier repository: list with joined names and AND-combined filters (accent-insensitive number/patient search, status, members, rework, overdue, archive), create/update/archive in one transaction with their history rows, number counter kept at highest used + 1, UNIQUE violation → `DuplicateDossierNumberFailure`
- [x] HIST-01 — History repository (per-dossier stream, paginated global query with date/event/number/operator filters); insert-only `HistoryWriter` used inside job transactions
- [x] JOB-04 — `CreateJob`, `UpdateJob`, `GetNextDossierNumber`, `SetJobArchived`: prototype validations plus unique number, active members for new assignments (existing inactive assignment kept), optional rework reason, history with the current operator
- [x] JOB-05 — Dossier form page (prototype pre-fill and configured delay, inline French errors, Ctrl+S / Échap, unsaved-changes guard also when leaving through the sidebar, inactive members kept only on their own dossiers, historical type labels kept)
- [x] JOB-06 — Dossiers page: separate accent-insensitive number and patient searches (debounced), status/practitioner/prosthetist/rework/archive filters, overdue-only, column sorting, red "(en retard)", prototype empty-state wording, Ctrl+N
- [x] JOB-07 — Dossier details page (`/jobs/:id`) with tags, archived banner and history
- [x] JOB-08 — Archive / unarchive with confirmation and history; no deletion path exists
- [x] HIST-02 — History timeline (local time, operator, message)
- [x] HIST-03 — Historique page: paginated (50 per page), date/event/number/operator filters, opens the dossier
- [x] TEAM-04 — Member dossier count opens the list filtered on that member, archived included
- [x] SET-07 — Shared widgets: page header, section card, empty/loading/error states, confirm and text dialogs, status tag, KPI card, horizontal bar, date field (Flutter `DataTable` used for tables, ADR-027)
- [x] DASH-01 — Dashboard summary from non-archived dossiers (`DashboardCalculator`, same overdue rule)
- [x] DASH-02 — Tableau de bord page: 6 KPI cards, deliveries due within 7 days, 10 latest dossiers, workload per active prosthetist, live updates
- [x] DASH-03 — KPI drill-down to the filtered dossier list (status, overdue, rework via the URL)
- [x] BAK-01 … BAK-08 — Versioned JSON backups (SHA-256), manual backup, automatic daily copy with retention and visible failure, file inspection with precise French reasons, restore by merge or replace (one transaction, JSON + database safety copies, double confirmation), prototype JSON import (ADR-028)
- [x] TEST-01 … TEST-04 — Shared test helpers; persistence after restart (all five tables compared after reopening and after a restore); performance check on 10,000 dossiers / 100,000 history rows (list filter ~130 ms, dashboard ~210 ms, backup ~3.5 s on the CI-class Linux box); every page opens without error and in French, with empty states
- [x] PKG-01 — App identity (name, icon) and MSIX configuration; CI builds the `labo-ppa-msix` artifact (no network capability declared, no certificate in the repository) (ADR-029)
- [x] STAT-01 … STAT-03 — Statistics calculator and Statistiques page: periods (all, month, quarter, year, custom on the reception date), by status, practitioner, prosthetist and type, type matrix, rework rate and reasons, overdue per person (ADR-030)
- [x] IMP-01 … IMP-05 — CSV and XLSX readers (1904 dates, old .xls refused with a clear message), header detection, import plan with preview, three modes, one-transaction apply with safety backup and undo, wizard page and template (ADR-031)
- [x] EXP-01, EXP-02 — Excel export (prototype layout, re-imports unchanged, Historique sheet) and A4 landscape PDF report with the embedded app font (ADR-032)
- [x] TEST-05 — Upgrade test: rows written with the frozen v1 schema are read by the current `AppDatabase`, history triggers still active
- [x] JOB-09 — Ctrl+F focuses the dossier-number search (Ctrl+N already present, Enter/Space opens the focused row); list filters remembered across navigation and restarts (ADR-033)
- [x] PKG-04 — `CHANGELOG.md` for 1.0.0; version kept equal in pubspec, MSIX and Paramètres by a test
### IN PROGRESS
- [ ] _none_

### BLOCKED
- [ ] PKG-02 — manual install test on Windows 10/11
- [ ] EXP-03 — manual print check (code and tests done)
- [ ] PKG-03 — decision needed: production signing certificate
- [ ] PKG-05 — guide written, awaiting your review

### TODO (next up, in order)
- [ ] _none: every task is done, blocked on a manual check or decision, or awaiting your review_

The full list is in `docs/DEVELOPMENT_TASKS.md`.

## Next task

Nothing left to implement. To finish 1.0.0:
1. **PKG-02**: install the CI artifact on a Windows 10 and a Windows 11 PC and tick the checklist in `docs/INSTALLATION.md` §7.
2. **EXP-03**: print the report once on a real printer (or "Microsoft Print to PDF").
3. **PKG-03**: choose how to sign the package (purchased code-signing certificate (yearly cost, no warning on any PC); or an internal certificate installed once on each lab PC, free).
4. **PKG-05**: review `docs/GUIDE_UTILISATEUR.md`.

## Notes

- **Data folder (confirmed 2026-12-19):** the database is at `%APPDATA%\Labo PPA\Labo PPA\labo_ppa.sqlite` (from `CompanyName`/`ProductName` in `windows/runner/Runner.rc`). Do not change these values: it would move the data folder.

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

Phases 6–10 (2026-12-19): `dart format`: clean. `flutter analyze`: no issues. `flutter test --exclude-tags performance`: 264 tests passed; the performance test (tag `performance`) passed when run separately. CI (Windows) passed on the Phase 5, 6 and 7 commits, including the MSIX build. Not run: the app on a real Windows desktop (install, printer, file dialogs); these are the manual checks above.

Phase 5 (2026-12-19): `dart format`: clean. `flutter analyze`: no issues. `flutter test`: 217 tests passed (codec round trip and tampered/truncated/future files; unknown references; prototype fixture with every dossier, person and log line accounted for; replace with safety copies; failed replace leaves rows and triggers unchanged; merge with renumbering; daily copy retention; `BackupStatusCubit` and `RestoreCubit`; restore page double confirmation). Not run: real Windows file dialogs (CI builds Windows but does not click through them).

Phase 4 (2026-12-19): `flutter analyze`: no issues. `flutter test`: 194 tests passed (calculator unit test; widget test checking that each KPI count equals the length of the list it opens; confirm dialog tests).

Phase 3 (2026-12-19):
- `dart format`: clean. `flutter analyze`: no issues.
- `flutter test`: 190 tests passed, including full-app widget tests (create → details → edit → archive, unsaved-changes guard, history page, member filter, overdue filter and search) and `JobFormCubit` tests.
- Test note: full-app widget tests disable the blinking cursor (`EditableText.debugDeterministicCursor`) so `pumpAndSettle` can finish.

JOB-04 (2026-12-19): `flutter test test/features/jobs`: 43 tests passed (each validation, history wording, inactive member rules, archive).

JOB-03, HIST-01 (2026-12-19):
- `flutter analyze`: no issues. `flutter test`: all passed, including rollback when the history insert fails, case-insensitive duplicate refusal, numbering after manual numbers and renumbering, combined filters, archive/unarchive and paginated history.

JOB-01, JOB-02 (2026-12-19):
- `flutter analyze`: no issues. `flutter test test/features/jobs`: 21 tests passed (numbering with gaps, manual numbers and `PPA-10000`; overdue today/completed/archived; descriptions; one table-driven case per tracked field).

SET-08 (2026-12-19):
- `dart format lib test`: clean. `flutter analyze`: no issues.
- `flutter test`: 138 tests passed (operator selection and refusal of inactive members, operator persisted after reopening a file database, SettingsCubit with fake dialogs, settings page widget test, version matches pubspec).
- Not executed here: the native folder chooser and Explorer (Windows only); they are behind interfaces and faked in tests.

TEAM-01…03, TYPE-01…03 (2026-12-19):
- `dart format lib test`: clean. `flutter analyze`: no issues.
- `flutter test`: 128 tests passed (repository, use case, Cubit and page widget tests on in-memory SQLite).
- Inactive members excluded from assignment pickers will be verified with the dossier form (JOB-05).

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
