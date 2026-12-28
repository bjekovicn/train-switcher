import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/logic/junction_level.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/junction/widgets/stars_row.dart';
import '/ui/shared/extensions/junction_texts.dart';

/// Today's daily level: the same on every phone, 2 gifts for the first clear, a streak of days.
class DailyLevelRow extends StatelessWidget {
  const DailyLevelRow({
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
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPlay,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(Icons.today_rounded, color: context.colors.accent, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.junctionDaily, maxLines: 1, style: t.titleSmall),
                    Text(
                      done ? context.l10n.junctionDailyDone : context.l10n.junctionTask(level),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(color: context.colors.textMuted, height: 1.1),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (done)
                    StarsRow(count: stars!, size: 16)
                  else
                    Text(context.l10n.junctionDailyGifts, style: t.titleSmall?.copyWith(color: context.colors.accent)),
                  if (streak > 0)
                    Text(
                      context.l10n.junctionStreak(streak),
                      style: t.labelSmall?.copyWith(color: context.colors.textMuted),
                    ),
                ],
              ),
              Icon(Icons.chevron_right_rounded, color: context.colors.rim),
            ],
          ),
        ),
      ),
    );
  }
}
