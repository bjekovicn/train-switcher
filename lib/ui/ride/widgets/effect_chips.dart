import 'package:material_ui/material_ui.dart';

import '/ui/ride/state/ride/ride_state.dart';
import '/ui/ride/widgets/effect_chip.dart';

/// The timed gifts running now, side by side under the score, always in the same order.
class EffectChips extends StatelessWidget {
  const EffectChips({required this.effects, super.key});

  final List<EffectTimer> effects;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final EffectTimer e in effects)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: EffectChip(key: ValueKey(e.kind), effect: e),
        ),
    ],
  );
}
