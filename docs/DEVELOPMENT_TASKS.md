# Labo PPA — Development Tasks

Priorities: **P0** critical · **P1** high · **P2** medium · **P3** low. `MVP` marks tasks required for the first usable release.

Status is tracked in [DEVELOPMENT_PROGRESS.md](DEVELOPMENT_PROGRESS.md). A task is DONE only when its acceptance criteria are met and `dart format`, `flutter analyze` and the listed tests pass.

Every task follows the workflow of the project instructions §9: inspect existing code first, list files, implement, format, analyse, test, report.

Paths are relative to the repository root; `f/` = `lib/features/`.

---

## Setup

### SET-01 — Create the Flutter Windows project · P0 · MVP · ✅ DONE
- **Description**: `flutter create --platforms=windows --org <to confirm> labo_ppa`; set the window title "Labo PPA – Suivi des travaux", minimum window size (1100×700), French app name in the Windows runner.
- **Dependencies**: plan approval.
- **Files**: `pubspec.yaml`, `lib/main.dart`, `windows/runner/main.cpp`, `windows/runner/Runner.rc`, `README.md`.
- **Acceptance**: `flutter run -d windows` opens a window with the correct title; `flutter build windows` succeeds.
- **Testing**: default widget smoke test passes.

### SET-02 — Dependencies and lint rules · P0 · MVP · ✅ DONE
- **Description**: add the Phase 0 packages (material_ui, flutter_bloc, equatable, get_it, go_router, path_provider, path, intl, logger; dev: flutter_lints, bloc_test, mocktail). Other packages are added by the task that first uses them: drift, drift_flutter, sqlite3, drift_dev, build_runner, uuid (DB-01), shared_preferences (DB-06), crypto (BAK-01), file_picker (BAK-02), excel (IMP-02), pdf/printing (EXP-02/03), msix (PKG-01). Enable strict analysis (`strict-casts`, `strict-raw-types`). Drift's `build.yaml` (dates stored as text) is part of DB-01.
- **Dependencies**: SET-01.
- **Files**: `pubspec.yaml`, `analysis_options.yaml`.
- **Acceptance**: `flutter pub get`, `dart run build_runner build` and `flutter analyze` succeed with zero issues. No network-dependent runtime package present.
- **Testing**: CI run (SET-09).

### SET-03 — Core error handling, Result, logging, clock · P0 · MVP · ✅ DONE
- **Description**: sealed `Result<T>` and `Failure` hierarchy (ARCHITECTURE §9); `AppLogger` wrapper on `logger` writing to console and a rotating file in the app data `logs/` folder; `Clock` abstraction (for "today" in tests); global error hooks in `main.dart`.
- **Dependencies**: SET-02.
- **Files**: `lib/core/errors/result.dart`, `lib/core/errors/failures.dart`, `lib/core/errors/failure_messages.dart`, `lib/core/utils/app_logger.dart`, `lib/core/utils/clock.dart`, `lib/main.dart`.
- **Acceptance**: uncaught errors are logged with stack traces; no `catch` without logging or rethrow.
- **Testing**: unit tests for `Result` helpers and failure → French message mapping.

### SET-04 — Dependency injection bootstrap · P0 · MVP · ✅ DONE
- **Description**: `configureDependencies()` with GetIt; per-feature `registerXxx()` functions; async init order (logger → prefs → database).
- **Dependencies**: SET-03.
- **Files**: `lib/app/di/injection.dart`, `lib/main.dart`.
- **Acceptance**: app starts with all registrations resolved; tests can reset and override GetIt.
- **Testing**: unit test that resolves every registered type with an in-memory database.

### SET-05 — Theme and bundled font · P0 · MVP · ✅ DONE
- **Description**: Material 3 theme from the prototype palette (teal `#0f5c6e`, background `#eef1f3`, white cards, green/amber/red semantics), *Instrument Sans* TTF bundled under `assets/fonts` (OFL licence file included), French locale (`material_ui` `GlobalMaterialLocalizations`, `intl` `fr_FR`, see ADR-020), status colour helpers.
- **Dependencies**: SET-01.
- **Files**: `lib/app/theme/app_theme.dart`, `lib/app/theme/app_colors.dart`, `assets/fonts/*`, `pubspec.yaml`, `lib/app/app.dart`.
- **Acceptance**: no font or asset fetched from the network; dates formatted `dd/MM/yyyy`.
- **Testing**: golden or widget test of a themed card and status tags.

### SET-06 — Router and desktop shell · P0 · MVP · ✅ DONE
- **Description**: go_router `ShellRoute` with a permanent left sidebar (Tableau de bord, Dossiers, Équipe, Types de prothèses, Statistiques, Historique, Paramètres), page header area, keyboard-accessible navigation. Pages not yet built show an explicit "Fonctionnalité à venir" state (not presented as complete).
- **Dependencies**: SET-04, SET-05.
- **Files**: `lib/app/router/app_router.dart`, `lib/app/router/routes.dart`, `lib/app/shell/app_shell.dart`, `lib/app/shell/sidebar.dart`.
- **Acceptance**: every entry navigates; selected entry highlighted; unknown routes show a French not-found page. (Deep links such as `/jobs/:id` are delivered with JOB-07.)
- **Testing**: widget test navigating through all entries.

