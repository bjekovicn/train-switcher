import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/stats/domain/player_stats.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/page_frame.dart';
import '/ui/shared/widgets/stat_tile.dart';
import '/ui/stats/state/stats/stats_cubit.dart';
import '/ui/stats/state/stats/stats_state.dart';
import '/ui/stats/widgets/gift_counts.dart';

/// 12 numbers about every ride game on this phone, 4 in a row.
class StatsView extends StatelessWidget {
  const StatsView({super.key});

  @override
  Widget build(BuildContext context) {
    final StatsState s = context.watch<StatsCubit>().state;
    final PlayerStats st = s.stats;
    final int minutes = st.seconds ~/ 60;
    final String time = minutes >= 60
        ? context.l10n.hoursMinutes(minutes ~/ 60, minutes % 60)
        : context.l10n.minutesShort(minutes);
    // 3 rows of 4 equal tiles; the gift counts inside the gifts tile go in two rows of three when they do not fit in one
    final List<List<(StatTile, int)>> rows = [
      [
        (StatTile(label: context.l10n.statGames, value: st.games), 1),
        (StatTile(label: context.l10n.statPassengers, value: st.passengers), 1),
        (StatTile(label: context.l10n.statStations, value: st.stations), 1),
        (StatTile(label: context.l10n.statDistance, text: context.l10n.kmValue(st.km.toStringAsFixed(1))), 1),
      ],
      [
        (StatTile(label: context.l10n.statRideTime, text: time), 1),
        (StatTile(label: context.l10n.statBestScore, value: s.best, highlight: true), 1),
        (StatTile(label: context.l10n.statBestStreak, value: st.bestStreak), 1),
        (StatTile(label: context.l10n.statTopSpeed, text: '${st.topKmh} ${context.l10n.kmh}'), 1),
      ],
      [
        (StatTile(label: context.l10n.statFarthest, value: st.farthestJunction), 1),
        (StatTile(label: context.l10n.statBaits, value: st.baitsAvoided), 1),
        (StatTile(label: context.l10n.statTunnels, value: st.tunnels), 1),
        (
          StatTile(
            label: context.l10n.statGifts,
            value: st.gifts,
            footer: GiftCounts(counts: st.giftKinds),
          ),
          1,
        ),
      ],
    ];
    return PageFrame(
      title: context.l10n.statsTitle,
      children: [
        for (final List<(StatTile, int)> row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < row.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(flex: row[i].$2, child: row[i].$1),
                  ],
                ],
              ),
            ),
          ),
        Text(
          context.l10n.statsNote,
          textAlign: TextAlign.center,
          style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
        ),
      ],
    );
  }
}
