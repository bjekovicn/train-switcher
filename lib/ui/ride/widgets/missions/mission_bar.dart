import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/mission_stars.dart';

/// One daily mission in the ride (pause and end screen): stars, text, a bar and how far it is. With [before], the
/// part this game added grows in yellow over the green of earlier games, and a mission it finished gets a gold frame.
class MissionBar extends StatelessWidget {
  const MissionBar({required this.progress, this.before, this.compact = false, super.key});

  final MissionProgressEntity progress;
  final MissionProgressEntity? before;

  /// Stars and amount above the text, for three bars side by side.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double to = (progress.value / progress.goal).clamp(0.0, 1.0);
    final MissionProgressEntity? b = before;
    final double from = b == null ? to : (b.value / b.goal).clamp(0.0, 1.0);
    final bool fresh = b != null && progress.done && !b.done;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    final TextStyle? amountStyle = context.textTheme.bodySmall?.copyWith(
      color: progress.done ? context.colors.success : context.colors.textMuted,
    );
    final Widget stars = MissionStars(count: progress.stars, on: progress.done, size: 14);
    final Widget amount = Text(context.l10n.missionAmount(progress), maxLines: 1, style: amountStyle);
    final Widget text = Text(
      context.l10n.missionText(progress.pick),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: context.textTheme.titleSmall,
    );
    final Widget bar = ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 5,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: context.colors.text.withValues(alpha: 0.12)),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: reduce ? to : from, end: to),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: v,
                child: ColoredBox(color: context.colors.accent),
              ),
            ),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: from,
              child: ColoredBox(color: context.colors.success),
            ),
          ],
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 7),
      decoration: BoxDecoration(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fresh ? context.colors.accent : context.colors.panel, width: 2),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [stars, const Spacer(), amount]),
                const SizedBox(height: 2),
                text,
                const SizedBox(height: 4),
                bar,
              ],
            )
          : Row(
              children: [
                stars,
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [text, const SizedBox(height: 4), bar],
                  ),
                ),
                const SizedBox(width: 10),
                // the same width on every row, so the bars end on one line
                SizedBox(
                  width: 76,
                  child: Align(alignment: AlignmentDirectional.centerEnd, child: amount),
                ),
              ],
            ),
    );
  }
}
