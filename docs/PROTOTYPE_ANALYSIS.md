# Labo PPA — Prototype Analysis

Source analysed: `docs/prototype/labo-ppa-prototype.html` (copy of the uploaded `labo-ppa (4).html`, 670 lines, single file: HTML + CSS + vanilla JavaScript, no external JS libraries).

Every statement below was verified in the source. Line references (`L123`) point to that file. Where something is **not** in the source, it is stated explicitly.

---

## 1. Overview

The prototype is a single-page browser application titled **"Labo PPA – Suivi des travaux"** (header text: *"Laboratoire PPA – suivi des travaux"*, L84). It tracks dental prosthesis work ("dossiers") for a partial removable prosthesis (PPA) laboratory: who prescribed it (praticien), who builds it (prothésiste), what is built (upper/lower prosthesis type and tooth count), its status, dates, rework, and a per-dossier history log.

Everything runs in the browser, offline, except the Google Fonts stylesheet (L8, *Instrument Sans*), which degrades to system fonts when offline.

## 2. Screens and UI structure

| Area | Source | Content |
|---|---|---|
| Header bar | L83–97 | Title; **"Connecté en tant que"** operator selector; buttons *Enregistrer sur l'ordinateur*, *Sauvegarder*, *Restaurer*, *Importer Excel*, *Exporter ou imprimer*; last-backup text; folder-save status |
| Alert banner `#warn` | L98, L175 | Red banner when a save to browser storage fails |
| Folder banner `#dirWarn` | L99, L203–209 | Red/amber banner: other tab open, unreadable data, folder not writable/paused, folder not chosen |
| Tabs | L100–104 | **Dossiers**, **Équipe et types**, **Statistiques** |
| Dossiers tab | L303–318 | Search + filters bar, *Nouveau dossier* button, table of dossiers, empty states |
| Équipe et types tab | L320–326 | Three panels: Prothésistes, Praticiens, Types de prothèse (list + add + "Retirer") |
| Statistiques tab | L327–354 | KPI cards + 11 panels (bar charts, matrix, reasons list, storage gauge) |
| Dossier dialog | L356–390 | Create/edit form, history list, delete with confirmation |
| Restore dialogs | L443–463 | Choose file, then *Ajouter* (merge) or *Remplacer* (replace) |
| Export dialog | L524–530 | Choose practitioner (or all), then *Imprimer ou PDF* or *Fichier Excel* |
| Import dialogs | L633–656 | Instructions + template download, then preview with mode selector, then undo-able result |
| Print view `#print` | L73–79, L520–523 | Hidden div shown only when printing (A4 landscape) |

There is **no separate dashboard**: the KPI cards at the top of *Statistiques* play that role.

## 3. Visual design (CSS, L10–79)

- Palette (light): background `#eef1f3`, cards `#fff`, ink `#16222b`, muted `#5d6b75`, lines `#d5dce1`, **accent dark teal `#0f5c6e`** (tint `#dcedf1`), red `#c2412d`, green `#2f7d4f`, amber `#a96a07`, each with a light tint.
- Dark theme: automatic via `prefers-color-scheme`, plus `data-theme` override (L12–13). There is **no UI toggle** for it.
- Font: *Instrument Sans* 400–700, 15 px base.
- Components: teal header, underlined tab nav, white cards with 1 px borders and 8 px radius, pill "tags" for status, compact horizontal bar charts (`.hb`), KPI cards, modal `<dialog>` (max 620 px), two-column form grid.
- Status tag colours (L288): Reçu → amber, En cours → teal (default), Terminé → green. "À refaire" → red tag. Overdue dates → red bold with "(en retard)".
- Max content width 1100 px; responsive to small screens (mobile-oriented elements such as safe-area insets).

## 4. Data model

The entire state is one JSON object `S` (L119), persisted as a whole.

### 4.1 Root object

