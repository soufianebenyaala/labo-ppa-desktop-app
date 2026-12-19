import 'dart:collection';
import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../core/errors/failures.dart';
import '../../../core/utils/coded_enum.dart';
import '../../../core/utils/local_date.dart';
import '../../history/domain/entities/history_event_type.dart';
import '../../jobs/domain/entities/job_status.dart';
import '../../team/domain/entities/team_role.dart';
import '../domain/entities/backup_data.dart';

/// Header of a version 1 backup.
final class BackupMeta {
  const BackupMeta({
    required this.formatVersion,
    required this.schemaVersion,
    required this.appVersion,
    required this.createdAt,
  });

  final int formatVersion;
  final int schemaVersion;
  final String appVersion;
  final DateTime createdAt;
}

/// Reads and writes the versioned JSON backup (docs/ARCHITECTURE.md §12).
///
/// Output is canonical (sorted keys, rows sorted by id), so identical data
/// always gives the same file and the same SHA-256.
abstract final class BackupCodec {
  static const String format = 'labo-ppa-backup';
  static const int currentFormatVersion = 1;

  static String encode(BackupData data, BackupMeta meta) {
    final payload = _canonical(_dataToJson(data));
    final envelope = <String, Object?>{
      'format': format,
      'formatVersion': meta.formatVersion,
      'schemaVersion': meta.schemaVersion,
      'appVersion': meta.appVersion,
      'createdAt': meta.createdAt.toUtc().toIso8601String(),
      'counts': {
        'team_members': data.members.length,
        'prosthesis_types': data.types.length,
        'jobs': data.jobs.length,
        'job_history': data.historyCount,
      },
      'sha256': _hash(payload),
      'data': payload,
    };
    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  /// Whether [json] looks like a version-1 envelope (any version number).
  static bool isEnvelope(Object? json) =>
      json is Map<String, Object?> && json['format'] == format;

  /// Validates and decodes an envelope. Throws [BackupFormatFailure] or
  /// [UnsupportedBackupVersionFailure].
  static (BackupData, BackupMeta) decode(Map<String, Object?> json) {
    final version = json['formatVersion'];
    if (version is! int || version < 1) {
      throw const BackupFormatFailure(
        'Missing formatVersion',
        reason: 'la version du format est absente.',
      );
    }
    if (version > currentFormatVersion) {
      throw UnsupportedBackupVersionFailure(
        foundVersion: version,
        maxSupportedVersion: currentFormatVersion,
      );
    }
    final payload = json['data'];
    if (payload is! Map<String, Object?>) {
      throw const BackupFormatFailure(
        'Missing data',
        reason: 'les données sont absentes.',
      );
    }
    if (json['sha256'] != _hash(_canonical(payload))) {
      throw const BackupFormatFailure(
        'Checksum mismatch',
        reason:
            'le fichier a été modifié ou est incomplet (empreinte de '
            'contrôle différente).',
      );
    }
    final _Reader r = _Reader();
    final data = r.data(payload);
    final meta = BackupMeta(
      formatVersion: version,
      schemaVersion: json['schemaVersion'] is int
          ? json['schemaVersion']! as int
          : 1,
      appVersion: json['appVersion']?.toString() ?? '?',
      createdAt: r.dateTime(json['createdAt'], 'createdAt'),
    );
    _checkReferences(data);
    return (data, meta);
  }

  static void _checkReferences(BackupData data) {
    final members = {for (final m in data.members) m.id};
    final types = {for (final t in data.types) t.id};
    final numbers = <String>{};
    for (final job in data.jobs) {
      for (final id in [job.practitionerId, job.prosthetistId]) {
        if (id != null && !members.contains(id)) {
          throw BackupFormatFailure(
            'Unknown member $id',
            reason:
                'le dossier ${job.dossierNumber} cite une personne absente '
                'du fichier.',
          );
        }
      }
      for (final id in [job.upperTypeId, job.lowerTypeId]) {
        if (id != null && !types.contains(id)) {
          throw BackupFormatFailure(
            'Unknown type $id',
            reason:
                'le dossier ${job.dossierNumber} cite un type de prothèse '
                'absent du fichier.',
          );
        }
      }
      if (!numbers.add(job.dossierNumber.toLowerCase())) {
        throw BackupFormatFailure(
          'Duplicate number ${job.dossierNumber}',
          reason: 'le numéro ${job.dossierNumber} apparaît deux fois.',
        );
      }
    }
  }

  static String _hash(Object? canonicalData) =>
      sha256.convert(utf8.encode(jsonEncode(canonicalData))).toString();

  /// Recursively sorts map keys.
  static Object? _canonical(Object? value) => switch (value) {
    final Map<Object?, Object?> map => SplayTreeMap<String, Object?>.from({
      for (final MapEntry(:key, :value) in map.entries)
        key.toString(): _canonical(value),
    }),
    final List<Object?> list => [for (final v in list) _canonical(v)],
    _ => value,
  };

  static Map<String, Object?> _dataToJson(BackupData data) {
    String time(DateTime t) => t.toUtc().toIso8601String();
    String? timeOrNull(DateTime? t) => t == null ? null : time(t);
    List<T> sorted<T>(List<T> rows, String Function(T) id) =>
        [...rows]..sort((a, b) => id(a).compareTo(id(b)));
    return {
      'team_members': [
        for (final m in sorted(data.members, (m) => m.id))
          {
            'id': m.id,
            'full_name': m.fullName,
            'role': m.role.code,
            'is_active': m.isActive,
            'created_at': time(m.createdAt),
            'updated_at': time(m.updatedAt),
          },
      ],
      'prosthesis_types': [
        for (final t in sorted(data.types, (t) => t.id))
          {
            'id': t.id,
            'label': t.label,
            'is_active': t.isActive,
            'sort_order': t.sortOrder,
            'created_at': time(t.createdAt),
            'updated_at': time(t.updatedAt),
          },
      ],
      'jobs': [
        for (final j in sorted(data.jobs, (j) => j.id))
          {
            'id': j.id,
            'dossier_number': j.dossierNumber,
            'previous_dossier_number': j.previousDossierNumber,
            'patient_reference': j.patientReference,
            'practitioner_id': j.practitionerId,
            'prosthetist_id': j.prosthetistId,
            'upper_type_id': j.upperTypeId,
            'upper_type_label': j.upperTypeLabel,
            'upper_teeth_count': j.upperTeethCount,
            'lower_type_id': j.lowerTypeId,
            'lower_type_label': j.lowerTypeLabel,
            'lower_teeth_count': j.lowerTeethCount,
            'status': j.status.code,
            'received_date': j.receivedDate.toIsoString(),
            'expected_delivery_date': j.expectedDeliveryDate.toIsoString(),
            'needs_rework': j.needsRework,
            'rework_reason': j.reworkReason,
            'created_at': time(j.createdAt),
            'updated_at': time(j.updatedAt),
            'archived_at': timeOrNull(j.archivedAt),
          },
      ],
      'job_history': [
        for (final j in sorted(data.jobs, (j) => j.id))
          for (final h in sorted(j.history, (h) => h.id))
            {
              'id': h.id,
              'job_id': j.id,
              'occurred_at': time(h.occurredAt),
              'actor_name': h.actorName,
              'actor_member_id': h.actorMemberId,
              'event_type': h.eventType.code,
              'field_name': h.fieldName,
              'old_value': h.oldValue,
              'new_value': h.newValue,
              'message': h.message,
            },
      ],
      'app_settings': [
        for (final key in (data.settings.keys.toList()..sort()))
          {'key': key, 'value': data.settings[key]},
      ],
    };
  }
}

/// Typed reading with precise French errors.
final class _Reader {
  String _where = '';

