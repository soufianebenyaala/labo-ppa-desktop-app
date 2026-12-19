import '../../../core/constants/app_constants.dart';
import '../../../core/constants/settings_keys.dart';
import '../../../core/database/seed.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/local_date.dart';
import '../../../core/utils/text_normalizer.dart';
import '../../history/domain/entities/history_event_type.dart';
import '../../jobs/domain/entities/job_status.dart';
import '../../jobs/domain/rules/dossier_number_policy.dart';
import '../../team/domain/entities/team_role.dart';
import '../domain/entities/backup_data.dart';

/// Result of reading a prototype file.
final class LegacyImport {
  const LegacyImport({required this.data, required this.notes});

  final BackupData data;

  /// French notes about corrections (shown in the preview).
  final List<String> notes;
}

/// Converts data saved by the HTML prototype into [BackupData], porting
/// its `fill()` and `mig()` repairs (L135–164): missing fields completed,
/// legacy statuses mapped, the old single `type` field moved to the upper
/// arch, the removed `resp` role dropped. Every dossier and log line is
/// kept; duplicate or empty numbers are renumbered (old number kept).
final class LegacyPrototypeMapper {
  LegacyPrototypeMapper(this._ids, this._clock);

  final IdGenerator _ids;
  final Clock _clock;

  static const _prototypeTypes = initialProsthesisTypes;

  /// Prototype `valid()`: an object with `team` and `jobs` arrays.
  static bool looksLikePrototype(Object? json) =>
      json is Map<String, Object?> &&
      json['team'] is List &&
      json['jobs'] is List;

