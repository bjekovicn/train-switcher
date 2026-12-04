import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/ride_event.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gift_icon.dart';

/// Gifts taken by kind: a small icon and the count for each.
class GiftCounts extends StatelessWidget {
  const GiftCounts({required this.counts, super.key});

  final Map<GiftKind, int> counts;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      children: [
        for (final GiftKind k in GiftKind.values)
          Semantics(
            label: '${context.l10n.bonusName(k)} ${counts[k] ?? 0}',
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GiftIcon(k, size: 16),
                Text(
                  '${counts[k] ?? 0}',
                  style: context.textTheme.labelSmall?.copyWith(color: context.colors.textMuted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
