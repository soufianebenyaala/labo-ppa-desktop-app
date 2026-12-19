# Database migrations

The SQLite schema is versioned (`AppDatabase.currentSchemaVersion`, stored in `PRAGMA user_version`). Released databases must always be upgradable without data loss.

## Safety net at startup

1. `prepareDatabaseFile()` reads the file's version before Drift opens it.
   - Newer than the app → refused with a French message, file untouched.
   - Older → a consistent copy `labo_ppa.before-v<N>.sqlite` is written next to it (`VACUUM INTO`).
2. Drift runs the migration in a transaction.
3. After an upgrade, `PRAGMA integrity_check` must return `ok`, otherwise startup fails and the copy from step 1 is still available.

## Procedure for a schema change

1. Change the tables in `lib/core/database/tables/` (or `triggers.drift`).
2. Increment `AppDatabase.currentSchemaVersion`.
3. Run `dart run drift_dev make-migrations`. It exports `drift_schemas/app_database/drift_schema_vN.json`, generates step helpers and migration tests under `test/drift/`.
4. Replace the `onUpgrade` body in `app_database.dart` with `stepByStep(...)` from the generated `app_database.steps.dart`, writing one step per version (`from1To2`, …). Never edit a released step.
5. If a `CHECK` lists enum codes (ADR-023), update it in the same step.
6. Run `dart run build_runner build`, `flutter test` (the generated tests check every `vN → vN+1` path and data preservation).
7. Add a backup reader if the JSON backup format changes (ADR-012).

Snapshots in `drift_schemas/` are committed and never edited by hand.
