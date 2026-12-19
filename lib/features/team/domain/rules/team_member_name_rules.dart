import '../../../../core/errors/failures.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../entities/team_member.dart';
import '../entities/team_role.dart';

/// Validates a member name. Returns `null` when valid.
ValidationFailure? validateTeamMemberName(String fullName) {
  final name = fullName.trim();
  if (name.isEmpty) {
    return const ValidationFailure(
      field: 'fullName',
      code: ValidationCode.required,
    );
  }
  if (name.length > TeamMember.maxNameLength) {
    return const ValidationFailure(
      field: 'fullName',
      code: ValidationCode.tooLong,
    );
  }
  return null;
}

/// Members of [role] whose name matches [fullName] (ignoring accents, case
/// and a "Dr" prefix). Duplicates are allowed, as in the prototype, but
/// the UI asks for confirmation.
List<TeamMember> findSimilarMembers(
  List<TeamMember> members,
  String fullName,
  TeamRole role, {
  String? excludingId,
}) {
  final key = TextNormalizer.normalizePersonName(fullName);
  return [
    for (final member in members)
      if (member.role == role &&
          member.id != excludingId &&
          TextNormalizer.normalizePersonName(member.fullName) == key)
        member,
  ];
}
