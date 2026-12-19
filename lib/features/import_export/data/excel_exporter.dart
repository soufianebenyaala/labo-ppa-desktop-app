import 'dart:typed_data';

import 'package:excel/excel.dart';

import '../../../core/utils/local_date.dart';
import '../../history/domain/entities/history_entry.dart';
import '../../jobs/domain/entities/job_status.dart';
import '../../jobs/domain/entities/job_status_labels.dart';
import '../../jobs/domain/rules/overdue_rule.dart';
import '../domain/entities/report_data.dart';
import '../domain/rules/report_texts.dart';

/// Builds the `.xlsx` export and the import template (prototype
/// `exportXlsx` and `XCOLS`, L470–518): title in row 1, summary in row 2,
/// column titles in row 4, one dossier per row from row 5. The column
/// titles are recognised by the import, so an export can be re-imported.
abstract final class ExcelExporter {
  /// Prototype `XCOLS`: title and width.
  static const List<(String, double)> columns = [
    ('N°', 12),
    ('Patient', 22),
    ('Praticien', 22),
    ('Prothésiste', 20),
    ('Prothèse supérieure', 24),
    ('Dents sup.', 12),
    ('Prothèse inférieure', 24),
    ('Dents inf.', 12),
    ('Statut', 13),
    ('Reçu le', 13),
    ('Livraison prévue', 18),
    ('À refaire', 12),
    ('Motif de la reprise', 34),
  ];
  static const int _practitionerColumn = 2;
  static const int headerRow = 3; // 0-based: row 4 in Excel

  static Uint8List export(ReportData data) {
    final excel = Excel.createExcel();
    final single = data.scope.isSinglePractitioner;
    final cols = [
      for (final (i, c) in columns.indexed)
        if (!single || i != _practitionerColumn) c,
    ];
    final sheet = _sheet(
      excel,
      'Dossiers',
      ReportTexts.title(data),
      ReportTexts.subtitle(data),
      cols,
    );
    for (final (r, item) in data.items.indexed) {
      final j = item.job;
      final late = OverdueRule.isOverdue(j, data.today);
      final values = <(CellValue?, CellStyle)>[
        (TextCellValue(j.dossierNumber), _bold),
        (TextCellValue(j.patientReference), _bold),
        if (!single) (_text(item.practitionerName), _txt),
        (_text(item.prosthetistName), _txt),
        (_text(j.upper.typeLabel), _txt),
        (
          j.upper.teethCount > 0 ? IntCellValue(j.upper.teethCount) : null,
          _ctr,
        ),
        (_text(j.lower.typeLabel), _txt),
        (
          j.lower.teethCount > 0 ? IntCellValue(j.lower.teethCount) : null,
          _ctr,
        ),
        (TextCellValue(j.status.label), _statusStyle(j.status)),
        (_date(j.receivedDate), _dateStyle),
        (_date(j.expectedDeliveryDate), late ? _lateStyle : _dateStyle),
        (
          TextCellValue(j.needsRework ? 'Oui' : 'Non'),
          j.needsRework ? _red : _ctr,
        ),
        (_text(j.reworkReason), _txt),
      ];
      for (final (c, (value, style)) in values.indexed) {
        sheet.updateCell(
          CellIndex.indexByColumnRow(
            columnIndex: c,
            rowIndex: headerRow + 1 + r,
          ),
          value,
          cellStyle: style,
        );
      }
    }
    if (!single) {
      _historySheet(excel, data);
    }
    excel.setDefaultSheet('Dossiers');
    return Uint8List.fromList(excel.encode()!);
  }

  /// Empty template: "Remplissez une ligne par dossier à partir de la
  /// ligne 5".
  static Uint8List template() {
    final excel = Excel.createExcel();
    _sheet(
      excel,
      'Dossiers',
      'Modèle d’import – Laboratoire PPA',
      'Remplissez une ligne par dossier à partir de la ligne 5. Seule la '
          'colonne Patient est obligatoire.',
      columns,
    );
    return Uint8List.fromList(excel.encode()!);
  }

