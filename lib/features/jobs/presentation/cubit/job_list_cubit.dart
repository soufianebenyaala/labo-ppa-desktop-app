import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../shared/models/load_status.dart';
import '../../../team/domain/entities/team_member.dart';
import '../../../team/domain/repositories/team_repository.dart';
import '../../domain/entities/job_filter.dart';
import '../../domain/entities/job_list_item.dart';
import '../../domain/entities/job_status.dart';
import '../../domain/repositories/job_filter_memory.dart';
import '../../domain/repositories/job_repository.dart';
import 'job_list_state.dart';

/// Dossier list with live filters (prototype `jobsView`, L303–318).
class JobListCubit extends Cubit<JobListState> {
  JobListCubit({
    required this._jobs,
    required this._team,
    required Clock clock,
    JobFilter initialFilter = const JobFilter(),
    this._memory,
    this.searchDebounce = const Duration(milliseconds: 250),
  }) : super(
         JobListState(today: LocalDate.today(clock), filter: initialFilter),
       );

  final JobRepository _jobs;
  final TeamRepository _team;
  final JobFilterMemory? _memory;
  final Duration searchDebounce;

  StreamSubscription<List<JobListItem>>? _jobsSub;
  StreamSubscription<List<TeamMember>>? _membersSub;
  StreamSubscription<bool>? _anySub;
  Timer? _debounce;

  void start() {
    _membersSub = _team.watchAll().listen(
      (members) => emit(state.copyWith(members: members)),
    );
    _anySub = _jobs
        .watchJobs(
          const JobFilter(archive: ArchiveFilter.all),
          today: state.today,
        )
        .map((all) => all.isNotEmpty)
        .distinct()
        .listen((any) => emit(state.copyWith(hasAnyJob: any)));
    _subscribe();
  }

  void retry() => _subscribe();

  void setNumberQuery(String value) =>
      _debounced(state.filter.copyWith(numberQuery: value));

  void setPatientQuery(String value) =>
      _debounced(state.filter.copyWith(patientQuery: value));

  void setStatus(JobStatus? status) =>
      _apply(state.filter.copyWith(status: () => status));

  void setPractitioner(String? id) =>
      _apply(state.filter.copyWith(practitionerId: () => id));

  void setProsthetist(String? id) =>
      _apply(state.filter.copyWith(prosthetistId: () => id));

  void setRework(ReworkFilter rework) =>
      _apply(state.filter.copyWith(rework: rework));

  void setOverdueOnly({required bool value}) =>
      _apply(state.filter.copyWith(overdueOnly: value));

  void setArchive(ArchiveFilter archive) =>
      _apply(state.filter.copyWith(archive: archive));

  void clearMember() => _apply(state.filter.copyWith(memberId: () => null));

  void resetFilters() => _apply(const JobFilter());

  void sortBy(JobSortColumn column) {
    final ascending = column == state.sortColumn ? !state.sortAscending : true;
    emit(
      state.copyWith(
        sortColumn: column,
        sortAscending: ascending,
        items: _sorted(state.items, column, ascending),
      ),
    );
  }

  void _debounced(JobFilter filter) {
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () => _apply(filter));
  }

  void _apply(JobFilter filter) {
    if (filter == state.filter) {
      return;
    }
    emit(state.copyWith(filter: filter));
    _subscribe();
    // Remembering filters is a convenience: a failure must not disturb
    // the list.
    unawaited(_memory?.save(filter).catchError((Object _) {}));
  }

  void _subscribe() {
    unawaited(_jobsSub?.cancel());
    _jobsSub = _jobs
        .watchJobs(state.filter, today: state.today)
        .listen(
          (items) => emit(
            state.copyWith(
              status: LoadStatus.ready,
              items: _sorted(items, state.sortColumn, state.sortAscending),
            ),
          ),
          onError: (Object _) => emit(
            state.copyWith(
              status: LoadStatus.failure,
              errorMessage: 'Impossible de charger les dossiers.',
            ),
          ),
        );
  }

  static List<JobListItem> _sorted(
    List<JobListItem> items,
    JobSortColumn column,
    bool ascending,
  ) {
    int compare(JobListItem a, JobListItem b) => switch (column) {
      JobSortColumn.number => a.job.dossierNumber.toLowerCase().compareTo(
        b.job.dossierNumber.toLowerCase(),
      ),
      JobSortColumn.patient => a.job.patientReference.toLowerCase().compareTo(
        b.job.patientReference.toLowerCase(),
      ),
      JobSortColumn.receivedDate => a.job.receivedDate.compareTo(
        b.job.receivedDate,
      ),
      JobSortColumn.expectedDeliveryDate =>
        a.job.expectedDeliveryDate.compareTo(b.job.expectedDeliveryDate),
    };
    // Stable: equal keys keep the repository order (newest first).
    final indexed = [...items.indexed]
      ..sort((a, b) {
        final c = ascending ? compare(a.$2, b.$2) : compare(b.$2, a.$2);
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    return [for (final (_, item) in indexed) item];
  }

  @override
  Future<void> close() async {
    _debounce?.cancel();
    await _jobsSub?.cancel();
    await _membersSub?.cancel();
    await _anySub?.cancel();
    return super.close();
  }
}
