import 'package:equatable/equatable.dart';

import '../../../../shared/models/load_status.dart';
import '../../../../shared/models/ui_notice.dart';
import '../../domain/entities/prosthesis_type.dart';

final class ProsthesisTypesState extends Equatable {
  const ProsthesisTypesState({
    this.status = LoadStatus.loading,
    this.types = const [],
    this.usage = const {},
    this.errorMessage,
    this.notice,
  });

  final LoadStatus status;

  /// All types (active and inactive) in display order.
  final List<ProsthesisType> types;

  /// Number of dossier arches using each type id.
  final Map<String, int> usage;
  final String? errorMessage;
  final UiNotice? notice;

  int usageOf(String typeId) => usage[typeId] ?? 0;

  ProsthesisTypesState copyWith({
    LoadStatus? status,
    List<ProsthesisType>? types,
    Map<String, int>? usage,
    String? errorMessage,
    UiNotice? notice,
  }) => ProsthesisTypesState(
    status: status ?? this.status,
    types: types ?? this.types,
    usage: usage ?? this.usage,
    errorMessage: errorMessage ?? this.errorMessage,
    notice: notice ?? this.notice,
  );

  @override
  List<Object?> get props => [status, types, usage, errorMessage, notice];
}
