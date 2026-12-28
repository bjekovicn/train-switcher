import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/shared/widgets/loco_view.dart';

/// One place on the podium: the cup and the locomotive of the record stand on a step (the better the place, the
/// higher it is) that shows the nickname, the points and the top speed. The signed-in player's step is outlined in the
/// accent colour.
class LeaderboardPodiumStep extends StatelessWidget {
  const LeaderboardPodiumStep({required this.place, required this.entry, super.key});

  /// 1, 2 or 3.
  final int place;

  /// Null while nobody holds the place.
  final LeaderboardEntryEntity? entry;

  static const List<double> _heights = [106, 90, 76];
  static const BorderRadius _round = BorderRadius.vertical(top: Radius.circular(10));

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    final LeaderboardEntryEntity? e = entry;
    final bool isMe = e?.isMe ?? false;
    final Color medal = [context.colors.trainYellow, context.colors.leverRod, context.colors.trainOrange][place - 1];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events_rounded, size: place == 1 ? 24 : 20, color: medal),
            const SizedBox(width: 3),
            Text('$place', style: t.labelMedium?.copyWith(color: medal)),
          ],
        ),
        if (e != null)
          // the locomotive of that record (the classic one for records from before the garage)
          LocoView(loco: e.loco ?? Locomotive.classic, width: 66, height: 34, scale: 1.2, bare: true, animate: false),
        Container(
          height: _heights[place - 1],
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: isMe
                ? Color.alphaBlend(context.colors.accent.withValues(alpha: 0.12), context.colors.button)
                : context.colors.button,
            borderRadius: _round,
          ),
          foregroundDecoration: isMe
              ? BoxDecoration(
                  borderRadius: _round,
                  border: Border.all(color: context.colors.accent, width: 1.5),
                )
              : null,
          child: Column(
            children: [
              Container(height: 4, color: medal),
              if (e != null)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          e.name,
                          semanticsLabel: isMe ? '${e.name} (${context.l10n.lbYou})' : null,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySmall?.copyWith(color: isMe ? context.colors.accent : context.colors.text),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: CommonFlap.number(e.score, style: t.bodyMedium!),
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            e.topKmh == null ? '–' : '${e.topKmh} ${context.l10n.kmh}',
                            maxLines: 1,
                            style: t.bodySmall?.copyWith(color: context.colors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
