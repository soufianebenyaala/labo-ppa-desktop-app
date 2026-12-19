import '../../../../core/utils/text_normalizer.dart';
import '../entities/import_column.dart';
import '../entities/import_table.dart';

/// Finds the header row (prototype `findTable`, L588–592): among the first
/// 20 rows of every sheet, the row with a Patient column and the most
/// recognised headers. Returns `null` when no row has a Patient column.
abstract final class HeaderDetector {
  static const int scannedRows = 20;

  /// [sheets]: rows of cells per sheet, as read from the file.
  static ImportTable? find(List<List<List<String>>> sheets) {
    ImportTable? best;
    var bestCount = -1;
    for (final rows in sheets) {
      for (var r = 0; r < rows.length && r < scannedRows; r++) {
        final columns = <ImportColumn, int>{};
        final unknown = <String>[];
        final header = rows[r];
        for (var i = 0; i < header.length; i++) {
          final normalized = TextNormalizer.normalize(header[i]);
          if (normalized.isEmpty) {
            continue;
          }
          final column = ImportColumn.match(normalized);
          if (column != null && !columns.containsKey(column)) {
            columns[column] = i;
          } else if (normalized != 'historique') {
            unknown.add(header[i].trim());
          }
        }
        if (columns.containsKey(ImportColumn.patient) &&
            columns.length > bestCount) {
          bestCount = columns.length;
          best = ImportTable(
            columns: columns,
            unknownHeaders: unknown,
            rows: [
              for (var k = r + 1; k < rows.length; k++)
                ImportRow(cells: rows[k], line: k + 1),
            ],
          );
        }
      }
    }
    return best;
  }
}
