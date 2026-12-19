import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/prosthesis_type.dart';

/// Validates a type label. Returns `null` when valid.
ValidationFailure? validateProsthesisTypeLabel(String label) {
  final value = label.trim();
  if (value.isEmpty) {
    return const ValidationFailure(
      field: 'label',
      code: ValidationCode.required,
    );
  }
  if (value.length > ProsthesisType.maxLabelLength) {
    return const ValidationFailure(
      field: 'label',
      code: ValidationCode.tooLong,
    );
  }
  return null;
}

/// A choice in the dossier form's type selector.
final class TypeOption extends Equatable {
  const TypeOption({
    required this.label,
    this.typeId,
    this.isHistorical = false,
  });

  /// `null` for a label that no longer matches an active type.
  final String? typeId;
  final String label;

  /// The dossier's own label, kept although the type is inactive, renamed
  /// or removed (prototype `tOpts`).
  final bool isHistorical;

  @override
  List<Object?> get props => [typeId, label, isHistorical];
}

/// Options for one arch: active types, plus the dossier's current label if
/// it is not among them, so editing never silently changes it.
List<TypeOption> buildTypeOptions(
  List<ProsthesisType> types, {
  String? currentTypeId,
  String? currentLabel,
}) {
  final options = [
    for (final type in types)
      if (type.isActive) TypeOption(typeId: type.id, label: type.label),
  ];
  final label = currentLabel?.trim();
  if (label != null && label.isNotEmpty) {
    final present = options.any(
      (o) =>
          o.label == label &&
          (currentTypeId == null || o.typeId == currentTypeId),
    );
    if (!present) {
      options.add(
        TypeOption(typeId: currentTypeId, label: label, isHistorical: true),
      );
    }
  }
  return options;
}