  BackupData data(Map<String, Object?> json) {
    final members = [
      for (final row in list(json, 'team_members'))
        BackupMember(
          id: text(row, 'id'),
          fullName: text(row, 'full_name'),
          role: code(TeamRole.values, row, 'role'),
          isActive: boolean(row, 'is_active'),
          createdAt: dateTime(row['created_at'], 'created_at'),
          updatedAt: dateTime(row['updated_at'], 'updated_at'),
        ),
    ];
    final types = [
      for (final row in list(json, 'prosthesis_types'))
        BackupType(
          id: text(row, 'id'),
          label: text(row, 'label'),
          isActive: boolean(row, 'is_active'),
          sortOrder: integer(row, 'sort_order'),
          createdAt: dateTime(row['created_at'], 'created_at'),
          updatedAt: dateTime(row['updated_at'], 'updated_at'),
        ),
    ];
    final history = <String, List<BackupHistoryEntry>>{};
    for (final row in list(json, 'job_history')) {
      history
          .putIfAbsent(text(row, 'job_id'), () => [])
          .add(
            BackupHistoryEntry(
              id: text(row, 'id'),
              occurredAt: dateTime(row['occurred_at'], 'occurred_at'),
              actorName: text(row, 'actor_name'),
              actorMemberId: optionalText(row, 'actor_member_id'),
              eventType: code(HistoryEventType.values, row, 'event_type'),
              fieldName: optionalText(row, 'field_name'),
              oldValue: optionalText(row, 'old_value'),
              newValue: optionalText(row, 'new_value'),
              message: text(row, 'message'),
            ),
          );
    }
    final jobs = [
      for (final row in list(json, 'jobs'))
        BackupJob(
          id: text(row, 'id'),
          dossierNumber: text(row, 'dossier_number'),
          previousDossierNumber: optionalText(row, 'previous_dossier_number'),
          patientReference: text(row, 'patient_reference'),
          practitionerId: optionalText(row, 'practitioner_id'),
          prosthetistId: optionalText(row, 'prosthetist_id'),
          upperTypeId: optionalText(row, 'upper_type_id'),
          upperTypeLabel: optionalText(row, 'upper_type_label'),
          upperTeethCount: integer(row, 'upper_teeth_count'),
          lowerTypeId: optionalText(row, 'lower_type_id'),
          lowerTypeLabel: optionalText(row, 'lower_type_label'),
          lowerTeethCount: integer(row, 'lower_teeth_count'),
          status: code(JobStatus.values, row, 'status'),
          receivedDate: date(row, 'received_date'),
          expectedDeliveryDate: date(row, 'expected_delivery_date'),
          needsRework: boolean(row, 'needs_rework'),
          reworkReason: optionalText(row, 'rework_reason'),
          createdAt: dateTime(row['created_at'], 'created_at'),
          updatedAt: dateTime(row['updated_at'], 'updated_at'),
          archivedAt: row['archived_at'] == null
              ? null
              : dateTime(row['archived_at'], 'archived_at'),
          history: (history.remove(text(row, 'id')) ?? [])
            ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt)),
        ),
    ];
    if (history.isNotEmpty) {
      throw _fail('historique rattaché à un dossier absent du fichier');
    }
    final settings = {
      for (final row in list(json, 'app_settings'))
        text(row, 'key'): text(row, 'value', allowEmpty: true),
    };
    return BackupData(
      members: members,
      types: types,
      jobs: jobs,
      settings: settings,
    );
  }

  List<Map<String, Object?>> list(Map<String, Object?> json, String key) {
    _where = key;
    final value = json[key];
    if (value is! List) {
      throw _fail('la liste « $key » est absente');
    }
    return [
      for (final item in value)
        if (item is Map<String, Object?>)
          item
        else
          throw _fail('ligne invalide'),
    ];
  }

  String text(Map<String, Object?> row, String key, {bool allowEmpty = false}) {
    final value = row[key];
    if (value is! String || (!allowEmpty && value.trim().isEmpty)) {
      throw _fail('champ « $key » manquant');
    }
    return value;
  }

  String? optionalText(Map<String, Object?> row, String key) {
    final value = row[key];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw _fail('champ « $key » invalide');
    }
    return value;
  }

  int integer(Map<String, Object?> row, String key) {
    final value = row[key];
    if (value is! int) {
      throw _fail('champ « $key » invalide');
    }
    return value;
  }

  bool boolean(Map<String, Object?> row, String key) {
    final value = row[key];
    if (value is! bool) {
      throw _fail('champ « $key » invalide');
    }
    return value;
  }

  T code<T extends CodedEnum>(
    List<T> values,
    Map<String, Object?> row,
    String key,
  ) {
    try {
      return enumFromCode(values, text(row, key));
    } on FormatException {
      throw _fail('valeur inconnue pour « $key »');
    }
  }

  LocalDate date(Map<String, Object?> row, String key) {
    final value = LocalDate.tryParse(text(row, key));
    if (value == null) {
      throw _fail('date « $key » invalide');
    }
    return value;
  }

  DateTime dateTime(Object? value, String key) {
    final parsed = value is String ? DateTime.tryParse(value) : null;
    if (parsed == null) {
      throw _fail('date « $key » invalide');
    }
    return parsed.toUtc();
  }

  BackupFormatFailure _fail(String reason) => BackupFormatFailure(
    'Invalid backup ($_where): $reason',
    reason: '$reason ($_where).',
  );
}
