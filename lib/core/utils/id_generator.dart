import 'package:uuid/uuid.dart';

/// Creates identifiers for new records (UUID v4, ADR-004).
abstract interface class IdGenerator {
  String newId();
}

/// Random UUID v4 identifiers.
final class UuidIdGenerator implements IdGenerator {
  const UuidIdGenerator();

  static const Uuid _uuid = Uuid();

  @override
  String newId() => _uuid.v4();
}

/// Predictable identifiers (`prefix-1`, `prefix-2`, …) for tests.
final class SequentialIdGenerator implements IdGenerator {
  SequentialIdGenerator([this.prefix = 'id']);

  final String prefix;
  int _next = 1;

  @override
  String newId() => '$prefix-${_next++}';
}
