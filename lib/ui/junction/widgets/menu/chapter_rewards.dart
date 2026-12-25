import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/locomotive_texts.dart';
import '/ui/shared/widgets/loco_view.dart';

/// What the open chapter gives: its locomotive for clearing all 10 levels and 3 gifts for all 30 stars; on the extra
/// lines, a gift for every new level.
class ChapterRewards extends StatelessWidget {
  const ChapterRewards({required this.loco, required this.owned, super.key});

  /// The chapter's locomotive, null on the extra lines.
  final Locomotive? loco;
  final bool owned;

  @override
  Widget build(BuildContext context) {
    final TextStyle? small = context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted);
    final Locomotive? l = loco;
    if (l == null) {
      return Text(context.l10n.junctionExtraRewards, textAlign: TextAlign.center, style: small);
    }
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(context.l10n.junctionChapterLoco, style: small),
            const SizedBox(width: 6),
            LocoView(loco: l, width: 54, height: 26, scale: 0.8, bare: true, locked: !owned, animate: false),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                l.name(context.l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelLarge?.copyWith(
                  color: owned ? context.colors.accent : context.colors.text,
                ),
              ),
            ),
          ],
        ),
        Text(context.l10n.junctionChapterBonus, textAlign: TextAlign.center, style: small),
      ],
    );
  }
}
