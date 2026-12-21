import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/ride_bonus.dart';
import '/core/config/dependencies_config.dart';
import '/ui/ride/state/ride/ride_cubit.dart';
import '/ui/ride/widgets/ride_view.dart';

/// The ride. Route arguments: a bonus for the first game (a shield from a rewarded ad on home).
class RideScreen extends StatelessWidget {
  const RideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    final List<RideBonus>? extra = args is List<RideBonus> ? args : null;
    return Scaffold(
      body: BlocProvider(
        create: (_) => getIt<RideCubit>(param1: extra),
        child: const RideView(),
      ),
    );
  }
}
