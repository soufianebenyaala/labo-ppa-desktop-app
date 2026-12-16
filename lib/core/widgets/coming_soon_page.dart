import 'package:material_ui/material_ui.dart';

import 'empty_state.dart';
import 'page_header.dart';

/// Page shown for a section that is not implemented yet.
///
/// It says so explicitly, so that an unfinished section is never mistaken
/// for a working one.
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({
    required this.title,
    required this.plannedContent,
    super.key,
  });

  final String title;
  final String plannedContent;

  static const String notAvailableTitle = 'Fonctionnalité à venir';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: title),
        Expanded(
          child: EmptyState(
            icon: Icons.construction_outlined,
            title: notAvailableTitle,
            message:
                'Cette page n’est pas encore disponible. Contenu prévu : '
                '$plannedContent',
          ),
        ),
      ],
    );
  }
}
