import 'package:drift/drift.dart';

import '../../../core/constants/settings_keys.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/text_normalizer.dart';
import '../../jobs/domain/rules/dossier_number_policy.dart';
import '../../settings/domain/entities/operator.dart';
import '../domain/entities/backup_data.dart';
import '../domain/entities/merge_plan.dart';
import '../domain/rules/merge_planner.dart';

/// Reads and writes whole-database content for backups and restores.
final class BackupStore {
  BackupStore(this._db, this._ids, this._clock);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  /// Settings that describe this computer, not the data: kept on restore.
  static const _machineSettings = {SettingsKeys.backupFolder};

  /// Everything, in one read transaction (a consistent snapshot).
  Future<BackupData> readAll() => _db.transaction(() async {
    final history = <String, List<BackupHistoryEntry>>{};
    final historyRows = await (_db.select(
      _db.jobHistory,
    )..orderBy([(h) => OrderingTerm.asc(h.occurredAt)])).get();
    for (final h in historyRows) {
      history
          .putIfAbsent(h.jobId, () => [])
          .add(
            BackupHistoryEntry(
              id: h.id,
              occurredAt: h.occurredAt,
              actorName: h.actorName,
              actorMemberId: h.actorMemberId,
              eventType: h.eventType,
              message: h.message,
              fieldName: h.fieldName,
              oldValue: h.oldValue,
              newValue: h.newValue,
            ),
          );
    }
    return BackupData(
      members: [
        for (final m in await _db.select(_db.teamMembers).get())
          BackupMember(
            id: m.id,
            fullName: m.fullName,
            role: m.role,
            isActive: m.isActive,
            createdAt: m.createdAt,
            updatedAt: m.updatedAt,
          ),
      ],
      types: [
        for (final t in await _db.select(_db.prosthesisTypes).get())
          BackupType(
            id: t.id,
            label: t.label,
            isActive: t.isActive,
            sortOrder: t.sortOrder,
            createdAt: t.createdAt,
            updatedAt: t.updatedAt,
          ),
      ],
      jobs: [
        for (final j in await _db.select(_db.jobs).get())
          BackupJob(
            id: j.id,
            dossierNumber: j.dossierNumber,
            previousDossierNumber: j.previousDossierNumber,
            patientReference: j.patientReference,
            practitionerId: j.practitionerId,
            prosthetistId: j.prosthetistId,
            upperTypeId: j.upperTypeId,
            upperTypeLabel: j.upperTypeLabel,
            upperTeethCount: j.upperTeethCount,
            lowerTypeId: j.lowerTypeId,
            lowerTypeLabel: j.lowerTypeLabel,
            lowerTeethCount: j.lowerTeethCount,
            status: j.status,
            receivedDate: j.receivedDate,
            expectedDeliveryDate: j.expectedDeliveryDate,
            needsRework: j.needsRework,
            reworkReason: j.reworkReason,
            createdAt: j.createdAt,
            updatedAt: j.updatedAt,
            archivedAt: j.archivedAt,
            history: history[j.id] ?? const [],
          ),
      ],
      settings: {
        for (final s in await _db.select(_db.appSettings).get()) s.key: s.value,
      },
    );
  });

  /// Keys used to plan a merge against the current data.
  Future<CurrentDataKeys> currentKeys() async => CurrentDataKeys(
    members: [
      for (final m in await _db.select(_db.teamMembers).get())
        (id: m.id, fullName: m.fullName, role: m.role),
    ],
    typeLabels: [
      for (final t in await _db.select(_db.prosthesisTypes).get()) t.label,
    ],
    jobs: [
      for (final j in await _db.select(_db.jobs).get())
        (
          number: j.dossierNumber,
          previousNumber: j.previousDossierNumber,
          patient: j.patientReference,
        ),
    ],
  );