### SET-07 — Shared desktop widgets · P1 · MVP · ✅ DONE
- **Description**: `PageHeader`, `AppCard`, `AppDataTable` (sortable columns, row click, keyboard Enter), `EmptyState`, `LoadingState`, `ErrorState`, `ConfirmDialog` (destructive variant requiring explicit confirmation), `StatusTag`, `ReworkTag`, `KpiCard`, `HorizontalBar`.
- **Dependencies**: SET-05.
- **Files**: `lib/core/widgets/*.dart`.
- **Acceptance**: used by at least one page each before being marked done; no business logic inside.
- **Testing**: widget tests for `ConfirmDialog` and `AppDataTable` row activation.

### SET-08 — Settings page and operator selector · P1 · MVP · ✅ DONE
- **Description**: Paramètres page: current operator (Chef de laboratoire or an active team member, per Q4), default delivery delay (7 days), automatic backup folder, database path/size with "Ouvrir le dossier", application version. Operator selector in the sidebar footer (prototype "Connecté en tant que").
- **Dependencies**: DB-06, TEAM-03.
- **Files**: `f/settings/**`, `lib/app/shell/operator_selector.dart`.
- **Acceptance**: operator persisted across restart; deactivated operator falls back to Chef de laboratoire (prototype L400).
- **Testing**: `SettingsCubit` and `OperatorCubit` bloc tests.

### SET-09 — Continuous integration · P2 · ✅ DONE
- **Description**: GitHub Actions on `windows-latest`: pub get, build_runner, format check, analyze, test, `flutter build windows`. Development tooling only; the app itself stays offline.
- **Dependencies**: SET-02.
- **Files**: `.github/workflows/ci.yml`.
- **Acceptance**: workflow green on the main branch.
- **Testing**: the workflow itself.

---

## Database

### DB-01 — Drift tables and converters · P0 · MVP · ✅ DONE
- **Description**: define `team_members`, `prosthesis_types`, `jobs`, `job_history`, `app_settings` exactly as ARCHITECTURE §3 (UUID text PKs, CHECKs, UNIQUE dossier number and normalized type label, FKs `RESTRICT`, indexes). Converters: `LocalDate` ↔ `YYYY-MM-DD`, `JobStatus`, `TeamRole`, history event types (stable codes, ADR-023). Minimal `AppDatabase` (schema v1, `PRAGMA foreign_keys = ON`) so the schema can be generated and tested; file location/WAL/isolate stay in DB-02.
- **Dependencies**: SET-02.
- **Files**: `build.yaml`, `lib/core/database/app_database.dart` (+ generated `.g.dart`), `lib/core/database/tables/*.dart`, `lib/core/database/converters/*.dart`, `lib/core/utils/coded_enum.dart`, `lib/core/utils/local_date.dart`, `lib/features/{team,jobs,history}/domain/entities/*.dart`.
- **Acceptance**: generated code compiles; schema matches the documented one.
- **Testing**: constraint tests (duplicate number, teeth > 16, invalid status, FK violation) on an in-memory DB.
- **Result**: done 2026-12-16. 33 new tests (`test/core/database/schema_test.dart`, `converters_test.dart`, `test/core/utils/local_date_test.dart`). `LocalDate` (part of DB-07) was delivered here because the converters need it.

### DB-02 — Database opening and location · P0 · MVP · ✅ DONE
- **Description**: `AppDatabase` with `schemaVersion = 1`; file `labo_ppa.sqlite` under `getApplicationSupportDirectory()`; per-connection PRAGMAs (`journal_mode=WAL`, `foreign_keys=ON`, `busy_timeout=5000`); background isolate via `NativeDatabase.createInBackground` (ADR-025, no `drift_flutter`); startup verification with a French error screen on failure; registered in GetIt and closed on exit.
- **Dependencies**: DB-01.
- **Files**: `lib/core/database/database_location.dart`, `lib/core/database/database_connection.dart`, `lib/core/database/app_database.dart`, `lib/app/startup_error_app.dart`, `lib/app/bootstrap.dart`, `lib/app/di/injection.dart`.
- **Acceptance**: DB created in the app-data folder, never in install/temp/project folders; FK enforcement verified.
- **Testing**: test with a temp directory override: open, write, close, reopen, read.
- **Result**: done 2026-12-19. 9 new tests (`database_location_test.dart`, `database_connection_test.dart`, `startup_error_app_test.dart`, updated `injection_test.dart`). Limitation: the real start on Windows (file in `%APPDATA%`) is only covered by the CI build, not by an automated launch.

### DB-03 — Seed data and history protection triggers · P0 · MVP · ✅ DONE
- **Description**: in `onCreate`, insert the six initial prosthesis types (sort order as prototype) and `next_dossier_sequence = 1`; create triggers rejecting UPDATE and DELETE on `job_history`. No demo dossiers or people.
- **Dependencies**: DB-02.
- **Files**: `lib/core/database/app_database.dart`, `lib/core/database/seed.dart`.
- **Acceptance**: fresh DB contains exactly the six types; history rows cannot be modified or deleted by SQL.
- **Testing**: unit tests for seed content and trigger behaviour.

