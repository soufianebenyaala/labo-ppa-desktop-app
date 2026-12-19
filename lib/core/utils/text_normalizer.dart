/// Text normalisation used to compare labels, names and dossier numbers,
/// ported from the prototype's `nrm()` and `pkN()` functions.
abstract final class TextNormalizer {
  static final RegExp _nonAlphanumeric = RegExp('[^a-z0-9]+');
  static final RegExp _titlePrefix = RegExp(r'^(dr|docteur|pr) ');

  /// Lowercase, accents removed, every run of other characters replaced by
  /// one space, trimmed. "PPA Métallique (châssis)" → "ppa metallique chassis".
  static String normalize(String? input) {
    if (input == null || input.isEmpty) {
      return '';
    }
    final buffer = StringBuffer();
    for (final rune in input.toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_foldedCharacters[char] ?? char);
    }
    return buffer.toString().replaceAll(_nonAlphanumeric, ' ').trim();
  }

  /// [normalize] without a leading title ("Dr", "Docteur", "Pr"), so that
  /// "Dr Hela Trabelsi" and "hela trabelsi" match (prototype `pkN`).
  static String normalizePersonName(String? input) =>
      normalize(input).replaceFirst(_titlePrefix, '');

  /// Whether [a] and [b] are the same after [normalize].
  static bool sameText(String? a, String? b) => normalize(a) == normalize(b);

  /// Lowercase accented Latin characters and their ASCII equivalents
  /// (Dart has no built-in Unicode decomposition).
  static const Map<String, String> _foldedCharacters = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'å': 'a',
    'ā': 'a',
    'ă': 'a',
    'ą': 'a',
    'æ': 'ae',
    'ç': 'c',
    'ć': 'c',
    'č': 'c',
    'ď': 'd',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ē': 'e',
    'ę': 'e',
    'ě': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ī': 'i',
    'ł': 'l',
    'ñ': 'n',
    'ń': 'n',
    'ň': 'n',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ø': 'o',
    'ō': 'o',
    'œ': 'oe',
    'ř': 'r',
    'ś': 's',
    'š': 's',
    'ß': 'ss',
    'ť': 't',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ū': 'u',
    'ů': 'u',
    'ý': 'y',
    'ÿ': 'y',
    'ź': 'z',
    'ż': 'z',
    'ž': 'z',
  };
}
