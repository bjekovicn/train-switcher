import 'package:material_ui/material_ui.dart';

import '/app/leaderboard/domain/entities/leaderboard_top_entity.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/widgets/leaderboard/leaderboard_pull.dart';
import '/ui/home/widgets/leaderboard/leaderboard_row.dart';
import '/ui/home/widgets/leaderboard/leaderboard_title.dart';

/// Column titles, the scrolling top 20 and, under it, the player's own place: their row when they are
/// outside the top 20, or a hint when they have no score yet. When the player is in the top 20, the list
/// opens scrolled to their row.
class LeaderboardList extends StatefulWidget {
  const LeaderboardList({required this.top, required this.onRefresh, super.key});

  final LeaderboardTopEntity top;

  /// Pull to refresh.
  final Future<void> Function() onRefresh;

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
        Scrollable.ensureVisible(me, alignment: 0.5);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final LeaderboardTopEntity top = widget.top;
    final TextStyle? head = context.textTheme.labelSmall?.copyWith(color: context.colors.textMuted);
    return Column(
      children: [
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
        Expanded(
          // All 20 rows are built so the list can scroll to the player's row.
          child: LeaderboardPull(
            scrolls: true,
            onRefresh: widget.onRefresh,
            child: SingleChildScrollView(
              physics: LeaderboardPull.physics,
              child: Column(
                children: [for (final e in top.entries) LeaderboardRow(key: e.isMe ? _meKey : null, entry: e)],
              ),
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
