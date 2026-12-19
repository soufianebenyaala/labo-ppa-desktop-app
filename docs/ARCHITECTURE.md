# Labo PPA — Flutter Architecture

Target: Flutter Desktop for Windows 10/11, Dart, fully **local and offline**. No Supabase, Firebase, REST/GraphQL, cloud auth, sync or telemetry in Version 1.

Decisions and their reasoning are recorded in [ARCHITECTURE_DECISIONS.md](ARCHITECTURE_DECISIONS.md). The prototype behaviour being migrated is described in [PROTOTYPE_ANALYSIS.md](PROTOTYPE_ANALYSIS.md).

---

## 1. Layers

```
presentation  (pages, widgets, BLoC/Cubit)   — Flutter, French UI text
      │ calls
domain        (entities, value objects, repository contracts, use cases, business rules) — pure Dart
      ▲ implements
data          (Drift tables/DAOs, models, mappers, repository implementations, file I/O)
```

Rules (from the project instructions):
- Widgets never touch the database; BLoCs never contain SQL.
- The domain layer imports neither Flutter nor Drift.
- Repository interfaces live in `domain/`, implementations in `data/`.
- Everything is wired through GetIt.

## 2. Project structure

```
lib/
  main.dart                       # bootstrap: logger, single-instance lock, DI, runApp
  app/
    app.dart                      # MaterialApp.router, theme, French locale
    router/app_router.dart        # go_router with ShellRoute (sidebar)
    router/routes.dart            # route path constants
    theme/app_theme.dart          # colours, typography, component themes
    theme/app_colors.dart
    di/injection.dart             # GetIt registrations
    shell/app_shell.dart          # permanent sidebar + content area + operator selector
  core/
    database/
      app_database.dart           # @DriftDatabase, migration strategy, PRAGMAs
      database_location.dart      # resolves %APPDATA% path
      tables/                     # team_members, prosthesis_types, jobs, job_history, app_settings
      converters/                 # LocalDate, enums
      migrations/                 # step-by-step migrations + exported schema snapshots
    errors/                       # Failure hierarchy, exceptions, Result type
    constants/                    # status labels, defaults (7 days, 16 teeth), file names
    utils/                        # normalize(), date helpers, clock abstraction
    widgets/                      # page header, data table, empty/error/loading states, confirm dialog
    instance/single_instance_lock.dart
  features/
    dashboard/       {data,domain,presentation}
    jobs/            {data,domain,presentation}   # "Dossiers"
    team/            {data,domain,presentation}
    prosthesis_types/{data,domain,presentation}
    history/         {data,domain,presentation}
    statistics/      {data,domain,presentation}
    import_export/   {data,domain,presentation}
    backup/          {data,domain,presentation}
    settings/        {data,domain,presentation}
  shared/
    widgets/  models/  extensions/
assets/
  fonts/InstrumentSans-*.ttf      # bundled, offline
test/                             # mirrors lib/
```

Navigation (sidebar order, route paths in English): Tableau de bord `/dashboard`, Dossiers `/jobs` (details `/jobs/:id`), Équipe `/team`, Types de prothèses `/prosthesis-types`, Statistiques `/statistics`, Historique `/history`, Paramètres `/settings`. UI widgets come from `package:material_ui` (ADR-020). Import/export and backup/restore actions are reachable from Dossiers and Paramètres (and the sidebar footer for "Sauvegarder").

## 3. Database schema (Drift / SQLite, schema version 1)

Conventions: `TEXT` UUID v4 primary keys; timestamps `TEXT` ISO 8601 UTC (`2027-01-05T09:14:03.120Z`); calendar dates `TEXT` `YYYY-MM-DD`; booleans `INTEGER` 0/1; `PRAGMA foreign_keys = ON`; foreign keys `ON DELETE RESTRICT` (nothing is ever cascaded away).

### 3.1 `team_members`

| Column | Type | Constraints |
|---|---|---|
| id | TEXT | PK |
| full_name | TEXT | NOT NULL, length ≥ 1 |
| role | TEXT | NOT NULL, CHECK IN ('practitioner','prosthetist') |
| is_active | INTEGER | NOT NULL DEFAULT 1 |
| legacy_id | TEXT | NULL (prototype id, for legacy import traceability) |
| created_at / updated_at | TEXT | NOT NULL |

