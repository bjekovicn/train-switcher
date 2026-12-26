import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/logic/ride_bonus.dart';
import '/core/config/dependencies_config.dart';
import '/ui/ride/state/ride_cubit.dart';
import '/ui/ride/state/ride_state.dart';
import '/ui/ride/widgets/ride_view.dart';
import '/ui/ride/widgets/tutorial/tutorial_intro.dart';
import '/ui/shared/widgets/layout/orientation_lock.dart';

/// The ride, in landscape; [bonus] is for the first game (a shield from a rewarded ad on home). Before the very first
/// ride the words about the game come first, in portrait.
class RideScreen extends StatelessWidget {
  const RideScreen({this.bonus, super.key});

  final List<RideBonus>? bonus;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(
        create: (_) => getIt<RideCubit>(param1: bonus),
        // The words before the first ride are read in portrait, like the menus; the ride is landscape. The lock is new
        // for each, so the ride is built only once the phone has turned.
        child: BlocSelector<RideCubit, RideState, bool>(
          selector: (s) => s.intro,
          builder: (context, intro) => OrientationLock(
            key: ValueKey(intro),
            landscape: !intro,
            child: intro ? TutorialIntro(onGo: context.read<RideCubit>().startTutorial) : const RideView(),
          ),
        ),
      ),
    );
  }
}
