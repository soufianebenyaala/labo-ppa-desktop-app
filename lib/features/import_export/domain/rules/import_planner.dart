import '../../../../core/errors/failures.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../history/domain/entities/history_event_type.dart';
import '../../../jobs/domain/entities/arch_prosthesis.dart';
import '../../../jobs/domain/entities/job.dart';
import '../../../jobs/domain/entities/job_draft.dart';
import '../../../jobs/domain/entities/job_status.dart';
import '../../../jobs/domain/rules/job_change_detector.dart';
import '../../../jobs/domain/rules/job_draft_validator.dart';
import '../../../prosthesis_types/domain/entities/prosthesis_type.dart';
import '../../../team/domain/entities/team_member.dart';
import '../../../team/domain/entities/team_role.dart';
import '../entities/import_column.dart';
import '../entities/import_plan.dart';
import '../entities/import_table.dart';
import 'import_value_parser.dart';

/// Port of the prototype's `plan` (L593–625). Differences, all from the
/// project rules: inactive members are not assigned to new work (a note
/// says so), replace mode archives instead of deleting (ADR-031), and the
/// default delivery delay is the one set in Paramètres.
final class ImportPlanner {
  ImportPlanner({
    required this.jobs,
    required this.members,
    required this.types,
    required this.today,
    required this.defaultDeliveryDays,
  });

  /// All current dossiers, archived included (numbers are unique overall).
  final List<Job> jobs;
  final List<TeamMember> members;
  final List<ProsthesisType> types;
  final LocalDate today;
  final int defaultDeliveryDays;

  ImportPlan plan(ImportTable table, ImportMode mode) =>
      _Run(this, table, mode).build();
}

final class _Run {
  _Run(this.p, this.table, this.mode);

  final ImportPlanner p;
  final ImportTable table;
  final ImportMode mode;

  final adds = <PlannedAdd>[];
  final updates = <PlannedUpdate>[];
  final rejected = <String>[];
  final notes = <String>[];
  final newPeople = <ImportPerson>[];
  final newPeopleKeys = <String>{};
  final newTypeLabels = <String>[];
  var unchanged = 0;
  var skipped = 0;

  ImportPlan build() {
    final byNumber = {
      for (final j in p.jobs) TextNormalizer.normalize(j.dossierNumber): j,
    };
    final seen = <String>{};
    final matchedIds = <String>{};

    for (final row in table.rows) {
      String g(ImportColumn c) => table.valueOf(row, c);
      if (!table.columns.keys.any((c) => g(c).isNotEmpty)) {
        continue;
      }
      final line = row.line;
      final number = g(ImportColumn.number);
      final key = TextNormalizer.normalize(number);
      final old = key.isEmpty ? null : byNumber[key];
      if (key.isNotEmpty && seen.contains(key)) {
        rejected.add('Ligne $line : n° $number en double dans le fichier');
        continue;
      }
      final patient = [
        g(ImportColumn.patient),
        g(ImportColumn.firstName),
      ].where((s) => s.isNotEmpty).join(' ');
      if (patient.isEmpty && old == null) {
        rejected.add('Ligne $line : patient manquant');
        continue;
      }
      if (key.isNotEmpty) {
        seen.add(key);
      }
      if (old != null) {
        matchedIds.add(old.id);
      }
      if (old != null && mode == ImportMode.skip) {
        skipped++;
        continue;
      }
      final draft = _draft(row, g, old, patient, number);
      final problems = JobDraftValidator.validate(draft)
          .where(
            (f) =>
                f.field != JobFields.prosthesis &&
                !(f.field == JobFields.dossierNumber &&
                    f.code == ValidationCode.required),
          )
          .toList();
      if (problems.isNotEmpty) {
        rejected.add('Ligne $line : ${_describe(problems.first)}');
        continue;
      }
      if (old == null) {
        adds.add(PlannedAdd(line: line, draft: draft));
        continue;
      }
      final unarchive = mode == ImportMode.replace && old.isArchived;
      final changed = JobChangeDetector.changes(
        old,
        draft,
        (_) => '',
      ).any((e) => e.eventType != HistoryEventType.updated);
      if (changed || unarchive) {
        updates.add(
          PlannedUpdate(
            line: line,
            before: old,
            after: draft,
            unarchive: unarchive,
          ),
        );
      } else {
        unchanged++;
      }
    }

    return ImportPlan(
      mode: mode,
      adds: adds,
      updates: updates,
      unchanged: unchanged,
      skipped: skipped,
      rejected: rejected,
      notes: notes,
      newPeople: newPeople,
      newTypeLabels: newTypeLabels,
      unknownColumns: table.unknownHeaders,
      toArchive: mode == ImportMode.replace
          ? [
              for (final j in p.jobs)
                if (!j.isArchived && !matchedIds.contains(j.id)) j,
            ]
          : const [],
    );
  }

