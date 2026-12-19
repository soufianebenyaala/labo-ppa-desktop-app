import '../domain/entities/team_role.dart';

/// French labels for team roles.
extension TeamRoleLabels on TeamRole {
  String get label => switch (this) {
    TeamRole.practitioner => 'Praticien',
    TeamRole.prosthetist => 'Prothésiste',
  };

  String get pluralLabel => switch (this) {
    TeamRole.practitioner => 'Praticiens',
    TeamRole.prosthetist => 'Prothésistes',
  };
}