Index: `(role, is_active, full_name)`.

### 3.2 `prosthesis_types`

| Column | Type | Constraints |
|---|---|---|
| id | TEXT | PK |
| label | TEXT | NOT NULL |
| normalized_label | TEXT | NOT NULL, UNIQUE (accent/case-insensitive duplicate guard, same `normalize()` as the prototype) |
| is_active | INTEGER | NOT NULL DEFAULT 1 |
| sort_order | INTEGER | NOT NULL DEFAULT 0 |
| created_at / updated_at | TEXT | NOT NULL |

Seeded by migration v1 with the six initial types.

### 3.3 `jobs`

| Column | Type | Constraints |
|---|---|---|
| id | TEXT | PK |
| dossier_number | TEXT | NOT NULL, UNIQUE |
| previous_dossier_number | TEXT | NULL (prototype `ancienNum`) |
| patient_reference | TEXT | NOT NULL |
| practitioner_id | TEXT | NULL, FK → team_members |
| prosthetist_id | TEXT | NULL, FK → team_members |
| upper_type_id | TEXT | NULL, FK → prosthesis_types |
| upper_type_label | TEXT | NULL — **historical label snapshot** |
| upper_teeth_count | INTEGER | NOT NULL DEFAULT 0, CHECK 0–16 |
| lower_type_id / lower_type_label / lower_teeth_count | | same as upper |
| status | TEXT | NOT NULL, CHECK IN ('received','in_progress','completed') |
| received_date | TEXT | NOT NULL (`YYYY-MM-DD`) |
| expected_delivery_date | TEXT | NOT NULL |
| needs_rework | INTEGER | NOT NULL DEFAULT 0 |
| rework_reason | TEXT | NULL |
| created_at / updated_at | TEXT | NOT NULL |
| archived_at | TEXT | NULL (NULL = active) |

CHECKs: teeth count is 0 when the side has no label. "At least one type" is enforced in the use case (legacy/imported rows may lack a type and must be completed later, as in the prototype).

Indexes: `status`, `practitioner_id`, `prosthetist_id`, `received_date`, `expected_delivery_date`, `archived_at`, `needs_rework`.

The type id and the label are both kept: the id supports statistics by current type, the label preserves the meaning of old dossiers when a type is renamed or deactivated.

### 3.4 `job_history` (append-only)

| Column | Type | Constraints |
|---|---|---|
| id | TEXT | PK |
| job_id | TEXT | NOT NULL, FK → jobs |
| occurred_at | TEXT | NOT NULL (UTC ISO) |
| actor_name | TEXT | NOT NULL (snapshot of operator name) |
| actor_member_id | TEXT | NULL, FK → team_members |
| event_type | TEXT | NOT NULL — `created`, `status_changed`, `prosthetist_changed`, `practitioner_changed`, `rework_flagged`, `rework_cleared`, `rework_reason_changed`, `prosthesis_changed`, `delivery_date_changed`, `received_date_changed`, `patient_changed`, `number_changed`, `updated`, `archived`, `unarchived`, `imported`, `import_updated`, `merged_from_backup`, `legacy` |
| field_name / old_value / new_value | TEXT | NULL (machine-readable change) |
| message | TEXT | NOT NULL (French, same wording as the prototype, e.g. `Statut : Reçu → En cours`) |

Index: `(job_id, occurred_at)`, `occurred_at`, `event_type`.

Append-only is enforced twice: repositories expose no update/delete, and SQLite triggers `BEFORE UPDATE` / `BEFORE DELETE ON job_history` raise `ABORT`. Restore never deletes history rows in place (it builds a new database file, see §9).

### 3.5 `app_settings`

| Column | Type |
|---|---|
| key | TEXT PK |
| value | TEXT NOT NULL |
| updated_at | TEXT NOT NULL |

Keys: `next_dossier_sequence`, `current_operator_name`, `current_operator_member_id`, `last_backup_at`, `auto_backup_folder`, `default_delivery_days` (7). Business data that must travel with backups lives here; pure UI preferences (window size, last filters) live in `shared_preferences`.

## 4. Domain entities and value objects