  JobDraft _draft(
    ImportRow row,
    String Function(ImportColumn) g,
    Job? old,
    String patient,
    String number,
  ) {
    final line = row.line;
    var draft =
        old?.toDraft() ??
        JobDraft(
          dossierNumber: number,
          patientReference: patient,
          status: JobStatus.received,
          receivedDate: p.today,
          expectedDeliveryDate: p.today.addDays(p.defaultDeliveryDays),
        );
    if (patient.isNotEmpty) {
      draft = draft.copyWith(patientReference: patient);
    }
    final practitioner = g(ImportColumn.practitioner);
    if (practitioner.isNotEmpty) {
      final id = _member(practitioner, TeamRole.practitioner, old, line);
      if (id != null) {
        draft = draft.copyWith(practitionerId: () => id);
      }
    }
    final prosthetist = g(ImportColumn.prosthetist);
    if (prosthetist.isNotEmpty) {
      final id = _member(prosthetist, TeamRole.prosthetist, old, line);
      if (id != null) {
        draft = draft.copyWith(prosthetistId: () => id);
      }
    }
    draft = draft.copyWith(
      upper: _arch(
        draft.upper,
        g(ImportColumn.upperType),
        g(ImportColumn.upperTeeth),
        line,
      ),
      lower: _arch(
        draft.lower,
        g(ImportColumn.lowerType),
        g(ImportColumn.lowerTeeth),
        line,
      ),
    );
    final statusText = g(ImportColumn.status);
    if (statusText.isNotEmpty) {
      final status = ImportValueParser.status(statusText);
      if (status != null) {
        draft = draft.copyWith(status: status);
      } else {
        notes.add(
          'Ligne $line : statut « $statusText » inconnu'
          '${old != null ? ', inchangé' : ', mis à « Reçu »'}',
        );
      }
    }
    final received = _date(g(ImportColumn.receivedDate), old, line);
    if (received != null) {
      draft = draft.copyWith(receivedDate: received);
      if (old == null) {
        draft = draft.copyWith(
          expectedDeliveryDate: received.addDays(p.defaultDeliveryDays),
        );
      }
    }
    final expected = _date(g(ImportColumn.expectedDeliveryDate), old, line);
    if (expected != null) {
      draft = draft.copyWith(expectedDeliveryDate: expected);
    }
    final rework = ImportValueParser.rework(g(ImportColumn.rework));
    if (rework != null) {
      draft = draft.copyWith(needsRework: rework);
    }
    final reason = g(ImportColumn.reworkReason);
    if (reason.isNotEmpty) {
      draft = draft.copyWith(reworkReason: () => reason);
    }
    return draft.normalized();
  }

  ArchProsthesis _arch(
    ArchProsthesis current,
    String typeText,
    String teethText,
    int line,
  ) {
    var arch = current;
    if (typeText.isNotEmpty) {
      arch = ImportValueParser.meansNoType(typeText)
          ? ArchProsthesis.none
          : _type(typeText, current);
    }
    if (teethText.isNotEmpty) {
      final teeth = ImportValueParser.teeth(teethText);
      if (teeth == null) {
        notes.add('Ligne $line : nombre de dents « $teethText » ignoré');
      } else if (arch.hasType) {
        arch = ArchProsthesis(
          typeId: arch.typeId,
          typeLabel: arch.typeLabel,
          teethCount: teeth,
        );
      }
    }
    return arch.hasType ? arch : ArchProsthesis.none;
  }

  ArchProsthesis _type(String label, ArchProsthesis current) {
    final key = TextNormalizer.normalize(label);
    final teeth = current.hasType ? current.teethCount : 0;
    if (current.hasType && TextNormalizer.normalize(current.typeLabel) == key) {
      return current;
    }
    for (final t in p.types) {
      if (TextNormalizer.normalize(t.label) == key) {
        return ArchProsthesis(
          typeId: t.id,
          typeLabel: t.label,
          teethCount: teeth,
        );
      }
    }
    final known = newTypeLabels.where(
      (l) => TextNormalizer.normalize(l) == key,
    );
    final text = known.isEmpty ? label.trim() : known.first;
    if (known.isEmpty) {
      newTypeLabels.add(text);
    }
    return ArchProsthesis(typeLabel: text, teethCount: teeth);
  }

  /// Existing member id, a placeholder for a new one, or `null` when the
  /// match is inactive (not assignable to new work).
  String? _member(String name, TeamRole role, Job? old, int line) {
    final key = TextNormalizer.normalizePersonName(name);
    for (final m in p.members) {
      if (m.role == role &&
          TextNormalizer.normalizePersonName(m.fullName) == key) {
        final current = role == TeamRole.practitioner
            ? old?.practitionerId
            : old?.prosthetistId;
        if (!m.isActive && current != m.id) {
          notes.add(
            'Ligne $line : ${m.fullName} est inactif, '
            '${role == TeamRole.practitioner ? 'praticien' : 'prothésiste'} '
            'non affecté',
          );
          return null;
        }
        return m.id;
      }
    }
    if (newPeopleKeys.add('${role.code}:$key')) {
      newPeople.add(ImportPerson(name: name.trim(), role: role));
    }
    return ImportPerson.placeholderIdFor(role, key);
  }

  LocalDate? _date(String text, Job? old, int line) {
    if (text.isEmpty) {
      return null;
    }
    final date = ImportValueParser.date(text);
    if (date == null) {
      notes.add(
        'Ligne $line : date « $text » illisible'
        '${old != null ? ', inchangée' : ', remplacée par une date par défaut'}',
      );
    }
    return date;
  }

  static String _describe(ValidationFailure f) => switch (f.field) {
    JobFields.dossierNumber =>
      'n° trop long (${JobDraftValidator.maxNumberLength} caractères max.)',
    JobFields.patientReference =>
      'patient trop long (${JobDraftValidator.maxPatientLength} caractères max.)',
    JobFields.reworkReason =>
      'motif trop long (${JobDraftValidator.maxReasonLength} caractères max.)',
    _ => 'valeur invalide',
  };
}
