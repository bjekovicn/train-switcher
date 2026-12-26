import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/entities/unlock_kind.dart';
import '/app/garage/domain/entities/unlock_way_entity.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/garage/state/garage_cubit.dart';
import '/ui/garage/state/garage_state.dart';
import '/ui/shared/extensions/locomotive_texts.dart';

/// What unlocks a locked locomotive: the way closest to done, the other way if there is one, and a progress bar.
class GarageNeed extends StatelessWidget {
  const GarageNeed({super.key});

  @override
  Widget build(BuildContext context) {
    final GarageState s = context.watch<GarageCubit>().state;
    final Locomotive l = s.loco;
    final (UnlockWayEntity way, int value) = s.progress.closest(l, s.owned);
    final UnlockWayEntity? other = l.unlock.where((w) => w != way).firstOrNull;
    final TextTheme t = context.textTheme;
    final Color muted = context.colors.textMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Icon(Icons.lock_rounded, size: 14, color: muted),
            const SizedBox(width: 4),
            Expanded(child: Text(way.text(context.l10n), style: t.bodyMedium, maxLines: 2)),
          ],
        ),
        if (other != null)
          Text(
            context.l10n.unlockOr(other.text(context.l10n)),
            style: t.bodySmall?.copyWith(color: muted),
            maxLines: 1,
          ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: way.goal == 0 ? 0 : value / way.goal,
            minHeight: 6,
            color: context.colors.accent,
            backgroundColor: context.colors.button,
          ),
        ),
        if (way.kind != UnlockKind.week)
          Text(context.l10n.unlockProgress(value, way.goal), style: t.bodySmall?.copyWith(color: muted)),
      ],
    );
  }
}
