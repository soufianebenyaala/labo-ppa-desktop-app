import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/utils/local_date.dart';
import 'package:labo_ppa/features/import_export/data/readers/csv_reader.dart';
import 'package:labo_ppa/features/import_export/data/readers/spreadsheet_reader.dart';
import 'package:labo_ppa/features/import_export/data/readers/xlsx_reader.dart';
import 'package:labo_ppa/features/import_export/domain/entities/import_column.dart';
import 'package:labo_ppa/features/import_export/domain/rules/header_detector.dart';
import 'package:labo_ppa/features/import_export/domain/rules/import_value_parser.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_status.dart';

void main() {
  group('CsvReader', () {
    test('UTF-8 with BOM, semicolons and quoted fields', () {
      final bytes = Uint8List.fromList(
        utf8.encode(
          '\uFEFFN°;Patient;Motif\r\n1;"Durand; Élise";"dit ""oui"""\r\n',
        ),
      );
      expect(CsvReader.read(bytes), [
        ['N°', 'Patient', 'Motif'],
        ['1', 'Durand; Élise', 'dit "oui"'],
        [''],
      ]);
    });

    test('Windows-1252 fallback and comma or tab separators', () {
      // "Prothésiste,Patient\nRené,Œ" in Windows-1252.
      final cp1252 = Uint8List.fromList([
        ...'Proth'.codeUnits, 0xE9, ...'siste,Patient\nRen'.codeUnits, 0xE9,
        ...',x'.codeUnits, 0x8C, //
      ]);
      expect(CsvReader.read(cp1252), [
        ['Prothésiste', 'Patient'],
        ['René', 'xŒ'],
      ]);
      final tabs = Uint8List.fromList(utf8.encode('a\tb\n1\t2'));
      expect(CsvReader.read(tabs), [
        ['a', 'b'],
        ['1', '2'],
      ]);
    });
  });

  group('XlsxReader', () {
    test('reads text, numbers, dates and booleans from every sheet', () {
      final excel = Excel.createExcel();
      final sheet = excel['Dossiers'];
      sheet.appendRow([
        TextCellValue('Patient'),
        TextCellValue('Reçu le'),
        TextCellValue('Dents'),
        TextCellValue('À refaire'),
      ]);
      sheet.appendRow([
        TextCellValue('Durand'),
        const DateCellValue(year: 2027, month: 2, day: 3),
        const IntCellValue(4),
        const BoolCellValue(true),
      ]);
      final bytes = Uint8List.fromList(excel.encode()!);
      final sheets = XlsxReader.read(bytes);
      final rows = sheets.firstWhere(
        (s) => s.isNotEmpty && s[0].contains('Patient'),
      );
      expect(rows[1], ['Durand', '2027-02-03', '4', 'Oui']);
    });

    test(
      'old .xls / protected files are refused with the prototype reason',
      () {
        expect(
          () => SpreadsheetReader.read(
            Uint8List.fromList([0xD0, 0xCF, 0x11, 0xE0]),
          ),
          throwsA(
            isA<ImportFormatFailure>().having(
              (f) => f.problem,
              'problem',
              ImportProblem.oldOrProtected,
            ),
          ),
        );
        expect(
          () => SpreadsheetReader.read(Uint8List.fromList([0x50, 0x4B, 1, 2])),
          throwsA(isA<ImportFormatFailure>()),
        );
      },
    );
  });

  group('HeaderDetector', () {
    test('picks the row with Patient and the most known headers', () {
      final table = HeaderDetector.find([
        [
          ['Liste des travaux'],
          ['Patient', 'Divers'],
          [
            'N° de dossier',
            'Nom du patient',
            'Prénom',
            'Docteur',
            'Couleur',
            'Historique',
          ],
          ['A1', 'Durand', 'Élise', 'Dr B', 'bleu'],
        ],
      ])!;
      expect(table.columns, {
        ImportColumn.number: 0,
        ImportColumn.patient: 1,
        ImportColumn.firstName: 2,
        ImportColumn.practitioner: 3,
      });
      expect(table.unknownHeaders, ['Couleur']);
      expect(table.rows.single.line, 4);
      expect(table.valueOf(table.rows.single, ImportColumn.patient), 'Durand');
    });

    test('null without a Patient column', () {
      expect(
        HeaderDetector.find([
          [
            ['N°', 'Statut'],
          ],
        ]),
        isNull,
      );
    });
  });

  group('ImportValueParser', () {
    test('dates', () {
      expect(ImportValueParser.date('2027-02-03'), LocalDate(2027, 2, 3));
      expect(ImportValueParser.date('3/2/2027'), LocalDate(2027, 2, 3));
      expect(ImportValueParser.date('03-02-27'), LocalDate(2027, 2, 3));
      expect(ImportValueParser.date('46421'), LocalDate(2027, 2, 3));
      expect(ImportValueParser.date('31/02/2027'), isNull);
      expect(ImportValueParser.date('demain'), isNull);
      expect(
        ImportValueParser.excelSerialToDate(44959, date1904: true),
        LocalDate(2027, 2, 3),
      );
    });

    test('status, types, teeth, rework', () {
      expect(ImportValueParser.status('Reçue'), JobStatus.received);
      expect(ImportValueParser.status('essayage'), JobStatus.inProgress);
      expect(ImportValueParser.status('LIVRÉ'), JobStatus.completed);
      expect(ImportValueParser.status('perdu'), isNull);
      expect(ImportValueParser.meansNoType('Néant'), isTrue);
      expect(ImportValueParser.meansNoType('Aucune'), isTrue);
      expect(ImportValueParser.meansNoType('Rebasage'), isFalse);
      expect(ImportValueParser.teeth('4'), 4);
      expect(ImportValueParser.teeth('4,0'), 4);
      expect(ImportValueParser.teeth('17'), isNull);
      expect(ImportValueParser.teeth('2.5'), isNull);
      expect(ImportValueParser.rework('X'), isTrue);
      expect(ImportValueParser.rework('À refaire'), isTrue);
      expect(ImportValueParser.rework('non'), isFalse);
      expect(ImportValueParser.rework(''), isNull);
    });
  });
}
