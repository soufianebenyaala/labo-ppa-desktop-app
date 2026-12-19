import '../../../../core/utils/local_date.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../jobs/domain/entities/arch_prosthesis.dart';
import '../../../jobs/domain/entities/job_status.dart';

/// Cell parsing rules of the prototype's import (`pDate`, `plan`,
/// L577–625).
abstract final class ImportValueParser {
  static final RegExp _serial = RegExp(r'^\d{5}(\.\d+)?$');
  static final RegExp _isoLike = RegExp(
    r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})',
  );
  static final RegExp _dayFirst = RegExp(
    r'^(\d{1,2})[-/. ](\d{1,2})[-/. ](\d{4}|\d{2})(?!\d)',
  );
  static final RegExp _noType = RegExp(r'^(aucune?|non|neant)$');
  static final RegExp _yes = RegExp(r'^(oui|o|x|1|vrai|true|yes|a refaire)$');

  /// Excel serial (1900 system), `YYYY-MM-DD` (also `/` or `.`),
  /// `DD/MM/YYYY` or `DD-MM-YY` (→ 20YY). `null` when unreadable or not a
  /// real calendar date.
  static LocalDate? date(String input) {
    final text = input.trim();
    if (_serial.hasMatch(text)) {
      return excelSerialToDate(double.parse(text));
    }
    int year;
    int month;
    int day;
    final iso = _isoLike.firstMatch(text);
    final dayFirst = iso == null ? _dayFirst.firstMatch(text) : null;
    if (iso != null) {
      year = int.parse(iso.group(1)!);
      month = int.parse(iso.group(2)!);
      day = int.parse(iso.group(3)!);
    } else if (dayFirst != null) {
      day = int.parse(dayFirst.group(1)!);
      month = int.parse(dayFirst.group(2)!);
      final y = dayFirst.group(3)!;
      year = int.parse(y.length == 2 ? '20$y' : y);
    } else {
      return null;
    }
    final check = DateTime.utc(year, month, day);
    if (check.year != year || check.month != month || check.day != day) {
      return null;
    }
    return LocalDate(year, month, day);
  }

  /// Excel serial day number to a date; [date1904] for the Mac system.
  static LocalDate excelSerialToDate(double serial, {bool date1904 = false}) {
    final days = serial.floor() - (date1904 ? 24107 : 25569);
    return LocalDate.fromDateTime(DateTime.utc(1970).add(Duration(days: days)));
  }

  /// Reçu / En cours / Terminé, or `null` when unknown.
  static JobStatus? status(String input) {
    final s = TextNormalizer.normalize(input);
    if (RegExp(r'^(recue?|nouveau)$').hasMatch(s)) {
      return JobStatus.received;
    }
    if (RegExp(r'^(en cours|essayage)$').hasMatch(s)) {
      return JobStatus.inProgress;
    }
    if (RegExp(r'^(terminee?|livree?|fini)$').hasMatch(s)) {
      return JobStatus.completed;
    }
    return null;
  }

  /// "aucun", "aucune", "non", "néant" (or only punctuation) mean no type.
  static bool meansNoType(String input) {
    final s = TextNormalizer.normalize(input);
    return s.isEmpty || _noType.hasMatch(s);
  }

  /// Integer 0–16 (comma accepted as decimal separator), else `null`.
  static int? teeth(String input) {
    final value = num.tryParse(input.trim().replaceAll(',', '.'));
    if (value == null || value != value.roundToDouble()) {
      return null;
    }
    final n = value.toInt();
    return n >= 0 && n <= ArchProsthesis.maxTeeth ? n : null;
  }

  /// Rework flag: oui/o/x/1/vrai/true/yes/"à refaire" → true; any other
  /// non-empty value → false; empty → `null` (not given).
  static bool? rework(String input) {
    final s = TextNormalizer.normalize(input);
    if (s.isEmpty) {
      return null;
    }
    return _yes.hasMatch(s);
  }
}
