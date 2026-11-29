import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// A rounded panel with an optional title, used on the screens opened from home.
class PanelCard extends StatelessWidget {
  const PanelCard({required this.child, this.title, super.key});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.line, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(title!, style: context.textTheme.titleMedium?.copyWith(color: context.colors.accent)),
            ),
          child,
        ],
      ),
    );
  }
}
