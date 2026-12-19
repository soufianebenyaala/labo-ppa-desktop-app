import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/utils/local_date.dart';

/// File names and safe writing for backups (names from the prototype).
abstract final class BackupFiles {
  static final RegExp _dailyPattern = RegExp(
    r'^labo-ppa-copie-(\d{4}-\d{2}-\d{2})\.json$',
  );

  static String _stamp(DateTime local) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${LocalDate.fromDateTime(local).toIsoString()}-'
        '${two(local.hour)}${two(local.minute)}';
  }

  /// `sauvegarde-labo-ppa-2027-01-05-1702.json`
  static String manualName(DateTime local) =>
      'sauvegarde-labo-ppa-${_stamp(local)}.json';

  /// `labo-ppa-copie-2027-01-05.json` (one per day, prototype L199).
  static String dailyName(LocalDate day) =>
      'labo-ppa-copie-${day.toIsoString()}.json';

  /// `labo-ppa-avant-restauration-2027-01-05-1702.json` or `…-ajout-…`.
  static String safetyName({required bool merge, required DateTime local}) =>
      'labo-ppa-avant-${merge ? 'ajout' : 'restauration'}-${_stamp(local)}.json';

  /// `labo-ppa-avant-import-2027-01-05-1702.json`, written before an Excel
  /// import ("Annuler l'import" restores it).
  static String importSafetyName(DateTime local) =>
      'labo-ppa-avant-import-${_stamp(local)}.json';

  /// Writes through a temporary file then renames it, so a crash never
  /// leaves a half-written backup under the final name.
  static Future<File> writeAtomically(String path, String content) async {
    final target = File(path);
    await target.parent.create(recursive: true);
    final temp = File('$path.tmp');
    await temp.writeAsString(content, flush: true);
    return temp.rename(path);
  }

  /// Deletes daily copies older than [keepDays] days. Other files are never
  /// touched. Returns the deleted paths.
  static Future<List<String>> pruneDailyCopies(
    Directory folder, {
    required LocalDate today,
    required int keepDays,
  }) async {
    if (!folder.existsSync()) {
      return const [];
    }
    final oldest = today.addDays(-(keepDays - 1));
    final deleted = <String>[];
    await for (final entity in folder.list()) {
      if (entity is! File) {
        continue;
      }
      final match = _dailyPattern.firstMatch(p.basename(entity.path));
      final day = match == null ? null : LocalDate.tryParse(match.group(1)!);
      if (day != null && day.isBefore(oldest)) {
        await entity.delete();
        deleted.add(entity.path);
      }
    }
    return deleted;
  }
}
