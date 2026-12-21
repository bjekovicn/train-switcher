import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/logic/daily_reward.dart';
import '/ui/home/widgets/reward/reward_tile.dart';

/// The 7 days of the daily reward in a row, or on a narrow screen 4 and 3 in two rows. The chest (day 7) is always
/// twice as wide and every tile has the same height ([RewardTile.height]); [day] is today's (0 = none), [taken]
/// whether today's is taken.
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
        // the chest counts as two tiles, so both rows are equally wide
        int units(List<int> row) => row.length + (row.contains(DailyReward.chestDay) ? 1 : 0);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final List<int> row in rows)
              Padding(
                padding: EdgeInsets.only(top: row == rows.first ? 0 : 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final int d in row)
                      SizedBox(
                        width: box.maxWidth / units(rows.first) * units([d]),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: RewardTile(day: d, taken: d < day || (d == day && taken), today: d == day && !taken),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
