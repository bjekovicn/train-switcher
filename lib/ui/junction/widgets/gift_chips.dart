import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gifts/gift_icon.dart';

/// Stash gifts as icons with their names, side by side ([times] 2 once they were doubled).
class GiftChips extends StatelessWidget {
  const GiftChips({required this.gifts, this.times = 1, super.key});

  final List<GiftKind> gifts;
  final int times;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final GiftKind g in gifts)
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 10, 4),
            decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GiftIcon(g, size: 22),
                const SizedBox(width: 5),
                Text(
                  times > 1 ? '${context.l10n.bonusName(g)} ×$times' : context.l10n.bonusName(g),
                  style: context.textTheme.labelLarge?.copyWith(color: context.colors.text),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
