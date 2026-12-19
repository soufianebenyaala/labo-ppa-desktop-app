# Labo PPA — Architecture Decision Records

Status values: **Proposed** (awaiting your approval), **Accepted**, **Superseded**.
All entries below were **Accepted** on 2026-12-16 when the plan was approved.

---

## ADR-001 — Local-only, offline Version 1
- **Context**: project instructions §3 make offline operation mandatory; the prototype already works offline.
- **Decision**: no network code, packages or capabilities in V1 (no Supabase, Firebase, HTTP clients, analytics, Google Fonts runtime fetching). MSIX manifest declares no `internetClient` capability.
- **Consequences**: multi-computer use is out of scope; the design keeps UUIDs, timestamps and repository interfaces so it can be added later without schema rewrites.

## ADR-002 — Flutter Desktop, flutter_bloc, Clean Architecture, feature-first
- **Context**: imposed stack; long-lived maintainable app.
- **Decision**: three layers per feature (domain/data/presentation); BLoC for multi-step flows (list filters, import, restore, history), Cubit elsewhere; `equatable` for state equality.
- **Consequences**: more files than a quick app, offset by testability. Abstractions are only added where a second implementation or a test needs them.

## ADR-003 — SQLite through Drift, SQLite bundled by `package:sqlite3` 3.x
- **Context**: verified on pub.dev (Dec 2026): `drift` 2.36, `drift_flutter` 0.3.1, `sqlite3` 3.9 bundles SQLite through Dart build hooks; `sqlite3_flutter_libs` is end-of-life (0.6.0+eol, "update to version 3.x of package:sqlite3 instead").
- **Decision**: use `drift` and `sqlite3` 3.x (`drift_flutter` dropped, see ADR-025); do **not** add `sqlite3_flutter_libs`. Run the database in a background isolate.
- **Consequences**: no external `sqlite3.dll` management. To verify in SET-02: whether the build hook downloads a prebuilt SQLite at **build** time (affects offline builds only, not runtime).

## ADR-004 — UUID text primary keys, legacy ids kept separately
- **Decision**: UUID v4 strings for every entity; prototype ids stored in `legacy_id` during legacy import.
- **Consequences**: safe future merging between computers; slightly larger indexes (irrelevant at lab scale).

## ADR-005 — Date and time storage
- **Decision**: calendar dates (`received_date`, `expected_delivery_date`) as `TEXT YYYY-MM-DD` via a `LocalDate` value object; instants (`created_at`, `updated_at`, `archived_at`, `occurred_at`) as ISO 8601 UTC text (Drift `store_date_time_values_as_text: true`). "Today" is the computer's local date, as in the prototype (L115).
- **Consequences**: no time-zone shift on calendar dates; the overdue rule compares local dates.

## ADR-006 — Prosthesis type id **and** label snapshot on dossiers
- **Context**: prototype stores labels only, so removing a type never changes old dossiers. Instructions require historical labels.
- **Decision**: `jobs.upper_type_id/lower_type_id` (nullable FK) + `upper_type_label/lower_type_label` snapshots. Renaming a type does not touch old dossiers.
- **Consequences**: statistics by current type use the id; displays use the label.

## ADR-007 — Separate upper/lower prosthesis columns (not a child table)
- **Context**: prototype has exactly two arches (maxillaire, mandibulaire), each with one type and a tooth count.
- **Decision**: flat columns on `jobs`.
- **Consequences**: simple queries; a child table would only be justified if one arch could have several prostheses (not observed).

## ADR-008 — Archive instead of delete (Q1: archive only)
- **Context**: prototype deletes dossiers permanently and loses their history; instructions require archiving and never losing history.
- **Decision**: `archived_at`; no delete API for jobs, team members or types; team members and types use `is_active`.
- **Consequences**: data grows forever (acceptable: ~1 KB per dossier). A future "purge" would need an explicit decision.

## ADR-009 — Append-only history enforced in the database
- **Decision**: `job_history` written only inside the same transaction as the dossier change; SQLite triggers abort UPDATE and DELETE; human-readable French message stored alongside structured `field_name/old_value/new_value`.
- **Consequences**: replace-restore cannot delete history rows in place, hence ADR-011.

## ADR-010 — Dossier numbering
- **Decision**: keep prototype format `PPA-NNNN` (4 digits minimum, grows naturally). Next number = `max(next_dossier_sequence, highest PPA-<digits> + 1)`, computed and reserved inside the creation transaction; the counter advances only when the generated number is used. Number editable, UNIQUE enforced.
- **Consequences**: fixes prototype gaps (P8) and duplicates (P1). Per-year reset is a separate question (Q10).

