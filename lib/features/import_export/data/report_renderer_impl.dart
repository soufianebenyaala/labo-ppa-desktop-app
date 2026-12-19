import 'package:flutter/services.dart';

import '../domain/entities/report_data.dart';
import '../domain/repositories/report_renderer.dart';
import 'excel_exporter.dart';
import 'pdf_report_builder.dart';

final class ReportRendererImpl implements ReportRenderer {
  ReportRendererImpl(this._bundle);

  final AssetBundle _bundle;
  PdfFonts? _fonts;

  @override
  Future<Uint8List> excel(ReportData data) async => ExcelExporter.export(data);

  @override
  Future<Uint8List> pdf(ReportData data) async =>
      PdfReportBuilder.build(data, _fonts ??= await PdfFonts.load(_bundle));

  @override
  Future<Uint8List> importTemplate() async => ExcelExporter.template();
}