### DB-04 — Migration infrastructure · P0 · MVP · ✅ DONE
- **Description**: export schema v1 snapshot (`drift_dev make-migrations`), `stepByStep` migration skeleton, copy of the DB file to `labo_ppa.before-v<N>.sqlite` before any upgrade, refusal to open a newer schema.
- **Dependencies**: DB-02.
- **Files**: `drift_schemas/`, `lib/core/database/migrations/*.dart`, `test/core/database/migration_test.dart`.
- **Acceptance**: migration test harness runs; downgrade attempt produces a clear `DatabaseFailure`.
- **Testing**: generated migration tests (v1 baseline).

### DB-05 — Single-instance lock · P1 · MVP · ✅ DONE
- **Description**: exclusive lock on `labo_ppa.lock` at startup; second instance shows a French message and exits (prototype single-tab rule).
- **Dependencies**: DB-02.
- **Files**: `lib/core/instance/single_instance_lock.dart`, `lib/main.dart`.
- **Acceptance**: launching twice never results in two writers.
- **Testing**: unit test acquiring the lock twice from two `RandomAccessFile`s (second fails).

### DB-06 — Settings storage · P1 · MVP · ✅ DONE
- **Description**: `SettingsRepository` backed by `app_settings` (business settings), typed keys as constants. UI preferences in `shared_preferences` are added with JOB-09, the first task that needs them.
- **Dependencies**: DB-02.
- **Files**: `f/settings/domain/**`, `f/settings/data/**`, `lib/core/constants/settings_keys.dart`.
- **Acceptance**: no magic strings; values survive restart.
- **Testing**: repository tests on temp DB + `SharedPreferences.setMockInitialValues`.

### DB-07 — Text and date utilities · P0 · MVP · ✅ DONE
- **Description**: port the prototype `nrm()` normaliser and name matching ignoring `Dr/Docteur/Pr`. (`LocalDate` with `today(clock)`, `addDays` and comparison already exists from DB-01; add French formatting helpers for it.)
- **Dependencies**: SET-03.
- **Files**: `lib/core/utils/text_normalizer.dart`, `lib/core/utils/local_date.dart`.
- **Acceptance**: behaviour identical to prototype for the cases in the analysis.
- **Testing**: table-driven unit tests (accents, punctuation, "Dr Hela Trabelsi" vs "hela trabelsi").

---

## Team

### TEAM-01 — Team domain · P0 · MVP · ✅ DONE
- **Description**: `TeamMember`, `TeamRole`, `TeamRepository` contract, use cases create/rename/set active/list. Name trimmed and non-empty. Duplicate names: warn but allow (prototype allows; confirm).
- **Dependencies**: DB-07.
- **Files**: `f/team/domain/**`.
- **Acceptance**: domain has no Flutter/Drift imports.
- **Testing**: use case unit tests with mocked repository.

### TEAM-02 — Team data layer · P0 · MVP · ✅ DONE
- **Description**: Drift DAO, model ↔ entity mapper, repository implementation; no delete method.
- **Dependencies**: TEAM-01, DB-02.
- **Files**: `f/team/data/**`.
- **Acceptance**: deactivation keeps the row and all job references.
- **Testing**: repository tests on in-memory DB.

### TEAM-03 — Équipe page · P0 · MVP · ✅ DONE
- **Description**: two panels/tables (Prothésistes, Praticiens) with add, rename, activate/deactivate (confirmation when dossiers are linked, as in the prototype), inactive members shown greyed in a separate filter.
- **Dependencies**: TEAM-02, SET-07.
- **Files**: `f/team/presentation/**`.
- **Acceptance**: inactive members excluded from new-assignment pickers (verified in JOB-05).
- **Testing**: `TeamCubit` bloc tests; widget test for add/deactivate.

### TEAM-04 — Member's associated dossiers · P2 · MVP · ✅ DONE
- **Description**: from a member row, open the dossier list pre-filtered on that practitioner/prosthetist (active and archived).
- **Dependencies**: TEAM-03, JOB-06.
- **Files**: `f/team/presentation/**`, `lib/app/router/app_router.dart`.
- **Acceptance**: count shown matches the list.
- **Testing**: widget test of navigation with filter.

---

## Prosthesis types

### TYPE-01 — Types domain and data · P0 · MVP · ✅ DONE
- **Description**: entity, repository contract and Drift implementation; create/rename/activate/deactivate; uniqueness on normalised label.
- **Dependencies**: DB-03, DB-07.
- **Files**: `f/prosthesis_types/domain/**`, `f/prosthesis_types/data/**`.
- **Acceptance**: renaming a type does not change `upper_type_label`/`lower_type_label` of existing dossiers.
- **Testing**: repository tests incl. rename isolation and duplicate refusal ("PPA Résine" vs "ppa resine").

