import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate_button.dart';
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
    return SizedBox(
      width: 48,
      height: 46,
      child: CommonPlateButton(
        label: context.l10n.garageTitle,
        radius: 12,
        rim: 2,
        onPressed: () => _open(context),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            LocoView(loco: s.loco, width: 38, height: 26, scale: 0.76, bare: true, animate: false),
            if (s.garageDot)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: context.colors.danger,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.colors.ink, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
