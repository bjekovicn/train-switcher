import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/app_routes.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home/home_cubit.dart';
import '/ui/home/state/home/home_state.dart';
import '/ui/shared/widgets/loco_view.dart';

/// Next to Play: the locomotive that drives and the way into the garage; a red dot when a new one is waiting.
class GarageButton extends StatelessWidget {
  const GarageButton({super.key});

  Future<void> _open(BuildContext context) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    await Navigator.of(context).pushNamed(AppRoutes.garage);
    cubit.garageClosed();
  }

  @override
  Widget build(BuildContext context) {
    final HomeState s = context.watch<HomeCubit>().state;
    return Semantics(
      button: true,
      label: context.l10n.garageTitle,
      child: Material(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _open(context),
          child: SizedBox(
            width: 132,
            height: 76,
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LocoView(loco: s.loco, width: 76, height: 34, scale: 1.15, bare: true, lights: 1),
                    Text(context.l10n.garageTitle, style: context.textTheme.titleSmall),
                  ],
                ),
                if (s.garageDot)
                  Positioned(
                    right: 10,
                    top: 8,
                    child: Container(
                      width: 11,
                      height: 11,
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
