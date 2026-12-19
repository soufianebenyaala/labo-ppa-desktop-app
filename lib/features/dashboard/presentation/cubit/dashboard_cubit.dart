import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../shared/models/load_status.dart';
import '../../../jobs/domain/entities/job_filter.dart';
import '../../../jobs/domain/entities/job_list_item.dart';
import '../../../jobs/domain/repositories/job_repository.dart';
import '../../../team/domain/entities/team_member.dart';
import '../../../team/domain/entities/team_role.dart';
import '../../../team/domain/repositories/team_repository.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/rules/dashboard_calculator.dart';

final class DashboardState extends Equatable {
  const DashboardState({
    required this.today,
    this.status = LoadStatus.loading,
    this.summary,
  });

  final LoadStatus status;
  final DashboardSummary? summary;
  final LocalDate today;

  @override
  List<Object?> get props => [status, summary, today];
}

/// Follows dossiers and prosthetists and recomputes the dashboard live.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required this._jobs,
    required this._team,
    required Clock clock,
  }) : super(DashboardState(today: LocalDate.today(clock)));

  final JobRepository _jobs;
  final TeamRepository _team;

  StreamSubscription<List<JobListItem>>? _jobsSub;
  StreamSubscription<List<TeamMember>>? _teamSub;
  List<JobListItem>? _items;
  List<TeamMember>? _prosthetists;

  void start() {
    _jobsSub = _jobs.watchJobs(const JobFilter(), today: state.today).listen((
      items,
    ) {
      _items = items;
      _update();
    }, onError: _onError);
    _teamSub = _team
        .watchAll(role: TeamRole.prosthetist, isActive: true)
        .listen((members) {
          _prosthetists = members;
          _update();
        }, onError: _onError);
  }

  void _update() {
    final items = _items;
    final prosthetists = _prosthetists;
    if (items == null || prosthetists == null) {
      return;
    }
    emit(
      DashboardState(
        today: state.today,
        status: LoadStatus.ready,
        summary: DashboardCalculator.compute(items, prosthetists, state.today),
      ),
    );
  }

  void _onError(Object error) =>
      emit(DashboardState(today: state.today, status: LoadStatus.failure));

  @override
  Future<void> close() async {
    await _jobsSub?.cancel();
    await _teamSub?.cancel();
    return super.close();
  }
}
