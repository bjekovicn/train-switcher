import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/entities/junction_level.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/junction/widgets/stars_row.dart';
import '/ui/shared/extensions/junction_texts.dart';

/// Today's daily level: the same on every phone, 2 gifts for the first clear, a streak of days.
class DailyLevelCard extends StatelessWidget {
  const DailyLevelCard({
    required this.level,
    required this.stars,
    required this.streak,
    required this.onPlay,
    super.key,
  });

  final JunctionLevel level;

  /// Stars of today's clear, null while it is not cleared.
  final int? stars;
  final int streak;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    final bool done = stars != null;
    return Material(
      color: context.colors.panel,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPlay,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: done ? context.colors.line : context.colors.accent, width: 2),
          ),
          child: Row(
            children: [
              Icon(Icons.today_rounded, color: context.colors.accent, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.junctionDaily, style: t.titleMedium),
                    Text(
                      done ? context.l10n.junctionDailyDone : context.l10n.junctionTask(level),
                      maxLines: 2,
                      style: t.bodySmall?.copyWith(color: context.colors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (done)
                    StarsRow(count: stars!, size: 16)
                  else
                    Text(context.l10n.junctionDailyGifts, style: t.labelLarge?.copyWith(color: context.colors.accent)),
                  if (streak > 0)
                    Text(
                      context.l10n.junctionStreak(streak),
                      style: t.labelSmall?.copyWith(color: context.colors.textMuted),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
