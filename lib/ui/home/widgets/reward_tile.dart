import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/daily_reward.dart';
import '/app/ride/domain/ride_event.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gift_icon.dart';

/// One day of the 7-day reward: taken (faded), today (framed) or still to come. Day 7 is the chest, with its stars
/// and the gold locomotive.
class RewardTile extends StatelessWidget {
  const RewardTile({required this.day, required this.taken, required this.today, super.key});

  final int day;
  final bool taken;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final List<GiftKind> kinds = DailyReward.days[day - 1];
    final TextStyle? small = context.textTheme.labelSmall;
    return Opacity(
      opacity: taken ? 0.45 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
        decoration: BoxDecoration(
          color: today ? context.colors.button : context.colors.panel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: today ? context.colors.accent : context.colors.panel, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.dailyDay(day), style: small?.copyWith(color: context.colors.textMuted)),
            const SizedBox(height: 4),
            // the same height for every day, so the names below always start on one line
            SizedBox(
              height: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [for (final GiftKind k in kinds) GiftIcon(k, size: 22)],
              ),
            ),
            const SizedBox(height: 4),
            Text(kinds.map(context.l10n.bonusName).join(' + '), textAlign: TextAlign.center, maxLines: 2, style: small),
            if (day == DailyReward.chestDay)
              Text(
                context.l10n.dailyChestBonus(DailyReward.chestStars),
                textAlign: TextAlign.center,
                style: small?.copyWith(color: context.colors.accent),
              ),
          ],
        ),
      ),
    );
  }
}
