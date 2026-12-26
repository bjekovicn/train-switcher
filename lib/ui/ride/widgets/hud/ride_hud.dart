import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/ride/state/ride_state.dart';
import '/ui/ride/widgets/hud/effect_chips.dart';
import '/ui/ride/widgets/hud/light_bar.dart';
import '/ui/shared/widgets/buttons/round_icon_button.dart';
import '/ui/shared/widgets/game/combo_badge.dart';

/// Top of the ride: pause, lives and the running gifts on the left; the score, the combo and the light in the middle.
class RideHud extends StatelessWidget {
  const RideHud({
    required this.state,
    required this.comboEvery,
    required this.comboMax,
    required this.light,
    required this.repaint,
    required this.onPause,
    super.key,
  });

  final RideState state;
  final int comboEvery;
  final int comboMax;

  /// How light the world is (0..1).
  final double Function() light;
  final ValueListenable<int> repaint;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
    child: Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                RoundIconButton(icon: Icons.pause_rounded, label: context.l10n.pause, onPressed: onPause),
                const SizedBox(width: 8),
                Semantics(
                  label: context.l10n.lives(state.lives),
                  child: Row(
                    children: [
                      for (int i = 0; i < state.maxLives; i++)
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(Icons.favorite_rounded, size: 31, color: context.colors.ink),
                            Icon(
                              Icons.favorite_rounded,
                              size: 23,
                              color: i < state.lives ? context.colors.danger : context.colors.lifeOff,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            EffectChips(effects: state.effects),
          ],
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // as wide as the badge on the other side, so the score stays in the middle
              const SizedBox(width: 54),
              Semantics(
                label: context.l10n.score,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonFlap.number(state.score, digits: 4, style: context.textTheme.headlineSmall!),
                    const SizedBox(height: 4),
                    LightBar(light: light, repaint: repaint),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ComboBadge(
                multiplier: state.multiplier,
                seg: state.comboSeg,
                every: comboEvery,
                max: comboMax,
                upId: state.comboUpId,
                lostId: state.comboLostId,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
