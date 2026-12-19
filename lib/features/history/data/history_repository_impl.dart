import 'package:drift/drift.dart';
import 'package:logger/logger.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_guard.dart';
import '../../../core/errors/result.dart';
import '../domain/entities/history_entry.dart';
import '../domain/entities/history_query.dart';
import '../domain/repositories/history_repository.dart';

/// [HistoryRepository] backed by the append-only `job_history` table.
final class HistoryRepositoryImpl implements HistoryRepository {
  HistoryRepositoryImpl(this._db, this._logger);

  final AppDatabase _db;
  final Logger _logger;

  @override
  Stream<List<HistoryEntry>> watchForJob(String jobId) {
    final query = _db.select(_db.jobHistory)
      ..where((h) => h.jobId.equals(jobId))
      ..orderBy([
        (h) => OrderingTerm.desc(h.occurredAt),
        (h) => OrderingTerm.desc(h.rowId),
      ]);
    return query.watch().map(
      (rows) => [for (final row in rows) _toEntity(row, null)],
    );
  }

  @override
  Stream<void> watchChanges() => _db
      .customSelect(
        'SELECT COUNT(*) AS n FROM job_history',
        readsFrom: {_db.jobHistory},
      )
      .watch()
      .map((_) {});

  @override
  Future<Result<HistoryPage>> loadPage(
    HistoryQuery query, {
    required int offset,
    required int limit,
  }) => guardDatabase(_logger, 'load history page', () async {
    final (where, args) = _where(query);
    final total = await _db
        .customSelect(
          'SELECT COUNT(*) AS n FROM job_history h '
          'JOIN jobs j ON j.id = h.job_id $where',
          variables: args,
        )
        .getSingle();
    final rows = await _db
        .customSelect(
          'SELECT h.*, j.dossier_number AS current_number FROM job_history h '
          'JOIN jobs j ON j.id = h.job_id $where '
          'ORDER BY h.occurred_at DESC, h.rowid DESC LIMIT ? OFFSET ?',
          variables: [
            ...args,
            Variable.withInt(limit),
            Variable.withInt(offset),
          ],
          readsFrom: {_db.jobHistory, _db.jobs},
        )
        .get();
    final entries = [
      for (final row in rows)
        _toEntity(
          _db.jobHistory.map(row.data),
          row.read<String>('current_number'),
        ),
    ];
    return HistoryPage(entries: entries, total: total.read<int>('n'));
  });

  (String, List<Variable<Object>>) _where(HistoryQuery query) {
    final clauses = <String>[];
    final args = <Variable<Object>>[];
    // occurred_at is stored as UTC ISO-8601 text; local day bounds are
    // converted to UTC instants.
    if (query.from case final from?) {
      clauses.add('h.occurred_at >= ?');
      args.add(Variable.withString(_utcText(from.toLocalMidnight())));
    }
    if (query.to case final to?) {
      clauses.add('h.occurred_at < ?');
      args.add(Variable.withString(_utcText(to.addDays(1).toLocalMidnight())));
    }
    if (query.eventType case final type?) {
      clauses.add('h.event_type = ?');
      args.add(Variable.withString(type.code));
    }
    if (query.dossierNumber.trim().isNotEmpty) {
      clauses.add("j.dossier_number LIKE ? ESCAPE '\\'");
      args.add(Variable.withString('%${_escape(query.dossierNumber)}%'));
    }
    if (query.actorName.trim().isNotEmpty) {
      clauses.add("h.actor_name LIKE ? ESCAPE '\\'");
      args.add(Variable.withString('%${_escape(query.actorName)}%'));
    }
    return (clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}', args);
  }

  static String _utcText(DateTime local) => local.toUtc().toIso8601String();

  static String _escape(String text) => text
      .trim()
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');

  static HistoryEntry _toEntity(JobHistoryRow row, String? dossierNumber) =>
      HistoryEntry(
        id: row.id,
        jobId: row.jobId,
        occurredAt: row.occurredAt,
        actorName: row.actorName,
        actorMemberId: row.actorMemberId,
        eventType: row.eventType,
        message: row.message,
        fieldName: row.fieldName,
        oldValue: row.oldValue,
        newValue: row.newValue,
        dossierNumber: dossierNumber,
      );
}
