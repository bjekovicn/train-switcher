import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate.dart';
import '/ui/shared/extensions/locomotive_texts.dart';
import '/ui/shared/widgets/loco_view.dart';

/// What waits at the end of a chapter: its locomotive for clearing all 10 levels (most chapters have one) and 3 gifts for all 30 stars; on the
/// extra lines, a gift for every new level.
class ChapterGoal extends StatelessWidget {
  const ChapterGoal({required this.loco, required this.owned, required this.extra, super.key});

  /// The chapter's locomotive, null when it has none and on the extra lines.
  final Locomotive? loco;
  final bool owned;
  final bool extra;

  @override
  Widget build(BuildContext context) {
    final TextStyle? small = context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted);
    final Locomotive? l = loco;
    return CommonPlate(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: l == null
            ? Center(
                child: Text(
                  extra ? context.l10n.junctionExtraRewards : context.l10n.junctionChapterBonus,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: small,
                ),
              )
            : Row(
                children: [
                  LocoView(loco: l, width: 64, height: 34, scale: 1, bare: true, locked: !owned, animate: false),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(context.l10n.junctionChapterLoco, style: small),
                              const SizedBox(width: 5),
                              Text(
                                l.name(context.l10n),
                                style: context.textTheme.titleSmall?.copyWith(color: context.colors.accent),
                              ),
                              if (owned) ...[
                                const SizedBox(width: 4),
                                Icon(Icons.check_circle_rounded, size: 15, color: context.colors.success),
                              ],
                            ],
                          ),
                          Text(context.l10n.junctionChapterBonus, style: small),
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
