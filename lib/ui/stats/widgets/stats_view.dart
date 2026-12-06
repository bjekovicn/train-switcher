import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/stats/domain/player_stats.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/page_frame.dart';
import '/ui/shared/widgets/stat_tile.dart';
import '/ui/stats/state/stats/stats_cubit.dart';
import '/ui/stats/state/stats/stats_state.dart';
import '/ui/stats/widgets/gift_counts.dart';

/// 12 numbers about every ride game on this phone, 4 in a row (2 in portrait).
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
    // 12 equal tiles, 4 in a row, or 2 in a row on a narrow (portrait) screen; the gift counts inside the gifts tile go in
    // two rows of three when they do not fit in one
    final List<StatTile> tiles = [
      StatTile(label: context.l10n.statGames, value: st.games),
      StatTile(label: context.l10n.statPassengers, value: st.passengers),
      StatTile(label: context.l10n.statStations, value: st.stations),
      StatTile(label: context.l10n.statDistance, text: context.l10n.kmValue(st.km.toStringAsFixed(1))),
      StatTile(label: context.l10n.statRideTime, text: time),
      StatTile(label: context.l10n.statBestScore, value: s.best, highlight: true),
      StatTile(label: context.l10n.statBestStreak, value: st.bestStreak),
      StatTile(label: context.l10n.statTopSpeed, text: '${st.topKmh} ${context.l10n.kmh}'),
      StatTile(label: context.l10n.statFarthest, value: st.farthestJunction),
      StatTile(label: context.l10n.statBaits, value: st.baitsAvoided),
      StatTile(label: context.l10n.statTunnels, value: st.tunnels),
      StatTile(
        label: context.l10n.statGifts,
        value: st.gifts,
        footer: GiftCounts(counts: st.giftKinds),
      ),
    ];
    final int perRow = MediaQuery.sizeOf(context).width < 520 ? 2 : 4;
    final List<List<StatTile>> rows = [for (int i = 0; i < tiles.length; i += perRow) tiles.sublist(i, i + perRow)];
    return PageFrame(
      title: context.l10n.statsTitle,
      children: [
        for (final List<StatTile> row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < row.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: row[i]),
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
