import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../constants/app_constants.dart';
import 'local_date.dart';

/// Loads French date symbols. Call once at startup (and in tests).
Future<void> initializeAppDateFormatting() async {
  await initializeDateFormatting(AppConstants.localeName);
  Intl.defaultLocale = AppConstants.localeName;
}

/// `dd/MM/yyyy`, as in the prototype (e.g. 05/01/2027).
String formatDate(DateTime date) =>
    DateFormat('dd/MM/yyyy', AppConstants.localeName).format(date);

/// `dd/MM/yyyy HH:mm` in local time, used for history entries.
String formatDateTime(DateTime dateTime) => DateFormat(
  'dd/MM/yyyy HH:mm',
  AppConstants.localeName,
).format(dateTime.toLocal());

/// `dd/MM/yyyy` for a calendar date.
String formatLocalDate(LocalDate date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/'
    '${date.year.toString().padLeft(4, '0')}';

/// File size in French units, e.g. "1,2 Mo".
String formatFileSize(int bytes) {
  const units = ['octets', 'Ko', 'Mo', 'Go'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  if (unit == 0) {
    return '$bytes ${units[0]}';
  }
  final text = NumberFormat('0.#', 'fr_FR').format(value);
  return '$text ${units[unit]}';
}