### TYPE-02 — Types de prothèses page · P1 · MVP · ✅ DONE
- **Description**: list with add, rename, deactivate (confirmation), reactivate, reorder (sort order).
- **Dependencies**: TYPE-01, SET-07.
- **Files**: `f/prosthesis_types/presentation/**`.
- **Acceptance**: deactivated types hidden from new dossiers but kept on old ones.
- **Testing**: `ProsthesisTypesCubit` bloc tests.

### TYPE-03 — Type options for the dossier form · P1 · MVP · ✅ DONE
- **Description**: provide active types plus the dossier's current historical label when it is inactive/renamed (prototype `tOpts`, L291), plus "Aucune".
- **Dependencies**: TYPE-01.
- **Files**: `f/prosthesis_types/domain/usecases/get_type_options.dart`.
- **Acceptance**: editing an old dossier never silently changes its type label.
- **Testing**: unit tests.

---

## Dossiers

### JOB-01 — Dossier domain model and rules · P0 · MVP · ✅ DONE
- **Description**: `Job`, `ArchProsthesis`, `JobStatus` (Reçu/En cours/Terminé), `ReworkInfo`, `JobFilter`, `JobListItem`; `OverdueRule`; `DossierNumberPolicy` (`PPA-NNNN`, next = max(counter, highest suffix + 1)); `ProsthesisDescription`.
- **Dependencies**: DB-07.
- **Files**: `f/jobs/domain/entities/**`, `f/jobs/domain/rules/**`.
- **Acceptance**: rules match prototype L162–163, L307, L292.
- **Testing**: unit tests: numbering (gaps, non-PPA numbers, 5-digit overflow `PPA-10000`), overdue (today, completed, archived), description strings.

### JOB-02 — Change detection → history entries · P0 · MVP · ✅ DONE
- **Description**: port `diff()` with identical French messages (status, prosthetist, practitioner, rework flagged/cleared, prosthesis, delivery date) and add patient, number, reception date and rework reason changes; "Dossier modifié" when nothing tracked changed; creation message "Dossier créé et affecté à <prosthetist>".
- **Dependencies**: JOB-01.
- **Files**: `f/jobs/domain/rules/job_change_detector.dart`.
- **Acceptance**: one entry per changed field, with event type, old/new values and message.
- **Testing**: table-driven unit tests per field.

### JOB-03 — Dossier data layer · P0 · MVP · ✅ DONE
- **Description**: DAO + repository: `watchJobs(filter)` (joins names, excludes archived unless requested), create/update/archive **in one transaction with their history rows**, number allocation inside the transaction (counter advanced only when the generated number is used), UNIQUE violation → `DuplicateDossierNumberFailure`.
- **Dependencies**: JOB-01, DB-03, TEAM-02, TYPE-01.
- **Files**: `f/jobs/data/**`.
- **Acceptance**: a failed history insert rolls back the job change; concurrent number generation cannot duplicate.
- **Testing**: repository tests on in-memory DB, incl. rollback and filters.

### JOB-04 — Create and update use cases · P0 · MVP · ✅ DONE
- **Description**: validation: number required and unique; patient required; at least one type; teeth 0–16 and forced to 0 without type; reception date required; delivery default = reception + configured days (7); practitioner/prosthetist must be active **for new assignments** (existing inactive assignment may stay); rework reason optional (Q3); history built via JOB-02 with the current operator.
- **Dependencies**: JOB-02, JOB-03, SET-08.
- **Files**: `f/jobs/domain/usecases/create_job.dart`, `update_job.dart`, `get_next_dossier_number.dart`.
- **Acceptance**: every prototype validation in analysis §8 enforced, plus uniqueness.
- **Testing**: unit tests for each validation and for history produced.

### JOB-05 — Dossier form (create/edit) · P0 · MVP · ✅ DONE
- **Description**: desktop form (dialog or side panel ≥ 720 px) with sections: identification, assignment, prothèse supérieure, prothèse inférieure, statut et dates, reprise. Inline errors, Ctrl+S to save, Esc to cancel, unsaved-changes guard.
- **Dependencies**: JOB-04, TYPE-03, SET-07.
- **Files**: `f/jobs/presentation/cubit/job_form_cubit.dart`, `f/jobs/presentation/widgets/job_form.dart`.
- **Acceptance**: pre-fill identical to the prototype (next number, first active practitioner/prosthetist, first type as upper, status Reçu, today, today + 7).
- **Testing**: `JobFormCubit` bloc tests; widget test for validation messages.

### JOB-06 — Dossier list page · P0 · MVP · ✅ DONE
- **Description**: table with prototype columns; search on number or patient (separate fields, accent-insensitive, debounced); filters status, practitioner, prosthetist (inactive members included in filters), rework (all/only/excluding), **overdue only**, **archived**; sort by reception date desc (column sorting); overdue in red; empty states with prototype wording.
- **Dependencies**: JOB-03, SET-07.
- **Files**: `f/jobs/presentation/bloc/job_list_bloc.dart`, `f/jobs/presentation/pages/jobs_page.dart`, widgets.
- **Acceptance**: filters combine with AND; results update live after edits.
- **Testing**: `JobListBloc` tests; repository filter tests.

