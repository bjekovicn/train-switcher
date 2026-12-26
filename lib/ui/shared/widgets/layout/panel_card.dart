import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_ticket.dart';

/// A paper ticket with an optional title, used on the screens opened from home.
class PanelCard extends StatelessWidget {
  const PanelCard({required this.child, this.title, super.key});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: CommonTicket(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
        child: Builder(
          builder: (context) => Column(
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
        ),
      ),
    );
  }
}