- `TeamMember { id, fullName, role: TeamRole, isActive, createdAt, updatedAt }`, `TeamRole { practitioner, prosthetist }`.
- `ProsthesisType { id, label, isActive, sortOrder }`.
- `Job { id, dossierNumber, previousDossierNumber?, patientReference, practitionerId?, prosthetistId?, upper: ArchProsthesis?, lower: ArchProsthesis?, status: JobStatus, receivedDate: LocalDate, expectedDeliveryDate: LocalDate, rework: ReworkInfo, createdAt, updatedAt, archivedAt? }`.
- `ArchProsthesis { typeId?, typeLabel, teethCount (0–16) }`.
- `JobStatus { received ('Reçu'), inProgress ('En cours'), completed ('Terminé') }`.
- `ReworkInfo { needsRework, reason? }`.
- `JobHistoryEntry { id, jobId, occurredAt, actorName, actorMemberId?, eventType, fieldName?, oldValue?, newValue?, message }`.
- `Operator { name, memberId? }` (default "Chef de laboratoire").
- `LocalDate` (date without time), `DossierNumber` (format + sequence parsing).
- Read models: `JobListItem` (job + resolved names), `JobFilter`, `DashboardSummary`, `StatisticsReport`, `ImportPlan`, `BackupPreview`.

Pure business rules (domain services, unit-tested without database):
- `OverdueRule`: not completed, not archived, `expectedDeliveryDate < today`.
- `DossierNumberPolicy`: `PPA-` + 4-digit zero-padded sequence; next = `max(counter, highest PPA-<digits> + 1)`.
- `JobChangeDetector`: port of the prototype `diff()` plus the fields it missed; produces history entries.
- `ProsthesisDescription`: `Sup : <type> (<n> dents) ; Inf : …`.
- `TextNormalizer`: port of `nrm()` (strip accents, lowercase, non-alphanumerics → space) and name matching ignoring `Dr/Docteur/Pr`.

## 5. Repository contracts (domain)

```dart
abstract interface class TeamRepository {
  Stream<List<TeamMember>> watchAll({TeamRole? role, bool? isActive});
  Future<Result<TeamMember>> create(String fullName, TeamRole role);
  Future<Result<TeamMember>> rename(String id, String fullName);
  Future<Result<void>> setActive(String id, bool isActive);
}

abstract interface class ProsthesisTypeRepository {
  Stream<List<ProsthesisType>> watchAll({bool? isActive});
  Future<Result<ProsthesisType>> create(String label);
  Future<Result<ProsthesisType>> rename(String id, String label);
  Future<Result<void>> setActive(String id, bool isActive);
}

abstract interface class JobRepository {
  Stream<List<JobListItem>> watchJobs(JobFilter filter);
  Future<Result<Job>> getById(String id);
  Future<Result<bool>> dossierNumberExists(String number, {String? excludingJobId});
  Future<Result<String>> peekNextDossierNumber();
  /// Inserts the job and its history entries in one transaction.
  Future<Result<Job>> create(Job job, List<JobHistoryEntry> history);
  Future<Result<Job>> update(Job job, List<JobHistoryEntry> history);
  Future<Result<void>> setArchived(String id, bool archived, JobHistoryEntry entry);
}

abstract interface class JobHistoryRepository {
  Stream<List<JobHistoryEntry>> watchForJob(String jobId);
  Stream<List<JobHistoryEntry>> watchGlobal(HistoryFilter filter);
}

abstract interface class DashboardRepository { Stream<DashboardSummary> watchSummary(LocalDate today); }
abstract interface class StatisticsRepository { Future<Result<StatisticsReport>> build(StatisticsQuery q); }
abstract interface class SettingsRepository { /* operator, backup folder, default delivery days, last backup */ }
abstract interface class BackupRepository {
  Future<Result<BackupFile>> exportTo(String folder);
  Future<Result<BackupPreview>> inspect(String path);   // validates format, version, counts, checksum
  Future<Result<void>> restoreReplace(BackupPreview p);  // new DB file + swap
  Future<Result<MergeReport>> restoreMerge(BackupPreview p);
}
abstract interface class ImportRepository { Future<Result<void>> apply(ImportPlan plan); } // one transaction
```

History is written only through `JobRepository` (same transaction as the change), so a dossier change can never be saved without its history.

