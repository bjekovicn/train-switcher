import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/logic/daily_reward.dart';
import '/app/garage/domain/entities/locomotive.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/core/theme/app_typography.dart';
import '/ui/home/widgets/fit_line.dart';
import '/ui/home/widgets/reward/gift_name_text.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gifts/gift_icon.dart';
import '/ui/shared/widgets/loco_view.dart';

/// One day of the 7-day reward: taken (faded), today (framed) or still to come. Every tile has the same height
/// ([height]); the text shrinks instead of adding lines. Day 7 is the chest: a wider, golden tile with its items, the
/// stars and the gold locomotive.
class RewardTile extends StatelessWidget {
  const RewardTile({required this.day, required this.taken, required this.today, super.key});

  /// The height of every tile, in both rows.
  static const double height = 96;

  final int day;
  final bool taken;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final List<GiftKind> kinds = DailyReward.days[day - 1];
    final bool chest = day == DailyReward.chestDay;
    final Color accent = context.colors.accent;
    final TextStyle? small = AppTypography.tight(context.textTheme.labelSmall);
    final String names = kinds.map(context.l10n.bonusName).join(' + ');
    return Opacity(
      opacity: taken ? 0.45 : 1,
      child: Container(
        height: height,
        padding: const EdgeInsets.fromLTRB(4, 7, 4, 6),
        decoration: BoxDecoration(
          color: today ? context.colors.button : (chest ? null : context.colors.panel),
          gradient: chest && !today
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.alphaBlend(accent.withValues(alpha: 0.16), context.colors.panel),
                    context.colors.panel,
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: today
                ? accent
                : chest
                ? accent.withValues(alpha: 0.45)
                : context.colors.panel,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(
              context.l10n.dailyDay(day),
              maxLines: 1,
              style: small?.copyWith(color: chest ? accent : context.colors.textMuted),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final GiftKind k in kinds) ...[GiftIcon(k, size: 22), const SizedBox(width: 2)],
                  if (chest) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.star_rounded, size: 20, color: accent),
                    Text('${DailyReward.chestStars}', style: small?.copyWith(color: accent)),
                    const SizedBox(width: 6),
                    const LocoView(
                      loco: Locomotive.gold,
                      width: 40,
                      height: 22,
                      scale: 0.72,
                      bare: true,
                      lights: 1,
                      animate: false,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Center(
                child: chest
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FitLine(names, style: small),
                          FitLine(
                            context.l10n.dailyChestBonus(DailyReward.chestStars),
                            style: small?.copyWith(color: accent),
                          ),
                        ],
                      )
                    : GiftNameText(names, style: small),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
