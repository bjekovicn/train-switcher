import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/daily_reward.dart';
import '/ui/home/widgets/reward_tile.dart';

/// The 7 days of the daily reward in a row, or on a narrow screen 4 and 3 in two rows with the chest (day 7) twice as
/// wide; [day] is today's (0 = none),
/// [taken] whether today's is taken.
class WeekStrip extends StatelessWidget {
  const WeekStrip({required this.day, required this.taken, super.key});

  final int day;
  final bool taken;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final List<int> days = [for (int d = 1; d <= DailyReward.days.length; d++) d];
        final List<List<int>> rows = box.maxWidth < 480 ? [days.sublist(0, 4), days.sublist(4)] : [days];
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final List<int> row in rows)
              Padding(
                padding: EdgeInsets.only(top: row == rows.first ? 0 : 6),
                // every tile as tall as the tallest one in its row (day 7 has an extra line), all as wide as in the
                // first row
                child: IntrinsicHeight(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final int d in row)
                        SizedBox(
                          width:
                              box.maxWidth / rows.first.length * (rows.length > 1 && d == DailyReward.chestDay ? 2 : 1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: RewardTile(day: d, taken: d < day || (d == day && taken), today: d == day && !taken),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
