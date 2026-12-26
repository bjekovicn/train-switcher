import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/shared/widgets/loco_view.dart';

/// One player: rank (a medal for the first three), nickname, the locomotive of the record, top speed and points. The signed-in player's
/// row is outlined in the accent colour.
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({required this.entry, super.key});

  final LeaderboardEntryEntity entry;

  // the columns, shared with the titles above the list
  static const double rankWidth = 30;
  static const double trainWidth = 48;
  static const double speedWidth = 66;
  static const double pointsWidth = 78;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    final Color main = entry.isMe ? context.colors.accent : context.colors.text;
    final List<Color> medals = [context.colors.trainYellow, context.colors.leverRod, context.colors.trainOrange];
    return Container(
      margin: const EdgeInsets.only(top: 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: entry.isMe ? context.colors.accent.withValues(alpha: 0.12) : context.colors.button,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: entry.isMe ? context.colors.accent : context.colors.button, width: 1.5),
      ),
      child: Row(
        children: [
          SizedBox(
            width: LeaderboardRow.rankWidth,
            child: entry.rank >= 1 && entry.rank <= 3
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Icon(Icons.emoji_events_rounded, size: 18, color: medals[entry.rank - 1]),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      entry.rank > 0 ? '${entry.rank}' : '–',
                      style: t.labelLarge?.copyWith(color: entry.isMe ? main : context.colors.textMuted),
                    ),
                  ),
          ),
          Expanded(
            child: Text(
              entry.isMe ? '${entry.name} (${context.l10n.lbYou})' : entry.name,
              overflow: TextOverflow.ellipsis,
              style: t.bodyMedium?.copyWith(color: main),
            ),
          ),
          // the locomotive of that record (the classic one for records from before the garage)
          SizedBox(
            width: LeaderboardRow.trainWidth,
            child: Center(
              child: LocoView(
                loco: entry.loco ?? Locomotive.classic,
                width: 40,
                height: 22,
                scale: 0.72,
                bare: true,
                animate: false,
              ),
            ),
          ),
          SizedBox(
            width: LeaderboardRow.speedWidth,
            child: Text(
              maxLines: 1,
              entry.topKmh == null ? '–' : '${entry.topKmh} ${context.l10n.kmh}',
              textAlign: TextAlign.end,
              style: t.bodySmall?.copyWith(color: context.colors.textMuted),
            ),
          ),
          SizedBox(
            width: LeaderboardRow.pointsWidth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: CommonFlap.number(entry.score, style: t.bodyMedium!),
            ),
          ),
        ],
      ),
    );
  }
}
