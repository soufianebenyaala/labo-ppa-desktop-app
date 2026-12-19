# Changelog

All notable changes to Labo PPA – Suivi des travaux. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[semantic versioning](https://semver.org/). The version lives in
`pubspec.yaml` (`version`), the MSIX package (`msix_config.msix_version`,
same number plus `.0`) and *Paramètres → Application*; a test keeps them equal.

## [1.0.0] – unreleased

First Windows desktop release, replacing the HTML prototype. Entirely local
and offline: SQLite database (Drift), no network access, no account.

### Added
- Dossiers: create, edit, details, status changes (Reçu / En cours /
  Terminé), reassignment, rework with optional reason, archive and restore
  (never deleted), automatic `PPA-NNNN` numbers, overdue detection.
- Search and filters (number, patient, status, practitioner, prosthetist,
  rework, overdue, archives), remembered between sessions.
- Team (practitioners, prosthetists) and prosthesis types with
  activation/deactivation; the six initial types are created on first start.
- Append-only history for every change, global history page with filters.
- Dashboard and statistics (by status, practitioner, prosthetist, type,
  rework, overdue, date range on the reception date).
- Operator selector: the current operator is written to history.
- Versioned JSON backups written automatically (at startup and after each
  change, one file per day, with retention), restore with
  preview (merge or replace, transactional); import of the prototype's JSON.
- Excel/CSV import with preview, validation, three modes, safety backup and
  undo; downloadable template.
- Excel export, A4 PDF report and printing.
- Keyboard shortcuts: Ctrl+N, Ctrl+F, Ctrl+S, Esc.
- Single instance, database in `%APPDATA%\Labo PPA\Labo PPA`, schema
  migrations, French error screen if the database cannot be opened.
- MSIX packaging built by CI; French installation guide and user guide.