### JOB-07 — Dossier details page · P1 · MVP · ✅ DONE
- **Description**: read view with all fields, status/rework tags, history timeline (HIST-02), actions Modifier, Archiver/Désarchiver.
- **Dependencies**: JOB-05, HIST-02.
- **Files**: `f/jobs/presentation/pages/job_details_page.dart`, `cubit/job_details_cubit.dart`.
- **Acceptance**: route `/jobs/:id` works; archived dossiers clearly marked.
- **Testing**: `JobDetailsCubit` tests.

### JOB-08 — Archive and unarchive · P0 · MVP · ✅ DONE
- **Description**: replaces prototype deletion (Q1: archive only). Confirmation dialog; sets `archived_at`; history `archived`/`unarchived`. Archived dossiers excluded from list, dashboard and default statistics, visible with the archive filter and in history.
- **Dependencies**: JOB-03.
- **Files**: `f/jobs/domain/usecases/archive_job.dart`, `unarchive_job.dart`, presentation.
- **Acceptance**: no code path deletes a dossier.
- **Testing**: use case + repository tests.

### JOB-09 — Desktop productivity shortcuts · P3 · ✅ DONE
- **Description**: Ctrl+N new dossier, Ctrl+F focus search, Enter opens selected row, remembered column widths and last filters (shared_preferences).
- **Dependencies**: JOB-06.
- **Files**: `f/jobs/presentation/**`.
- **Acceptance**: shortcuts documented in the user guide.
- **Testing**: widget tests for shortcuts.
- **Note**: column widths are not remembered: the dossier table uses fixed columns that cannot be resized, so there is nothing to store. Enter/Space opens the focused row (rows are focusable).

---

## History

### HIST-01 — History repository · P0 · MVP · ✅ DONE
- **Description**: insert-only writes (used by JOB-03 inside its transactions), `watchForJob`, `watchGlobal(filter: date range, event type, dossier number, actor)`.
- **Dependencies**: DB-03.
- **Files**: `f/history/domain/**`, `f/history/data/**`.
- **Acceptance**: no update/delete API exists.
- **Testing**: repository tests, ordering by `occurred_at`.

### HIST-02 — History timeline widget · P1 · MVP · ✅ DONE
- **Description**: newest first, "dd/MM/yyyy HH:mm – <operator>" then message (prototype L375); local time display.
- **Dependencies**: HIST-01, SET-07.
- **Files**: `f/history/presentation/widgets/history_timeline.dart`.
- **Acceptance**: legacy imported entries displayed with their original text and time.
- **Testing**: widget test.

### HIST-03 — Global Historique page · P1 · MVP · ✅ DONE
- **Description**: paginated table of all events with filters; click opens the dossier (including archived).
- **Dependencies**: HIST-01, JOB-07.
- **Files**: `f/history/presentation/**`.
- **Acceptance**: smooth with 100 000 entries (pagination).
- **Testing**: `HistoryBloc` tests.

---

## Dashboard

### DASH-01 — Dashboard summary query · P1 · MVP · ✅ DONE
- **Description**: aggregated SQL for non-archived dossiers: total, received, in progress, completed, overdue, rework; 10 most recent; upcoming deliveries (not completed, due within 7 days, including today); workload per active prosthetist (non-completed dossiers).
- **Dependencies**: JOB-03.
- **Files**: `f/dashboard/domain/**`, `f/dashboard/data/**`.
- **Acceptance**: same overdue rule as JOB-01.
- **Testing**: repository tests with a fixed clock and fixture data.

### DASH-02 — Tableau de bord page · P1 · MVP · ✅ DONE
- **Description**: KPI cards, recent dossiers table, upcoming deliveries table, workload bars; loading/empty/error states.
- **Dependencies**: DASH-01, SET-07.
- **Files**: `f/dashboard/presentation/**`.
- **Acceptance**: live update after a dossier change.
- **Testing**: `DashboardCubit` tests; widget test.

### DASH-03 — Dashboard drill-down · P2 · MVP · ✅ DONE
- **Description**: clicking a KPI opens the dossier list with the matching filter.
- **Dependencies**: DASH-02, JOB-06.
- **Files**: `f/dashboard/presentation/**`, router.
- **Acceptance**: counts equal list lengths.
- **Testing**: widget test.

---

## Statistics

### STAT-01 — Statistics report builder · P1 · ✅ DONE
- **Description**: port every prototype panel (analysis §6.8): KPIs, per prosthetist (all / in progress / completed / rework), per type (upper + lower counted separately), prosthetist × type matrix, per practitioner (all / rework), by status, rework reasons; include inactive members.
- **Dependencies**: JOB-03.
- **Files**: `f/statistics/domain/**`, `f/statistics/data/**`.
- **As built**: pure-Dart `StatisticsCalculator` over the dossier stream (like ADR-027), no data layer. The prototype's "Espace de stockage" panel is not repeated: the database size is in Paramètres → Base de données.
- **Acceptance**: identical figures to the prototype formulas on fixture data.
- **Testing**: unit/repository tests against a prototype fixture.

