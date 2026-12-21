import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/ride_bonus.dart';
import '/core/config/dependencies_config.dart';
import '/ui/ride/state/ride_cubit.dart';
import '/ui/ride/widgets/ride_view.dart';

/// The ride; [bonus] is for the first game (a shield from a rewarded ad on home).
class RideScreen extends StatelessWidget {
  const RideScreen({this.bonus, super.key});

  final List<RideBonus>? bonus;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(
        create: (_) => getIt<RideCubit>(param1: bonus),
        child: const RideView(),
      ),
    );
  }
}
