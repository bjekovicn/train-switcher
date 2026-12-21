import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/entities/junction_level.dart';
import '/core/config/dependencies_config.dart';
import '/ui/junction/state/junction/junction_cubit.dart';
import '/ui/junction/widgets/game/junction_view.dart';

/// One Junction level, in landscape.
class JunctionScreen extends StatelessWidget {
  const JunctionScreen({required this.level, super.key});

  final JunctionLevel level;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(
        create: (_) => getIt<JunctionCubit>(param1: level),
        child: const JunctionView(),
      ),
    );
  }
}
