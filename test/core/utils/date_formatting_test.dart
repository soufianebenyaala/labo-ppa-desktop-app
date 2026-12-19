import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/date_formatting.dart';

void main() {
  setUpAll(initializeAppDateFormatting);

  test('formats dates as dd/MM/yyyy like the prototype', () {
    expect(formatDate(DateTime(2027, 1, 5)), '05/01/2027');
    expect(formatDate(DateTime(2026, 12, 31, 23, 59)), '31/12/2026');
  });

  test('formats local date and time for history entries', () {
    expect(formatDateTime(DateTime(2027, 3, 9, 7, 4)), '09/03/2027 07:04');
  });

  test('fixed clock returns the same instant', () {
    final clock = FixedClock(DateTime(2027, 1, 5, 9));

    expect(clock.now(), DateTime(2027, 1, 5, 9));
    expect(clock.now(), clock.now());
  });
}