  LegacyImport map(Map<String, Object?> json) {
    final now = _clock.now().toUtc();
    final today = LocalDate.today(_clock);
    final notes = <String>[];

    // ---- Team (fill + mig: "resp" removed, unknown roles → prothésiste).
    final memberIds = <String, String>{};
    final members = <BackupMember>[];
    var removedResp = 0;
    for (final (i, raw) in _objects(json['team']).indexed) {
      final name = _string(raw['n'] ?? raw['nom']).trim();
      final role = raw['r'];
      if (name.isEmpty) {
        continue;
      }
      if (role == 'resp') {
        removedResp++;
        continue;
      }
      final id = _ids.newId();
      memberIds[_string(raw['id'] ?? 'x-old-$i')] = id;
      members.add(
        BackupMember(
          id: id,
          fullName: name,
          role: role == 'prat' ? TeamRole.practitioner : TeamRole.prosthetist,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    if (removedResp > 0) {
      notes.add(
        '$removedResp « responsable(s) de laboratoire » de l’ancienne version '
        'non repris (rôle supprimé).',
      );
    }

    // ---- Types: the list, or the prototype defaults when absent.
    final types = <BackupType>[];
    final typeIds = <String, String>{};
    void addType(String label, {required bool active}) {
      final key = TextNormalizer.normalize(label);
      if (key.isEmpty || typeIds.containsKey(key)) {
        return;
      }
      final id = _ids.newId();
      typeIds[key] = id;
      types.add(
        BackupType(
          id: id,
          label: label.trim(),
          isActive: active,
          sortOrder: types.length,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    final rawTypes = json['types'];
    for (final label
        in rawTypes is List ? rawTypes.whereType<String>() : _prototypeTypes) {
      addType(label, active: true);
    }

    // ---- Dossiers.
    final rawJobs = _objects(json['jobs']);
    var counter = int.tryParse('${json['n']}') ?? 1;
    counter = DossierNumberPolicy.nextSequence(
      counter < 1 ? 1 : counter,
      rawJobs.map((j) => _string(j['num'])),
    );
    final usedNumbers = <String>{};
    final jobs = <BackupJob>[];
    var renumbered = 0;
    var statusFixed = 0;
    for (final raw in rawJobs) {
      final received = _day(raw['recu']) ?? today;
      final expected =
          _day(raw['prevu']) ?? received.addDays(defaultDeliveryDays);
      var upperLabel = _string(raw['typeSup']).trim();
      final lowerLabel = _string(raw['typeInf']).trim();
      if (!raw.containsKey('typeSup') && !raw.containsKey('typeInf')) {
        upperLabel = _string(raw['type']).trim();
      }
      for (final label in [upperLabel, lowerLabel]) {
        if (label.isNotEmpty &&
            !typeIds.containsKey(TextNormalizer.normalize(label))) {
          // Used by a dossier but missing from the list: kept, inactive.
          addType(label, active: false);
        }
      }
      final status = _status(_string(raw['status']));
      if (status.$2) {
        statusFixed++;
      }

      var number = _string(raw['num']).trim();
      String? previous = _string(raw['ancienNum']).trim();
      if (previous.isEmpty) {
        previous = null;
      }
      if (number.isEmpty || usedNumbers.contains(number.toLowerCase())) {
        renumbered++;
        if (number.isNotEmpty) {
          previous ??= number;
        }
        number = DossierNumberPolicy.format(counter++);
        while (usedNumbers.contains(number.toLowerCase())) {
          number = DossierNumberPolicy.format(counter++);
        }
      }
      usedNumbers.add(number.toLowerCase());

      String? typeId(String label) =>
          label.isEmpty ? null : typeIds[TextNormalizer.normalize(label)];
      int teeth(Object? value, String label) {
        if (label.isEmpty) {
          return 0;
        }
        final n = num.tryParse('$value')?.round() ?? 0;
        return n.clamp(0, 16);
      }

      final patient = _string(raw['patient']).trim();
      final created = received.toUtcDateTime();
      final history = <BackupHistoryEntry>[
        for (final log in _objects(raw['log']))
          BackupHistoryEntry(
            id: _ids.newId(),
            occurredAt: _stamp(_string(log['t'])) ?? created,
            actorName: _actor(_string(log['who'])),
            eventType: HistoryEventType.legacy,
            message: _string(log['txt']).trim().isEmpty
                ? '(entrée vide)'
                : _string(log['txt']).trim(),
          ),
        BackupHistoryEntry(
          id: _ids.newId(),
          occurredAt: now,
          actorName: AppConstants.defaultOperatorName,
          eventType: HistoryEventType.imported,
          message: previous != null && previous != number
              ? 'Repris de l’ancienne application (ancien n° $previous)'
              : 'Repris de l’ancienne application',
        ),
      ];
      jobs.add(
        BackupJob(
          id: _ids.newId(),
          dossierNumber: number,
          previousDossierNumber: previous,
          patientReference: patient.isEmpty ? '(sans patient)' : patient,
          practitionerId: memberIds[_string(raw['prat'])],
          prosthetistId: memberIds[_string(raw['proth'])],
          upperTypeId: typeId(upperLabel),
          upperTypeLabel: upperLabel.isEmpty ? null : upperLabel,
          upperTeethCount: teeth(raw['dentsSup'], upperLabel),
          lowerTypeId: typeId(lowerLabel),
          lowerTypeLabel: lowerLabel.isEmpty ? null : lowerLabel,
          lowerTeethCount: teeth(raw['dentsInf'], lowerLabel),
          status: status.$1,
          receivedDate: received,
          expectedDeliveryDate: expected,
          needsRework: raw['refait'] == true,
          reworkReason: _string(raw['motif']).trim().isEmpty
              ? null
              : _string(raw['motif']).trim(),
          createdAt: created,
          updatedAt: now,
          history: history,
        ),
      );
    }
    if (renumbered > 0) {
      notes.add(
        '$renumbered dossier(s) sans numéro ou en double renuméroté(s) '
        '(l’ancien numéro est conservé).',
      );
    }
    if (statusFixed > 0) {
      notes.add(
        '$statusFixed statut(s) de l’ancienne version converti(s) '
        '(Essayage → En cours, Livré → Terminé, inconnu → Reçu).',
      );
    }

    // ---- Settings.
    final settings = <String, String>{
      SettingsKeys.nextDossierSequence: '$counter',
    };
    final user = _string(json['user']);
    final operatorId = memberIds[user];
    if (operatorId != null) {
      final member = members.firstWhere((m) => m.id == operatorId);
      settings[SettingsKeys.currentOperatorName] = member.fullName;
      settings[SettingsKeys.currentOperatorMemberId] = operatorId;
    }
    if (_stamp(_string(json['bk'])) case final backupAt?) {
      settings[SettingsKeys.lastBackupAt] = backupAt.toIso8601String();
    }
    return LegacyImport(
      data: BackupData(
        members: members,
        types: types,
        jobs: jobs,
        settings: settings,
      ),
      notes: notes,
    );
  }

  static List<Map<String, Object?>> _objects(Object? value) => value is List
      ? [
          for (final v in value)
            if (v is Map<String, Object?>) v,
        ]
      : const [];

  static String _string(Object? value) => value == null ? '' : '$value';

  static LocalDate? _day(Object? value) =>
      value is String ? LocalDate.tryParse(value) : null;

  /// Prototype status with legacy mapping; second value: was it changed.
  static (JobStatus, bool) _status(String value) => switch (value) {
    'Reçu' || '' => (JobStatus.received, false),
    'En cours' => (JobStatus.inProgress, false),
    'Terminé' => (JobStatus.completed, false),
    'Essayage' => (JobStatus.inProgress, true),
    'Livré' => (JobStatus.completed, true),
    _ => (JobStatus.received, true),
  };

  /// "YYYY-MM-DD HH:MM" in local time (prototype `stamp()`).
  static DateTime? _stamp(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?: (\d{2}):(\d{2}))?$')
        .firstMatch(value.trim());
    if (match == null) {
      return null;
    }
    int part(int i) => int.parse(match.group(i) ?? '0');
    return DateTime(part(1), part(2), part(3), part(4), part(5)).toUtc();
  }

  static String _actor(String who) {
    final name = who.trim();
    if (name.isEmpty) {
      return '(inconnu)';
    }
    return name == 'Resp. laboratoire'
        ? AppConstants.defaultOperatorName
        : name;
  }
}
