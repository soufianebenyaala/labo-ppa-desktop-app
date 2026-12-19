import 'package:equatable/equatable.dart';

import '../../../../core/utils/local_date.dart';

/// Preset periods of the statistics page (decision Q11: by reception date).
enum StatisticsPeriod { all, thisMonth, thisQuarter, thisYear, custom }

/// Which dossiers the statistics cover. [from] and [to] are inclusive
/// reception dates; `null` means no limit.
final class StatisticsQuery extends Equatable {
  const StatisticsQuery({
    this.period = StatisticsPeriod.all,
    this.from,
    this.to,
    this.includeArchived = false,
  });

  /// The preset [period] relative to [today] (custom keeps [from]/[to]).
  factory StatisticsQuery.preset(
    StatisticsPeriod period,
    LocalDate today, {
    bool includeArchived = false,
  }) {
    final (from, to) = switch (period) {
      StatisticsPeriod.all || StatisticsPeriod.custom => (null, null),
      StatisticsPeriod.thisMonth => (
        LocalDate(today.year, today.month, 1),
        _lastDayOfMonth(today.year, today.month),
      ),
      StatisticsPeriod.thisQuarter => (
        LocalDate(today.year, _quarterStart(today.month), 1),
        _lastDayOfMonth(today.year, _quarterStart(today.month) + 2),
      ),
      StatisticsPeriod.thisYear => (
        LocalDate(today.year, 1, 1),
        LocalDate(today.year, 12, 31),
      ),
    };
    return StatisticsQuery(
      period: period,
      from: from,
      to: to,
      includeArchived: includeArchived,
    );
  }

  final StatisticsPeriod period;
  final LocalDate? from;
  final LocalDate? to;
  final bool includeArchived;

  /// Whether a dossier received on [day] is in the range (bounds included).
  bool contains(LocalDate day) =>
      (from == null || !day.isBefore(from!)) &&
      (to == null || !day.isAfter(to!));

  StatisticsQuery copyWith({
    StatisticsPeriod? period,
    LocalDate? Function()? from,
    LocalDate? Function()? to,
    bool? includeArchived,
  }) => StatisticsQuery(
    period: period ?? this.period,
    from: from == null ? this.from : from(),
    to: to == null ? this.to : to(),
    includeArchived: includeArchived ?? this.includeArchived,
  );

  static int _quarterStart(int month) => ((month - 1) ~/ 3) * 3 + 1;

  static LocalDate _lastDayOfMonth(int year, int month) =>
      (month == 12 ? LocalDate(year + 1, 1, 1) : LocalDate(year, month + 1, 1))
          .addDays(-1);

  @override
  List<Object?> get props => [period, from, to, includeArchived];
}
