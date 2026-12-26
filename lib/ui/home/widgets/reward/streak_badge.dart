import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/logic/daily_reward.dart';
import '/core/extensions/context_extensions.dart';

/// The days in a row of the daily reward ("Day 3/7") over a bar with one part for each day; day 7 is the chest.
class StreakBadge extends StatelessWidget {
  const StreakBadge({required this.day, super.key});

  final int day;

  @override
  Widget build(BuildContext context) {
    final Color on = context.colors.accent;
    final Color off = context.colors.lifeOff;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Icon(Icons.local_fire_department_rounded, size: 20, color: day > 0 ? on : off),
                const SizedBox(width: 4),
                Text(context.l10n.streakDay(day), style: context.textTheme.titleSmall),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              for (int d = 1; d <= DailyReward.days.length; d++)
                Expanded(
                  child: Container(
                    height: 6,
                    margin: const EdgeInsetsDirectional.only(end: 3),
                    decoration: BoxDecoration(color: d <= day ? on : off, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
