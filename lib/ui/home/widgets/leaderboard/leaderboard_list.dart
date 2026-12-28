import 'package:material_ui/material_ui.dart';

import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import '/app/leaderboard/domain/entities/leaderboard_top_entity.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/widgets/leaderboard/leaderboard_pull.dart';
import '/ui/home/widgets/leaderboard/leaderboard_row.dart';
import '/ui/home/widgets/leaderboard/leaderboard_title.dart';
import '/ui/home/widgets/leaderboard/podium/leaderboard_podium.dart';

/// The scrolling top 20 (the first three on a podium, the others in rows under it with column titles) and, under it,
/// the player's own place: their row when they are outside the top 20, or a hint when they have no score yet. When the
/// player is in the top 20, the list opens with their place in view.
class LeaderboardList extends StatefulWidget {
  const LeaderboardList({required this.top, super.key});

  final LeaderboardTopEntity top;

  @override
  State<LeaderboardList> createState() => _LeaderboardListState();
}

class _LeaderboardListState extends State<LeaderboardList> {
  final GlobalKey _meKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? me = _meKey.currentContext;
      if (me != null && me.mounted) {
        // only as far as needed, so the podium stays in view when there is room for both
        Scrollable.ensureVisible(me, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final LeaderboardTopEntity top = widget.top;
    final List<LeaderboardEntryEntity> podium = top.entries.take(LeaderboardPodium.places).toList();
    final List<LeaderboardEntryEntity> rest = top.entries.skip(LeaderboardPodium.places).toList();
    final TextStyle? head = context.textTheme.labelSmall?.copyWith(color: context.colors.textMuted);
    return Column(
      children: [
        Expanded(
          // Everything is built at once so the list can scroll to the player's place.
          child: SingleChildScrollView(
            physics: LeaderboardPull.physics,
            child: Column(
              children: [
                LeaderboardPodium(key: podium.any((e) => e.isMe) ? _meKey : null, entries: podium),
                if (rest.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 11.5),
                    child: Row(
                      children: [
                        SizedBox(
                          width: LeaderboardRow.rankWidth,
                          child: Text('#', style: head),
                        ),
                        Expanded(child: Text(context.l10n.lbPlayer, style: head)),
                        LeaderboardTitle(context.l10n.lbTrain, width: LeaderboardRow.trainWidth),
                        LeaderboardTitle(context.l10n.lbTopSpeed, width: LeaderboardRow.speedWidth, end: true),
                        LeaderboardTitle(context.l10n.lbPoints, width: LeaderboardRow.pointsWidth, end: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  for (final e in rest) LeaderboardRow(key: e.isMe ? _meKey : null, entry: e),
                ],
              ],
            ),
          ),
        ),
        if (top.meBelow) ...[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.more_horiz_rounded, size: 18, color: context.colors.textMuted),
          ),
          LeaderboardRow(entry: top.me!),
        ] else if (top.me == null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              context.l10n.lbNoScoreYet,
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(color: context.colors.accent),
            ),
          ),
      ],
    );
  }
}