| Field | Type | Meaning | Source |
|---|---|---|---|
| `team` | array of members | Practitioners and prosthetists | L123–124 |
| `jobs` | array of dossiers | All dossiers | L125–130 |
| `types` | array of strings | Prosthesis type labels | L112, L131 |
| `user` | string | Current operator: `"chef"` or a team member id | L131, L150 |
| `n` | integer | Next dossier sequence number | L131, L162–163 |
| `bk` | string, optional | Last manual backup timestamp `YYYY-MM-DD HH:MM` | L413 |
| `clean` | `1` | Legacy migration marker | L133 |

There is **no schema version field**.

### 4.2 Team member

`{ id, n, r }` — `id` string (`t1`, `x<timestamp>`), `n` full name, `r` role: `"proth"` (prothésiste) or `"prat"` (praticien). Legacy role `"resp"` is removed on load (L149). There is **no active/inactive flag**, no contact data, no creation date.

The pseudo-user **"Chef de laboratoire"** (id `"chef"`) always exists and is not a team member (L276, L296).

### 4.3 Dossier (job)

| Field | Type | Form label | Notes |
|---|---|---|---|
| `id` | string | – | `j<timestamp>`; import/merge use `j<ts>-<i>` / `j<ts>-m<i>` |
| `num` | string | N° de dossier | Default `PPA-` + 4-digit sequence (L358). Editable free text |
| `patient` | string | Patient (initiales ou n° de fiche) | Initials or file number, not a full identity |
| `prat` | string | Praticien | Team member id, may be `""` |
| `proth` | string | Prothésiste affecté | Team member id, may be `""` |
| `typeSup` | string | Prothèse supérieure (maxillaire) – Type | Type **label** (not an id); `""` = none |
| `dentsSup` | number | Nombre de dents | 0–16; forced to 0 if no upper type |
| `typeInf` | string | Prothèse inférieure (mandibulaire) – Type | Label; `""` = none |
| `dentsInf` | number | Nombre de dents | 0–16; forced to 0 if no lower type |
| `status` | string | Statut | `Reçu` / `En cours` / `Terminé` |
| `recu` | `YYYY-MM-DD` | Date de réception | Default today |
| `prevu` | `YYYY-MM-DD` | Livraison prévue | Default reception + 7 days |
| `refait` | boolean | Travail à refaire | Rework flag |
| `motif` | string | Motif de la reprise | Rework reason, optional |
| `log` | array | Historique | `{ t: "YYYY-MM-DD HH:MM", who: name, txt: French text }` |
| `ancienNum` | string, optional | – | Previous number, set when a merged dossier is renumbered (L427) |

Prosthesis types are stored on the job **as labels**, so removing or renaming a type never changes old dossiers. The edit form keeps showing a removed label as an option for that dossier (L291).

### 4.4 Constants

- `STATUS = ["Reçu","En cours","Terminé"]` (L111).
- Initial `TYPES` (L112): PPA résine, PPA métallique (châssis), Réparation, Rebasage, Ajout de dent, Valplast / flexible.
- Legacy statuses mapped on load: `Essayage` → `En cours`, `Livré` → `Terminé`; anything unknown → `Reçu` (L154–157).

### 4.5 Seed data

On first opening with no stored data (L186), `seed()` (L122–131) creates **3 prosthetists, 3 practitioners and 7 demo dossiers** (PPA-0001 … PPA-0007) with dates relative to today, two of them flagged for rework.

## 5. Persistence mechanism (L165–275)

Three layers, all local:

1. **IndexedDB** database `labo-ppa-v1`, object store `kv`, key `"data"` = the whole state as a JSON string (L170–172, L192). Key `"dir"` stores the chosen folder handle.
2. **localStorage** key `labo-ppa-v1`, used only if IndexedDB is unavailable (L185, L192). Data left there by an older version is offered for merge (L432–434).
3. **Local folder** via the File System Access API (Chrome/Edge only, L212): on every save the state is written to `labo-ppa-donnees.json` **and** to a daily copy `labo-ppa-copie-YYYY-MM-DD.json` (L199). Permission may be paused after a browser restart; a banner asks to re-enable it (L207).

