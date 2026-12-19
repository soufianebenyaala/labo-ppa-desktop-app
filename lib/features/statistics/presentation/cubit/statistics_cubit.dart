import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../shared/models/load_status.dart';
import '../../../jobs/domain/entities/job_filter.dart';
import '../../../jobs/domain/entities/job_list_item.dart';
import '../../../jobs/domain/repositories/job_repository.dart';
import '../../../prosthesis_types/domain/entities/prosthesis_type.dart';
import '../../../prosthesis_types/domain/repositories/prosthesis_type_repository.dart';
import '../../../team/domain/entities/team_member.dart';
import '../../../team/domain/repositories/team_repository.dart';
import '../../domain/entities/statistics_query.dart';
import '../../domain/entities/statistics_report.dart';
import '../../domain/rules/statistics_calculator.dart';

final class StatisticsState extends Equatable {
  const StatisticsState({
    required this.today,
    required this.query,
    this.status = LoadStatus.loading,
    this.report,
  });

  final LocalDate today;
  final StatisticsQuery query;
  final LoadStatus status;
  final StatisticsReport? report;

  StatisticsState copyWith({
    StatisticsQuery? query,
    LoadStatus? status,
    StatisticsReport? report,
  }) => StatisticsState(
    today: today,
    query: query ?? this.query,
    status: status ?? this.status,
    report: report ?? this.report,
  );

  @override
  List<Object?> get props => [today, query, status, report];
}

/// "Statistiques": follows dossiers (archived included, filtered by the
/// query), members and types, and recomputes the report live.
class StatisticsCubit extends Cubit<StatisticsState> {
  StatisticsCubit({
    required this._jobs,
    required this._team,
    required this._types,
    required Clock clock,
  }) : super(
         StatisticsState(
           today: LocalDate.today(clock),
           query: const StatisticsQuery(),
         ),
       );

  final JobRepository _jobs;
  final TeamRepository _team;
  final ProsthesisTypeRepository _types;

  final List<StreamSubscription<Object?>> _subs = [];
  List<JobListItem>? _items;
  List<TeamMember>? _members;
  List<ProsthesisType>? _typeList;

  void start() {
    _subs
      ..add(
        _jobs
            .watchJobs(
              const JobFilter(archive: ArchiveFilter.all),
              today: state.today,
            )
            .listen((items) {
              _items = items;
              _update();
            }, onError: _onError),
      )
      ..add(
        _team.watchAll().listen((members) {
          _members = members;
          _update();
        }, onError: _onError),
      )
      ..add(
        _types.watchAll().listen((types) {
          _typeList = types;
          _update();
        }, onError: _onError),
      );
  }

  void selectPeriod(StatisticsPeriod period) {
    if (period == StatisticsPeriod.custom) {
      // Start from the current range, or from this month.
      final today = state.today;
      _setQuery(
        state.query.copyWith(
          period: StatisticsPeriod.custom,
          from: () => state.query.from ?? LocalDate(today.year, today.month, 1),
          to: () => state.query.to ?? today,
        ),
      );
      return;
    }
    _setQuery(
      StatisticsQuery.preset(
        period,
        state.today,
        includeArchived: state.query.includeArchived,
      ),
    );
  }

  /// Custom range; [from] after [to] is swapped so the range is never empty
  /// by mistake.
  void setRange({LocalDate? from, LocalDate? to}) {
    final swap = from != null && to != null && from.isAfter(to);
    _setQuery(
      state.query.copyWith(
        period: StatisticsPeriod.custom,
        from: () => swap ? to : from,
        to: () => swap ? from : to,
      ),
    );
  }

  void setIncludeArchived(bool value) =>
      _setQuery(state.query.copyWith(includeArchived: value));

  void _setQuery(StatisticsQuery query) {
    emit(state.copyWith(query: query));
    _update();
  }

  void _update() {
    final items = _items;
    final members = _members;
    final types = _typeList;
    if (items == null || members == null || types == null) {
      return;
    }
    emit(
      state.copyWith(
        status: LoadStatus.ready,
        report: StatisticsCalculator.compute(
          items: items,
          members: members,
          types: types,
          query: state.query,
          today: state.today,
        ),
      ),
    );
  }

  void _onError(Object error) =>
      emit(state.copyWith(status: LoadStatus.failure));

  @override
  Future<void> close() async {
    for (final sub in _subs) {
      await sub.cancel();
    }
    return super.close();
  }
}
