import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../jobs/domain/entities/arch_prosthesis.dart';
import '../../jobs/domain/entities/job_status_labels.dart';
import '../../jobs/domain/rules/overdue_rule.dart';
import '../domain/entities/report_data.dart';
import '../domain/rules/report_texts.dart';

/// Fonts embedded in PDF reports (the app's own font, so accents print
/// correctly without any download).
final class PdfFonts {
  const PdfFonts({required this.regular, required this.bold});

  final pw.Font regular;
  final pw.Font bold;

  static Future<PdfFonts> load(AssetBundle bundle) async => PdfFonts(
    regular: pw.Font.ttf(
      await bundle.load('assets/fonts/InstrumentSans-Regular.ttf'),
    ),
    bold: pw.Font.ttf(
      await bundle.load('assets/fonts/InstrumentSans-Bold.ttf'),
    ),
  );
}

/// A4 landscape report matching the prototype's print view (L520–523):
/// repeated column titles and page numbers.
abstract final class PdfReportBuilder {
  static const PdfColor _teal = PdfColor.fromInt(0xFF0F5C6E);
  static const PdfColor _red = PdfColor.fromInt(0xFFC2412D);
  static const PdfColor _muted = PdfColor.fromInt(0xFF5D6B75);
  static const PdfColor _stripe = PdfColor.fromInt(0xFFF3F6F7);

  static Future<Uint8List> build(ReportData data, PdfFonts fonts) {
    final single = data.scope.isSinglePractitioner;
    final doc = pw.Document(
      title: ReportTexts.fileBaseName(data.scope, data.today),
      creator: 'Labo PPA',
      theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
    );
    final headers = [
      'N°',
      'Patient',
      if (!single) 'Praticien',
      'Prothèse supérieure',
      'Prothèse inférieure',
      'Statut',
      'Reçu le',
      'Livraison prévue',
      'Remarque',
    ];
    final rows = [
      for (final item in data.items)
        () {
          final j = item.job;
          final late = OverdueRule.isOverdue(j, data.today);
          return <String>[
            j.dossierNumber,
            j.patientReference,
            if (!single) item.practitionerName ?? '',
            _arch(j.upper),
            _arch(j.lower),
            j.status.label,
            ReportTexts.formatDay(j.receivedDate),
            '${ReportTexts.formatDay(j.expectedDeliveryDate)}'
                '${late ? '\nen retard' : ''}',
            j.needsRework
                ? 'À refaire${j.reworkReason == null ? '' : '\n${j.reworkReason}'}'
                : '',
          ];
        }(),
    ];
    final lateColumn = headers.indexOf('Livraison prévue');
    final remarkColumn = headers.length - 1;
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 32),
        header: (context) => context.pageNumber == 1
            ? pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    ReportTexts.title(data),
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: _teal,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    ReportTexts.subtitle(data),
                    style: const pw.TextStyle(fontSize: 9, color: _muted),
                  ),
                  pw.SizedBox(height: 10),
                ],
              )
            : pw.SizedBox(),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Page ${context.pageNumber} / ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
        ),
        build: (context) => [
          if (rows.isEmpty)
            pw.Text('Aucun dossier.')
          else
            pw.TableHelper.fromTextArray(
              headers: headers,
              data: rows,
              headerStyle: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: _teal),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              oddRowDecoration: const pw.BoxDecoration(color: _stripe),
              cellAlignment: pw.Alignment.topLeft,
              headerAlignment: pw.Alignment.centerLeft,
              border: null,
              textStyleBuilder: (column, value, row) {
                final text = '$value';
                if ((column == lateColumn && text.contains('en retard')) ||
                    (column == remarkColumn && text.isNotEmpty)) {
                  return const pw.TextStyle(fontSize: 8.5, color: _red);
                }
                return null;
              },
            ),
        ],
      ),
    );
    return doc.save();
  }

  static String _arch(ArchProsthesis a) =>
      a.hasType ? '${a.typeLabel} (${a.teethCount} dents)' : '–';
}