### STAT-02 — Statistiques page · P1 · ✅ DONE
- **Description**: KPI cards and bar panels (custom widgets, no chart package needed), matrix table, reasons list.
- **Dependencies**: STAT-01, SET-07.
- **Files**: `f/statistics/presentation/**`.
- **Acceptance**: readable at 1100 px width.
- **Testing**: `StatisticsCubit` tests.

### STAT-03 — Date range and overdue statistics · P2 · ✅ DONE
- **Description**: date range on reception date (per Q11) with presets (ce mois, ce trimestre, cette année, tout); overdue per prosthetist/practitioner; option to include archived.
- **Dependencies**: STAT-02.
- **Files**: `f/statistics/**`.
- **Acceptance**: range boundaries inclusive.
- **Testing**: unit tests on boundaries.

---

## Import / export

### IMP-01 — CSV reader · P1 · ✅ DONE
- **Description**: port prototype `readCsv`: UTF-8 with Windows-1252 fallback (explicit 0x80–0x9F mapping), BOM removal, separator detection `;`/tab/`,`, quoted fields.
- **Dependencies**: SET-03.
- **Files**: `f/import_export/data/readers/csv_reader.dart`.
- **Acceptance**: same rows as prototype for fixtures.
- **Testing**: fixtures in both encodings and three separators.

### IMP-02 — XLSX reader · P1 · ✅ DONE
- **Description**: read all sheets with `excel`; convert date cells to `YYYY-MM-DD`, booleans to Oui/Non; reject `.xls`/encrypted files (OLE header) with the prototype message.
- **Dependencies**: SET-02 (add `excel`).
- **Files**: `f/import_export/data/readers/xlsx_reader.dart`.
- **As built**: the `excel` package does not handle the 1904 date system, so `date1904` is read from `xl/workbook.xml` (package `archive`) and dates are shifted by 1 462 days.
- **Acceptance**: reads the prototype's own export and template.
- **Testing**: fixtures incl. 1904 date system and date-formatted numbers.

### IMP-03 — Header detection and import plan · P1 · ✅ DONE
- **Description**: port `findTable` and `plan` (aliases, three modes, duplicate numbers in file, missing patient, people/type creation, teeth/status/date/rework parsing, warnings).
- **Dependencies**: IMP-01, IMP-02, JOB-01, DB-07.
- **Files**: `f/import_export/domain/**`.
- **Acceptance**: plan identical to prototype for shared fixtures; pure domain code.
- **Testing**: extensive table-driven unit tests.

### IMP-04 — Apply import safely · P1 · ✅ DONE
- **Description**: automatic safety backup (BAK-02) then one transaction: create people/types, insert/update dossiers with history ("Dossier importé depuis Excel", "Import Excel – …"), numbers for rows without one. Any error → full rollback. "Annuler l'import" restores the safety copy (replace restore).
- **Dependencies**: IMP-03, BAK-05, JOB-03.
- **Files**: `f/import_export/data/import_repository_impl.dart`, use cases.
- **As built**: safety backup `labo-ppa-avant-import-<date>.json` in the backup folder, then `ImportStore` writes everything in one transaction. "Annuler l'import" restores that file (replace restore, ADR-028). Replace mode archives absent dossiers instead of deleting them (ADR-031).
- **Acceptance**: invalid import never partially applied; undo returns exact prior state.
- **Testing**: repository tests with forced failure mid-import.

### IMP-05 — Import wizard UI and template · P1 · ✅ DONE
- **Description**: steps: choose file → preview (counts, expandable lists, mode selector) → confirm → result with undo; "Télécharger un modèle" XLSX.
- **Dependencies**: IMP-04.
- **Files**: `f/import_export/presentation/**`.
- **Acceptance**: nothing modified before confirmation.
- **Testing**: `ImportBloc` tests.

### EXP-01 — Excel export · P1 · ✅ DONE
- **Description**: sheets *Dossiers* (13 prototype columns, practitioner column dropped for single-practitioner scope) and *Historique* (all-practitioner scope), title + summary subtitle, header styling, status colours, dd/mm/yyyy dates; file name as prototype; save via `file_picker`.
- **Dependencies**: JOB-03, HIST-01.
- **Files**: `f/import_export/data/excel_exporter.dart`, use case.
- **Acceptance**: re-importable by IMP-02/03 without losing data.
- **Testing**: export → import round trip test.

### EXP-02 — PDF report · P2 · ✅ DONE
- **Description**: A4 landscape table matching the prototype print view, bundled font for accents, repeated header row, page numbers.
- **Dependencies**: JOB-03, SET-05 (add `pdf`).
- **Files**: `f/import_export/data/pdf_report_builder.dart`.
- **Acceptance**: generated offline; accents correct.
- **Testing**: unit test that the PDF builds and contains expected text.

### EXP-03 — Export dialog and printing · P2 · ⏸ BLOCKED (code and tests done; manual print check on a Windows printer needed)
- **Description**: dialog with scope (all / one practitioner), buttons Excel, PDF, Imprimer (`printing` package).
- **Dependencies**: EXP-01, EXP-02.
- **Files**: `f/import_export/presentation/**`.
- **Acceptance**: prints to a Windows printer and to "Microsoft Print to PDF".
- **Testing**: `ExportCubit` tests; manual print check.

