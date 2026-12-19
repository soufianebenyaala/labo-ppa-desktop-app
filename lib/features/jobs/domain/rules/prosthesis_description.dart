import '../entities/arch_prosthesis.dart';

/// Text describing both arches, identical to the prototype `desc()` (L292):
/// `Sup : PPA résine (3 dents) ; Inf : Rebasage (0 dents)`.
abstract final class ProsthesisDescription {
  static String describe(ArchProsthesis upper, ArchProsthesis lower) => [
    if (upper.hasType) 'Sup : ${upper.typeLabel} (${upper.teethCount} dents)',
    if (lower.hasType) 'Inf : ${lower.typeLabel} (${lower.teethCount} dents)',
  ].join(' ; ');
}
