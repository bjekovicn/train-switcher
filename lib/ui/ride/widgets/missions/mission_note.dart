import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/mission_stars.dart';

/// "Mission done!" for a moment at the bottom of the ride, as soon as a daily mission is finished.
class MissionNote extends StatelessWidget {
  const MissionNote({required this.progress, super.key});

  final MissionProgressEntity progress;

  static const Duration shown = Duration(milliseconds: 2600);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: shown,
          builder: (context, t, child) {
            // in during the first 10 %, out during the last 15 %
            final double a = t < 0.1 ? t / 0.1 : (t > 0.85 ? (1 - t) / 0.15 : 1);
            return Opacity(
              opacity: a.clamp(0.0, 1.0),
              child: Transform.translate(offset: Offset(0, (1 - a) * -10), child: child),
            );
          },
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 14, 6),
              decoration: BoxDecoration(
                color: context.colors.plate,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: context.colors.overlay, blurRadius: 10)],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MissionStars(count: progress.stars, on: true, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    context.l10n.missionNoteTitle,
                    style: context.textTheme.labelLarge?.copyWith(color: context.colors.accent),
                  ),
                  const SizedBox(width: 8),
                  Text(context.l10n.missionText(progress.pick), style: context.textTheme.labelLarge),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
