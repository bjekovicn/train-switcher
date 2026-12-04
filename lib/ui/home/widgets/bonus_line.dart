import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/ride_event.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gift_icon.dart';

/// "Next game starts with:" and the waiting bonus (from the daily reward).
class BonusLine extends StatelessWidget {
  const BonusLine({required this.bonus, super.key});

  final List<RideBonus> bonus;

  @override
  Widget build(BuildContext context) {
    final TextStyle? muted = context.textTheme.bodyMedium?.copyWith(color: context.colors.textMuted);
    final TextStyle? strong = context.textTheme.bodyMedium?.copyWith(color: context.colors.success);
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(context.l10n.nextGameBonus, style: muted),
        for (final RideBonus b in bonus)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GiftIcon(b.kind, size: 20),
              const SizedBox(width: 3),
              Text(
                b.times > 1 ? context.l10n.bonusTwice(context.l10n.bonusName(b.kind)) : context.l10n.bonusName(b.kind),
                style: strong,
              ),
            ],
          ),
      ],
    );
  }
}
