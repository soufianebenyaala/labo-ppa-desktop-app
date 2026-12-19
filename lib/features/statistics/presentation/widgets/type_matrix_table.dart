import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/statistics_report.dart';

/// "Prothésiste par type de prothèse" table; zero shown as "–".
class TypeMatrixTable extends StatelessWidget {
  const TypeMatrixTable({required this.matrix, super.key});

  final TypeMatrix matrix;

  @override
  Widget build(BuildContext context) {
    if (matrix.isEmpty) {
      return const Text(
        'Aucune donnée.',
        style: TextStyle(color: AppColors.muted),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 40,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 40,
        columns: [
          const DataColumn(label: Text('Prothésiste')),
          for (final t in matrix.types)
            DataColumn(label: Text(t), numeric: true),
        ],
        rows: [
          for (final (row, name) in matrix.prosthetists.indexed)
            DataRow(
              cells: [
                DataCell(
                  Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                for (final n in matrix.cells[row])
                  DataCell(Text(n == 0 ? '–' : '$n')),
              ],
            ),
        ],
      ),
    );
  }
}
