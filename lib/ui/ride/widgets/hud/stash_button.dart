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
            width: 56,
            height: 56,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.panel.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: slot.ready ? context.colors.accent : context.colors.text.withValues(alpha: 0.18),
                        width: 2,
                      ),
                      boxShadow: slot.ready
                          ? [BoxShadow(color: context.colors.accent.withValues(alpha: 0.3), blurRadius: 8)]
                          : null,
                    ),
                    child: Center(child: GiftIcon(slot.kind, size: 30)),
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
