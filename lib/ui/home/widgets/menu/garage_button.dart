import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_state.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';
import '/ui/shared/widgets/loco_view.dart';

/// In the app bar, next to the other buttons: the locomotive that drives opens the garage; a red dot when a new one is
/// waiting.
class GarageButton extends StatelessWidget {
  const GarageButton({super.key});

  Future<void> _open(BuildContext context) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    await context.nav.go(const GarageRoute());
    cubit.garageClosed();
  }

  @override
  Widget build(BuildContext context) {
    final HomeState s = context.watch<HomeCubit>().state;
    return Semantics(
      button: true,
      label: context.l10n.garageTitle,
      excludeSemantics: true,
      child: Material(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _open(context),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                LocoView(loco: s.loco, width: 40, height: 22, scale: 0.72, bare: true, lights: 1, animate: false),
                if (s.garageDot)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: context.colors.danger,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.colors.panel, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
