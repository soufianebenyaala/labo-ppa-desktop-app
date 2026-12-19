/// An enum value with a stable text code.
///
/// The code is what gets persisted (database, backups). It must never change
/// once released, even if the enum value is renamed or reordered.
abstract interface class CodedEnum {
  String get code;
}

/// Returns the value of [values] whose code is [code].
///
/// Throws a [FormatException] for an unknown code, so corrupted data is
/// reported instead of silently mapped to a default.
T enumFromCode<T extends CodedEnum>(List<T> values, String code) {
  for (final value in values) {
    if (value.code == code) {
      return value;
    }
  }
  throw FormatException('Unknown code "$code" for $T');
}
