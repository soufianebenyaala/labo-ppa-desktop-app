import 'dart:typed_data';

import '../../../../core/errors/failures.dart';
import 'csv_reader.dart';
import 'xlsx_reader.dart';

/// Chooses the reader from the file's first bytes (prototype
/// `importFile`, L657–666).
abstract final class SpreadsheetReader {
  /// Sheets of rows of cells. Throws [ImportFormatFailure] for old `.xls`
  /// or password-protected files (OLE header) and unreadable files.
  static List<List<List<String>>> read(Uint8List bytes) {
    if (bytes.length >= 2 && bytes[0] == 0xD0 && bytes[1] == 0xCF) {
      throw const ImportFormatFailure(
        'OLE file (.xls or protected)',
        problem: ImportProblem.oldOrProtected,
      );
    }
    try {
      if (bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B) {
        return XlsxReader.read(bytes);
      }
      return [CsvReader.read(bytes)];
    } on Object catch (error) {
      throw ImportFormatFailure('Unreadable spreadsheet: $error', cause: error);
    }
  }
}
