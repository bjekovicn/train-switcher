import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/locomotive_texts.dart';
import '/ui/shared/widgets/buttons/big_button.dart';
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
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: context.colors.button,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.accent, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LocoView(loco: locos.first, width: 76, height: 36, scale: 1.2, run: true),
          const SizedBox(width: 8),
          Flexible(
            child: ConstrainedBox(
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
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 110,
            child: BigButton(label: context.l10n.seeIt, height: 44, onPressed: onSee),
          ),
        ],
      ),
    );
  }
}
