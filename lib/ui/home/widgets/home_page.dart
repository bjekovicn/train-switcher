import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/widgets/daily_board.dart';
import '/ui/home/widgets/menu/home_app_bar.dart';
import '/ui/home/widgets/menu/home_logo.dart';
import '/ui/home/widgets/menu/junction_button.dart';
import '/ui/home/widgets/menu/play_button.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';

/// The home tab: the buttons and the title over the scene, and under its line ([rail] from the top) Play, Junction and
/// today's
/// board.
class HomePage extends StatelessWidget {
  const HomePage({required this.rail, super.key});

  final double rail;

  Future<void> _play(BuildContext context) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    await context.nav.go(const RideRoute());
    await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    // room for the train between the logo and the line
    final double logo = (rail - 46 - 8 - 56).clamp(72, 124);
    return Column(
      children: [
        const HomeAppBar(),
        SizedBox(
          height: rail - 46,
          child: Align(
            alignment: const Alignment(0, -0.6),
            child: Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 48),
              child: HomeLogo(height: logo),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          // it scrolls only when a tall banner on a short phone leaves too little room
          child: SingleChildScrollView(
            child: Column(
              children: [
                BlocSelector<HomeCubit, HomeState, int>(
                  selector: (s) => s.best,
                  builder: (context, best) =>
                      PlayButton(label: context.l10n.play, best: best, onPressed: () => _play(context)),
                ),
                const SizedBox(height: 12),
                const JunctionButton(),
                const SizedBox(height: 12),
                const DailyBoard(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