Save behaviour:
- Every change calls `save()`, which serialises the whole state and writes it through a promise chain (L188–196).
- **Single-writer lock**: `navigator.locks` lets only one tab write; others become read-only with a red banner (L252–254, L205).
- **Corrupt data protection**: unreadable IndexedDB data is kept under `data-illisible-<timestamp>`, saving is suspended, and the user is offered recovery from the folder or a backup file (L181–184, L206, L238–244).
- **Never overwrite silently**: choosing a folder that already contains data asks whether to load it or replace it, and keeps the old file as `labo-ppa-avant-remplacement-<date>-<hhmm>.json` (L224–234).
- **Safety copy** before any restore or merge: `labo-ppa-avant-<restauration|ajout>-<date>-<hhmm>.json` in the folder, otherwise downloaded (L246–250).
- Requests persistent browser storage (L273). Shows storage usage and an estimate of remaining dossier capacity (L256–266).

## 6. Features and workflows

### 6.1 Operator ("Connecté en tant que")

A selector lists *Chef de laboratoire* plus **every team member, including practitioners** (L296). The selection is stored in `S.user` and its name is written into every history entry (`logit`, L278). There is no authentication. If the selected member is removed, it falls back to *Chef de laboratoire* (L400).

### 6.2 Dossier creation (L356–389)

1. *Nouveau dossier* opens the form pre-filled with: next number `PPA-NNNN`, first practitioner, first prosthetist, first type as upper type, 0 teeth, status *Reçu*, reception today, delivery today + 7, no rework.
2. On save: validation (see §8), teeth forced to 0 when the side has no type, new id, history entry **"Dossier créé et affecté à <prosthetist>"**, `S.n` incremented.

### 6.3 Dossier editing, assignment, status, rework

All done in the same dialog (opened by clicking a row or pressing Enter on it). Fields are freely editable. On save, `diff()` (L280–287) logs one history entry per change of:

- Status: `Statut : A → B`
- Prosthetist: `Prothésiste : A → B` (reassignment)
- Practitioner: `Praticien : A → B`
- Rework flag: `Marqué à refaire : <motif or "sans motif">` / `Reprise annulée`
- Prosthesis description (types or teeth): `Prothèse : <old> → <new>`
- Delivery date: `Date prévue : dd/mm/yyyy → dd/mm/yyyy`

If nothing tracked changed, it logs `Dossier modifié`. **Not individually logged**: dossier number, patient, reception date, rework reason changed while the flag stays on.

Status transitions are **unrestricted**: any status can be set from any status, including backwards. Rework is a **flag independent of status**: a dossier can be *Terminé* and *À refaire* at the same time.

### 6.4 Dossier deletion (L379–380)

*Supprimer* → button changes to *Confirmer la suppression* → second click **permanently removes** the dossier and its history. There is no archive.

### 6.5 Dossier list, search and filters (L303–318)

- Search: case-insensitive substring on `num + patient` concatenated.
- Filters: status, practitioner, prosthetist, rework (*Tous les travaux* / *À refaire seulement* / *Hors refaits*).
- Sorted by reception date, newest first.
- Columns: N°, Patient, Prothèse (dents), Praticien, Prothésiste, Statut (+ *À refaire* tag), Réception, Livraison prévue (red "(en retard)" when overdue).
- Filter state is in memory only (lost on reload). There is **no overdue filter** and **no archived view**.

### 6.6 Team management (L320–323, L397–404)

- Add a prosthetist or practitioner by full name (non-empty after trim; duplicates are allowed).
- *Retirer*: if dossiers reference the member, a second click is required (*Des dossiers y sont liés. Confirmer ?*). The member is **hard-deleted**; their dossiers then display **"(supprimé)"** (L276), and they disappear from filters and statistics.
- No editing of names, no activate/deactivate, no "view associated dossiers".

### 6.7 Prosthesis types (L326, L401–402)

- Add a label (trimmed, non-empty, exact-duplicate refused).
- *Retirer* deletes immediately, **without confirmation and without usage check** (safe for old dossiers because they store labels).
- No rename, no reorder.

### 6.8 Statistics (L327–354)

All computed over **all dossiers** (no date range):

