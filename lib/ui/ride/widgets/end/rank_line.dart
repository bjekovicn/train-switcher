import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/ride/state/ride_rank.dart';

/// Where a new record stands on the all-time leaderboard, and the points to the place above.
class RankLine extends StatelessWidget {
  const RankLine({required this.rank, super.key});

  final RideRank rank;

  @override
  Widget build(BuildContext context) {
    final TextStyle? base = context.textTheme.bodyLarge;
    final TextStyle? muted = context.textTheme.bodyMedium?.copyWith(color: context.colors.textMuted);
    final String? text = switch (rank.status) {
      RankStatus.none => null,
      RankStatus.waiting => context.l10n.rankSending,
      RankStatus.offline => context.l10n.rankOffline,
      RankStatus.signedOut => context.l10n.rankSignedOut,
      RankStatus.ranked when rank.behind == null => context.l10n.rankFirst,
      RankStatus.ranked => context.l10n.rankBehind(rank.rank!, rank.behind! + 1, rank.rank! - 1),
      RankStatus.belowList => context.l10n.rankToList(rank.behind! + 1, rank.rank!),
    };
    if (text == null) {
      return const SizedBox(height: 22);
    }
    final bool quiet = switch (rank.status) {
      RankStatus.waiting || RankStatus.offline || RankStatus.signedOut => true,
      _ => false,
    };
    return Text(
      text,
      textAlign: TextAlign.center,
      style: quiet ? muted : base?.copyWith(color: rank.behind == null ? context.colors.accent : context.colors.text),
    );
  }
}
