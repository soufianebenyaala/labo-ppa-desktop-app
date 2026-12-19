# Labo PPA – Suivi des travaux

Windows desktop application (Flutter) for managing a dental prosthesis laboratory: dossiers, assignment to prosthetists, status, rework, history, statistics, import/export and local backups. Fully local and offline.

Status: **Phase 0 (project setup)**. The app opens with the sidebar and placeholder pages; no business features yet.

## Development

Requirements: Flutter 3.50.3 (stable), Windows 10/11 with Visual Studio "Desktop development with C++".

```shell
flutter pub get
flutter run -d windows
dart format lib test
flutter analyze
flutter test
flutter build windows --release
```

## Documentation

- [Prototype analysis](docs/PROTOTYPE_ANALYSIS.md) — what the original HTML prototype does
- [Architecture](docs/ARCHITECTURE.md) — Flutter/Drift design, schema, layers
- [Architecture decisions](docs/ARCHITECTURE_DECISIONS.md)
- [Roadmap and MVP](docs/DEVELOPMENT_ROADMAP.md)
- [Development tasks](docs/DEVELOPMENT_TASKS.md)
- [Progress](docs/DEVELOPMENT_PROGRESS.md)
- [Original prototype](docs/prototype/labo-ppa-prototype.html)
