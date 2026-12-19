import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';

import '../../../../core/utils/local_date.dart';

/// Reads every sheet of an `.xlsx` with the `excel` package: date cells
/// become `YYYY-MM-DD`, booleans "Oui"/"Non" (prototype `readXlsx`,
/// L547–566). The package ignores the 1904 date system, so it is read
/// from `xl/workbook.xml` and corrected here.
abstract final class XlsxReader {
  /// Days between the 1900 and 1904 date systems.
  static const int _days1904 = 1462;

  static List<List<List<String>>> read(Uint8List bytes) {
    final excel = Excel.decodeBytes(bytes);
    final shift = _uses1904(bytes) ? _days1904 : 0;
    return [
      for (final sheet in excel.tables.values)
        [
          for (final row in sheet.rows)
            [for (final cell in row) _text(cell?.value, shift)],
        ],
    ];
  }

  static bool _uses1904(Uint8List bytes) {
    final workbook = ZipDecoder()
        .decodeBytes(bytes)
        .findFile('xl/workbook.xml');
    if (workbook == null) {
      return false;
    }
    final xml = utf8.decode(
      workbook.content as List<int>,
      allowMalformed: true,
    );
    return RegExp(r'date1904\s*=\s*"(1|true)"').hasMatch(xml);
  }

  static String _text(CellValue? value, int shift) => switch (value) {
    null => '',
    TextCellValue(:final value) => value.toString(),
    IntCellValue(:final value) => '$value',
    DoubleCellValue(:final value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value',
    BoolCellValue(:final value) => value ? 'Oui' : 'Non',
    DateCellValue(:final year, :final month, :final day) => _date(
      year,
      month,
      day,
      shift,
    ),
    DateTimeCellValue(:final year, :final month, :final day) => _date(
      year,
      month,
      day,
      shift,
    ),
    TimeCellValue() => value.toString(),
    FormulaCellValue() => '',
  };

  static String _date(int year, int month, int day, int shift) =>
      LocalDate(year, month, day).addDays(shift).toIsoString();
}