---

## Backup / restore

### BAK-01 — Backup format and serializer · P0 · MVP · ✅ DONE
- **Description**: versioned envelope (ARCHITECTURE §12), canonical JSON, SHA-256 (`crypto`), reader registry by `formatVersion`.
- **Dependencies**: DB-01.
- **Files**: `f/backup/domain/**`, `f/backup/data/backup_codec.dart`.
- **Acceptance**: deterministic output for identical data.
- **Testing**: encode/decode round trip; checksum mismatch detected.

### BAK-02 — Manual backup · P0 · MVP · ✅ DONE · button removed 2026-12-19 at your request, the automatic copy replaces it (ADR-034)
- **Description**: "Sauvegarder" (sidebar + Paramètres) writes `sauvegarde-labo-ppa-<date>-<hhmm>.json` to a chosen/default folder inside a read transaction; records `last_backup_at` shown in the UI ("Dernière sauvegarde : …").
- **Dependencies**: BAK-01, DB-06.
- **Files**: `f/backup/**`.
- **Acceptance**: file written atomically (temp file + rename).
- **Testing**: repository test on temp folder.

### BAK-03 — Automatic daily copy · P1 · MVP · ✅ DONE
- **Description**: on startup and after changes (debounced), write `labo-ppa-copie-YYYY-MM-DD.json` in the backup folder (prototype L199); keep N days (default 30, configurable); visible warning banner if writing fails (prototype `#dirWarn`).
- **Dependencies**: BAK-02.
- **Files**: `f/backup/**`, `lib/app/shell/backup_status_banner.dart`.
- **As built**: `BackupStatusCubit` (shell scope) writes the copy at startup and 5 s after the last change; the warning with "Réessayer" is shown in the sidebar block (`BackupPanel`) rather than a separate banner.
- **Acceptance**: failure never blocks work but is always visible.
- **Testing**: unit tests for retention and failure state.

### BAK-04 — Inspect and validate backup files · P0 · MVP · ✅ DONE
- **Description**: detect v1 or legacy prototype format; validate structure, version, checksum, references, enum values, dates; build a preview (counts, backup date, app version).
- **Dependencies**: BAK-01.
- **Files**: `f/backup/domain/usecases/inspect_backup_file.dart`, data.
- **Acceptance**: invalid files refused with a precise French message and no change.
- **Testing**: fixtures: valid, truncated, tampered, future version, legacy.

### BAK-05 — Restore (replace) · P0 · MVP · ✅ DONE
- **Description**: safety backup of current data, build a new DB file from the backup, verify, swap files, reopen; original kept as `labo_ppa.before-restore-<ts>.sqlite`. Explicit destructive confirmation.
- **As built (ADR-028)**: JSON safety copy + `VACUUM INTO labo_ppa.before-restore-<ts>.sqlite`, then the replacement runs in **one SQLite transaction** (triggers dropped and recreated inside it, `foreign_key_check` before commit) instead of a file swap. Double confirmation in the UI, as in the prototype.
- **Dependencies**: BAK-04, DB-04.
- **Files**: `f/backup/data/restore_service.dart`, `lib/core/database/database_location.dart`.
- **Acceptance**: failure at any step leaves the original DB usable.
- **Testing**: tests with injected failures at each step.

### BAK-06 — Restore (merge) · P1 · MVP · ✅ DONE
- **Description**: port `mergePlan`/`applyMerge` in one transaction (people by role+normalised name, types by normalised label, skip same number+patient incl. previous number, renumber collisions, history entry).
- **Dependencies**: BAK-04, JOB-03.
- **Files**: `f/backup/domain/merge_planner.dart`, data.
- **Acceptance**: merge preview counts equal applied counts.
- **Testing**: unit tests replicating prototype merge cases.

### BAK-07 — Legacy prototype data import · P0 · MVP · ✅ DONE
- **Description**: map the prototype JSON (`team`, `jobs`, `types`, `n`, `user`, `bk`) through a port of `fill()`/`mig()`: legacy statuses, single `type` field, missing dates, `resp` role removal; new UUIDs with `legacy_id`; duplicate or empty numbers renumbered with `previous_dossier_number`; log entries imported as `legacy` history with original timestamp/author/text; types used by dossiers but missing from the list created as inactive. Available on an empty database (replace) or as merge.
- **Dependencies**: BAK-04, BAK-05, BAK-06.
- **Files**: `f/backup/data/legacy/prototype_backup_mapper.dart`.
- **As built**: `f/backup/data/legacy_prototype_mapper.dart`. Prototype ids are mapped to new UUIDs during the import; the `team_members.legacy_id` column is not filled (the prototype ids are not needed after import). Each dossier gets an `imported` history entry plus its log lines as `legacy` entries.
- **Acceptance**: a real prototype backup imports with 100 % of dossiers, people, types and log lines accounted for in a summary.
- **Testing**: fixtures generated from the prototype (incl. its seed data and legacy values).

