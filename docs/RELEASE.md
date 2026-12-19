# Releasing Labo PPA

Step-by-step checklist to publish a new version of *Labo PPA – Suivi des
travaux* and put it on the laboratory PCs without losing data.

## 0. Things that must never change

Changing any of these makes Windows treat the app as a different one, or
moves the data folder:

| What | Where | Value |
|---|---|---|
| Data folder name | `windows/runner/Runner.rc` (`CompanyName`, `ProductName`) | `Labo PPA` / `Labo PPA` → `%APPDATA%\Labo PPA\Labo PPA` |
| MSIX identity | `pubspec.yaml` → `msix_config.identity_name` | `LaboPPA.SuiviDesTravaux` |
| MSIX signing certificate | build command | keep the same certificate from one release to the next (see §7) |

## Dev and prod copies

The app is built in two flavours, chosen with `--dart-define=APP_ENV=…`:

| | **prod** (for the client) | **dev** (for testing) |
|---|---|---|
| Build | `flutter build windows --release --dart-define=APP_ENV=prod` | `flutter build windows --release --dart-define=APP_ENV=dev` |
| Data folder | `%APPDATA%\Labo PPA\Labo PPA` | `%APPDATA%\Labo PPA\Labo PPA Dev` |
| Backups | `Documents\Labo PPA\Sauvegardes` | `Documents\Labo PPA\Sauvegardes DEV` |
| In the app | normal | amber **Version DEV – données de test** badge; *Paramètres → Application → Environnement* |
| CI artifacts | `labo-ppa-prod-portable`, `labo-ppa-prod-msix` | `labo-ppa-dev-portable` |

Without `APP_ENV`, a release build is **prod** and `flutter run` is **dev**,
so a developer never touches real data by accident. Both copies can be open
at the same time on one PC. In VS Code, pick *Labo PPA (dev)* or *Labo PPA
(prod data)* in *Run and Debug*. The Windows title bar is the same for both;
the badge is the difference.

**Send only prod builds to the client.**

To reproduce a client problem on your PC: ask for their latest automatic
copy (`labo-ppa-copie-….json`), open the **dev** copy, *Paramètres →
Restaurer une sauvegarde…* → **Remplacer toutes mes données**. Your dev
copy then has exactly the client's data, and your own prod data is untouched.

## 1. Choose the version number

Semantic versioning `MAJOR.MINOR.PATCH`:
- **PATCH** (1.0.0 → 1.0.1): bug fixes only.
- **MINOR** (1.0.1 → 1.1.0): new features, old data still works.
- **MAJOR** (1.x → 2.0.0): big changes in the way the lab works.

The number must always be **higher** than the installed one, or an MSIX
update is refused.

## 2. Update the version in three places

1. `pubspec.yaml` → `version: 1.0.1+2` (increase the `+N` build number too).
2. `pubspec.yaml` → `msix_config.msix_version: 1.0.1.0` (same number + `.0`).
3. `lib/core/constants/app_constants.dart` → `appVersion = '1.0.1'`.

A test (`test/features/settings/settings_feature_test.dart`) fails if the
three disagree.

## 3. If the database structure changed

Only when tables or columns changed. Follow `docs/DATABASE_MIGRATIONS.md`:
increase `schemaVersion`, run `dart run drift_dev make-migrations`, write the
migration step, run the generated migration tests. Never edit a step that
was already released. On first start the app writes a copy
`labo_ppa.before-v<N>.sqlite` next to the database before upgrading.

## 4. Update the changelog

In `CHANGELOG.md`, add a section `## [1.0.1] – YYYY-MM-DD` with *Added*,
*Changed*, *Fixed* entries in plain words.

## 5. Check locally

```
flutter pub get
dart run build_runner build
dart format lib test
flutter analyze
flutter test
```

All must pass with no issues.

## 6. Build with CI

1. Commit, push, merge the pull request into `main`.
2. On GitHub: *Actions → CI →* the run for the merge commit. Wait for green.
3. Download the artifacts (kept 14 days):
   - **labo-ppa-prod-portable**: the app folder for the client, run `labo_ppa.exe` directly (no certificate);
   - **labo-ppa-prod-msix**: `labo_ppa.msix` (installer, needs a trusted certificate);
   - **labo-ppa-dev-portable**: test copy for your own PC, never for the client.
4. Tag the release and keep the files:
   ```
   git tag v1.0.1
   git push origin v1.0.1
   ```
   then on GitHub *Releases → Draft a new release*, choose the tag, paste the
   changelog section and attach the two **prod** files. This keeps them after the 14 days.

## 7. Signing (MSIX only)

- **Today**: CI signs with the msix plugin's **test certificate**. Each PC
  must trust it once (`docs/INSTALLATION.md` §3). Free, works offline.
- **Production certificate** (optional, PKG-03): removes the one-time
  trust step. Sign locally, never commit the certificate or its password:
  ```
  flutter build windows --release --dart-define=APP_ENV=prod
  dart run msix:create --build-windows false --certificate-path C:\path\cert.pfx --certificate-password ********
  ```
  Switching certificate changes the app's identity: the **first** release
  with the new certificate cannot update the old one in place (see §9,
  "certificate change").
- The **portable** build needs no certificate; Windows SmartScreen may warn
  the first time (*Informations complémentaires → Exécuter quand même*).

## 8. Test before deploying

On one Windows PC (ideally a copy of a real lab PC):

- [ ] Install the new version over the previous one (§9).
- [ ] The existing dossiers, team and history are still there.
- [ ] *Paramètres → Application* shows the new version.
- [ ] Create a dossier, close, reopen: it is still there.
- [ ] After a change, today's `labo-ppa-copie-YYYY-MM-DD.json` appears in `Documents\Labo PPA\Sauvegardes`.
- [ ] Export Excel, PDF and print once.
- [ ] Wi-Fi off: everything above still works.

## 9. Deploy on each lab PC

**Always first**: open the current version and wait a few seconds until
*Copie automatique* (bottom left) shows the current time. Copy today's
`labo-ppa-copie-YYYY-MM-DD.json` from `Documents\Labo PPA\Sauvegardes` to a
USB key.

### MSIX, normal update
1. Close Labo PPA.
2. Double-click the new `labo_ppa.msix` → **Mettre à jour**.
   Do **not** uninstall first: uninstalling an MSIX deletes its data.
3. Start the app and check the dossiers are there.

### MSIX, certificate change (one time only)
1. Open the old version, check today's automatic copy exists (see above).
2. Uninstall the old version.
3. Trust the new certificate if needed, install the new `labo_ppa.msix`.
4. *Paramètres → Restaurer une sauvegarde…* → choose the file →
   **Remplacer toutes mes données**.

### Portable build
1. Close Labo PPA.
2. Replace the app folder with the new one (keep a copy of the old folder).
3. Start `labo_ppa.exe`. The data is in `%APPDATA%\Labo PPA\Labo PPA` and
   is not touched by replacing the folder.

Do not switch a PC between MSIX and portable without a backup/restore: the
MSIX keeps its data in a private folder, the portable build in `%APPDATA%`.

## 10. If something goes wrong (rollback)

1. Close the app.
2. Reinstall the previous version (portable: put back the old folder; MSIX:
   uninstall then install the previous `.msix`).
3. If the new version changed the database structure, the old version will
   refuse the upgraded file. Restore from the automatic copy saved in §9
   (*Paramètres → Restaurer une sauvegarde… → Remplacer toutes mes
   données*), or put back `labo_ppa.before-v<N>.sqlite` renamed to
   `labo_ppa.sqlite` (portable build only, app closed).
4. Note what went wrong and fix it in a new PATCH version.
