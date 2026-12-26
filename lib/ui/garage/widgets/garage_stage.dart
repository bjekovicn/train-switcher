import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/garage/state/garage_cubit.dart';
import '/ui/garage/state/garage_state.dart';
import '/ui/garage/widgets/garage_land.dart';
import '/ui/garage/widgets/stage_arrow.dart';
import '/ui/shared/extensions/locomotive_texts.dart';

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
    return Semantics(
      label: locked ? '${s.loco.name(context.l10n)}, ${context.l10n.garageLocked}' : s.loco.name(context.l10n),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: cubit.horn,
        onHorizontalDragStart: (_) => _dx = 0,
        onHorizontalDragUpdate: (d) => _dx += d.delta.dx,
        onHorizontalDragEnd: (_) {
          if (_dx.abs() > 40) {
            // the next one comes from the side the language reads toward
            final bool ltr = Directionality.of(context) == TextDirection.ltr;
            cubit.next((_dx < 0) == ltr ? 1 : -1);
          }
        },
        child: Container(
          height: 150,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.colors.ink, width: 3),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: GarageLand(
                  key: ValueKey(s.loco),
                  loco: s.loco,
                  scale: 1.95,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StageArrow(
                    icon: Icons.chevron_left_rounded,
                    label: context.l10n.garagePrevious,
                    onPressed: s.index > 0 ? () => cubit.next(-1) : null,
                  ),
                  StageArrow(
                    icon: Icons.chevron_right_rounded,
                    label: context.l10n.garageNext,
                    onPressed: s.index < Locomotive.values.length - 1 ? () => cubit.next(1) : null,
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
