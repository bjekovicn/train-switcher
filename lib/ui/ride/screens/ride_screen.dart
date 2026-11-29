import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/dependencies_config.dart';
import '/ui/ride/state/ride/ride_cubit.dart';
import '/ui/ride/widgets/ride_view.dart';

class RideScreen extends StatelessWidget {
  const RideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(create: (_) => getIt<RideCubit>(), child: const RideView()),
    );
  }
}
