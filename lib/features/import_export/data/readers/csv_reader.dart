import 'dart:convert';
import 'dart:typed_data';

/// Port of the prototype's `readCsv` (L567–576): UTF-8, or Windows-1252
/// when the bytes are not valid UTF-8; BOM removed; separator detected on
/// the first line among `;`, tab and `,`; double-quoted fields.
abstract final class CsvReader {
  /// One sheet: rows of cells.
  static List<List<String>> read(Uint8List bytes) {
    var text = decode(bytes);
    if (text.startsWith('\uFEFF')) {
      text = text.substring(1);
    }
    final firstLine = text.split(RegExp(r'\r?\n')).first;
    final separator = _detectSeparator(firstLine);
    final rows = <List<String>>[
      [''],
    ];
    var quoted = false;
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      final row = rows.last;
      final k = row.length - 1;
      if (quoted) {
        if (c == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            row[k] += '"';
            i++;
          } else {
            quoted = false;
          }
        } else {
          row[k] += c;
        }
      } else if (c == '"' && row[k].isEmpty) {
        quoted = true;
      } else if (c == separator) {
        row.add('');
      } else if (c == '\n') {
        rows.add(['']);
      } else if (c != '\r') {
        row[k] += c;
      }
    }
    return rows;
  }

  static String decode(Uint8List bytes) {
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return _decodeWindows1252(bytes);
    }
  }

  /// Most frequent of `;`, tab, `,` on [line]; ties keep that order.
  static String _detectSeparator(String line) {
    var best = ';';
    var bestCount = -1;
    for (final candidate in const [';', '\t', ',']) {
      final count = candidate.allMatches(line).length;
      if (count > bestCount) {
        best = candidate;
        bestCount = count;
      }
    }
    return best;
  }

  static String _decodeWindows1252(Uint8List bytes) {
    final buffer = StringBuffer();
    for (final b in bytes) {
      buffer.writeCharCode(b >= 0x80 && b <= 0x9F ? _cp1252[b - 0x80] : b);
    }
    return buffer.toString();
  }

  /// Windows-1252 characters for bytes 0x80–0x9F (undefined bytes keep
  /// their Latin-1 code).
  static const List<int> _cp1252 = [
    0x20AC, 0x81, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, //
    0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0x8D, 0x017D, 0x8F, //
    0x90, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, //
    0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x9D, 0x017E, 0x0178, //
  ];
}
