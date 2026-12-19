import 'package:drift/drift.dart';

import '../../../core/constants/settings_keys.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/text_normalizer.dart';
import '../../history/data/history_writer.dart';
import '../../history/domain/entities/history_entry_draft.dart';
import '../../jobs/data/job_mapper.dart';
import '../../jobs/domain/entities/arch_prosthesis.dart';
import '../../jobs/domain/entities/job_draft.dart';
import '../../jobs/domain/rules/dossier_number_policy.dart';
import '../../jobs/domain/rules/job_change_detector.dart';
import '../../settings/domain/entities/operator.dart';
import '../domain/entities/import_plan.dart';

/// Writes an [ImportPlan] in one transaction (prototype `applyPlan`,
/// L626–631). Any error rolls everything back.
final class ImportStore {
  ImportStore(this._db, this._ids, this._clock)
    : _history = HistoryWriter(_db, _ids);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;
  final HistoryWriter _history;

  static const String importedMessage = 'Dossier importé depuis Excel';
  static const String updatePrefix = 'Import Excel – ';

  Future<(int, int, int)> apply(
    ImportPlan plan,
    Operator actor,
  ) => _db.transaction(() async {
    final now = _clock.now().toUtc();

    // People named in the file and not known yet.
    final memberIds = <String, String>{};
    for (final person in plan.newPeople) {
      final id = _ids.newId();
      memberIds[ImportPerson.placeholderIdFor(
            person.role,
            TextNormalizer.normalizePersonName(person.name),
          )] =
          id;
      await _db
          .into(_db.teamMembers)
          .insert(
            TeamMembersCompanion.insert(
              id: id,
              fullName: person.name,
              role: person.role,
              createdAt: now,
              updatedAt: now,
            ),
          );
    }

    // New prosthesis types, after the existing ones.
    final maxOrder = _db.prosthesisTypes.sortOrder.max();
    var order =
        ((await (_db.selectOnly(
              _db.prosthesisTypes,
            )..addColumns([maxOrder])).getSingle()).read(maxOrder) ??
            -1) +
        1;
    for (final label in plan.newTypeLabels) {
      await _db
          .into(_db.prosthesisTypes)
          .insert(
            ProsthesisTypesCompanion.insert(
              id: _ids.newId(),
              label: label,
              normalizedLabel: TextNormalizer.normalize(label),
              sortOrder: Value(order++),
              createdAt: now,
              updatedAt: now,
            ),
          );
    }
    final typeIds = {
      for (final t in await _db.select(_db.prosthesisTypes).get())
        t.normalizedLabel: t.id,
    };
    final names = {
      for (final m in await _db.select(_db.teamMembers).get()) m.id: m.fullName,
    };
    String nameOf(String? id) =>
        id == null ? JobChangeDetector.noValue : names[id] ?? id;

    ArchProsthesis arch(ArchProsthesis a) => a.hasType
        ? ArchProsthesis(
            typeId: typeIds[TextNormalizer.normalize(a.typeLabel)],
            typeLabel: a.typeLabel,
            teethCount: a.teethCount,
          )
        : ArchProsthesis.none;
    String? member(String? id) =>
        ImportPerson.isPlaceholder(id) ? memberIds[id] : id;
    JobDraft resolve(JobDraft d) => d.copyWith(
      practitionerId: () => member(d.practitionerId),
      prosthetistId: () => member(d.prosthetistId),
      upper: arch(d.upper),
      lower: arch(d.lower),
    );

    // Updates first, so numbers freed by nothing are never reused.
    for (final u in plan.updates) {
      final draft = resolve(u.after);
      await (_db.update(
        _db.jobs,
      )..where((j) => j.id.equals(u.before.id))).write(
        JobMapper.toCompanion(draft).copyWith(
          updatedAt: Value(now),
          archivedAt: u.unarchive ? const Value(null) : const Value.absent(),
        ),
      );
      final changes = JobChangeDetector.changes(u.before, draft, nameOf);
      await _history.insert(
        u.before.id,
        [
          for (final c in changes)
            HistoryEntryDraft(
              eventType: c.eventType == HistoryEventType.updated
                  ? HistoryEventType.importUpdated
                  : c.eventType,
              message: '$updatePrefix${c.message}',
              fieldName: c.fieldName,
              oldValue: c.oldValue,
              newValue: c.newValue,
            ),
          if (u.unarchive)
            const HistoryEntryDraft(
              eventType: HistoryEventType.unarchived,
              message: '${updatePrefix}Dossier désarchivé',
            ),
        ],
        actor: actor,
        at: now,
      );
    }

    // New dossiers: those with a number first, then automatic numbers
    // above every number now present.
    final withNumber = plan.adds.where((a) => a.draft.dossierNumber.isNotEmpty);
    final withoutNumber = plan.adds.where((a) => a.draft.dossierNumber.isEmpty);
    for (final add in withNumber) {
      await _insertNew(resolve(add.draft), now, actor);
    }
    var next = await _nextSequence();
    for (final add in withoutNumber) {
      await _insertNew(
        resolve(add.draft)
            .copyWith(dossierNumber: DossierNumberPolicy.format(next++)),
        now,
        actor,
      );
    }

    for (final job in plan.toArchive) {
      await (_db.update(_db.jobs)..where((j) => j.id.equals(job.id))).write(
        JobsCompanion(archivedAt: Value(now), updatedAt: Value(now)),
      );
      await _history.insert(
        job.id,
        const [
          HistoryEntryDraft(
            eventType: HistoryEventType.archived,
            message: 'Archivé : absent du fichier importé (liste remplacée)',
          ),
        ],
        actor: actor,
        at: now,
      );
    }

    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: SettingsKeys.nextDossierSequence,
            value: '${await _nextSequence()}',
            updatedAt: now,
          ),
        );
    return (plan.adds.length, plan.updates.length, plan.toArchive.length);
  });

  Future<void> _insertNew(JobDraft draft, DateTime now, Operator actor) async {
    final id = _ids.newId();
    await _db
        .into(_db.jobs)
        .insert(
          JobMapper.toCompanion(draft).copyWith(
            id: Value(id),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    await _history.insert(
      id,
      const [
        HistoryEntryDraft(
          eventType: HistoryEventType.imported,
          message: importedMessage,
        ),
      ],
      actor: actor,
      at: now,
    );
  }

  Future<int> _nextSequence() async {
    final counter =
        await (_db.select(_db.appSettings)
              ..where((s) => s.key.equals(SettingsKeys.nextDossierSequence)))
            .getSingleOrNull();
    final numbers =
        await (_db.selectOnly(_db.jobs)..addColumns([_db.jobs.dossierNumber]))
            .map((r) => r.read(_db.jobs.dossierNumber)!)
            .get();
    return DossierNumberPolicy.nextSequence(
      int.tryParse(counter?.value ?? '') ?? 1,
      numbers,
    );
  }
}