- KPIs: total dossiers; *Cas en cours* (status En cours); *Travaux terminés (livrés)* (status Terminé); rework % and count; overdue count.
- Panels: storage usage; dossiers per prosthetist; in-progress per prosthetist; completed per prosthetist; rework per prosthetist; prostheses per type (upper + lower counted separately); prosthetist × type matrix; dossiers per practitioner; rework per practitioner; distribution by status; list of rework reasons (number, reason, prosthetist, practitioner).
- Only **current** team members appear: dossiers of removed members are silently excluded from per-person panels.

### 6.9 Calculations

- **Overdue** (L307, L329, L504): `status !== "Terminé" && prevu < today` (string comparison of ISO dates; today = local date, L115). Rework does not affect it.
- **Rework rate**: `round(rework / total × 100)`.
- **Next number** (L162–163): `max(S.n, highest numeric suffix of PPA-<digits> + 1)`. The counter increments on every creation even when the user typed a different number.
- **Default delivery**: reception + 7 days (L141, L358, L623).

## 7. Import / export

### 7.1 Excel export (L470–518)

- Hand-written XLSX generator (zip + XML, no library), styled: title row, summary subtitle, frozen header, autofilter, colours per status, date format `dd/mm/yyyy`, A4 landscape, page footer.
- Scope: **all dossiers**, or only one practitioner's dossiers (chosen in the export dialog). Current list filters are **not** applied.
- Sheet *Dossiers*: N°, Patient, Praticien (omitted for a single-practitioner export), Prothésiste, Prothèse supérieure, Dents sup., Prothèse inférieure, Dents inf., Statut, Reçu le, Livraison prévue (red if overdue), À refaire (Oui/Non), Motif de la reprise.
- Sheet *Historique* (only for the all-practitioner export): N°, Patient, Quand, Par, Modification.
- Subtitle: "Situation au dd/mm/yyyy : N dossiers – x reçu(s), y en cours, z terminé(s) – a en retard, b à refaire".
- File name: `dossiers <labo PPA | practitioner name> <date>.xlsx`.

### 7.2 Print / PDF (L520–523)

Browser print of a hidden table (A4 landscape): N°, Patient, Praticien (all-practitioner only), upper/lower prosthesis with teeth, status, dates with overdue mark, remark (rework + reason). PDF is produced by the browser's "Save as PDF". Same practitioner scope as Excel.

### 7.3 Excel / CSV import (L531–666)

- Accepted: `.xlsx`/`.xlsm` (custom unzip + XML parsing, shared strings, inline strings, booleans, date-formatted numbers, 1904 date system), `.csv` (UTF-8, falling back to Windows-1252; separator auto-detected among `;`, tab, `,`; quoted fields). `.xls` / password-protected files are rejected with an explanatory message (L660).
- **Header detection**: among the first 20 rows of every sheet, the row that contains a *Patient* column and the most recognised headers (L588–592). Headers are normalised (accents removed, lowercase, punctuation → space) and matched against an alias table (`COLS`, L533–539). Unrecognised columns are listed and ignored.
- **Modes**: *Ajouter les nouveaux et mettre à jour ceux de même n°* (default), *Ajouter seulement les nouveaux*, *Remplacer toute la liste actuelle* (deletes all current dossiers).
- **Row rules** (`plan`, L593–625):
  - Empty rows skipped.
  - Duplicate number inside the file → row rejected.
  - Missing patient → rejected, unless the row updates an existing dossier.
  - Patient = Patient + Prénom columns joined.
  - Practitioner/prosthetist matched by normalised name ignoring a "Dr/Docteur/Pr" prefix; **unknown names create new team members**.
  - Types matched case/accent-insensitively; **unknown types are created**; "aucun/aucune/non/néant" → no type.
  - Teeth: integer 0–16, otherwise ignored with a warning.
  - Status mapping: reçu/reçue/nouveau → Reçu; en cours/essayage → En cours; terminé(e)/livré(e)/fini → Terminé; unknown → warning (new: Reçu; existing: unchanged).
  - Dates: Excel serial, `YYYY-MM-DD`, `DD/MM/YYYY`, `DD-MM-YY` (2-digit year → 20YY), validated; invalid → warning and default (today / reception + 7).
  - Rework: oui/o/x/1/vrai/true/yes/"à refaire" → true, other non-empty → false.
  - Existing dossiers matched by normalised number; only changed rows count as updates.
  - Missing number on a new row → auto-generated `PPA-NNNN`.