## ADR-011 — Replace-restore by building a new database file and swapping
- **Decision**: restore writes a fresh DB file, verifies it (integrity check + counts), then swaps it with the current file, keeping the old file as `labo_ppa.before-restore-<ts>.sqlite`. A JSON safety backup is also written first.
- **Consequences**: recoverable at every step; requires closing and reopening the database (BLoCs reload through streams).

## ADR-012 — Versioned JSON backup with checksum, legacy reader
- **Decision**: envelope `{format, formatVersion, schemaVersion, appVersion, createdAt, counts, sha256, data}`; readers kept for every version and for the prototype's unversioned format.
- **Consequences**: old backups remain restorable forever; tampered/corrupted files are detected.

## ADR-013 — Business settings in SQLite, UI preferences in shared_preferences
- **Decision**: sequence counter, operator, last backup, backup folder, default delivery days in `app_settings` (they travel with backups); window size, column widths, last filters in `shared_preferences`.
- **Consequences**: restoring a backup restores business configuration but not personal UI layout.

## ADR-014 — Single application instance
- **Context**: prototype prevents two tabs from writing (L252).
- **Decision**: exclusive file lock in the app data folder; second instance exits with a message.
- **Consequences**: no extra package needed.

## ADR-015 — Database location
- **Decision**: `getApplicationSupportDirectory()` (per-user `%APPDATA%`, redirected to the package folder under MSIX). Backups and exports default to `Documents\Labo PPA`, which the user can see and copy.
- **Consequences**: uninstalling an MSIX removes its private app data, so the install guide must stress backups; automatic daily copies in Documents mitigate this.

## ADR-016 — Excel/CSV handling
- **Decision**: `excel` package for XLSX read/write; CSV parser ported from the prototype (small, preserves separator detection and Windows-1252 fallback) instead of adding a CSV package.
- **Consequences**: prototype import behaviour reproduced exactly; the hand-written XLSX/zip code of the prototype is not ported.

## ADR-017 — Error handling with sealed Result/Failure
- **Decision**: own sealed `Result<T>` and `Failure` types (Dart 3), no functional-programming package.
- **Consequences**: exhaustive `switch` in BLoCs; one place to translate failures into French messages.

## ADR-018 — Fonts bundled, French locale
- **Decision**: bundle *Instrument Sans* (OFL) as an asset, reused for PDF generation; `intl` with `fr_FR`.
- **Consequences**: identical look offline; accents render in PDFs.

## ADR-019 — No demo seed data
- **Context**: prototype creates demo people and dossiers on first open (L122).
- **Decision**: seed only the six prosthesis types.
- **Consequences**: first launch shows guided empty states ("Ajoutez d'abord vos praticiens et prothésistes…", as in the prototype).

## ADR-020 — `package:material_ui` instead of `package:flutter/material.dart`
- **Context**: Flutter 3.50 (stable, Dec 2026) deprecates `package:flutter/material.dart` (deprecated after v3.47) in favour of the separate `material_ui` package; `flutter create` now generates code with `material_ui`. `material_ui` also provides `GlobalMaterialLocalizations`, which replaces `flutter_localizations` for French.
- **Decision**: import `package:material_ui/material_ui.dart` everywhere; no `flutter_localizations` dependency. `go_router` and `flutter_bloc` only depend on `flutter/widgets`, so no compatibility bridge is needed.
- **Consequences**: if a future package still uses the old Material library, wrap it with `MaterialUiCompatibilityBridge` (itself deprecated, temporary).

## ADR-021 — Toolchain pinned to Flutter 3.50.3 / Dart 3.14
- **Decision**: develop and build with Flutter stable 3.50.3; CI pins the same version. Upgrades happen in dedicated tasks.
- **Consequences**: reproducible builds; the local Windows machine must use the same Flutter version.

## ADR-022 — Generated Drift code is committed
- **Decision**: `*.g.dart` files are committed. CI regenerates them and fails if they differ (`git diff --exit-code`).
- **Consequences**: the project builds without running `build_runner`; schema changes must include the regenerated file.

## ADR-023 — Stable text codes for enums, duplicated in SQL CHECKs
- **Decision**: domain enums (`TeamRole`, `JobStatus`, `HistoryEventType`) implement `CodedEnum` with a fixed snake_case `code`, stored by `CodedEnumConverter`. Unknown codes throw instead of being mapped to a default. The allowed codes are also listed in SQL `CHECK` constraints (Drift requires literal constraint strings); tests insert every enum code to keep both lists in sync.
- **Consequences**: renaming or reordering an enum value never changes stored data; adding a value requires a migration that updates the CHECK.

