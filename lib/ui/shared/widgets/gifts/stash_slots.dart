import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gifts/gift_icon.dart';

/// The stash (home, the Junction menu): every item in its own equal place with a split-flap count; the items are used during a ride,
/// not here.
class StashSlots extends StatelessWidget {
  const StashSlots({required this.stash, super.key});

  final Map<GiftKind, int> stash;

  @override
  Widget build(BuildContext context) {
    final bool empty = stash.values.every((n) => n == 0);
    final String label = empty ? context.l10n.stashEmpty : context.l10n.stashLabel;
    return Semantics(
      label: [
        label,
        for (final MapEntry<GiftKind, int> e in stash.entries) '${context.l10n.bonusName(e.key)} ${e.value}',
      ].join(', '),
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        triggerMode: TooltipTriggerMode.tap,
        child: Row(
          children: [
            for (final MapEntry<GiftKind, int> e in stash.entries)
              Expanded(
                child: Opacity(
                  opacity: e.value > 0 ? 1 : 0.4,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GiftIcon(e.key, size: 26),
                      const SizedBox(width: 7),
                      CommonFlap.number(e.value, style: context.textTheme.titleSmall!),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
