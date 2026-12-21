import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gifts/gift_icon.dart';

/// What is in the stash (shield, magnet, extra car); the items are used during a ride, not here.
class StashRow extends StatelessWidget {
  const StashRow({required this.stash, super.key});

  final Map<GiftKind, int> stash;

  @override
  Widget build(BuildContext context) {
    final int total = stash.values.fold(0, (a, b) => a + b);
    return Semantics(
      label: [
        total > 0 ? context.l10n.stashLabel : context.l10n.stashEmpty,
        for (final MapEntry<GiftKind, int> e in stash.entries) '${context.l10n.bonusName(e.key)} ${e.value}',
      ].join(', '),
      excludeSemantics: true,
      child: Tooltip(
        message: total > 0 ? context.l10n.stashLabel : context.l10n.stashEmpty,
        triggerMode: TooltipTriggerMode.tap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(13)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final MapEntry<GiftKind, int> e in stash.entries) ...[
                if (e.key != stash.keys.first) const SizedBox(width: 10),
                Opacity(opacity: e.value > 0 ? 1 : 0.35, child: GiftIcon(e.key, size: 22)),
                const SizedBox(width: 3),
                Text(
                  '${e.value}',
                  style: context.textTheme.titleSmall?.copyWith(
                    color: e.value > 0 ? context.colors.text : context.colors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
