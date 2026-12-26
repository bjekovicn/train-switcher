import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/logic/ride_config.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gifts/gift_line.dart';

/// Every gift with what it does and how long, then the warning about bait: on how to play and the tutorial intro.
class GiftList extends StatelessWidget {
  const GiftList({super.key});

  static const RideConfig _cfg = RideConfig();

  @override
  Widget build(BuildContext context) {
    final TextStyle? body = context.textTheme.bodyMedium?.copyWith(color: context.colors.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.infoGiftsHow, style: body),
        const SizedBox(height: 4),
        for (final GiftKind g in GiftKind.values) GiftLine(kind: g, text: context.l10n.giftText(g, _cfg)),
        const SizedBox(height: 4),
        Text(context.l10n.infoBait, style: body?.copyWith(color: context.colors.textMuted)),
      ],
    );
  }
}
