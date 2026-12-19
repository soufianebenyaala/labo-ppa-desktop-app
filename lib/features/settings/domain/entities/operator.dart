import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';

/// Person recorded as the author of history entries ("Connecté en tant
/// que" in the prototype). Not an authentication.
final class Operator extends Equatable {
  const Operator({required this.name, this.memberId});

  /// The default operator, "Chef de laboratoire" (prototype id `chef`).
  static const Operator chief = Operator(
    name: AppConstants.defaultOperatorName,
  );

  /// Name written into history entries.
  final String name;

  /// Team member id, or `null` for [chief].
  final String? memberId;

  bool get isChief => memberId == null;

  @override
  List<Object?> get props => [name, memberId];
}
