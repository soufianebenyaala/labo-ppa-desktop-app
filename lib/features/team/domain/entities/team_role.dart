import '../../../../core/utils/coded_enum.dart';

/// Role of a team member. Prototype codes: `prat` and `proth`.
enum TeamRole implements CodedEnum {
  practitioner('practitioner'),
  prosthetist('prosthetist');

  const TeamRole(this.code);

  @override
  final String code;
}