- **Preview** before applying: counts (to add, to update, unchanged, skipped, rejected, without type), expandable lists of rejected lines, warnings, team members and types that will be created, ignored columns. Nothing changes until *Importer*.
- **After import**: history entries "Dossier importé depuis Excel" or "Import Excel – <change>"; the result dialog offers **Annuler l'import** (restores an in-memory snapshot) until it is closed.
- **Template**: *Télécharger un modèle* produces an empty styled XLSX with the export columns.

## 8. Validation rules in the source

| Rule | Where |
|---|---|
| Dossier number required (HTML `required`) | L360 |
| Patient required (HTML `required`) | L361 |
| At least one prosthesis type (upper or lower) | L383 |
| Teeth 0–16 (HTML `min`/`max` only; import enforces integer 0–16) | L366, L369, L614 |
| Teeth forced to 0 on a side without type | L384 |
| Team member name non-empty | L404 |
| Type label non-empty and not an exact duplicate | L402 |
| Backup file must be JSON with `team` and `jobs` arrays | L173, L467 |
| Legacy data completed/normalised instead of rejected | L135–164 |

**Not validated anywhere**: uniqueness of dossier numbers on manual create/edit; practitioner/prosthetist required; delivery date after reception date; rework reason when flagged; duplicate team names.

## 9. Backup and restore (L413–469)

- **Sauvegarder**: downloads the whole state as `sauvegarde-labo-ppa-<date>.json` and records the time in `S.bk` (shown in the header).
- **Restaurer**: pick a `.json` (manual backup, `labo-ppa-donnees.json` or a daily copy). Invalid files are refused. Two options:
  - **Ajouter à mes données (merge)** (`mergePlan`/`applyMerge`, L418–429): team merged by role + normalised name; types merged by normalised label; dossiers already present (same normalised number **and** patient, also via `ancienNum`) skipped; incoming dossiers whose number is empty or already used are **renumbered** and keep `ancienNum`; history entry "Ajouté depuis une ancienne sauvegarde (ancien n° …)".
  - **Remplacer toutes mes données**: double confirmation, then the file's data replaces everything.
  - In both cases a safety copy of current data is written first (§5).
- Backups are migrated through `mig()` (legacy statuses, single `type` field → `typeSup`, etc.).

## 10. Features that must be preserved

1. Dossier fields: number, patient reference, practitioner, prosthetist, **separate upper (maxillaire) and lower (mandibulaire) prosthesis with type and tooth count**, status, reception date, expected delivery date, rework flag and reason.
2. Auto-numbering `PPA-NNNN`, editable, with counter recomputed from existing numbers.
3. Three statuses Reçu / En cours / Terminé, with free transitions, and tolerant mapping of legacy values (Essayage, Livré).
4. Rework as an independent flag with reason, visible as a red tag, filterable, and counted in statistics.
5. Default delivery = reception + 7 days.
6. Overdue rule: not Terminé and expected delivery before today.
7. Per-dossier history with timestamp, operator name and readable French change descriptions; one entry per changed field.
8. Operator selection (*Chef de laboratoire* or a team member) recorded in history.
9. Historical prosthesis labels kept on dossiers after a type is removed.
10. List search (number/patient), filters (status, practitioner, prosthetist, rework), sort by reception date desc.
11. All statistics panels listed in §6.8, including the prosthetist × type matrix and rework reasons list.
12. Excel export (styled, two sheets, per-practitioner option) and printable report.
13. Excel/CSV import with tolerant header detection, aliases, three modes, preview, warnings, auto-creation of team/types, and undo.
14. Import template download.
15. JSON backup, restore with **merge or replace**, safety copy before restore, automatic daily copy in a local folder.
16. Data-safety behaviours: single writer, never overwrite silently, keep unreadable data instead of deleting it.
17. Visual identity: dark teal, light neutral background, white cards, green/amber/red status semantics, *Instrument Sans*.
18. French interface and wording.

## 11. Problems and limitations