## 6. Use cases (one class each, `call()` method)

- Team: `GetTeamMembers`, `CreateTeamMember`, `RenameTeamMember`, `SetTeamMemberActive`, `GetMemberJobs`.
- Types: `GetProsthesisTypes`, `CreateProsthesisType`, `RenameProsthesisType`, `SetProsthesisTypeActive`.
- Dossiers: `GetNextDossierNumber`, `CreateJob`, `UpdateJob` (covers assignment, status, rework, dates), `ArchiveJob`, `UnarchiveJob`, `WatchJobs`, `GetJobDetails`.
- History: `WatchJobHistory`, `WatchGlobalHistory`.
- Dashboard: `WatchDashboardSummary`.
- Statistics: `BuildStatisticsReport`.
- Import/export: `ParseImportFile`, `BuildImportPlan`, `ApplyImportPlan`, `ExportJobsToExcel`, `BuildJobsPdfReport`, `PrintJobsReport`, `ExportImportTemplate`.
- Backup: `CreateBackup`, `RunDailyAutoBackup`, `InspectBackupFile`, `RestoreBackupReplace`, `RestoreBackupMerge`, `ImportLegacyPrototypeBackup`.
- Settings: `GetSettings`, `SetCurrentOperator`, `SetBackupFolder`, `GetDatabaseInfo`.

## 7. BLoC / Cubit responsibilities

| Component | Type | Responsibility |
|---|---|---|
| `OperatorCubit` | Cubit | Current operator; exposes it to use cases that write history |
| `DashboardCubit` | Cubit | Subscribes to summary stream |
| `JobListBloc` | Bloc | Search text (debounced), filters, sort, archived toggle; subscribes to `watchJobs` |
| `JobFormCubit` | Cubit | Form state for create/edit, field validation, number uniqueness check, submit |
| `JobDetailsCubit` | Cubit | Loads one dossier + its history stream; archive/unarchive |
| `TeamCubit` | Cubit | Lists, create, rename, activate/deactivate per role |
| `ProsthesisTypesCubit` | Cubit | Same for types |
| `HistoryBloc` | Bloc | Global history with filters (date, event type, dossier) |
| `StatisticsCubit` | Cubit | Date range + report |
| `ImportBloc` | Bloc | Multi-step: pick file → parse → plan (mode) → preview → apply → done/undo |
| `ExportCubit` | Cubit | Scope selection, Excel/PDF/print |
| `BackupCubit` | Cubit | Create backup, last backup info, auto-backup status |
| `RestoreBloc` | Bloc | Pick → inspect/preview → choose merge/replace → confirm → result |
| `SettingsCubit` | Cubit | Preferences, database info, version |

States are immutable (`equatable`), with explicit `initial / loading / ready / failure` variants. BLoCs depend only on use cases.

## 8. Dependency injection (GetIt)

`configureDependencies()` in `app/di/injection.dart`, called once in `main()` before `runApp`:

1. Infrastructure singletons: `Logger`, `Clock`, `Uuid`, `SharedPreferences`, `AppDatabase` (opened at the resolved path), `FileStorage`.
2. Data sources / DAOs (lazy singletons).
3. Repository implementations registered **as their domain interfaces** (lazy singletons).
4. Use cases (factories or lazy singletons — they are stateless).
5. BLoCs/Cubits as factories, created by `BlocProvider` in routes. `OperatorCubit` is an app-wide singleton.

Each feature exposes a `registerXxxFeature(GetIt sl)` function to keep `injection.dart` small. Tests override registrations with mocktail fakes or an in-memory database.

## 9. Error handling

- `Result<T>` = `Success<T> | Err<Failure>` (sealed classes, no extra package).
- `Failure` sealed hierarchy: `ValidationFailure(field, messageKey)`, `DuplicateDossierNumberFailure`, `NotFoundFailure`, `DatabaseFailure`, `FileAccessFailure`, `ImportFormatFailure`, `BackupFormatFailure`, `UnsupportedBackupVersionFailure`, `UnexpectedFailure`.
- Data layer catches `SqliteException`/`DriftWrapperException`/`FileSystemException`, logs them with `logger` (stack trace included), and maps them to failures (e.g. UNIQUE constraint → `DuplicateDossierNumberFailure`). No exception is swallowed silently.
- Presentation maps failures to French messages in one place (`failure_messages.dart`) and shows them inline (forms) or as a dialog/snackbar.
- `FlutterError.onError` and `PlatformDispatcher.instance.onError` log uncaught errors to a rotating local log file in the app data folder.

