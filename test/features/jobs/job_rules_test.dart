import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/utils/local_date.dart';
import 'package:labo_ppa/features/history/domain/entities/history_event_type.dart';
import 'package:labo_ppa/features/jobs/domain/entities/arch_prosthesis.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_draft.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_status.dart';
import 'package:labo_ppa/features/jobs/domain/rules/dossier_number_policy.dart';
import 'package:labo_ppa/features/jobs/domain/rules/job_change_detector.dart';
import 'package:labo_ppa/features/jobs/domain/rules/overdue_rule.dart';
import 'package:labo_ppa/features/jobs/domain/rules/prosthesis_description.dart';

Job _job({
  JobStatus status = JobStatus.received,
  LocalDate? expected,
  DateTime? archivedAt,
}) => Job(
  id: 'j1',
  dossierNumber: 'PPA-0001',
  patientReference: 'AB',
  practitionerId: 'p1',
  prosthetistId: 'a1',
  upper: const ArchProsthesis(
    typeId: 't1',
    typeLabel: 'PPA résine',
    teethCount: 3,
  ),
  status: status,
  receivedDate: LocalDate(2027, 1, 1),
  expectedDeliveryDate: expected ?? LocalDate(2027, 1, 8),
  createdAt: DateTime.utc(2027),
  updatedAt: DateTime.utc(2027),
  archivedAt: archivedAt,
);

String _names(String? id) => switch (id) {
  null => '–',
  'p1' => 'Dr Benali',
  'p2' => 'Dr Zidane',
  'a1' => 'Amine',
  'a2' => 'Karim',
  _ => '?',
};