  /// Replaces all data by [data] in one transaction (ADR-028). The
  /// append-only history triggers are dropped and recreated inside the
  /// same transaction, so a failure restores them with everything else.
  Future<void> replaceAll(BackupData data) => _db.transaction(() async {
    final triggers = [_db.jobHistoryNoUpdate, _db.jobHistoryNoDelete];
    for (final trigger in triggers) {
      await _db.customStatement('DROP TRIGGER ${trigger.entityName}');
    }
    final kept = await (_db.select(
      _db.appSettings,
    )..where((s) => s.key.isIn(_machineSettings))).get();
    await _db.delete(_db.jobHistory).go();
    await _db.delete(_db.jobs).go();
    await _db.delete(_db.prosthesisTypes).go();
    await _db.delete(_db.teamMembers).go();
    await _db.delete(_db.appSettings).go();

    await _insertMembers(data.members);
    await _insertTypes(data.types);
    for (final job in data.jobs) {
      await _insertJob(
        job,
        job.id,
        job.dossierNumber,
        job.previousDossierNumber,
      );
      await _insertHistory(job.id, job.history);
    }
    final now = _clock.now().toUtc();
    final settings = {
      for (final MapEntry(:key, :value) in data.settings.entries)
        if (!_machineSettings.contains(key)) key: value,
      for (final row in kept) row.key: row.value,
    };
    for (final MapEntry(:key, :value) in settings.entries) {
      await _db
          .into(_db.appSettings)
          .insert(
            AppSettingsCompanion.insert(key: key, value: value, updatedAt: now),
          );
    }
    await _fixCounter();
    for (final trigger in triggers) {
      await _db.customStatement(
        trigger.createStatementsByDialect[SqlDialect.sqlite]!,
      );
    }
    await _verify();
  });

  /// Applies [plan] in one transaction (prototype `applyMerge`, L426–429).
  /// Returns the number of dossiers added.
  Future<int> applyMerge(MergePlan plan, Operator actor) =>
      _db.transaction(() async {
        final now = _clock.now().toUtc();
        final memberIds = Map.of(plan.memberIdMap);
        final newMemberIds = <String, String>{};
        for (final m in plan.newMembers) {
          newMemberIds[m.id] = _ids.newId();
        }
        memberIds.addAll(newMemberIds);
        await _insertMembers([
          for (final m in plan.newMembers)
            BackupMember(
              id: newMemberIds[m.id]!,
              fullName: m.fullName,
              role: m.role,
              isActive: m.isActive,
              createdAt: now,
              updatedAt: now,
            ),
        ]);

        final maxOrder = _db.prosthesisTypes.sortOrder.max();
        var order =
            ((await (_db.selectOnly(
                  _db.prosthesisTypes,
                )..addColumns([maxOrder])).getSingle()).read(maxOrder) ??
                -1) +
            1;
        await _insertTypes([
          for (final label in plan.newTypeLabels)
            BackupType(
              id: _ids.newId(),
              label: label,
              isActive: true,
              sortOrder: order++,
              createdAt: now,
              updatedAt: now,
            ),
        ]);
        final typeIds = {
          for (final t in await _db.select(_db.prosthesisTypes).get())
            TextNormalizer.normalize(t.label): t.id,
        };

        var next = await _nextSequence();
        for (final planned in plan.jobs) {
          final source = planned.job;
          final id = _ids.newId();
          final number = planned.renumber
              ? DossierNumberPolicy.format(next++)
              : source.dossierNumber;
          final previous = planned.renumber && source.dossierNumber.isNotEmpty
              ? source.previousDossierNumber ?? source.dossierNumber
              : source.previousDossierNumber;
          String? typeOf(String? label) =>
              label == null ? null : typeIds[TextNormalizer.normalize(label)];
          await _insertJob(
            BackupJob(
              id: id,
              dossierNumber: number,
              patientReference: source.patientReference,
              practitionerId: source.practitionerId == null
                  ? null
                  : memberIds[source.practitionerId],
              prosthetistId: source.prosthetistId == null
                  ? null
                  : memberIds[source.prosthetistId],
              upperTypeId: typeOf(source.upperTypeLabel),
              upperTypeLabel: source.upperTypeLabel,
              upperTeethCount: source.upperTeethCount,
              lowerTypeId: typeOf(source.lowerTypeLabel),
              lowerTypeLabel: source.lowerTypeLabel,
              lowerTeethCount: source.lowerTeethCount,
              status: source.status,
              receivedDate: source.receivedDate,
              expectedDeliveryDate: source.expectedDeliveryDate,
              needsRework: source.needsRework,
              reworkReason: source.reworkReason,
              createdAt: source.createdAt,
              updatedAt: now,
              archivedAt: source.archivedAt,
            ),
            id,
            number,
            previous,
          );
          await _insertHistory(id, [
            for (final h in source.history)
              BackupHistoryEntry(
                id: _ids.newId(),
                occurredAt: h.occurredAt,
                actorName: h.actorName,
                // Member ids of another database are not kept.
                eventType: h.eventType,
                message: h.message,
                fieldName: h.fieldName,
                oldValue: h.oldValue,
                newValue: h.newValue,
              ),
            BackupHistoryEntry(
              id: _ids.newId(),
              occurredAt: now,
              actorName: actor.name,
              actorMemberId: actor.memberId,
              eventType: HistoryEventType.mergedFromBackup,
              message: planned.renumber && source.dossierNumber.isNotEmpty
                  ? 'Ajouté depuis une ancienne sauvegarde (ancien n° '
                        '${source.dossierNumber})'
                  : 'Ajouté depuis une ancienne sauvegarde',
            ),
          ]);
        }
        await _fixCounter();
        await _verify();
        return plan.jobs.length;
      });