### BAK-08 — Backup and restore UI · P0 · MVP · ✅ DONE
- **Description**: Paramètres → Sauvegarde section: last backup, backup folder, auto-copy status; "Restaurer" wizard: choose file → preview → merge or replace → confirmation → result with safety copy path.
- **Dependencies**: BAK-02 … BAK-07.
- **Files**: `f/backup/presentation/**`.
- **Acceptance**: destructive operations always require explicit confirmation; nothing silently overwritten.
- **Testing**: `RestoreBloc` and `BackupCubit` tests.
- **As built**: `RestoreCubit` + page `/settings/restore`; `BackupStatusCubit` + sidebar `BackupPanel`. Tests: `backup_cubits_test.dart`, `restore_page_test.dart`.

---

## Testing

### TEST-01 — Shared fixtures and test helpers · P1 · MVP · ✅ DONE
- **Description**: in-memory DB factory, fixed clock, entity builders, fixture files (prototype backups, xlsx/csv samples).
- **Dependencies**: DB-02.
- **Files**: `test/helpers/**`, `test/fixtures/**`.
- **Acceptance**: used by all repository tests.
- **Testing**: n/a.

### TEST-02 — Persistence after restart · P0 · MVP · ✅ DONE
- **Description**: create data with a file DB, close, reopen, verify all tables; same after a restore.
- **Dependencies**: JOB-03, BAK-05.
- **Files**: `test/integration/persistence_test.dart`.
- **Acceptance**: passes in CI on Windows.
- **Testing**: itself.

### TEST-03 — Performance check · P2 · MVP · ✅ DONE
- **Description**: 10 000 dossiers / 100 000 history rows: list filter < 200 ms, dashboard < 300 ms, backup < 5 s.
- **Dependencies**: JOB-06, DASH-01, BAK-02.
- **Files**: `test/performance/**`.
- **Measured (Linux container, 2026-12-19)**: list filter 130 ms, dashboard 210 ms, backup 3.5 s. Test assertions allow 2× for slower CI machines.
- **Acceptance**: thresholds met or indexes adjusted.
- **Testing**: itself.

### TEST-04 — UI states and widget coverage · P2 · MVP · ✅ DONE
- **Description**: review every page for empty/loading/error states and French wording; widget tests for main pages.
- **Dependencies**: Phases 2–5 UI tasks.
- **Files**: `test/features/**`.
- **Acceptance**: no unhandled state; no English text in the UI.
- **Testing**: itself.

### TEST-05 — Upgrade test MVP → V1 · P1 · ✅ DONE
- **Description**: open an MVP-era database with the V1 build; verify migrations and data.
- **Dependencies**: DB-04, PKG-02.
- **Files**: `test/core/database/migration_test.dart`.
- **Acceptance**: zero data loss.
- **Testing**: itself.

---

## Windows packaging

### PKG-01 — App identity and MSIX configuration · P1 · MVP · ✅ DONE
- **Description**: app icon, publisher/company names (determines app-data folder), version, `msix` config (capabilities: none beyond file access through pickers; no `internetClient`).
- **Dependencies**: SET-01.
- **Files**: `pubspec.yaml` (msix_config), `windows/runner/resources/app_icon.ico`.
- **As built**: icon in `assets/branding/app_icon.png` and `app_icon.ico`; CI step `dart run msix:create` uploads an internal test package (ADR-029).
- **Acceptance**: `dart run msix:create` produces a package.
- **Testing**: install on a test VM.

### PKG-02 — MVP internal build and install guide · P1 · MVP · ⏸ BLOCKED (manual install test on Windows 10/11 needed)
- **Description**: signed with a test certificate; French install guide including data/backup locations and how to back up before reinstalling.
- **Dependencies**: PKG-01, Phase 5.
- **Files**: `docs/INSTALLATION.md`.
- **Acceptance**: installs and runs offline on Windows 10 and 11.
- **Testing**: manual checklist.

### PKG-03 — Production signing · P2 · ⏸ BLOCKED (decision needed: purchased code-signing certificate vs. internal certificate; see docs/INSTALLATION.md §8)
- **Description**: choose code-signing approach (purchased certificate vs. internal) — decision needed from you.
- **Dependencies**: PKG-02.
- **Files**: build scripts, `docs/RELEASE.md` (release steps written; signing choice still open).
- **Acceptance**: no SmartScreen/installation trust warnings on target machines.
- **Testing**: install on a clean machine.

### PKG-04 — Versioning and release notes · P2 · ✅ DONE
- **Description**: semantic versioning, `CHANGELOG.md`, version shown in Paramètres.
- **Dependencies**: PKG-01.
- **Files**: `CHANGELOG.md`, `pubspec.yaml`.
- **Acceptance**: version consistent across pubspec, MSIX and UI.
- **Testing**: unit test reading version info.

### PKG-05 — French user guide · P3 · 🔎 WRITTEN, awaiting your review (docs/GUIDE_UTILISATEUR.md)
- **Description**: short guide: daily workflow, backup/restore, import/export, shortcuts.
- **Dependencies**: Phases 7–9.
- **Files**: `docs/GUIDE_UTILISATEUR.md`.
- **Acceptance**: reviewed by you.
- **Testing**: n/a.
