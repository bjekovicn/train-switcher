import 'package:material_ui/material_ui.dart';

import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/widgets/leaderboard/podium/leaderboard_podium_step.dart';
import '/ui/home/widgets/leaderboard/podium/podium_stage_painter.dart';

/// The first three players side by side on a podium of gold, silver and bronze: second, first, third. A place nobody
/// holds yet is an empty step.
class LeaderboardPodium extends StatelessWidget {
  const LeaderboardPodium({required this.entries, super.key});

  /// The best players, best first (at most [places]).
  final List<LeaderboardEntryEntity> entries;

  static const int places = 3;
  static const List<int> _order = [2, 1, 3];

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: PodiumStagePainter(colors: context.colors),
      child: Row(
        // a podium looks the same in every language
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final int place in _order)
            Expanded(
              child: LeaderboardPodiumStep(place: place, entry: place <= entries.length ? entries[place - 1] : null),
            ),
        ],
      ),
    ),
  );
}
