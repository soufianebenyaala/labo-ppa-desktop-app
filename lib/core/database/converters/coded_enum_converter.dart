import 'package:drift/drift.dart';

import '../../utils/coded_enum.dart';

/// Stores a [CodedEnum] as its stable text code (never its index or name).
class CodedEnumConverter<T extends CodedEnum> extends TypeConverter<T, String> {
  const CodedEnumConverter(this.values);

  final List<T> values;

  @override
  T fromSql(String fromDb) => enumFromCode(values, fromDb);

  @override
  String toSql(T value) => value.code;
}
