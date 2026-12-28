import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/home/widgets/leaderboard/player_name.dart';
import '/ui/home/widgets/leaderboard/podium/podium_block_painter.dart';
import '/ui/shared/widgets/loco_view.dart';

/// One place on the podium: the locomotive of the record stands on a block in the colour of the medal (the better the
/// place, the higher it is) that shows the place, the whole nickname, the points and the top speed. The winner has a
/// cup, the signed-in player a "you" sign over the locomotive.
class LeaderboardPodiumStep extends StatelessWidget {
  const LeaderboardPodiumStep({required this.place, required this.entry, super.key});

  /// 1, 2 or 3.
  final int place;

  /// Null while nobody holds the place.
  final LeaderboardEntryEntity? entry;

  static const List<double> _heights = [162, 146, 134];

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    final LeaderboardEntryEntity? e = entry;
    final Color ink = context.colors.ink;
    final List<Color> medal = context.colors.medals[place - 1];
    return Column(
      mainAxisSize: MainAxisSize.min,
      // from the block up, so the wheels are drawn in front of it
      verticalDirection: VerticalDirection.up,
      children: [
        CustomPaint(
          painter: PodiumBlockPainter(medal: medal, colors: context.colors),
          child: SizedBox(
            height: _heights[place - 1],
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, PodiumBlockPainter.top + 2, 6, 5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text('$place', style: t.headlineMedium?.copyWith(color: ink, height: 1)),
                  if (e != null) ...[
                    SizedBox(
                      height: 31,
                      child: PlayerName(e.name, style: t.titleSmall?.copyWith(color: ink, height: 1)),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: CommonFlap.number(e.score, style: t.bodyMedium!),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        e.topKmh == null ? '–' : '${e.topKmh} ${context.l10n.kmh}',
                        style: t.bodySmall?.copyWith(color: ink),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (e != null)
          // on the rail of the block; the classic one for records from before the garage
          Transform.translate(
            offset: const Offset(0, PodiumBlockPainter.rail),
            child: LocoView(
              loco: e.loco ?? Locomotive.classic,
              width: 92,
              height: place == 1 ? 46 : 41,
              scale: place == 1 ? 1.68 : 1.5,
              bare: true,
              animate: false,
            ),
          ),
        if (e != null && e.isMe)
          Container(
            margin: const EdgeInsets.only(bottom: 2),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 1),
            decoration: BoxDecoration(color: context.colors.text, borderRadius: BorderRadius.circular(9)),
            child: Text(context.l10n.lbYou, style: t.bodySmall?.copyWith(color: ink)),
          ),
        if (place == 1) Icon(Icons.emoji_events_rounded, size: 34, color: context.colors.accent),
      ],
    );
  }
}
