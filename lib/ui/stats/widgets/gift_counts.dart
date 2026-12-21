import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gifts/gift_icon.dart';

/// Gifts taken by kind: an icon and the count for each, all six in one row (the tile is as wide as the screen).
class GiftCounts extends StatelessWidget {
  const GiftCounts({required this.counts, super.key});

  static const int _perRow = 6;

  final Map<GiftKind, int> counts;

  @override
  Widget build(BuildContext context) {
    final List<GiftKind> kinds = GiftKind.values;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int r = 0; r < kinds.length; r += _perRow)
          Padding(
            padding: EdgeInsets.only(top: r == 0 ? 0 : 6),
            child: Row(
              children: [
                for (final GiftKind k in kinds.skip(r).take(_perRow))
                  Expanded(
                    child: Semantics(
                      label: '${context.l10n.bonusName(k)} ${counts[k] ?? 0}',
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GiftIcon(k, size: 22),
                            const SizedBox(width: 4),
                            Text(
                              '${counts[k] ?? 0}',
                              style: context.textTheme.labelMedium?.copyWith(color: context.colors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
