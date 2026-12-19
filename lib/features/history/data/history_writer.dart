import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/id_generator.dart';
import '../../settings/domain/entities/operator.dart';
import '../domain/entities/history_entry_draft.dart';

/// Inserts history rows. Only called by repositories inside the
/// transaction of the change being recorded (ADR-009).
final class HistoryWriter {
  const HistoryWriter(this._db, this._ids);

  final AppDatabase _db;
  final IdGenerator _ids;

  Future<void> insert(
    String jobId,
    List<HistoryEntryDraft> entries, {
    required Operator actor,
    required DateTime at,
  }) async {
    for (final entry in entries) {
      await _db
          .into(_db.jobHistory)
          .insert(
            JobHistoryCompanion.insert(
              id: _ids.newId(),
              jobId: jobId,
              occurredAt: at.toUtc(),
              actorName: actor.name,
              actorMemberId: Value(actor.memberId),
              eventType: entry.eventType,
              fieldName: Value(entry.fieldName),
              oldValue: Value(entry.oldValue),
              newValue: Value(entry.newValue),
              message: entry.message,
            ),
          );
    }
  }
}
