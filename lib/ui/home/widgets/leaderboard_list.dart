import 'package:material_ui/material_ui.dart';

import '/app/leaderboard/domain/leaderboard_entry.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/widgets/leaderboard_row.dart';

/// Column titles and the scrolling rows.
class LeaderboardList extends StatelessWidget {
  const LeaderboardList({required this.entries, super.key});

  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    final TextStyle? head = context.textTheme.labelSmall?.copyWith(color: context.colors.textMuted);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              SizedBox(width: 36, child: Text('#', style: head)),
              Expanded(child: Text(context.l10n.lbPlayer, style: head)),
              SizedBox(
                width: 110,
                child: Text(context.l10n.lbTopSpeed, textAlign: TextAlign.end, style: head),
              ),
              SizedBox(
                width: 90,
                child: Text(context.l10n.lbPoints, textAlign: TextAlign.end, style: head),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: entries.length,
            itemBuilder: (context, i) => LeaderboardRow(entry: entries[i]),
          ),
        ),
      ],
    );
  }
}
