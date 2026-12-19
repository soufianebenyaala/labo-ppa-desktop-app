import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/converters/converters.dart';
import 'package:labo_ppa/core/utils/coded_enum.dart';
import 'package:labo_ppa/core/utils/local_date.dart';
import 'package:labo_ppa/features/history/domain/entities/history_event_type.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_status.dart';
import 'package:labo_ppa/features/team/domain/entities/team_role.dart';

void _expectUniqueCodes(List<CodedEnum> values) {
  final codes = values.map((v) => v.code).toList();
  expect(codes.toSet(), hasLength(codes.length));
  for (final code in codes) {
    expect(code, matches(RegExp(r'^[a-z_]+$')));
  }
}

void main() {
  group('CodedEnumConverter', () {
    test('round-trips every value through its code', () {
      for (final status in JobStatus.values) {
        expect(
          jobStatusConverter.fromSql(jobStatusConverter.toSql(status)),
          status,
        );
      }
      for (final role in TeamRole.values) {
        expect(teamRoleConverter.fromSql(teamRoleConverter.toSql(role)), role);
      }
      for (final type in HistoryEventType.values) {
        expect(
          historyEventTypeConverter.fromSql(
            historyEventTypeConverter.toSql(type),
          ),
          type,
        );
      }
    });

    test('persists stable codes, not enum names', () {
      expect(jobStatusConverter.toSql(JobStatus.inProgress), 'in_progress');
      expect(
        historyEventTypeConverter.toSql(HistoryEventType.mergedFromBackup),
        'merged_from_backup',
      );
    });

    test('rejects unknown codes instead of guessing', () {
      expect(() => jobStatusConverter.fromSql('Livré'), throwsFormatException);
    });

    test('codes are unique, lowercase snake case', () {
      _expectUniqueCodes(JobStatus.values);
      _expectUniqueCodes(TeamRole.values);
      _expectUniqueCodes(HistoryEventType.values);
    });
  });

  group('LocalDateConverter', () {
    const converter = LocalDateConverter();

    test('stores YYYY-MM-DD and reads it back', () {
      expect(converter.toSql(LocalDate(2027, 3, 9)), '2027-03-09');
      expect(converter.fromSql('2027-03-09'), LocalDate(2027, 3, 9));
    });

    test('rejects malformed stored values', () {
      expect(() => converter.fromSql('09/03/2027'), throwsFormatException);
    });
  });
}
