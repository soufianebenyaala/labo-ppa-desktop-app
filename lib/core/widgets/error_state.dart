import 'package:material_ui/material_ui.dart';

import 'empty_state.dart';

/// Error message with an optional "Réessayer" action.
class ErrorState extends StatelessWidget {
  const ErrorState({required this.message, this.onRetry, super.key});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.error_outline,
      title: 'Une erreur s’est produite',
      message: message,
      action: onRetry == null
          ? null
          : OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
    );
  }
}
