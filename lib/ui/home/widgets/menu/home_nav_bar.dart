import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_tab.dart';
import '/ui/home/widgets/menu/home_nav_item.dart';

/// The navigation bar at the bottom: home and the leaderboard.
class HomeNavBar extends StatelessWidget {
  const HomeNavBar({super.key});

  static const double height = 66;

  @override
  Widget build(BuildContext context) {
    final HomeCubit cubit = context.read<HomeCubit>();
    final HomeTab tab = context.select<HomeCubit, HomeTab>((c) => c.state.tab);
    return SizedBox(
      height: height,
      child: CommonPlate(
        radius: 18,
        child: Row(
          children: [
            for (final (HomeTab t, IconData icon, String label) in [
              (HomeTab.home, Icons.home_rounded, context.l10n.navHome),
              (HomeTab.leaderboard, Icons.leaderboard_rounded, context.l10n.leaderboard),
            ])
              Expanded(
                child: HomeNavItem(icon: icon, label: label, selected: t == tab, onPressed: () => cubit.showTab(t)),
              ),
          ],
        ),
      ),
    );
  }
}
