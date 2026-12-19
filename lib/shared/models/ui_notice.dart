import 'package:equatable/equatable.dart';

/// One-off message for the user (snackbar), emitted by a Cubit after an
/// action. [id] makes two identical messages distinct.
final class UiNotice extends Equatable {
  const UiNotice(this.message, {required this.id, this.isError = false});

  final String message;
  final bool isError;
  final int id;

  @override
  List<Object?> get props => [message, isError, id];
}
