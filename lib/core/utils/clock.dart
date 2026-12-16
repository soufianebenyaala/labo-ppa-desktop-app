/// Source of the current time, injectable so that "today" can be fixed in
/// tests (overdue rules, default dates).
abstract interface class Clock {
  /// Current local date and time of the computer.
  DateTime now();
}

/// Real clock based on the computer's local time.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// Clock that always returns [fixed]. Intended for tests.
final class FixedClock implements Clock {
  const FixedClock(this.fixed);

  final DateTime fixed;

  @override
  DateTime now() => fixed;
}
