import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'empty_state.dart';

/// Shown when a route does not exist.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({required this.location, super.key});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: EmptyState(
        icon: Icons.search_off_outlined,
        title: 'Page introuvable',
        message: 'L’adresse « $location » ne correspond à aucune page.',
        action: FilledButton(
          onPressed: () => context.go('/'),
          child: const Text('Retour au tableau de bord'),
        ),
      ),
    );
  }
}
