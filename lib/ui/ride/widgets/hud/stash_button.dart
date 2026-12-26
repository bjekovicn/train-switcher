import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/ride/state/ride_state.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gifts/gift_icon.dart';

/// One stash item during the ride: the gift icon and how many are left (a check once used this game). Framed in
/// gold when a tap would turn it on now, faded when not.
class StashButton extends StatelessWidget {
  const StashButton({required this.slot, required this.onPressed, super.key});

  final StashSlot slot;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final String name = context.l10n.bonusName(slot.kind);
    return Semantics(
      button: true,
      enabled: slot.ready,
      label: '${context.l10n.stashUse(name)}, ${slot.count}',
      excludeSemantics: true,
      child: Opacity(
        opacity: slot.ready ? 1 : 0.45,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => slot.ready ? onPressed() : null,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.plate,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: slot.ready ? context.colors.accent : context.colors.line, width: 2),
                      boxShadow: [BoxShadow(color: context.colors.ink, spreadRadius: 2, offset: const Offset(0, 2))],
                    ),
                    child: Center(child: GiftIcon(slot.kind, size: 26)),
                  ),
                ),
                Positioned(
                  right: -6,
                  top: -7,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: slot.used ? context.colors.success : context.colors.accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: slot.used
                        ? Icon(Icons.check_rounded, size: 14, color: context.colors.onAccent)
                        : Text(
                            '${slot.count}',
                            style: context.textTheme.labelSmall?.copyWith(color: context.colors.onAccent),
                          ),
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
