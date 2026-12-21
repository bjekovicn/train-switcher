import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/config/dependencies_config.dart';
import '/ui/garage/state/garage_cubit.dart';
import '/ui/garage/widgets/garage_view.dart';

/// The garage; [show] is the locomotive to show first (a new one from the end screen).
class GarageScreen extends StatelessWidget {
  const GarageScreen({this.show, super.key});

  final Locomotive? show;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<GarageCubit>(param1: show),
      child: const GarageView(),
    );
  }
}
