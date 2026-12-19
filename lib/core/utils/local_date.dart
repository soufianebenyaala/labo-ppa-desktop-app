import 'clock.dart';

/// A calendar date without time or time zone (e.g. reception date).
///
/// Stored as ISO 8601 `YYYY-MM-DD` text, so a date never shifts when the
/// computer's time zone or daylight saving time changes (ADR-005).
final class LocalDate implements Comparable<LocalDate> {
  /// Creates a date. Throws [ArgumentError] if it does not exist
  /// (e.g. 31 February).
  factory LocalDate(int year, int month, int day) {
    final utc = DateTime.utc(year, month, day);
    if (utc.year != year || utc.month != month || utc.day != day) {
      throw ArgumentError('Invalid date: $year-$month-$day');
    }
    return LocalDate._(year, month, day);
  }

  const LocalDate._(this.year, this.month, this.day);

  /// Calendar date of [dateTime] as seen on the computer (local time).
  factory LocalDate.fromDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    return LocalDate._(local.year, local.month, local.day);
  }

  /// Today's date according to [clock] (local time, as in the prototype).
  factory LocalDate.today(Clock clock) => LocalDate.fromDateTime(clock.now());

  /// Parses strict `YYYY-MM-DD`. Throws [FormatException] otherwise.
  factory LocalDate.parse(String value) {
    final match = _isoPattern.firstMatch(value);
    if (match == null) {
      throw FormatException('Expected YYYY-MM-DD', value);
    }
    try {
      return LocalDate(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
      );
    } on ArgumentError {
      throw FormatException('Date does not exist', value);
    }
  }

  /// Like [LocalDate.parse] but returns `null` for invalid input.
  static LocalDate? tryParse(String value) {
    try {
      return LocalDate.parse(value);
    } on FormatException {
      return null;
    }
  }

  static final RegExp _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final int year;
  final int month;
  final int day;

  /// Date [days] later (or earlier when negative).
  LocalDate addDays(int days) {
    final shifted = DateTime.utc(year, month, day + days);
    return LocalDate._(shifted.year, shifted.month, shifted.day);
  }

  bool isBefore(LocalDate other) => compareTo(other) < 0;

  bool isAfter(LocalDate other) => compareTo(other) > 0;

  /// Midnight UTC of this date, for calculations only.
  DateTime toUtcDateTime() => DateTime.utc(year, month, day);

  /// Start of this day in the computer's local time zone.
  DateTime toLocalMidnight() => DateTime(year, month, day);

  /// `YYYY-MM-DD`.
  String toIsoString() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoString();
}
