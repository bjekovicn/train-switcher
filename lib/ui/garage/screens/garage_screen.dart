import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/config/dependencies_config.dart';
import '/ui/garage/state/garage/garage_cubit.dart';
import '/ui/garage/widgets/garage_view.dart';

/// The garage. The route argument may name the locomotive to show first (a new one from the end screen).
class GarageScreen extends StatelessWidget {
  const GarageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Object? arg = ModalRoute.of(context)?.settings.arguments;
    return BlocProvider(
      create: (_) => getIt<GarageCubit>(param1: arg is Locomotive ? arg : null),
      child: const GarageView(),
    );
  }
}
