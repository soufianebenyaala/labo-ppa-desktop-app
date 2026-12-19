import 'package:equatable/equatable.dart';

import 'import_column.dart';

/// One data row of the sheet; [line] is its 1-based line in the file.
final class ImportRow extends Equatable {
  const ImportRow({required this.cells, required this.line});

  final List<String> cells;
  final int line;

  @override
  List<Object?> get props => [cells, line];
}

/// The table found in a file: which column holds what, the headers that
/// were not recognised, and the data rows below the header row.
final class ImportTable extends Equatable {
  const ImportTable({
    required this.columns,
    required this.unknownHeaders,
    required this.rows,
  });

  final Map<ImportColumn, int> columns;
  final List<String> unknownHeaders;
  final List<ImportRow> rows;

  /// Trimmed value of [column] in [row], `''` when absent.
  String valueOf(ImportRow row, ImportColumn column) {
    final index = columns[column];
    if (index == null || index >= row.cells.length) {
      return '';
    }
    return row.cells[index].trim();
  }

  @override
  List<Object?> get props => [columns, unknownHeaders, rows];
}
