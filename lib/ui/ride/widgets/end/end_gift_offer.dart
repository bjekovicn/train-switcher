import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/buttons/ad_button.dart';

/// End screen: "Gift for your stash" (a rewarded ad the player picks), then the item it gave.
class EndGiftOffer extends StatelessWidget {
  const EndGiftOffer({required this.gift, required this.onTake, super.key});

  /// The item the ad gave, or null while the offer stands.
  final GiftKind? gift;
  final VoidCallback onTake;

  @override
  Widget build(BuildContext context) {
    final GiftKind? g = gift;
    if (g != null) {
      return Text(
        context.l10n.endGiftTaken(context.l10n.bonusName(g)),
        textAlign: TextAlign.center,
        style: context.textTheme.titleSmall?.copyWith(color: context.colors.success),
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: AdButton(label: context.l10n.endGift, onPressed: onTake, height: 44),
      ),
    );
  }
}