  Future<void> _insertMembers(List<BackupMember> members) async {
    for (final m in members) {
      await _db
          .into(_db.teamMembers)
          .insert(
            TeamMembersCompanion.insert(
              id: m.id,
              fullName: m.fullName,
              role: m.role,
              isActive: Value(m.isActive),
              createdAt: m.createdAt,
              updatedAt: m.updatedAt,
            ),
          );
    }
  }

  Future<void> _insertTypes(List<BackupType> types) async {
    for (final t in types) {
      await _db
          .into(_db.prosthesisTypes)
          .insert(
            ProsthesisTypesCompanion.insert(
              id: t.id,
              label: t.label,
              normalizedLabel: TextNormalizer.normalize(t.label),
              isActive: Value(t.isActive),
              sortOrder: Value(t.sortOrder),
              createdAt: t.createdAt,
              updatedAt: t.updatedAt,
            ),
          );
    }
  }

  Future<void> _insertJob(
    BackupJob j,
    String id,
    String number,
    String? previous,
  ) => _db
      .into(_db.jobs)
      .insert(
        JobsCompanion.insert(
          id: id,
          dossierNumber: number,
          previousDossierNumber: Value(previous),
          patientReference: j.patientReference,
          practitionerId: Value(j.practitionerId),
          prosthetistId: Value(j.prosthetistId),
          upperTypeId: Value(j.upperTypeId),
          upperTypeLabel: Value(j.upperTypeLabel),
          upperTeethCount: Value(j.upperTeethCount),
          lowerTypeId: Value(j.lowerTypeId),
          lowerTypeLabel: Value(j.lowerTypeLabel),
          lowerTeethCount: Value(j.lowerTeethCount),
          status: j.status,
          receivedDate: j.receivedDate,
          expectedDeliveryDate: j.expectedDeliveryDate,
          needsRework: Value(j.needsRework),
          reworkReason: Value(j.reworkReason),
          createdAt: j.createdAt,
          updatedAt: j.updatedAt,
          archivedAt: Value(j.archivedAt),
        ),
      );

  Future<void> _insertHistory(
    String jobId,
    List<BackupHistoryEntry> entries,
  ) async {
    for (final h in entries) {
      await _db
          .into(_db.jobHistory)
          .insert(
            JobHistoryCompanion.insert(
              id: h.id,
              jobId: jobId,
              occurredAt: h.occurredAt,
              actorName: h.actorName,
              actorMemberId: Value(h.actorMemberId),
              eventType: h.eventType,
              fieldName: Value(h.fieldName),
              oldValue: Value(h.oldValue),
              newValue: Value(h.newValue),
              message: h.message,
            ),
          );
    }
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

  Future<void> _fixCounter() async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: SettingsKeys.nextDossierSequence,
            value: '${await _nextSequence()}',
            updatedAt: _clock.now().toUtc(),
          ),
        );
  }

  /// Foreign keys must still hold before the transaction commits.
  Future<void> _verify() async {
    final violations = await _db.customSelect('PRAGMA foreign_key_check').get();
    if (violations.isNotEmpty) {
      throw StateError('Foreign key check failed after restore');
    }
  }
}
