import 'package:equatable/equatable.dart';

/// A kind of prosthesis (PPA résine, Réparation, …). Never deleted, only
/// deactivated; dossiers keep a copy of the label (ADR-006).
final class ProsthesisType extends Equatable {
  const ProsthesisType({
    required this.id,
    required this.label,
    required this.isActive,
    required this.sortOrder,
  });

  static const int maxLabelLength = 80;

  final String id;
  final String label;
  final bool isActive;
  final int sortOrder;

  @override
  List<Object?> get props => [id, label, isActive, sortOrder];
}
