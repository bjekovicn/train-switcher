import 'package:material_ui/material_ui.dart';

import '/ui/ride/state/ride_state.dart';
import '/ui/ride/widgets/hud/effect_chip.dart';

/// The timed gifts running now, under each other below the lives, always in the same order.
class EffectChips extends StatelessWidget {
  const EffectChips({required this.effects, super.key});

  final List<EffectTimer> effects;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final EffectTimer e in effects)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: EffectChip(key: ValueKey(e.kind), effect: e),
        ),
    ],
  );
}