void main() {
  group('DossierNumberPolicy', () {
    test('formats with at least four digits', () {
      expect(DossierNumberPolicy.format(7), 'PPA-0007');
      expect(DossierNumberPolicy.format(10000), 'PPA-10000');
    });

    test('reads only PPA-<digits> numbers, case-insensitive', () {
      expect(DossierNumberPolicy.sequenceOf('PPA-0042'), 42);
      expect(DossierNumberPolicy.sequenceOf(' ppa-12 '), 12);
      expect(DossierNumberPolicy.sequenceOf('2027-15'), isNull);
      expect(DossierNumberPolicy.sequenceOf('PPA-12a'), isNull);
    });

    test(
      'next = max(counter, highest + 1), ignoring gaps and manual numbers',
      () {
        expect(DossierNumberPolicy.nextSequence(1, []), 1);
        expect(
          DossierNumberPolicy.nextSequence(1, ['PPA-0001', 'PPA-0005']),
          6,
        );
        expect(DossierNumberPolicy.nextSequence(20, ['PPA-0005']), 20);
        expect(DossierNumberPolicy.nextSequence(1, ['X-99', 'Labo 3']), 1);
        expect(DossierNumberPolicy.nextSequence(1, ['PPA-9999']), 10000);
      },
    );
  });

  group('OverdueRule', () {
    final today = LocalDate(2027, 1, 10);

    test('late when not completed and expected before today', () {
      expect(
        OverdueRule.isOverdue(_job(expected: LocalDate(2027, 1, 9)), today),
        isTrue,
      );
    });

    test('due today is not late', () {
      expect(OverdueRule.isOverdue(_job(expected: today), today), isFalse);
    });

    test('completed or archived dossiers are never late', () {
      expect(
        OverdueRule.isOverdue(
          _job(status: JobStatus.completed, expected: LocalDate(2027, 1, 2)),
          today,
        ),
        isFalse,
      );
      expect(
        OverdueRule.isOverdue(
          _job(expected: LocalDate(2027, 1, 2), archivedAt: DateTime.utc(2027)),
          today,
        ),
        isFalse,
      );
    });
  });

  test('ProsthesisDescription matches the prototype desc()', () {
    expect(
      ProsthesisDescription.describe(
        const ArchProsthesis(typeLabel: 'PPA résine', teethCount: 3),
        const ArchProsthesis(typeLabel: 'Rebasage'),
      ),
      'Sup : PPA résine (3 dents) ; Inf : Rebasage (0 dents)',
    );
    expect(
      ProsthesisDescription.describe(
        ArchProsthesis.none,
        const ArchProsthesis(typeLabel: 'Valplast / flexible', teethCount: 2),
      ),
      'Inf : Valplast / flexible (2 dents)',
    );
    expect(
      ProsthesisDescription.describe(ArchProsthesis.none, ArchProsthesis.none),
      '',
    );
  });

  test('normalized draft trims texts and forces 0 teeth without type', () {
    final draft = JobDraft(
      dossierNumber: ' PPA-0001 ',
      patientReference: ' AB ',
      status: JobStatus.received,
      receivedDate: LocalDate(2027, 1, 1),
      expectedDeliveryDate: LocalDate(2027, 1, 8),
      lower: const ArchProsthesis(typeLabel: '  ', teethCount: 4),
      reworkReason: '   ',
    ).normalized();
    expect(draft.dossierNumber, 'PPA-0001');
    expect(draft.patientReference, 'AB');
    expect(draft.lower, ArchProsthesis.none);
    expect(draft.reworkReason, isNull);
  });

  group('JobChangeDetector', () {
    final before = _job();
    final base = before.toDraft();

    test('creation message names the prosthetist', () {
      final entry = JobChangeDetector.created(base, _names);
      expect(entry.eventType, HistoryEventType.created);
      expect(entry.message, 'Dossier créé et affecté à Amine');
    });

    final cases = <String, (JobDraft, HistoryEventType, String)>{
      'status': (
        JobDraft(
          dossierNumber: base.dossierNumber,
          patientReference: base.patientReference,
          practitionerId: base.practitionerId,
          prosthetistId: base.prosthetistId,
          upper: base.upper,
          status: JobStatus.inProgress,
          receivedDate: base.receivedDate,
          expectedDeliveryDate: base.expectedDeliveryDate,
        ),
        HistoryEventType.statusChanged,
        'Statut : Reçu → En cours',
      ),
    };
    JobDraft edit({
      String? number,
      String? patient,
      String? practitioner,
      String? prosthetist,
      ArchProsthesis? upper,
      LocalDate? received,
      LocalDate? expected,
      bool? rework,
      String? reason,
    }) => JobDraft(
      dossierNumber: number ?? base.dossierNumber,
      patientReference: patient ?? base.patientReference,
      practitionerId: practitioner ?? base.practitionerId,
      prosthetistId: prosthetist ?? base.prosthetistId,
      upper: upper ?? base.upper,
      status: base.status,
      receivedDate: received ?? base.receivedDate,
      expectedDeliveryDate: expected ?? base.expectedDeliveryDate,
      needsRework: rework ?? base.needsRework,
      reworkReason: reason,
    );
    cases.addAll({
      'number': (
        edit(number: 'PPA-0100'),
        HistoryEventType.numberChanged,
        'N° de dossier : PPA-0001 → PPA-0100',
      ),
      'patient': (
        edit(patient: 'CD'),
        HistoryEventType.patientChanged,
        'Patient : AB → CD',
      ),
      'prosthetist': (
        edit(prosthetist: 'a2'),
        HistoryEventType.prosthetistChanged,
        'Prothésiste : Amine → Karim',
      ),
      'practitioner': (
        edit(practitioner: 'p2'),
        HistoryEventType.practitionerChanged,
        'Praticien : Dr Benali → Dr Zidane',
      ),
      'rework with reason': (
        edit(rework: true, reason: 'Teinte'),
        HistoryEventType.reworkFlagged,
        'Marqué à refaire : Teinte',
      ),
      'rework without reason': (
        edit(rework: true),
        HistoryEventType.reworkFlagged,
        'Marqué à refaire : sans motif',
      ),
      'prosthesis': (
        edit(
          upper: const ArchProsthesis(
            typeId: 't1',
            typeLabel: 'PPA résine',
            teethCount: 4,
          ),
        ),
        HistoryEventType.prosthesisChanged,
        'Prothèse : Sup : PPA résine (3 dents) → Sup : PPA résine (4 dents)',
      ),
      'reception date': (
        edit(received: LocalDate(2027, 1, 2)),
        HistoryEventType.receivedDateChanged,
        'Date de réception : 01/01/2027 → 02/01/2027',
      ),
      'delivery date': (
        edit(expected: LocalDate(2027, 1, 15)),
        HistoryEventType.deliveryDateChanged,
        'Date prévue : 08/01/2027 → 15/01/2027',
      ),
    });

    for (final MapEntry(key: name, value: (draft, type, message))
        in cases.entries) {
      test('one entry for $name', () {
        final entries = JobChangeDetector.changes(before, draft, _names);
        expect(entries, hasLength(1));
        expect(entries.single.eventType, type);
        expect(entries.single.message, message);
      });
    }

    test('clearing rework and changing the reason while flagged', () {
      final flagged = Job(
        id: before.id,
        dossierNumber: before.dossierNumber,
        patientReference: before.patientReference,
        practitionerId: before.practitionerId,
        prosthetistId: before.prosthetistId,
        upper: before.upper,
        status: before.status,
        receivedDate: before.receivedDate,
        expectedDeliveryDate: before.expectedDeliveryDate,
        needsRework: true,
        reworkReason: 'Teinte',
        createdAt: before.createdAt,
        updatedAt: before.updatedAt,
      );
      expect(
        JobChangeDetector.changes(
          flagged,
          edit(rework: false),
          _names,
        ).single.message,
        'Reprise annulée',
      );
      expect(
        JobChangeDetector.changes(
          flagged,
          edit(rework: true, reason: 'Fracture'),
          _names,
        ).single.message,
        'Motif de la reprise : Teinte → Fracture',
      );
    });

    test(
      'several changes give several entries; none gives "Dossier modifié"',
      () {
        final entries = JobChangeDetector.changes(
          before,
          edit(prosthetist: 'a2', expected: LocalDate(2027, 1, 20)),
          _names,
        );
        expect(entries.map((e) => e.eventType), [
          HistoryEventType.prosthetistChanged,
          HistoryEventType.deliveryDateChanged,
        ]);
        final none = JobChangeDetector.changes(before, base, _names);
        expect(none.single.eventType, HistoryEventType.updated);
        expect(none.single.message, 'Dossier modifié');
      },
    );
  });
}
