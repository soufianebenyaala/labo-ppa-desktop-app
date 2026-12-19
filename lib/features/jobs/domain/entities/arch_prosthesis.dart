import 'package:equatable/equatable.dart';

/// Prosthesis on one arch (upper = maxillaire, lower = mandibulaire).
///
/// [typeLabel] is a snapshot of the type's label when it was chosen
/// (ADR-006), so renaming a type never changes old dossiers.
final class ArchProsthesis extends Equatable {
  const ArchProsthesis({this.typeId, this.typeLabel, this.teethCount = 0});

  /// No prosthesis on this arch.
  static const ArchProsthesis none = ArchProsthesis();

  static const int maxTeeth = 16;

  final String? typeId;
  final String? typeLabel;
  final int teethCount;

  bool get hasType => typeLabel != null && typeLabel!.trim().isNotEmpty;

  /// Same prosthesis with the prototype rule applied: no type means 0 teeth
  /// (L384), and blank labels become "none".
  ArchProsthesis normalized() => hasType
      ? ArchProsthesis(
          typeId: typeId,
          typeLabel: typeLabel!.trim(),
          teethCount: teethCount,
        )
      : none;

  @override
  List<Object?> get props => [typeId, typeLabel, teethCount];
}
