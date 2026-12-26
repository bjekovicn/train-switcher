import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/garage/state/garage_cubit.dart';
import '/ui/garage/state/garage_state.dart';
import '/ui/garage/widgets/stage_arrow.dart';
import '/ui/shared/extensions/locomotive_texts.dart';
import '/ui/shared/widgets/loco_view.dart';

/// The big view: the locomotive with two cars on a running track. Swipe for the next one, tap for its horn.
class GarageStage extends StatefulWidget {
  const GarageStage({super.key});

  @override
  State<GarageStage> createState() => _GarageStageState();
}

class _GarageStageState extends State<GarageStage> {
  double _dx = 0;

  @override
  Widget build(BuildContext context) {
    final GarageCubit cubit = context.read<GarageCubit>();
    final GarageState s = context.watch<GarageCubit>().state;
    final bool locked = !s.isOwned;
    final List<Color> sky = context.scenePalette.worlds.first.day;
    final Color ground = context.scenePalette.worlds.first.top;
    return Semantics(
      label: locked ? '${s.loco.name(context.l10n)}, ${context.l10n.garageLocked}' : s.loco.name(context.l10n),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: cubit.horn,
        onHorizontalDragStart: (_) => _dx = 0,
        onHorizontalDragUpdate: (d) => _dx += d.delta.dx,
        onHorizontalDragEnd: (_) {
          if (_dx.abs() > 40) {
            cubit.next(_dx < 0 ? 1 : -1);
          }
        },
        child: Container(
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.colors.ink, width: 3),
            // a summer sky over the ground the track lies on
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [sky[0], sky[1], sky[2], ground, ground],
              stops: const [0, 0.45, 0.74, 0.74, 1],
            ),
          ),
          child: Row(
            children: [
              StageArrow(
                icon: Icons.chevron_left_rounded,
                label: context.l10n.garagePrevious,
                onPressed: s.index > 0 ? () => cubit.next(-1) : null,
              ),
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // a short stretch of track around the train, scaled to the narrow screen
                    FittedBox(
                      child: LocoView(
                        key: ValueKey(s.loco),
                        loco: s.loco,
                        width: 330,
                        height: 112,
                        scale: 2.05,
                        cars: 2,
                        run: !locked,
                        locked: locked,
                      ),
                    ),
                    if (locked)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.colors.background.withValues(alpha: 0.7),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.lock_rounded, size: 26, color: context.colors.text),
                      ),
                  ],
                ),
              ),
              StageArrow(
                icon: Icons.chevron_right_rounded,
                label: context.l10n.garageNext,
                onPressed: s.index < Locomotive.values.length - 1 ? () => cubit.next(1) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