| # | Issue | Impact | Proposed handling in Flutter |
|---|---|---|---|
| P1 | Dossier numbers not unique on manual create/edit | Duplicates possible in existing data | Enforce `UNIQUE`; legacy import renumbers duplicates and keeps the previous number |
| P2 | Dossier deletion is permanent and erases history | Data loss, contradicts traceability | Replace with **archive** (see Q1) |
| P3 | Team member removal is a hard delete; dossiers show "(supprimé)" and vanish from stats | Lost attribution | **Deactivate** instead of delete |
| P4 | Type removal has no confirmation | Minor | Deactivate with confirmation |
| P5 | Changes to number, patient, reception date and rework reason are not logged individually | Incomplete traceability | Log them as field changes |
| P6 | History is part of the editable JSON state; restore can rewrite it | Not append-only | Separate `job_history` table, insert-only through the app |
| P7 | No schema version in backups | Fragile future restores | Versioned backup envelope; legacy prototype format still accepted |
| P8 | Counter `n` increments even when the default number is not used | Gaps in numbering | Allocate the number only when the default is actually saved |
| P9 | Practitioners can be chosen as operator | Probably unintended | Question Q4 |
| P10 | No validation of delivery date vs reception date | Inconsistent data | Question Q6 |
| P11 | Whole state rewritten on every change | Slow with large data | SQLite row-level writes |
| P12 | Statistics have no date range; removed members excluded | Limited reporting | Add date range; include inactive members |
| P13 | Search concatenates number and patient (can match across the boundary) | Cosmetic | Search each field separately |
| P14 | Export ignores current list filters | Expected by some users | Keep practitioner scope; question Q8 |
| P15 | IDs are timestamp-based strings | Collision risk is low but non-zero | UUID v4 (legacy ids mapped on import) |
| P16 | Google Fonts loaded online | Not fully offline | Bundle the font as an asset (OFL licence) |
| P17 | Mobile/responsive layout, tabs instead of navigation | Not desktop-oriented | Permanent sidebar, desktop tables and forms |
| P18 | Demo seed data on first launch | Fake dossiers in production | Seed only the six prosthesis types |
| P19 | Import "replace" mode deletes all dossiers and their history | Destructive | Keep only with safety backup + explicit confirmation, or drop (Q9) |

## 12. Missing or ambiguous business requirements — questions

These need an answer before or during implementation (one at a time, in this order of urgency):

1. **Q1 — Deletion vs archive.** The prototype permanently deletes dossiers. The project rules require archiving. Should V1 offer archive only (recommended), or also a permanent delete for entry mistakes?
2. **Q2 — Existing data migration.** Do you have real data in the prototype that must be imported into the desktop app on day one (via a prototype backup JSON)? This decides whether legacy import is in the MVP (currently planned: yes).
3. **Q3 — Rework reason.** Must a reason be mandatory when a dossier is flagged *À refaire*? The prototype allows "sans motif".
4. **Q4 — Operator.** Should the operator list contain only *Chef de laboratoire* and prosthetists, or also practitioners as in the prototype? Is a free-text operator name (project instructions: "current operator name") acceptable instead?
5. **Q5 — Status workflow.** Keep unrestricted transitions (including Terminé → Reçu), or restrict? Should flagging rework move a *Terminé* dossier back to *En cours*? (Prototype: unrestricted, no automatic change.)
6. **Q6 — Dates.** May the expected delivery date be before the reception date? Is "Terminé" the same as "delivered" (the prototype labels it "terminés (livrés)")? Should the actual completion/delivery date be recorded?
7. **Q7 — Practitioner and prosthetist required?** The prototype allows a dossier without either. Should both be mandatory for new dossiers?
8. **Q8 — Export scope.** Keep "all / one practitioner" only, or also export the currently filtered list?
9. **Q9 — Import replace mode.** Keep *Remplacer toute la liste actuelle* in Excel import?
10. **Q10 — Number format.** Keep `PPA-NNNN` with a global counter, or reset per year (e.g. `PPA-2027-0001`)?
11. **Q11 — Statistics date range.** Which date defines the range: reception date (recommended) or expected delivery date?
12. **Q12 — Dark mode.** The prototype supports a dark theme automatically. Required in V1?
