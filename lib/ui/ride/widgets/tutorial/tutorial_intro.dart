import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/buttons/big_button.dart';
import '/ui/shared/widgets/gifts/gift_list.dart';
import '/ui/shared/widgets/layout/panel_card.dart';

/// Before the tutorial ride: what the game is about, what to do, the combo and every gift, then "Go". The game
/// waits behind it and is not seen.
class TutorialIntro extends StatelessWidget {
  const TutorialIntro({required this.onGo, super.key});

  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    final TextStyle? body = context.textTheme.bodyMedium?.copyWith(color: context.colors.text);
    return ColoredBox(
      color: context.colors.background,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    children: [
                      Text(context.l10n.infoTitle, style: context.textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                PanelCard(
                                  title: context.l10n.infoGoalTitle,
                                  child: Text(context.l10n.infoGoal, style: body),
                                ),
                                PanelCard(
                                  title: context.l10n.introDoTitle,
                                  child: Text(context.l10n.infoControls, style: body),
                                ),
                                PanelCard(
                                  title: context.l10n.infoComboTitle,
                                  child: Text(context.l10n.infoCombo, style: body),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PanelCard(title: context.l10n.infoGiftsTitle, child: const GiftList()),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // "Go" always on screen, the text above scrolls
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Row(
                    children: [
                      Expanded(child: Text(context.l10n.introReady, style: context.textTheme.titleMedium)),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 240,
                        child: BigButton(label: context.l10n.introGo, primary: true, onPressed: onGo),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
