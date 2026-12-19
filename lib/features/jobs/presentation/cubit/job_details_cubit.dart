import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../shared/models/load_status.dart';
import '../../../../shared/models/ui_notice.dart';
import '../../../history/domain/entities/history_entry.dart';
import '../../../history/domain/repositories/history_repository.dart';
import '../../domain/entities/job_list_item.dart';
import '../../domain/repositories/job_repository.dart';
import '../../domain/usecases/job_use_cases.dart';

final class JobDetailsState extends Equatable {
  const JobDetailsState({
    required this.today,
    this.status = LoadStatus.loading,
    this.item,
    this.history = const [],
    this.notFound = false,
    this.notice,
  });

  final LoadStatus status;
  final JobListItem? item;
  final List<HistoryEntry> history;
  final LocalDate today;
  final bool notFound;
  final UiNotice? notice;

  JobDetailsState copyWith({
    LoadStatus? status,
    JobListItem? Function()? item,
    List<HistoryEntry>? history,
    bool? notFound,
    UiNotice? notice,
  }) => JobDetailsState(
    today: today,
    status: status ?? this.status,
    item: item == null ? this.item : item(),
    history: history ?? this.history,
    notFound: notFound ?? this.notFound,
    notice: notice ?? this.notice,
  );

  @override
  List<Object?> get props => [status, item, history, today, notFound, notice];
}

/// One dossier with its history (archived dossiers included).
class JobDetailsCubit extends Cubit<JobDetailsState> {
  JobDetailsCubit({
    required this.jobId,
    required this._jobs,
    required this._history,
    required this._setArchived,
    required Clock clock,
  }) : super(JobDetailsState(today: LocalDate.today(clock)));

  final String jobId;
  final JobRepository _jobs;
  final HistoryRepository _history;
  final SetJobArchived _setArchived;

  StreamSubscription<JobListItem?>? _jobSub;
  StreamSubscription<List<HistoryEntry>>? _historySub;
  int _noticeId = 0;

  void start() {
    _jobSub = _jobs
        .watchById(jobId)
        .listen(
          (item) => emit(
            state.copyWith(
              status: LoadStatus.ready,
              item: () => item,
              notFound: item == null,
            ),
          ),
          onError: (Object _) =>
              emit(state.copyWith(status: LoadStatus.failure)),
        );
    _historySub = _history
        .watchForJob(jobId)
        .listen((entries) => emit(state.copyWith(history: entries)));
  }

  Future<void> setArchived({required bool archived}) async {
    final result = await _setArchived(jobId, archived: archived);
    emit(
      state.copyWith(
        notice: switch (result) {
          Success() => UiNotice(
            archived
                ? 'Dossier archivé. Il reste consultable avec le filtre '
                      '« Dossiers archivés ».'
                : 'Dossier désarchivé.',
            id: ++_noticeId,
          ),
          Err(:final failure) => UiNotice(
            failureMessage(failure),
            id: ++_noticeId,
            isError: true,
          ),
        },
      ),
    );
  }

  @override
  Future<void> close() async {
    await _jobSub?.cancel();
    await _historySub?.cancel();
    return super.close();
  }
}