## 10. Local storage locations (Windows)

| Data | Location |
|---|---|
| SQLite database | `getApplicationSupportDirectory()` → `%APPDATA%\<company>\Labo PPA\labo_ppa.sqlite` (exact folder name follows the Windows runner's company/product name; MSIX packages redirect `%APPDATA%` to the package's private folder, which is still per-user and outside the install directory) |
| Logs | `<same folder>\logs\` |
| Single-instance lock | `<same folder>\labo_ppa.lock` |
| Automatic daily backups | Default `Documents\Labo PPA\Sauvegardes\labo-ppa-copie-YYYY-MM-DD.json` (changeable in Paramètres) |
| Safety copies before restore/import | `Documents\Labo PPA\Sauvegardes\labo-ppa-avant-<restauration|import>-<date>-<hhmm>.json` |
| Exports | Folder chosen with `file_picker` (default Documents) |
| UI preferences | `shared_preferences` |

Never inside the installation directory, a temp folder or the project directory. `Paramètres` shows the database path and size, and can open the folder in Explorer.

## 11. Migration strategy

- `schemaVersion` starts at 1. Every change increments it and adds a step in `MigrationStrategy.onUpgrade` using Drift's `stepByStep` API generated from exported schema snapshots (`drift_dev make-migrations`).
- Schema snapshots (`drift_schemas/`) are committed; generated migration tests verify every `vN → vN+1` path and data preservation.
- Per-connection setup (`configureSqliteConnection`): `journal_mode = WAL`, `foreign_keys = ON`, `busy_timeout = 5000`; `beforeOpen` also enables foreign keys (in-memory test databases). Integrity check on first open after an upgrade (DB-04).
- Before running any upgrade, the database file is copied to `labo_ppa.before-v<N>.sqlite` so a failed migration is recoverable.
- Downgrades (newer DB opened by older app) are refused with a clear message rather than attempted.
- Backup JSON has its own `formatVersion`; restore code keeps readers for every past version, plus the prototype's legacy format.

## 12. Backup format (JSON, version 1)

```json
{
  "format": "labo-ppa-backup",
  "formatVersion": 1,
  "schemaVersion": 1,
  "appVersion": "1.0.0",
  "createdAt": "2027-01-05T17:02:11.000Z",
  "counts": { "team_members": 6, "prosthesis_types": 6, "jobs": 120, "job_history": 640 },
  "sha256": "<hash of the canonical JSON of data>",
  "data": { "team_members": [], "prosthesis_types": [], "jobs": [], "job_history": [], "app_settings": [] }
}
```

Restore flow: read → detect format (v1 or legacy prototype) → validate structure, version, checksum, referential integrity → preview counts → user chooses **merge** or **replace** → safety backup of current data → apply:
- **Replace**: write a complete new database file next to the current one in one transaction, verify it, close the current DB, rename current to `labo_ppa.before-restore-<ts>.sqlite`, move the new file into place, reopen. If any step fails, the original file is untouched.
- **Merge**: one transaction, prototype merge rules (team by role+normalised name, types by normalised label, skip same number+patient, renumber collisions keeping `previous_dossier_number`, history entry `merged_from_backup`).

## 13. Single instance

Two app windows writing the same database would reproduce the prototype's "two tabs" problem. `main()` takes an exclusive lock on `labo_ppa.lock` (`RandomAccessFile.lock(FileLock.exclusive)`); if it is held, the second instance shows "L'application est déjà ouverte" and exits.

## 14. Testing approach

- Domain rules: plain unit tests.
- Repositories/DAOs: `NativeDatabase.memory()` and temporary files (restart persistence).
- BLoCs: `bloc_test` + `mocktail`.
- Migrations: Drift generated schema tests.
- Import/backup: fixture files under `test/fixtures/` (xlsx, csv in UTF-8 and Windows-1252, prototype backups with legacy values and duplicate numbers).
- Widget tests for the main forms and empty/error states.
