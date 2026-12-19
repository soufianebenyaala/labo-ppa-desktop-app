import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../shared/models/load_status.dart';
import '../../domain/entities/history_entry.dart';
import '../../domain/entities/history_event_type.dart';
import '../../domain/entities/history_query.dart';
import '../../domain/repositories/history_repository.dart';

final class HistoryState extends Equatable {
  const HistoryState({
    this.status = LoadStatus.loading,
    this.query = const HistoryQuery(),
    this.entries = const [],
    this.total = 0,
    this.page = 0,
    this.errorMessage,
  });

  static const int pageSize = 50;

  final LoadStatus status;
  final HistoryQuery query;
  final List<HistoryEntry> entries;
  final int total;

  /// Zero-based page index.
  final int page;
  final String? errorMessage;

  int get pageCount => total == 0 ? 1 : ((total - 1) ~/ pageSize) + 1;
  bool get hasPrevious => page > 0;
  bool get hasNext => page + 1 < pageCount;

  HistoryState copyWith({
    LoadStatus? status,
    HistoryQuery? query,
    List<HistoryEntry>? entries,
    int? total,
    int? page,
    String? errorMessage,
  }) => HistoryState(
    status: status ?? this.status,
    query: query ?? this.query,
    entries: entries ?? this.entries,
    total: total ?? this.total,
    page: page ?? this.page,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    status,
    query,
    entries,
    total,
    page,
    errorMessage,
  ];
}

/// Global "Historique" page: paginated, filterable, refreshed when new
/// entries are written.
class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._history) : super(const HistoryState());

  final HistoryRepository _history;
  StreamSubscription<void>? _changes;
  Timer? _debounce;

  void start() {
    // The first event arrives immediately and triggers the first load.
    _changes = _history.watchChanges().listen((_) => unawaited(_load()));
  }

  void setEventType(HistoryEventType? type) =>
      _setQuery(state.query.copyWith(eventType: () => type));

  void setFrom(LocalDate? date) =>
      _setQuery(state.query.copyWith(from: () => date));

  void setTo(LocalDate? date) =>
      _setQuery(state.query.copyWith(to: () => date));

  void setDossierNumber(String text) =>
      _setQuery(state.query.copyWith(dossierNumber: text), debounce: true);

  void setActorName(String text) =>
      _setQuery(state.query.copyWith(actorName: text), debounce: true);

  Future<void> nextPage() async {
    if (state.hasNext) {
      emit(state.copyWith(page: state.page + 1));
      await _load();
    }
  }

  Future<void> previousPage() async {
    if (state.hasPrevious) {
      emit(state.copyWith(page: state.page - 1));
      await _load();
    }
  }

  void _setQuery(HistoryQuery query, {bool debounce = false}) {
    _debounce?.cancel();
    void apply() {
      emit(state.copyWith(query: query, page: 0));
      unawaited(_load());
    }

    if (debounce) {
      _debounce = Timer(const Duration(milliseconds: 250), apply);
    } else {
      apply();
    }
  }

  Future<void> _load() async {
    final result = await _history.loadPage(
      state.query,
      offset: state.page * HistoryState.pageSize,
      limit: HistoryState.pageSize,
    );
    if (isClosed) {
      return;
    }
    switch (result) {
      case Success(value: final page):
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            entries: page.entries,
            total: page.total,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: LoadStatus.failure,
            errorMessage: failureMessage(failure),
          ),
        );
    }
  }

  @override
  Future<void> close() async {
    _debounce?.cancel();
    await _changes?.cancel();
    return super.close();
  }
}
