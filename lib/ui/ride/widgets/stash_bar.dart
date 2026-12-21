import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/ui/ride/state/ride/ride_state.dart';
import '/ui/ride/widgets/stash_button.dart';

/// The stash at the bottom left of the ride: a tap turns a shield, magnet or extra car on when the player needs it.
class StashBar extends StatelessWidget {
  const StashBar({required this.slots, required this.onUse, super.key});

  final List<StashSlot> slots;
  final void Function(GiftKind kind) onUse;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final StashSlot s in slots) ...[
          if (s != slots.first) const SizedBox(width: 10),
          StashButton(slot: s, onPressed: () => onUse(s.kind)),
        ],
      ],
    );
  }
}
