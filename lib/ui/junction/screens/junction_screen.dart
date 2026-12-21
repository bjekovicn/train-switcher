import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/entities/junction_level.dart';
import '/core/config/dependencies_config.dart';
import '/ui/junction/state/junction/junction_cubit.dart';
import '/ui/junction/widgets/game/junction_view.dart';

/// One Junction level, in landscape. Route arguments: the level to play.
class JunctionScreen extends StatelessWidget {
  const JunctionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    return Scaffold(
      body: BlocProvider(
        create: (_) => getIt<JunctionCubit>(param1: args is JunctionLevel ? args : null),
        child: const JunctionView(),
      ),
    );
  }
}