  static void _historySheet(Excel excel, ReportData data) {
    final sheet = _sheet(
      excel,
      'Historique',
      'Historique des dossiers',
      'Toutes les modifications, dossier par dossier',
      const [
        ('N°', 12),
        ('Patient', 22),
        ('Quand', 18),
        ('Par', 24),
        ('Modification', 70),
      ],
    );
    var row = headerRow + 1;
    for (final item in data.items) {
      final entries = data.history[item.job.id] ?? const <HistoryEntry>[];
      for (final e in entries) {
        final local = e.occurredAt.toLocal();
        final values = <(CellValue, CellStyle)>[
          (TextCellValue(item.job.dossierNumber), _bold),
          (TextCellValue(item.job.patientReference), _txt),
          (
            TextCellValue(
              '${ReportTexts.formatDay(LocalDate.fromDateTime(local))} '
              '${local.hour.toString().padLeft(2, '0')}:'
              '${local.minute.toString().padLeft(2, '0')}',
            ),
            _ctr,
          ),
          (TextCellValue(e.actorName), _txt),
          (TextCellValue(e.message), _txt),
        ];
        for (final (c, (value, style)) in values.indexed) {
          sheet.updateCell(
            CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row),
            value,
            cellStyle: style,
          );
        }
        row++;
      }
    }
  }

  static Sheet _sheet(
    Excel excel,
    String name,
    String title,
    String subtitle,
    List<(String, double)> cols,
  ) {
    final first = excel.getDefaultSheet();
    if (first != null && first != name && !excel.tables.containsKey(name)) {
      excel.rename(first, name);
    }
    final sheet = excel[name];
    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0),
      TextCellValue(title),
      cellStyle: CellStyle(bold: true, fontSize: 16, fontColorHex: _teal),
    );
    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1),
      TextCellValue(subtitle),
      cellStyle: CellStyle(italic: true, fontColorHex: _muted),
    );
    for (final (i, (label, width)) in cols.indexed) {
      sheet
        ..updateCell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: headerRow),
          TextCellValue(label),
          cellStyle: CellStyle(
            bold: true,
            fontColorHex: ExcelColor.white,
            backgroundColorHex: _teal,
            horizontalAlign: HorizontalAlign.Center,
          ),
        )
        ..setColumnWidth(i, width);
    }
    return sheet;
  }

  static CellValue? _text(String? value) =>
      value == null || value.isEmpty ? null : TextCellValue(value);

  static CellValue _date(LocalDate d) =>
      DateCellValue(year: d.year, month: d.month, day: d.day);

  static CellStyle _statusStyle(JobStatus status) => switch (status) {
    JobStatus.received => CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#F8ECD2'),
      fontColorHex: ExcelColor.fromHexString('#A96A07'),
      horizontalAlign: HorizontalAlign.Center,
    ),
    JobStatus.inProgress => CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#DCEDF1'),
      fontColorHex: _teal,
      horizontalAlign: HorizontalAlign.Center,
    ),
    JobStatus.completed => CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#DFF0E5'),
      fontColorHex: ExcelColor.fromHexString('#2F7D4F'),
      horizontalAlign: HorizontalAlign.Center,
    ),
  };

  static final ExcelColor _teal = ExcelColor.fromHexString('#0F5C6E');
  static final ExcelColor _muted = ExcelColor.fromHexString('#5D6B75');
  static final ExcelColor _redColor = ExcelColor.fromHexString('#C2412D');
  static final CellStyle _txt = CellStyle();
  static final CellStyle _bold = CellStyle(bold: true);
  static final CellStyle _ctr = CellStyle(
    horizontalAlign: HorizontalAlign.Center,
  );
  static final CellStyle _red = CellStyle(
    bold: true,
    fontColorHex: _redColor,
    horizontalAlign: HorizontalAlign.Center,
  );
  static const _dayFormat = CustomDateTimeNumFormat(formatCode: 'dd/mm/yyyy');
  static final CellStyle _dateStyle = CellStyle(
    numberFormat: _dayFormat,
    horizontalAlign: HorizontalAlign.Center,
  );
  static final CellStyle _lateStyle = CellStyle(
    numberFormat: _dayFormat,
    bold: true,
    fontColorHex: _redColor,
    horizontalAlign: HorizontalAlign.Center,
  );
}
