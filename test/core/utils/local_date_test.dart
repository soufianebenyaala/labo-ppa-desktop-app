import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/local_date.dart';

void main() {
  group('LocalDate', () {
    test('parses strict YYYY-MM-DD', () {
      expect(LocalDate.parse('2027-01-05'), LocalDate(2027, 1, 5));
    });

    test('rejects other formats and impossible dates', () {
      for (final value in [
        '05/01/2027',
        '2027-1-5',
        '2027-02-30',
        '2027-13-01',
        '2027-01-05T10:00',
        '',
      ]) {
        expect(
          () => LocalDate.parse(value),
          throwsFormatException,
          reason: value,
        );
        expect(LocalDate.tryParse(value), isNull, reason: value);
      }
      expect(() => LocalDate(2027, 2, 29), throwsArgumentError);
      expect(LocalDate(2028, 2, 29).toIsoString(), '2028-02-29');
    });

    test('adds days across months, years and leap days', () {
      expect(LocalDate(2027, 1, 28).addDays(7), LocalDate(2027, 2, 4));
      expect(LocalDate(2026, 12, 29).addDays(7), LocalDate(2027, 1, 5));
      expect(LocalDate(2028, 2, 25).addDays(7), LocalDate(2028, 3, 3));
      expect(LocalDate(2027, 1, 5).addDays(-6), LocalDate(2026, 12, 30));
    });

    test('compares chronologically', () {
      final a = LocalDate(2027, 1, 5);
      final b = LocalDate(2027, 1, 12);

      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a.isBefore(a), isFalse);
      expect([b, a]..sort(), [a, b]);
    });

    test("today is the computer's local calendar date", () {
      final clock = FixedClock(DateTime(2027, 1, 5, 23, 59));

      expect(LocalDate.today(clock), LocalDate(2027, 1, 5));
    });

    test('pads ISO output and supports equality in sets', () {
      expect(LocalDate(987, 3, 4).toIsoString(), '0987-03-04');
      expect({LocalDate(2027, 1, 5), LocalDate(2027, 1, 5)}, hasLength(1));
    });
  });
}
