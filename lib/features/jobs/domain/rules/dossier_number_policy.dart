/// Automatic dossier numbers `PPA-NNNN` (prototype L162–163, L358).
abstract final class DossierNumberPolicy {
  static const String prefix = 'PPA-';
  static final RegExp _pattern = RegExp(
    r'^PPA-(\d{1,9})$',
    caseSensitive: false,
  );

  /// `PPA-` followed by at least 4 digits (`PPA-0007`, `PPA-10000`).
  static String format(int sequence) =>
      '$prefix${sequence.toString().padLeft(4, '0')}';

  /// Numeric suffix of a `PPA-<digits>` number, or `null` for any other
  /// (manual) number.
  static int? sequenceOf(String dossierNumber) {
    final match = _pattern.firstMatch(dossierNumber.trim());
    return match == null ? null : int.parse(match.group(1)!);
  }

  /// Next sequence: the stored counter, unless an existing `PPA-` number is
  /// already at or above it.
  static int nextSequence(int counter, Iterable<String> existingNumbers) {
    var highest = 0;
    for (final number in existingNumbers) {
      final sequence = sequenceOf(number);
      if (sequence != null && sequence > highest) {
        highest = sequence;
      }
    }
    final next = highest + 1;
    return counter > next ? counter : next;
  }
}
