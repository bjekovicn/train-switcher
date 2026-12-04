import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/ride_event.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/gift_icon.dart';

/// "▶ Start with a shield · N of 3 left today": a rewarded ad, then a game that starts with a shield.
class ShieldAdLink extends StatelessWidget {
  const ShieldAdLink({required this.left, required this.onPressed, super.key});

  final int left;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(Icons.play_circle_fill_rounded, size: 20, color: context.colors.success),
            const GiftIcon(GiftKind.shield, size: 20),
            Text(
              context.l10n.shieldStart,
              style: context.textTheme.titleSmall?.copyWith(color: context.colors.success),
            ),
            Text(
              context.l10n.shieldAdsLeft(left),
              style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
