import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/info/widgets/gift_line.dart';
import '/ui/shared/widgets/page_frame.dart';
import '/ui/shared/widgets/panel_card.dart';

/// How to play: the goal, the controls, the gifts and the options.
class InfoView extends StatelessWidget {
  const InfoView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextStyle? body = context.textTheme.bodyMedium?.copyWith(color: context.colors.text);
    return PageFrame(
      title: context.l10n.infoTitle,
      children: [
        PanelCard(
          title: context.l10n.infoGoalTitle,
          child: Text(context.l10n.infoGoal, style: body),
        ),
        PanelCard(
          title: context.l10n.infoControlsTitle,
          child: Text(context.l10n.infoControls, style: body),
        ),
        PanelCard(
          title: context.l10n.infoComboTitle,
          child: Text(context.l10n.infoCombo, style: body),
        ),
        PanelCard(
          title: context.l10n.infoGiftsTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GiftLine(icon: Icons.favorite_rounded, color: context.colors.danger, text: context.l10n.giftLife),
              GiftLine(icon: Icons.rocket_launch_rounded, color: context.colors.accent, text: context.l10n.giftRocket),
              GiftLine(icon: Icons.shield_rounded, color: context.colors.shield, text: context.l10n.giftShield),
              GiftLine(
                icon: Icons.hourglass_bottom_rounded,
                color: context.colors.slowMotion,
                text: context.l10n.giftSlow,
              ),
              GiftLine(icon: Icons.groups_rounded, color: context.colors.magnet, text: context.l10n.giftMagnet),
              GiftLine(icon: Icons.add_box_rounded, color: context.colors.success, text: context.l10n.giftCar),
              const SizedBox(height: 4),
              Text(context.l10n.infoBait, style: body?.copyWith(color: context.colors.textMuted)),
            ],
          ),
        ),
        PanelCard(
          title: context.l10n.infoHazardsTitle,
          child: Text(context.l10n.infoHazards, style: body),
        ),
        PanelCard(
          title: context.l10n.infoOptionsTitle,
          child: Text(context.l10n.infoOptions, style: body),
        ),
      ],
    );
  }
}
