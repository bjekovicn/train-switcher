import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/gifts/gift_list.dart';
import '/ui/shared/widgets/layout/page_frame.dart';
import '/ui/shared/widgets/layout/panel_card.dart';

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.infoControls, style: body),
              const SizedBox(height: 6),
              Text(context.l10n.infoSpeed, style: body),
            ],
          ),
        ),
        PanelCard(
          title: context.l10n.infoComboTitle,
          child: Text(context.l10n.infoCombo, style: body),
        ),
        PanelCard(title: context.l10n.infoGiftsTitle, child: const GiftList()),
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
