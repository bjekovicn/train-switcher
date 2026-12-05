import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/daily_reward.dart';
import '/ui/home/widgets/reward_tile.dart';

/// The 7 days of the daily reward in a row; [day] is today's (0 = none), [taken] whether today's is taken.
class WeekStrip extends StatelessWidget {
  const WeekStrip({required this.day, required this.taken, super.key});

  final int day;
  final bool taken;

  @override
  Widget build(BuildContext context) {
    // every tile as tall as the tallest one (day 7 has an extra line)
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int d = 1; d <= DailyReward.days.length; d++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: RewardTile(day: d, taken: d < day || (d == day && taken), today: d == day && !taken),
              ),
            ),
        ],
      ),
    );
  }
}
