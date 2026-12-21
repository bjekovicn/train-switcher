import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/locomotive_texts.dart';
import '/ui/shared/widgets/loco_view.dart';

/// On the end screen: the locomotives this game unlocked, and a button to see the first one in the garage.
class NewLocoCard extends StatelessWidget {
  const NewLocoCard({required this.locos, required this.onSee, super.key});

  final List<Locomotive> locos;
  final VoidCallback onSee;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: context.colors.button,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.accent, width: 1.5),
        boxShadow: [BoxShadow(color: context.colors.overlay, blurRadius: 12)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LocoView(loco: locos.first, width: 76, height: 36, scale: 1.2, run: true, lights: 1),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.newLocomotive, style: t.labelSmall?.copyWith(color: context.colors.accent)),
                Text(
                  locos.map((l) => l.name(context.l10n)).join(', '),
                  style: t.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.accent,
              foregroundColor: context.colors.onAccent,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: onSee,
            child: Text(context.l10n.seeIt),
          ),
        ],
      ),
    );
  }
}