## ADR-024 — Case-insensitive unique dossier numbers
- **Decision**: `jobs.dossier_number` is `UNIQUE COLLATE NOCASE`, so "PPA-0001" and "ppa-0001" cannot coexist (the prototype's import also matched numbers case-insensitively).
- **Consequences**: legacy data differing only by case is renumbered during import (BAK-07).

## ADR-025 — No `drift_flutter`: open with `NativeDatabase.createInBackground`
- **Context**: ADR-003 planned `drift_flutter`. On Windows it only wraps `NativeDatabase.createInBackground` plus `path_provider`, which the app already uses through `AppPaths`.
- **Decision**: open the file with `NativeDatabase.createInBackground` (background isolate) and a per-connection setup: `journal_mode = WAL`, `foreign_keys = ON`, `busy_timeout = 5000`, keeping SQLite's default `synchronous = FULL` for durability. The connection is verified at startup (`SELECT 1`); on failure a French error screen is shown and the file is left untouched. The database must not live inside the installation folder or the system temp folder.
- **Consequences**: one dependency fewer. Supersedes the `drift_flutter` part of ADR-003.

## ADR-026 — Use cases only where there is a rule; native dialogs behind interfaces
- **Decision**: Cubits call a use case when the operation carries a business rule (validation, operator sync, active-member check). Plain setting writes with no rule (delivery delay, retention, backup folder) call the repository interface directly, which still lives in the domain layer. File dialogs (`file_picker`) and "open folder" (Windows Explorer) are wrapped in `FileDialogs` and `FolderOpener` interfaces in `core/files`, registered in GetIt and faked in tests.
- **Consequences**: no pass-through classes; Cubits stay testable without platform channels. Everything stays local: Explorer is started as a local process, and dialogs only return local paths.

## ADR-027 — Dashboard computed from the active dossier stream
- **Context**: DASH-01 planned aggregated SQL. The dashboard must use exactly the overdue rule of the list (JOB-01) and update live.
- **Decision**: `DashboardCubit` follows the non-archived dossier stream and the active prosthetists, and `DashboardCalculator` (pure Dart, unit-tested) computes counts, upcoming deliveries, recent dossiers and workload. Tables use Flutter's `DataTable` directly instead of a custom `AppDataTable`.
- **Consequences**: one source of truth for "overdue"; a few milliseconds per change for thousands of dossiers. TEST-03 measures it; if it becomes slow, counts move to SQL without changing the Cubit's API.

## ADR-028 — Restore (replace) in one transaction instead of a file swap
- **Context**: BAK-05 planned to build a new database file, swap it with the open one and reopen it. Reopening means closing the Drift isolate, rebuilding every repository and Cubit, and handling Windows file locks.
- **Decision**: before anything changes, write a JSON safety copy (`labo-ppa-avant-restauration-<date>.json` in the backup folder) and a file copy of the database with `VACUUM INTO labo_ppa.before-restore-<ts>.sqlite` (next to the database). Then, in **one** SQLite transaction: drop the append-only history triggers, delete all rows, insert the backup's rows, keep this computer's backup-folder setting, set the dossier counter, recreate the triggers and run `PRAGMA foreign_key_check`. Any error rolls everything back (SQLite DDL is transactional). Merge also runs in one transaction after a JSON safety copy.
- **Consequences**: no reopen, no DI rebuild, streams refresh by themselves. The database is never in a half-restored state, and two independent copies of the previous data exist. A failure test checks that rows and triggers are unchanged after a failed restore.

## ADR-029 — MSIX package without network capability; data-folder consequence
- **Decision**: the package is built with the `msix` plugin (`msix_config` in `pubspec.yaml`). Capabilities: only `runFullTrust` (added by the plugin for every desktop app); no `internetClient`. No certificate is stored in the repository: CI signs an internal test package with the plugin's test certificate; production signing is PKG-03.
- **Consequence to know**: for a packaged desktop app, Windows redirects writes to `%APPDATA%` into a private per-package folder (`%LOCALAPPDATA%\Packages\<package>\LocalCache\Roaming\…`), and that folder is **deleted on uninstall** (updates keep it). The `msix` plugin cannot generate `desktop6:FileSystemWriteVirtualization=disabled`, which would avoid this. Mitigation: backups and daily copies go to `Documents\Labo PPA\Sauvegardes`, which is not redirected; `docs/INSTALLATION.md` tells users to back up before uninstalling. Settings shows the real database path as seen by the app.
- **Open option**: if keeping data across uninstall matters, PKG-03 can switch to a hand-written manifest with `unvirtualizedResources`, or to a classic installer.

## ADR-030 — Statistics computed in Dart; inactive members listed only with dossiers
- **Decision**: `StatisticsCubit` follows all dossiers (archived included), all members and all types; `StatisticsCalculator` filters by the query (reception-date range, bounds inclusive; archived optional) and computes every prototype panel plus overdue per person. Active members are always listed; inactive ones only when they have dossiers in the selection, marked "(inactif)". Type labels are merged without accents or case, and historical labels used by dossiers are kept.
- **Consequences**: same rules as the list and dashboard; the "Bientôt disponible" placeholder page is removed because every section now has its page.

## ADR-031 — Excel import: one transaction, safety backup, replace mode archives
- **Decision**: the prototype's import (`findTable`, `plan`, `applyPlan`) is ported as pure domain code (`HeaderDetector`, `ImportValueParser`, `ImportPlanner`) and a data-layer `ImportStore` that writes people, types, dossiers and history in **one** transaction. Before it, a full backup is written to the backup folder; "Annuler l'import" restores it. Differences from the prototype, all required by the project rules: "Remplacer toute la liste actuelle" **archives** the current dossiers absent from the file (an archived dossier present in the file is restored) instead of deleting them; a file naming an **inactive** member does not assign them to new work (a note says so); new dossiers get the delivery delay set in Paramètres. Rows without prosthesis type are accepted, as in the prototype, and counted in the preview.
- **Consequences**: an invalid import never leaves partial data; history stays append-only; undo works even after the app restarts, as long as the safety file exists.

## ADR-032 — Export and print: `excel`, `pdf`, `printing`; `equatable` 2.x
- **Decision**: Excel export and the import template use the `excel` package with the prototype's layout (title row 1, summary row 2, column titles row 4), so an export re-imports with no change (tested). PDF uses `pdf` with the app's own font embedded (accents, no download); printing goes through `printing` (Windows print dialog, including "Microsoft Print to PDF") behind a `DocumentPrinter` interface. `excel` requires `equatable` 2.x, so the project uses `equatable ^2.0.7` instead of 3.x; the API we use is the same.
- **Consequences**: no network use; the print step needs a manual check on Windows (EXP-03).


## ADR-033 — Remembered list filters in `shared_preferences`
- **Decision**: the Dossiers list remembers its status, practitioner, prosthetist, rework, overdue and archive filters (not the free-text searches) through a domain `JobFilterMemory` interface. The Windows implementation uses `SharedPreferencesWithCache` with an allow-list of `jobs.filter.*` keys (a local JSON file in the app-data folder). They are UI preferences, so they stay out of the SQLite database and its backups. If the preferences file cannot be opened, the app logs a warning and keeps filters in memory for the session. A link with filters in its address (dashboard drill-down, team member count) always wins over the remembered filter.
- **Consequences**: no network use; losing the preferences file only resets the filters. Column widths are not stored because the table's columns are fixed.

## ADR-034 — No manual "Sauvegarder" button
- **Decision** (requested 2026-12-19): the sidebar no longer has a manual backup button. Data is saved in SQLite on every change, and the automatic copy (`labo-ppa-copie-<date>.json`, written at startup and 5 s after each change, kept 30 days) is the backup file. The sidebar shows the time of the last automatic copy and a warning with "Réessayer" if it fails. Import and restore still write their own safety backups.
- **Consequences**: before reinstalling or moving PCs, users copy today's automatic copy file (INSTALLATION.md §5, RELEASE.md §9). The `CreateManualBackup` use case and the "Dernière sauvegarde" row are removed.

## ADR-035 — Dev and prod copies (`APP_ENV`)
- **Decision** (requested 2026-12-19): one code base, two builds chosen at compile time with `--dart-define=APP_ENV=dev|prod`. Without it, release builds are prod and debug runs are dev. Prod keeps the confirmed folder `%APPDATA%\Labo PPA\Labo PPA` and `Documents\Labo PPA\Sauvegardes`; dev uses the sibling `Labo PPA Dev`, `Sauvegardes DEV`, `dev.`-prefixed preferences, and shows an amber badge. The environment travels in `AppPaths`, so the database, logs, lock file and automatic copies follow it with no other change. CI builds prod (portable + MSIX) and dev (portable).
- **Consequences**: testing never touches real data, and both copies can run side by side. A client problem is reproduced by restoring their automatic copy into the dev copy. The native window title is the same for both (Dart defines do not reach the C++ runner).
