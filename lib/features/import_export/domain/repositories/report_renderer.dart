import 'dart:typed_data';

import '../entities/report_data.dart';

/// Turns report data into files: Excel workbook, PDF, import template.
abstract interface class ReportRenderer {
  Future<Uint8List> excel(ReportData data);

  Future<Uint8List> pdf(ReportData data);

  Future<Uint8List> importTemplate();
}
